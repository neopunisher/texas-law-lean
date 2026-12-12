import TxLaw.Cases.Harness
import TxLaw.Rules.BC.TelephoneSolicitation
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.BC.TelephoneSolicitation

/-! The facts of `cases/tex-2006-chair-king-v-gte-mobilnet/case.md`, formalized. -/

namespace Cases.TexChairKingVGteMobilnet

#date "the faxes were sent (from 1992, before 1 September 1999)" (date 1992 1 1)

/-- An unsolicited advertising fax, assumed to violate 47 U.S.C. § 227. -/
def fax : ChargedMessage := { isFax := true }

#rules fax

#claim "Faxes sent before 1 September 1999 give no private action in a Texas court" :
  privateActionFor (date 1999 8 31) true fax = false

#rejected "Recipients (reversed): a Texas court hears the federal claim with no Texas enabling act" :
  privateActionFor (date 1992 1 1) true fax = true

#claim "From 1 September 1999 the action lies" :
  privateActionFor (date 1999 9 1) true fax = true

#claim "Not from the case: the present words of § 305.053, read without a date, would allow it" :
  mayBring305053 true fax = true

end Cases.TexChairKingVGteMobilnet
