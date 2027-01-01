%dw 2.0
output application/json
import pickRandom, randomIntWithBase from mocks::helpers::RandomHelpers
import FIRST_NAMES, LAST_NAMES from mocks::constants::DataConstants

var today = now() as Date
var employeeCount = (vars.employeeCount default 5000) as Number
// Generate an age-based period from a minimum and maximum year
fun agePeriod(base: Number, top: Number) =
	(("P" ++ (randomIntWithBase(base, top) as String) ++ "Y") as Period)
---
1 to employeeCount map (value, index) -> {
	id: index + 1,
	name: pickRandom(FIRST_NAMES),
	lastName: pickRandom(LAST_NAMES),
	birthDate: (today - agePeriod(18, 65)) as Date,
	hireDate: (today - agePeriod(1, 35)) as Date,
	// Generate a random number of vacations with random start dates and days taken
	vacations: 1 to randomIntWithBase(1, 5) map (vacationIndex) -> {
		startDate: (today - (("P" ++ (randomIntWithBase(0, 5) as String) ++ "Y") as Period)) as Date,
		daysTaken: randomIntWithBase(1, 14)
	}
}
