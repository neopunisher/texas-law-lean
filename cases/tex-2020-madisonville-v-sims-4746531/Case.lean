import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2020-madisonville-v-sims-4746531/case.md`, formalized. -/

namespace Cases.C4746531

#date "the Supreme Court ruled" (date 2020 4 17)

/-- § 554.005: "must sue" within 90 days. -/
def deadline : Requirement := { inStatute := true, required := true, dueBeforeSuit := true }

#rules deadline

#claim "The Whistleblower Act's 90-day filing deadline is jurisdictional" :
  jurisdictional deadline true (date 2020 4 17) = true

#rejected "Court of appeals: the filing deadline is not jurisdictional" :
  jurisdictional deadline true (date 2020 4 17) = false

end Cases.C4746531
