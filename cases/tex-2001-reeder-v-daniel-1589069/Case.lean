import TxLaw.Cases.Harness
import TxLaw.Rules.AL.FurnishingAlcoholAndDramShop
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2001-reeder-v-daniel-1589069/case.md`, formalized. -/

namespace Cases.C1589069

open TxLaw.Rules.AL

#date "the party" (date 1995 8 26)

/-- Tyler, a teenage host, who helped store beer Lawson, 17, had bought. -/
def tyler : FurnishingAlcoholAndDramShop.Facts :=
  { actorAge := 17, recipientAge := 17, gave := false }

/-- The same, supposing Tyler had handed Lawson the beer. -/
def tylerGave : FurnishingAlcoholAndDramShop.Facts := { tyler with gave := true }

#rules tyler

#claim "No chapter 2 claim against the teenage social host" :
  FurnishingAlcoholAndDramShop.chapterClaim tyler = false

#claim "No chapter 2 claim even had he handed over the beer" :
  FurnishingAlcoholAndDramShop.chapterClaim tylerGave = false

#claim "§ 2.03(c) exclusivity does not reach a 17-year-old recipient" :
  FurnishingAlcoholAndDramShop.c03 tyler = false

end Cases.C1589069
