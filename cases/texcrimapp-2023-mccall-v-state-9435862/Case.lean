import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2023-mccall-v-state-9435862/case.md`, formalized. -/

namespace Cases.C9435862

open TxLaw.Rules.CR.AppealsArrestAndStrikes

#date "the trial court ruled on the challenges (stand-in)" (date 2020 1 1)
def ruled : Day := date 2020 1 1

def trial : Trial := { capital := true, stateSeeksDeath := true }

def davidson : Juror := { stances := [.slightlyFavorsWitnessClass, .evidenceNotMitigating] }

/-- "One-hundred percent proof": no stance says so. -/
def solomon : Juror := { vacillates := true }

/-- Ashcraft, on the court's assumption that he was challengeable. -/
def ashcraftAssumed : Juror := { stances := [.alwaysDeath] }

/-- Struck, all strikes used, two extra granted, a third refused, an
objectionable juror sat, with one wrong denial assumed. -/
def steps : Preservation :=
  { usedAllPeremptories := true, askedForMore := true, refusedMore := true,
    objectionableJurorSat := true, extraStrikesGranted := 2, erroneousDenials := 1 }

#rules davidson trial Side.defense steps ruled

#claim "Davidson was not challengeable by the defense" :
  challengeableOn ruled trial davidson .defense = some false

#claim "Excusing the vacillating Solomon on the State's challenge is upheld" :
  rulingUpheld trial solomon .state true = true

#claim "With two extra strikes, one assumed error (Ashcraft) does not reverse" :
  denialReverses trial ashcraftAssumed steps .defense = false

end Cases.C9435862
