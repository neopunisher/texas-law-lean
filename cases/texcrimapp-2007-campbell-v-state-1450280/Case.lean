import TxLaw.Cases.Harness
import TxLaw.Rules.HS.ControlledSubstancePossession
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2007-campbell-v-state-1450280/case.md`, formalized. -/

namespace Cases.C1450280

open TxLaw.Rules.HS.ControlledSubstancePossession (Group)
open TxLaw.Rules.PE

-- The opinion gives no offense date; 1 January 2005 stands in (see case.md).
#date "the offense was committed (stand-in)" (date 2005 1 1)
def committed : Day := date 2005 1 1

/-- "more than one gram, but less than four grams": 2 g, in milligrams. -/
def chargedWeight : Nat := 2000

/-- "actually less than one gram": 500 mg. -/
def provedWeight : Nat := 500

/-- The two alleged prior felonies, pleaded true. Their dates are not given;
placeholders in the sequence § 12.42(d) asks. -/
def first : RepeatFelonyOffenders.Prior :=
  { kind := .other, offenseDay := day 1990 1 1, daysToFinal := 365 }
def second : RepeatFelonyOffenders.Prior :=
  { kind := .other, offenseDay := day 1995 1 1, daysToFinal := 365 }

/-- Simple possession of less than one gram, with the two priors. -/
def simple : RepeatFelonyOffenders.Facts :=
  { grade := HS.ControlledSubstancePossession.grade .pg1 provedWeight,
    priors := [first, second] }

/-- The same in a drug-free zone: § 481.134(d)(1) (no block) makes it a third
degree felony. -/
def inZone : RepeatFelonyOffenders.Facts :=
  { grade := .third, priors := [first, second] }

#rules simple committed
#rules Group.pg1 provedWeight

#claim "Charged: more than 1 g, less than 4 g of cocaine is a third degree felony" :
  HS.ControlledSubstancePossession.grade .pg1 chargedWeight = .third

#claim "Proved: less than 1 g of cocaine is a state jail felony" :
  HS.ControlledSubstancePossession.grade .pg1 provedWeight = .stateJail

#claim "Simple possession with two priors could be enhanced only to a second degree felony" :
  RepeatFelonyOffenders.punishmentOn committed simple = some (.forGrade .second)

#claim "Third degree (drug-free zone) with two priors: habitual, 25 to 99 years or life" :
  RepeatFelonyOffenders.punishmentOn committed inZone = some (.lifeOrTerm 25)

#rejected "Court of appeals: the punishment for the conviction is in the second degree range" :
  RepeatFelonyOffenders.punishmentOn committed inZone = some (.forGrade .second)

end Cases.C1450280
