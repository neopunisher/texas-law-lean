import TxLaw.Rules.Core
import TxLaw.Authority

/-!
# Liability policies: accident, per-event limits and exhaustion

*Lamar Homes, Inc. v. Mid-Continent Casualty Co.*, 242 S.W.3d 1 (Tex. 2007)
(what an accident is); *Texas Farmers Insurance Co. v. Soriano*, 881 S.W.2d 312
(Tex. 1994) (settling with some claimants may use up the limits). The burden to
plead and prove a limitation is *Ulico*'s, in `TxLaw.Precedent.Waiver`.

`oneEvent`, `dutyToDefend` and the exhaustion test state the reading given in
*Zurich American Insurance Co. v. BNSF*, No. 25-0511 (Tex. Dec. 4, 2026), of
particular policy words. They are contract construction: another policy's words
can give another result.

*Soriano* speaks of a "reasonable settlement" with one of several claimants
when proceeds are inadequate; the 2026 opinion states the right without that
word. The input `shownUnreasonable` keeps the condition, as something the
insured would have to show.

Money is in cents. Not modelled: allocation among policy periods, stacking,
*Stowers*, extra-contractual liability. A reading aid, not legal advice.
-/

namespace TxLaw.Precedent.InsuranceLimits

open TxLaw.Authority TxLaw.Rules

def lamar : Node :=
  { key := "242_SW3d_1", kind := .precedent
    cite := "Lamar Homes, Inc. v. Mid-Continent Cas. Co., 242 S.W.3d 1, 8 (Tex. 2007)"
    supplies := "An accident is a fortuitous, unexpected and unintended event; an intentional tort is not one, but a deliberate act performed negligently is if its effect is not intended or expected."
    source := "data/raw/scotx/precedents/242_SW3d_1.txt"
    words := "But a deliberate act, performed negligently, is an accident if the effect is not the intended or expected result"
    alsoRelies := ["Argonaut Sw. Ins. Co. v. Maupin, 500 S.W.2d 633 (Tex. 1973)",
      "Mass. Bonding & Ins. Co. v. Orkin Exterminating Co., 416 S.W.2d 396 (Tex. 1967)"] }

def soriano : Node :=
  { key := "881_SW2d_312", kind := .precedent
    cite := "Tex. Farmers Ins. Co. v. Soriano, 881 S.W.2d 312, 315 (Tex. 1994)"
    supplies := "Faced with a settlement demand on multiple claims and inadequate proceeds, an insurer may enter into a reasonable settlement with one claimant though it exhausts or diminishes what is left for the others."
    source := "data/raw/scotx/precedents/881_SW2d_312.txt"
    words := "an insurer may enter into a reasonable settlement with one of the several claimants even though such settlement exhausts or diminishes the proceeds available to satisfy other claims"
    alsoRelies := ["Am. Physicians Ins. Exch. v. Garcia, 876 S.W.2d 842 (Tex. 1994)"] }

/-! ## Accident (*Lamar Homes*) -/

/-- What happened, seen from the insured's standpoint. A deliberate act done
negligently has an unintended effect if "the result would have been different
had the deliberate act been performed correctly". -/
structure Happening where
  intentionalTort : Bool := false
  effectIntended : Bool := false
  effectExpected : Bool := false
  deriving DecidableEq, Repr

def isAccident (h : Happening) : Bool :=
  !h.intentionalTort && !h.effectIntended && !h.effectExpected

theorem intentional_tort_never_accident (i e : Bool) :
    isAccident ⟨true, i, e⟩ = false := rfl

/-! ## One accident or occurrence -/

/-- The two wordings in the policies. -/
inductive Wording where
  /-- Injury "caused by accident"; a per-accident cap. -/
  | byAccident
  /-- "Occurrence" defined as an accident including exposure, with all injury
  from "continuous or repeated exposure to substantially the same general
  conditions" deemed one occurrence. -/
  | exposureDeemer
  deriving DecidableEq, Repr

/-- The claims said to share one event. -/
structure Exposure where
  wording : Wording
  happening : Happening
  /-- `byAccident`: the claimants' injuries come from one unintended event (the
  court's judgment; it need not be sudden or discrete). -/
  oneUnintendedEvent : Bool := false
  /-- `exposureDeemer`: substantially the same general conditions (the court's
  judgment; where and when each claimant met them does not enter). -/
  sameGeneralConditions : Bool := false
  deriving DecidableEq, Repr

/-- Whether the claims are one accident or occurrence for the limits. -/
def oneEvent (x : Exposure) : Bool :=
  isAccident x.happening &&
    match x.wording with
    | .byAccident => x.oneUnintendedEvent
    | .exposureDeemer => x.sameGeneralConditions

/-! ## What the limits allow -/

structure Limits where
  perPerson : Cents
  perEvent : Cents
  deriving DecidableEq, Repr

/-- Indemnity owed on claims for the listed damages: one shared cap if they are
one event, otherwise each claim is its own event. -/
def payable (l : Limits) (one : Bool) (damages : List Cents) : Cents :=
  if one then min l.perEvent (damages.map (min · l.perPerson)).sum
  else (damages.map fun d => min d (min l.perPerson l.perEvent)).sum

theorem one_event_capped (l : Limits) (damages : List Cents) :
    payable l true damages ≤ l.perEvent := Nat.min_le_left ..

/-- Treating each claim as its own event (the trial court's reading in No.
25-0511) never owes less than treating them as one. -/
theorem separate_events_owe_no_less (l : Limits) (damages : List Cents) :
    payable l true damages ≤ payable l false damages := by
  have key : ∀ (e p : Nat) (ds : List Nat),
      min e (ds.map (min · p)).sum ≤ (ds.map fun d => min d (min p e)).sum := by
    intro e p ds
    induction ds with
    | nil => exact Nat.min_le_right ..
    | cons d ds ih =>
      rw [List.map_cons, List.map_cons, List.sum_cons, List.sum_cons]
      omega
  exact key l.perEvent l.perPerson damages

/-- One policy's per-event limit, and how many annual periods it ran. -/
structure PolicyTerm where
  limits : Limits
  annualPeriods : Nat
  deriving DecidableEq, Repr

/-- The most the policies pay for one event in each annual period. -/
def totalEventLimits (ps : List PolicyTerm) : Cents :=
  (ps.map fun p => p.limits.perEvent * p.annualPeriods).sum

/-! ## Exhaustion -/

/-- A settlement the insurer offers as proof that it has paid its limits. -/
structure Payment where
  /-- The limits to be used up. -/
  limitsTotal : Cents
  /-- Paid to claimants against the insured in exchange for the insured's release. -/
  paidForRelease : Cents
  /-- The part of that which is defense cost the policy pays "in addition to"
  the limits, so does not count toward them. -/
  defensePart : Cents := 0
  /-- The other side adduces contrary evidence. -/
  contraryEvidence : Bool := false
  /-- The settlement is shown unreasonable (*Soriano*). -/
  shownUnreasonable : Bool := false
  /-- The settlement allocates the money to the policies. -/
  allocatesToPolicies : Bool := false
  /-- The settlement or a notice says the policies are exhausted. -/
  declaresExhaustion : Bool := false
  /-- The insurer also got releases for itself. -/
  releasesInsurerToo : Bool := false
  /-- Every claimant settled. -/
  resolvesAllClaimants : Bool := false
  deriving DecidableEq, Repr

def indemnityPaid (p : Payment) : Cents := p.paidForRelease - p.defensePart

/-- The limits are exhausted as a matter of law. -/
def exhausted (p : Payment) : Bool :=
  decide (p.limitsTotal ≤ indemnityPaid p) && !p.contraryEvidence && !p.shownUnreasonable

/-- For contrast only, the reading the Court rejected: the settlement must
itself allocate the money or declare exhaustion. -/
def exhaustedIfAllocated (p : Payment) : Bool :=
  exhausted p && (p.allocatesToPolicies || p.declaresExhaustion)

/-- Allocation, a declaration, the insurer's own release and unsettled claimants
do not change the answer. -/
theorem settlement_terms_do_not_matter (p : Payment) (a b c d : Bool) :
    exhausted { p with allocatesToPolicies := a, declaresExhaustion := b,
                       releasesInsurerToo := c, resolvesAllClaimants := d } = exhausted p := rfl

/-- Paying defense costs, however large, does not erode the limits. -/
theorem defense_does_not_erode (p : Payment) (d : Cents) :
    exhausted { p with paidForRelease := p.paidForRelease + d,
                       defensePart := p.defensePart + d } = exhausted p := by
  have : p.paidForRelease + d - (p.defensePart + d) = p.paidForRelease - p.defensePart :=
    Nat.add_sub_add_right ..
  show (decide (p.limitsTotal ≤ p.paidForRelease + d - (p.defensePart + d)) && !p.contraryEvidence
      && !p.shownUnreasonable) = exhausted p
  rw [this]
  rfl

/-! ## The duty to defend -/

/-- A policy whose duty to defend is "with respect to such insurance as is
afforded": it lasts only while liability coverage remains, though defense costs
are payable "in addition to" the limit meanwhile. -/
def dutyToDefend (claimCovered : Bool) (p : Payment) : Bool := claimCovered && !exhausted p

theorem no_defense_after_exhaustion (c : Bool) (p : Payment) (h : exhausted p = true) :
    dutyToDefend c p = false := by
  simp [dutyToDefend, h]

end TxLaw.Precedent.InsuranceLimits
