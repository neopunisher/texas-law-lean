import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1976-green-v-state/case.md`, formalized. -/

namespace Cases.GreenVState

open PE.RepeatFelonyOffenders

/-- A day count for previous offenses, some before 2000 (which `date` cannot
show): the same calendar day 400 years on, so differences between days are exact. -/
def old (y m d : Nat) : Nat := (date (y + 400) m d).n

/- The offense date is not in the opinion (decided 1976; the 1974 Penal Code
applied). (`date` reaches any year.) -/
def committed : Day := date 1974 1 1
#date "the offense was committed (not in the opinion; 1974-1976)" committed
/-- Two prior felony convictions found true under § 12.42(d); the court held
the judgment's recital of the second offense's date sufficient to prove the
sequence. The opinion gives no dates. -/
def prior1 : Prior := { kind := .other, offenseDay := old 1960 1 1, daysToFinal := 365 }
def prior2 : Prior := { kind := .other, offenseDay := old 1965 1 1, daysToFinal := 365 }

/-- Burglary of a building: a felony of the second degree under the 1974 code
(§ 30.02(c)). -/
def green : Facts := { grade := .second, priors := [prior1, prior2] }

#rules green

#claim "Affirmed: punishment of confinement for life under § 12.42(d)" :
  punishment green = .life

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "No modelled version of §§ 12.35, 12.42 reaches 1 January 1974 (the earliest is from 1 September 1994)" :
  PE.RepeatFelonyOffenders.versionOn committed = none

end Cases.GreenVState
