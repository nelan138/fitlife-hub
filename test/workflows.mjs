import assert from 'node:assert/strict'
import { randomUUID } from 'node:crypto'
import { setTimeout as delay } from 'node:timers/promises'

const base = process.env.FITLIFE_TEST_URL
const expectedDatabase = process.env.FITLIFE_TEST_DATABASE
assert.match(expectedDatabase ?? '', /^FitLifeHub(?:Test|QA)_\d+/)
const health = await fetch(base + '/api/health/db').then(response => response.json())
assert.equal(health.database, expectedDatabase, 'Workflow tests require the designated disposable database.')

async function request(cookie, path, { method = 'GET', body, status = 200 } = {}) {
  const response = await fetch(base + '/api/' + path, {
    method,
    headers: { 'content-type': 'application/json', 'origin': base, cookie },
    body: body === undefined ? undefined : JSON.stringify(body)
  })
  const data = await response.json()
  assert.equal(response.status, status, method + ' ' + path + ' ' + (data?.statusMessage ?? ''))
  return data
}

async function signIn(email, password = 'FitLifeDemo2026!') {
  const result = await fetch(base + '/api/auth/login', {
    method: 'POST',
    headers: { 'content-type': 'application/json', 'origin': base },
    body: JSON.stringify({ email, password })
  })
  assert.equal(result.status, 200, 'Sign in ' + email)
  const cookie = result.headers.getSetCookie().map(value => value.split(';')[0]).join('; ')
  const session = await request(cookie, '_auth/session')
  assert.ok(session.user?.profileId)
  return { cookie, ...session.user }
}

const [member, desk, trainer, sales, manager, exec] = await Promise.all(
  ['member', 'reception', 'trainer', 'sales', 'manager', 'executive'].map(role => signIn(role + '@fitlife.test'))
)
const get = (actor, path, status = 200) => request(actor.cookie, path, { status })
const post = (actor, path, body, status = 200) => request(actor.cookie, path, { method: 'POST', body, status })
await request('', 'member/dashboard', { status: 401 })
await get(sales, 'reporting/company', 403)
await get(member, 'members', 403)
await get(desk, 'catalog', 403)
const dashboard = await get(member, 'member/dashboard')
assert.equal(dashboard.member.id, member.profileId)
assert.ok(dashboard.plans.length && dashboard.sessions.length)
const directory = await get(member, 'catalog')
assert.equal(directory.branches.length, 12)
assert.ok(directory.plans.length >= 12 && directory.tiers.length === 0)

const newContact = {
  name: 'Workflow member', phone: '0988123456', nationalId: '007000123456', email: 'workflow@fitlife.test',
  gender: 'Khác', birthDate: '2000-06-08', password: 'TestClubPassword!123'
}
const { id } = await post(desk, 'members', newContact)
const enrolled = await signIn(newContact.email, newContact.password)
assert.equal(enrolled.profileId, id)
assert.equal((await get(desk, 'members?q=' + newContact.nationalId))[0].id, id)
await request(desk.cookie, 'members/' + id, { method: 'PUT', body: { ...newContact, name: 'Updated member', password: '' } })
assert.equal((await get(desk, 'members/' + id)).member.name, 'Updated member')
await post(desk, 'members', newContact, 409)

const plans = await get(desk, 'commerce/catalog?kind=plan&memberId=' + id)
const pt = plans.items.find(item => item.sessions > 0)
assert.ok(pt)
const planBody = {
  kind: 'plan', memberId: id, payment: 'card', discount: 0, requestId: randomUUID(),
  lines: [{ id: pt.id, quantity: 1, quotedPrice: pt.price, starts: plans.branch.today }]
}
const planReceipt = await post(desk, 'commerce/checkout', planBody)
assert.equal(planReceipt.total, pt.price)
assert.equal((await post(desk, 'commerce/checkout', planBody)).id, planReceipt.id)
assert.ok((await get(enrolled, 'member/dashboard')).plans.length)
const afterPlan = await get(enrolled, 'member/dashboard')
assert.equal(afterPlan.member.points, Math.floor(pt.price / 100000))
const invoices = await get(enrolled, 'catalog/invoices')
assert.deepEqual(invoices.rows.map(row => row.id), [planReceipt.id])
assert.equal((await get(enrolled, 'commerce/invoices/' + planReceipt.id)).memberId, id)
const anotherReceipt = await fetch(base + '/api/commerce/invoices/' + planReceipt.id, { headers: { cookie: member.cookie } })
assert.ok([403, 404, 409].includes(anotherReceipt.status))

const tomorrow = new Date(plans.branch.today + 'T00:00:00Z')
tomorrow.setUTCDate(tomorrow.getUTCDate() + 1)
const day = tomorrow.toISOString().slice(0, 10)
const available = await get(enrolled, 'training/availability?branchId=' + plans.branch.id + '&day=' + day)
const slot = available.slots.find(row => row.trainerId === trainer.profileId)
const credit = available.plans[0]
assert.ok(slot && credit)
const reservation = {
  branchId: plans.branch.id, day, trainerId: slot.trainerId, hour: slot.slotHour,
  invoiceId: credit.invoiceId, planId: credit.planId
}
await post(enrolled, 'training/bookings', reservation)
await post(enrolled, 'training/bookings', reservation, 409)
const bookings = await get(desk, 'training/bookings?memberId=' + id)
assert.equal(bookings.length, 1)
await post(desk, 'training/bookings/' + bookings[0].id + '/cancel', { memberId: id })
assert.equal((await get(enrolled, 'training/bookings')).length, 0)
const teaching = await get(trainer, 'training/teaching')
const past = teaching.find(session => session.canComplete)
assert.ok(past)
await post(trainer, 'training/bookings/' + past.id + '/complete', {})
await post(member, 'training/bookings/' + past.id + '/rate', { rating: 4 })
await post(member, 'training/bookings/' + past.id + '/rate', { rating: 1 }, 409)

const stock = await get(sales, 'commerce/inventory')
const product = stock.items.find(item => item.stock >= 2)
assert.ok(product)
const retailBody = {
  kind: 'retail', memberId: id, payment: 'cash', discount: 1000, requestId: randomUUID(),
  lines: [{ id: product.id, quantity: 2, quotedPrice: product.price }]
}
const receipt = await post(sales, 'commerce/checkout', retailBody)
assert.equal(receipt.total, product.price * 2 - 1000)
assert.equal((await post(sales, 'commerce/checkout', retailBody)).id, receipt.id)
assert.equal((await get(sales, 'commerce/inventory')).items.find(item => item.id === product.id).stock, product.stock - 2)
await post(manager, 'commerce/inventory', { productId: product.id, kind: 'receive', delta: 2, requestId: randomUUID() })
assert.equal((await get(sales, 'commerce/inventory')).items.find(item => item.id === product.id).stock, product.stock)

const branch = await get(manager, 'reporting/branch?period=day')
assert.ok(branch.totals.revenue >= receipt.total + pt.price)
const company = await get(exec, 'reporting/company?period=quarter')
assert.equal(company.branches.length, 12)
assert.ok(company.tiers.length)
const followUp = await get(manager, 'reporting/follow-up')
assert.ok(followUp.expiring.length && followUp.inactive.length)
const profile = await get(exec, 'reporting/staff/' + trainer.profileId)
assert.ok(profile.overall.sessions > 0 && profile.earnings.length)
await post(exec, 'reporting/staff/' + trainer.profileId + '/salary', { salary: 13000000 })
assert.equal((await get(trainer, 'reporting/staff/' + trainer.profileId)).employee.salary, 13000000)
await post(exec, 'reporting/staff/' + trainer.profileId + '/transfer', { branchId: profile.destinations[0].id }, 409)
const transferable = (await get(exec, 'reporting/staff')).employees.find(person =>
  person.jobTitle === 'HLV' && person.branchId === plans.branch.id && person.id !== trainer.profileId)
assert.ok(transferable)
await post(exec, 'reporting/staff/' + transferable.id + '/transfer', { branchId: profile.destinations[0].id })
assert.ok((await get(exec, 'reporting/staff/' + transferable.id)).assignments.length >= 2)
await get(manager, 'reporting/staff/' + transferable.id, 404)

const catalog = await get(exec, 'catalog')
const homeClub = catalog.branches.find(branch => branch.id === plans.branch.id)
assert.ok(homeClub)
const edited = { ...homeClub, address: 'Workflow test address' }
await post(exec, 'catalog/branches', edited)
assert.equal((await get(member, 'catalog')).branches.find(branch => branch.id === edited.id).address, edited.address)
const service = await post(exec, 'catalog/services', { name: 'Workflow service' })
await post(exec, 'catalog/plans', { name: 'Workflow plan', branchId: edited.id, serviceId: service.id, months: 6, price: 1200000 })
const local = await get(enrolled, 'catalog')
assert.ok(local.plans.find(plan => plan.name === 'Workflow plan'))
await post(exec, 'catalog/tiers', { name: 'Gold', threshold: 2400000 }, 409)
const item = catalog.products.find(item => item.id === product.id)
const customPrice = catalog.prices.find(row => row.productId === item.id && row.price !== item.price)
assert.ok(customPrice)
await post(exec, 'catalog/products', { ...item, price: item.price + 500 })
assert.equal((await get(sales, 'commerce/inventory')).items.find(row => row.id === item.id).price, item.price + 500)
assert.equal((await get(exec, 'catalog')).prices.find(row => row.productId === item.id && row.branchId === customPrice.branchId).price, customPrice.price)
assert.equal((await get(enrolled, 'commerce/invoices/' + receipt.id)).lines[0].price, item.price)

const hire = {
  name: 'Workflow employee', email: 'workflow-employee@fitlife.test', phone: '0977001112',
  password: 'HireWorkflowPass123!', job: 'sales', salary: 9500000, branchId: edited.id, requestId: randomUUID()
}
const hired = await post(exec, 'employment', hire)
assert.equal((await post(exec, 'employment', hire)).id, hired.id)
const staff = await signIn(hire.email, hire.password)
assert.equal(staff.profileId, hired.id)
assert.equal(staff.role, 'sales')
await request(exec.cookie, 'employment/' + hired.id, {
  method: 'PUT', body: { name: 'Updated employee', phone: hire.phone, email: hire.email }
})
assert.equal((await get(exec, 'employment/' + hired.id)).employee.name, 'Updated employee')
await request(exec.cookie, 'employment/' + trainer.profileId, { method: 'DELETE', body: { confirm: true }, status: 409 })
await request(exec.cookie, 'employment/' + exec.profileId, { method: 'DELETE', body: { confirm: true }, status: 409 })
await request(exec.cookie, 'employment/' + hired.id, { method: 'DELETE', body: { confirm: true } })
await get(staff, 'commerce/inventory', 401)
assert.equal((await get(staff, '_auth/session')).user, undefined)
await request('', 'auth/login', { method: 'POST', body: { email: hire.email, password: hire.password }, status: 401 })
assert.equal((await get(exec, 'reporting/staff/' + hired.id)).employee.active, false)

const gate = { branchId: homeClub.id, gate: 'G02', cardId: enrolled.profileId, direction: 'entry' }
await post(enrolled, 'training/gate', { ...gate, cardId: member.profileId }, 409)
const clubClock = new Intl.DateTimeFormat('en-GB', { timeZone: 'Asia/Ho_Chi_Minh', hour: '2-digit', minute: '2-digit', hourCycle: 'h23' }).format(new Date())
if (clubClock >= homeClub.opens && clubClock < homeClub.closes) {
  const scan = await post(enrolled, 'training/gate', gate)
  assert.equal(scan.direction, 'entry')
  await post(enrolled, 'training/gate', gate, 409)
  assert.equal((await get(enrolled, 'training/gate')).visit.branchId, homeClub.id)
  // The physical gate log stores whole seconds and requires exit to follow entry.
  await delay(1000)
  await post(enrolled, 'training/gate', { ...gate, direction: 'exit' })
  assert.equal((await get(enrolled, 'training/gate')).visit, null)
  assert.ok((await get(desk, 'training/visits')).visits.some(visit => visit.memberId === enrolled.profileId))
} else {
  await post(enrolled, 'training/gate', gate, 409)
  assert.equal((await get(enrolled, 'training/gate')).visit, null)
}
console.log('Six-role workflow checks passed.')
