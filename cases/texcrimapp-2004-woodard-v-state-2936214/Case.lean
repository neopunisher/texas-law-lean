import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2936214

#date "the arrest and lineup" (date 2000 2 18)
def obtained : Day := date 2000 2 18

/-- Warrantless arrest on the sidewalk for an offense six days old. -/
def arrest : Arrest := { peaceOfficer := true, offense := .capital, perceived := .nothingItself }

/-- The lineup videotape, got by holding him under that arrest. -/
def lineupTape : Evidence := { act := .arrest }

/-- The ammunition, found in a search Andrea Nero consented to. -/
def ammunition : Evidence := { act := .homeSearch, consent := true }

#rules arrest
#rules lineupTape obtained

#claim "Art. 14.01 did not authorize the arrest" : authorized1401 arrest = false

#claim "The lineup videotape should not have been admitted" :
  excludedOn obtained lineupTape = true

#claim "Nero's consent supports admitting the ammunition" :
  excludedOn obtained ammunition = false

end Cases.C2936214
