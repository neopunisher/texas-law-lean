import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1987-robinson-v-state-2467130/case.md`, formalized. -/

namespace Cases.C2467130

open TxLaw.Rules.CR

#date "the plea to the prior burglary was taken" (date 1974 8 20)

/-- Told 2 to 10 years; the range was 2 to 12; he got 6. -/
def told : PleasAndWaivers.RangeTold :=
  { actualMin := 2, actualMax := 12, statedMin := 2, statedMax := 10, sentence := 6 }

def complaint : PleasAndWaivers.Complaint :=
  { item := .range, delivery := .inaccurate, rangeTold := some told }

#rules complaint told

#claim "Six years is within both the actual and the stated range" :
  PleasAndWaivers.withinBoth told = true

#claim "The admonishment substantially complies with art. 26.13" :
  PleasAndWaivers.substantial complaint = true

#rejected "Robinson: the misstated range is not substantial compliance, so the prior is void" :
  PleasAndWaivers.substantial complaint = false

end Cases.C2467130
