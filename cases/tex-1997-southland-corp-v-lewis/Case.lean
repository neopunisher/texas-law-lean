import TxLaw.Cases.Harness
import TxLaw.Rules.AL.FurnishingAlcoholAndDramShop
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1997-southland-corp-v-lewis/case.md`, formalized. -/

namespace Cases.SouthlandCorpVLewis

-- The sale and collision date is not given (before 1997); `Day` starts in 2000.
#date "the sale and collision (date not given; before the 1997 opinion; assumed 1 January 1993)" (date 1993 1 1)

/-- 7-Eleven's sale of beer to Ernemann, a 25-year-old passenger. No evidence
he was obviously intoxicated, or that his intoxication caused the collision
(he did not interfere with the driving). -/
def saleToErnemann : AL.FurnishingAlcoholAndDramShop.Facts :=
  { actorAge := 21, recipientAge := 25, gave := true, licensedServer := true,
    apparentlyObviouslyIntoxicated := false, intoxicationCausedDamages := false,
    knowingly := false, contributed := false }

/-- The driver, Bulaich (21): 7-Eleven sold or served him nothing. -/
def driverBulaich : AL.FurnishingAlcoholAndDramShop.Facts :=
  { actorAge := 21, recipientAge := 21, gave := false, licensedServer := true,
    apparentlyObviouslyIntoxicated := false, intoxicationCausedDamages := true,
    knowingly := false, contributed := false }

#rules saleToErnemann

#claim "7-Eleven is a 'provider' (§ 2.01)" :
  AL.FurnishingAlcoholAndDramShop.provider saleToErnemann = true

#claim "Negligence claims barred: chapter 2 is the exclusive cause of action, purchaser 18 or older (§ 2.03)" :
  AL.FurnishingAlcoholAndDramShop.c03 saleToErnemann = true

#claim "No chapter 2 liability for the sale to the passenger (§ 2.02(b))" :
  AL.FurnishingAlcoholAndDramShop.chapterClaim saleToErnemann = false

#claim "No chapter 2 liability as to the driver, who was not provided alcohol" :
  AL.FurnishingAlcoholAndDramShop.chapterClaim driverBulaich = false

#rejected "Court of appeals (reversed): negligence claims not barred" :
  AL.FurnishingAlcoholAndDramShop.c03 saleToErnemann = false

end Cases.SouthlandCorpVLewis
