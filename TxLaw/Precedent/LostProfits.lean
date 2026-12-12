import TxLaw.Authority

/-!
# Lost profits, and contracts either side may end on notice

*Horizon Health Corp. v. Acadia Healthcare Co.*, 520 S.W.3d 848 (Tex. 2017)
(reasonable certainty of fact and amount); *Signature Industrial Services, LLC
v. International Paper Co.*, 638 S.W.3d 179 (Tex. 2022) (consequential damages
foreseeable at contracting).

The notice-period bar (`openDays`) is the rule of *Quantum Plus, LLC v.
Hospital Internists of Austin, P.A.*, No. 25-0579 (Tex. Dec. 4, 2026), whose
node is in that case. It is applied here only where its reasoning reaches: either
party may end the contract without cause or penalty, and notice was given. The
opinion's opening sentence is broader ("after the notice period", for any such
contract) and does not say where a cutoff would fall if nobody gave notice, so
with no notice the bar is not applied (`no_notice_no_cutoff`).

Days are whole days counted from a common day 0. Not modelled: how an amount is
proved, mitigation, penalty clauses (the opinion does not decide them), and
terminations for cause. A reading aid, not legal advice.
-/

namespace TxLaw.Precedent.LostProfits

open TxLaw.Authority

def horizon : Node :=
  { key := "520_SW3d_848", kind := .precedent
    cite := "Horizon Health Corp. v. Acadia Healthcare Co., 520 S.W.3d 848, 860 (Tex. 2017)"
    supplies := "Lost profits are recoverable only when both their fact and their amount are proved with reasonable certainty."
    source := "data/raw/scotx/precedents/520_SW3d_848.txt"
    words := "lost profits damages can be recovered only when both the fact and amount of damages is proved with reasonable certainty"
    alsoRelies := ["Holt Atherton Indus., Inc. v. Heine, 835 S.W.2d 80 (Tex. 1992)"] }

def signature : Node :=
  { key := "638_SW3d_179", kind := .precedent
    cite := "Signature Indus. Servs., LLC v. Int'l Paper Co., 638 S.W.3d 179, 190-91 (Tex. 2022)"
    supplies := "Consequential damages must be foreseeable at the time of contracting and calculable with reasonable certainty."
    source := "data/raw/scotx/precedents/638_SW3d_179.txt"
    words := "consequential damages be both (1) foreseeable at the time of contracting, and (2) calculable with reasonable certainty"
    alsoRelies := ["Phillips v. Carlton Energy Grp., LLC, 475 S.W.3d 265 (Tex. 2015)",
      "Stuart v. Bayless, 964 S.W.2d 920 (Tex. 1998)"] }

/-- The proof offered for a lost profit. -/
structure Proof where
  factCertain : Bool
  amountCertain : Bool
  consequential : Bool := false
  foreseeableAtContracting : Bool := false
  foreseeableAtBreach : Bool := false
  deriving DecidableEq, Repr

/-- *Horizon Health* and *Signature*. -/
def provable (p : Proof) : Bool :=
  p.factCertain && p.amountCertain && (!p.consequential || p.foreseeableAtContracting)

/-- Foreseeability at the time of breach does not help. -/
theorem breach_foreseeability_irrelevant (p : Proof) (b : Bool) :
    provable { p with foreseeableAtBreach := b } = provable p := rfl

/-- The contract's termination clause, and what was done under it. -/
structure Termination where
  /-- Either party may end the contract without cause, on notice. -/
  eitherWithoutCause : Bool
  /-- Ending it that way carries a penalty. -/
  penalty : Bool := false
  noticeDays : Nat
  /-- The day notice was given, if it was. -/
  noticeGiven : Option Nat := none
  deriving DecidableEq, Repr

/-- The day the relationship ends, where the bar applies. -/
def cutoff (t : Termination) : Option Nat :=
  if t.eitherWithoutCause && !t.penalty then t.noticeGiven.map (· + t.noticeDays) else none

/-- The days of a claimed loss, running from `start` to `stop`, for which lost
profits remain a permissible remedy. -/
def openDays (t : Termination) (start stop : Nat) : Nat :=
  match cutoff t with
  | some c => min stop c - start
  | none => stop - start

/-- Lost profits claimed for a period can be recovered for some part of it. -/
def recoverable (t : Termination) (p : Proof) (start stop : Nat) : Bool :=
  provable p && decide (0 < openDays t start stop)

/-- **No proof gets past the notice period**: a loss that starts once the
relationship has ended is not recoverable, however certain its amount. -/
theorem after_notice_unrecoverable (t : Termination) (p : Proof) (start stop c : Nat)
    (hc : cutoff t = some c) (hs : c ≤ start) : recoverable t p start stop = false := by
  have : openDays t start stop = 0 := by
    simp only [openDays, hc]
    omega
  simp [recoverable, this]

/-- While the relationship lasted the ordinary test governs. -/
theorem within_notice_ordinary (t : Termination) (p : Proof) (start stop c : Nat)
    (hc : cutoff t = some c) (h1 : start < c) (h2 : start < stop) :
    recoverable t p start stop = provable p := by
  have : 0 < openDays t start stop := by
    simp only [openDays, hc]
    omega
  simp [recoverable, this]

theorem no_notice_no_cutoff (t : Termination) (h : t.noticeGiven = none) : cutoff t = none := by
  unfold cutoff
  split <;> simp [h]

/-- A fee award in a judgment needs some claim in that judgment to rest on: one
entry per claim, `true` if a judgment on it still stands and carries fees. -/
def feePredicate (claims : List Bool) : Bool := claims.any id

end TxLaw.Precedent.LostProfits
