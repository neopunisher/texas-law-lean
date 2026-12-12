import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2012-burke-v-state-2946435/case.md`, formalized. -/

namespace Cases.C2946435

open TxLaw.Rules.CR.AppealsArrestAndStrikes

#date "the trial court ruled on the challenge (stand-in)" (date 2010 1 1)
def ruled : Day := date 2010 1 1

def trial : Trial := {}

/-- Says he cannot be fair to this police officer; agreed once, in a group, that
he could follow the law. -/
def yoast : Juror := { biasTowardDefendant := true, vacillates := true }

/-- Struck him, exhausted strikes, asked for one more, refused, and an
objectionable juror sat. -/
def steps : Preservation :=
  { usedAllPeremptories := true, askedForMore := true, refusedMore := true,
    objectionableJurorSat := true }

#rules yoast trial Side.defense steps ruled

#claim "Yoast was challengeable for cause by the defense" :
  challengeableOn ruled trial yoast .defense = some true

#claim "The error was preserved" : preserved steps = true

#rejected "Court of appeals: the denial is upheld because Yoast vacillated" :
  rulingUpheld trial yoast .defense false = true

#claim "The erroneous denial reverses the conviction" :
  denialReverses trial yoast steps .defense = true

end Cases.C2946435
