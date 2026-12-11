import TxLaw.Rules.Core

/-!
# Special District Local Laws Code §§ 3792.0602 and 3847.154: district sales and use tax elections

Two wordings that recur across the Special District Local Laws Code, each read
here in one district's chapter:

* **§ 3792.0602** (Orchard Management District No. 1): the tax needs a majority
  of the voters voting at an election (a); the board calls it by order, on any
  uniform election date, and may join it to another district election (b); the
  ballot names a rate "not to exceed" one or more increments of one-eighth of one
  percent (c). A grep of the code finds the (c) ballot wording in 17 sections
  (§§ 3792.0602, 3800.0602, 3901.252, ... 8409.152); the other sections were not
  each checked against this one.
* **§ 3847.154** (Airline Improvement District): the tax needs a majority of the
  voters voting at an election (a); it may not be adopted if the combined local
  rate would exceed two percent at any location in the district (b); and an
  approving election has no effect if, because another political subdivision
  adopts or raises its tax on the same election date, the combined rate would
  exceed two percent at any location (c). A grep finds "would exceed two percent
  at any location in the district" in 13 sections (§§ 3795.204, 3817.154,
  3847.154, ... 11002.204); again not each checked individually.

No chapter found by those greps uses both wordings. Where this file combines the
eighth-increment ballot rule with a 2% combined cap (`maxEighth` and the
theorems about it), the cap for a § 3792.0602-type district comes not from
§ 3847.154 but from § 3792.0603(c)(2), which points to Tax Code § 321.101(f)
(two percent at any location); neither is modelled here beyond that number.

Rates are in thousandths of one percent, so one-eighth of one percent is `125`
and two percent is `2000`; both meet exactly in whole numbers.

What is proved: valid ballot rates under § 3792.0602(c) are exactly the positive
multiples of 0.125% (`c_iff_eighths`), with no ceiling in that subsection; the
§ 3847.154(b) cap is decided by the worst location (`b_iff_worst`); combining
the eighth-increment rule with a 2% combined cap, the largest ballot rate that
fits is `maxEighth` (`fits_iff_le_maxEighth`), and none fits once others' rates
pass 1.875% (`no_rate_fits_above`); two same-day elections each within 2% can
together void the district's (`same_day_can_void`); (b) and (c) together come to
one test, the district's rate plus every other rate including same-day
increases, at most 2% everywhere (`b_and_not_c`), so the date at which (b) is
measured does not change the result; and reading "as a result" in (c) as
location-by-location causation does not change it either
(`causation_reading_same_outcome`).

Two questions the words leave open are recorded, not settled: whether "a
majority of the voters ... voting at an election" counts only the votes on the
proposition, or everyone who voted at an election the proposition was joined to
(`majority_readings_differ`); and whether "the board by order may call" is the
only way the § 3792.0602 election is called.

Not modelled: the rate the board then adopts and its cap (§ 3792.0603, a
separate block), Tax Code ch. 321 as applied by § 3792.0601 (including
§ 321.101(f)'s own 2% rule for municipalities), the calendar dates of
Election Code § 41.001(a) and its exceptions in § 41.001(b), the use of revenue
(§ 3847.154(a), second sentence), abolition (§ 3792.0607), a same-day *decrease*
by another subdivision, and what becomes of the other subdivision's own
same-day election. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.SD.DistrictSalesTaxElectionTemplate

/-! ## 1. Types -/

/-- One-eighth of one percent. § 3792.0602(c). Every rate in this file is a `Nat`
in thousandths of one percent. -/
def eighth : Nat := 125

/-- Two percent, the combined cap. § 3847.154(b), (c). -/
def twoPercent : Nat := 2000

/-- The count at the election. §§ 3792.0602(a), 3847.154(a). -/
structure Vote where
  /-- Ballots marked for the proposition. -/
  votesFor : Nat := 0
  /-- Ballots marked against the proposition. -/
  votesAgainst : Nat := 0
  /-- Voters of the district who voted at the election, including those who left
  this proposition blank. Differs from `votesFor + votesAgainst` only when the
  election is held "in conjunction with any other district election"
  (§ 3792.0602(b)). -/
  votersAtElection : Nat := 0
  deriving DecidableEq, Repr

/-- How the election was called. § 3792.0602(b). -/
structure Call where
  /-- "The board by order may call an election". (b) -/
  byBoardOrder : Bool := true
  /-- Held on a uniform election date (Election Code § 41.001(a)). -/
  uniformElectionDate : Bool := true
  /-- Held "in conjunction with any other district election"; permitted, so no
  test depends on it. -/
  jointWithOtherDistrictElection : Bool := false
  deriving DecidableEq, Repr

/-- One location in the district. § 3847.154(b), (c). -/
structure Location where
  /-- Combined rate of the sales and use taxes imposed there by other political
  subdivisions having territory in the district, apart from any change made on
  the district's election date. (b) -/
  others : Nat := 0
  /-- Increase there from another political subdivision that "adopts a sales and
  use tax or approves an increase in the rate" on the same election date. (c) -/
  sameDayIncrease : Nat := 0
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

namespace Sec3792_0602

/-- (a): "if authorized by a majority of the voters of the district voting at an
election held for that purpose".

**A choice:** counted as more votes for the proposition than against it, leaving
out voters who left it blank at a joint election. The other reading is
`aAtElection`; they differ (`majority_readings_differ`). -/
def a (v : Vote) : Bool := v.votesAgainst < v.votesFor

/-- (a), the other reading: more than half of everyone who voted at the election. -/
def aAtElection (v : Vote) : Bool := v.votersAtElection < 2 * v.votesFor

/-- (b): "The board by order may call an election ... The election may be held on
any uniform election date and in conjunction with any other district election."
The uniform-date requirement is Election Code § 41.001(a); the joint election is
permitted and tested nowhere.

**A choice:** "may call" is permissive, but the section names no other way the
election is called, so a call by board order is read here as required
(`byBoardOrder` must be true). See `CaseLaw.boardOrderOnly`. -/
def b (c : Call) : Bool := c.byBoardOrder && c.uniformElectionDate

/-- (c): the ballot rate is "one or more increments of one-eighth of one
percent". The ballot says "at a rate not to exceed ____ percent", so this is
the ceiling the voters authorize, not the rate imposed. -/
def c (r : Nat) : Bool := 0 < r && r % eighth == 0

/-- All of § 3792.0602 met: the district "may adopt" the tax at a rate up to `r`. -/
def authorized (call : Call) (v : Vote) (r : Nat) : Bool := b call && a v && c r

end Sec3792_0602

namespace Sec3847_154

/-- (a): "if authorized by a majority of the voters of the district voting at an
election called for that purpose". Same words as § 3792.0602(a), read the same
way (**A choice:** see `Sec3792_0602.a`). -/
def a (v : Vote) : Bool := v.votesAgainst < v.votesFor

/-- (b): "may not adopt a sales and use tax if as a result of the adoption of the
tax the combined rate of all sales and use taxes imposed by the district and
other political subdivisions ... would exceed two percent at any location in
the district". True when adoption is allowed.

**A choice:** measured before same-day changes by other subdivisions, which
(c) addresses separately; the other reading, counting them as "imposed", is
`bAfter`. The choice does not change whether the tax takes effect
(`b_and_not_c`), so it is not recorded as an open question; it does change which
subdivision stops the tax (`same_day_can_void`). -/
def b (r : Nat) (locs : List Location) : Bool :=
  locs.all fun l => r + l.others ≤ twoPercent

/-- (c), first condition: on the same election date "another political
subdivision adopts a sales and use tax or approves an increase in the rate" that
reaches some location in the district. -/
def sameDayChange (locs : List Location) : Bool :=
  locs.any fun l => 0 < l.sameDayIncrease

/-- (c): the election "has no effect" if it falls on the same date as another
subdivision's adoption or increase "and as a result the combined rate ... would
exceed two percent at any location in the district". True when the election is
void. -/
def c (r : Nat) (locs : List Location) : Bool :=
  sameDayChange locs && locs.any fun l => twoPercent < r + l.others + l.sameDayIncrease

/-- (c) read with strict causation, location by location: at some location the
excess must be "a result" of the same-day change, so the district's rate fit
there without it and exceeds 2% with it. -/
def cCausal (r : Nat) (locs : List Location) : Bool :=
  sameDayChange locs && locs.any fun l =>
    r + l.others ≤ twoPercent && twoPercent < r + l.others + l.sameDayIncrease

/-- The tax may take effect at rate `r`: approved (a), allowed (b), not voided (c). -/
def takesEffect (v : Vote) (r : Nat) (locs : List Location) : Bool :=
  a v && b r locs && !c r locs

/-- The single test `b_and_not_c` shows (b) and (c) amount to: every location,
same-day increases included, stays within 2%. -/
def bAfter (r : Nat) (locs : List Location) : Bool :=
  locs.all fun l => r + l.others + l.sameDayIncrease ≤ twoPercent

/-- The highest combined rate of the other subdivisions at any location. -/
def worst (locs : List Location) : Nat := locs.foldr (fun l m => max l.others m) 0

end Sec3847_154

/-- The eighth-increment ballot rule (§ 3792.0602(c)) combined with a 2%
combined cap: the largest rate in eighths of a percent that fits under 2% beside
others' combined rate `o`. For a § 3792.0602-type district the cap is
§ 3792.0603(c)(2) with Tax Code § 321.101(f); no chapter has both wordings. -/
def maxEighth (o : Nat) : Nat := (twoPercent - o) / eighth * eighth

/-! ## 3. Statements and proofs -/

open Sec3792_0602 in
/-- § 3792.0602(c): a ballot rate is valid exactly when it is a positive whole
number of eighths of one percent. -/
theorem c_iff_eighths (r : Nat) : c r = true ↔ ∃ n, 1 ≤ n ∧ r = eighth * n := by
  simp only [c, eighth, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq]
  constructor
  · intro ⟨h0, hm⟩; exact ⟨r / 125, by omega, by omega⟩
  · intro ⟨n, hn, hr⟩; subst hr; constructor <;> omega

open Sec3792_0602 in
/-- Between zero and 2% there are exactly sixteen valid ballot rates:
0.125%, 0.25%, ..., 2%. -/
theorem ballot_rates_within_cap (r : Nat) :
    (c r = true ∧ r ≤ twoPercent) ↔ ∃ n, 1 ≤ n ∧ n ≤ 16 ∧ r = eighth * n := by
  rw [c_iff_eighths]; simp only [twoPercent, eighth]
  constructor
  · intro ⟨⟨n, hn, hr⟩, hle⟩; exact ⟨n, hn, by omega, hr⟩
  · intro ⟨n, hn, h16, hr⟩; exact ⟨⟨n, hn, hr⟩, by omega⟩

/-- § 3792.0602(c) sets no ceiling on the ballot rate: 5% is as valid a ballot as
0.125%. The ceiling on the rate actually imposed is § 3792.0603(c), outside
this block, so this is silence in this section, not a defect. -/
example : Sec3792_0602.c 5000 = true := by decide
/-- 0.1% is not a whole number of eighths, so it cannot go on a § 3792.0602 ballot;
§ 3847.154 has no increment rule. -/
example : Sec3792_0602.c 100 = false := by decide

open Sec3792_0602 in
/-- The two readings of "a majority of the voters ... voting at an election"
(§ 3792.0602(a), § 3847.154(a)) give different answers at a joint election:
100 vote, 45 for, 40 against, 15 leave the proposition blank. -/
theorem majority_readings_differ :
    ∃ v : Vote, a v = true ∧ aAtElection v = false :=
  ⟨{ votesFor := 45, votesAgainst := 40, votersAtElection := 100 }, by decide, by decide⟩

open Sec3792_0602 in
/-- The stricter reading always implies the chosen one, provided the count is
consistent (no more marked ballots than voters). So the choice can only let a
proposition pass, never fail. -/
theorem atElection_implies_a (v : Vote)
    (h : v.votesFor + v.votesAgainst ≤ v.votersAtElection) :
    aAtElection v = true → a v = true := by
  simp only [aAtElection, a, decide_eq_true_eq]; omega

open Sec3847_154 in
/-- Helper for `b_iff_worst`: with the district's own rate also held to 2%, (b) is
the worst location's test. -/
theorem b_and_le_iff_worst (r : Nat) (locs : List Location) :
    (b r locs = true ∧ r ≤ twoPercent) ↔ r + worst locs ≤ twoPercent := by
  induction locs with
  | nil => simp [b, worst]
  | cons l ls ih =>
    have hcons : b r (l :: ls) = true ↔ r + l.others ≤ twoPercent ∧ b r ls = true := by
      simp [b]
    have hw : worst (l :: ls) = max l.others (worst ls) := rfl
    rw [hcons, hw, and_assoc, ih]
    simp only [twoPercent]; omega

open Sec3847_154 in
/-- § 3847.154(b) is decided by the worst location: for a district with at least
one location, adoption is allowed exactly when the district's rate plus the
highest combined rate of the others is at most 2%. (With no locations the test
of (b) is empty and passes for any rate; hence the hypothesis.) -/
theorem b_iff_worst (r : Nat) (locs : List Location) (hne : locs ≠ []) :
    b r locs = true ↔ r + worst locs ≤ twoPercent := by
  rw [← b_and_le_iff_worst]
  constructor
  · intro h
    refine ⟨h, ?_⟩
    obtain ⟨l, ls, rfl⟩ : ∃ l ls, locs = l :: ls := by
      cases locs with
      | nil => exact absurd rfl hne
      | cons l ls => exact ⟨l, ls, rfl⟩
    simp only [b, List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at h
    omega
  · exact fun h => h.1

open Sec3847_154 in
/-- Lowering the district's rate never turns an allowed adoption into a
forbidden one under § 3847.154(b). -/
theorem b_antitone (r r' : Nat) (locs : List Location) (h : r ≤ r') :
    b r' locs = true → b r locs = true := by
  simp only [b, List.all_eq_true, decide_eq_true_eq]
  intro hb l hl; have := hb l hl; omega

/-- A valid § 3792.0602(c) rate fits under a 2% combined cap beside others'
rate `o` exactly when it is at most `maxEighth o`. (For § 3792.0602-type
districts that cap is § 3792.0603(c)(2) / Tax Code § 321.101(f).) -/
theorem fits_iff_le_maxEighth (r o : Nat) (hr : Sec3792_0602.c r = true) :
    r + o ≤ twoPercent ↔ r ≤ maxEighth o := by
  obtain ⟨n, _, rfl⟩ := (c_iff_eighths r).1 hr
  simp only [maxEighth, twoPercent, eighth]; omega

/-- ... and `maxEighth o` is itself a valid ballot rate whenever any eighth fits. -/
theorem maxEighth_valid (o : Nat) (h : o + eighth ≤ twoPercent) :
    Sec3792_0602.c (maxEighth o) = true := by
  rw [c_iff_eighths]
  refine ⟨(twoPercent - o) / eighth, ?_, ?_⟩
  · simp only [twoPercent, eighth] at h ⊢; omega
  · simp only [maxEighth]; rw [Nat.mul_comm]

/-- Once others' combined rate at some location passes 1.875%, no valid
§ 3792.0602(c) rate fits under a 2% combined cap at that location. -/
theorem no_rate_fits_above (r o : Nat) (hr : Sec3792_0602.c r = true)
    (ho : twoPercent - eighth < o) : twoPercent < r + o := by
  obtain ⟨n, hn, rfl⟩ := (c_iff_eighths r).1 hr
  simp only [twoPercent, eighth] at ho ⊢; omega

example : maxEighth 1000 = 1000 := by decide
/-- With others at 1.3%, the most a ballot can name and still fit is 0.625%. -/
example : maxEighth 1300 = 625 := by decide

open Sec3847_154 in
/-- The block's witness: two same-day elections, each within 2% alone, together
void the district's. Others impose 1%; the district votes 0.5% (1.5% combined)
and another subdivision raises its rate by 0.75% the same day (1.75% combined
without the district). Together: 2.25%, so (c) makes the district's election
of no effect, though (b), measured before the same-day change, would have
allowed it. Under the other reading of (b) (`bAfter`) the adoption is
forbidden as well, so the two readings agree on the outcome. -/
theorem same_day_can_void :
    let locs := [{ others := 1000, sameDayIncrease := 750 : Location }]
    b 500 locs = true ∧ bAfter 0 locs = true ∧ c 500 locs = true ∧
      bAfter 500 locs = false := by
  decide

open Sec3847_154 in
/-- (b) and (c) together come to one test: the district's rate plus every other
rate, same-day increases included, at most 2% at every location. So it does not
matter whether (b) is measured before or after the other subdivision's
same-day change. -/
theorem b_and_not_c (r : Nat) (locs : List Location) :
    (b r locs && !c r locs) = bAfter r locs := by
  cases hs : sameDayChange locs
  · -- no same-day change: every increase is zero, so (b) is the whole test
    have hz : ∀ l ∈ locs, l.sameDayIncrease = 0 := by
      intro l hl
      simp only [sameDayChange, List.any_eq_false, decide_eq_true_eq] at hs
      have := hs l hl; omega
    have hc : c r locs = false := by simp [c, hs]
    rw [hc, Bool.not_false, Bool.and_true]
    apply Bool.eq_iff_iff.2
    simp only [b, bAfter, List.all_eq_true, decide_eq_true_eq]
    constructor
    · intro h l hl; have := h l hl; have := hz l hl; omega
    · intro h l hl; have := h l hl; omega
  · apply Bool.eq_iff_iff.2
    simp only [c, hs, Bool.true_and, b, bAfter, Bool.and_eq_true, Bool.not_eq_true',
      List.all_eq_true, List.any_eq_false, decide_eq_true_eq, Nat.not_lt]
    constructor
    · intro ⟨_, h⟩; exact h
    · intro h; exact ⟨fun l hl => by have := h l hl; omega, h⟩

open Sec3847_154 in
/-- Reading "as a result" in (c) as causation at the offending location
(`cCausal`) changes nothing: (b) already puts the district's rate plus others'
within 2% at every location, so wherever the same-day increase pushes the total
over 2%, the excess is caused by it. -/
theorem causation_reading_same_outcome (r : Nat) (locs : List Location) :
    (b r locs && !cCausal r locs) = (b r locs && !c r locs) := by
  cases hb : b r locs
  · rfl
  · have hall : ∀ l ∈ locs, r + l.others ≤ twoPercent := by
      simpa [b, List.all_eq_true] using hb
    have hany : (locs.any fun l =>
          r + l.others ≤ twoPercent && twoPercent < r + l.others + l.sameDayIncrease) =
        (locs.any fun l => twoPercent < r + l.others + l.sameDayIncrease) := by
      apply Bool.eq_iff_iff.2
      simp only [List.any_eq_true, Bool.and_eq_true, decide_eq_true_eq]
      constructor
      · intro ⟨l, hl, _, h⟩; exact ⟨l, hl, h⟩
      · intro ⟨l, hl, h⟩; exact ⟨l, hl, hall l hl, h⟩
    simp only [cCausal, c, hany]

open Sec3847_154 in
/-- The causal reading is not trivially the plain one: without (b), they part.
Others at 2.5% already; the district votes 0.5% and another subdivision adds
0.25% the same day. The plain (c) voids the election; the causal one does not,
since the excess was there before the same-day increase. (b) forbids it anyway.
-/
example :
    let locs := [{ others := 2500, sameDayIncrease := 250 : Location }]
    c 500 locs = true ∧ cCausal 500 locs = false ∧ b 500 locs = false := by
  decide

open Sec3847_154 in
/-- A worked case: 60 for, 40 against; others at 1% and 1.5% at two locations, no
same-day change. A 0.5% tax takes effect; 0.625% does not, because the second
location would reach 2.125%. -/
example :
    let v : Vote := { votesFor := 60, votesAgainst := 40, votersAtElection := 100 }
    let locs := [{ others := 1000 : Location }, { others := 1500 }]
    takesEffect v 500 locs = true ∧ takesEffect v 625 locs = false := by
  decide

open Sec3792_0602 in
/-- A worked case under § 3792.0602: called by board order on a uniform date,
joined to a director election, 0.25% on the ballot, carried 300 to 200. -/
example :
    authorized { jointWithOtherDistrictElection := true }
      { votesFor := 300, votesAgainst := 200, votersAtElection := 520 } 250 = true := by
  decide

def cites : List (Code × String) :=
  [(.SD, "3792.0602"), (.SD, "3792.0601"), (.SD, "3792.0603"), (.SD, "3792.0607"),
   (.SD, "3792.0501"), (.SD, "3847.154"), (.SD, "3847.152"), (.SD, "3847.157"),
   (.SD, "3847.002"), (.EL, "41.001"), (.TX, "321.101")]

#guard citesExist cites

namespace CaseLaw

/-- `Sec3792_0602.a`, `Sec3847_154.a`, `takesEffect` and `authorized` depend on
this (`majority_readings_differ`). -/
def majorityOfWhom : OpenQuestion where
  sections := [(.SD, "3792.0602"), (.SD, "3847.154")]
  question := "When the tax proposition is voted on together with another district election \
    (§ 3792.0602(b)), does 'a majority of the voters of the district voting at an election' \
    (§ 3792.0602(a), § 3847.154(a)) mean a majority of the votes cast on the proposition, or more \
    than half of everyone who voted at the election, counting those who left it blank?"
  assumed := "A majority of the votes cast on the proposition: more for than against \
    (`Sec3792_0602.a`, `Sec3847_154.a`)."

theorem majorityOfWhom_settled : Settled majorityOfWhom := sorry

/-- `Sec3792_0602.b`, `Call.byBoardOrder` and `authorized` depend on this. -/
def boardOrderOnly : OpenQuestion where
  sections := [(.SD, "3792.0602")]
  question := "§ 3792.0602(b) says the board 'by order may call' the election. Is a call by board \
    order the only way the election may be called, or may it be called some other way?"
  assumed := "Only by board order: `Sec3792_0602.b` requires `byBoardOrder`."

theorem boardOrderOnly_settled : Settled boardOrderOnly := sorry

end CaseLaw

end TxLaw.Rules.SD.DistrictSalesTaxElectionTemplate
