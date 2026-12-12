import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! Beasley v. State (Tex. Crim. App. September 15, 1982). See case.md. -/

namespace Cases.C2451560

open TxLaw.Rules.CR.StatementsAndSuppression

#date "the evidence was obtained (the confessions)" (date 1978 10 28)
def detained : Day := date 1978 10 25
def confessed : Day := date 1978 10 28

/-- The detention of 25 October 1978: officers answering a "suspicious people"
call held the two men by their legally parked, broken-down pickup. No warrant, no
consent, no traffic violation, no offense seen, and the State never asserted any
particular facts pointing to a crime. -/
def detention : Evidence :=
  { act := .stop, warrant := none, consent := false, sawTrafficViolation := false,
    offenseInView := false, specificFacts := false }

/-- The written confessions of 28 October 1978, reached through that detention:
about three days in jail between, Miranda warnings, and no evidence of any
intervening event. The officers set out "on a patently investigatory mission". -/
def confessions : Evidence :=
  { detention with interveningEvent := false, flagrantMisconduct := true,
                   independentSource := false }

#rules detention detained
#rules confessions confessed

#claim "The warrantless detention was a violation" :
  violation detention = true

#claim "The confessions, though voluntary, are excluded: nothing shown breaks the taint of the illegal arrests" :
  excludedOn confessed confessions = true

#rejected "Trial court: the confessions are admitted in evidence" :
  excludedOn confessed confessions = false

end Cases.C2451560
