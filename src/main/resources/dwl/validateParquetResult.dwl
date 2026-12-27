%dw 2.0
output application/json

// Original employee records.
var original = (vars.originalEmployees default []) as Array<Object>
// Records read back from Parquet.
var readResult = (vars.parquetResult default []) as Array<Object>
// Number of original records.
var originalCount = sizeOf(original)
// Number of records read back.
var readCount = sizeOf(readResult)
// Required fields for an employee.
var requiredEmployeeFields = ["id", "name", "lastName", "birthDate", "hireDate", "vacations"]
// First read-back employee.
var actualEmployee = if (readCount > 0) readResult[0] else {}
// Employee fields absent from the result.
var missingEmployeeFields =
	requiredEmployeeFields filter ((fieldName) -> actualEmployee[fieldName] == null)
// First vacation in the actual employee.
var actualVacation =
	if (sizeOf(actualEmployee.vacations default []) > 0) actualEmployee.vacations[0] else {}
// Required fields for a vacation.
var requiredVacationFields = ["startDate", "daysTaken"]
// Vacation fields absent from the result.
var missingVacationFields =
	requiredVacationFields filter ((fieldName) -> actualVacation[fieldName] == null)
// Whether the returned schema is valid.
var schemaValid = readCount > 0 and sizeOf(missingEmployeeFields) == 0
	and sizeOf(missingVacationFields) == 0
// Converts numeric epochs or Date values to dates.
fun asDate(value) =
	if (value is Number)
		|1970-01-01| + (("P" ++ (value as String) ++ "D") as Period)
	else value as Date
// Totals vacation days across employees.
fun vacationDays(employees: Array<Object>) =
	sum(employees map ((employee) ->
		sum(((employee.vacations default []) as Array<Object>) map ((vacation) -> vacation.daysTaken as Number))
	))
// Total vacation days in original records.
var originalVacationDays = vacationDays(original)
// Total vacation days in read-back records.
var readVacationDays = vacationDays(readResult)
// Current date for tenure calculations.
var today = now() as Date
// Average tenure of original employees.
var originalAverageTenure = avg(
	if (originalCount > 0)
		original map ((employee) -> daysBetween(asDate(employee.hireDate), today) / 365.25)
	else [0]
)
// Average tenure of read-back employees.
var readAverageTenure = avg(
	if (readCount > 0)
		readResult map ((employee) -> daysBetween(asDate(employee.hireDate), today) / 365.25)
	else [0]
)
---
{
	status: if (originalCount == readCount
		and schemaValid
		and originalVacationDays == readVacationDays
		and originalAverageTenure - readAverageTenure < 0.001
		and readAverageTenure - originalAverageTenure < 0.001
	) "PASS" else "FAIL",
	resultKind: vars.parquetResultKind,
	returnedRecordShape: {
		status: if (schemaValid) "PASS" else "FAIL",
		missingEmployeeFields: missingEmployeeFields,
		missingVacationFields: missingVacationFields
	},
	expected: {
		employeeCount: originalCount,
		vacationDays: originalVacationDays,
		averageTenureYears: originalAverageTenure
	},
	actual: {
		employeeCount: readCount,
		vacationDays: readVacationDays,
		averageTenureYears: readAverageTenure
	},
	differences: {
		employeeCount: readCount - originalCount,
		vacationDays: readVacationDays - originalVacationDays,
		averageTenureYears: readAverageTenure - originalAverageTenure
	}
}
