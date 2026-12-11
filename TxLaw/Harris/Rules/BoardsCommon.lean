import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 3: shared vocabulary for boards, committees, commissions

Chapter 3 holds the county's *Uniform Policies and Procedures* for boards and
commissions (Order of 4-27-2021) and then the founding documents of many
separate bodies: certificates of formation, articles of incorporation and
bylaws. Each of those bodies is encoded in its own `Boards*.lean` file; this
file holds what they share:

* `Appointer` and `Seats`: who fills a class of seats and whether it votes;
* `Body`: a body's composition, term, quorum rule and officers;
* vote arithmetic: `majorityOf`, `carries`, `twoThirds`, `hasQuorum`,
  `QuorumRule.needed`;
* `canStagger`: whether a staggering rule ("no more than k terms end in any
  one year") can be met at all;
* `absenceRate` helpers for the attendance rules that recur.

Nothing here is a provision of the code, so this file cites none
(`countyCites` is empty). Counts are plain `Nat`; periods are in the unit each
clause states (days, months or years), named in the doc comment.
-/

namespace TxLaw.Harris.Rules.BoardsCommon

open TxLaw TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Who appoints, elects or designates a member or officer. -/
inductive Appointer where
  /-- Harris County Commissioners Court acting as a body. -/
  | commissionersCourt
  /-- The County Judge individually. -/
  | countyJudge
  /-- An individual County Commissioner (one per precinct). -/
  | commissioner
  /-- The body itself (its board or members) by vote. -/
  | body
  /-- The governing board of a parent or sponsoring corporation. -/
  | parentBoard
  /-- A seat held by virtue of another office (ex officio). -/
  | exOfficio
  /-- Anyone else, named. -/
  | other (who : String)
  deriving DecidableEq, Repr

/-- A class of seats on a body. -/
structure Seats where
  count : Nat
  appointedBy : Appointer
  voting : Bool := true
  deriving DecidableEq, Repr

/-- How a body's quorum is computed. -/
inductive QuorumRule where
  /-- A majority of the fixed number of voting seats. -/
  | majorityOfSeats
  /-- A majority of the seats currently filled (vacancies disregarded). -/
  | majorityOfFilled
  /-- A fixed number of members. -/
  | fixed (n : Nat)
  /-- At least `num/den` of the voting seats (e.g. two-thirds). -/
  | fraction (num den : Nat)
  deriving DecidableEq, Repr

/-- A board, committee or commission as its founding text describes it.
`termYears = none` where the text fixes no term. -/
structure Body where
  name : String
  seats : List Seats
  termYears : Option Nat
  quorum : QuorumRule
  officers : List String
  /-- Members receive pay for their service (as distinct from expenses). -/
  compensated : Bool := false
  /-- Members may be reimbursed for expenses. -/
  reimbursed : Bool := false
  deriving Repr

/-! ## 2. Vote arithmetic -/

/-- The smallest number that is more than half of `n`. -/
def majorityOf (n : Nat) : Nat := n / 2 + 1

/-- A motion carries by "a majority" of `voters` if more than half vote yes. -/
def carries (yes voters : Nat) : Bool := 2 * yes > voters

/-- "Two-thirds" of `of`: at least two-thirds vote yes. -/
def twoThirds (yes of : Nat) : Bool := 3 * yes ≥ 2 * of

/-- Number of voting seats. -/
def Body.votingSeats (b : Body) : Nat :=
  (b.seats.filter (·.voting)).foldr (fun s acc => s.count + acc) 0

/-- Number of all seats, voting or not. -/
def Body.allSeats (b : Body) : Nat :=
  b.seats.foldr (fun s acc => s.count + acc) 0

/-- Members needed for a quorum, given the voting seats and how many are
filled. -/
def QuorumRule.needed : QuorumRule → (seats filled : Nat) → Nat
  | .majorityOfSeats, seats, _ => majorityOf seats
  | .majorityOfFilled, _, filled => majorityOf filled
  | .fixed n, _, _ => n
  | .fraction num den, seats, _ => (num * seats + den - 1) / den

/-- Is a quorum present? -/
def Body.hasQuorum (b : Body) (filled present : Nat) : Bool :=
  present ≥ b.quorum.needed b.votingSeats filled

/-- Staggering: `seats` terms of `termYears` years each, with at most
`maxEnding` ending in any one year, is possible only if
`seats ≤ termYears * maxEnding` (each year of the cycle holds at most
`maxEnding` expirations). -/
def canStagger (seats termYears maxEnding : Nat) : Bool :=
  seats ≤ termYears * maxEnding

/-- `absent` out of `held` meetings is at least `pct` percent. -/
def absentAtLeastPct (absent held pct : Nat) : Bool :=
  held > 0 && 100 * absent ≥ pct * held

/-! ## 3. Statements -/

theorem majorityOf_gt_half (n : Nat) : 2 * majorityOf n > n := by
  unfold majorityOf; omega

theorem majorityOf_le (n : Nat) (h : n > 0) : majorityOf n ≤ n := by
  unfold majorityOf; omega

/-- `carries` is exactly "at least `majorityOf`". -/
theorem carries_iff (yes voters : Nat) :
    carries yes voters = true ↔ yes ≥ majorityOf voters := by
  unfold carries majorityOf; simp; omega

/-- Two majorities of the same body always share a member. -/
theorem majorities_overlap (n a b : Nat) (ha : 2 * a > n) (hb : 2 * b > n) :
    a + b > n := by omega

/-- Two-thirds of a nonempty group is a majority of it. -/
theorem twoThirds_is_majority (yes of : Nat) (h : of > 0)
    (ht : twoThirds yes of = true) : carries yes of = true := by
  unfold twoThirds at ht; unfold carries; simp at *; omega

/-- With vacancies, a majority-of-filled quorum never asks for more members
than a majority-of-seats quorum. -/
theorem filled_quorum_le (seats filled : Nat) (h : filled ≤ seats) :
    QuorumRule.majorityOfFilled.needed seats filled ≤
      QuorumRule.majorityOfSeats.needed seats filled := by
  simp [QuorumRule.needed, majorityOf]; omega

example : majorityOf 9 = 5 := rfl
example : majorityOf 15 = 8 := rfl
example : (QuorumRule.fraction 2 3).needed 9 9 = 6 := rfl
example : canStagger 15 3 5 = true := rfl
example : canStagger 9 2 3 = false := rfl
example : absentAtLeastPct 3 6 50 = true := rfl

/-- This file cites no provision; it is vocabulary only. -/
def countyCites : List (Nat × String) := []

#guard countyCitesExist countyCites

end TxLaw.Harris.Rules.BoardsCommon
