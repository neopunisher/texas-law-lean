import TxLaw.Cases.Harness
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.AssaultGrading

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2936896

/-! The court compared the 1986 offense with the text of §§ 22.01 and 22.02 in
force when the revocation warrant issued, 12 May 2002. -/

#date "the pre-revocation warrant issued (the text the court compared)" (date 2002 5 12)
def revoked : Day := date 2002 5 12

/-- The conduct of 31 January 1986 as the conviction fixes it: bodily injury to a
peace officer known to be one, on duty, with no deadly weapon alleged. -/
def byrd : Facts :=
  { injury := { pain := true },
    injuryMens := some .reckless,
    victim := { roles := [.peaceOfficer], actorKnewRole := true, performingDuty := true } }

#rules byrd revoked

#claim "Not an aggravated assault under the 2002 § 22.02: no serious bodily injury and no deadly weapon" :
  aggravatedGradeOn revoked byrd = .noOffense

#claim "The successor is the 2002 § 22.01: third degree felony against a public servant" :
  simpleGradeOn revoked byrd = .offense .third

#rejected "The 1986 offense is a first or second degree felony under § 22.02 as it stood at revocation" :
  aggravatedGradeOn revoked byrd = .offense .first ∨
    aggravatedGradeOn revoked byrd = .offense .second

end Cases.C2936896
