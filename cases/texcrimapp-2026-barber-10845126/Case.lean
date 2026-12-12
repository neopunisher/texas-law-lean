import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2026-barber-10845126/case.md`, formalized. -/

namespace Cases.C10845126

#date "the officer arrived at the crash and got the warrant" (date 2022 10 31)

/-- Officer Ibarra, arriving 40 minutes after the fatal crash. -/
def manslaughter : CR.AppealsArrestAndStrikes.Arrest :=
  { peaceOfficer := true, offense := .second, perceived := .nothingItself,
    stillGoingOn := false }

def dwi : CR.AppealsArrestAndStrikes.Arrest := { manslaughter with offense := .classB }

def publicIntoxication : CR.AppealsArrestAndStrikes.Arrest :=
  { manslaughter with offense := .classC }

#rules manslaughter

#claim "Intoxication manslaughter did not occur in the officer's presence or view" :
  CR.AppealsArrestAndStrikes.inPresenceOrView manslaughter = false

#claim "Art. 14.01 gave no authority to arrest for intoxication manslaughter" :
  CR.AppealsArrestAndStrikes.authorized1401 manslaughter = false

#claim "Nor for DWI" : CR.AppealsArrestAndStrikes.authorized1401 dwi = false

#claim "Nor for public intoxication" :
  CR.AppealsArrestAndStrikes.authorized1401 publicIntoxication = false

#rejected "Court of appeals: the offense was within the officer's presence or view, so he could arrest" :
  CR.AppealsArrestAndStrikes.authorized1401 manslaughter = true

end Cases.C10845126
