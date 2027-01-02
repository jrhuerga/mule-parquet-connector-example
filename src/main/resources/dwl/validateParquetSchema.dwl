%dw 2.0
output application/json

// The returned Parquet schema.
var schema = vars.parquetSchema default {}
// Top-level employee fields.
var fields = (schema.fields default []) as Array<Object>
var employeeFields = fields map ((field) -> field.name)
// Birth date employee field.
var birthDateField = (fields filter ((field) -> field.name == "birthDate"))[0] default {}
// Vacations nested employee field.
var vacationsField = (fields filter ((field) -> field.name == "vacations"))[0] default {}
var vacationType = vacationsField."type" default {}
var vacationItems = vacationType.items default {}
// Fields inside each vacation item.
var vacationFields = (vacationItems.fields default []) as Array<Object>
var vacationFieldNames = vacationFields map ((field) -> field.name)
// Employee fields absent from the returned schema.
var missingEmployeeFields = ["id", "name", "lastName", "birthDate", "hireDate", "vacations"]
	filter ((name) -> !(employeeFields contains name))
// Vacation fields absent from the returned schema.
var missingVacationFields = ["startDate", "daysTaken"]
	filter ((name) -> !(vacationFieldNames contains name))
// Whether birthDate is represented as a date logical type.
var birthDateValid = (birthDateField."type"."logicalType" default "") == "date"
// Start date field inside the vacation item.
var startDateField = (vacationFields filter ((field) -> field.name == "startDate"))[0] default {}
// Whether startDate is represented as a date logical type.
var startDateValid = (startDateField."type"."logicalType" default "") == "date"
---
{
	status: if (schema != null
		and sizeOf(missingEmployeeFields) == 0
		and sizeOf(missingVacationFields) == 0
		and birthDateValid
		and startDateValid
	) "PASS" else "FAIL",
	recordName: schema.name default null,
	employeeFields: employeeFields,
	missingEmployeeFields: missingEmployeeFields,
	vacationFields: vacationFieldNames,
	missingVacationFields: missingVacationFields,
	birthDateLogicalType: birthDateField."type"."logicalType" default null,
	startDateLogicalType: startDateField."type"."logicalType" default null
}
