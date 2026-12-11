import sql from 'mssql'
import { memberProfileInput } from '#shared/member-profile-input'
import type { MemberProfile } from '#shared/types/member'

export async function saveMemberProfile(event: Parameters<typeof readBody>[0], memberId: number | null) {
  if (getHeader(event, 'content-type')?.split(';')[0]?.trim().toLowerCase() !== 'application/json')
    throw createError({ statusCode: 415, statusMessage: 'Send member details as JSON' })

  const input = memberProfileInput.parse(await readBody(event))
  const hash = input.password ? await hashPassword(input.password) : null

  return inClubTransaction(async function (transaction) {
    const result = await transaction.request()
      .input('MaHV', sql.Int, memberId)
      .input('HoTen', sql.NVarChar(100), input.name)
      .input('SDT', sql.Char(10), input.phone)
      .input('CCCD', sql.Char(12), input.nationalId)
      .input('GioiTinh', sql.NVarChar(5), input.gender)
      .input('NgaySinh', sql.Date, input.birthDate)
      .input('Email', sql.VarChar(100), input.email ?? null)
      .input('MatKhauHash', sql.VarChar(255), hash)
      .execute<MemberProfile>('dbo.sp_LuuHoiVien')

    const profile = result.recordset?.[0]
    if (!profile) throw createError({ statusCode: 404, statusMessage: 'Member not found' })
    return profile
  })
}
