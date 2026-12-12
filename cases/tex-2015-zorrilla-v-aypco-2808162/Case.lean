import TxLaw.Cases.Harness
import TxLaw.Rules.CP.ExemplaryDamagesCap
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.ExemplaryDamagesCap

/-! The facts of `cases/tex-2015-zorrilla-v-aypco-2808162/case.md`, formalized. -/

namespace Cases.C2808162

#date "the construction work was invoiced" (date 2007 5 1)

/-- $56,654.15 in economic damages; no cap-lifting conduct. -/
def fraud : Claim := { findings := { economic := 56_654_15 } }

#rules fraud

#claim "The cap on exemplary damages is $200,000" : limit fraud = some 200_000_00

#claim "The $250,000 award is capped at $200,000" : limited fraud 250_000_00 = 200_000_00

#rejected "Court of appeals: the $250,000 award stands" : withinLimit fraud 250_000_00 = true

end Cases.C2808162
