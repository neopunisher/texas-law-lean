import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1978-walton-v-state-2431849/case.md`, formalized. -/

namespace Cases.C2431849

#date "the trial (assumed; not in the opinion)" (date 1976 3 1)
def trialDay : Day := date 1976 3 1
def decided : Day := date 1978 11 29

/-- Robbery as the indictment pleaded it: (mental state, result). -/
def alleged : List (String × String) :=
  [("intentionally", "bodily injury"), ("knowingly", "bodily injury")]
/-- What the application paragraph let the jury convict on. -/
def applied : List (String × String) :=
  [("intentionally", "bodily injury"), ("knowingly", "bodily injury"),
   ("recklessly", "bodily injury"),
   ("intentionally", "threat or fear"), ("knowingly", "threat or fear")]

/-- The objection dictated to the court reporter and overruled. -/
def objection : Complaint := { means := .dictated }

def charge : Review :=
  { trial := trialDay, appealDecided := decided,
    complaint := some objection,
    convictsOnUnallegedTheory := applied.any (fun t => !alleged.contains t) }

#rules charge objection trialDay

#claim "The dictated objection preserved the error (State's art. 36.14 contention rejected)" :
  preservesOn trialDay objection = true

#claim "Reversed: the charge authorized conviction on theories not alleged" :
  reversal { charge with trial := trialDay, appealDecided := decided } = some true

#claim "The charge error would reverse even without the objection (fundamental error, cf. Dowden)" :
  reversal { charge with complaint := none, trial := trialDay, appealDecided := decided } = some true

end Cases.C2431849
