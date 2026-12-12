import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/texcrimapp-1999-vick-v-state-1533827/case.md`, formalized. -/

namespace Cases.C1533827

#date "the offense is alleged to have been committed" (date 1994 6 25)
def committed : Day := date 1994 6 25

/-- First indictment: penetration of the child's sexual organ by his. -/
def penetrationAlleged : Facts := { victimAge := 13, penetratedSexualOrgan := true }
/-- Second indictment: the child's sexual organ contacted his mouth. -/
def mouthContactAlleged : Facts := { victimAge := 13, victimOrganContact := true }

def penetration : Act := .penetration .sexualOrgan .sexualOrgan
def mouthContact : Act := .contact .sexualOrgan .mouth false

#rules penetrationAlleged committed penetration mouthContact

#claim "Each alleged act is an aggravated sexual assault" :
  offense22021On committed penetrationAlleged = some true ∧
    offense22021On committed mouthContactAlleged = some true

#claim "Penetration and mouth contact are separate offenses" :
  separateOffenses penetration mouthContact = some true

#rejected "Court of appeals: one offense with alternative manners of commission" :
  separateOffenses penetration mouthContact = some false

end Cases.C1533827
