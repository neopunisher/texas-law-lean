import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `cases/tex-1972-mccrary-v-city-of-odessa-1709352/case.md`, formalized. -/

namespace Cases.C1709352

#date "the accident happened" (date 1966 5 23)

/-- Sixty days allowed; notice after fifty-one weeks, all of them while a minor. -/
def notice : Notice := { daysAllowed := 60, daysTaken := 357, daysAsMinor := 357 }

#rules notice

#claim "The charter notice period does not bar the minor's claim" : noticeBars notice = false

#rejected "The claim against the City is barred for late notice (court of civil appeals)" :
  noticeBars notice = true

end Cases.C1709352
