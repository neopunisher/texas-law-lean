import TxLaw.Cases.Harness
import TxLaw.Rules.GV.PersonalInformationExceptions
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.GV.PersonalInformationExceptions

/-! The facts of `cases/texapp-2016-austin-bulldog-v-leffingwell/case.md`, formalized. -/

namespace Cases.TexappAustinBulldogVLeffingwell

#date "the open-records requests were made (2011; the opinion gives no day)" (date 2011 1 1)

/-- A council member's personal address, used to write to the city. -/
def officialsAddress : Email := { senderPartOfThatBody := true }
/-- A resident's address, used to write to the same council. -/
def residentsAddress : Email := {}

#rules officialsAddress Recipient.requestor

#claim "The officials' personal addresses are not confidential under § 552.137" :
  emailConfidential officialsAddress = false

#claim "They may, and as public information must, be given to the requestor" :
  mayDiscloseEmail officialsAddress .requestor = true

#rejected "City and district court (reversed): the officials are members of the public and the addresses are withheld" :
  mayDiscloseEmail officialsAddress .requestor = false

#claim "From § 552.137, not decided here: a resident writing to the council keeps it" :
  emailConfidential residentsAddress = true

end Cases.TexappAustinBulldogVLeffingwell
