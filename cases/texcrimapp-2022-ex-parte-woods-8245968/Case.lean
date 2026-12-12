import TxLaw.Cases.Harness
import TxLaw.Rules.PE.UnlawfulCarryingWeapons
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2022-ex-parte-woods-8245968/case.md`, formalized. -/

namespace Cases.C8245968

open TxLaw.Rules.PE

-- The offense date is not stated (cause number ...-14); 1 January 2014 stands in.
#date "the firearms were possessed (stand-in)" (date 2014 1 1)
def committed : Day := date 2014 1 1

/-- A felon. The indictments charged § 46.04(a)(1), so release was within five
years; the release date is a stand-in. -/
def woods : UnlawfulCarryingWeapons.Person :=
  { conviction := some UnlawfulCarryingWeapons.PriorOffense.texas,
    felonyConfinement := .on 20120101 }

/-- Two firearms found in one incident. Their kinds are not stated: one is put
in each of the block's two firearm fields. -/
def twoFirearms : UnlawfulCarryingWeapons.Scene :=
  { date := 20140101, handgun := true, otherFirearm := true }

/-- The third degree felony with both enhancement paragraphs, the second after
the first had become final (their dates are not stated). -/
def twoPriors : RepeatFelonyOffenders.Facts :=
  { grade := .third,
    priors := [{ offenseDay := day 2000 1 1, daysToFinal := 180 },
               { offenseDay := day 2005 1 1, daysToFinal := 180 }] }

/-- After the State abandoned one enhancement paragraph. -/
def onePrior : RepeatFelonyOffenders.Facts :=
  { grade := .third, priors := [{ offenseDay := day 2000 1 1, daysToFinal := 180 }] }

#rules woods twoFirearms
#rules twoPriors committed

#claim "Two firearms possessed together are one offense, a third degree felony" :
  UnlawfulCarryingWeapons.offenses04 woods twoFirearms = [.third]

#rejected "A second conviction for the second firearm" :
  UnlawfulCarryingWeapons.offenses04 woods twoFirearms = [.third, .third]

#claim "With both enhancement paragraphs: 25 to 99 years or life" :
  RepeatFelonyOffenders.punishmentOn committed twoPriors = some (.lifeOrTerm 25)

#claim "With one abandoned: punished as a second degree felony (2 to 20 years)" :
  RepeatFelonyOffenders.punishmentOn committed onePrior = some (.forGrade .second)

end Cases.C8245968
