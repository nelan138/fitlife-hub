import assert from 'node:assert/strict'
import { execFileSync, spawn } from 'node:child_process'
import { randomBytes } from 'node:crypto'
import { once } from 'node:events'
import { readdirSync, readFileSync } from 'node:fs'
import { createInterface } from 'node:readline'
import { setTimeout as delay } from 'node:timers/promises'
import sql from 'mssql'

const database = 'FitLifeWorkflow_' + randomBytes(8).toString('hex')
const host = '127.0.0.1'
const shutdown = new AbortController()
const roles = {
  member: '/dashboard',
  trainer: '/teaching',
  reception: '/members',
  sales: '/checkout/retail',
  manager: '/reports/branch',
  executive: '/reports/company'
}

function connect(name) {
  return new sql.ConnectionPool({
    server: host, database: name, user: 'sa', password: process.env.MSSQL_SA_PASSWORD,
    options: { encrypt: true, trustServerCertificate: true },
    requestTimeout: 300000
  }).connect()
}

function script(name) {
  return readFileSync('server/sql/' + name, 'utf8')
}

async function prepareDatabase() {
  const db = await connect(database)
  try {
    await db.request().batch(script('create-tables.sql'))
    await db.request().batch('CREATE USER fitlife_app FOR LOGIN fitlife_app')

    for (const file of readdirSync('server/sql/procedures').sort()) {
      shutdown.signal.throwIfAborted()
      if (!file.endsWith('.sql')) continue
      assert.match(file, /^sp_\w+\.sql$/)

      for (const batch of script('procedures/' + file).split(/^\s*GO\s*$/mi)) {
        if (batch.trim()) await db.request().batch(batch)
      }
      await db.request().batch('GRANT EXECUTE ON dbo.[' + file.slice(0, -4) + '] TO fitlife_app')
    }

    await db.request().batch(script('sample-bulk.sql'))
    shutdown.signal.throwIfAborted()
    const results = await db.request().batch(script('check-bulk.sql'))
    const rules = results.recordsets[1]
    assert.equal(rules.length, 18)
    for (const rule of rules) assert.equal(rule.KetQua, 'OK', rule.QuyTac)

    const accounts = await db.request().batch(script('sample-accounts.sql'))
    assert.equal(accounts.recordset.length, 6)
    console.log('Bulk seed, 18 business rules and six demo accounts passed')
  } finally {
    await db.close()
  }
}

async function signIn(url, role) {
  let cookie = ''

  async function request(path, method = 'GET', body, expected = 200) {
    const result = await fetch(url + path, {
      method,
      headers: { cookie, 'Content-Type': 'application/json' },
      body: JSON.stringify(body),
      redirect: 'manual',
      signal: AbortSignal.any([shutdown.signal, AbortSignal.timeout(30000)])
    })
    assert.equal(result.status, expected, role + ' ' + method + ' ' + path + ' returned ' + result.status)

    const cookies = result.headers.getSetCookie()
    if (cookies.length) {
      cookie = cookies.map(function (value) {
        return value.split(';')[0]
      }).join('; ')
    }

    if (expected === 302) return result.headers.get('location')
    if (result.headers.get('content-type')?.includes('application/json')) return result.json()
    return result.text()
  }

  await request('/api/auth/login', 'POST', { email: role + '@fitlife.test', password: 'FitLife@2026' }, 204)
  const { user } = await request('/api/_auth/session')
  assert.equal(user.role, role)
  assert.equal(await request('/', 'GET', undefined, 302), roles[role])
  assert.match(await request(roles[role]), /FitLife Hub/)
  return { id: user.profileId, request }
}

async function testMember(member) {
  const path = '/api/members/' + member.id
  const overview = await member.request(path + '/overview')
  assert.equal(overview.member.id, member.id)
  const history = await member.request(path + '/history')
  const session = history.bookings.find(function (booking) {
    return booking.TrangThai === 'Đã hoàn thành' && booking.DiemDanhGia === null
  })
  if (!session) {
    console.log('No unrated completed sessions for the demo member')
    return
  }

  const rating = path + '/bookings/' + session.MaLH + '/rating'
  await member.request(rating, 'PUT', { score: 4 }, 204)
  await member.request(rating, 'PUT', { score: 5 }, 409)
  console.log('Member history, rating and duplicate rating rejection passed')
}

async function registerMember(reception, branch, today) {
  const details = {
    name: 'Test Member', gender: 'Khác', phone: '0900987654',
    nationalId: '555666777888', birthDate: '1995-01-01'
  }
  const profile = await reception.request('/api/members', 'POST', details, 201)
  const path = '/api/members/' + profile.MaHV
  const [match] = await reception.request('/api/members?phone=' + details.phone)
  assert.equal(match.MaHV, profile.MaHV)
  assert.equal((await reception.request(path + '/eligibility')).CoQuyen, false)
  const updated = await reception.request(path, 'PUT', { ...details, name: 'Updated Member' })
  assert.equal(updated.HoTen, 'Updated Member')

  const plans = await reception.request('/api/branches/' + branch.id + '/plans?memberId=' + profile.MaHV)
  const plan = plans.find(function (item) {
    return item.sessions && item.months === 3
  })
  const order = await reception.request('/api/invoices', 'POST', {
    memberId: profile.MaHV, branchId: branch.id, paymentMethod: 'Thẻ', discount: 0,
    kind: 'Gói dịch vụ', items: [{ planId: plan.id, startDate: today }]
  }, 201)
  const receipt = await reception.request('/api/invoices/' + order.MaHD)
  assert.equal(receipt.total, plan.price)
  assert.equal((await reception.request(path + '/eligibility')).CoQuyen, true)
  const paid = await reception.request(path)
  assert.equal(paid.TongChiTieu12T, plan.price)
  assert.equal(paid.DiemLoyalty, Math.floor(plan.price / 100000))
  assert.equal(paid.TenHang, 'Silver')
  console.log('Member registration, update, plan checkout and loyalty passed')
  return { memberId: profile.MaHV, invoiceId: order.MaHD, planId: plan.id, price: plan.price }
}

async function testGate(reception, branch, memberId, clock) {
  const path = '/api/members/' + memberId
  if (clock.now < branch.opens || clock.now >= branch.closes || clock.nextMinute >= branch.closes) {
    console.log('Gate test skipped outside opening hours or near closing time')
    return
  }

  const gate = { branchId: branch.id, device: 'Test' }
  await reception.request(path + '/check-ins', 'POST', gate, 204)
  await reception.request(path + '/check-ins', 'POST', gate, 409)
  await delay(1100)
  await reception.request(path + '/check-out', 'POST', undefined, 204)
  assert.ok((await reception.request(path + '/history')).visits[0].ThoiGianRa)
  console.log('Gate entry, duplicate rejection and exit passed')
}

async function testRetail({ sales, member, manager }, branch) {
  const base = '/api/branches/' + branch.id
  const stock = base + '/products?keyword='
  const [product] = await sales.request(stock)

  async function stockLevel() {
    const products = await sales.request(stock)
    const current = products.find(function (item) {
      return item.MaSP === product.MaSP
    })
    return current.SoLuongTon
  }

  const sale = await sales.request('/api/invoices', 'POST', {
    memberId: member.id, branchId: branch.id, paymentMethod: 'Thẻ', discount: 0,
    kind: 'Sản phẩm', items: [{ productId: product.MaSP, quantity: 2 }]
  }, 201)
  assert.equal((await sales.request('/api/invoices/' + sale.MaHD)).total, 2 * product.GiaBan)
  assert.equal((await member.request('/api/invoices')).items[0].id, sale.MaHD)
  assert.equal(await stockLevel(), product.SoLuongTon - 2)
  await manager.request(base + '/products/' + product.MaSP + '/adjustments', 'POST', { quantity: 2 }, 204)
  assert.equal(await stockLevel(), product.SoLuongTon)
  console.log('Retail, receipts, history and inventory passed')
  return 2 * product.GiaBan
}

async function testBooking({ reception, trainer }, branch, tomorrow, purchase) {
  const path = '/api/members/' + purchase.memberId
  const options = await reception.request(path + '/booking-options?branchId=' + branch.id + '&date=' + tomorrow)
  assert.equal(options.plans[0].invoiceId, purchase.invoiceId)
  const schedule = '/api/trainers/' + trainer.id
  const [slot] = await trainer.request(schedule + '/availability?date=' + tomorrow)
  const startsAt = tomorrow + 'T' + String(slot.GioTrong).padStart(2, '0') + ':00:00'
  const input = {
    memberId: purchase.memberId, invoiceId: purchase.invoiceId, planId: purchase.planId,
    branchId: branch.id, trainerId: trainer.id, startsAt
  }
  await reception.request('/api/bookings', 'POST', input, 204)
  await reception.request('/api/bookings', 'POST', input, 409)
  const [booking] = await reception.request(path + '/bookings')
  const sessions = await trainer.request(schedule + '/sessions?date=' + tomorrow)
  assert.ok(sessions.some(function (session) {
    return session.id === booking.id
  }))
  await trainer.request('/api/bookings/' + booking.id + '/completion', 'PUT', undefined, 409)
  await reception.request(path + '/bookings/' + booking.id + '/cancellation', 'PUT', undefined, 204)
  assert.deepEqual(await reception.request(path + '/bookings'), [])
  console.log('PT booking, teaching schedule and cancellation passed')
}

async function testReports({ manager, executive }, branch, today, tomorrow, total) {
  const base = '/api/branches/' + branch.id
  const period = '?from=' + today + '&to=' + tomorrow
  const [revenue] = await manager.request(base + '/revenue' + period)
  const company = await executive.request('/api/reports/revenue' + period)
  assert.equal(revenue.DoanhThu, total)
  assert.equal(company.find(function (row) {
    return row.MaCN === branch.id
  }).DoanhThu, revenue.DoanhThu)

  const followUp = await manager.request(base + '/member-follow-ups?expiringDays=7&absentDays=30')
  assert.ok(Array.isArray(followUp.expiring) && Array.isArray(followUp.inactive))

  await manager.request(base + '/overdue-visit-closures', 'POST')
  await executive.request('/api/membership-spending-refreshes', 'POST')
  assert.equal((await executive.request('/api/membership-spending-refreshes', 'POST')).updated, 0)
  console.log('Branch and company reports and maintenance passed')
}

async function testStaff(executive, branch, today) {
  const contact = { name: 'Test Staff', email: 'staff@example.test', phone: '0900812345' }
  const hire = await executive.request('/api/staff', 'POST', {
    ...contact, job: 'reception', branchId: branch.id, salary: 9000000,
    password: randomBytes(16).toString('hex')
  }, 201)
  const path = '/api/staff/' + hire.id
  const profile = path + '?month=' + today.slice(0, 7)
  await executive.request(path, 'PUT', { ...contact, name: 'Updated Staff' })
  await executive.request(path + '/salary', 'PUT', { salary: 9500000 }, 204)
  const { employee } = await executive.request(profile)
  assert.equal(employee.name, 'Updated Staff')
  assert.equal(employee.salary, 9500000)
  await executive.request(path, 'DELETE', undefined, 204)
  assert.equal((await executive.request(profile)).employee.active, false)
  console.log('Staff hiring, contact, salary and end of employment passed')
}

async function testCatalogAndTransfer(executive, branch, tomorrow) {
  const name = 'Test service'
  const service = await executive.request('/api/catalog/services', 'POST', { id: null, name })
  const catalog = await executive.request('/api/catalog')
  assert.ok(catalog.services.some(function (item) {
    return item.id === service.id && item.name === name
  }))

  const destination = catalog.branches.find(function (item) {
    return item.id !== branch.id
  })
  const hire = await executive.request('/api/staff', 'POST', {
    name: 'Test Trainer', email: 'trainer@example.test', phone: '0900812346',
    job: 'trainer', branchId: branch.id, salary: 12000000, password: randomBytes(16).toString('hex')
  }, 201)
  const path = '/api/staff/' + hire.id
  const transfer = { branchId: destination.id, startDate: tomorrow }
  await executive.request(path + '/transfers', 'POST', transfer, 204)
  const { assignments } = await executive.request(path + '?month=' + tomorrow.slice(0, 7))
  assert.ok(assignments.some(function (item) {
    return item.branchId === destination.id && item.starts === tomorrow
  }))
  console.log('Catalog update and staff transfer passed')
}

async function testServer(master) {
  const server = spawn(process.execPath, ['.output/server/index.mjs'], {
    env: {
      HOST: host, PORT: '0', NODE_ENV: 'production',
      FITLIFE_DB_NAME: database, FITLIFE_DB_PASSWORD: process.env.FITLIFE_DB_PASSWORD,
      NUXT_APP_SECRET: randomBytes(32).toString('hex')
    },
    stdio: ['ignore', 'pipe', 'inherit']
  })
  const lines = createInterface({ input: server.stdout })
  const exited = once(server, 'close')
  try {
    const signal = AbortSignal.any([shutdown.signal, AbortSignal.timeout(20000)])
    const [line] = await once(lines, 'line', { signal })
    assert.match(line, /^Listening on http:\/\/127\.0\.0\.1:\d+$/)
    const url = line.slice('Listening on '.length)
    const users = {}
    for (const role of Object.keys(roles)) users[role] = await signIn(url, role)
    console.log('Six role logins and landing pages passed')

    await testMember(users.member)
    const { branches } = await users.reception.request('/api/branches')
    const branch = branches[0]
    const time = await master.request().query(`
      SELECT CONVERT(char(10), GETDATE(), 23) AS today,
             CONVERT(char(10), DATEADD(day, 1, GETDATE()), 23) AS tomorrow,
             CONVERT(char(5), GETDATE(), 108) AS now,
             CONVERT(char(5), DATEADD(minute, 1, GETDATE()), 108) AS nextMinute
    `)
    const clock = time.recordset[0]
    const { today, tomorrow } = clock
    const purchase = await registerMember(users.reception, branch, today)
    await testGate(users.reception, branch, purchase.memberId, clock)
    const retail = await testRetail(users, branch)
    await testBooking(users, branch, tomorrow, purchase)
    await testReports(users, branch, today, tomorrow, purchase.price + retail)
    await testStaff(users.executive, branch, today)
    await testCatalogAndTransfer(users.executive, branch, tomorrow)

    for (const user of Object.values(users)) {
      await user.request('/api/_auth/session', 'DELETE')
      assert.equal(await user.request('/', 'GET', undefined, 302), '/login')
    }
    console.log('All six roles signed out')
  } finally {
    server.kill()
    await exited
    lines.close()
  }
}

execFileSync('npm', ['run', 'build'], { stdio: 'inherit' })
process.loadEnvFile('.env.sqlserver')
for (const signal of ['SIGINT', 'SIGTERM', 'SIGHUP']) {
  process.on(signal, function () {
    shutdown.abort(new Error('Interrupted by ' + signal))
  })
}

const master = await connect('master')
try {
  await master.request().batch('CREATE DATABASE [' + database + ']')
  try {
    console.log('Created temporary database ' + database)
    await prepareDatabase()
    shutdown.signal.throwIfAborted()
    await testServer(master)
  } finally {
    await master.request().batch(`
      ALTER DATABASE [${database}] SET SINGLE_USER WITH ROLLBACK IMMEDIATE
      DROP DATABASE [${database}]
    `)
    console.log('Removed temporary database ' + database)
  }
} finally {
  await master.close()
}
