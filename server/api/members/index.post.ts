export default defineClubRoute(['reception'], async function (event) {
  const member = await saveMemberProfile(event, null)
  setResponseStatus(event, 201)
  return member
})
