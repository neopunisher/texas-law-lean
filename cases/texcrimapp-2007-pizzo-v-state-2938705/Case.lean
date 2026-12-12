import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/texcrimapp-2007-pizzo-v-state-2938705/case.md`, formalized. -/

namespace Cases.C2938705

#date "the offense was committed" (date 2001 6 21)

/-- Touching the child's breast (with the hand, assumed). -/
def breast : Act := .contact .breast .hand false
/-- Touching the child's genitals. -/
def genitals : Act := .contact .sexualOrgan .hand false
/-- Touching the child's anus, which the opinion names but Pizzo was not charged with. -/
def anus : Act := .contact .anus .hand false

#rules breast genitals

#claim "Touching the breast and touching the genitals are separate offenses" :
  separateOffenses breast genitals = some true

#rejected "Court of appeals: breast and genitals are two methods of one offense" :
  separateOffenses breast genitals = some false

#claim "Anus, breast and genitals: three separate offenses" :
  separateOffenses anus breast = some true ∧ separateOffenses anus genitals = some true ∧
    separateOffenses breast genitals = some true

end Cases.C2938705
