import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 15, Subchapters 15A and 15B: contracting with a person indebted to the County; the federal procurement policy

A rules block for the county's policy under Local Government Code § 262.0276
(Orders of 3-30-2004 and 10-27-2009) and the one-paragraph Federal
Procurement Policy (Order of 7-30-2019), written from the county code text in
`data/derived/harris/text.jsonl`, in three passes as in `TxLaw.Rules.Theft`:
1. types, 2. the text clause by clause, 3. statements and proofs, with worked
cases.

What is modelled:

* "Notice": no award to a person indebted to the County absent a waiver; the
  policy's start date (purchases on or after November 1, 2009); the Tax Form;
  other debts (judgments, tolls, tickets, fines) count.
* "Procedure for Implementation": the two ways of verifying tax status, the
  renewal check, the seven exceptions (with the two that turn on facts tied to
  those facts), the contents of a waiver recommendation, the notice to the two
  lowest bidders before the Court meeting, and the savings clause that keeps a
  contract enforceable even if the rules were not followed.
* Subchapter 15B: federal program grant funds are governed by 2 C.F.R. 200, and
  where state/local and federal requirements differ "the more stringent" one
  governs.

Dates are `yyyymmdd` numbers; money in cents.

Findings, stated as theorems:

* The policy is wholly in the Court's discretion: every exception is "at the
  discretion of Commissioners Court", and the savings clause means a contract
  awarded in breach of the rules is still enforceable, so no vendor can rely on
  the rules (`breach_never_voids`).
* The procedure speaks only of "the vendor's tax payment status"; the
  Notice extends the policy to "other forms of debt", which the verification
  steps never check (`other_debt_bars_award` shows the policy still bars it).
* The "best interest" waiver exception (item 7) swallows the others: any
  indebted vendor can be awarded with it (`waiver_covers_everyone`).
* "Section 5 of this policy" (the waiver) is cited, but the text has no
  numbered sections; read as the seventh listed exception.

Not modelled: the HCTO's internal review, the "reasonably prompt" timing.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.ProcurementDebt

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- What the policy asks about a vendor. -/
structure Vendor where
  /-- Delinquent Harris County taxes, per the HCTO records. -/
  delinquentTaxes : Bool := false
  /-- "other forms of debt owed to the County such as court judgments, tolls,
  tickets, fines, etc." -/
  otherDebt : Bool := false
  /-- "all delinquent accounts are under a written payment plan with the County" -/
  allUnderPaymentPlan : Bool := false
  /-- "received a deferral on their tax account(s)" -/
  taxDeferral : Bool := false
  /-- Completed the Tax Form in the bid/RFP package, certifying all accounts. -/
  taxFormComplete : Bool := true
  deriving DecidableEq, Repr

/-- The seven exceptions the Court may apply "at the discretion of
Commissioners Court". -/
inductive Exception where
  | emergencyOrCalamity
  | soleSource
  | healthAndSafety
  /-- "personal property sold at a public auction or at a public going out of
  business sale" -/
  | auctionOrGoingOutOfBusiness
  | paymentPlan
  | deferral
  /-- "when Commissioners Court deems a waiver to be in the best interest of
  the County" -/
  | bestInterestWaiver
  deriving DecidableEq, Repr

/-- How a department verifies tax status: "(1) ... the HCTO property tax
system (ACT)" or "(2) ... sending to the HCTO the Tax Form or a list". -/
inductive Verification where
  | actSystem
  | sentToHCTO
  deriving DecidableEq, Repr

/-- One bidder's line in a waiver recommendation. -/
structure BidderLine where
  name : String
  /-- The amount of the bid, in cents. -/
  bid : Nat
  /-- "Whether all debts have been paid in full ... by the date and time that
  the award is made". `none` if the recommendation leaves it out. -/
  debtsPaid : Option Bool
  deriving DecidableEq, Repr

/-- What the Purchasing Department or PID presents with a waiver recommendation. -/
structure WaiverRecommendation where
  lowBidder : Option BidderLine
  nextLowBidder : Option BidderLine
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- Notice: "This policy is effective for all designated purchases on or after
November 1, 2009." -/
def effectiveDate : Nat := 20091101

def policyApplies (purchaseDate : Nat) : Bool := effectiveDate ≤ purchaseDate

/-- Notice: indebted means delinquent taxes, and "This policy will also apply to
other forms of debt owed to the County". -/
def indebted (v : Vendor) : Bool := v.delinquentTaxes || v.otherDebt

/-- Exceptions: whether the facts support an exception. The payment-plan and
deferral exceptions name facts about the vendor; the other five are judgments
the Court makes (emergency, sole source, health and safety, auction, best
interest) and the text gives no test for them, so they are open whenever the
Court invokes them. -/
def Exception.fits (v : Vendor) : Exception → Bool
  | .paymentPlan => v.allUnderPaymentPlan
  | .deferral => v.taxDeferral
  | _ => true

/-- Notice and Procedure: "Absent a waiver by Commissioners Court,
Commissioners Court will not award a contract to a person indebted to Harris
County"; "In the absence of a waiver ... a contract will not be awarded to a
vendor indebted to Harris County." `invoked` is the exception (if any) the
Court applies. -/
def mayAward (v : Vendor) (purchaseDate : Nat) (invoked : Option Exception) : Bool :=
  !policyApplies purchaseDate || !indebted v ||
    match invoked with
    | some e => e.fits v
    | none => false

/-- Notice: "All vendors must complete the Tax Form provided in the bid/RFP
package." Choice: an offer without it is not considered. -/
def offerConsidered (v : Vendor) : Bool := v.taxFormComplete

/-- Procedure: either verification method satisfies the duty. -/
def Verification.satisfiesDuty : Verification → Bool
  | .actSystem => true
  | .sentToHCTO => true

/-- Procedure: renewing vendors. "Unless the PD, PID, or any other County
Department has independently verified, the HCTO will verify the tax payment
status of all renewing vendors." -/
def hctoMustVerifyRenewal (independentlyVerified : Bool) : Bool := !independentlyVerified

/-- Procedure: "Those vendors with delinquent taxes may be requested to enter
into a written payment plan" (a permission, not a duty). -/
def mayRequestPaymentPlan (v : Vendor) : Bool := v.delinquentTaxes

/-- Procedure, waiver recommendation: name, amount and paid-in-full status for
both the low bidder and the next low bidder. -/
def BidderLine.complete (b : BidderLine) : Bool := b.name ≠ "" && b.debtsPaid.isSome

def WaiverRecommendation.complete (w : WaiverRecommendation) : Bool :=
  (match w.lowBidder with | some b => b.complete | none => false) &&
  (match w.nextLowBidder with | some b => b.complete | none => false)

/-- Procedure: "Prior to the Commissioners Court meeting, the Purchasing
Department/Public Infrastructure Department will send a notice to the lowest
bidder and the next lowest bidder". Days as day numbers. -/
def noticeTimely (noticeDay meetingDay : Nat) : Bool := noticeDay < meetingDay

/-- Procedure, last paragraph: "a contract awarded and entered into without
strictly following these rules shall remain enforceable". Whether the rules
were followed does not matter. -/
def enforceable (_rulesFollowed : Bool) : Bool := true

/-! ### Subchapter 15B: Federal Procurement Policy -/

/-- 15B: "any procurements conducted using federal grant funds are governed by
2 C.F.R. 200". -/
def governedBy2CFR200 (federalGrantFunds : Bool) : Bool := federalGrantFunds

/-- 15B: "Harris County and its subrecipients shall comply with the more
stringent regulations or procedures." Requirements are modelled as levels on
one scale (a higher number is stricter, e.g. a lower dollar threshold
expressed as a stricter level); the governing level is the larger. -/
def governingLevel (stateLocal federal : Nat) : Nat := max stateLocal federal

/-! ## 3. Statements and proofs -/

/-- Without an exception, an indebted vendor gets no award after the start date. -/
theorem no_award_to_indebted (v : Vendor) (d : Nat) (hd : effectiveDate ≤ d)
    (hi : indebted v = true) : mayAward v d none = false := by
  simp [mayAward, policyApplies, hd, hi]

/-- Other debts bar an award just as taxes do. -/
theorem other_debt_bars_award (v : Vendor) (d : Nat) (hd : effectiveDate ≤ d)
    (h : v.otherDebt = true) : mayAward v d none = false :=
  no_award_to_indebted v d hd (by simp [indebted, h])

/-- Purchases before November 1, 2009 are untouched. -/
theorem before_policy (v : Vendor) (d : Nat) (h : d < effectiveDate) (e : Option Exception) :
    mayAward v d e = true := by
  have : ¬ effectiveDate ≤ d := by omega
  simp [mayAward, policyApplies, this]

/-- The payment-plan exception helps only a vendor whose delinquent accounts
are all under a written plan. -/
theorem payment_plan_needs_plan (v : Vendor) (d : Nat) (hd : effectiveDate ≤ d)
    (hi : indebted v = true) (hp : v.allUnderPaymentPlan = false) :
    mayAward v d (some .paymentPlan) = false := by
  simp [mayAward, policyApplies, hd, hi, Exception.fits, hp]

/-- The best-interest waiver opens the door to every indebted vendor. -/
theorem waiver_covers_everyone (v : Vendor) (d : Nat) :
    mayAward v d (some .bestInterestWaiver) = true := by
  simp [mayAward, Exception.fits]

/-- A breach of these rules never makes a contract unenforceable. -/
theorem breach_never_voids : enforceable false = enforceable true := rfl

/-- The more stringent requirement satisfies both regimes. -/
theorem stricter_satisfies_both (s f : Nat) :
    s ≤ governingLevel s f ∧ f ≤ governingLevel s f := by
  simp [governingLevel]; omega

/-- A recommendation missing the next low bidder is incomplete. -/
theorem recommendation_needs_both (b : BidderLine) :
    ({ lowBidder := some b, nextLowBidder := none } : WaiverRecommendation).complete = false := by
  simp [WaiverRecommendation.complete]

example : mayAward { delinquentTaxes := true, taxDeferral := true } 20230101 (some .deferral) = true := by
  decide
example : mayAward { delinquentTaxes := true } 20230101 none = false := by decide
example : noticeTimely 10 12 = true := by decide

/-- Provisions this block encodes. -/
def countyCites : List (Nat × String) :=
  [(15, "Notice"),
   -- The anchor contains a double hyphen, written `-\x2d` so that the coverage
   -- tool, which strips `--` comments, still reads it.
   (15, "Procedure_For_Implementation_Of_Section_262.0276_-\x2d_Contracting_With_A_Person_Indebted_To_County"),
   (15, "Subchapter_15B_-_Federal_Procurement_Policy")]

#guard countyCitesExist countyCites

/-- State sections the policy rests on. -/
def cites : List (Code × String) := [(.LG, "262.0276")]

#guard citesExist cites

end TxLaw.Harris.Rules.ProcurementDebt
