import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1769716

#date "San Marcos adopted its rate ordinance" (date 1972 12 19)

/-- A city rate ordinance reaching LCRA, against § 8 of the LCRA Act: a statute
on the same subject that says nothing about city regulation, both of which can
be obeyed. -/
def rateOrdinance : Ordinance := { statuteOnSameSubject := true }

#rules rateOrdinance

#claim "San Marcos may regulate LCRA's rates: the ordinance is not inconsistent with the general law" :
  ordinanceValid rateOrdinance = true

#rejected "Trial court: San Marcos has no jurisdiction over LCRA's rates" :
  ordinanceValid rateOrdinance = false

end Cases.C1769716
