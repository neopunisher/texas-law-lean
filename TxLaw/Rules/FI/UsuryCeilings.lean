import TxLaw.Rules.Core

/-!
# Finance Code §§ 302.001, 302.002, 303.002, 303.003, 303.009: usury ceilings

The default maximum rate of interest, the delinquency charge allowed on a loan
at that rate, legal interest when no rate was agreed, and the weekly ceiling a
written agreement may use instead. Written from the official text as
downloaded (current through 2025), in three passes:

1. **Types** – rates, the kind of credit, a late payment.
2. **The text, clause by clause** – each subdivision as its own definition.
   Five sections are read and their letters collide, so a definition carries
   its section: `s302_001d` is § 302.001(d), `s303_009a` is § 303.009(a).
3. **Statements and proofs** – what follows from the text as written.

Rates a statute fixes are in basis points (`18_00` is 18 percent a year). The
auction rate alone is in hundredths of a basis point (`9_0625` is 9.0625
percent), because § 303.003(c) takes it "as published" and fixes no precision,
and the half-way case of the rounding in (a)(2) only shows at that grain.
Money is in cents; a percentage of money is tested by cross-multiplying.

Four things are stated rather than settled quietly.
* § 303.003(a)(2) rounds "to the nearest one-quarter of one percent" and does
  not say where a result exactly half-way goes. Half-way cannot happen for a
  rate published in whole thousandths of a percent (`no_tie_in_thousandths`);
  at a finer grain it can, and it moves the ceiling (`halfway_moves_the_ceiling`).
* § 303.009(d) says that for certain card accounts "the ceiling is 21 percent",
  while (a) and (b) say for the same facts that it is 18 or 24
  (`d_gives_two_answers`). Above 24 percent the conflict with (b) cannot be
  reconciled, and Government Code § 311.026(b) lets (d), the special
  provision, prevail. Below 21 percent the two can be reconciled by reading
  (d) as a cap laid over (a)–(c) (`s303_009dAsCap`), which § 311.026(a)
  arguably favours; the file instead takes 21 as a fixed figure, because (d)
  says "the ceiling is 21 percent" where (c) says "the limitation ... is 28
  percent". That is a choice recorded here, not an error in the text; the two
  readings part exactly below 21 percent (`d_readings_part_below_21`).
* § 303.009(f) makes "weekly ceiling" mean the figure after the 18/24/28 limits.
  If the weekly ceilings averaged under §§ 303.005(b), 303.008(b) are those for
  the same kind of credit as the contract (the choice in `averaged`), the
  average is already inside the limits and (a)–(c) never act on it
  (`averaged_needs_no_limit`). The text does not say which weekly ceilings are
  averaged: if business-limited ones are averaged and the result is used for
  other credit, (b) does act (`mixed_average_is_limited`). Averaging the
  unlimited figures and then limiting gives yet another number
  (`order_of_averaging_matters`).
* § 302.001(d) allows "the greater of five percent of the amount of the payment
  or $7.50", so the charge may exceed the payment (`charge_can_exceed_payment`).

Not modelled: what counts as interest, and time price differential (§ 301.002);
the actuarial spreading of § 302.001(c); the penalties of Chapter 305; any
"other law" that sets a maximum, other than the weekly ceiling; which week an
auction belongs to and the Monday-to-Sunday life of a ceiling (§ 303.003(b),
(c)); when the monthly, quarterly and annualized ceilings may be used
(§§ 303.004, 303.006, 303.007), the quarterly limit on card accounts with a
merchant discount (§ 303.006(c)), and the rounding of an average; the
agreements Chapter 303 does not reach (§ 303.301); whether an express
agreement to charge no interest shuts out legal interest under § 302.002.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.FI.UsuryCeilings

/-! ## 1. Types -/

/-- A yearly rate in basis points: `10_00` is 10 percent a year, `25` is
one-quarter of one percent. -/
abbrev Bp := Nat

/-- A yearly rate in hundredths of a basis point: `9_0625` is 9.0625 percent,
`2500` is one-quarter of one percent. Used for the auction rate of
§ 303.003(c) and its double. -/
abbrev Hbp := Nat

/-- What § 303.009 asks about the credit. -/
structure Credit where
  /-- (c): "credit is extended for a business, commercial, investment, or
  similar purpose". -/
  business : Bool := false
  /-- (d): "an open-end account credit agreement that provides for credit card
  transactions on which a merchant discount is not imposed or received by the
  creditor or a retail charge agreement under Chapter 345 without a merchant
  discount". The model does not rule out this together with `business`; if
  both are set, (d) governs under the choice made in `s303_009`. -/
  cardNoMerchantDiscount : Bool := false
  deriving DecidableEq, Repr

/-- An agreement to pay interest, as § 303.002 asks about it. -/
structure Agreement where
  /-- § 303.002: "a written agreement". -/
  written : Bool := true
  /-- § 303.009(c), (d): the kind of credit. -/
  credit : Credit := {}
  deriving DecidableEq, Repr

/-- A payment in default on a loan, as § 302.001(d) asks about it. -/
structure Late where
  /-- (d): the rate of interest the loan provides for. -/
  loanRate : Bp
  /-- (d): the loan "provide[s] for a delinquency charge". -/
  loanProvidesCharge : Bool := false
  /-- (d): whole days the payment has been in default. -/
  daysInDefault : Nat
  /-- (d): "the amount of the payment", in cents. -/
  payment : Cents
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 302.001(b): "The maximum rate or amount of interest is 10 percent a year
except as otherwise provided by law." -/
def s302_001b_max : Bp := 10_00

/-- § 302.001(b): "A greater rate of interest than 10 percent a year is
usurious unless otherwise provided by law." `otherLaw` is the maximum another
law provides for this credit, if one does. -/
def s302_001b (rate : Bp) (otherLaw : Option Bp := none) : Bool :=
  match otherLaw with
  | none => decide (s302_001b_max < rate)
  | some m => decide (m < rate)

/-- § 302.001(d), when: "a loan providing for a rate of interest that is 10
percent a year or less may provide for a delinquency charge" on a "payment in
default for a period of not less than 10 days". The subsection permits a term
of the loan; it gives no charge to a creditor whose loan has none. -/
def s302_001d_when (l : Late) : Bool :=
  l.loanRate ≤ 10_00 && l.loanProvidesCharge && 10 ≤ l.daysInDefault

/-- § 302.001(d), how much: "not to exceed the greater of five percent of the
amount of the payment or $7.50". Five percent is tested by cross-multiplying. -/
def s302_001d_amount (payment charge : Cents) : Bool :=
  charge * 100 ≤ 5 * payment || charge ≤ 7_50

/-- § 302.001(d): the delinquency charge this subsection authorizes, "[i]n
addition to interest authorized by Subsection (b)", so it is not counted
toward the 10 percent. `false` means only that (d) does not authorize the
charge; other law may. -/
def s302_001d (l : Late) (charge : Cents) : Bool :=
  s302_001d_when l && s302_001d_amount l.payment charge

/-- The largest whole-cent charge under § 302.001(d), written the way the text
puts it: the greater of five percent and $7.50. -/
def maxDelinquency (payment : Cents) : Cents := max (5 * payment / 100) 7_50

/-- § 302.002: "legal interest at the rate of six percent a year". -/
def s302_002_rate : Bp := 6_00

/-- § 302.002, first sentence: the creditor "has not agreed with an obligor to
charge the obligor any interest", and it is "the 30th day after the date on
which the amount is due" or later. The second sentence treats any agreed
compensation that is interest as an agreed rate, stated or not; that is the
flag `agreedInterest`. -/
def s302_002 (agreedInterest : Bool) (daysAfterDue : Nat) : Bool :=
  !agreedInterest && 30 ≤ daysAfterDue

/-- Days on which legal interest has run by the end of day `daysAfterDue`.
**A choice:** "beginning on the 30th day" is read to count the 30th day
itself, so day 30 is one day of interest. -/
def accrualDays (daysAfterDue : Nat) : Nat := daysAfterDue - 29

/-- Legal interest accrued, in cents. **A choice:** § 302.002 says "six
percent a year" and no more; a 365-day year and simple interest are used, and
a fraction of a cent is dropped. Where interest was agreed the answer is 0:
the agreed rate governs and there is no legal interest. -/
def legalInterest (principal : Cents) (agreedInterest : Bool) (daysAfterDue : Nat) : Cents :=
  if agreedInterest then 0 else principal * 6 * accrualDays daysAfterDue / (100 * 365)

/-- § 303.003(a)(1): "multiplying the auction rate by two". -/
def s303_003a1 (auction : Hbp) : Hbp := 2 * auction

/-- § 303.003(a)(2): "rounding the result obtained under Subdivision (1) to the
nearest one-quarter of one percent". The result is in basis points.
**A choice:** a result exactly half-way between two quarter points goes up;
the text does not say. -/
def s303_003a2 (doubled : Hbp) : Bp := 25 * ((doubled + 1250) / 2500)

/-- (a)(2) with the half-way case sent down instead. -/
def s303_003a2Down (doubled : Hbp) : Bp := 25 * ((doubled + 1249) / 2500)

/-- § 303.003(a): the rate computed for the weekly ceiling. -/
def s303_003a (auction : Hbp) : Bp := s303_003a2 (s303_003a1 auction)

/-- § 303.009(a): "If the rate computed ... is less than 18 percent a year, the
ceiling is 18 percent a year." -/
def s303_009a (computed : Bp) : Bool := computed < 18_00

/-- § 303.009(b): "Except as provided by Subsection (c), if the rate computed
... is more than 24 percent a year, the ceiling is 24 percent a year." -/
def s303_009b (k : Credit) (computed : Bp) : Bool := !k.business && 24_00 < computed

/-- § 303.009(c): for business, commercial, investment or similar credit, "the
limitation on the ceilings determined by those computations is 28 percent a
year". **A choice:** (c) is read as replacing (b)'s 24-percent maximum with
28 percent; (a)'s 18-percent minimum still applies to business credit. (c)
does not say whether (a) still applies; (b) is the only subsection that says
it yields to (c).

(c) speaks of "the limitation on the ceilings determined by those
computations", a limit; it does not say "the ceiling is 28 percent" as (d) says
"the ceiling is 21 percent". So (c) does not by itself make 28 percent the
ceiling (`business_below_28_when_computed_below`). American Pearl Group v.
National Payment Systems (Tex. 2025) wrote "For purposes of this dispute, the
maximum lawful interest rate is 28% per year", citing (c); the rate was not the
question certified, and the Consumer Credit Commissioner's published quarterly,
monthly and annualized ceilings for 2019 are 18.00 percent. The Fifth Circuit
records that letters from two members of the bar then told the Supreme Court of
Texas the commercial maximum is below 28 percent, and that the court dismissed
Pearl's motion for rehearing without changing the sentence (No. 23-10804, 15
July 2025, note 1). -/
def s303_009c (k : Credit) (computed : Bp) : Bool := k.business && 28_00 < computed

/-- § 303.009(d): for the card accounts and retail charge agreements it
describes, "the ceiling is 21 percent a year". -/
def s303_009d (k : Credit) : Bool := k.cardNoMerchantDiscount

/-- Does the text say the ceiling is `r`? One disjunct for each of (a)–(d),
and a last one for when none of them speaks, where the ceiling is the rate
computed. -/
def says (k : Credit) (computed r : Bp) : Bool :=
  (s303_009a computed && r == 18_00) || (s303_009b k computed && r == 24_00) ||
  (s303_009c k computed && r == 28_00) || (s303_009d k && r == 21_00) ||
  (!s303_009a computed && !s303_009b k computed && !s303_009c k computed &&
    !s303_009d k && r == computed)

/-- § 303.009(f): the ceiling "as determined after the application of this
section". **A choice:** where (d) applies it is taken alone, as a fixed 21
percent. Government Code § 311.026(b) settles only the conflict above 21
percent (computed 30: (b) says 24, (d) says 21), where both readings of (d)
give 21. For a computed rate below 21, § 311.026(a) ("construed, if possible,
so that effect is given to both") arguably favours `s303_009dAsCap`. The fixed
figure is chosen because (d)'s words "the ceiling is 21 percent" contrast with
(c)'s "the limitation ... is 28 percent", not because § 311.026 directs it;
see `d_gives_two_answers` and `d_readings_part_below_21`. -/
def s303_009 (k : Credit) (computed : Bp) : Bp :=
  if s303_009d k then 21_00
  else if s303_009a computed then 18_00
  else if s303_009b k computed then 24_00
  else if s303_009c k computed then 28_00
  else computed

/-- The other reading of (d): 21 percent as a maximum laid over (a)–(c)
rather than a fixed figure, which gives effect to (a) as well as (d)
(Government Code § 311.026(a)) at the cost of reading "is" as "is at most". -/
def s303_009dAsCap (k : Credit) (computed : Bp) : Bp :=
  let general := s303_009 { k with cardNoMerchantDiscount := false } computed
  if s303_009d k then min general 21_00 else general

/-- The weekly ceiling: § 303.003(a), then § 303.009. -/
def weeklyCeiling (k : Credit) (auction : Hbp) : Bp := s303_009 k (s303_003a auction)

/-- § 303.002: "The parties to a written agreement may agree to an interest
rate ... that does not exceed the applicable weekly ceiling." -/
def s303_002 (ag : Agreement) (auction : Hbp) (rate : Bp) : Bool :=
  ag.written && rate ≤ weeklyCeiling ag.credit auction

/-- § 302.001(b) with the weekly ceiling as the only "otherwise provided by
law": a written agreement has the weekly ceiling; any other agreement has 10
percent. A written agreement gets the weekly ceiling without having to
provide for it; Threlkeld v. Urech, 329 S.W.3d 84, 89 (Tex. App.—Dallas 2010),
so held (`CaseLaw.writtenGetsWeekly_ruling`). § 303.001(a) says only that use of a ceiling "is
optional", but § 303.002 lets the parties "agree to an interest rate ... that
does not exceed" it and sets no requirement like the one § 303.101(a) sets for
quarterly and annualized ceilings. Subchapter B and § 303.301 are left out. -/
def usurious (ag : Agreement) (auction : Hbp) (rate : Bp) : Bool :=
  s302_001b rate (if ag.written then some (weeklyCeiling ag.credit auction) else none)

/-- An average of rates. **A choice:** a fraction of a basis point is dropped;
§§ 303.005(b) and 303.008(b) say "averaging" and nothing about rounding. -/
def mean (l : List Nat) : Nat := l.sum / l.length

/-- §§ 303.005(b), 303.008(b): "averaging all of the weekly ceilings", with
"weekly ceiling" as § 303.009(f) defines it, after the limits. **A choice:**
this order rather than that of `averagedThenLimited`, and the weekly ceilings
averaged are those for the same kind of credit. -/
def averaged (k : Credit) (weeks : List Hbp) : Bp := mean (weeks.map (weeklyCeiling k))

/-- The other order: average the rates computed under § 303.003(a), then apply
§ 303.009 once to "the rate computed for the ... monthly ... ceiling". -/
def averagedThenLimited (k : Credit) (weeks : List Hbp) : Bp :=
  s303_009 k (mean (weeks.map s303_003a))

/-! ## 3. Statements and proofs -/

/-- `omega` does not look through the rate and money abbreviations. -/
local macro "rate_omega" : tactic => `(tactic| first | omega | (simp only [Bp, Hbp, Cents] at * <;> omega) |
    (simp [Bp, Hbp, Cents] at * <;> omega))

/-- Every section read for this file. -/
def cites : List (Code × String) :=
  [(.FI, "302.001"), (.FI, "302.002"), (.FI, "303.002"), (.FI, "303.003"), (.FI, "303.009"),
   (.FI, "301.002"), (.FI, "303.001"), (.FI, "303.004"), (.FI, "303.005"), (.FI, "303.006"),
   (.FI, "303.007"), (.FI, "303.008"), (.FI, "303.010"), (.FI, "303.011"), (.FI, "303.013"),
   (.FI, "303.014"), (.FI, "303.015"), (.FI, "303.101"), (.FI, "303.106"), (.FI, "303.301"),
   (.FI, "305.001"), (.FI, "305.002"), (.FI, "305.003"), (.FI, "305.004"), (.FI, "342.004"),
   (.FI, "342.455"), (.FI, "345.001"), (.FI, "345.002"), (.FI, "346.003"), (.GV, "311.026")]

-- Executable checks, not kernel proofs. Every section cited above is in the corpus.
#guard citesExist cites

/-- The chapters the five sections of this block name by number: Chapter 305
and Chapter 342 in § 302.001(b) and (d), Chapters 345, 347, 348 and 353 in
§ 303.002. They name no section by number; their references to a subsection or
subdivision ("Subsection (b)", "Subdivision (1)", "Subsection (c)") all stay
inside the section and land on text that is there. § 302.001(d) also names
"Subtitle B", which the corpus does not record as a unit. -/
def chapterRefs : List String := ["305", "342", "345", "347", "348", "353"]

-- None dangles: each chapter named is in the Finance Code and has sections.
#guard chapterRefs.all fun c => (corpus .FI).any fun ch => ch.id == c && !ch.sections.isEmpty

/-! ### The rounding, § 303.003(a)(2) -/

/-- (a)(2) gives the nearest quarter point: any quarter point strictly closer than one-eighth of a
percent to the doubled rate is the rounded figure. -/
theorem a2_is_the_nearest (x j : Nat) (h₁ : 2500 * j < x + 1250) (h₂ : x < 2500 * j + 1250) :
    s303_003a2 x = 25 * j := by
  simp only [s303_003a2]
  rate_omega

/-- Rounding up and rounding down at the half-way point differ only at the
half-way point: one-eighth of a percent past a quarter point. -/
theorem readings_of_a2_differ_iff (x : Nat) :
    s303_003a2 x ≠ s303_003a2Down x ↔ x % 2500 = 1250 := by
  simp only [s303_003a2, s303_003a2Down]
  rate_omega

/-- **The half-way case cannot arise for a rate in whole thousandths of a
percent** (ten of this file's units), and so not for one in whole basis
points: twice such a rate is never an odd number of eighths. -/
theorem no_tie_in_thousandths (auction : Nat) (h : auction % 10 = 0) :
    s303_003a2 (s303_003a1 auction) = s303_003a2Down (s303_003a1 auction) := by
  simp only [s303_003a2, s303_003a2Down, s303_003a1]
  rate_omega

/-- **Where it can arise, the text does not say which way it goes, and the
ceiling depends on it.** An auction rate of 9.0625 percent doubles to 18.125
percent: 18.25 percent if half-way goes up, 18 percent if it goes down, and
both are inside the limits of § 303.009. -/
theorem halfway_moves_the_ceiling :
    ∃ auction : Nat,
      s303_009 {} (s303_003a2 (s303_003a1 auction)) = 18_25 ∧
      s303_009 {} (s303_003a2Down (s303_003a1 auction)) = 18_00 :=
  ⟨9_0625, by decide⟩

/-- A higher doubled rate never rounds to a lower figure. -/
theorem a2_monotone (x y : Nat) (h : x ≤ y) : s303_003a2 x ≤ s303_003a2 y := by
  simp only [s303_003a2]
  rate_omega

/-! ### The limits, § 303.009 -/

/-- Away from (d), the text gives exactly one ceiling: (a), (b) and (c) leave
no gap and do not overlap. -/
theorem one_answer_without_d (k : Credit) (x r : Nat) (h : k.cardNoMerchantDiscount = false) :
    says k x r = true ↔ r = s303_009 k x := by
  rcases k with ⟨b, c⟩
  subst h
  cases b <;>
    simp [says, s303_009, s303_009a, s303_009b, s303_009c, s303_009d] <;>
    (repeat' split) <;> rate_omega

/-- **For a card account under (d), the text gives two ceilings.** With a
computed rate of 16 percent, (a) says "the ceiling is 18 percent" and (d) says
"the ceiling is 21 percent"; with 30 percent, (b) says 24 and (d) says 21.
Nothing in § 303.009 ranks them: (b) yields to (c) by its own words, but
neither (a) nor (b) mentions (d). Government Code § 311.026(b) resolves the
30-percent case for (d); the 16-percent case is left to the choice recorded in
`s303_009`. -/
theorem d_gives_two_answers :
    (says { cardNoMerchantDiscount := true } 16_00 18_00 = true ∧
     says { cardNoMerchantDiscount := true } 16_00 21_00 = true) ∧
    (says { cardNoMerchantDiscount := true } 30_00 24_00 = true ∧
     says { cardNoMerchantDiscount := true } 30_00 21_00 = true) := by decide

/-- **Whether (d) fixes the ceiling at 21 percent or only caps it there
matters exactly when the computed rate is below 21 percent.** -/
theorem d_readings_part_below_21 (k : Credit) (x : Nat) (h : k.cardNoMerchantDiscount = true) :
    s303_009dAsCap k x = s303_009 k x ↔ 21_00 ≤ x := by
  rcases k with ⟨b, c⟩
  subst h
  cases b <;>
    simp [s303_009dAsCap, s303_009, s303_009a, s303_009b, s303_009c, s303_009d] <;>
    (repeat' split) <;> rate_omega

/-- Every ceiling is at least 18 and at most 28 percent a year. -/
theorem within_18_28 (k : Credit) (x : Nat) : 18_00 ≤ s303_009 k x ∧ s303_009 k x ≤ 28_00 := by
  rcases k with ⟨b, c⟩
  cases b <;> cases c <;>
    simp [s303_009, s303_009a, s303_009b, s303_009c, s303_009d] <;>
    (repeat' split) <;> rate_omega

/-- **28 percent is a limit on the business ceiling, not the ceiling.** While
the computed rate is under 28 percent, so is the ceiling for business credit
(outside (d)). -/
theorem business_below_28_when_computed_below (x : Nat) (h : x < 28_00) :
    s303_009 { business := true } x < 28_00 := by
  simp [s303_009, s303_009a, s303_009b, s303_009c, s303_009d]
  (repeat' split) <;> rate_omega

/-- Credit that is not for a business, commercial, investment or similar
purpose never has a ceiling above 24 percent. -/
theorem consumer_at_most_24 (k : Credit) (x : Nat) (h : k.business = false) :
    s303_009 k x ≤ 24_00 := by
  rcases k with ⟨b, c⟩
  subst h
  cases c <;>
    simp [s303_009, s303_009a, s303_009b, s303_009c, s303_009d] <;>
    (repeat' split) <;> rate_omega

/-- The business ceiling is never below the ceiling for other credit, other
facts held fixed: (c) only raises the limit. -/
theorem consumer_le_business (card : Bool) (x : Nat) :
    s303_009 { business := false, cardNoMerchantDiscount := card } x ≤
    s303_009 { business := true, cardNoMerchantDiscount := card } x := by
  cases card <;>
    simp [s303_009, s303_009a, s303_009b, s303_009c, s303_009d] <;>
    (repeat' split) <;> rate_omega

/-- A higher computed rate never means a lower ceiling. -/
theorem monotone_in_computed (k : Credit) (x y : Nat) (h : x ≤ y) :
    s303_009 k x ≤ s303_009 k y := by
  rcases k with ⟨b, c⟩
  cases b <;> cases c <;>
    simp [s303_009, s303_009a, s303_009b, s303_009c, s303_009d] <;>
    (repeat' split) <;> rate_omega

/-- A higher auction rate never means a lower weekly ceiling. -/
theorem weekly_monotone (k : Credit) (a b : Nat) (h : a ≤ b) :
    weeklyCeiling k a ≤ weeklyCeiling k b :=
  monotone_in_computed k _ _ (a2_monotone _ _ (by simp only [s303_003a1]; rate_omega))

/-- Away from (d), the auction rate matters only in a window. The weekly
ceiling sits at 18 percent until the auction rate reaches 9.0625 percent. (At
exactly that rate the half-way choice decides; see `halfway_moves_the_ceiling`.) -/
theorem floor_until_9_0625 (k : Credit) (a : Nat) (h : k.cardNoMerchantDiscount = false) :
    weeklyCeiling k a = 18_00 ↔ a < 9_0625 := by
  have hr : s303_003a a ≤ 18_00 ↔ a < 9_0625 := by
    simp only [s303_003a, s303_003a1, s303_003a2]
    rate_omega
  rw [← hr]
  simp only [weeklyCeiling]
  generalize s303_003a a = x
  rcases k with ⟨b, c⟩
  subst h
  cases b <;>
    simp [s303_009, s303_009a, s303_009b, s303_009c, s303_009d] <;>
    (repeat' split) <;> rate_omega

/-- And it reaches the top once the auction rate is 11.9375 percent, or
13.9375 percent for business credit. -/
theorem top_from_11_9375_or_13_9375 (a : Nat) :
    (weeklyCeiling {} a = 24_00 ↔ 11_9375 ≤ a) ∧
    (weeklyCeiling { business := true } a = 28_00 ↔ 13_9375 ≤ a) := by
  have h24 : 24_00 ≤ s303_003a a ↔ 11_9375 ≤ a := by
    simp only [s303_003a, s303_003a1, s303_003a2]
    rate_omega
  have h28 : 28_00 ≤ s303_003a a ↔ 13_9375 ≤ a := by
    simp only [s303_003a, s303_003a1, s303_003a2]
    rate_omega
  rw [← h24, ← h28]
  simp only [weeklyCeiling]
  generalize s303_003a a = x
  constructor <;>
    simp [s303_009, s303_009a, s303_009b, s303_009c, s303_009d] <;>
    (repeat' split) <;> rate_omega

/-! ### The default and the ceiling, §§ 302.001(b), 302.002, 303.002 -/

/-- A written agreement at 18 percent or less is never usurious under these
sections, whatever the auction rate and whatever the credit, outside
Subchapter B and § 303.301 (which the model leaves out). -/
theorem eighteen_in_writing_is_safe (k : Credit) (a rate : Nat) (h : rate ≤ 18_00) :
    usurious { written := true, credit := k } a rate = false := by
  have := (within_18_28 k (s303_003a a)).1
  simp only [usurious, s302_001b, weeklyCeiling] at *
  simp
  rate_omega

/-- Between 10 and 18 percent the writing decides: the same rate is usurious
without one and lawful with one, whatever the auction rate and the credit. -/
theorem writing_decides_between_10_and_18 (k : Credit) (a rate : Nat) (h₁ : 10_00 < rate)
    (h₂ : rate ≤ 18_00) :
    usurious { written := false, credit := k } a rate = true ∧
    usurious { written := true, credit := k } a rate = false := by
  refine ⟨?_, eighteen_in_writing_is_safe k a rate h₂⟩
  simp only [usurious, s302_001b, s302_001b_max]
  exact decide_eq_true_iff.mpr h₁

/-! ### The delinquency charge, § 302.001(d) -/

/-- The cross-multiplied test and "the greater of five percent ... or $7.50"
allow the same whole-cent charges. -/
theorem d_amount_iff_max (payment charge : Nat) :
    s302_001d_amount payment charge = true ↔ charge ≤ maxDelinquency payment := by
  simp only [s302_001d_amount, maxDelinquency, Bool.or_eq_true, decide_eq_true_eq, Nat.max_def]
  split <;> rate_omega

/-- The two branches meet at a payment of $150: at or below it the limit is
$7.50, at or above it the limit is five percent. -/
theorem d_crossover (payment : Nat) :
    (payment ≤ 150_00 → maxDelinquency payment = 7_50) ∧
    (150_00 ≤ payment → maxDelinquency payment = 5 * payment / 100) := by
  simp only [maxDelinquency, Nat.max_def]
  constructor <;> intro _ <;> split <;> rate_omega

/-- **The charge may exceed the payment.** $7.50 is allowed on any payment, so
a $5 payment ten days in default on a 10 percent loan that provides for the
charge carries $7.50. -/
theorem charge_can_exceed_payment :
    ∃ (l : Late) (charge : Nat), s302_001d l charge = true ∧ l.payment < charge :=
  ⟨{ loanRate := 10_00, loanProvidesCharge := true, daysInDefault := 10, payment := 5_00 }, 7_50,
    by decide⟩

/-! ### Legal interest, § 302.002 -/

/-- Nothing accrues for the first 29 days after the due date. -/
theorem nothing_for_29_days (p : Nat) (agreed : Bool) (d : Nat) (h : d ≤ 29) :
    legalInterest p agreed d = 0 := by
  have : d - 29 = 0 := by omega
  simp [legalInterest, accrualDays, this]

/-- A full year of accrual, from the 30th day, is six percent of the principal. -/
theorem one_year_is_six_percent (p : Nat) : legalInterest p false (29 + 365) = p * 6 / 100 := by
  simp only [legalInterest, accrualDays, Bool.false_eq_true, ite_false, Nat.add_sub_cancel_left]
  exact Nat.mul_div_mul_right _ _ (by decide)

/-! ### Averaged ceilings and § 303.009(f) -/

private theorem sum_bounds (lo hi : Nat) : ∀ l : List Nat, (∀ x ∈ l, lo ≤ x ∧ x ≤ hi) →
    lo * l.length ≤ l.sum ∧ l.sum ≤ hi * l.length
  | [], _ => by simp
  | x :: xs, h => by
    have hx := h x (List.mem_cons_self ..)
    have ih := sum_bounds lo hi xs (fun y hy => h y (List.mem_cons_of_mem _ hy))
    simp only [List.sum_cons, List.length_cons, Nat.mul_succ]
    omega

private theorem mean_bounds (lo hi : Nat) (l : List Nat) (hne : l ≠ [])
    (h : ∀ x ∈ l, lo ≤ x ∧ x ≤ hi) : lo ≤ mean l ∧ mean l ≤ hi := by
  have hpos : 0 < l.length := List.length_pos_iff.mpr hne
  have ⟨h₁, h₂⟩ := sum_bounds lo hi l h
  exact ⟨(Nat.le_div_iff_mul_le hpos).mpr h₁,
    Nat.div_le_of_le_mul (by rw [Nat.mul_comm]; exact h₂)⟩

/-- **If the weekly ceilings averaged are those for the same kind of credit
(the choice in `averaged`), § 303.009(a)–(c) never act on the average.** An
average of weekly ceilings that are each already inside the limits for that
credit is inside them, so applying the section to it changes nothing. See
`mixed_average_is_limited` for what happens without that choice. -/
theorem averaged_needs_no_limit (k : Credit) (weeks : List Nat) (hne : weeks ≠ []) :
    s303_009 k (averaged k weeks) = averaged k weeks := by
  have hne' : weeks.map (weeklyCeiling k) ≠ [] := by simpa using hne
  have hb : ∀ lo hi, (∀ a, lo ≤ weeklyCeiling k a ∧ weeklyCeiling k a ≤ hi) →
      lo ≤ averaged k weeks ∧ averaged k weeks ≤ hi := fun lo hi hw =>
    mean_bounds lo hi _ hne' (fun x hx => by
      obtain ⟨a, _, rfl⟩ := List.mem_map.mp hx
      exact hw a)
  rcases k with ⟨b, c⟩
  cases c
  · cases b
    · have := hb 18_00 24_00 (fun a => ⟨(within_18_28 _ _).1, consumer_at_most_24 _ _ rfl⟩)
      simp [s303_009, s303_009a, s303_009b, s303_009c, s303_009d]
      (repeat' split) <;> rate_omega
    · have := hb 18_00 28_00 (fun a => within_18_28 _ _)
      simp [s303_009, s303_009a, s303_009b, s303_009c, s303_009d]
      (repeat' split) <;> rate_omega
  · have := hb 21_00 21_00 (fun a => by simp [weeklyCeiling, s303_009, s303_009d])
    simp only [s303_009, s303_009d, ite_true]
    rate_omega

/-- **Without that choice, (b) can act on an averaged ceiling.** §§ 303.005(b)
and 303.008(b) say "averaging all of the weekly ceilings" and do not say which:
when the computed rate is above 24 percent a week has a 24-percent ceiling
under (b) and a higher one under (c). Auctions at 14, 14, 13 and 13 percent give
business weekly ceilings of 28, 28, 26 and 26, averaging 27; used for other
credit (as § 303.006(a) lets a written contract use a quarterly ceiling), (b)
cuts that to 24. -/
theorem mixed_average_is_limited :
    averaged { business := true } [14_0000, 14_0000, 13_0000, 13_0000] = 27_00 ∧
    s303_009 {} (averaged { business := true } [14_0000, 14_0000, 13_0000, 13_0000]) = 24_00 := by
  decide

/-- **The order of averaging and limiting changes the answer.** A month of
four auctions, two at 5 percent and two at 15, computes to 10, 10, 30 and 30
percent. For business credit, limited first as (f) reads, the weeks are 18,
18, 28 and 28 and average 23 percent; averaged first they are 20 percent,
which (a) and (c) leave alone. -/
theorem order_of_averaging_matters :
    averaged { business := true } [5_0000, 5_0000, 15_0000, 15_0000] = 23_00 ∧
    averagedThenLimited { business := true } [5_0000, 5_0000, 15_0000, 15_0000] = 20_00 := by
  decide

/-! ### Worked cases -/

-- A 26-week bill auctioned at 4.56 percent: 9.12 rounds to 9.00, and the ceiling is 18 percent.
example : s303_003a 4_5600 = 9_00 ∧ weeklyCeiling {} 4_5600 = 18_00 := by decide
-- At 10.4 percent: 20.8 rounds to 20.75, inside the limits; a card account under (d) has 21.
example : weeklyCeiling {} 10_4000 = 20_75 ∧
    weeklyCeiling { cardNoMerchantDiscount := true } 10_4000 = 21_00 := by decide
-- At 13 percent: 26 percent is the business ceiling; other credit stops at 24.
example : weeklyCeiling { business := true } 13_0000 = 26_00 ∧ weeklyCeiling {} 13_0000 = 24_00 := by
  decide
-- With the ceiling at 20.75 percent, § 303.002 lets a written agreement fix 20.75 and not 20.76.
example : s303_002 {} 10_4000 20_75 = true ∧ s303_002 {} 10_4000 20_76 = false := by decide
-- A $400 payment 10 days late on a 10 percent loan that provides for a late charge: $20.00 is
-- allowed, $20.01 is not.
example :
    s302_001d { loanRate := 10_00, loanProvidesCharge := true, daysInDefault := 10, payment := 400_00 }
      20_00 = true ∧
    s302_001d { loanRate := 10_00, loanProvidesCharge := true, daysInDefault := 10, payment := 400_00 }
      20_01 = false := by decide
-- Nine days late, or a loan at 10.01 percent: (d) authorizes nothing.
example :
    s302_001d { loanRate := 10_00, loanProvidesCharge := true, daysInDefault := 9, payment := 400_00 }
      1 = false ∧
    s302_001d { loanRate := 10_01, loanProvidesCharge := true, daysInDefault := 10, payment := 400_00 }
      1 = false := by decide
-- The same $20 on a loan with no late-charge provision: (d) authorizes nothing.
example : s302_001d { loanRate := 10_00, loanProvidesCharge := false, daysInDefault := 10, payment := 400_00 }
    20_00 = false := by decide
-- $1,000 with no interest agreed: nothing on day 29, 16 cents on day 30, $60 after a year more.
example : legalInterest 1_000_00 false 29 = 0 ∧ legalInterest 1_000_00 false 30 = 16 ∧
    legalInterest 1_000_00 false 394 = 60_00 := by decide

namespace CaseLaw

/-- `s303_003a2` (and so `s303_003a`, `weeklyCeiling`); compare `s303_003a2Down`,
`readings_of_a2_differ_iff`, `halfway_moves_the_ceiling`. -/
def halfwayRounding : OpenQuestion where
  sections := [(.FI, "303.003")]
  question := "Under § 303.003(a)(2), when twice the auction rate is exactly half-way between \
    two quarter points, is it rounded up or down to the 'nearest one-quarter of one percent'?"
  assumed := "Rounded up (`s303_003a2`), not down (`s303_003a2Down`)."

/-- `s303_009c`, `s303_009`, `within_18_28`, `floor_until_9_0625`. -/
def businessFloor : OpenQuestion where
  sections := [(.FI, "303.009")]
  question := "Does § 303.009(c)'s 28-percent 'limitation on the ceilings' for business credit \
    replace only (b)'s 24-percent maximum, so that (a)'s 18-percent minimum still applies to \
    business credit?"
  assumed := "Yes: (c) replaces only (b); (a)'s 18-percent floor applies to business credit \
    (`s303_009c`, `s303_009`)."

/-- `s303_009`, `weeklyCeiling`; compare `s303_009dAsCap`, `d_gives_two_answers`,
`d_readings_part_below_21`. -/
def dFixedOrCap : OpenQuestion where
  sections := [(.FI, "303.009"), (.GV, "311.026")]
  question := "For the card accounts and retail charge agreements in § 303.009(d), is 'the \
    ceiling is 21 percent' a fixed ceiling, or a 21-percent maximum laid over (a), so that a \
    computed rate below 18 percent gives 18 rather than 21?"
  assumed := "A fixed 21 percent whenever (d) applies (`s303_009`), not a cap over (a)-(c) \
    (`s303_009dAsCap`)."

/-- `s303_009` (which tests (d) first) and `weeklyCeiling`. -/
def businessCardOverlap : OpenQuestion where
  sections := [(.FI, "303.009")]
  question := "When credit is both for a business purpose under § 303.009(c) and on a card \
    account or retail charge agreement without a merchant discount under § 303.009(d), which \
    subsection fixes the ceiling?"
  assumed := "(d) governs: 21 percent (`s303_009`)."

/-- `usurious` and the theorems built on it (`eighteen_in_writing_is_safe`,
`writing_decides_between_10_and_18`). -/
def writtenGetsWeekly : OpenQuestion where
  sections := [(.FI, "302.001"), (.FI, "303.001"), (.FI, "303.002")]
  question := "Does a written agreement get the § 303.002 weekly ceiling as the limit 'otherwise \
    provided by law' under § 302.001(b) without expressly providing for that ceiling, given that \
    § 303.001(a) makes use of a ceiling 'optional'?"
  assumed := "Yes: any written agreement is measured against the weekly ceiling (`usurious`); \
    Subchapter B and § 303.301 are left out."

/-- `accrualDays`, `legalInterest`, `nothing_for_29_days`, `one_year_is_six_percent`. -/
def legalInterestComputation : OpenQuestion where
  sections := [(.FI, "302.002")]
  question := "Under § 302.002, does legal interest 'beginning on the 30th day after the date on \
    which the amount is due' accrue for the 30th day itself, and is 'six percent a year' simple \
    interest on a 365-day year?"
  assumed := "Yes to both: day 30 is the first day of interest, simple interest on a 365-day \
    year, fractions of a cent dropped (`accrualDays`, `legalInterest`)."

/-- `mean`, and so `averaged` and `averagedThenLimited`. -/
def averageRounding : OpenQuestion where
  sections := [(.FI, "303.005"), (.FI, "303.008")]
  question := "When §§ 303.005(b) and 303.008(b) compute a monthly, quarterly or annualized \
    ceiling by 'averaging all of the weekly ceilings', how is a result that is not a whole \
    number of basis points rounded?"
  assumed := "A fraction of a basis point is dropped (`mean`)."

/-- `averaged`, `averaged_needs_no_limit`; compare `averagedThenLimited`,
`order_of_averaging_matters`, `mixed_average_is_limited`. -/
def whichWeeklyCeilingsAveraged : OpenQuestion where
  sections := [(.FI, "303.005"), (.FI, "303.008"), (.FI, "303.009")]
  question := "Are the 'weekly ceilings' averaged under §§ 303.005(b) and 303.008(b) the ones \
    after § 303.009's limits (per § 303.009(f)), and the ones for the same kind of credit as the \
    contract, rather than the raw § 303.003(a) rates averaged and then limited?"
  assumed := "Limited first, then averaged, using the weekly ceilings for the contract's kind of \
    credit (`averaged`), not `averagedThenLimited`."

theorem halfwayRounding_settled : Settled halfwayRounding := sorry
theorem businessFloor_settled : Settled businessFloor := sorry
theorem dFixedOrCap_settled : Settled dFixedOrCap := sorry
theorem businessCardOverlap_settled : Settled businessCardOverlap := sorry
def writtenGetsWeekly_ruling : Ruling writtenGetsWeekly where
  citation := "Threlkeld v. Urech, 329 S.W.3d 84, 89 (Tex. App.—Dallas 2010)"
  opinion := 2272329
  court := .appeals
  words := "This 18% minimum rate ceiling is applicable to written contracts through Section 303.002. ... Accordingly, Texas law authorizes an interest rate of at least 18% to be applied to a written contract such as the one at issue here, and the rate is not usurious."
  holding := "Yes. A borrower argued that 18 percent was usurious under § 302.001(b) because nothing in his written note provided for that rate. The court held that the Chapter 303 ceiling, at least its 18-percent minimum under § 303.009(a), applies to written contracts through § 303.002, so 18 percent on the note was not usurious. No contract language invoking the ceiling was needed."
  changed := false
  currency := "§§ 303.001 and 303.002 were amended by H.B. 2559 and § 303.009 by H.B. 3453, all effective Sept. 1, 2011, after the opinion. The current § 303.002 still lets \"[t]he parties to a written agreement\" agree to a rate up to \"the applicable weekly ceiling\". § 303.001(a) still says use of a ceiling is optional. § 303.009(a) still makes 18 percent the minimum ceiling, in the words the court quoted. § 302.001 has not been amended since 2001. The amendments do not change the answer."
theorem legalInterestComputation_settled : Settled legalInterestComputation := sorry
theorem averageRounding_settled : Settled averageRounding := sorry
theorem whichWeeklyCeilingsAveraged_settled : Settled whichWeeklyCeilingsAveraged := sorry

end CaseLaw

end TxLaw.Rules.FI.UsuryCeilings
