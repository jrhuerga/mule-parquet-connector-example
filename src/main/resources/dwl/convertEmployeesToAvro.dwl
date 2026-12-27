%dw 2.0
output application/avro
schemaUrl = "avro/employees.avsc"
---
payload map (employee) -> {
	id: employee.id,
	name: employee.name,
	lastName: employee.lastName,
	birthDate: employee.birthDate as Date,
	hireDate: employee.hireDate as Date,
	vacations: employee.vacations map (vacation) -> {
		startDate: vacation.startDate as Date,
		daysTaken: vacation.daysTaken
	}
}
