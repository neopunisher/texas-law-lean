import TxLaw.Cases.Harness
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.AssaultGrading

/-! The facts of `cases/texcrimapp-2016-marshall-v-state-5446288/case.md`, formalized. -/

namespace Cases.C5446288

-- The opinion prints 2005, before § 22.01(b)(2)(B) existed; see case.md.
#date "the offense was committed (stand-in: the clause charged dates from 1 September 2009)"
  (date 2010 9 5)
def committed : Day := date 2010 9 5

/-- A pillow held over his wife's face; her breathing was impeded. No pain or
other injury is entered. -/
def pillow : Facts := {
  injury := { impededBreathing := true }, injuryMens := some .knowing,
  victim := { tie := some .spouse } }

#rules pillow committed

#rejected "Impeding breathing alone, with no other bodily injury shown, is no assault" :
  simpleGradeOn committed pillow = .noOffense

#claim "Assault on a family member by impeding breathing is a third-degree felony" :
  simpleGradeOn committed pillow = .offense .third

-- On the date the opinion prints, the clause charged did not yet exist.
example : simpleGradeOn (date 2005 9 5) pillow = .offense .classA := by decide

end Cases.C5446288
