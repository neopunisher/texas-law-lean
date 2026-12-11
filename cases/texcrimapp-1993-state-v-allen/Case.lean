import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1993-state-v-allen/case.md`, formalized. -/

namespace Cases.StateVAllen

open PE.RepeatFelonyOffenders

/-- A day count for previous offenses, some before 2000 (which `date` cannot
show): the same calendar day 400 years on, so differences between days are exact. -/
def old (y m d : Nat) : Nat := (date (y + 400) m d).n

/- 1 February 1991. `date` counts from 2000 and shows any earlier day as
1 January 2000 (no longer: `date` now reaches any year, and the checker lists every amendment since). -/
def committed : Day := date 1991 2 1
#date "the offense was committed (1 February 1991)" committed
/-- Two non-theft prior felony convictions, found true; the opinion gives no
dates. The trial court's finding of "habitual felon status" under § 12.42(d)
is taken to include the sequence (second offense after the first became final). -/
def prior1 : Prior := { kind := .other, offenseDay := old 1980 1 1, daysToFinal := 365 }
def prior2 : Prior := { kind := .other, offenseDay := old 1985 1 1, daysToFinal := 365 }

/-- Theft under former § 31.03(e)(4)(E): a felony of the third degree. -/
def allen : Facts := { grade := .third, priors := [prior1, prior2] }

#rules allen

#claim "CCA: on the findings of true, § 12.42(d) mandates life or 25 to 99 years" :
  punishment allen = .lifeOrTerm 25

#rejected "Trial court and court of appeals (reversed): Class A misdemeanor punishment (§ 12.44(a))" :
  punishment allen = .forGrade .classA

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "No modelled version of §§ 12.35, 12.42 reaches 1 February 1991 (the earliest is from 1 September 1994)" :
  PE.RepeatFelonyOffenders.versionOn committed = none

end Cases.StateVAllen
