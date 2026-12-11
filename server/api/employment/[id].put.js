import { employmentStaffId, saveEmployment } from '../../utils/employment.js'

export default defineEventHandler(event => saveEmployment(event, employmentStaffId(event)))
