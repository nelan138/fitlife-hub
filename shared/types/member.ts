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
