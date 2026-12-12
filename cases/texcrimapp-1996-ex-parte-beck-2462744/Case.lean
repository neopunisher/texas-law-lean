import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RepeatFelonyOffenders

/-! The facts of `cases/texcrimapp-1996-ex-parte-beck-2462744/case.md`, formalized. -/

namespace Cases.C2462744

#date "the offense was committed" (date 1995 3 7)
def committed : Day := date 1995 3 7

/-- Burglary of a building, a state jail felony, with two prior burglaries of a
habitation, taken to be in the § 12.42(d) sequence (day numbers only fix the
order). -/
def beck : Facts :=
  { grade := .stateJail,
    priors := [{ offenseDay := 0, daysToFinal := 400 },
               { offenseDay := 900, daysToFinal := 300 }] }

/-- The same two priors, not shown to be in sequence. -/
def beckUnsequenced : Facts := { grade := .stateJail, priors := [{}, {}] }

#rules beck committed

#claim "Punished as a state jail felony: § 12.42(d) does not reach it" :
  punishmentOn committed beck = some (.forGrade .stateJail)

#claim "The same if the priors are not shown to be in sequence" :
  punishmentOn committed beckUnsequenced = some (.forGrade .stateJail)

#rejected "The sentence: a habitual offender's range under § 12.42(d)" :
  punishmentOn committed beck = some (.lifeOrTerm 25)

#claim "Twenty-five years exceeds the statutory maximum" :
  (punishmentOn committed beck).map (fun p =>
    match p with
    | .forGrade g => noShorter (maxConfinement g) (.years 25)
    | _ => true) = some false

end Cases.C2462744
