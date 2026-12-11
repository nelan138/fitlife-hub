import { employmentStaffId, getEmploymentForm } from '../../utils/employment.js'

export default defineEventHandler(event => getEmploymentForm(event, employmentStaffId(event)))
