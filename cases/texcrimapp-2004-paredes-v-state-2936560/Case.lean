import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CulpabilityAndParties
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.CulpabilityAndParties
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-2004-paredes-v-state-2936560/case.md`, formalized. -/

namespace Cases.C2936560

#date "the offense was committed" (date 2000 9 17)
def committed : Day := date 2000 9 17

/-! ## Who testified, and what each did (art. 38.14) -/

/-- John Saenz: a co-defendant whose out-of-court statements came in; he did
not testify. -/
def john : Witness :=
  { testifiesAtTrial := false, chargedSameOrLesser := true,
    affirmativeAct := true, sharedIntent := true }

/-- Priscilla Saenz: told to leave before the victim came, may have suspected
foul play, came home after the killings and later bought gas and cigarettes. -/
def priscilla : Witness := { onlyPresentKnewOrHelpedAfter := true }

/-- Thomas Ayala: arrived after the killings and helped dispose of the bodies. -/
def ayala : Witness := { onlyPresentKnewOrHelpedAfter := true }

/-- Julio Gonzalez: summoned after the killings; loaded and drove the bodies. -/
def gonzalez : Witness := { onlyPresentKnewOrHelpedAfter := true }

/-! ## Were the three parties? (§§ 7.01, 7.02) -/

/-- An agreement to help dispose of the bodies, made after the killings: the
murders were not committed "in the attempt to carry out" it. -/
def agreedAfterward : Conspiracy :=
  { inAttemptToCarryOut := false, inFurtherance := false,
    shouldHaveBeenAnticipated := false }

/-- One who helped only afterward: nothing done before or during the offense. -/
def helpedAfterward : Party :=
  { complicity := some { required := some .intentional, knewOfOffense := true },
    conspiracy := some agreedAfterward }

#rules john
#rules priscilla
#rules helpedAfterward committed

#claim "No accomplice-witness instruction for John, who did not testify" :
  accompliceCharge john = .none

#rejected "Appellant: instruct that John, whose statements came in, is an accomplice" :
  accompliceCharge john = .instructAccomplice

#claim "No accomplice-witness instruction for Priscilla" :
  accompliceCharge priscilla = .none

#claim "No accomplice-witness instruction for Ayala" :
  accompliceCharge ayala = .none

#claim "No accomplice-witness instruction for Gonzalez" :
  accompliceCharge gonzalez = .none

#claim "Those who only helped afterward were not parties to the murders" :
  s7_01a helpedAfterward = false

#rejected "Appellant: they were accomplices as conspirators under § 7.02(b)" :
  s7_02bOn committed agreedAfterward = true

end Cases.C2936560
