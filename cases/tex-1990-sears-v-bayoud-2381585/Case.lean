import TxLaw.Cases.Harness
import TxLaw.Rules.CN.OfficeQualifications
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1990-sears-v-bayoud-2381585/case.md`, formalized. -/

namespace Cases.C2381585

open TxLaw.Rules.CN.OfficeQualifications

#date "the Court decided McCorkle's eligibility" (date 1990 2 14)

/-- McCorkle on election day, 6 November 1990. -/
def mccorkle : Person :=
  { ageAtElection := 40, licensed := true, stateYears := 10,
    career := List.replicate 9 { practicing := true } }

#rules mccorkle

#claim "McCorkle lacks ten years as a practicing lawyer at the time of the election" :
  Supreme.b4 mccorkle = false

#claim "McCorkle is ineligible for the Supreme Court in the 1990 election" :
  supremeCourt .election mccorkle = false

#claim "Control: with a tenth year of practice by election day he would be eligible" :
  supremeCourt .election
    { mccorkle with career := List.replicate 10 { practicing := true } } = true

end Cases.C2381585
