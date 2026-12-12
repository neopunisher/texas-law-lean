import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2000-txdot-v-able-1575896/case.md`, formalized. -/

namespace Cases.C1575896

#date "the collision (claim accrued)" (date 1993 12 7)

/-- Metro, as the jury found it: negligent for a premises defect. -/
def metro : TortFacts :=
  { harm := .death, employeeAtFault := false,
    premises := some { unitActuallyKnew := true, claimantKnew := false,
                       failedToWarnOrMakeSafe := true } }

/-- TxDOT, as the jury found it: not negligent itself, but in a joint enterprise
with Metro, whose premises-defect facts are the second set. -/
def txdot : TortFacts :=
  { harm := .death, employeeAtFault := false,
    premises := some { unitActuallyKnew := false, failedToWarnOrMakeSafe := false },
    jointVenturerDefect := metro.premises }

#rules metro
#rules txdot

#claim "A premises defect waives immunity without any employee's negligence (Metro's finding)" :
  immunityWaived metro = true

#rejected "TxDOT's reading: § 101.021(2) needs negligence of the unit's own employee" :
  immunityWaived metro = false

#claim "Immunity is waived as to TxDOT through the joint enterprise with Metro" :
  immunityWaived txdot = true

end Cases.C1575896
