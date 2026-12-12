import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CulpabilityAndParties
import TxLaw.Rules.CR.StatementsAndSuppression
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.CulpabilityAndParties
open TxLaw.Rules.CR.StatementsAndSuppression (Witness accompliceStatus accompliceCharge)
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-2013-zamora-v-state-2947536/case.md`, formalized. -/

namespace Cases.C2947536

-- the shooting at Chilos was in 2005; the opinion gives no day
#date "the offense was committed" (date 2005 9 1)
def committed : Day := date 2005 9 1

/-! ## The witness the holding is about

A witness who conspired to commit another felony, where the charged killing was
committed in furtherance of it and should have been anticipated, but who did not
intend the killing and was not charged. -/

def plot : Conspiracy :=
  { inFurtherance := true, shouldHaveBeenAnticipated := true, intendedIt := false }

def coconspirator : Witness :=
  { testifiesAtTrial := true, chargedSameOrLesser := false,
    affirmativeAct := true, sharedIntent := false, liableAsConspirator := true }

/-! ## The instruction nobody asked for on that theory -/

def omitted : Instruction :=
  { subject := .accompliceWitness, requested := false, raisedByEvidence := true }

#rules ({ conspiracy := some plot } : Party) committed
#rules coconspirator
#rules omitted

#claim "Such a witness is a party to the charged offense under § 7.02(b)" :
  s7_01a { conspiracy := some plot } = true

#claim "A witness liable as a co-conspirator party is an accomplice (art. 38.14)" :
  accompliceStatus coconspirator ≠ .notAccomplice

#claim "The accomplice instruction is law applicable to the case, owed unasked" :
  mustGiveUnasked .accompliceWitness = true

#claim "Leaving it out is charge error though not requested" :
  isError omitted = true

#rejected "Court of appeals: the complaint was forfeited for want of a request on this theory" :
  isError omitted = false

#claim "The unpreserved complaint is still reviewed, for egregious harm" :
  s3619 false .egregious = true

end Cases.C2947536
