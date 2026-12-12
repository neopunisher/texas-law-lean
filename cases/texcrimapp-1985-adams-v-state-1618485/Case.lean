import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1618485

#date "the offense was committed" (date 1978 7 15)

/-- Valerie Campbell: co-defendant; she gagged and bound the victim. -/
def campbell : Witness := { chargedSameOrLesser := true, affirmativeAct := true }

/-- Apart from Campbell: a neighbour puts appellant at the house that morning
with Campbell; appellant's fingerprint on a file cabinet; the pants suit she had
been wearing found there, bloody and rolled in a bloody sheet. -/
def otherEvidence : List Item := [.withAccompliceNearOffense, .physicalTrace]

#rules campbell otherEvidence

#claim "Campbell was an accomplice as a matter of law" :
  accompliceStatus campbell = .asMatterOfLaw

#claim "So art. 38.14 asked for corroboration" : corroborationRequired campbell = true

#claim "The other evidence tends to connect appellant: the conviction is sustained" :
  maySustainConviction campbell otherEvidence = true

end Cases.C1618485
