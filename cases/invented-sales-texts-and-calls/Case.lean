import TxLaw.Cases.Harness
import TxLaw.Rules.BC.TelephoneSolicitation
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.BC.TelephoneSolicitation

/-! The facts of `cases/invented-sales-texts-and-calls/case.md`, formalized.
An invented example, not a decided case. -/

namespace Cases.InventedSalesTextsAndCalls

#date "the September text (invented)" (date 2025 9 15)

def augustText : Solicitation := { day := date 2025 8 15, medium := .textOrImage }
def septemberText : Solicitation := { day := date 2025 9 15, medium := .textOrImage }
def seller : Seller := {}
def listed : Listing := { firstPublished := date 2025 4 1 }
def julyCall : TelemarketingCall := { day := date 2025 7 1, listing := some listed }
def lateFax : ChargedMessage := { isFax := true, minute := 23 * 60 + 30 }

#rules seller septemberText

#rules lateFax

#claim "The September text is a telephone solicitation and needs registration" :
  mustRegister seller septemberText = true

#claim "The August text was not" : telephoneSolicitation augustText = false

#claim "The July call to the listed number breaks § 304.052" : violatesNoCall julyCall = true

#claim "The 11:30 p.m. fax is a Class C misdemeanor" : offense305 lateFax = some .classC

#claim "Three such faxes: $1,500 in the private action" : damages305 3 0 = 1_500_00

#claim "The charity's 8 p.m. call is outside its hours" :
  permittedHourPoliceCharity (date 2025 4 7) (20 * 60) = false

end Cases.InventedSalesTextsAndCalls
