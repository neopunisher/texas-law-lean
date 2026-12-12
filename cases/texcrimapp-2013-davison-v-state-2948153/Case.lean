import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-2013-davison-v-state-2948153/case.md`. -/

namespace Cases.C2948153

#date "the plea was entered" (date 2008 12 4)
def pleaDay : Day := date 2008 12 4
def decided : Day := date 2013 5 22

def plea : PleaContext := { charge := .felony, bargain := false }

/-- Told the state jail range when, as enhanced, it was 2 to 20 years; got 20.
The court inferred he was nevertheless aware of the range. -/
def wrongRange : Complaint :=
  { item := .range, delivery := .inaccurate, rangeTold := some ⟨2, 20, 0, 2, 20⟩, knewAnyway := true }

#rules plea wrongRange pleaDay decided

#claim "The admonishment on the range of punishment was required" :
  required plea pleaDay .range = true

#claim "The wrong range was harmless statutory error" :
  review plea wrongRange pleaDay decided = .harmless

#rejected "The faulty admonishment was harmful" :
  review plea wrongRange pleaDay decided = .reversible

#claim "A breach of art. 26.13 may be raised for the first time on appeal" :
  lostBySilence .admonishment = false

end Cases.C2948153
