import TxLaw.Rules.Core

/-!
# Insurance Code § 541.060: unfair settlement practices

From the official text, current through 2025.

**Modelled.** The nine practices with the exceptions in their words, and (b).

**Not modelled.** The cause of action and damages (§§ 541.151, 541.152), and
what is prompt, reasonable or reasonably clear (findings). A reading aid, not
legal advice.
-/

namespace TxLaw.Rules.IN.UnfairSettlement

inductive TaxReturnReason where
  | courtOrder | fireLoss | lostProfitsOrIncome | none
  deriving DecidableEq, Repr

inductive Practice where
  | misrepresents                                   -- (1)
  | noGoodFaithSettlement                           -- (2)(A)
  | leverageOtherClaim (paymentIsEvidence : Bool)   -- (2)(B)
  | noExplanation                                   -- (3)
  | noCoverageAnswer                                -- (4)
  | delayForOtherCoverage (policyProvides : Bool)   -- (5)
  | fullReleaseOnPartPayment (compromiseOfDisputed : Bool)  -- (6)
  | noInvestigation                                 -- (7)
  | autoDelayForOtherInsurance                      -- (8)
  | demandTaxReturns (reason : TaxReturnReason)     -- (9)
  deriving DecidableEq, Repr

/-- (a): the practice is unfair, as to a claim by an insured or beneficiary. -/
def unfair : Practice → Bool
  | .leverageOtherClaim evidence => !evidence
  | .delayForOtherCoverage provides => !provides
  | .fullReleaseOnPartPayment compromise => !compromise
  | .demandTaxReturns reason => reason == .none
  | _ => true

inductive Claimant where
  | insured | beneficiary | thirdPartyAgainstInsured
  deriving DecidableEq, Repr

/-- (b): (a) gives a third-party liability claimant no cause of action. -/
def actionable (c : Claimant) (p : Practice) : Bool := c != .thirdPartyAgainstInsured && unfair p

/-! ## Statements and proofs -/

def cites : List (Code × String) := [(.IN, "541.060")]

#guard citesExist cites

/-- **No third party sues on this section**, whatever the insurer did. -/
theorem third_party_none (p : Practice) : actionable .thirdPartyAgainstInsured p = false := rfl

example : actionable .insured .noInvestigation = true := by decide
example : unfair (.fullReleaseOnPartPayment true) = false := by decide
example : unfair (.demandTaxReturns .fireLoss) = false := by decide
example : unfair (.demandTaxReturns .none) = true := by decide

end TxLaw.Rules.IN.UnfairSettlement
