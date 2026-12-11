import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1979-lake-v-state/case.md`, formalized. -/

namespace Cases.LakeVState

open PE.RepeatFelonyOffenders

/-- A day count for previous offenses, some before 2000 (which `date` cannot
show): the same calendar day 400 years on, so differences between days are exact. -/
def old (y m d : Nat) : Nat := (date (y + 400) m d).n

/- The offense date is not in the opinion (decided 1979). `date` shows any
day before 2000 as 1 January 2000 (no longer: `date` now reaches any year). -/
def committed : Day := date 1977 1 1
#date "the offense was committed (not in the opinion; before 1979)" committed
/-- Two prior felony convictions under the habitual offender statute; the
opinion gives no dates, and they are taken to be in sequence. -/
def prior1 : Prior := { kind := .other, offenseDay := old 1965 1 1, daysToFinal := 365 }
def prior2 : Prior := { kind := .other, offenseDay := old 1970 1 1, daysToFinal := 365 }

/-- Possession of heroin. Its grade is not stated; the voir dire range of
"five years to life" suggests the first-degree range. § 12.42(d) reaches any
felony other than a § 12.35(a) state jail felony, so the choice does not matter. -/
def lake : Facts := { grade := .first, priors := [prior1, prior2] }

#rules lake

#claim "CCA: life imprisonment is mandatory under § 12.42 on two prior felony convictions" :
  punishment lake = .life

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "No modelled version of §§ 12.35, 12.42 reaches 1 January 1977 (the earliest is from 1 September 1994)" :
  PE.RepeatFelonyOffenders.versionOn committed = none

end Cases.LakeVState
