export function memberSaveError(error: unknown) {
  const failure = error as { statusCode?: number, data?: { message?: string } }
  if (failure.statusCode === 409)
    return failure.data?.message || 'Check whether the phone number, citizen ID, or email is already in use.'
  if (failure.statusCode === 404) return 'Member not found.'
  return 'Unable to save the member details. Please try again.'
}
