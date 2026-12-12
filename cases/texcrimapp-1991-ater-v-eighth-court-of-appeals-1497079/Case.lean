import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.HabeasCorpus

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1497079

#date "the Court of Appeals ordered the conviction vacated" (date 1990 7 11)

/-- Aggravated assault, ten years, the probation deleted on appeal. -/
def conviction : Judgment := { felony := true, disposition := .sentence, appealOpen := false }

#rules conviction

#claim "The defendant's remedy was an art. 11.07 writ" :
  vehicle conviction = .art1107

#claim "The Court of Appeals had no authority to vacate the final felony conviction" :
  mayGrantRelief conviction .courtOfAppeals = false

#claim "Only the Court of Criminal Appeals may grant the relief" :
  mayGrantRelief conviction .courtOfCriminalAppeals = true

#rejected "Court of Appeals: it could set the conviction aside by mandamus" :
  mayGrantRelief conviction .courtOfAppeals = true

end Cases.C1497079
