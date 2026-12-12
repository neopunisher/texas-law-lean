import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1517713

#date "Nelson was arrested (stand-in date)" (date 1987 9 1)
def obtained : Day := date 1987 9 1

/-- Arrest for operating a motorcycle with expired registration, seen by Janke. -/
def arrest : Arrest := { peaceOfficer := true, offense := .classC, perceived := .theOffense }

/-- The two written statements, which followed from the arrest. -/
def statements : Evidence :=
  { act := .arrest, offenseInView := true, sawTrafficViolation := true }

#rules arrest
#rules statements obtained

#claim "The warrantless arrest was authorized by art. 14.01(b)" : authorized1401 arrest = true

#claim "The statements were properly admitted over the illegal-arrest objection" :
  excludedOn obtained statements = false

end Cases.C1517713
