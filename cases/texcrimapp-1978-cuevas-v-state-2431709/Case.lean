import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2431709

#date "the offense was committed (trial date not given)" (date 1974 8 3)

def trial : Trial := { capital := true, stateSeeksDeath := true }

/-- Would not consider life unless insane; then said he would follow the evidence. -/
def whorton : Juror := { stances := [.wouldNotConsiderMinimum], vacillates := true }

/-- Last strike used on Whorton, another refused, juror Thomas sat. -/
def defense : Preservation :=
  { usedAllPeremptories := true, askedForMore := true, refusedMore := true,
    objectionableJurorSat := true }

#rules whorton trial defense

#claim "Whorton was subject to the defense's challenge under art. 35.16(c)(2)" :
  groundApplies trial whorton .c2 = true

#claim "Overruling the challenge to Whorton was error" :
  rulingUpheld trial whorton .defense false = false

#claim "The error was preserved" :
  preserved defense = true

#claim "The denial reversed the conviction" :
  denialReverses trial whorton defense .defense = true

end Cases.C2431709
