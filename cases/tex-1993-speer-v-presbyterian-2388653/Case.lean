import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
import TxLaw.Precedent.Mootness
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2388653

#date "the appeal was decided" (date 1993 2 3)

/-- Injunction and declaration only, after the position was abolished. -/
def speersSuit : Suit :=
  { injuryToPlaintiff := true, traceableToDefendant := true,
    judgmentWouldRemedy := false, disputeStillLive := false }

/-- Fees under art. 5221k § 7.01(e), to a prevailing party. -/
def feeRequest : TxLaw.Precedent.Mootness.FeeClaim :=
  { basis := .prevailingPartyOnly, pending := true, prevailedBeforeMoot := false }

#rules speersSuit

#claim "The appeal is moot and not justiciable" :
  justiciable speersSuit = false

#rejected "Dissent and applicant: the merits should be decided" :
  justiciable speersSuit = true

#claim "The fee request does not keep the case alive" :
  TxLaw.Precedent.Mootness.keepsAlive feeRequest = false

end Cases.C2388653
