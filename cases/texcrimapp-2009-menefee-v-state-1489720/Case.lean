import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
import TxLaw.Rules.HS.ControlledSubstanceDelivery
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2009-menefee-v-state-1489720/case.md`, formalized. -/

namespace Cases.C1489720

/-! ## Art. 1.15: the evidence behind the plea -/

#date "the plea was taken (representative day)" (date 2006 6 1)
def pleaded : Day := date 2006 6 1

/-- The written stipulation, which left out "possess". -/
def stipulation : CR.PleasAndWaivers.Evidence :=
  { form := .writtenStipulation,
    covers := ["intent to deliver", "cocaine", "one to four grams"] }

/-- "Guilty, Your Honor", to the charge in the indictment. -/
def colloquy : CR.PleasAndWaivers.Evidence :=
  { form := .pleaItself,
    covers := ["possession", "intent to deliver", "cocaine", "one to four grams"] }

def conviction : CR.PleasAndWaivers.Conviction :=
  { elements := ["possession", "intent to deliver", "cocaine", "one to four grams"],
    evidence := [stipulation, colloquy] }

#rules conviction pleaded

#claim "The evidence does not satisfy art. 1.15" :
  CR.PleasAndWaivers.evidenceSatisfied conviction pleaded = false

#claim "The element not shown is possession" :
  CR.PleasAndWaivers.unproved conviction.elements conviction.evidence conviction.consent pleaded
    = ["possession"]

#rejected "Court of appeals: the plea colloquy supplied the missing element" :
  CR.PleasAndWaivers.evidenceSatisfied conviction pleaded = true

/-! ## The offense and the range -/

#date "the offense was committed (representative day)" (date 2006 1 1)
def committed : Day := date 2006 1 1

/-- Cocaine (Penalty Group 1), possessed with intent to deliver, 1 to 4 grams. -/
def offense : HS.ControlledSubstanceDelivery.Facts :=
  { group := .pg1, conduct := .possessWithIntent,
    weight := HS.ControlledSubstanceDelivery.grams 2 }

#rules offense committed

#claim "Possession of 1 to 4 grams of cocaine with intent to deliver is a second degree felony" :
  HS.ControlledSubstanceDelivery.gradeOn committed .pg1 offense.weight = some (some .second)
    ∧ HS.ControlledSubstanceDelivery.gradeOn committed .pg1 1000 = some (some .second)
    ∧ HS.ControlledSubstanceDelivery.gradeOn committed .pg1 3999 = some (some .second)

/-- First degree by the school-zone allegation (§ 481.134, not modelled), with
one previous felony conviction. -/
def enhanced : PE.RepeatFelonyOffenders.Facts :=
  { grade := .first, priors := [{}] }

#rules enhanced committed

#claim "Punishable as an enhanced first degree felon: 15 to 99 years or life" :
  PE.RepeatFelonyOffenders.punishmentOn committed enhanced = some (.lifeOrTerm 15)

end Cases.C1489720
