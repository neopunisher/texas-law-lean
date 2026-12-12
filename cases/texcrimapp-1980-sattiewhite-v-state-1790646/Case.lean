import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1980-sattiewhite-v-state-1790646/case.md`, formalized. -/

namespace Cases.C1790646

open TxLaw.Rules.PE.RobberyAndBurglary (RobberyFacts s2902a2 s2903a2)

#date "the trial (stand-in: the opinion gives no trial date)" (date 1977 1 1)
def trialDay : Day := date 1977 1 1
def decided : Day := date 1980 5 7

/-- The indicted legal theory: in the course of theft, threat by using and
exhibiting a gun. The further words "from said complainant, the owner ...
without the effective consent" describe the theft; they add no theory. -/
def indictmentCovers (f : RobberyFacts) : Bool := s2902a2 f && s2903a2 f

/-- The application paragraph: the same theory, without those words. -/
def chargeConvicts (f : RobberyFacts) : Bool := s2902a2 f && s2903a2 f

/-- The State's proof: the cashier threatened with a gun, no money taken. -/
def proved : RobberyFacts :=
  { timing := .duringAttempt, threatened := true, threatMental := .intentional,
    weapon := { possessed := true, firearm := true, shown := true, wielded := true } }

def review : Review :=
  { trial := trialDay, appealDecided := decided, complaint := none,
    convictsOnUnallegedTheory := chargeConvicts proved && !indictmentCovers proved,
    lawNeverApplied := false }

#rules review

#claim "On rehearing: omitting the descriptive theft details is not fundamental error" :
  reversal { review with trial := trialDay, appealDecided := decided } = some false

#rejected "Panel opinion on original submission: fundamental error, reversed" :
  reversal { review with trial := trialDay, appealDecided := decided } = some true

#claim "The proof is aggravated robbery under the indicted theory" :
  indictmentCovers proved = true

end Cases.C1790646
