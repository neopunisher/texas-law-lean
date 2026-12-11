import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2022-ex-parte-dotson/case.md`, formalized. -/

namespace Cases.ExParteDotson

open PE.RepeatFelonyOffenders

/-- A day count for previous offenses, some before 2000 (which `date` cannot
show): the same calendar day 400 years on, so differences between days are exact. -/
def old (y m d : Nat) : Nat := (date (y + 400) m d).n

def committed : Day := date 2008 11 1
#date "the offense was committed (November 2008; day not in the opinion)" committed
/-- 1992 burglary of a building. Days assumed. -/
def burglary : Prior := { kind := .other, offenseDay := old 1991 6 1, daysToFinal := 365 }
/-- 1998 delivery of a controlled substance: a state jail felony whose punishment
had been enhanced; it "remained classified as a state-jail felony for future
enhancement purposes" (Campbell). Days assumed. -/
def delivery : Prior :=
  { kind := .stateJail, enhanced := true, offenseDay := old 1997 6 1, daysToFinal := 365 }

/-- Possession of less than a gram of cocaine: a state jail felony. -/
def dotson : Facts := { grade := .stateJail, priors := [burglary, delivery] }

#rules dotson

#claim "Court (relief granted): the second-degree enhancement on these two priors was improper" :
  punishmentOn committed dotson ≠ some (.forGrade .second)

#rejected "Trial court: second-degree range under former § 12.42(a)(2)" :
  punishmentOn committed dotson = some (.forGrade .second)

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "Governed by §§ 12.35, 12.42, 12.425 as in force from 1 September 2007 (version v2007)" :
  PE.RepeatFelonyOffenders.versionOn committed = some .v2007

end Cases.ExParteDotson
