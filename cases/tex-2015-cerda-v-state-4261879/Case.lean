import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/tex-2015-cerda-v-state-4261879/case.md`, formalized. -/

namespace Cases.C4261879

#date "the offenses were committed (stand-in: the opinion gives no dates)" (date 2010 1 1)
def committed : Day := date 2010 1 1

def vr : Facts :=
  { victimAge := 15, penetratedSexualOrgan := true, monthsActorOlder := 120 }

/-- F.F.: the same, with the anal penetration and mouth she also described. -/
def ff : Facts :=
  { vr with penetratedAnus := true, actorOrganPenetratedMouth := true }

#rules vr committed

#claim "Count on V.R.: sexual assault of a child" :
  offense22011On committed vr = some true

#claim "Count on F.F.: sexual assault of a child" :
  offense22011On committed ff = some true

#claim "Both counts are second-degree felonies (ten years each)" :
  grade22011On committed vr = some .second ∧ grade22011On committed ff = some .second

#claim "The judgments' § 22.021 was wrong: neither count is aggravated sexual assault" :
  offense22021On committed vr = some false ∧ offense22021On committed ff = some false

end Cases.C4261879
