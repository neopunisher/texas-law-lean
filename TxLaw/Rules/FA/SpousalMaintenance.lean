import TxLaw.Rules.Core

/-!
# Family Code §§ 8.051, 8.054, 8.055: spousal maintenance

Who may be ordered maintenance, for how long, and how much a month, written
from the official text as downloaded (current through 2025):

1. **Types** – a span of time counted by anniversaries, and the facts the
   three sections ask about.
2. **The text, clause by clause** – one definition per subdivision, named
   `s51_…`, `s54_…`, `s55_…` after §§ 8.051, 8.054, 8.055.
3. **Statements and proofs** – what follows from the text as written.

Money is in cents. Time is a number of whole years plus days past the last
anniversary, because every line the text draws is a whole number of years.

Things the text leaves open are stated rather than settled quietly:

* The duration bands of § 8.054(a)(1) overlap. A marriage of exactly 20 years
  is in both the five-year and the seven-year band; exactly 30 years is in
  both the seven- and the ten-year band (`bands_overlap_at_20_and_30`,
  `overlap_only_on_the_anniversary`). Each band is a ceiling ("may not order
  ... more than"), so read literally the shorter one governs
  (`shorter_ceiling_is_the_literal_reading`); the other reading gives two and
  three years more (`readings_differ_only_on_the_anniversary`).
* (a)(1) states no ceiling at all for a marriage under ten years unless
  eligibility rests on § 8.051(1) (`a1_is_silent_iff`). Every eligible spouse
  so left out is one to whom § 8.051(2)(A) or (C) applies, and so falls under
  (b) (`every_eligible_spouse_has_a_limit`). That gap is closed only if (b)'s
  "for as long as the spouse continues to satisfy the eligibility criteria" is
  the outer bound for every such spouse; if a court instead sets a fixed term
  for one of them, no subsection caps that term.

The length of the marriage is taken as of the order (`Facts.married`), as the
Austin court of appeals measures it (`CaseLaw.marriageMeasuredWhen_ruling`).
Choices recorded where they are made: "eligibility ... established under Section
8.051(1)" and "a spouse to whom Section 8.051(2)(A) or (C) applies" include
the property condition of § 8.051's opening words (`eligibleUnder1`, `s54_b`);
"the spouse's" income in § 8.055(a)(2) is the obligor's (`cap`), as the San Antonio
court of appeals reads it (`CaseLaw.whoseIncome_ruling`).

Cross-references: every one in the three sections resolves (§ 71.004,
§ 8.051(1), § 8.051(2)(A) and (C), § 8.054(b), § 8.057), as do the ones
§ 71.004 makes in turn (§ 71.0021 and § 261.001(1)(C), (E), (G)–(K), (M)).
§ 8.055(b)–(d) are repealed and nothing on disk still cites them.

Not modelled: whether the court *should* order maintenance once it may
(§ 8.052 factors, § 8.053 presumption against the ten-year ground); which
proceeding the request is made in (opening words of § 8.051; § 8.001(1)
defines maintenance as an award "in a suit for dissolution of a marriage",
while § 8.051 also allows it in a later proceeding); what counts as family
violence (§ 71.004); "minimum reasonable needs"; the period over which income
is averaged (§ 8.055(a) does not give one); review, continuation and
modification (§ 8.054(c)–(d), § 8.057); termination (§ 8.056).
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.FA.SpousalMaintenance

/-! ## 1. Types -/

/-- A length of time: whole years completed, and days past the last
anniversary. Used for the length of the marriage and of an order. Chapter 8
does not define "year"; counting by anniversaries is assumed. -/
structure Span where
  /-- Whole years completed. -/
  years : Nat
  /-- Days since the last anniversary; `0` means the span ends on one. -/
  days : Nat := 0
  deriving DecidableEq, Repr

/-- "less than `n` years" -/
def Span.lessThan (s : Span) (n : Nat) : Bool := s.years < n

/-- "at least `n` years", "`n` years or longer", "`n` years or more" -/
def Span.atLeast (s : Span) (n : Nat) : Bool := n ≤ s.years

/-- "not more than `n` years": short of the `n`th anniversary, or on it. -/
def Span.notMoreThan (s : Span) (n : Nat) : Bool := s.years < n || (s.years == n && s.days == 0)

/-- Exactly `n` years, to the day. -/
def Span.exactly (s : Span) (n : Nat) : Bool := s.years == n && s.days == 0

/-- One span is no longer than another. -/
def Span.le (a b : Span) : Bool := a.years < b.years || (a.years == b.years && a.days ≤ b.days)

/-- When the offense of § 8.051(1) occurred. -/
inductive OffenseTiming where
  /-- (1)(A): "within two years before the date on which a suit for
  dissolution of the marriage is filed" -/
  | withinTwoYearsBeforeFiling
  /-- (1)(B): "while the suit is pending" -/
  | whileSuitPending
  /-- Any other time. -/
  | otherTime
  deriving DecidableEq, Repr

/-- What §§ 8.051 and 8.054(a)(1), (b) ask about. -/
structure Facts where
  /-- How long the spouses were married to each other. § 8.051(2)(B),
  § 8.054(a)(1). This is the length as of the order, not as of filing or trial
  (*Hutcherson v. Hutcherson* (Tex. App.—Austin 2026); see
  `CaseLaw.marriageMeasuredWhen_ruling`). -/
  married : Span
  /-- The spouse seeking maintenance "will lack sufficient property, including
  the spouse's separate property, on dissolution of the marriage to provide
  for the spouse's minimum reasonable needs". § 8.051, opening words.
  Defaults to `true` so the examples can vary the grounds. -/
  lacksSufficientProperty : Bool := true
  /-- The other spouse "was convicted of or received deferred adjudication for
  a criminal offense that also constitutes an act of family violence, as
  defined by Section 71.004, committed during the marriage against the other
  spouse or the other spouse's child". § 8.051(1). -/
  violenceOffense : Bool := false
  /-- When that offense occurred. § 8.051(1)(A)–(B). The two years run to the
  offense, not to the conviction; the text puts no date on the conviction. -/
  offenseTiming : OffenseTiming := .otherTime
  /-- "unable to earn sufficient income ... because of an incapacitating
  physical or mental disability". § 8.051(2)(A). -/
  incapacitatingDisability : Bool := false
  /-- "lacks the ability to earn sufficient income to provide for the spouse's
  minimum reasonable needs". § 8.051(2)(B). -/
  lacksAbilityToEarn : Bool := false
  /-- "the custodian of a child of the marriage of any age who requires
  substantial care and personal supervision because of a physical or mental
  disability that prevents the spouse from earning sufficient income".
  § 8.051(2)(C). -/
  custodianOfDisabledChild : Bool := false
  deriving DecidableEq, Repr

/-- What § 8.054(a)(2) asks about: why the spouse's ability to provide for
minimum reasonable needs "is substantially or totally diminished". These are
worded differently from the grounds of § 8.051(2) and are kept apart. -/
structure Impediment where
  /-- (a)(2)(A): "physical or mental disability of the spouse seeking
  maintenance" (not "incapacitating", unlike § 8.051(2)(A)). -/
  disability : Bool := false
  /-- (a)(2)(B): "duties as the custodian of an infant or young child of the
  marriage" (not a disabled child of any age, unlike § 8.051(2)(C)). -/
  custodianOfInfantOrYoungChild : Bool := false
  /-- (a)(2)(C): "another compelling impediment to earning sufficient income". -/
  otherCompelling : Bool := false
  deriving DecidableEq, Repr

/-- Average monthly amounts, in cents, sorted under § 8.055(a-1). -/
structure Income where
  /-- (a-1)(1)(A): wages, salary and "other compensation for personal services". -/
  wages : Cents := 0
  /-- (a-1)(1)(B): "interest, dividends, and royalty income". -/
  interestDividendsRoyalties : Cents := 0
  /-- (a-1)(1)(C): "self-employment income". -/
  selfEmployment : Cents := 0
  /-- (a-1)(1)(D): rent received. -/
  rent : Cents := 0
  /-- (a-1)(1)(D): "operating expenses and mortgage payments, but not
  including noncash items such as depreciation". -/
  rentalExpensesAndMortgage : Cents := 0
  /-- (a-1)(1)(E): "all other income actually being received". -/
  otherReceived : Cents := 0
  /-- (a-1)(2)(A)–(H): return of principal, accounts receivable, public
  assistance, TANF, foster care payments, VA service-connected disability
  compensation, SSI, social security and disability benefits, workers'
  compensation. **A choice:** an item named here goes here even if a word in
  (1)(E) also fits it (social security retirement is a "retirement benefit");
  the specific exclusion is taken to control the general inclusion. -/
  excluded : Cents := 0
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 8.051(1)(A)–(B): the offense occurred "within two years before the date
on which a suit for dissolution of the marriage is filed; or while the suit
is pending". -/
def s51_1timing (f : Facts) : Bool :=
  f.offenseTiming == .withinTwoYearsBeforeFiling || f.offenseTiming == .whileSuitPending

/-- § 8.051(1): the family violence offense, at one of the two times. -/
def s51_1 (f : Facts) : Bool := f.violenceOffense && s51_1timing f

/-- § 8.051(2)(A): incapacitating physical or mental disability. -/
def s51_2A (f : Facts) : Bool := f.incapacitatingDisability

/-- § 8.051(2)(B): "has been married to the other spouse for 10 years or
longer and lacks the ability to earn sufficient income". -/
def s51_2B (f : Facts) : Bool := f.married.atLeast 10 && f.lacksAbilityToEarn

/-- § 8.051(2)(C): custodian of a disabled child of the marriage. -/
def s51_2C (f : Facts) : Bool := f.custodianOfDisabledChild

/-- § 8.051: "the court may order maintenance for either spouse only if" the
spouse will lack sufficient property "and" (1) or (2) is met. This is the
gate, not an entitlement: the court "may". -/
def eligible (f : Facts) : Bool :=
  f.lacksSufficientProperty && (s51_1 f || s51_2A f || s51_2B f || s51_2C f)

/-- § 8.054(a)(1)(A)(i): "the eligibility of the spouse ... is established
under Section 8.051(1)". **A choice:** this is read as the opening words of
§ 8.051 (the spouse "will lack sufficient property") together with
subdivision (1), since eligibility under § 8.051 needs both. For a spouse who
is eligible at all it makes no difference. -/
def eligibleUnder1 (f : Facts) : Bool := f.lacksSufficientProperty && s51_1 f

/-- § 8.054(a)(1)(A)(i): five years, if "married to each other for less than
10 years and the eligibility ... is established under Section 8.051(1)". -/
def s54_a1Ai (f : Facts) : Bool := f.married.lessThan 10 && eligibleUnder1 f

/-- § 8.054(a)(1)(A)(ii): five years, if "married to each other for at least
10 years but not more than 20 years". -/
def s54_a1Aii (f : Facts) : Bool := f.married.atLeast 10 && f.married.notMoreThan 20

/-- § 8.054(a)(1)(B): seven years, if "married to each other for at least 20
years but not more than 30 years". -/
def s54_a1B (f : Facts) : Bool := f.married.atLeast 20 && f.married.notMoreThan 30

/-- § 8.054(a)(1)(C): ten years, if "married to each other for 30 years or more". -/
def s54_a1C (f : Facts) : Bool := f.married.atLeast 30

/-- § 8.054(a)(1), read literally: the court "may not order maintenance that
remains in effect for more than" each period whose condition is met. An order
lasting `order` after its date is allowed if it offends none of them. -/
def s54_a1 (f : Facts) (order : Span) : Bool :=
  (!(s54_a1Ai f || s54_a1Aii f) || order.notMoreThan 5)
    && (!s54_a1B f || order.notMoreThan 7)
    && (!s54_a1C f || order.notMoreThan 10)

/-- The ceiling of § 8.054(a)(1) in years, if any band applies.
**A choice:** where two bands apply this takes the shorter, because each band
is a prohibition and an order must offend neither; see
`shorter_ceiling_is_the_literal_reading`. -/
def a1Ceiling (f : Facts) : Option Nat :=
  if s54_a1Ai f || s54_a1Aii f then some 5
  else if s54_a1B f then some 7
  else if s54_a1C f then some 10
  else none

/-- The other reading: the band for the longer marriage is the one meant, as
if (A)(ii) and (B) said "less than" 20 and 30 years. -/
def a1CeilingLonger (f : Facts) : Option Nat :=
  if s54_a1C f then some 10
  else if s54_a1B f then some 7
  else if s54_a1Ai f || s54_a1Aii f then some 5
  else none

/-- An order of this length stays within a ceiling of `c` years; where there
is no ceiling, any order does. -/
def within (order : Span) : Option Nat → Bool
  | some c => order.notMoreThan c
  | none => true

/-- § 8.054(a)(2): the court "shall limit the duration of a maintenance order
to the shortest reasonable period ... unless" (A), (B) or (C). True when none
of the three lifts the duty. It stands beside the ceiling of (a)(1) ("and"), not
in its place. This is the subdivision alone: the opening words of (a), "Except as
provided by Subsection (b)", are applied by `shortestPeriodDuty`. -/
def s54_a2 (i : Impediment) : Bool :=
  !(i.disability || i.custodianOfInfantOrYoungChild || i.otherCompelling)

/-- § 8.054(b): "a spouse to whom Section 8.051(2)(A) or (C) applies".
**A choice**, as for `eligibleUnder1`: the property condition of § 8.051's
opening words is included, so a spouse who is not eligible gets no limit
from (b). -/
def s54_b (f : Facts) : Bool := f.lacksSufficientProperty && (s51_2A f || s51_2C f)

/-- The longest an order may run. -/
inductive Limit where
  /-- § 8.054(a)(1): this many years after the date of the order. -/
  | years (n : Nat)
  /-- § 8.054(b): "for as long as the spouse continues to satisfy the
  eligibility criteria prescribed by the applicable provision". -/
  | whileEligible
  /-- Neither (a)(1) nor (b) states a limit. -/
  | noneStated
  deriving DecidableEq, Repr

/-- A ceiling of (a)(1), or the lack of one, as a limit. -/
def Limit.ofCeiling : Option Nat → Limit
  | some n => .years n
  | none => .noneStated

/-- § 8.054(a)–(b) together: "Except as provided by Subsection (b)", the
ceiling of (a)(1). (b) says "may", so a court can still set a fixed term;
this is the outer bound. -/
def limit (f : Facts) : Limit :=
  if s54_b f then .whileEligible else .ofCeiling (a1Ceiling f)

/-- § 8.054(a)(2) with the opening words of (a): "Except as provided by
Subsection (b), a court: (1) ... and (2) shall limit the duration". The
exception stands before both subdivisions, so it reaches the duty as it reaches
the ceilings. **A choice**, as for `limit`: every spouse to whom (b) applies is
outside (a), even if the court, which only "may" order for as long as the spouse
stays eligible, sets a fixed term; see `CaseLaw.subsectionBOuterBound`. -/
def shortestPeriodDuty (f : Facts) (i : Impediment) : Bool := !s54_b f && s54_a2 i

/-- § 8.055(a-1)(1)(D): "rent after deducting operating expenses and mortgage
payments". **A choice:** a rental loss counts as nothing rather than reducing
other income; the text lists what gross income "includes" and does not speak
of losses. -/
def s55_a1_1D (i : Income) : Cents := i.rent - i.rentalExpensesAndMortgage

/-- § 8.055(a-1): gross income "includes" (1)(A)–(E) and "does not include"
(2)(A)–(H). -/
def s55_a1 (i : Income) : Cents :=
  i.wages + i.interestDividendsRoyalties + i.selfEmployment + s55_a1_1D i + i.otherReceived

/-- § 8.055(a), read literally: a monthly `amount` is allowed if it is not
"more than the lesser of: (1) $5,000; or (2) 20 percent of the spouse's
average monthly gross income". `5 * amount ≤ gross` is "not more than 20
percent" with no rounding. -/
def s55_a (gross amount : Cents) : Bool := amount ≤ 5_000_00 && 5 * amount ≤ gross

/-- The most § 8.055(a) allows a month, in whole cents. `gross` is the
obligor's average monthly gross income; first a choice, now the reading of
Wallace v. Wallace (Tex. App.—San Antonio 2024), see `CaseLaw.whoseIncome_ruling`. "the spouse's" in (a)(2) has
only "an obligor" before it in the sentence, and § 8.001(1) defines
maintenance as payments "from the future income of one spouse". -/
def cap (gross : Cents) : Cents := min 5_000_00 (gross / 5)

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. The definitions rest on 8.051, 8.054, 8.055,
8.001 and 1.003; 71.004, 71.0021 and 261.001 were read to check the
cross-reference in § 8.051(1); 8.052, 8.053, 8.056, 8.057, 8.060 and 8.061 were
read only to scope what is not modelled. -/
def cites : List (Code × String) :=
  [(.FA, "8.051"), (.FA, "8.054"), (.FA, "8.055"), (.FA, "8.001"), (.FA, "8.052"),
   (.FA, "8.053"), (.FA, "8.056"), (.FA, "8.057"), (.FA, "8.060"), (.FA, "8.061"),
   (.FA, "1.003"), (.FA, "71.004"), (.FA, "71.0021"), (.FA, "261.001")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- `omega` does not look through the `Cents` abbreviation; this unfolds it first. -/
local macro "omega_cents" : tactic => `(tactic| ((try unfold Cents at *); omega))

/-! ### Duration: the bands of § 8.054(a)(1) -/

/-- **Two bands apply to one marriage.** Exactly 20 years is "not more than
20 years" under (A)(ii) and "at least 20 years" under (B); exactly 30 years is
"not more than 30 years" under (B) and "30 years or more" under (C). The two
readings give five or seven years in the first case, seven or ten in the second. -/
theorem bands_overlap_at_20_and_30 :
    (∃ f : Facts, s54_a1Aii f = true ∧ s54_a1B f = true
        ∧ a1Ceiling f = some 5 ∧ a1CeilingLonger f = some 7) ∧
    (∃ f : Facts, s54_a1B f = true ∧ s54_a1C f = true
        ∧ a1Ceiling f = some 7 ∧ a1CeilingLonger f = some 10) :=
  ⟨⟨{ married := { years := 20 } }, by decide⟩,
   ⟨{ married := { years := 30 } }, by decide⟩⟩

/-- The overlap is those two days and nothing else: (A)(ii) and (B) meet only
at exactly 20 years, (B) and (C) only at exactly 30, (A)(ii) and (C) never,
and (A)(i) meets none of the others. The ten-year line is clean. -/
theorem overlap_only_on_the_anniversary (f : Facts) :
    (s54_a1Aii f && s54_a1B f) = f.married.exactly 20 ∧
    (s54_a1B f && s54_a1C f) = f.married.exactly 30 ∧
    (s54_a1Aii f && s54_a1C f) = false ∧
    (s54_a1Ai f && (s54_a1Aii f || s54_a1B f || s54_a1C f)) = false := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> rw [Bool.eq_iff_iff] <;>
    simp [s54_a1Ai, s54_a1Aii, s54_a1B, s54_a1C, Span.lessThan, Span.atLeast,
      Span.notMoreThan, Span.exactly] <;> omega

/-- Because every band is a ceiling, the literal test of (a)(1) (offend no
band that applies) is the same as staying within the shortest one. This is
why `a1Ceiling` takes the shorter period; it does not show the legislature
meant a 20-year marriage to get five years rather than seven. -/
theorem shorter_ceiling_is_the_literal_reading (f : Facts) (order : Span) :
    s54_a1 f order = within order (a1Ceiling f) := by
  rw [Bool.eq_iff_iff]
  cases he : eligibleUnder1 f <;>
    simp [s54_a1, a1Ceiling, s54_a1Ai, s54_a1Aii, s54_a1B, s54_a1C, he, Span.lessThan,
      Span.atLeast, Span.notMoreThan] <;>
    (repeat' split) <;> simp_all [within, Span.notMoreThan] <;> omega

/-- The two readings part company only on the 20th and 30th anniversaries. -/
theorem readings_differ_only_on_the_anniversary (f : Facts) :
    a1Ceiling f ≠ a1CeilingLonger f ↔
      (f.married.exactly 20 = true ∨ f.married.exactly 30 = true) := by
  cases he : eligibleUnder1 f <;>
    simp [a1Ceiling, a1CeilingLonger, s54_a1Ai, s54_a1Aii, s54_a1B, s54_a1C, he,
      Span.lessThan, Span.atLeast, Span.notMoreThan, Span.exactly] <;>
    (repeat' split) <;> simp_all <;> omega

/-- From ten years on, a longer marriage never has a shorter ceiling, on
either reading. -/
theorem ceiling_monotone (f g : Facts) (h10 : 10 ≤ f.married.years)
    (h : f.married.le g.married = true) :
    (a1Ceiling f).getD 0 ≤ (a1Ceiling g).getD 0 ∧
    (a1CeilingLonger f).getD 0 ≤ (a1CeilingLonger g).getD 0 := by
  have hf : s54_a1Ai f = false := by simp [s54_a1Ai, Span.lessThan]; omega
  have hg : s54_a1Ai g = false := by
    simp [s54_a1Ai, Span.lessThan, Span.le] at h ⊢; omega
  simp [a1Ceiling, a1CeilingLonger, hf, hg, s54_a1Aii, s54_a1B, s54_a1C, Span.atLeast,
    Span.notMoreThan, Span.le] at h ⊢
  constructor <;> (repeat' split) <;> simp <;> omega

/-- **Where (a)(1) says nothing.** No band applies exactly when the marriage
lasted less than ten years and eligibility is not established under
§ 8.051(1): every other band needs ten years. -/
theorem a1_is_silent_iff (f : Facts) :
    a1Ceiling f = none ↔ (f.married.lessThan 10 = true ∧ eligibleUnder1 f = false) := by
  cases he : eligibleUnder1 f <;>
    simp [a1Ceiling, s54_a1Ai, s54_a1Aii, s54_a1B, s54_a1C, he, Span.lessThan, Span.atLeast,
      Span.notMoreThan] <;> (repeat' split) <;> simp_all <;> omega

/-! ### Eligibility and duration together -/

/-- That silence leaves no eligible spouse without a stated limit: either a
band of (a)(1) applies or (b) does. A spouse married under ten years with no
family violence ground can be eligible only under § 8.051(2)(A) or (C), and
those are the grounds (b) covers. This depends on taking (b)'s "for as long
as the spouse continues to satisfy the eligibility criteria" as the outer
bound for every such spouse (see `limit`): (b) says "may", and a fixed term
set for a short-marriage (2)(A) or (C) spouse has no (a)(1) ceiling. -/
theorem every_eligible_spouse_has_a_limit (f : Facts) (h : eligible f = true) :
    limit f ≠ .noneStated := by
  cases h1 : s51_1 f <;> cases h2 : s51_2A f <;> cases h3 : s51_2C f <;>
    simp_all [limit, a1Ceiling, eligible, eligibleUnder1, s54_b, s51_2B, s54_a1Ai,
      s54_a1Aii, s54_a1B, s54_a1C, Span.lessThan, Span.atLeast, Span.notMoreThan] <;>
    (repeat' split) <;> simp_all [Limit.ofCeiling] <;> omega

/-- A marriage under ten years, an eligible spouse, and neither ground of
(b): the ground is family violence and the limit is five years. -/
theorem short_marriage_fixed_term_is_five_years (f : Facts)
    (hs : f.married.lessThan 10 = true) (he : eligible f = true) (hb : s54_b f = false) :
    s51_1 f = true ∧ limit f = .years 5 := by
  cases h1 : s51_1 f <;> cases h2 : s51_2A f <;> cases h3 : s51_2C f <;>
    simp_all [limit, Limit.ofCeiling, a1Ceiling, eligible, eligibleUnder1, s54_b, s51_2B,
      s54_a1Ai, s54_a1Aii, s54_a1B, s54_a1C, Span.lessThan, Span.atLeast,
      Span.notMoreThan] <;> omega

/-! ### Amount: § 8.055(a) -/

/-- The literal test and the cap agree: an amount is allowed exactly when it
is no more than `cap`. Dropping the fraction of a cent in `cap` loses nothing. -/
theorem allowed_iff_within_cap (gross amount : Cents) :
    s55_a gross amount = true ↔ amount ≤ cap gross := by
  simp only [s55_a, cap, Bool.and_eq_true, decide_eq_true_eq]
  omega_cents

/-- The $5,000 figure is the one that binds from $25,000 a month of gross
income, and only from there. -/
theorem five_thousand_binds_from_25000 (gross : Cents) :
    cap gross = 5_000_00 ↔ 25_000_00 ≤ gross := by
  unfold cap
  omega_cents

/-- Below $25,000 a month the cap is the 20 percent figure, and under $5,000. -/
theorem twenty_percent_binds_below_25000 (gross : Cents) (h : gross < 25_000_00) :
    cap gross = gross / 5 ∧ cap gross < 5_000_00 := by
  unfold cap
  omega_cents

/-- More income never lowers the cap. -/
theorem cap_monotone (g g' : Cents) (h : g ≤ g') : cap g ≤ cap g' := by
  unfold cap
  omega_cents

/-! ### Worked cases -/

/-- Twelve years married, cannot earn enough. -/
def twelveYears : Facts := { married := { years := 12 }, lacksAbilityToEarn := true }

/-- Six years married, a family violence offense a year before the suit was filed. -/
def sixYearsViolence : Facts :=
  { married := { years := 6 }, violenceOffense := true,
    offenseTiming := .withinTwoYearsBeforeFiling }

-- Eligible under (2)(B); five years by (A)(ii).
example : eligible twelveYears = true ∧ limit twelveYears = .years 5 := by decide
-- The same after eight years: (2)(B) is not met and there is no other ground.
example : eligible { twelveYears with married := { years := 8 } } = false := by decide
-- The ten-year line of (2)(B), measured at the order: one day short, then on the day.
example : eligible { twelveYears with married := { years := 9, days := 364 } } = false
    ∧ eligible { twelveYears with married := { years := 10 } } = true
    ∧ limit { twelveYears with married := { years := 10 } } = .years 5 := by decide
-- The same with property enough for minimum reasonable needs: not eligible.
example : eligible { twelveYears with lacksSufficientProperty := false } = false := by decide
-- Five years by (A)(i).
example : eligible sixYearsViolence = true ∧ limit sixYearsViolence = .years 5 := by decide
-- The same offense more than two years before filing does not count under (1).
example : eligible { sixYearsViolence with offenseTiming := .otherTime } = false := by decide
-- Three years married, incapacitating disability: eligible, and (b) lifts the ceiling.
example : limit { married := { years := 3 }, incapacitatingDisability := true }
    = .whileEligible := by decide
-- Twenty years and a day: seven years on either reading.
example : a1Ceiling { married := { years := 20, days := 1 } } = some 7
    ∧ a1CeilingLonger { married := { years := 20, days := 1 } } = some 7 := by decide
-- Exactly twenty years: a six-year order breaks (A)(ii) though it is within (B).
example : s54_a1 { married := { years := 20 } } { years := 6 } = false := by decide
-- (a)(2): a disability lifts the shortest-reasonable-period duty; by default it applies.
example : s54_a2 { disability := true } = false ∧ s54_a2 {} = true := by decide
-- (b) takes its spouse out of (a)(2) too: the custodian of an adult disabled child, with no
-- impediment under (a)(2)(A)–(C). The twelve-year spouse above is not under (b): the duty applies.
example : shortestPeriodDuty { married := { years := 3 }, custodianOfDisabledChild := true } {} = false
    ∧ shortestPeriodDuty twelveYears {} = true
    ∧ shortestPeriodDuty twelveYears { disability := true } = false := by decide
-- $10,000 a month gross: at most $2,000. $40,000 a month: at most $5,000.
example : cap 10_000_00 = 2_000_00 ∧ cap 40_000_00 = 5_000_00 := by decide
-- $4,000 wages and $3,000 VA disability compensation: gross income $4,000, cap $800.
example : cap (s55_a1 { wages := 4_000_00, excluded := 3_000_00 }) = 800_00 := by decide
-- Living only on excluded benefits: gross income is nothing, and so is the cap.
example : cap (s55_a1 { excluded := 6_000_00 }) = 0 := by decide
-- Rent $2,000 against $2,500 of expenses and mortgage adds nothing and takes nothing away.
example : s55_a1 { wages := 5_000_00, rent := 2_000_00, rentalExpensesAndMortgage := 2_500_00 }
    = 5_000_00 := by decide

namespace CaseLaw

/-- `Facts.married`, and through it `s51_2B`, `s54_a1Ai`–`s54_a1C`, `a1Ceiling`, `limit`. -/
def marriageMeasuredWhen : OpenQuestion where
  sections := [(.FA, "8.051"), (.FA, "8.054")]
  question := "Is the length of the marriage in § 8.051(2)(B) ('has been married ... for 10 years \
    or longer') and § 8.054(a)(1) ('were married to each other for ...') measured at the date of \
    the order, at filing, or at some other date?"
  assumed := "At the date of the order (`Facts.married`), since § 8.054(a)(1) counts from 'the date \
    of the order' and § 8.051(1)(A) names the filing date where it means it."

/-- `a1Ceiling`, `limit`; compare `a1CeilingLonger`, `bands_overlap_at_20_and_30`. -/
def overlappingBands : OpenQuestion where
  sections := [(.FA, "8.054")]
  question := "A marriage of exactly 20 years is 'not more than 20 years' under § 8.054(a)(1)(A)(ii) \
    and 'at least 20 years' under (a)(1)(B); exactly 30 years falls in both (B) and (C). Which \
    ceiling governs: five or seven years, seven or ten?"
  assumed := "The shorter (`a1Ceiling`), since each band is a prohibition and an order must offend \
    none; the longer reading is `a1CeilingLonger`."

/-- `limit`, `shortestPeriodDuty`, `every_eligible_spouse_has_a_limit`. -/
def subsectionBOuterBound : OpenQuestion where
  sections := [(.FA, "8.054"), (.FA, "8.051")]
  question := "For a spouse to whom § 8.051(2)(A) or (C) applies, does § 8.054(b) ('for as long as \
    the spouse continues to satisfy the eligibility criteria') displace the ceilings of (a)(1) \
    entirely, so that it is the only outer bound, including for a marriage under ten years where \
    (a)(1) states no ceiling? And does it displace the shortest-reasonable-period duty of (a)(2), \
    even where the court sets a fixed term?"
  assumed := "Yes to both: `limit` gives `.whileEligible` for every such spouse and ignores (a)(1), \
    and `shortestPeriodDuty` is false for every such spouse."

/-- `cap`, `s55_a`. -/
def whoseIncome : OpenQuestion where
  sections := [(.FA, "8.055"), (.FA, "8.001")]
  question := "In § 8.055(a)(2), '20 percent of the spouse's average monthly gross income': is 'the \
    spouse' the obligor or the spouse receiving maintenance?"
  assumed := "The obligor (`cap`), the only antecedent in the sentence ('an obligor'), consistent \
    with § 8.001(1) ('from the future income of one spouse')."

/-- `Income.excluded`, `s55_a1`. -/
def exclusionControlsCatchAll : OpenQuestion where
  sections := [(.FA, "8.055")]
  question := "Where an item is named in an exclusion of § 8.055(a-1)(2) (e.g. (G) 'social security \
    benefits') and also fits a word of the (a-1)(1)(E) inclusion (e.g. 'retirement benefits'), is \
    it gross income?"
  assumed := "No: the specific exclusion controls (`Income.excluded`, `s55_a1`)."

/-- `s55_a1_1D`, `s55_a1`. -/
def rentalLoss : OpenQuestion where
  sections := [(.FA, "8.055")]
  question := "When operating expenses and mortgage payments exceed rent, does the negative 'net \
    rental income' of § 8.055(a-1)(1)(D) reduce the obligor's other gross income?"
  assumed := "No: net rental income is floored at zero (`s55_a1_1D`)."

/-- `Span`, `Span.notMoreThan`, `Span.lessThan`, `Span.atLeast`, and every duration test. -/
def countingYears : OpenQuestion where
  sections := [(.FA, "8.051"), (.FA, "8.054")]
  question := "How are the years of §§ 8.051(2)(B) and 8.054(a)(1) counted, and does 'not more than \
    n years' include a span ending on the nth anniversary?"
  assumed := "By anniversaries (whole years plus days past the last one), and 'not more than n \
    years' includes the nth anniversary itself but no day after it (`Span.notMoreThan`)."

theorem overlappingBands_settled : Settled overlappingBands := sorry
theorem subsectionBOuterBound_settled : Settled subsectionBOuterBound := sorry

def exclusionControlsCatchAll_statute : StatuteAnswer exclusionControlsCatchAll where
  citation := "Tex. Fam. Code § 8.055(a-1)(2)(G)"
  code := .FA
  sect := "8.055"
  words := "does not include: ... (G) supplemental security income (SSI), social security benefits, \
    and disability benefits"
  holding := "No, it is not gross income. § 8.055(a-1)(2) says gross income 'does not include' the \
    listed items, so a listed item such as social security benefits comes out even if it could \
    also be called a retirement benefit or other income under (1)(E). This does not decide \
    whether a particular payment is one of the listed items."
  changed := false

theorem rentalLoss_settled : Settled rentalLoss := sorry
theorem countingYears_settled : Settled countingYears := sorry

def whoseIncome_ruling : Ruling whoseIncome where
  citation := "Wallace v. Wallace, No. 04-22-00419-CV, slip op. at 4–6 (Tex. App.—San Antonio \
    Feb. 28, 2024)"
  opinion := 9947688
  court := .appeals
  words := "Relevant here, one such limit prohibits a court from ordering spousal maintenance that \
    exceeds the lesser of either $5,000 or twenty percent of the obligor’s average monthly gross \
    income. ... Based on this testimony alone, the trial court could have assessed spousal \
    maintenance at $429.20 per month without exceeding section 8.055’s twenty percent limit."
  holding := "The obligor. The 20 percent limit of § 8.055(a)(2) is computed on the average monthly \
    gross income of the spouse ordered to pay: the court tested the award against 20 percent of the \
    paying former husband's gross income and upheld it on that basis. The Dallas court computed the \
    cap the same way in Tellez v. Tellez, 345 S.W.3d 689, 691–92 & n.2 (Tex. App.—Dallas \
    2011) (opinion 2539030); no Texas opinion on file computes it on the recipient's income."
  changed := false
  currency := "§ 8.055 was last amended by H.B. 901 (eff. Sept. 1, 2011), and § 8.001 by ch. 807 \
    (eff. Sept. 1, 2001); the 2024 opinion applies the current text, which it quotes, so the answer still applies."

/-- Hutcherson: married 29 years when the divorce was tried and 30 when the
decree was signed; the ten-year band applied. -/
def marriageMeasuredWhen_ruling : Ruling marriageMeasuredWhen where
  citation := "Hutcherson v. Hutcherson, No. 03-24-00297-CV, slip op. at 34–37 (Tex. \
    App.—Austin Mar. 19, 2026)"
  opinion := 11280666
  court := .appeals
  words := "Spouses are still married during a divorce trial; a divorce does not become final \
    until the trial court renders judgment. ... At the time the trial court rendered its \
    judgment in this case, Hank and Tina had been married for thirty years, and she was \
    therefore eligible for ... maintenance remaining in effect for up to ten years after the \
    date of the order."
  holding := "The length of the marriage under § 8.054(a)(1) is measured when the court \
    renders judgment on the divorce and orders maintenance, not at the trial. For \
    eligibility under § 8.051(2), Hipolito v. Hipolito, 200 S.W.3d 805, 806–07 (Tex. \
    App.—Dallas 2006, pet. denied) (opinion 1381808), already refused to measure it at the \
    filing of the petition or at separation."
  changed := false
  currency := "§ 8.054 was last amended by H.B. 2070 (eff. June 9, 2023), before the decree \
    and the opinion. § 8.051 was last amended by H.B. 389 (eff. Sept. 1, 2013). Hipolito \
    read the older wording of § 8.051(2), \"the duration of the marriage was 10 years or \
    longer\"; the present \"has been married ... for 10 years or longer\" asks the same thing."

end CaseLaw

end TxLaw.Rules.FA.SpousalMaintenance
