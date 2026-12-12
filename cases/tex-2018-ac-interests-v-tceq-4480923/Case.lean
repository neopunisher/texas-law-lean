import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2018-ac-interests-v-tceq-4480923/case.md`, formalized. -/

namespace Cases.C4480923

#date "the Supreme Court ruled" (date 2018 3 23)

/-- § 382.032(b): petition within 30 days of the decision. -/
def filingDeadline : Requirement :=
  { inStatute := true, required := true, dueBeforeSuit := true }

/-- § 382.032(c): citation served within 30 days after filing. -/
def serviceDeadline : Requirement :=
  { inStatute := true, required := true, dueBeforeSuit := false }

#rules filingDeadline
#rules serviceDeadline

#claim "The 30-day filing deadline is jurisdictional against the Commission" :
  jurisdictional filingDeadline true (date 2018 3 23) = true

#claim "Missing the service-of-citation deadline does not deprive the court of jurisdiction" :
  jurisdictional serviceDeadline true (date 2018 3 23) = false

end Cases.C4480923
