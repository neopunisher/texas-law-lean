import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1571832

#date "the warrant was issued under the ordinance" (date 1975 8 1)

/-- Hurst ordinance § 12C-3 (additional temporary municipal judges) against
art. 1196(a) ("presided over by a judge"): a statute on the same subject that
does not in terms forbid more judges, and a permissive ordinance. The court read
the statute to provide one judge, so the ordinance allowed what it ruled out. -/
def hurst12C3 : Ordinance := { statuteOnSameSubject := true, authorizesWhatLawForbids := true }

#rules hurst12C3

#claim "Hurst ordinance § 12C-3 is void as inconsistent with art. 1196(a) (art. XI § 5)" :
  ordinanceValid hurst12C3 = false

end Cases.C1571832
