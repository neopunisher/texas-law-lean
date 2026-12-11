import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2021-bell-v-state/case.md`, formalized. -/

namespace Cases.BellVState

open PE.RepeatFelonyOffenders

/-- A day count for previous offenses, some before 2000 (which `date` cannot
show): the same calendar day 400 years on, so differences between days are exact. -/
def old (y m d : Nat) : Nat := (date (y + 400) m d).n

def committed : Day := date 2017 1 1
#date "the offense was committed (not in the opinion; before the 2019 court of appeals opinion)" committed
/-- Delivery of a controlled substance: adjudicated guilty 9 September 1994, no
notice of appeal, so final that day. Offense day not in the opinion (assumed). -/
def delivery : Prior := { kind := .other, offenseDay := old 1993 1 1, daysToFinal := old 1994 9 9 - old 1993 1 1 }
/-- Engaging in organized criminal activity, committed 21 August 1997,
convicted 5 November 1997. -/
def eoca : Prior := { kind := .other, offenseDay := old 1997 8 21, daysToFinal := old 1997 11 5 - old 1997 8 21 }

/-- Failure to report a change of address, art. 62.055(a), 62.102(b)(2): third degree. -/
def bell : Facts := { grade := .third, priors := [delivery, eoca] }

#rules bell

#claim "CCA: the prior convictions support the § 12.42(d) habitual range the 50-year sentence is within" :
  punishmentOn committed bell = some (.lifeOrTerm 25)

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "Governed by §§ 12.35, 12.42, 12.425 as in force from 1 December 2013 (version v2013b)" :
  PE.RepeatFelonyOffenders.versionOn committed = some .v2013b

end Cases.BellVState
