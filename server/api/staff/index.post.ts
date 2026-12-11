import { staffHire } from '#shared/staff-input'

export default defineClubRoute(['executive'], async function (event) {
  const input = staffHire.parse(await readBody(event))
  const employee = await saveStaff(null, input)
  setResponseStatus(event, 201)
  return employee
})
