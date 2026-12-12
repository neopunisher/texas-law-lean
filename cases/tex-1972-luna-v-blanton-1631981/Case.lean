import TxLaw.Cases.Harness
import TxLaw.Rules.CN.OfficeQualifications
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1631981

open TxLaw.Rules.CN.OfficeQualifications

#date "the general election" (date 1972 11 7)

/-- Completed years in District 16 on election day, from the move on or about
6 November 1971. -/
def districtYears : Nat := (day 1972 11 7 - day 1971 11 6) / 365

#claim "Blanton met the district residence of art. III § 6" :
  Senate.district districtYears = true

end Cases.C1631981
