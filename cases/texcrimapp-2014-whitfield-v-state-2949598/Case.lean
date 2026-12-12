import TxLaw.Cases.Harness
import TxLaw.Rules.CR.DnaTesting
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2014-whitfield-v-state-2949598/case.md`, formalized. -/

namespace Cases.C2949598

#date "the ch. 64 motion was filed" (date 2007 1 1)

def motion : CR.DnaTesting.Motion :=
  { filed := date 2007 1 1, item := {}, existsAndTestable := true, chainOfCustody := true,
    likelyHasBiologicalMaterial := true, percentNotConvicted := 50 }

#rules motion

#claim "A court of appeals has the appeal of the unfavorable finding (not capital, no death sentence)" :
  CR.DnaTesting.appealGoesTo false false = .courtOfAppeals

end Cases.C2949598
