import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2407166

#date "the plea of guilty was taken" (date 1973 10 10)
def pleaDay : Day := date 1973 10 10
def decidedDay : Day := date 1974 7 17

/-- A felony plea (possession of heroin), no bargain recited. -/
def context : PleaContext := {}

/-- Told 2 to 20 years when the range was 2 years to life; assessed 10. -/
def complaint : Complaint :=
  { item := .range, delivery := .inaccurate, rangeTold := some ⟨2, 100, 2, 20, 10⟩ }

#rules context complaint pleaDay decidedDay

#claim "The misstated range of punishment was reversible error" :
  review context complaint pleaDay decidedDay = .reversible

#rejected "Dissent: the misadmonishment was harmless, leave the plea standing" :
  (review context complaint pleaDay decidedDay).upheld = some true

end Cases.C2407166
