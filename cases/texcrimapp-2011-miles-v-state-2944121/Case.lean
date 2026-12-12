import TxLaw.Cases.Harness
import TxLaw.Rules.HS.ControlledSubstancePossession
import TxLaw.Rules.HS.ControlledSubstanceDelivery
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2011-miles-v-state-2944121/case.md`, formalized. -/

namespace Cases.C2944121

open TxLaw.Rules.HS TxLaw.Rules.PE

#date "the offense was committed" (date 2005 2 10)
def committed : Day := date 2005 2 10

/-- 304 grams of codeine liquid, adulterants and dilutants included, in mg. -/
def weight : Nat := 304_000

/-- One previous felony conviction; its date is not given (placeholder). -/
def prior : RepeatFelonyOffenders.Prior :=
  { kind := .other, offenseDay := day 2000 1 1, daysToFinal := 365 }

/-- An offense of grade `g` tried with the one prior felony. -/
def withPrior (g : Grade) : RepeatFelonyOffenders.Facts :=
  { grade := g, priors := [prior] }

#rules (withPrior (ControlledSubstancePossession.grade .pg1 weight)) committed
#rules ControlledSubstancePossession.Group.pg1 weight

#claim "Possession of 200 to 400 g of Penalty Group 1 codeine is a first degree felony" :
  ControlledSubstancePossession.grade .pg1 weight = .first

#claim "Possession of 200 to 400 g of Penalty Group 4 codeine is a second degree felony" :
  ControlledSubstanceDelivery.possGrade ControlledSubstanceDelivery.avoirdupois .pg4 weight
    = .second

#claim "Possession with intent to deliver, PG1: life or 10 to 99 years, fine to $100,000" :
  ControlledSubstanceDelivery.punishmentOn committed .pg1 weight
    = some ⟨.years 10, .life, 100_000⟩

#claim "Possession with intent to deliver, PG3 or PG4: a first degree felony" :
  ControlledSubstanceDelivery.gradeOn committed .pg3 weight = some (some .first) ∧
  ControlledSubstanceDelivery.gradeOn committed .pg4 weight = some (some .first)

#claim "First degree: 5 years to life, $10,000; second degree: 2 to 20 years, $10,000" :
  minConfinement .first = .years 5 ∧ maxConfinement .first = .life ∧ maxFine .first = 10_000 ∧
  minConfinement .second = .years 2 ∧ maxConfinement .second = .years 20 ∧
  maxFine .second = 10_000

#claim "With a prior felony a second degree felony is punished as a first degree felony" :
  RepeatFelonyOffenders.punishmentOn committed (withPrior .second) = some (.forGrade .first)

#claim "With a prior felony a first degree felony carries life or 15 to 99 years" :
  RepeatFelonyOffenders.punishmentOn committed (withPrior .first) = some (.lifeOrTerm 15)

#claim "PG4 delivery would be 5 years minimum, 15 with the prior (PG1 delivery: 10)" :
  minConfinement .first = .years 5 ∧
  (RepeatFelonyOffenders.punishmentOn committed (withPrior .first)).map
    RepeatFelonyOffenders.minimum = some (.years 15) ∧
  (ControlledSubstanceDelivery.punishmentOn committed .pg1 weight).map (·.min)
    = some (.years 10)

#claim "Punishment charge (15 years to life, $10,000) fits PG1 possession with one prior" :
  (RepeatFelonyOffenders.punishmentOn committed
    (withPrior (ControlledSubstancePossession.grade .pg1 weight))).map
      RepeatFelonyOffenders.minimum = some (.years 15) ∧
  maxFine (ControlledSubstancePossession.grade .pg1 weight) = 10_000

#claim "PG4 possession with the prior would have been 5 to 99 years: not the offense tried" :
  (RepeatFelonyOffenders.punishmentOn committed
    (withPrior (ControlledSubstanceDelivery.possGrade
      ControlledSubstanceDelivery.avoirdupois .pg4 weight))).map
      RepeatFelonyOffenders.minimum = some (.years 5)

#rejected "The offense tried was Penalty Group 4 possession (charge minimum 15 years)" :
  (RepeatFelonyOffenders.punishmentOn committed
    (withPrior (ControlledSubstanceDelivery.possGrade
      ControlledSubstanceDelivery.avoirdupois .pg4 weight))).map
      RepeatFelonyOffenders.minimum = some (.years 15)

#rejected "The offense tried was Penalty Group 3 possession (charge minimum 15 years)" :
  (RepeatFelonyOffenders.punishmentOn committed
    (withPrior (ControlledSubstancePossession.grade .pg3 weight))).map
      RepeatFelonyOffenders.minimum = some (.years 15)

end Cases.C2944121
