import TxLaw.Rules.Core
import TxLaw.Authority

/-!
# Occupations Code § 2301.476: manufacturers may not own, operate or act as dealers

The ban of subsection (c) and the section's exceptions. From the official text.

Not modelled: the definitions of § 2301.002 beyond "franchised or not", the
contract-price test of subsection (f), the board's extension procedure and
protests under (e), and the limits on rental-company interests beyond (i)(1)–(2).
Gov't Code § 311.014(b), which carries a last day past a weekend or holiday, is
not applied to the time limit of (d)–(e); that is a choice (see `lastDay`).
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

/-- (h), (h-1): which grandfathered holding the person has. -/
inductive Grandfather where
  /-- (h): held "on June 7, 1995, ... both a motor home manufacturer's license
  and a motor home dealer's license". -/
  | motorHome1995
  /-- (h-1): held "on January 18, 2002, ... both a converter's license to convert
  buses with a gross vehicle weight rating of 40,000 pounds or more and a
  franchised dealer's license to sell buses". -/
  | busConversion2002
  deriving DecidableEq, Repr

/-- The type of vehicle the act concerns, as (h) and (h-1) ask. -/
inductive Vehicle where
  | motorHome
  /-- A bus conversion, with its gross vehicle weight rating in pounds. -/
  | busConversion (gvwr : Nat)
  | other
  deriving DecidableEq, Repr

/-- The facts the exceptions ask about. -/
structure Facts where
  act : Act
  dealer : Dealer
  /-- (d)(1): acquired from a franchised dealer. -/
  acquiredFromFranchisedDealer : Bool := false
  /-- (d)(2): the dealership is for sale at a reasonable price on reasonable terms. -/
  forSaleOnReasonableTerms : Bool := false
  /-- (d): "the date the manufacturer or distributor acquires the dealership". -/
  acquired : Day := ⟨0⟩
  /-- (d): the day the interest or control is tested. -/
  asOf : Day := ⟨0⟩
  /-- (e): the months of each extension the board granted on good cause. -/
  extensions : List Nat := []
  /-- (g): a temporary interest in a bona fide relationship with a franchised
  dealer who has invested, owns a part, and operates under a plan to buy it all,
  for the diversity purpose (g) states. -/
  diversityInvestment : Bool := false
  /-- (h), (h-1): the grandfathered holding, if any. -/
  grandfather : Option Grandfather := none
  /-- (h), (h-1): the type of vehicle the act concerns. -/
  vehicle : Vehicle := .other
  /-- (h), (h-1): the dealer or dealership is the person's own, run under the
  person's own license. -/
  ownDealership : Bool := false
  /-- (h)(1)(C): the franchised dealer's licenses the person holds. -/
  franchisedDealerLicenses : Nat := 0
  /-- (i): an interest in a licensed entity primarily renting vehicles it owns
  and selling only its own rental fleet or trade-ins on it. -/
  rentalEntity : Bool := false
  deriving DecidableEq, Repr

/-- (c): the general prohibition, before exceptions. -/
def prohibitedByC (f : Facts) : Bool :=
  match f.dealer with
  | .franchised same => same
  | .nonfranchised => true

/-- (d), (e): the time limit in months. (d) gives "a period not to exceed 12
months"; each extension adds what the board granted, "not to exceed an
additional 12 months".

A choice: the 12-month cap of (e) is on each extension, and there may be later
ones ("An application for an extension after the first extension is granted is
subject to protest"), so the text sets no overall ceiling. -/
def timeLimit (extensions : List Nat) : Nat := 12 + (extensions.map (min · 12)).sum

/-- (d): the last day of the period, counted "from the date the manufacturer or
distributor acquires the dealership": the same day of the concluding month, or
that month's last day (Gov't Code § 311.014(c)).

**A choice:** a last day on a weekend or holiday is not carried forward. Gov't
Code § 311.014(b) reaches "the last day of any period", and Occupations Code
§ 1.002 applies it unless the code expressly provides otherwise. But (d) limits
how long an interest may be held, "not to exceed 12 months", and sets no act to
be done on the last day; see `CaseLaw.holdingPeriodEndingOnAWeekend`. -/
def lastDay (f : Facts) : Day := plusMonths f.acquired (timeLimit f.extensions)

/-- (d), (e): a manufacturer "may own an interest in a franchised dealer, or
otherwise control a dealership" for the time limit, if it acquired the
dealership from a franchised dealer and holds it for sale.

A choice: "dealership" is where a franchised dealer operates (§ 2301.002(8)), so
neither branch reaches a nonfranchised dealer or dealership, though (c)(2)(B)
speaks of a "nonfranchised dealer or dealership". -/
def dException (f : Facts) : Bool :=
  (f.act == .ownInterest || f.act == .operateOrControl) && f.dealer != .nonfranchised &&
    f.acquiredFromFranchisedDealer && f.forSaleOnReasonableTerms &&
    decide (f.asOf ≤ lastDay f)

/-- (g): "temporarily own an interest in a dealership", which a franchised dealer
operates ((g)(3)). -/
def gException (f : Facts) : Bool :=
  f.act == .ownInterest && f.dealer != .nonfranchised && f.diversityInvestment

/-- (h), (h-1): the person may hold the licenses and operate as the dealer, "of
motor homes but of no other type of vehicle" (h)(2), or as "franchised dealer of
bus conversions" of 40,000 pounds or more "but of no other type of vehicle"
(h-1)(2). Neither gives an interest in, or control of, anyone else's dealer.
(h)(1)(C) allows "not more than two franchised dealer's licenses".

A choice: a person holding more than two is outside (h) for every dealership. -/
def hException (f : Facts) : Bool :=
  (f.act == .actAsDealer || f.ownDealership) &&
    match f.grandfather, f.vehicle with
    | some .motorHome1995, .motorHome => decide (f.franchisedDealerLicenses ≤ 2)
    | some .busConversion2002, .busConversion gvwr =>
      decide (40000 ≤ gvwr) && f.dealer != .nonfranchised
    | _, _ => false

/-- (i). -/
def iException (f : Facts) : Bool := f.act == .ownInterest && f.rentalEntity

/-- The section's verdict: forbidden unless an exception applies. -/
def forbidden (f : Facts) : Bool :=
  prohibitedByC f && !dException f && !gException f && !hException f && !iException f

/-- Acting as a franchised dealer for one's own type of vehicle is open only to a
grandfathered holder within (h) or (h-1): no time-limited or investment exception
reaches it. -/
theorem acting_as_dealer_only_grandfathered (f : Facts) (ha : f.act = .actAsDealer)
    (hd : f.dealer = .franchised true) : forbidden f = !hException f := by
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

/-- Each extension adds at most 12 months: with none the limit is 12, with one
at most 24. -/
theorem time_limit_le (es : List Nat) : timeLimit es ≤ 12 + 12 * es.length := by
  induction es with
  | nil => decide
  | cons e es ih =>
    simp only [timeLimit, List.map_cons, List.sum_cons, List.length_cons] at *
    omega

/-- A dealership taken back cannot be held under (d)–(e) after the last day of
the time limit. -/
theorem take_back_expires (f : Facts) (h : lastDay f < f.asOf) : dException f = false := by
  have : ¬ f.asOf ≤ lastDay f := by
    simp only [Day.lt_def, Day.le_def] at *
    omega
  simp [dException, this]

/-- A dealership taken back from a franchised dealer on 10 March 2025 and held
for sale. -/
def takeBack : Facts :=
  { act := .ownInterest, dealer := .franchised true, acquiredFromFranchisedDealer := true,
    forSaleOnReasonableTerms := true, acquired := date 2025 3 10, asOf := date 2026 3 10 }

#guard forbidden takeBack = false
#guard forbidden { takeBack with asOf := date 2026 3 11 }
#guard forbidden { takeBack with act := .operateOrControl } = false
#guard forbidden { takeBack with dealer := .nonfranchised }
#guard forbidden { takeBack with dealer := .nonfranchised, act := .operateOrControl }
-- A 3-month extension ends the time on 10 June 2026, not a year later.
#guard forbidden { takeBack with extensions := [3], asOf := date 2026 6 10 } = false
#guard forbidden { takeBack with extensions := [3], asOf := date 2026 11 10 }
#guard forbidden { takeBack with extensions := [12, 12], asOf := date 2028 3 10 } = false
#guard forbidden { takeBack with extensions := [18], asOf := date 2027 3 11 }
-- 12 months from 14 March 2025 end on Saturday 14 March 2026, and are not
-- carried to Monday the 16th.
#guard forbidden { takeBack with acquired := date 2025 3 14, asOf := date 2026 3 14 } = false
#guard forbidden { takeBack with acquired := date 2025 3 14, asOf := date 2026 3 16 }

#guard forbidden { act := .ownInterest, dealer := .franchised true, diversityInvestment := true }
  = false
#guard forbidden { act := .ownInterest, dealer := .nonfranchised, diversityInvestment := true }
#guard forbidden { act := .ownInterest, dealer := .nonfranchised, rentalEntity := true } = false

/-- A 1995 motor home holder acting as the franchised dealer for its motor
homes. -/
def motorHomeHolder : Facts :=
  { act := .actAsDealer, dealer := .franchised true, grandfather := some .motorHome1995,
    vehicle := .motorHome, franchisedDealerLicenses := 2 }

#guard forbidden motorHomeHolder = false
#guard forbidden { motorHomeHolder with vehicle := .other }
#guard forbidden { motorHomeHolder with franchisedDealerLicenses := 3 }
#guard forbidden { motorHomeHolder with act := .ownInterest, ownDealership := true } = false
#guard forbidden { motorHomeHolder with act := .ownInterest, dealer := .nonfranchised }
#guard forbidden { motorHomeHolder with
  grandfather := some .busConversion2002, vehicle := .busConversion 40000 } = false
#guard forbidden { motorHomeHolder with
  grandfather := some .busConversion2002, vehicle := .busConversion 39999 }
#guard forbidden { motorHomeHolder with
  grandfather := some .busConversion2002, vehicle := .busConversion 40000,
  dealer := .nonfranchised }

/-! ## Open questions -/

namespace CaseLaw

def controlOfNonfranchisedDealership : OpenQuestion where
  sections := [(.OC, "2301.476"), (.OC, "2301.002")]
  question := "May a manufacturer control a nonfranchised dealer or dealership for the time \
    subsection (d) allows?"
  assumed := "No: a \"dealership\" is where a franchised dealer operates (`dException`)."

theorem controlOfNonfranchisedDealership_settled : Settled controlOfNonfranchisedDealership :=
  sorry

def extensionCapEach : OpenQuestion where
  sections := [(.OC, "2301.476")]
  question := "Does the 12-month cap of subsection (e) apply to each extension, or to all \
    extensions together?"
  assumed := "To each: later extensions are possible and there is no overall ceiling \
    (`timeLimit`)."

theorem extensionCapEach_settled : Settled extensionCapEach := sorry

def thirdFranchisedLicense : OpenQuestion where
  sections := [(.OC, "2301.476")]
  question := "Does a motor home holder with more than two franchised dealer's licenses lose \
    subsection (h) for every dealership, or only for those beyond two?"
  assumed := "For every dealership (`hException`)."

theorem thirdFranchisedLicense_settled : Settled thirdFranchisedLicense := sorry

def holdingPeriodEndingOnAWeekend : OpenQuestion where
  sections := [(.OC, "2301.476"), (.GV, "311.014")]
  question := "When the time limit of subsection (d), as extended under (e), ends on a \
    Saturday, Sunday or legal holiday, does Gov't Code § 311.014(b) let the manufacturer keep \
    the interest or control through the next business day?"
  assumed := "No: the time ends on the day counted (`lastDay`)."

theorem holdingPeriodEndingOnAWeekend_settled : Settled holdingPeriodEndingOnAWeekend := sorry

end CaseLaw

def cites : List (Code × String) :=
  [(.OC, "2301.476"), (.OC, "2301.002"), (.GV, "311.014")]

#guard citesExist cites

end TxLaw.Rules.OC.ManufacturerDealerControl
