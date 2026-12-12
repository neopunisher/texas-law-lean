import TxLaw.Cases.Harness
import TxLaw.Rules.PR.HomesteadSize
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1987-inwood-north-v-harris-1621057/case.md`, formalized. -/

namespace Cases.C1621057

#date "the opinion was decided (suit date not given)" (date 1987 7 15)

/-- The homeowners' house, a homestead from after they took title. -/
def home : PR.HomesteadSize.Home := { claimant := .family }

/-- The assessment lien of the December 1980 declaration. It is not for purchase
money (the court: no vendor's lien), taxes or improvements contracted for on the
homestead. -/
def assessmentLien : PR.HomesteadSize.Encumbrance := .other

/-- The declaration was recorded in December 1980; the homeowners bought in
1981-83, so the lien attached before any of the homes was a homestead. -/
def attachedBeforeHomestead : Bool := true

#rules home

#claim "The pre-existing assessment lien may be foreclosed against the homestead" :
  PR.HomesteadSize.s41001a (some assessmentLien) attachedBeforeHomestead = true

#rejected "Court of appeals: the homestead laws preclude foreclosure" :
  PR.HomesteadSize.s41001a (some assessmentLien) attachedBeforeHomestead = false

end Cases.C1621057
