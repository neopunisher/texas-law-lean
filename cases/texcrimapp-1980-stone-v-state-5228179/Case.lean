import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1980-stone-v-state-5228179/case.md`, formalized. -/

namespace Cases.C5228179

open TxLaw.Rules.PE.RobberyAndBurglary (RobberyFacts s2902a1 s2902a2 s2903a1 s2903a2)

#date "the trial (stand-in: before the appeal was abated in November 1976)" (date 1976 1 1)
def trialDay : Day := date 1976 1 1
def decided : Day := date 1980 6 18

/-- The indictment: threat, aggravated by using and exhibiting a handgun. -/
def indictmentCovers (f : RobberyFacts) : Bool := s2902a2 f && s2903a2 f

/-- The charge: injury or threat, aggravated by serious bodily injury or a gun. -/
def chargeConvicts (f : RobberyFacts) : Bool :=
  (s2902a1 f || s2902a2 f) && (s2903a1 f || s2903a2 f)

/-- A finding the charge accepts: a knowing serious injury, no threat, no gun. -/
def seriousInjury : RobberyFacts :=
  { harm := { physicalPain := true, substantialRiskOfDeath := true }, harmMental := .knowing }

def review : Review :=
  { trial := trialDay, appealDecided := decided, complaint := none,
    convictsOnUnallegedTheory := chargeConvicts seriousInjury && !indictmentCovers seriousInjury }

#rules review

#claim "The charge authorized conviction under § 29.03(a)(1), which was not alleged" :
  chargeConvicts seriousInjury = true ∧ indictmentCovers seriousInjury = false

#claim "Reversed for fundamental error in the charge" :
  reversal { review with trial := trialDay, appealDecided := decided } = some true

end Cases.C5228179
