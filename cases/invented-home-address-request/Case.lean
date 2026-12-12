import TxLaw.Cases.Harness
import TxLaw.Rules.GV.PersonalInformationExceptions
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.GV.PersonalInformationExceptions

/-! The facts of `cases/invented-home-address-request/case.md`, formalized.
An invented example, not a decided case. -/

namespace Cases.InventedHomeAddressRequest

#date "the request is received (invented)" (date 2026 3 2)

def asked : Day := date 2026 3 2
def clerk : Person :=
  { ties := [{ position := .governmentalBodyStaff }],
    choice024 := some { triggered := date 2024 6 3, stated := some (date 2024 6 13, true) } }
def firefighter : Person := { ties := [{ position := .firefighterEms }] }
def homeowner : Person := { ties := [], victimEvidence := true, formAppraisal := true }
def resident : Email := {}
def vendor : Email := { fromVendorSeeking := true }

#rules clerk Info.homeAddress Record.governmentalBody asked

#claim "The clerk's home address is excepted and may be redacted without a ruling" :
  excepted117 clerk .homeAddress .governmentalBody asked = true ∧
  mayRedactWithoutRuling clerk .homeAddress asked = true

#claim "The firefighter's home address is excepted with nothing filed" :
  excepted117 firefighter .homeAddress .governmentalBody asked = true

#claim "Being on the list gives no power to redact the firefighter's address unasked" :
  mayRedactWithoutRuling firefighter .homeAddress asked = false

#claim "but the firefighter's date of birth is not protected without the election" :
  confidential1175 firefighter .dateOfBirth .governmentalBody = false ∧
  excepted117 firefighter .dateOfBirth .governmentalBody asked = false

#claim "The resident's e-mail address is confidential; the vendor's is not" :
  emailConfidential resident = true ∧ emailConfidential vendor = false

#claim "The stalking victim's home address is confidential in appraisal records" :
  appraisalAddressConfidential homeowner asked = true

end Cases.InventedHomeAddressRequest
