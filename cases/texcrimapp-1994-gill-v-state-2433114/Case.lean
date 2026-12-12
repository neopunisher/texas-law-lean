import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1994-gill-v-state-2433114/case.md`, formalized. -/

namespace Cases.C2433114

open TxLaw.Rules.CR.StatementsAndSuppression

#date "the offense was committed (5 February 1990)" (date 1990 2 5)

/-- Steve Evans, who testified that he and Gill entered the house, he threw the
blanket and the two fled with the sack. -/
def evans : Witness := { affirmativeAct := true, sharedIntent := true }

/-- The non-accomplice evidence as the court lists it: the robbery happened;
opportunity (acquaintance, lived near); shortly after, Gill and Evans seen
together and acting secretively; jointly holding items matching those taken. -/
def otherEvidence : List Item :=
  [.offenseOccurred, .motiveOrOpportunity, .withAccompliceNearOffense, .suspiciousConduct,
   .fruitsOrWeapon]

#rules evans otherEvidence

#claim "Evans is an accomplice as a matter of law and must be corroborated" :
  accompliceStatus evans = .asMatterOfLaw ∧ corroborationRequired evans = true

#claim "The non-accomplice evidence satisfied art. 38.14" :
  maySustainConviction evans otherEvidence = true

#rejected "Court of appeals: insufficient, possession of the loot being only joint" :
  maySustainConviction evans otherEvidence = false

end Cases.C2433114
