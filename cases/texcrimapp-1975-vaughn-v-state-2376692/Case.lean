import TxLaw.Cases.Harness
import TxLaw.Rules.PE.AssaultGrading
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2376692

#date "the offense was committed" (date 1974 6 30)
def committed : Day := date 1974 6 30

/-- The injury the intruder was held to intend: mental impairment to a girl of
eleven. -/
def intended : PE.AssaultGrading.Facts :=
  { injury := { seriousMental := true }, injuryMens := some .intentional,
    victim := { age := 11 } }

/-- Whether § 22.04, on the day, makes the intended injury a felony. -/
def intendedIsFelony : Bool :=
  match PE.AssaultGrading.injuryGradeOn committed intended with
  | .offense g => g.isFelony
  | _ => false

/-- The entry: a kicked-in apartment door, at night, without consent. -/
def entry : PE.RobberyAndBurglary.BurglaryFacts :=
  { premises := { enclosed := true, intendedForUse := true, adaptedForOvernight := true },
    bodyInside := true, intentOnEntry := [{ felony := intendedIsFelony }] }

#rules intended committed
#rules entry committed

#claim "The intended offense is injury to a child, second degree felony" :
  PE.AssaultGrading.injuryGradeOn committed intended = .offense .second

#rejected "dissent: injury to a child may be only a misdemeanor, so no felony intent is alleged" :
  ([({ substantialRiskOfDeath := true } : PE.AssaultGrading.Injury),
    { seriousPhysicalDeficiency := true }, { seriousMental := true }, { deformity := true }].any
    fun i => [PE.AssaultGrading.Mens.intentional, .knowing, .reckless, .criminalNegligence].any
      fun m =>
        match PE.AssaultGrading.injuryGradeOn committed
            { intended with injury := i, injuryMens := some m } with
        | .offense g => !g.isFelony
        | _ => false) = true

#claim "Entry of the habitation with that intent is burglary: conviction affirmed" :
  PE.RobberyAndBurglary.burglaryOn committed entry = true

end Cases.C2376692
