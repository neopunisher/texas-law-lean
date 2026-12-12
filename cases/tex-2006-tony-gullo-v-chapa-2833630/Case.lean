import TxLaw.Cases.Harness
import TxLaw.Rules.BC.DtpaDamagesAndNotice
import TxLaw.Rules.CP.ExemplaryDamagesCap
import TxLaw.Rules.BC.DtpaStateEnforcementPenalties
open TxLaw.Rules TxLaw.Cases

/-! Tony Gullo Motors I, L.P. v. Chapa, 212 S.W.3d 299 (Tex. 2006).
The facts of `case.md`, formalized. -/

namespace Cases.C2833630

#date "the sale of the 2002 Highlander (day not stated)" (date 2002 1 1)

/-- $7,213 difference in value, $21,639 mental anguish, knowing violation. -/
def dtpa : BC.DtpaDamagesAndNotice.Findings :=
  { economic := 7_213_00, mentalAnguish := 21_639_00, state := .knowing }

/-- The fraud claim, for the exemplary damages cap. -/
def fraud : CP.ExemplaryDamagesCap.Claim :=
  { findings := { economic := 7_213_00, noneconomic := 21_639_00 } }

/-- One violation, as the State would count "a case like this". -/
def state : BC.DtpaStateEnforcementPenalties.PenaltyFacts := { violations := 1 }

#rules dtpa

#rules fraud

#rules state

#claim "DTPA: economic damages and mental anguish, $28,852 together" :
  BC.DtpaDamagesAndNotice.b1Actual dtpa = 7_213_00 + 21_639_00

#claim "DTPA additional damages capped at $21,639, three times economic damages" :
  BC.DtpaDamagesAndNotice.additional dtpa = 21_639_00

#claim "Fraud exemplary damages capped at $200,000" :
  CP.ExemplaryDamagesCap.limit fraud = some 200_000_00

#claim "Attorney general could collect not more than $20,000 as a civil penalty" :
  BC.DtpaStateEnforcementPenalties.c1Max state = 20_000_00

end Cases.C2833630
