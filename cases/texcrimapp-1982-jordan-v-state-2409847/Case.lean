import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! *Jordan v. State*, 635 S.W.2d 522 (Tex. Crim. App. 1982). Facts in `case.md`. -/

namespace Cases.C2409847

#date "the offense was committed (no trial date is given)" (date 1977 10 14)

def trial : CR.AppealsArrestAndStrikes.Trial := { capital := true, stateSeeksDeath := true }

/-- Venire member Adkins. -/
def adkins : CR.AppealsArrestAndStrikes.Juror := { stances := [.wouldNotConsiderMinimum] }

def steps : CR.AppealsArrestAndStrikes.Preservation :=
  { usedAllPeremptories := true, askedForMore := true, refusedMore := true,
    objectionableJurorSat := true }

#rules trial adkins steps

#claim "The defense may challenge a juror who cannot consider the minimum for the lesser included murder" :
  CR.AppealsArrestAndStrikes.challengeable trial adkins .defense = true

#claim "The error was preserved and denying the challenge reverses" :
  CR.AppealsArrestAndStrikes.denialReverses trial adkins steps .defense = true

#rejected "Trial court: denying the defense challenge was proper" :
  CR.AppealsArrestAndStrikes.rulingUpheld trial adkins .defense false = true

end Cases.C2409847
