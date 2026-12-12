import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1978-wilson-v-state-5224341/case.md`, formalized. -/

namespace Cases.C5224341

open TxLaw.Rules.CR

#date "the new trial was granted" (date 1975 10 28)

/-- Felony, four years imposed 20 June 1974, no appeal. -/
def judgment : HabeasCorpus.Judgment :=
  { felony := true, disposition := .sentence, appealOpen := false }

#rules judgment

#claim "The route from this final felony conviction is art. 11.07" :
  HabeasCorpus.vehicle judgment = .art1107

#claim "The trial court had no authority to grant relief (new trial)" :
  HabeasCorpus.mayGrantRelief judgment .convictingCourt = false

#claim "Only the Court of Criminal Appeals may grant it" :
  HabeasCorpus.mayGrantRelief judgment .courtOfCriminalAppeals = true

#rejected "The trial court could set the final conviction aside itself" :
  HabeasCorpus.mayGrantRelief judgment .convictingCourt = true

end Cases.C5224341
