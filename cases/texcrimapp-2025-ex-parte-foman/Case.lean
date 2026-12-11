import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2025-ex-parte-foman/case.md`, formalized. -/

namespace Cases.ExParteFoman

open PE.RepeatFelonyOffenders

/-- A day count for previous offenses, some before 2000 (which `date` cannot
show): the same calendar day 400 years on, so differences between days are exact. -/
def old (y m d : Nat) : Nat := (date (y + 400) m d).n

def committed : Day := date 2022 1 1
#date "the offense was committed (not in the opinion; Harris County cause 1788156)" committed
/-- Robbery: a second-degree felony, not listed in art. 42A.054(a), no deadly
weapon finding. -/
def robbery : Prior := { kind := .other, aggravated := false }

/-- Theft of a firearm: a state jail felony (§ 31.03(e)(4)(C)). -/
def foman : Facts := { grade := .stateJail, priors := [robbery] }

#rules foman

#claim "CCA: there could be no punishment enhancement; state jail felony range (§ 12.35(a))" :
  punishmentOn committed foman = some (.forGrade .stateJail)

#rejected "Sentence as imposed (set aside): two years in TDCJ, the third-degree punishment" :
  punishmentOn committed foman = some (.forGrade .third)

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "Governed by §§ 12.35, 12.42, 12.425 as in force from 1 December 2013 (version v2013b)" :
  PE.RepeatFelonyOffenders.versionOn committed = some .v2013b

end Cases.ExParteFoman
