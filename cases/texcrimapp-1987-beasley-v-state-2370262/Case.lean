import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2370262

#date "the confession was obtained (stand-in date)" (date 1981 1 1)
def obtained : Day := date 1981 1 1

/-- The arrest at the apartment: officers had seen no offense. -/
def arrest : Arrest := { peaceOfficer := true, offense := .capital, perceived := .nothingItself }

/-- The confession, got by the warrantless arrest: nothing intervened. -/
def confession : Evidence := { act := .arrest }

#rules arrest
#rules confession obtained

#claim "Art. 14.01 did not authorize the arrest" : authorized1401 arrest = false

#claim "The warrantless arrest was in violation of law" : violation confession = true

#claim "The confession should have been suppressed" : excludedOn obtained confession = true

#rejected "Trial court: the confession was admissible" :
  excludedOn obtained confession = false

end Cases.C2370262
