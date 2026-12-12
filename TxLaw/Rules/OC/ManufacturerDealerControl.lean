import TxLaw.Rules.Core
import TxLaw.Authority

/-!
# Occupations Code § 2301.476: manufacturers may not own, operate or act as dealers

The ban of subsection (c) and the section's exceptions. From the official text.

Not modelled: the definitions of § 2301.002 beyond "franchised or not", the
contract-price test of subsection (f), the board's extension procedure and
protests under (e), and the limits on rental-company interests beyond (i)(1)–(2).
-/

namespace TxLaw.Rules.OC.ManufacturerDealerControl

open TxLaw.Authority

def node : Node :=
  { key := "OC-2301.476", kind := .statute
    cite := "Tex. Occ. Code § 2301.476(c)"
    supplies := "Except as the section provides, a manufacturer or distributor may not directly or indirectly own, operate, control or act as a franchised dealer for its type of motor vehicle, or a nonfranchised dealer."
    source := "data/derived/text/OC.jsonl"
    words := "Except as provided by this section, a manufacturer or distributor may not directly or indirectly:" }

/-- The three things (c)(1)–(3) forbid. -/
inductive Act where
  | ownInterest
  | operateOrControl
  | actAsDealer
  deriving DecidableEq, Repr

/-- The dealer the act is directed at. -/
inductive Dealer where
  /-- A franchised dealer or dealership; `sameType` when for the same type of
  motor vehicle the manufacturer makes or distributes. -/
  | franchised (sameType : Bool)
  | nonfranchised
  deriving DecidableEq, Repr

/-- The facts the exceptions ask about. -/
structure Facts where
  act : Act
  dealer : Dealer
  /-- (d)(1): acquired from a franchised dealer. -/
  acquiredFromFranchisedDealer : Bool := false
  /-- (d)(2): the dealership is for sale at a reasonable price on reasonable terms. -/
  forSaleOnReasonableTerms : Bool := false
  /-- Months since the manufacturer acquired the dealership. -/
  monthsHeld : Nat := 0
  /-- (e): the board extended the time on good cause. -/
  extensionGranted : Bool := false
  /-- (g): a temporary interest in a bona fide relationship with a franchised
  dealer who has invested, owns a part, and operates under a plan to buy it all,
  for the diversity purpose (g) states. -/
  diversityInvestment : Bool := false
  /-- (h), (h-1): the grandfathered motor home or bus conversion holders. -/
  grandfathered : Bool := false
  /-- (i): an interest in a licensed entity primarily renting vehicles it owns
  and selling only its own rental fleet or trade-ins on it. -/
  rentalEntity : Bool := false
  deriving DecidableEq, Repr

/-- (c): the general prohibition, before exceptions. -/
def prohibitedByC (f : Facts) : Bool :=
  match f.dealer with
  | .franchised same => same
  | .nonfranchised => true

/-- (d), (e): 12 months, and 12 more on an extension, for a dealership acquired
from a franchised dealer and held for sale. -/
def dException (f : Facts) : Bool :=
  (f.act == .ownInterest || f.act == .operateOrControl) &&
    f.acquiredFromFranchisedDealer && f.forSaleOnReasonableTerms &&
    decide (f.monthsHeld ≤ if f.extensionGranted then 24 else 12)

/-- (g). -/
def gException (f : Facts) : Bool := f.act == .ownInterest && f.diversityInvestment

/-- (i). -/
def iException (f : Facts) : Bool := f.act == .ownInterest && f.rentalEntity

/-- The section's verdict: forbidden unless an exception applies. -/
def forbidden (f : Facts) : Bool :=
  prohibitedByC f && !dException f && !gException f && !f.grandfathered && !iException f

/-- Acting as a franchised dealer for one's own type of vehicle is open only to a
grandfathered holder: no time-limited or investment exception reaches it. -/
theorem acting_as_dealer_only_grandfathered (f : Facts) (ha : f.act = .actAsDealer)
    (hd : f.dealer = .franchised true) : forbidden f = !f.grandfathered := by
  have h1 : dException f = false := by
    unfold dException
    rw [ha]
    rfl
  have h2 : gException f = false := by
    unfold gException
    rw [ha]
    rfl
  have h3 : iException f = false := by
    unfold iException
    rw [ha]
    rfl
  simp [forbidden, prohibitedByC, hd, h1, h2, h3]

/-- A dealership taken back cannot be controlled beyond 24 months under (d)–(e). -/
theorem take_back_expires (f : Facts) (h : 24 < f.monthsHeld) : dException f = false := by
  have : ¬ f.monthsHeld ≤ (if f.extensionGranted then 24 else 12) := by
    cases f.extensionGranted <;> simp <;> omega
  simp [dException, this]

def cites : List (Code × String) := [(.OC, "2301.476")]

#guard citesExist cites

end TxLaw.Rules.OC.ManufacturerDealerControl
