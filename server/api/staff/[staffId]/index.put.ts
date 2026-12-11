import { staffContact } from '#shared/staff-input'

export default defineClubRoute(['executive'], async function (event) {
  return saveStaff(routeId(event, 'staffId'), staffContact.parse(await readBody(event)))
})
