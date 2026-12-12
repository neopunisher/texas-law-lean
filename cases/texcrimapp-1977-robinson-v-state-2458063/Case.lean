import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1977-robinson-v-state-2458063/case.md`, formalized. -/

namespace Cases.C2458063

open TxLaw.Rules.PE.RobberyAndBurglary (RobberyFacts s2902a1 s2902a2 s2903a1 s2903a2)

#date "the trial (stand-in: the opinion gives no trial date)" (date 1976 1 1)
def trialDay : Day := date 1976 1 1
def decided : Day := date 1977 7 13

/-- What count one alleged: threat with intent or knowledge (§ 29.02(a)(2)),
aggravated by using and exhibiting a pistol (§ 29.03(a)(2)). -/
def indictmentCovers (f : RobberyFacts) : Bool := s2902a2 f && s2903a2 f

/-- What the application paragraph let the jury convict on: injury (even
reckless) or threat, aggravated by serious bodily injury or a deadly weapon. -/
def chargeConvicts (f : RobberyFacts) : Bool :=
  (s2902a1 f || s2902a2 f) && (s2903a1 f || s2903a2 f)

/-- A finding the charge accepts: a reckless serious injury, no threat, no weapon. -/
def recklessInjury : RobberyFacts :=
  { harm := { physicalPain := true, substantialRiskOfDeath := true }, harmMental := .reckless }

def review : Review :=
  { trial := trialDay, appealDecided := decided, complaint := none,
    convictsOnUnallegedTheory := chargeConvicts recklessInjury && !indictmentCovers recklessInjury }

#rules review

#claim "The charge reached a theory count one did not allege" :
  chargeConvicts recklessInjury = true ∧ indictmentCovers recklessInjury = false

#claim "Count one reversed for fundamental error although no objection was made" :
  reversal { review with trial := trialDay, appealDecided := decided } = some true

end Cases.C2458063
