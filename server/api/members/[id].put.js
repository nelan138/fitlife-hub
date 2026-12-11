import { memberRouteId, saveMemberRecord } from '../../utils/member-record.js'

export default defineEventHandler(event => saveMemberRecord(event, memberRouteId(event)))
