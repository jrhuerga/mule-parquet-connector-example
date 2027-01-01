%dw 2.0
output application/json

var schema = vars.parquetSchema default {}
var fields = (schema.fields default []) as Array<Object>
var employeeFields = fields map ((field) -> field.name)
var birthDateField = (fields filter ((field) -> field.name == "birthDate"))[0] default {}
var vacationsField = (fields filter ((field) -> field.name == "vacations"))[0] default {}
var vacationType = vacationsField."type" default {}
var vacationItems = vacationType.items default {}
var vacationFields = (vacationItems.fields default []) as Array<Object>
var vacationFieldNames = vacationFields map ((field) -> field.name)
var missingEmployeeFields = ["id", "name", "lastName", "birthDate", "hireDate", "vacations"]
	filter ((name) -> !(employeeFields contains name))
var missingVacationFields = ["startDate", "daysTaken"]
	filter ((name) -> !(vacationFieldNames contains name))
var birthDateValid = (birthDateField."type"."logicalType" default "") == "date"
var startDateField = (vacationFields filter ((field) -> field.name == "startDate"))[0] default {}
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
