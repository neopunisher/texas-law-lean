import TxLaw.Cases.Harness
import TxLaw.Rules.AL.FurnishingAlcoholAndDramShop
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1997-smith-v-merritt-1781331/case.md`, formalized. -/

namespace Cases.C1781331

open TxLaw.Rules.AL

#date "decision (date of the party not given)" (date 1997 2 28)

/-- Barbee, 19, provides keg beer to Hale, 19, at a party. No sale. -/
def barbee : FurnishingAlcoholAndDramShop.Facts :=
  { actorAge := 19, recipientAge := 19 }

/-- The same, supposing Hale had been obviously intoxicated and a clear danger
to himself and others. -/
def barbeeObvious : FurnishingAlcoholAndDramShop.Facts :=
  { barbee with apparentlyObviouslyIntoxicated := true, dangerToSelf := true,
                dangerToOthers := true }

#rules barbee

#claim "No chapter 2 claim against the social host" :
  FurnishingAlcoholAndDramShop.chapterClaim barbee = false

#claim "No chapter 2 claim even if the guest was obviously intoxicated and dangerous" :
  FurnishingAlcoholAndDramShop.chapterClaim barbeeObvious = false

#claim "Chapter 2 is the exclusive cause of action for a 19-year-old recipient" :
  FurnishingAlcoholAndDramShop.c03 barbee = true

#rejected "Court of appeals: the § 106.06 violation may be sued on outside chapter 2" :
  (FurnishingAlcoholAndDramShop.offense barbee
    && !FurnishingAlcoholAndDramShop.c03 barbee) = true

end Cases.C1781331
