import type { z } from 'zod'
import type { memberProfileInput } from '../member-profile-input'

export type MemberLookupQuery
  = | { memberId: string, phone?: never, citizenId?: never }
    | { memberId?: never, phone: string, citizenId?: never }
    | { memberId?: never, phone?: never, citizenId: string }

export type MemberLookupResult = {
  MaHV: number
  HoTen: string
  SDT: string
  CCCD: string
  TenHang: string | null
  DiemLoyalty: number
  TongChiTieu12T: number
}

export type MemberProfileInput = z.input<typeof memberProfileInput>

export type MemberProfile = MemberLookupResult & {
  Email: string | null
  GioiTinh: MemberProfileInput['gender']
  NgaySinh: string
  NgayDangKy: string
  CoTaiKhoan: boolean
}
