import TxLaw.Rules.Core

/-!
# Family Code § 85.025: how long a protective order lasts, when it is extended, and when it may be reviewed

Written from the official text as downloaded (current through 2025), in three passes:

1. **Types** – calendar dates, the order, the respondent's confinement.
2. **The text, clause by clause** – one definition per subdivision, named
   after it (`a`, `a1`, `a_1`, `a2`, `c`, `b1` …).
3. **Statements and proofs** – what follows from the text as written.

Time: every period in § 85.025 is an "anniversary" of a date, which is, in
the ordinary sense of the word, the same month and day n years on
(`plusYears`). **A choice:** the anniversary of February 29 in a year without
one is February 28, as Gov't Code § 311.014(c) ends a period of months "on the
last day of that month"; § 85.025 does not say. Gov't Code
§ 311.005(12) ("'Year' means 12 consecutive months"), which applies to the
Family Code under § 311.002(1), makes the "five years" of (c) sixty months, so
a sentence is counted in whole months.

What follows from the text, proved below:

* With no (a-1) finding and none of (a-2)–(a-4), the date the order would
  expire before (c) is never past the second anniversary of issuance
  (`plain_order_two_year_cap`); (c) can still extend such an order beyond it
  (`c_extends_past_the_cap`). An (a-1) finding lets a stated longer period
  stand (`a1_lifts_the_cap`).
* (c) applies exactly when the order would expire between the start of
  confinement and the first anniversary of release (`c_window`), and its
  first trigger does work the second does not (`first_trigger_needed`).
* An extension under (c) never shortens an order (`extension_never_shortens`).
* The five-year line in (c) falls exactly at 60 months
  (`five_year_boundary`), and a longer sentence gives the shorter tail after
  release (`longer_sentence_earlier_expiry`).
* A second review motion under (b-1) can never be filed before the second
  anniversary of the order (`second_review_not_before_second_anniversary`).

Things the text leaves open (each choice is also recorded in `CaseLaw`):

* Several of (a-1)–(a-4) can name different dates (`case_linked_two_answers`).
  **A choice:** the latest governs.
* (a) yields "Except as otherwise provided". **A choice:** an (a-1)–(a-4)
  date displaces (a)'s even if earlier (`a3_can_end_before_rendition`).
* A stated period over two years without an (a-1) finding. **A choice:** it
  runs two years (`a`).
* (a-2) names no date if the divorce ends without a decree
  (`a2_dismissed_two_readings`). **A choice:** (a-2) then provides nothing.
* (c) names no date for a person confined without a sentence
  (`unsentenced_gets_no_date`).
* (c)'s second trigger. **A choice:** bounded below by release, as "the
  subject of a protective order" that "would expire" implies
  (`c_literal_reading_differs`).
* (b-1)'s "period that exceeds two years". **A choice:** rendition to the
  supplied expiry (`b1`).
* (b-1)'s order "issued under" (a-1)–(a-4). **A choice:** one of those
  subsections must have supplied the order's period; an (a-1) finding with no
  stated period over two years, or an (a-2) suit dismissed without a decree,
  is not enough (`b1`, `a_period_order_one_review`).

Not modelled: what counts as family violence, serious bodily injury, a
felony, or a Title 5 offense; the hearing and evidence rule of (b-2), and
whether § 87.002 limits the date a court sets under (b-2); the DPS duty in
(d); the duration rules of Code of Criminal Procedure art. 7B.007 for orders
under Chapter 7B, Subchapter A (only (b-3) is modelled); sentences stated in
days; Gov't Code § 311.014(b) (weekends and holidays). This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.FA.ProtectiveOrderDuration

/-! ## 1. Types -/

/-- A previous protective order against the respondent. (a-1)(3) -/
structure PriorOrder where
  /-- (A): rendered "to protect the person on whose behalf the current
  protective order is sought". -/
  protectedSamePerson : Bool := true
  /-- (B): rendered "after a finding by the court that the subject of the
  protective order has committed family violence". -/
  afterFamilyViolenceFinding : Bool := true
  deriving DecidableEq, Repr

/-- The charges (a-4) names. -/
inductive Charge where
  /-- "a criminal offense involving family violence under Title 5, Penal Code" -/
  | title5FamilyViolence
  /-- "an offense under Section 25.11, Penal Code" -/
  | section2511
  deriving DecidableEq, Repr

/-- The protective order and the facts § 85.025(a)–(a-4) and (b)–(b-3) ask about. -/
structure Order where
  /-- "the date on which the order was rendered". (b) -/
  rendered : Day
  /-- "the date the order was issued"; the same as `rendered` unless stated. (a)(2) -/
  issued : Day := rendered
  /-- The end of "the period stated in the order"; `none` if no period is stated. (a)(1)–(2) -/
  statedUntil : Option Day := none
  /-- Finding that the respondent committed a felony offense involving family
  violence against the applicant or a family or household member. (a-1)(1) -/
  felonyFamilyViolence : Bool := false
  /-- Finding that the respondent caused serious bodily injury. (a-1)(2) -/
  seriousBodilyInjury : Bool := false
  /-- Previous protective orders of which the respondent "was the subject".
  (a-1)(3) counts those that meet both (A) and (B). -/
  priorOrders : List PriorOrder := []
  /-- The respondent is a party to a suit for dissolution of marriage in which
  the applicant or a family or household member is the other party. (a-2) -/
  dissolutionSuit : Bool := false
  /-- The date the final decree of dissolution is approved and signed; `none`
  if none has been signed. (a-2) -/
  decreeSigned : Option Day := none
  /-- The dissolution suit has ended (dismissed, nonsuited) without any final
  decree of dissolution, so none will ever be signed. (a-2) -/
  dissolutionDismissed : Bool := false
  /-- The respondent is a party to a suit affecting the parent-child
  relationship to which the applicant or a family or household member is also
  a party. (a-3) -/
  sapcr : Bool := false
  /-- The date the final order in that suit is rendered; `none` if not yet. (a-3) -/
  sapcrFinalOrder : Option Day := none
  /-- What the respondent "is charged with", if it is a charge (a-4) names. -/
  criminalCharge : Option Charge := none
  /-- The date of final disposition of the criminal case; `none` if not yet. (a-4) -/
  criminalDisposition : Option Day := none
  /-- The order was issued under Code of Criminal Procedure Chapter 7B,
  Subchapter A. (b-3) -/
  ccp7BSubchapterA : Bool := false
  deriving DecidableEq, Repr

/-- The respondent's confinement or imprisonment. (c) -/
structure Confinement where
  /-- First day of confinement or imprisonment. (c) -/
  start : Day
  /-- "the date the person is released from confinement or imprisonment". (c) -/
  release : Day
  /-- Length of the sentence in whole months; `none` if the person is confined
  without a sentence (for example, awaiting trial). (c)(1)–(2) -/
  sentenceMonths : Option Nat
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- (a)(1)–(2): effective "for the period stated in the order, not to exceed
two years", or, if none is stated, "until the second anniversary of the date
the order was issued". **A choice:** a stated period longer than two years
(without an (a-1) basis) is cut back to two years, not treated as void. -/
def a (o : Order) : Day :=
  match o.statedUntil with
  | some s => s.earlier (plusYears o.issued 2)
  | none => plusYears o.issued 2

/-- (a-1)(1)–(3): the court finds the respondent "committed an act
constituting a felony offense involving family violence", "caused serious
bodily injury", or "was the subject of two or more previous protective orders"
meeting (A) and (B). § 85.001(d) requires the finding to be in the order. -/
def a1 (o : Order) : Bool :=
  o.felonyFamilyViolence || o.seriousBodilyInjury
    || 2 ≤ o.priorOrders.countP fun p => p.protectedSamePerson && p.afterFamilyViolenceFinding

/-- (a-1)(3) needs two previous orders that each meet (A) and (B): one such
order is not enough, and neither are two when one protected someone else. -/
example (r : Day) : a1 { rendered := r, priorOrders := [{}, {}] } = true ∧
    a1 { rendered := r, priorOrders := [{}] } = false ∧
    a1 { rendered := r, priorOrders := [{}, { protectedSamePerson := false }] } = false := by
  simp [a1]

/-- (a-1): with such a finding the order may be "effective for a period that
exceeds two years"; the stated date, if it is past the second anniversary of
issuance. -/
def a_1 (o : Order) : Option Day :=
  match o.statedUntil with
  | some s => if a1 o && decide (plusYears o.issued 2 < s) then some s else none
  | none => none

/-- (a-2): "until the second anniversary of the date on which the final decree
of dissolution of the marriage is approved and signed". `none` while no decree
is signed: the date is not yet fixed. -/
def a2 (o : Order) : Option Day := o.decreeSigned.map (plusYears · 2)

/-- Whether (a-2) supplies a date. **A choice:** a suit that ended with no
decree of dissolution has no "final decree", so (a-2) provides nothing and
(a) or the other subsections govern (see `a2_dismissed_two_readings`). -/
def a2Applies (o : Order) : Bool :=
  o.dissolutionSuit && !(o.dissolutionDismissed && o.decreeSigned.isNone)

/-- (a-3): "until the second anniversary of the date on which the final order
in the suit is rendered". -/
def a3 (o : Order) : Option Day := o.sapcrFinalOrder.map (plusYears · 2)

/-- (a-4): "until the second anniversary of the date of the final disposition
of the criminal case". -/
def a4 (o : Order) : Option Day := o.criminalDisposition.map (plusYears · 2)

/-- The dates "otherwise provided by this section" by (a-1)–(a-4), given
whether (a-2) is taken to apply. -/
def exceptionsWith (o : Order) (a2on : Bool) : List (Option Day) :=
  (match a_1 o with | some d => [some d] | none => [])
    ++ (if a2on then [a2 o] else []) ++ (if o.sapcr then [a3 o] else [])
    ++ (if o.criminalCharge.isSome then [a4 o] else [])

/-- The dates (a-1)–(a-4) supply for this order. -/
def exceptions (o : Order) : List (Option Day) := exceptionsWith o (a2Applies o)

/-- One step of taking the latest date; an unknown date makes the result unknown. -/
def laterOpt : Option Day → Option Day → Option Day
  | some a, some b => some (a.later b)
  | _, _ => none

/-- (a) governs only if nothing else applies; otherwise the latest of the rest. -/
def expiryOf (o : Order) : List (Option Day) → Option Day
  | [] => some (a o)
  | x :: xs => xs.foldl laterOpt x

/-- When the order "would expire under Subsection (a), (a-1), (a-2), (a-3), or
(a-4)"; `none` while a case-linked date is not yet fixed. **A choice:** (a)
applies "Except as otherwise provided by this section", so any (a-1)–(a-4)
date displaces it (`a3_can_end_before_rendition`); and when several apply the
latest governs (`case_linked_two_answers`). -/
def expiryA (o : Order) : Option Day := expiryOf o (exceptions o)

/-- The rejected alternative: (a)'s date kept as a floor under (a-1)–(a-4). -/
def expiryAFloor (o : Order) : Option Day := (exceptions o).foldl laterOpt (some (a o))

/-- The rejected alternative for a dismissed divorce: (a-2) still applies and,
with no decree, names no date. -/
def expiryANoEnd (o : Order) : Option Day := expiryOf o (exceptionsWith o o.dissolutionSuit)

/-- (c), first trigger: "confined or imprisoned on the date the protective
order would expire" (the release day itself is not a day of confinement). -/
def confinedOn (k : Confinement) (d : Day) : Bool := k.start ≤ d && d < k.release

/-- (c), second trigger: the order "would expire not later than the first
anniversary of the date the person is released". **A choice:** the order must
still be running at release (`release ≤ e`). (c) speaks of "a person who is
the subject of a protective order" and an order that "would expire", which
supplies a lower bound the words "not later than" alone do not
(`c_literal_reading_differs`). -/
def cLate (k : Confinement) (e : Day) : Bool := k.release ≤ e && e ≤ plusYears k.release 1

/-- The rejected literal reading of the second trigger: no lower bound. -/
def cLateLiteral (k : Confinement) (e : Day) : Bool := e ≤ plusYears k.release 1

/-- (c): either trigger. -/
def cApplies (k : Confinement) (e : Day) : Bool := confinedOn k e || cLate k e

/-- (c)(1): "the first anniversary of the date the person is released ..., if
the person was sentenced ... for more than five years" (60 months). -/
def c1 (k : Confinement) : Bool := match k.sentenceMonths with
  | some m => 60 < m
  | none => false

/-- (c)(2): "the second anniversary ..., if the person was sentenced ... for
five years or less". -/
def c2 (k : Confinement) : Bool := match k.sentenceMonths with
  | some m => m ≤ 60
  | none => false

/-- (c): the expiry date `e` under (a)–(a-4), extended if (c) applies.
`none` where (c) applies but neither (c)(1) nor (c)(2) names a date. -/
def c (k : Confinement) (e : Day) : Option Day :=
  if cApplies k e then
    if c1 k then some (plusYears k.release 1)
    else if c2 k then some (plusYears k.release 2)
    else none
  else some e

/-- The expiry date under § 85.025(a)–(a-4) and (c); `none` if the text fixes
no date yet. -/
def expires (o : Order) (k : Option Confinement) : Option Day :=
  match expiryA o, k with
  | some e, some k => c k e
  | e, none => e
  | none, some _ => none

/-- (b), with (b-3): the respondent "may file a motion not earlier than the
first anniversary of the date on which the order was rendered"; (b) "does not
apply" to an order under Code of Criminal Procedure Chapter 7B, Subchapter A. -/
def b (o : Order) (filed : Day) : Bool :=
  !o.ccp7BSubchapterA && decide (plusYears o.rendered 1 ≤ filed)

/-- (b-1): after a motion under (b), the respondent to an order "issued under
Subsection (a-1), (a-2), (a-3), or (a-4) that is effective for a period that
exceeds two years may file not more than one subsequent motion", "not ...
earlier than the first anniversary of the date on which the court rendered an
order on the previous motion". An order under (b-3) has no motion under (b),
so none "following" it either. **A choice:** an order is "issued under"
(a-1)–(a-4) only if one of them supplied its period (`exceptions` is not
empty; otherwise the period is (a)'s). So an (a-1) finding with no stated
period over two years does not count, nor does an (a-2) suit that ended without
a decree, even if (c) later carries the order past two years.
**A choice:** the period is measured from
`rendered` (not `issued`) to `expiry`, which the caller supplies; whether a
(c) extension counts toward it is left to the caller (pass `expiryA` for the
period the order was "issued under" (a-1)–(a-4), `expires` to count (c)). -/
def b1 (o : Order) (expiry : Day) (firstMotionFiled : Bool) (subsequentFiled : Nat)
    (previousRuling filed : Day) : Bool :=
  firstMotionFiled && !o.ccp7BSubchapterA
    && !(exceptions o).isEmpty
    && decide (plusYears o.rendered 2 < expiry)
    && subsequentFiled == 0
    && decide (plusYears previousRuling 1 ≤ filed)

/-- (b-2): unless the court finds "no continuing need", the order "remains in
effect until the date the order expires under this section"; if it so finds,
"the protective order expires on a date set by the court". The court's date is taken as
given; whether § 87.002 bounds it is not modelled. -/
def b2 (expiry : Day) (noContinuingNeed : Bool) (courtSet : Day) : Day :=
  if noContinuingNeed then courtSet else expiry

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.FA, "85.025"), (.FA, "85.001"), (.FA, "87.002"), (.CR, "7B.007"), (.CR, "7B.008"),
   (.PE, "25.11"), (.GV, "311.002"), (.GV, "311.005")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- **With no (a-1) finding and none of (a-2)–(a-4), the order would not
expire later than two years from issuance**, whatever period it states. This is
the date before (c), which can extend it (`c_extends_past_the_cap`). -/
theorem plain_order_two_year_cap (o : Order) (h : a1 o = false) (hd : o.dissolutionSuit = false)
    (hs : o.sapcr = false) (hc : o.criminalCharge = none) :
    ∃ d, expiryA o = some d ∧ d ≤ plusYears o.issued 2 := by
  refine ⟨a o, ?_, ?_⟩
  · cases hst : o.statedUntil <;>
      simp [expiryA, expiryOf, exceptions, exceptionsWith, a_1, a2Applies, h, hd, hs, hc, hst]
  · unfold a
    split
    · exact Day.earlier_le _ _
    · exact Nat.le_refl _

/-- (c) extends an order under (a) past the second anniversary: with no
findings, a respondent in prison on the date it would expire in April 2028 and
released in June 2029 is under it until June 2031. -/
theorem c_extends_past_the_cap :
    let o : Order := { rendered := date 2026 4 15 }
    expiryA o = some (date 2028 4 15)
      ∧ expires o (some ⟨date 2026 9 1, date 2029 6 1, some 36⟩) = some (date 2031 6 1)
      ∧ plusYears o.issued 2 < date 2031 6 1 := by
  decide

/-- An (a-1) finding is what lets a stated five-year period stand. Without it
the same order would expire at the second anniversary. -/
theorem a1_lifts_the_cap :
    let o : Order := { rendered := date 2026 3 1, statedUntil := some (date 2031 3 1) }
    expiryA o = some (date 2028 3 1) ∧ expiryA { o with seriousBodilyInjury := true } = some (date 2031 3 1) := by
  decide

/-- **(a-1)–(a-4) can give one order different dates.** A respondent in a
divorce (decree signed 2027) who is charged with assault on the applicant
(case disposed of in 2029) falls under both (a-2) and (a-4), which say the
order is effective until 2029 and until 2031. The adopted reading takes 2031. -/
theorem case_linked_two_answers :
    ∃ o : Order, o.dissolutionSuit = true ∧ o.criminalCharge = some .title5FamilyViolence
      ∧ a2 o = some (date 2029 5 1) ∧ a4 o = some (date 2031 9 1) ∧ expiryA o = some (date 2031 9 1) :=
  ⟨{ rendered := date 2026 1 1, dissolutionSuit := true, decreeSigned := some (date 2027 5 1),
     criminalCharge := some .title5FamilyViolence, criminalDisposition := some (date 2029 9 1) }, by decide⟩

/-- **Whether (a) yields to (a-3) matters.** A respondent who is a party to a
SAPCR whose final order was rendered in 2020 is put under a protective order
in 2026. (a-3) names 2022, before the order was rendered; (a) names 2028.
Read with "Except as otherwise provided by this section" (`expiryA`), the
(a-3) date governs; with (a) as a floor (`expiryAFloor`), 2028 does. -/
theorem a3_can_end_before_rendition :
    let o : Order := { rendered := date 2026 1 1, sapcr := true, sapcrFinalOrder := some (date 2020 6 1) }
    expiryA o = some (date 2022 6 1) ∧ date 2022 6 1 < o.rendered
      ∧ expiryAFloor o = some (date 2028 1 1) := by
  decide

/-- **A divorce suit dismissed without a decree: two readings.** (a-2) names
the second anniversary of a decree that will never be signed. If (a-2) then
provides nothing, (a) governs and the order ends at the second anniversary of
issuance (`expiryA`); if (a-2) still applies, no date is ever fixed
(`expiryANoEnd`). While the suit is pending, both give no date yet. -/
theorem a2_dismissed_two_readings :
    let o : Order := { rendered := date 2026 1 1, dissolutionSuit := true, dissolutionDismissed := true }
    expiryA o = some (date 2028 1 1) ∧ expiryANoEnd o = none
      ∧ expiryA { o with dissolutionDismissed := false } = none := by
  decide

/-- Whenever (c) applies, the order would expire no later than the first
anniversary of release. -/
theorem cApplies_le (k : Confinement) (e : Day) (h : cApplies k e = true) :
    e ≤ plusYears k.release 1 := by
  simp only [cApplies, confinedOn, cLate, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at h
  rcases h with ⟨_, h⟩ | ⟨_, h⟩
  · exact Nat.le_trans (Nat.le_of_lt h) (le_plusYears k.release 1)
  · exact h

/-- **(c) applies exactly when the order would expire between the first day
of confinement and the first anniversary of release.** The two triggers
together cover that window, given that confinement starts no later than
release (a fact the structure does not enforce, so it is a hypothesis). -/
theorem c_window (k : Confinement) (hk : k.start ≤ k.release) (e : Day) :
    cApplies k e = (decide (k.start ≤ e) && decide (e ≤ plusYears k.release 1)) := by
  rw [Bool.eq_iff_iff]
  have h1 := le_plusYears k.release 1
  simp only [cApplies, confinedOn, cLate, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq,
    Day.le_def, Day.lt_def] at hk h1 ⊢
  constructor <;> intro h <;> omega

/-- **The first trigger of (c) does work.** A person confined on the day the
order would expire, and released more than a year later, is reached only by
"confined or imprisoned on the date the protective order would expire". -/
theorem first_trigger_needed :
    let k : Confinement := ⟨date 2027 1 1, date 2030 1 1, some 36⟩
    let e : Day := date 2028 1 1
    confinedOn k e = true ∧ cLate k e = false ∧ c k e = some (date 2032 1 1) := by
  decide

/-- **Why the lower bound matters.** An order that expired in 2027, against a
person first confined in 2030 and released in 2031, "would expire not later
than the first anniversary" of release if those words are read alone, and
would be revived to 2033. Under the adopted reading (the person must be "the
subject of a protective order" that "would expire"), (c) does not reach it. -/
theorem c_literal_reading_differs :
    let k : Confinement := ⟨date 2030 1 1, date 2031 1 1, some 12⟩
    let e : Day := date 2027 1 1
    cLateLiteral k e = true ∧ cApplies k e = false ∧ c k e = some e := by
  decide

/-- **An extension under (c) never shortens an order.** Whenever (c) names a
date, it is on or after the date the order would otherwise expire. -/
theorem extension_never_shortens (k : Confinement) (e e' : Day) (h : c k e = some e') :
    e ≤ e' := by
  unfold c at h
  split at h
  · rename_i hl
    have hl := cApplies_le k e hl
    split at h
    · cases h; exact hl
    · split at h
      · cases h; exact Nat.le_trans hl (plusYears_mono (by omega) (Nat.le_refl _))
      · cases h
  · cases h
    exact Nat.le_refl _

/-- **The five-year line falls exactly at 60 months.** A sentence of exactly
five years gets two years after release under (c)(2); one month more gets one
year under (c)(1). -/
theorem five_year_boundary (r s e : Day) (he : cApplies ⟨s, r, some 60⟩ e = true) :
    c ⟨s, r, some 60⟩ e = some (plusYears r 2) ∧ c ⟨s, r, some 61⟩ e = some (plusYears r 1) := by
  have h61 : cApplies ⟨s, r, some 61⟩ e = true := he
  simp [c, he, h61, c1, c2]

/-- The text as written: for the same release date, the longer sentence
(over five years) ends the order a year sooner than the shorter one. -/
theorem longer_sentence_earlier_expiry (r s e : Day) (m n : Nat) (hm : m ≤ 60) (hn : 60 < n)
    (he : cApplies ⟨s, r, some m⟩ e = true) :
    c ⟨s, r, some n⟩ e = some (plusYears r 1) ∧ c ⟨s, r, some m⟩ e = some (plusYears r 2) := by
  have h1 : cApplies ⟨s, r, some n⟩ e = true := he
  have hm' : ¬ 60 < m := by omega
  simp [c, h1, he, c1, c2, hn, hm, hm']

/-- **(c) is silent for a person confined without a sentence.** Held in jail
awaiting trial on the day the order would expire, the person meets (c)'s
trigger, but (c)(1) and (c)(2) each require a sentence, so no date is named. -/
theorem unsentenced_gets_no_date :
    ∃ (k : Confinement) (e : Day), cApplies k e = true ∧ c k e = none :=
  ⟨⟨date 2027 1 1, date 2027 6 1, none⟩, date 2027 3 1, by decide⟩

/-- The first anniversary of a first anniversary is the second anniversary.
(Not so for every pair of periods: four years from February 29 by single years
ends on the 28th.) -/
theorem plusYears_one_one (x : Day) : plusYears (plusYears x 1) 1 = plusYears x 2 := by
  obtain ⟨v, n, -⟩ := Date.ofDay_spec x
  have hm := (Date.valid_iff _).mp v
  have py : ∀ (y : Day) (k), plusYears y k = ((Date.ofDay y).plusYears k).toDay := fun y k => by
    obtain ⟨v, -, -⟩ := Date.ofDay_spec y
    have m := (Date.valid_iff _).mp v
    rw [plusYears, plusMonths_eq, Date.plusYears_eq_plusMonths k ⟨m.1, m.2.1⟩]
  have v1 : ((Date.ofDay x).plusYears 1).valid = true := by
    rw [Date.plusYears_eq_plusMonths 1 ⟨hm.1, hm.2.1⟩]; exact Date.plusMonths_valid _ hm.2.2.1
  have n1 : ((Date.ofDay x).plusYears 1).numbered := by
    simp only [Date.numbered, Date.plusYears] at *; omega
  rw [py (plusYears x 1), py x 1, Date.ofDay_toDay v1 n1, py x 2]
  congr 1
  generalize Date.ofDay x = d at hm
  obtain ⟨y, m, d⟩ := d
  simp only [Date.plusYears, Nat.add_assoc, Nat.reduceAdd, Date.mk.injEq, true_and] at *
  by_cases h2 : m = 2
  · subst h2
    simp only [daysInMonth, isLeapYear, beq_self_eq_true, ite_true, Bool.and_eq_true, Bool.or_eq_true,
      beq_iff_eq, bne_iff_ne] at *
    split at hm <;> split <;> split <;> omega
  · have : ∀ y, daysInMonth y m = daysInMonth 0 m := fun y => by simp [daysInMonth, h2]
    rw [this (y + 1), this (y + 2)]; omega

/-- **A second review motion is never possible before the second
anniversary.** The first under (b) waits a year from rendition, the ruling on
it comes no earlier, and (b-1) waits a year from the ruling. -/
theorem second_review_not_before_second_anniversary (o : Order) (expiry first ruling filed : Day)
    (n : Nat) (hfirst : b o first = true) (hruling : first ≤ ruling)
    (h : b1 o expiry true n ruling filed = true) : plusYears o.rendered 2 ≤ filed := by
  simp only [b, b1, Bool.and_eq_true, decide_eq_true_eq] at hfirst h
  rw [← plusYears_one_one]
  exact Nat.le_trans (plusYears_mono (Nat.le_refl 1) (Nat.le_trans hfirst.2 hruling)) h.2

/-- An order whose period none of (a-1)–(a-4) supplied never allows a (b-1)
motion, whatever its expiry: it was issued under (a). -/
theorem a_period_order_one_review (o : Order) (expiry ruling filed : Day) (n : Nat)
    (h : exceptions o = []) : b1 o expiry true n ruling filed = false := by
  simp [b1, h]

/-- An order with no (a-1) finding and none of (a-2)–(a-4) never allows a
(b-1) motion, whatever its expiry: (b-1) requires one of those bases. -/
theorem plain_order_one_review (o : Order) (expiry ruling filed : Day) (n : Nat)
    (ha : a1 o = false) (hd : o.dissolutionSuit = false) (hs : o.sapcr = false)
    (hc : o.criminalCharge = none) : b1 o expiry true n ruling filed = false := by
  apply a_period_order_one_review
  cases hst : o.statedUntil <;>
    simp [exceptions, exceptionsWith, a_1, a2Applies, ha, hd, hs, hc, hst]

/-- (b-3): an order under Code of Criminal Procedure Chapter 7B, Subchapter A
cannot be reviewed under (b), however late the motion. -/
theorem b3_no_review (o : Order) (filed : Day) (h : o.ccp7BSubchapterA = true) :
    b o filed = false := by
  simp [b, h]

/-! ### Worked cases -/

-- No period stated, no findings: expires on the second anniversary of issuance.
example : expires { rendered := date 2026 4 15 } none = some (date 2028 4 15) := by decide
-- The first review motion: not on 2027-04-14, yes on 2027-04-15.
example : b { rendered := date 2026 4 15 } (date 2027 4 14) = false := by decide
example : b { rendered := date 2026 4 15 } (date 2027 4 15) = true := by decide
-- In prison on a 3-year sentence on the expiry date, released 2029-06-01: (c)(2) runs to 2031.
example : expires { rendered := date 2026 4 15 } (some ⟨date 2026 9 1, date 2029 6 1, some 36⟩)
    = some (date 2031 6 1) := by decide
-- The same on a 10-year sentence: (c)(1) runs to one year after release.
example : expires { rendered := date 2026 4 15 } (some ⟨date 2026 9 1, date 2034 6 1, some 120⟩)
    = some (date 2035 6 1) := by decide
-- Released more than a year before the order would expire: no extension.
example : expires { rendered := date 2026 4 15 } (some ⟨date 2026 5 1, date 2027 1 1, some 6⟩)
    = some (date 2028 4 15) := by decide
-- Released in June 2027, order expiring April 2028 (within a year): (c)(2) runs to 2029.
example : expires { rendered := date 2026 4 15 } (some ⟨date 2026 5 1, date 2027 6 1, some 12⟩)
    = some (date 2029 6 1) := by decide
-- An (a-1) finding but a one-year stated period: issued under (a). (c) carries it to 2031,
-- and there is still no second review motion.
example :
    let o : Order := { rendered := date 2026 1 1, statedUntil := some (date 2027 1 1),
                       seriousBodilyInjury := true }
    expires o (some ⟨date 2026 6 1, date 2029 1 1, some 36⟩) = some (date 2031 1 1)
      ∧ b1 o (date 2031 1 1) true 0 (date 2027 2 1) (date 2028 2 1) = false := by decide
-- The same for a divorce dismissed without a decree: (a-2) provides nothing. With the
-- suit still pending, or a stated five years on an (a-1) finding, the motion is allowed.
example :
    let o : Order := { rendered := date 2026 1 1, dissolutionSuit := true,
                       dissolutionDismissed := true }
    b1 o (date 2031 1 1) true 0 (date 2027 2 1) (date 2028 2 1) = false
      ∧ b1 { o with dissolutionDismissed := false } (date 2031 1 1) true 0
          (date 2027 2 1) (date 2028 2 1) = true
      ∧ b1 { o with statedUntil := some (date 2031 1 1), seriousBodilyInjury := true }
          (date 2031 1 1) true 0 (date 2027 2 1) (date 2028 2 1) = true := by decide

/-! ### Questions for case law -/

namespace CaseLaw

/-- `a`: what a stated period over two years does without an (a-1) finding. -/
def statedOverTwoYearsWithoutFinding : OpenQuestion where
  sections := [(.FA, "85.025"), (.FA, "85.001")]
  question := "If an order states a period longer than two years but contains no finding \
    under § 85.025(a-1), is it effective for two years under (a)(1), or is the period void \
    or otherwise treated?"
  assumed := "It is effective for two years from issuance (`a`)."

/-- `expiryA`, `case_linked_two_answers`: which of (a-1)–(a-4) governs when several apply. -/
def whichCaseLinkedDateGoverns : OpenQuestion where
  sections := [(.FA, "85.025")]
  question := "When more than one of § 85.025(a-1), (a-2), (a-3) and (a-4) applies to one \
    order and they name different dates, which date governs?"
  assumed := "The latest of the dates that apply (`expiryA`, `expiryOf`)."

/-- `expiryA`, `a3_can_end_before_rendition`: whether (a) yields entirely to (a-1)–(a-4). -/
def doesAYield : OpenQuestion where
  sections := [(.FA, "85.025")]
  question := "Given 'Except as otherwise provided by this section' in § 85.025(a), does a \
    date under (a-1)–(a-4) displace (a)'s date even when (a)'s is later (for example an \
    (a-3) date fixed by a SAPCR final order rendered years before the protective order), or \
    does (a)'s date remain a floor?"
  assumed := "It displaces (a) entirely (`expiryA`), not a floor (`expiryAFloor`)."

/-- `a2Applies`, `a2_dismissed_two_readings`: (a-2) when no decree is ever signed. -/
def a2WithoutDecree : OpenQuestion where
  sections := [(.FA, "85.025")]
  question := "If the dissolution suit in § 85.025(a-2) ends without a final decree of \
    dissolution, does (a-2) still govern (so no expiry date is ever fixed), or does it \
    provide nothing, leaving (a) or the other subsections to govern?"
  assumed := "(a-2) provides nothing (`a2Applies`, `expiryA`), not no end (`expiryANoEnd`)."

/-- `cLate`, `cApplies`, `c`, `c_literal_reading_differs`: the lower bound of (c)'s second trigger. -/
def cSecondTriggerReach : OpenQuestion where
  sections := [(.FA, "85.025")]
  question := "§ 85.025(c) reaches 'a person who is the subject of a protective order' whose \
    order 'would expire not later than the first anniversary of the date the person is \
    released'. Must the order still be in effect at release, or does it reach an order that \
    ended before (or during) confinement?"
  assumed := "It must still be in effect at release (`cLate`); expiries during confinement \
    fall to the first trigger (`confinedOn`), and an order that ended before confinement is \
    not extended (not `cLateLiteral`)."

/-- `b1`: how (b-1)'s 'period that exceeds two years' is measured. -/
def b1PeriodMeasure : OpenQuestion where
  sections := [(.FA, "85.025")]
  question := "In § 85.025(b-1), is an order 'effective for a period that exceeds two years' \
    measured from rendition or from issuance, and does an extension under (c) count?"
  assumed := "From rendition to the expiry date supplied (`b1`); whether (c) counts is left \
    to the caller."

/-- `b1`, `a_period_order_one_review`: which orders are "issued under" (a-1)–(a-4). -/
def b1IssuedUnder : OpenQuestion where
  sections := [(.FA, "85.025")]
  question := "In § 85.025(b-1), is a protective order 'issued under Subsection (a-1), (a-2), \
    (a-3), or (a-4)' when it contains an (a-1) finding but states no period over two years, or \
    when the (a-2) dissolution suit ended without a decree, if (c) then extends it past two \
    years?"
  assumed := "No: one of (a-1)–(a-4) must have supplied the order's period (`b1`, `exceptions`)."

theorem statedOverTwoYearsWithoutFinding_settled : Settled statedOverTwoYearsWithoutFinding := sorry
theorem whichCaseLinkedDateGoverns_settled : Settled whichCaseLinkedDateGoverns := sorry
theorem doesAYield_settled : Settled doesAYield := sorry
theorem a2WithoutDecree_settled : Settled a2WithoutDecree := sorry
theorem cSecondTriggerReach_settled : Settled cSecondTriggerReach := sorry
theorem b1PeriodMeasure_settled : Settled b1PeriodMeasure := sorry
theorem b1IssuedUnder_settled : Settled b1IssuedUnder := sorry

end CaseLaw

end TxLaw.Rules.FA.ProtectiveOrderDuration
