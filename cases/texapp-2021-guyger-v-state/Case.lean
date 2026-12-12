import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SelfDefense
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.SelfDefense

/-! The facts of `cases/texapp-2021-guyger-v-state/case.md`, formalized. -/

namespace Cases.GuygerVState

#date "the shooting" (date 2018 9 6)
def committed : Day := date 2018 9 6

/-- The shooting on the findings the court of appeals said a jury could make:
another's apartment, a gun fired, a belief that was not reasonable, and no
reason to believe the man had forced his way into her own home. -/
def guyger : Encounter :=
  { place := .anothersPremisesUninvited, capableOfDeathOrSBI := true,
    believedForceNecessary := true, believedDeadlyNecessary := true,
    foundReasonable := false, knewForcibleEntry := false }

/-- What she said she was mistaken about: whose apartment it was, and that the
man in it was an intruder. Not whether someone was there. -/
def guygerMistake : Mistake :=
  { mistakenAbout := [.whosePlace, .otherIsIntruder], foundReasonable := false }

#rules guyger committed
#rules guygerMistake committed

#claim "Mistake of fact did not apply: her mistake did not negate the intent to kill (the instruction was not warranted)" :
  mistakeRaisedOn committed guygerMistake = some false

#claim "Murder stands (she testified she intended to kill)" :
  homicideAfterMistakeOn committed .intentional guygerMistake = some (some .murder)

#rejected "Appellant: if neither her mistake nor her belief was reasonable, she was guilty only of criminally negligent homicide" :
  homicideAfterMistakeOn committed .intentional guygerMistake = some (some .criminallyNegligentHomicide)

#claim "Self-defense was submitted to the jury: her own account raises it (trial court, not an appellate holding)" :
  selfDefenseRaised guyger = true

#claim "The § 9.32(b) presumption of reasonableness did not help her" :
  presumedOn committed guyger = some false

#claim "The evidence supports the jury's rejection of self-defense" :
  justifiedOn committed guyger = some false

#claim "Her admission that she could have taken cover and called for backup could count against her: § 9.32(d) does not protect one with no right to be there" :
  retreatMayBeConsidered guyger = true

/-! Hypotheticals, not claims about what any court held. -/

-- The result turns on the finding of reasonableness: found the other way, the
-- same facts are justified.
example : justified { guyger with foundReasonable := true } = true := by decide

-- And on "reason to believe": had the jury found she had reason to believe a
-- man had forced his way into her occupied home, the text would presume her
-- belief reasonable, whatever the jury thought of it.
example : justified { guyger with knewForcibleEntry := true } = true := by decide

-- The dissent's point: with a right to be present, retreat could not be weighed.
example : retreatMayBeConsidered { guyger with place := .ownPremises } = false := by decide

end Cases.GuygerVState
