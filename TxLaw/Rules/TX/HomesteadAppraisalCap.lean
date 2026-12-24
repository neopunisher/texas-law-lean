import TxLaw.Rules.Core

/-!
# Tax Code § 23.23: the 10 percent limit on the appraised value of a residence homestead

Written from the official text as downloaded (current through 2025), in three passes:

1. **Types** – an improvement, a tax year's figures, and who qualified when.
2. **The text, clause by clause** – (a) the ceiling, (b)(2) the record, (c) and (c-1) when the
   limitation starts and ends, (d) the subchapters it does not reach, (e) "new improvement",
   (f) replacement structures after a casualty, (g) the disaster recovery program.
3. **Statements and proofs** – the appraised value never exceeds market value; with no new
   improvements it grows at most 10 percent a year, and at most (11/10)ⁿ over n years; a fall
   in market value passes through in full; when the limitation starts and that it does not
   come back.

Money is in cents. "10 percent" of a value in cents need not be a whole cent; the ceiling is
tested exactly (`a2_whole_cents`) and the division only names the largest whole-cent amount.

Places where the words leave something open are stated as theorems or marked
"**A choice:**" rather than settled quietly: (a) is a ceiling on an increase, not a formula
(`appraised`); (c) does not say what happens when an owner qualifies again after the limitation
expired (`requalifying_owner_two_readings`); "only if" in (f)(2) is read as "if and only if"
(`f2`); and (g)'s "only to the extent necessary" does not excuse what goes beyond the
program's requirement, but may leave the whole structure in (a)(2)(C) or only the value of the
excess (`g_extent_open`). On the words of (f)(2) and (a)(2)(C), any added
square footage brings the whole replacement structure into (a)(2)(C); `one_extra_square_foot`
shows the resulting jump in the ceiling.

Not modelled: whether the property is a residence homestead or qualifies under § 11.13 (taken
as facts); how market value is found (§§ 1.04(7), 23.01(b)–(d)); a value lowered on protest
(§ 23.01(e)); the reappraisal plan of § 25.18; what a "disaster recovery program" is, and
how much of a structure the program made necessary (taken as facts); § 23.231 (other real property); exemptions and
tax. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.TX.HomesteadAppraisalCap

/-! ## 1. Types -/

/-- An improvement to the homestead, as (e), (f) and (g) ask about it. -/
structure Improvement where
  /-- Market value of the improvement, in cents. (a)(2)(C) -/
  value : Cents
  /-- "made after the most recent appraisal of the property". (e) -/
  madeAfterMostRecentAppraisal : Bool := true
  /-- "increases the market value of the property". (e) -/
  increasesMarketValue : Bool := true
  /-- Its value is "included in the appraised value of the property for the preceding tax
  year". (e) -/
  inPriorAppraisedValue : Bool := false
  /-- "repairs to or ordinary maintenance of an existing structure or the grounds or another
  feature of the property". (e) -/
  repairOrMaintenance : Bool := false
  /-- "a replacement structure for a structure that was rendered uninhabitable or unusable by
  a casualty or by wind or water damage". (f) -/
  replacesCasualtyLoss : Bool := false
  /-- Its square footage "exceeds that of the replaced structure as that structure existed
  before the casualty or damage occurred". (f)(2)(A) -/
  largerFootage : Bool := false
  /-- Its exterior "is of higher quality construction and composition than that of the
  replaced structure". (f)(2)(B) -/
  betterExterior : Bool := false
  /-- Market value of what the added footage or better exterior has beyond what the disaster
  recovery program made necessary, including excess in a feature the program did require;
  0 when the program made all of it necessary. (g), "only to the extent necessary" -/
  valueNotRequired : Cents := 0
  /-- "to satisfy the requirements of the disaster recovery program it was necessary that"
  the square footage exceed that of the replaced structure. (g)(1) -/
  programRequiredFootage : Bool := false
  /-- The same, for the higher quality exterior. (g)(2) -/
  programRequiredExterior : Bool := false
  deriving DecidableEq, Repr

/-- One tax year's figures for one homestead. -/
structure Year where
  /-- "the market value of the property for the most recent tax year that the market value
  was determined by the appraisal office". (a)(1), (b)(1) -/
  marketValue : Cents
  /-- "the appraised value of the property for the preceding tax year". (a)(2)(A)–(B) -/
  priorAppraised : Cents
  /-- "the appraised value the property would have had in the preceding tax year if the
  casualty or damage had not occurred". (f)(1) -/
  priorAppraisedButForCasualty : Cents := priorAppraised
  /-- Improvements to the property; which are "new" is for (e)–(g). (a)(2)(C) -/
  improvements : List Improvement := []
  deriving DecidableEq, Repr

/-- What (b)(2) puts in the appraisal records. -/
structure Record where
  /-- "the market value of the property". (b)(2) -/
  marketValue : Cents
  /-- "the amount computed under Subsection (a)(2)". (b)(2) -/
  a2Amount : Cents
  deriving DecidableEq, Repr

/-- How the owner first qualified the property for a § 11.13 exemption. -/
inductive FirstQualified where
  /-- Qualified as of January 1 of this tax year: the ordinary rule of § 11.42(a), and also an
  exemption under § 11.13(c) or (d), which § 11.42(c) makes "effective as of January 1 of the
  tax year in which the person qualifies". (c) -/
  | onJanuary1 (year : Nat)
  /-- Acquired the property after January 1 of this tax year and received the exemption for
  the rest of it "as provided by Section 11.42(f)". (c-1) -/
  | underSec1142f (acquiredYear : Nat)
  deriving DecidableEq, Repr

/-- Who qualifies for a § 11.13 exemption in a given tax year. (c), second sentence. -/
structure Status where
  /-- "the owner of the property when the limitation took effect" qualifies. (c) -/
  owner : Bool := false
  /-- "the owner's spouse" qualifies. (c) -/
  spouse : Bool := false
  /-- The owner's "surviving spouse" qualifies. (c) -/
  survivingSpouse : Bool := false
  deriving DecidableEq, Repr

/-- The subchapters of chapter 23 under which property is appraised. (d) -/
inductive Subchapter where
  | A | B | C | D | E | F | G | H
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- (e): made after the most recent appraisal, increases market value, value "not included
in the appraised value of the property for the preceding tax year"; "does not include
repairs to or ordinary maintenance". -/
def e (i : Improvement) : Bool :=
  i.madeAfterMostRecentAppraisal && i.increasesMarketValue && !i.inPriorAppraisedValue
    && !i.repairOrMaintenance

/-- (f)(2)(A): "the square footage of the replacement structure exceeds that of the replaced
structure" -/
def f2A (i : Improvement) : Bool := i.largerFootage

/-- (f)(2)(B): "the exterior of the replacement structure is of higher quality" -/
def f2B (i : Improvement) : Bool := i.betterExterior

/-- (g)(1): the program made the larger square footage necessary. -/
def g1 (i : Improvement) : Bool := i.programRequiredFootage

/-- (g)(2): the program made the higher quality exterior necessary. -/
def g2 (i : Improvement) : Bool := i.programRequiredExterior

/-- (g), "only to the extent necessary to satisfy the requirements of the disaster recovery
program": the structure has something (f)(2) counts that goes beyond those requirements,
whether a second feature or more of a required one (a house built far larger than the program
asked). -/
def gExtentExceeded (i : Improvement) : Bool := i.valueNotRequired != 0

/-- (f)(2), as cut back by (g): "the replacement structure is considered to be a new
improvement only if" (A) or (B). **A choice:** "only if" is read as "if and only if", since
the opening words of (f) ("except as provided by Subdivision (2)") make subdivision (2) the
way back into "new improvement". (g) applies "only to the extent necessary to satisfy the
requirements of the disaster recovery program": its "or" lists what can trigger relief and
the extent clause limits it, so a necessity excuses only its own feature, and only as far as
the program required it. A structure that also has a feature the program did not require, or
more of a required feature than it required, stays a new improvement. **A choice:** whether
that leaves the whole structure in (a)(2)(C) or only part of its value; see
`a2CApportioned` and `g_extent_open`. -/
def f2 (i : Improvement) : Bool :=
  (f2A i && !g1 i) || (f2B i && !g2 i) || ((f2A i || f2B i) && gExtentExceeded i)

/-- (f), opening words: a replacement structure "is not treated as a new improvement",
"except as provided by Subdivision (2)". -/
def f (i : Improvement) : Bool := i.replacesCasualtyLoss && !f2 i

/-- A new improvement for (a)(2)(C): within (e) and not taken out by (f). -/
def newImprovement (i : Improvement) : Bool := e i && !f i

/-- (f)(1): in "the tax year in which the structure would have constituted a new
improvement", the value the property would have had "if the casualty or damage had not
occurred is considered to be the appraised value of the property for that year". -/
def f1 (y : Year) : Cents :=
  if y.improvements.any (fun i => e i && i.replacesCasualtyLoss) then
    y.priorAppraisedButForCasualty
  else y.priorAppraised

/-- (a)(1): the market value most recently determined. -/
def a1 (y : Year) : Cents := y.marketValue

/-- (a)(2)(A): "10 percent of the appraised value of the property for the preceding tax
year", in whole cents. The text says nothing of rounding; `a2_whole_cents` shows that for
a ceiling it does not matter. -/
def a2A (y : Year) : Cents := f1 y / 10

/-- (a)(2)(B): "the appraised value of the property for the preceding tax year", as (f)(1)
may replace it. -/
def a2B (y : Year) : Cents := f1 y

/-- (a)(2)(C): "the market value of all new improvements to the property". A replacement
structure that (f)(2) makes a new improvement counts at its whole market value, because
(f)(2) says "the replacement structure is considered to be a new improvement", not the added
footage or the better exterior. See `one_extra_square_foot`. -/
def a2C (y : Year) : Cents := ((y.improvements.filter newImprovement).map (·.value)).sum

/-- (a)(2): "the sum of" (A), (B) and (C). -/
def a2 (y : Year) : Cents := a2A y + a2B y + a2C y

/-- (a): the appraised value may be increased "to an amount not to exceed the lesser of"
(1) and (2). This is the ceiling. -/
def a (y : Year) : Cents := min (a1 y) (a2 y)

/-- The other reading of "only to the extent necessary" in (g), for the open point only: a
replacement structure that (f)(2)(A) or (B) would make a new improvement, and for which the
program made a feature necessary, counts at the value of what the program did not make
necessary, rather than all or nothing. -/
def a2CApportioned (y : Year) : Cents :=
  (y.improvements.map fun i =>
    if e i && i.replacesCasualtyLoss && (f2A i || f2B i) && (g1 i || g2 i) then
      i.valueNotRequired
    else if newImprovement i then i.value else 0).sum

/-- The ceiling of (a) with `a2CApportioned` in place of (a)(2)(C). -/
def aApportioned (y : Year) : Cents := min (a1 y) (a2A y + a2B y + a2CApportioned y)

/-- (b)(2): "include in the appraisal records both the market value of the property and the
amount computed under Subsection (a)(2)". -/
def b2 (y : Year) : Record := { marketValue := y.marketValue, a2Amount := a2 y }

/-- (c-1): the first tax year the owner is taken to have qualified. An owner under
§ 11.42(f) "is considered to have qualified the property for the exemption as of January 1
of the tax year following the tax year in which the owner acquired the property". -/
def c1 : FirstQualified → Nat
  | .onJanuary1 year => year
  | .underSec1142f acquiredYear => acquiredYear + 1

/-- (c), first sentence: the limitation "takes effect ... on January 1 of the tax year
following the first tax year the owner qualifies the property". -/
def cTakesEffect (q : FirstQualified) : Nat := c1 q + 1

/-- (c), second sentence: does the owner when the limitation took effect, or "the owner's
spouse or surviving spouse", qualify this tax year? -/
def cStill (s : Status) : Bool := s.owner || s.spouse || s.survivingSpouse

/-- (c): is the limitation in effect for tax year `y`? It has taken effect, and no tax year
from then through `y` is one in which "neither the owner ... nor the owner's spouse or
surviving spouse qualifies". **A choice,** twice: property is appraised as of January 1
(§ 23.01(a)), so a limitation that "expires on January 1" of a tax year does not govern
that year; and "the first tax year the owner qualifies" is read to happen once, so an
expired limitation does not start again. See `requalifying_owner_two_readings`. -/
def cInEffect (q : FirstQualified) (h : Nat → Status) (y : Nat) : Bool :=
  cTakesEffect q ≤ y &&
    (List.range (y + 1 - cTakesEffect q)).all fun k => cStill (h (cTakesEffect q + k))

/-- The other reading of (c): as `cInEffect` until the limitation expires, and after that it
starts afresh on January 1 of the tax year following a year `r` in which the owner qualifies
again, lasting while the owner, spouse or surviving spouse qualifies. -/
def cInEffectAfresh (q : FirstQualified) (h : Nat → Status) (y : Nat) : Bool :=
  cInEffect q h y ||
    (List.range (y - c1 q)).any fun k =>
      (h (c1 q + k)).owner &&
        (List.range (y - (c1 q + k))).all fun j => cStill (h (c1 q + k + 1 + j))

/-- (d): "This section does not apply to property appraised under Subchapter C, D, E, F, or
G." Subchapter H (restricted-use timber land) is not in the list. -/
def d : Subchapter → Bool
  | .C | .D | .E | .F | .G => true
  | .A | .B | .H => false

/-- Does the limitation govern this property for tax year `y`? (c) and (d) together. -/
def applies (q : FirstQualified) (h : Nat → Status) (s : Subchapter) (y : Nat) : Bool :=
  cInEffect q h y && !d s

/-- The appraised value for the year, for property not within (d). **A choice:** (a) only
says the office "may increase the appraised value ... to an amount not to exceed" the
ceiling. Because § 23.01(a) and (b)(1) require appraisal at market value unless the chapter
provides otherwise, the value is taken to be the ceiling itself when the limitation
applies, and market value when it does not. -/
def appraised (limited : Bool) (y : Year) : Cents := if limited then a y else y.marketValue

/-- Appraised value after a run of years with no new improvements, starting from appraised
value `v`, given each later year's market value. -/
def project (v : Cents) : List Cents → Cents
  | [] => v
  | m :: ms => project (a { marketValue := m, priorAppraised := v }) ms

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.TX, "23.23"), (.TX, "23.01"), (.TX, "11.13"), (.TX, "11.42"), (.TX, "25.18"),
   (.TX, "1.04")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### (a): the ceiling -/

/-- Limited or not, the appraised value never exceeds market value. (a)(1) -/
theorem appraised_le_market (limited : Bool) (y : Year) :
    appraised limited y ≤ y.marketValue := by
  unfold appraised
  split
  · exact Nat.min_le_left (a1 y) (a2 y)
  · exact Nat.le_refl _

/-- Rounding does not matter to the ceiling: a whole-cent amount is within (a)(2) as
computed here exactly when it is within 110 percent of last year's value plus new
improvements, with no rounding at all. -/
theorem a2_whole_cents (y : Year) (x : Cents) :
    x ≤ a2 y ↔ 10 * x ≤ 11 * f1 y + 10 * a2C y := by
  simp only [a2, a2A, a2B, Cents]
  omega

/-- With no new improvements, the appraised value rises at most 10 percent on last year's
(last year's as (f)(1) restates it, in a year of rebuilding). -/
theorem growth_at_most_ten_percent (y : Year) (h : a2C y = 0) : 10 * a y ≤ 11 * f1 y := by
  simp only [a, a1, a2, a2A, a2B, h, Cents]
  omega

/-- The limitation holds the value below market exactly when market value is more than
110 percent of last year's appraised value plus new improvements. -/
theorem limitation_binds_iff (y : Year) :
    a y < y.marketValue ↔ 11 * f1 y + 10 * a2C y < 10 * y.marketValue := by
  simp only [a, a1, a2, a2A, a2B, Cents]
  omega

/-- When market value is no higher than last year's appraised value, the limitation does
nothing: the ceiling is market value, and (a) permits no increase. -/
theorem market_fall_passes_through (y : Year) (h : y.marketValue ≤ f1 y) :
    a y = y.marketValue := by
  simp only [a, a1, a2, a2A, a2B, Cents] at h ⊢
  omega

/-- A higher market value or a higher value last year never lowers the ceiling. -/
theorem a_monotone (y z : Year) (hi : y.improvements = z.improvements)
    (hm : y.marketValue ≤ z.marketValue) (hp : f1 y ≤ f1 z) : a y ≤ a z := by
  have hc : a2C y = a2C z := by simp [a2C, hi]
  simp only [a, a1, a2, a2A, a2B, hc, Cents] at hm hp ⊢
  omega

/-! ### (e)–(g): new improvements and replacement structures -/

/-- A replacement structure no larger and no better clad than the one lost is never a new
improvement. (f) -/
theorem like_for_like_replacement_is_not_new (i : Improvement)
    (hr : i.replacesCasualtyLoss = true) (hA : i.largerFootage = false)
    (hB : i.betterExterior = false) : newImprovement i = false := by
  simp [newImprovement, f, f2, f2A, f2B, hr, hA, hB]

/-- (f)(1) sets the 10 percent aside for the year of rebuilding. A house appraised at
$100,000 after a fire, that would have been appraised at $300,000 without it, is rebuilt
like for like and is worth $320,000: there is no new improvement, yet the ceiling is
$320,000, more than three times last year's actual appraised value. -/
theorem casualty_base_can_exceed_ten_percent :
    ∃ y : Year, a2C y = 0 ∧ 11 * y.priorAppraised < 10 * a y :=
  ⟨{ marketValue := 320_000_00, priorAppraised := 100_000_00,
     priorAppraisedButForCasualty := 300_000_00,
     improvements := [{ value := 220_000_00, replacesCasualtyLoss := true }] }, by decide⟩

/-- **On the words, the whole replacement structure counts.** A homestead that would have
been appraised at $300,000 last year is worth $600,000 with its $400,000 replacement house.
Like for like, the ceiling is $330,000. Under (f)(2)(A) and (a)(2)(C), any added square
footage makes the whole structure a new improvement: (a)(2) comes to $730,000 and the ceiling
jumps to the full market value. -/
theorem one_extra_square_foot :
    a { marketValue := 600_000_00, priorAppraised := 300_000_00,
        improvements := [{ value := 400_000_00, replacesCasualtyLoss := true }] }
      = 330_000_00 ∧
    a { marketValue := 600_000_00, priorAppraised := 300_000_00,
        improvements := [{ value := 400_000_00, replacesCasualtyLoss := true,
                           largerFootage := true }] }
      = 600_000_00 := by decide

/-- (g) takes out exactly what it was needed for: a larger structure whose added footage the
program required, all of it, and nothing else, is not a new improvement. -/
theorem program_required_footage_is_not_new (i : Improvement)
    (hr : i.replacesCasualtyLoss = true) (hB : i.betterExterior = false)
    (hg : i.programRequiredFootage = true) (hv : i.valueNotRequired = 0) :
    newImprovement i = false := by
  simp [newImprovement, f, f2, f2A, f2B, g1, gExtentExceeded, hr, hB, hg, hv]

/-- "Only to the extent necessary": a replacement structure that meets (f)(2)(A) or (B) and
goes beyond what the program required is still a new improvement, even if the program
required some of that same feature. -/
theorem beyond_program_requirement_is_new (i : Improvement) (he : e i = true)
    (h2 : (f2A i || f2B i) = true) (hv : i.valueNotRequired ≠ 0) :
    newImprovement i = true := by
  have hx : gExtentExceeded i = true := by simp [gExtentExceeded, hv]
  simp [newImprovement, f, f2, he, h2, hx]

-- A 1,200 sq ft house is replaced; the program required 1,300 sq ft and the owner built 4,000.
-- The excess (worth $250,000) is not excused: the whole structure counts, or, apportioned,
-- the excess does. Neither reading stops at the $330,000 of a like-for-like house.
#guard
  let y : Year :=
    { marketValue := 600_000_00, priorAppraised := 300_000_00,
      improvements := [{ value := 400_000_00, replacesCasualtyLoss := true,
                         largerFootage := true, programRequiredFootage := true,
                         valueNotRequired := 250_000_00 }] }
  a y == 600_000_00 && aApportioned y == 580_000_00
-- Built to 1,300 sq ft exactly, nothing beyond: not a new improvement.
#guard a { marketValue := 600_000_00, priorAppraised := 300_000_00,
           improvements := [{ value := 400_000_00, replacesCasualtyLoss := true,
                              largerFootage := true, programRequiredFootage := true }] }
  == 330_000_00

/-- The facts of `g_extent_open`. -/
def gCase : Year :=
  { marketValue := 600_000_00, priorAppraised := 300_000_00,
    improvements := [{ value := 400_000_00, valueNotRequired := 30_000_00,
                       replacesCasualtyLoss := true, largerFootage := true,
                       betterExterior := true, programRequiredFootage := true }] }

/-- **(g)'s "only to the extent necessary" leaves the amount open.** The same $400,000
replacement house is larger, which the disaster recovery program required, and better clad,
which it did not; the better cladding is worth $30,000. Read feature by feature (`f2`), the
structure is a new improvement and counts whole, so the ceiling is the $600,000 market value.
Read as apportioning value (`a2CApportioned`), only the $30,000 counts, and the ceiling is
$360,000. The text does not say which. -/
theorem g_extent_open :
    a gCase = 600_000_00 ∧ aApportioned gCase = 360_000_00 := by decide

/-- The two readings of (g) part only when the program required something: if it required
nothing, the apportioned figure is the (a)(2)(C) figure. -/
theorem apportioned_agrees_without_program (y : Year)
    (h : ∀ i ∈ y.improvements, g1 i = false ∧ g2 i = false) :
    a2CApportioned y = a2C y := by
  unfold a2CApportioned a2C
  generalize y.improvements = l at h
  induction l with
  | nil => rfl
  | cons i is ih =>
    have hi := h i List.mem_cons_self
    have ht := ih (fun j hj => h j (List.mem_cons_of_mem _ hj))
    simp only [g1, g2] at hi
    cases hn : newImprovement i <;>
      simp_all [g1, g2]

/-! ### (c), (c-1), (d): when the limitation governs -/

/-- `cInEffect` unfolded: the limitation has taken effect, and in every tax year from then
through `y` the owner, spouse or surviving spouse qualified. -/
theorem cInEffect_iff (q : FirstQualified) (h : Nat → Status) (y : Nat) :
    cInEffect q h y = true ↔
      cTakesEffect q ≤ y ∧ ∀ t, cTakesEffect q ≤ t → t ≤ y → cStill (h t) = true := by
  simp only [cInEffect, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true, List.mem_range]
  constructor
  · intro ⟨h1, h2⟩
    refine ⟨h1, fun t ht1 ht2 => ?_⟩
    have := h2 (t - cTakesEffect q) (by omega)
    rwa [show cTakesEffect q + (t - cTakesEffect q) = t by omega] at this
  · intro ⟨h1, h2⟩
    exact ⟨h1, fun k hk => h2 _ (by omega) (by omega)⟩

/-- The limitation is not in effect in the first year the owner qualifies, or before. -/
theorem not_limited_through_first_qualifying_year (q : FirstQualified) (h : Nat → Status)
    (y : Nat) (hy : y ≤ c1 q) : cInEffect q h y = false := by
  cases hc : cInEffect q h y with
  | false => rfl
  | true =>
    have := ((cInEffect_iff q h y).mp hc).1
    simp only [cTakesEffect] at this
    omega

/-- So, for property not within (d), the first qualifying year is appraised at market
value: that year's value is the base for the first limited year. -/
theorem first_qualifying_year_is_at_market (q : FirstQualified) (h : Nat → Status) (y : Year) :
    appraised (cInEffect q h (c1 q)) y = y.marketValue := by
  simp [appraised, not_limited_through_first_qualifying_year q h (c1 q) (Nat.le_refl _)]

/-- What (c-1) does: an owner who gets the exemption for part of the year of purchase under
§ 11.42(f) actually first qualifies in that year, and on (c) alone would be limited from the
next January 1. (c-1) moves that a year later, to the second January 1 after the purchase,
the same year as for a buyer whose exemption began on the next January 1 under § 11.42(a). -/
theorem mid_year_buyers_agree (year : Nat) :
    cTakesEffect (.underSec1142f year) = cTakesEffect (.onJanuary1 year) + 1 ∧
    cTakesEffect (.underSec1142f year) = cTakesEffect (.onJanuary1 (year + 1)) := by
  simp [cTakesEffect, c1]

/-- Under the reading chosen in `cInEffect`, a limitation that has expired stays expired. -/
theorem once_expired_stays_expired (q : FirstQualified) (h : Nat → Status) (y z : Nat)
    (hy : cTakesEffect q ≤ y) (hyz : y ≤ z) (hx : cInEffect q h y = false) :
    cInEffect q h z = false := by
  cases hz : cInEffect q h z with
  | false => rfl
  | true =>
    have hall := ((cInEffect_iff q h z).mp hz).2
    have : cInEffect q h y = true :=
      (cInEffect_iff q h y).mpr ⟨hy, fun t ht1 ht2 => hall t ht1 (by omega)⟩
    simp_all

/-- The two readings of (c) differ only after an expiry: a limitation in effect on the chosen
reading is in effect on the other. -/
theorem cInEffectAfresh_of_cInEffect (q : FirstQualified) (h : Nat → Status) (y : Nat)
    (hc : cInEffect q h y = true) : cInEffectAfresh q h y = true := by
  simp [cInEffectAfresh, hc]

/-- **(c) is silent on an owner who qualifies again.** The owner qualifies from 2020, loses
the exemption for 2023 only, and qualifies again from 2024. "The first tax year the owner
qualifies" was 2020 and the limitation expired on January 1, 2023, so on those words it is
not in effect for 2025; if the owner's qualifying again in 2024 starts it afresh, it is. -/
theorem requalifying_owner_two_readings :
    ∃ (q : FirstQualified) (h : Nat → Status),
      cInEffect q h 2025 = false ∧ cInEffectAfresh q h 2025 = true :=
  ⟨.onJanuary1 2020, fun t => { owner := t != 2023 }, by decide⟩

/-! ### Year over year -/

/-- One year with no new improvements: at most 10 percent up. -/
theorem step_bound (m v : Cents) : 10 * a { marketValue := m, priorAppraised := v } ≤ 11 * v :=
  growth_at_most_ten_percent _ rfl

/-- After n years with no new improvements the appraised value is at most (11/10)ⁿ times
where it started, whatever the market did. -/
theorem project_bound (v : Cents) (ms : List Cents) :
    10 ^ ms.length * project v ms ≤ 11 ^ ms.length * v := by
  induction ms generalizing v with
  | nil => simp [project]
  | cons m ms ih =>
    have h1 := step_bound m v
    have h2 := ih (a { marketValue := m, priorAppraised := v })
    simp only [project, List.length_cons, Nat.pow_succ]
    calc 10 ^ ms.length * 10 * project (a { marketValue := m, priorAppraised := v }) ms
        = 10 * (10 ^ ms.length * project (a { marketValue := m, priorAppraised := v }) ms) := by
          ac_rfl
      _ ≤ 10 * (11 ^ ms.length * a { marketValue := m, priorAppraised := v }) :=
          Nat.mul_le_mul_left _ h2
      _ = 11 ^ ms.length * (10 * a { marketValue := m, priorAppraised := v }) := by ac_rfl
      _ ≤ 11 ^ ms.length * (11 * v) := Nat.mul_le_mul_left _ h1
      _ = 11 ^ ms.length * 11 * v := by ac_rfl

/-- And it ends no higher than the last year's market value. -/
theorem project_le_last_market (v : Cents) (ms : List Cents) (m : Cents) :
    project v (ms ++ [m]) ≤ m := by
  induction ms generalizing v with
  | nil => exact Nat.min_le_left _ _
  | cons x xs ih => exact ih _

/-! ### Worked cases -/

-- Appraised at $300,000 last year, worth $400,000 now: $330,000.
example : a { marketValue := 400_000_00, priorAppraised := 300_000_00 } = 330_000_00 := by decide
-- The same with a new $40,000 pool: $370,000. A $20,000 roof repair adds nothing.
example : a { marketValue := 400_000_00, priorAppraised := 300_000_00,
              improvements := [{ value := 40_000_00 }] } = 370_000_00 := by decide
example : a { marketValue := 400_000_00, priorAppraised := 300_000_00,
              improvements := [{ value := 20_000_00, repairOrMaintenance := true }] }
            = 330_000_00 := by decide
-- $200,000, then the market jumps to $300,000 and stays: four years below it, level in the fifth.
example : project 200_000_00 [300_000_00, 300_000_00, 300_000_00, 300_000_00] = 292_820_00 ∧
    project 200_000_00 [300_000_00, 300_000_00, 300_000_00, 300_000_00, 300_000_00]
      = 300_000_00 := by decide
-- A one-year dip resets the base: $300,000, down to $200,000, back to $300,000 gives $220,000.
example : project 300_000_00 [200_000_00, 300_000_00] = 220_000_00 := by decide
-- 10 percent of $100,000.05 is $10,000.005; the ceiling in whole cents is $110,000.05.
example : a2 { marketValue := 0, priorAppraised := 100_000_05 } = 110_000_05 := by decide
-- Bought in June 2024 with the exemption prorated under § 11.42(f): limited from 2026.
example : cTakesEffect (.underSec1142f 2024) = 2026 := by decide
-- Owner qualifies 2020–2022 and dies; the surviving spouse qualifies after that: still limited in 2025.
example : cInEffect (.onJanuary1 2020)
    (fun t => if t ≤ 2022 then { owner := true } else { survivingSpouse := true }) 2025 = true := by
  decide
-- The surviving spouse has kept it alive, so it is in effect on the other reading too.
#guard cInEffectAfresh (.onJanuary1 2020)
  (fun t => if t ≤ 2022 then { owner := true } else { survivingSpouse := true }) 2025
-- Expired in 2023, the owner back from 2024: afresh from 2025, not in 2024.
#guard cInEffectAfresh (.onJanuary1 2020) (fun t => { owner := t != 2023 }) 2024 == false
#guard cInEffectAfresh (.onJanuary1 2020) (fun t => { owner := t != 2023 }) 2025
-- Homestead land under open-space appraisal (Subchapter D) is outside the section; (d) does
-- not name Subchapter H.
example : applies (.onJanuary1 2020) (fun _ => { owner := true }) .D 2025 = false := by decide
example : d .H = false := by decide

namespace CaseLaw

/-- `appraised` and every theorem about it (`appraised_le_market`, `project`, `first_qualifying_year_is_at_market`). -/
def appraisedIsCeiling : OpenQuestion where
  sections := [(.TX, "23.23"), (.TX, "23.01")]
  question := "Section 23.23(a) says the appraisal office 'may increase' the appraised value \
    'to an amount not to exceed' the lesser of (a)(1) and (a)(2). When the limitation applies, \
    is the appraised value the ceiling itself, or may the office set any lower amount?"
  assumed := "The ceiling itself (`appraised`), because § 23.01(a) and § 23.23(b)(1) require \
    appraisal at market value; when the limitation does not apply, market value."

/-- `f2`, `f`, `newImprovement`, `a2C` and the theorems on replacement structures. -/
def f2OnlyIfIsIff : OpenQuestion where
  sections := [(.TX, "23.23")]
  question := "Is 'only if' in § 23.23(f)(2) also 'if': is a replacement structure that meets \
    (f)(2)(A) or (B) a new improvement, or does (f)(2) only state a necessary condition?"
  assumed := "If and only if (`f2`), since the opening words of (f), 'except as provided by \
    Subdivision (2)', make (f)(2) the way back into 'new improvement'."

def f2OnlyIfIsIff_ag : AgOpinion f2OnlyIfIsIff where
  citation := "Tex. Att'y Gen. Op. No. GA-0805 (2010)"
  opinion := 4128136
  words := "When the structure is replaced, either the square footage is increased or the \
    exterior of the replacement structure is of higher quality construction and composition \
    than was the previous structure ... and then by the application of subdivision (f)(2), \
    which requires that the replacement structure be treated as a \"new improvement.\""
  holding := "Yes, 'only if' works as 'if' too: in the Attorney General's third Hurricane Ike \
    scenario (a homestead rendered uninhabitable and rebuilt with more square footage or a \
    better exterior), (f)(2) 'requires that the replacement structure be treated as a new \
    improvement', so its market value is added under (a)(2)(C) on top of the (f)(1) value \
    plus 10 percent. Meeting (f)(2)(A) or (B) is treated as enough, not merely necessary; \
    without either (scenario 2) the replacement is not a new improvement. This is the \
    reading assumed."
  agrees := true
  currency := "The opinion is also in the collection as opinion 3899019. It quotes § 23.23(f) \
    as amended in 2009 (H.B. 1257, eff. June 19, 2009), and that text, including (f)(2)(A) \
    and (B) and the opening 'except as provided by Subdivision (2)', is word for word the \
    current text. H.B. 770 (eff. January 1, 2010) took effect before the opinion (September \
    30, 2010). The amendments since (H.B. 585, eff. 2014; S.B. 812, eff. 2019; S.B. 8, eff. \
    2022) did not change (f); the one that touches it is the addition of \
    (g), which 'notwithstanding Subsection (f)(2)' takes a replacement structure out of \
    'new improvement' to the extent a disaster recovery program made the larger footage or \
    better exterior necessary. (g) is an exception layered on (f)(2) and presupposes that \
    (f)(2) otherwise makes the structure a new improvement, so the opinion's reading still \
    applies outside (g). No Texas court decision in the project's case collection construes \
    § 23.23(f)."

/-- `f2`, `gExtentExceeded`, `program_required_footage_is_not_new` and
`beyond_program_requirement_is_new`. -/
def gExcusesOwnFeature : OpenQuestion where
  sections := [(.TX, "23.23")]
  question := "Under § 23.23(g), when the disaster recovery program made one feature necessary \
    (larger footage, (g)(1), or better exterior, (g)(2)) and the structure also has the other \
    feature of (f)(2) that the program did not require, is the structure still a new improvement?"
  assumed := "Yes: read with 'only to the extent necessary', a necessity excuses only its own \
    feature, (f)(2)(A) by (g)(1) and (f)(2)(B) by (g)(2), and only as far as the program \
    required it, so more of a required feature than that also keeps the structure new (`f2`)."

/-- `a2C` and `a` against `a2CApportioned` and `aApportioned`; see `g_extent_open`. -/
def gWholeStructure : OpenQuestion where
  sections := [(.TX, "23.23")]
  question := "When a replacement structure remains a new improvement under § 23.23(f)(2) and \
    (g), including one built beyond what the program required, does (a)(2)(C) count the market \
    value of the whole structure, or only the value of what the disaster recovery program did \
    not make necessary ('only to the extent necessary')?"
  assumed := "The whole structure (`a2C`), because (f)(2) says 'the replacement structure is \
    considered to be a new improvement'; the apportioned reading is `a2CApportioned`."

/-- `cInEffect`, `applies`, `once_expired_stays_expired`; see `requalifying_owner_two_readings`. -/
def requalifyingOwner : OpenQuestion where
  sections := [(.TX, "23.23"), (.TX, "11.13")]
  question := "After the limitation expires under § 23.23(c) because no qualifying person held \
    the exemption for a year, does it take effect again on January 1 of the year after the \
    owner qualifies under § 11.13 again?"
  assumed := "No: 'the first tax year the owner qualifies' happens once, so an expired \
    limitation stays expired (`cInEffect`), not restarted (`cInEffectAfresh`)."

theorem appraisedIsCeiling_settled : Settled appraisedIsCeiling := sorry
theorem f2OnlyIfIsIff_settled : Settled f2OnlyIfIsIff := sorry
theorem gExcusesOwnFeature_settled : Settled gExcusesOwnFeature := sorry
theorem gWholeStructure_settled : Settled gWholeStructure := sorry
theorem requalifyingOwner_settled : Settled requalifyingOwner := sorry

end CaseLaw

end TxLaw.Rules.TX.HomesteadAppraisalCap
