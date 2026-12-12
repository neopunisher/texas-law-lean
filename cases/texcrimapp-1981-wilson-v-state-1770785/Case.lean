import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1981-wilson-v-state-1770785/case.md`, formalized. -/

namespace Cases.C1770785

open TxLaw.Rules.PE.RobberyAndBurglary (RobberyFacts s2902a1 s2903a1 s2903a2)

#date "the trial (stand-in: the opinion gives no trial date)" (date 1978 1 1)
def trialDay : Day := date 1978 1 1
def decided : Day := date 1981 12 23

/-- The indictment: intentionally and knowingly cause serious bodily injury,
using and exhibiting a pistol. -/
def indictmentCovers (f : RobberyFacts) : Bool :=
  s2902a1 f && f.harmMental.atLeastKnowing && (s2903a1 f || s2903a2 f)

/-- The charge: "intentionally or knowingly or recklessly cause bodily injury",
using or exhibiting a pistol. -/
def chargeConvicts (f : RobberyFacts) : Bool := s2902a1 f && s2903a2 f

/-- A finding the charge accepts: a reckless injury with the pistol in use. -/
def recklessInjury : RobberyFacts :=
  { harm := { physicalPain := true }, harmMental := .reckless,
    weapon := { possessed := true, firearm := true, shown := true } }

def review : Review :=
  { trial := trialDay, appealDecided := decided, complaint := none,
    convictsOnUnallegedTheory := chargeConvicts recklessInjury && !indictmentCovers recklessInjury }

#rules review

#claim "The charge allowed conviction on a reckless injury, which was not alleged" :
  chargeConvicts recklessInjury = true ∧ indictmentCovers recklessInjury = false

#claim "Rehearing granted: reversed for fundamental error in the charge" :
  reversal { review with trial := trialDay, appealDecided := decided } = some true

end Cases.C1770785
