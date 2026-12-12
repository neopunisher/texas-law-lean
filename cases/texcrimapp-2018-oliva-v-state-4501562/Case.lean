import TxLaw.Cases.Harness
import TxLaw.Rules.PE.DwiGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2018-oliva-v-state-4501562/case.md`, formalized. -/

namespace Cases.C4501562

/-- DWI with one prior DWI conviction, found true by the jury at punishment. -/
def dwi : PE.DwiGrading.Case := { offense := .dwi, priorOther := 1 }

def committed : Day := date 2015 1 1
#date "the offense was committed (day not in the opinion; assumed)" committed

#rules dwi committed

#claim "Judgment affirmed: DWI with one prior conviction is a Class A misdemeanor" :
  PE.DwiGrading.gradeOn committed dwi = some .classA

#claim "The grade comes from § 49.09(a), the single-prior provision" :
  PE.DwiGrading.s4909aOn committed dwi = some true

#claim "The § 49.09(a) minimum term is 30 days, so the 180 days assessed satisfies it" :
  PE.DwiGrading.minHours dwi = 720 ∧ PE.DwiGrading.minHours dwi ≤ 180 * 24

#rejected "Court of appeals: judgment reformed to Class B misdemeanor DWI" :
  PE.DwiGrading.gradeOn committed dwi = some .classB

end Cases.C4501562
