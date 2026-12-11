import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2025-ex-parte-foman/case.md`, formalized. -/

namespace Cases.ExParteFoman

open PE.RepeatFelonyOffenders

/-- A day count for previous offenses, some before 2000 (which `date` cannot
show): the same calendar day 400 years on, so differences between days are exact. -/
def old (y m d : Nat) : Nat := (date (y + 400) m d).n

#date "the offense was committed (not in the opinion; Harris County cause 1788156)" (date 2022 1 1)

/-- Robbery: a second-degree felony, not listed in art. 42A.054(a), no deadly
weapon finding. -/
def robbery : Prior := { kind := .other, aggravated := false }

/-- Theft of a firearm: a state jail felony (§ 31.03(e)(4)(C)). -/
def foman : Facts := { grade := .stateJail, priors := [robbery] }

#rules foman

#claim "CCA: there could be no punishment enhancement; state jail felony range (§ 12.35(a))" :
  punishment foman = .forGrade .stateJail

#claim "Sentence as imposed (set aside): two years in TDCJ, the third-degree punishment" :
  punishment foman = .forGrade .third

end Cases.ExParteFoman
