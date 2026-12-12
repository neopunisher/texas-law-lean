import TxLaw.Authority

/-!
# What makes a communication an offer

*City of Houston v. Williams*, 353 S.W.3d 128, 138 (Tex. 2011), quoting
Restatement (Second) of Contracts § 2(1) through *Montgomery County Hospital
District v. Brown*, 965 S.W.2d 501 (Tex. 1998): a promise is a manifestation of
intention to act or refrain in a specified way. *In re Ford Motor* (2026) cites
it for "an intent to act in a specific way upon completion of the offeree's
performance"; *Williams* says the former and applies it to a unilateral
contract accepted by performance.
-/

namespace TxLaw.Precedent.ContractOffer

open TxLaw.Authority

def williams : Node :=
  { key := "353_SW3d_128", kind := .precedent
    cite := "City of Houston v. Williams, 353 S.W.3d 128, 138 (Tex. 2011)"
    supplies := "A promise whose acceptance will form a contract is a manifestation of intention to act or refrain in a specified way, so made as to justify a promisee in understanding that a commitment has been made."
    source := "data/raw/scotx/precedents/353_SW3d_128.txt"
    words := "A promise, acceptance of which will form a contract, ‘is a manifestation of intention to act or refrain from acting in a specified way, so made as to justify a promisee in understanding that a commitment has been made."
    alsoRelies := ["Montgomery Cnty. Hosp. Dist. v. Brown, 965 S.W.2d 501 (Tex. 1998)",
      "Restatement (Second) of Contracts § 2(1)"] }

/-- A communication said to be an offer. -/
structure Communication where
  /-- It is the defendant's own. -/
  fromDefendant : Bool
  /-- It shows the speaker's intention that the speaker itself will act, or
  refrain, in a specified way. -/
  ownIntentToAct : Bool
  /-- A promisee would be justified in understanding a commitment was made. -/
  soundsLikeCommitment : Bool
  deriving DecidableEq, Repr

def isOffer (c : Communication) : Bool :=
  c.fromDefendant && c.ownIntentToAct && c.soundsLikeCommitment

/-- Praising what somebody else will do offers nothing, however inviting. -/
theorem no_own_intent_no_offer (c : Communication) (h : c.ownIntentToAct = false) :
    isOffer c = false := by
  simp [isOffer, h]

end TxLaw.Precedent.ContractOffer
