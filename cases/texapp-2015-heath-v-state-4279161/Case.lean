import TxLaw.Cases.Harness
import TxLaw.Rules.Theft
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texapp-2015-heath-v-state-4279161/case.md`, formalized. -/

namespace Cases.C4279161

#date "the offense was committed" (date 2014 3 29)
def committed : Day := date 2014 3 29

/-- Aluminum taken from a metal recycler's yard; $166.50 in the police report. -/
def aluminum : Theft.Facts := { value := 166_50, metal := some .aluminum }

/-- Nothing under § 31.03(f) to (f-2) was alleged. -/
def shown : Theft.Shown := {}

/-- A state jail felony theft with two previous state jail felonies. -/
def atTrial : PE.RepeatFelonyOffenders.Facts :=
  { grade := .stateJail, priors := [{ kind := .stateJail }, { kind := .stateJail }] }

#rules aluminum shown committed
#rules atTrial committed

#claim "Theft of aluminum worth under $20,000 is a state jail felony" :
  Theft.gradeOn committed aluminum = some .stateJail

#claim "It is the aluminum, not the value, that makes it a felony: the same value in other property is Class B" :
  Theft.gradeOn committed { aluminum with metal := none } = some .classB

#claim "Two prior state jail felonies: punished as a third degree felony (§ 12.425(a))" :
  PE.RepeatFelonyOffenders.punishmentOn committed atTrial = some (.forGrade .third)

#claim "Five years is within the third degree range" :
  minConfinement .third = .years 2 ∧ maxConfinement .third = .years 10

#rejected "Judgment: the degree of the offense itself is third degree (modified on appeal)" :
  Theft.gradeOn committed aluminum = some .third

end Cases.C4279161
