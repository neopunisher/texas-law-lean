import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! State v. Wooldridge, 237 S.W.3d 714 (Tex. Crim. App. 2007). See case.md. -/

namespace Cases.C1450458

open TxLaw.Rules.PE.RepeatFelonyOffenders

#date "the aggravated assault was committed" (date 2002 3 2)
def committed : Day := date 2002 3 2

/-- Theft of $750 to under $20,000 committed in 1990 (third degree then); the
day within the year is a placeholder. -/
def theft1990 : Prior :=
  { kind := .other, offenseDay := (date 1990 7 1).n, daysToFinal := 180 }

/-- The same, committed in 1992, after the first conviction became final. -/
def theft1992 : Prior :=
  { kind := .other, offenseDay := (date 1992 7 1).n, daysToFinal := 180 }

/-- Aggravated assault with a deadly weapon, second degree, with the two thefts. -/
def wooldridge : Facts :=
  { grade := .second, deadlyWeapon := true, priors := [theft1990, theft1992] }

/-- The same thefts as if committed under the 1994 Code, as state jail felonies
(the court's hypothetical; the trial court treated the real ones this way). -/
def asStateJail : Facts :=
  { wooldridge with
    priors := [{ theft1990 with kind := .stateJail }, { theft1992 with kind := .stateJail }] }

#rules wooldridge

#claim "The two prior third-degree felony thefts enhance under § 12.42(d): 25 to 99 years or life" :
  punishmentOn committed wooldridge = some (.lifeOrTerm 25)

#claim "The seven-year sentence was below the authorized minimum" :
  (punishmentOn committed wooldridge).map minimum = some (.years 25) ∧
    noShorter (.years 7) (.years 25) = false

#claim "Had the thefts been state jail felonies, they could not have been used under § 12.42(d)" :
  punishmentOn committed asStateJail = some (.forGrade .second)

#rejected "Trial court: reclassified thefts cannot raise the minimum to 25 years (second degree range)" :
  punishmentOn committed wooldridge = some (.forGrade .second)

#claim "Governed by §§ 12.35, 12.42 as in force from 1 September 1997 (version v1997)" :
  versionOn committed = some .v1997

end Cases.C1450458
