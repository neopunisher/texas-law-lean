import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! Ex parte Rich, 194 S.W.3d 508 (Tex. Crim. App. 2006). See case.md. -/

namespace Cases.C1870769

open TxLaw.Rules.PE.RepeatFelonyOffenders

#date "the DWI was committed (not stated; before the 2002 plea)" (date 2001 6 1)
def committed : Day := date 2001 6 1

/-- Delivery of a controlled substance, F-76-10016HL, as the indictment alleged
it: a felony. The days within the years are placeholders. -/
def delivery : Prior :=
  { kind := .other, offenseDay := (date 1976 1 1).n, daysToFinal := 365 }

/-- Injury to an elderly person, cause 93-42604. -/
def injuryElderly : Prior :=
  { kind := .other, offenseDay := (date 1993 1 1).n, daysToFinal := 365 }

/-- Felony DWI (third degree) with both enhancement paragraphs, as pleaded true. -/
def asPleaded : Facts := { grade := .third, priors := [delivery, injuryElderly] }

/-- The true record: the delivery charge was reduced to a misdemeanor after a new
trial was granted, so it is no previous felony conviction. -/
def actual : Facts := { grade := .third, priors := [injuryElderly] }

#rules actual
#rules asPleaded

#claim "With one prior felony, the third degree DWI is punished as a second degree felony" :
  punishmentOn committed actual = some (.forGrade .second)

#claim "The range is 2 to 20 years, and 25 years exceeds it" :
  punishmentOn committed actual = some (.forGrade .second) ∧
    minConfinement .second = .years 2 ∧ maxConfinement .second = .years 20 ∧
    noShorter (maxConfinement .second) (.years 25) = false

#claim "On the indictment as pleaded, the habitual range (25 to 99 or life) was the right one" :
  punishmentOn committed asPleaded = some (.lifeOrTerm 25)

#rejected "Sentence as a habitual offender on the true record" :
  punishmentOn committed actual = some (.lifeOrTerm 25)

#claim "Governed by §§ 12.35, 12.42 as in force from 1 September 1997 (version v1997)" :
  versionOn committed = some .v1997

end Cases.C1870769
