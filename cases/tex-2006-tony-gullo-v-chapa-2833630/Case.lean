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

/-- The sale; the DTPA claim accrued after 1 September 1995. -/
def accrued : Day := date 2002 1 1
/-- Filing day not stated; any day gives the same text for a claim accrued then. -/
def filed : Day := date 2002 1 1

#rules dtpa accrued filed

#rules fraud

#rules state

#claim "DTPA: economic damages and mental anguish, $28,852 together" :
  BC.DtpaDamagesAndNotice.b1Actual dtpa = 7_213_00 + 21_639_00

#disputed "DTPA additional damages capped at $21,639, three times economic damages"
  "§ 17.50(b)(1) lets the trier of fact award 'not more than three times the amount of economic damages', and § 17.50(h) calls that 'a total of not more than three times actual damages, in accordance with that subsection': $21,639 in all on economic damages, so at most $14,426 added. The court added three times on top, without discussing (h); the amount was not the point of the appeal. (b)(1) alone can be read the court's way (open question multipleIsTotalOrAdditional)." :
  BC.DtpaDamagesAndNotice.additionalOn accrued filed dtpa = some 21_639_00

#claim "Fraud exemplary damages capped at $200,000" :
  CP.ExemplaryDamagesCap.limit fraud = some 200_000_00

-- S.B. 2140 keys the old $20,000 to the day the State files; the court's
-- statement is read as of the day it decided the case.
#claim "Attorney general could collect not more than $20,000 as a civil penalty" :
  BC.DtpaStateEnforcementPenalties.c1MaxOn (date 2006 12 22) state = some 20_000_00

end Cases.C2833630
