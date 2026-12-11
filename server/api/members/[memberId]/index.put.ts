export default defineClubRoute(['reception'], function (event) {
  return saveMemberProfile(event, routeId(event, 'memberId'))
})
