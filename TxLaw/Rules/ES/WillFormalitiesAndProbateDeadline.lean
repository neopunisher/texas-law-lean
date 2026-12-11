import TxLaw.Rules.Core

/-!
# Estates Code §§ 251.001, 251.051, 251.052, 256.003: who may make a will, how it is executed, and the four-year limit on probate

Written from the official text as downloaded (current through 2025).

* § 251.001 – who has the "right and power to make a will": sound mind, and
  18 or older, or is or has been married, or in the armed forces, an auxiliary,
  or the United States Maritime Service.
* § 251.051 – "Except as otherwise provided by law", a will must be in writing,
  signed (by the testator, or by another in the testator's presence and under
  the testator's direction), and attested by two or more credible witnesses at
  least 14 years old who subscribe in their own handwriting in the testator's presence.
* § 251.052 – a will "written wholly in the testator's handwriting" need not be
  attested.
* § 251.053 – a written will executed in compliance with the law of the place
  of execution, domicile or residence "does not need to meet the requirements of
  Section 251.051". One flag here.
* § 256.003 – (a) no admission to probate after the fourth anniversary of death
  unless the applicant was not in default in failing to present the will on or
  before it; (b) no letters testamentary on a will admitted after that
  anniversary unless the application was filed on or before it; (c) a
  good-faith purchaser from the heirs after that anniversary keeps title against
  a later-offered will. With the foreign-will exceptions of §§ 501.001 and 501.006.

Dates are calendar dates. The Code Construction Act applies to this code
(§ 21.002(a)). So the "fourth anniversary" is 48 months on (Gov't Code
§ 311.005(12): a year is 12 months), ending on the same day of the month or the
last day of a shorter month (§ 311.014(c)); and the period for presenting or
filing "on or before the fourth anniversary" is extended past a Saturday or
Sunday (§ 311.014(b)), as `Probate.deadline` does.

**Stated as theorems rather than settled quietly.** The anniversary of a
February 29 death (`leap_day_readings_differ`, which can only matter for a death
on February 29, 2096 or a like century case: `leap_question_needs_century`); a
holographic will signed by another (`holographic_signed_by_other_readings_differ`);
whether filing an application without producing the will is presenting it
(`lost_will_readings_differ`). Each choice is marked "**A choice:**".

**Not modelled.** What "sound mind" or "credible" means; "the rules and
limitations prescribed by law" in § 251.001; the content of the foreign law in
§ 251.053; self-proving affidavits (§§ 251.104, 251.107) beyond checking that
§ 251.107(2)–(3) restates § 251.001; revocation; legal holidays under
§ 311.014(b) (only weekends extend a deadline here); who counts as an heir; what
"default" means; § 501.006(a)(1)–(2), which are one flag here; the court's order
under § 501.006(b); the separate four-year limit on applying for letters in
§ 301.002 and its exceptions. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.ES.WillFormalitiesAndProbateDeadline

/-! ## 1. Types -/

/-- A would-be testator, "at the time the will is made". § 251.001 -/
structure Testator where
  /-- "a person of sound mind" -/
  soundMind : Bool := true
  /-- Age in whole years. § 251.001(1) -/
  age : Nat
  /-- "is or has been married". § 251.001(2) -/
  isOrHasBeenMarried : Bool := false
  /-- A member of the armed forces of the United States, an auxiliary of them,
  or the United States Maritime Service. § 251.001(3) -/
  armedForces : Bool := false
  deriving DecidableEq, Repr

/-- How the body of the will is written (the signature is recorded separately
in `Signature`). § 251.051(1), § 251.052 -/
inductive Writing where
  /-- Not in writing at all. -/
  | none
  /-- In writing, but not wholly in the testator's handwriting (typed, a form, mixed). -/
  | other
  /-- The text is in the testator's handwriting (§ 251.052, "written wholly"). -/
  | whollyTestatorHand
  deriving DecidableEq, Repr

/-- Who signed. § 251.051(2) -/
inductive Signature where
  | none
  /-- (2)(A) "the testator in person" -/
  | testator
  /-- (2)(B) "another person on behalf of the testator", with whether it was
  (i) in the testator's presence and (ii) under the testator's direction. -/
  | other (inPresence underDirection : Bool)
  deriving DecidableEq, Repr

/-- One attesting witness. § 251.051(3) -/
structure Witness where
  /-- "credible" -/
  credible : Bool := true
  /-- "at least 14 years of age" -/
  age : Nat
  /-- "subscribe their names to the will in their own handwriting" -/
  ownHand : Bool := true
  /-- "in the testator's presence" -/
  inTestatorPresence : Bool := true
  deriving DecidableEq, Repr

/-- The instrument. §§ 251.051–251.053 -/
structure Will where
  writing : Writing
  signature : Signature
  /-- Everyone who subscribed as a witness. § 251.051(3) -/
  witnesses : List Witness := []
  /-- § 251.053(1) or (2): "executed in compliance with" the law of the place of
  execution, or of the testator's domicile or residence. -/
  compliesOtherLaw : Bool := false
  deriving DecidableEq, Repr

/-- A calendar date. Meaningful only when `valid`. -/
structure Date where
  year : Nat
  month : Nat
  day : Nat
  deriving DecidableEq, Repr

/-- Gregorian leap year. -/
def isLeap (y : Nat) : Bool := y % 4 == 0 && (y % 100 != 0 || y % 400 == 0)

def daysInMonth (y m : Nat) : Nat :=
  if m == 2 then (if isLeap y then 29 else 28)
  else if m == 4 || m == 6 || m == 9 || m == 11 then 30 else 31

def Date.valid (d : Date) : Bool :=
  1 ≤ d.month && d.month ≤ 12 && 1 ≤ d.day && d.day ≤ daysInMonth d.year d.month

/-- Sort key: for valid dates, `key` orders dates as the calendar does. -/
def Date.key (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- "on or before" -/
def Date.onOrBefore (a b : Date) : Bool := a.key ≤ b.key

/-- The facts § 256.003(a)–(b) and §§ 501.001, 501.006 ask about. The record
should have `filed` on or before `admitted`; this is not enforced, and the one
theorem that needs it (`admission_limb_adds_nothing`) takes it as a hypothesis. -/
structure Probate where
  /-- "the testator's death" -/
  death : Date
  /-- When "the application for probate was filed". (a), (b) -/
  filed : Date
  /-- When the will is admitted to probate. (a), (b) -/
  admitted : Date
  /-- § 256.054: whether the applicant can "produce the will in court". -/
  willProduced : Bool := true
  /-- (a): "shown by proof that the applicant ... was not in default" — the
  showing needed when the will was not presented in time. -/
  notInDefaultShown : Bool := false
  /-- § 501.001: the testator "was not domiciled in this state at the time of the testator's death". -/
  notDomiciled : Bool := false
  /-- § 501.001(1): "the will would affect any property in this state" -/
  affectsTexasProperty : Bool := false
  /-- § 501.001(2): the will "stands probated or otherwise established" elsewhere -/
  probatedElsewhere : Bool := false
  /-- § 501.006(a)(1) and (2): the executor qualified elsewhere and is not disqualified here. -/
  executorQualified : Bool := false
  /-- § 501.006(a)(3): the executor "continues to serve in that capacity" elsewhere. -/
  executorContinuesToServe : Bool := false
  deriving DecidableEq, Repr

/-- The facts § 256.003(c) asks about. -/
structure Purchase where
  /-- "the decedent's death" -/
  death : Date
  /-- When the property was purchased "from a decedent's heirs". -/
  purchased : Date
  /-- When the will is "subsequently offered for probate". -/
  willOffered : Date
  /-- "for value" -/
  forValue : Bool := true
  /-- "in good faith" -/
  goodFaith : Bool := true
  /-- "without knowledge of the existence of a will" -/
  withoutKnowledge : Bool := true
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 251.001(1): "is 18 years of age or older" -/
def s001_1 (t : Testator) : Bool := 18 ≤ t.age

/-- § 251.001(2): "is or has been married" -/
def s001_2 (t : Testator) : Bool := t.isOrHasBeenMarried

/-- § 251.001(3): armed forces, an auxiliary, or the Maritime Service -/
def s001_3 (t : Testator) : Bool := t.armedForces

/-- § 251.001: "a person of sound mind has the right and power to make a will
if, at the time the will is made," (1), (2) or (3). -/
def mayMakeWill (t : Testator) : Bool := t.soundMind && (s001_1 t || s001_2 t || s001_3 t)

/-- § 251.107(2)–(3), the content of a holographic self-proving affidavit: 18 or
older "or, if the testator was younger than 18 years of age", married or in the
armed forces; and "of sound mind". -/
def affidavit107 (t : Testator) : Bool :=
  t.soundMind && (18 ≤ t.age || (t.age < 18 && (t.isOrHasBeenMarried || t.armedForces)))

/-- § 251.051(1): "in writing" -/
def s051_1 (w : Will) : Bool := w.writing != .none

/-- § 251.051(2)(A): "the testator in person" -/
def s051_2A (w : Will) : Bool := w.signature == .testator

/-- § 251.051(2)(B): "another person on behalf of the testator: (i) in the
testator's presence; and (ii) under the testator's direction" -/
def s051_2B (w : Will) : Bool := w.signature == .other true true

/-- § 251.051(2): signed under (A) or (B). -/
def s051_2 (w : Will) : Bool := s051_2A w || s051_2B w

/-- One witness meets § 251.051(3): credible, "at least 14 years of age", and
subscribing "in their own handwriting in the testator's presence". -/
def qualifies (x : Witness) : Bool := x.credible && 14 ≤ x.age && x.ownHand && x.inTestatorPresence

/-- § 251.051(3): "attested by two or more credible witnesses who are at least
14 years of age ...". **A choice:** witnesses who do not qualify are ignored, so
two qualifying witnesses suffice whatever else signed; the text does not say an
extra, unqualified witness spoils the will. -/
def s051_3 (w : Will) : Bool := 2 ≤ (w.witnesses.filter qualifies).length

/-- § 251.052: "a will written wholly in the testator's handwriting is not
required to be attested by subscribing witnesses". **A choice:** the signature
is part of what must be "written wholly in the testator's handwriting", so a
handwritten will signed by another under § 251.051(2)(B) is not holographic.
The looser reading, which looks only at the body, is `s052Loose`; see
`holographic_signed_by_other_readings_differ`. -/
def s052 (w : Will) : Bool := w.writing == .whollyTestatorHand && w.signature == .testator

/-- The other reading of § 251.052: only the body need be in the testator's hand. -/
def s052Loose (w : Will) : Bool := w.writing == .whollyTestatorHand

/-- § 251.053: "A written will does not need to meet the requirements of
Section 251.051 if" it complies with the law of the place of execution,
domicile or residence. It must still be "written". -/
def s053 (w : Will) : Bool := s051_1 w && w.compliesOtherLaw

/-- §§ 251.051–251.053 together: (1) and (2) of § 251.051, and (3) unless
§ 251.052 applies; or § 251.053 instead of all of § 251.051. § 251.052 is
"Notwithstanding Section 251.051" and lifts only attestation. Other law
reached by "Except as otherwise provided by law" is not modelled. -/
def formallyValid (w : Will) : Bool :=
  (s051_1 w && s051_2 w && (s051_3 w || s052 w)) || s053 w

/-- A will made by a person who may make one, executed as §§ 251.051–251.053 require. -/
def validlyMade (t : Testator) (w : Will) : Bool := mayMakeWill t && formallyValid w

/-! ### Counting four years -/

/-- Gov't Code § 311.014(c): counting `n` months from a day "ends on the same
numerical day in the concluding month ... unless there are not that many days
in the concluding month, in which case the period ends on the last day of that month." -/
def addMonths (d : Date) (n : Nat) : Date :=
  let t := d.month - 1 + n
  let y := d.year + t / 12
  let m := t % 12 + 1
  { year := y, month := m, day := min d.day (daysInMonth y m) }

/-- The same date `k` years later, last day of the month if it has too few days. -/
def addYears (d : Date) (k : Nat) : Date :=
  { year := d.year + k, month := d.month, day := min d.day (daysInMonth (d.year + k) d.month) }

/-- § 256.003: "the fourth anniversary of the testator's death". **A choice:**
four years are 48 months (§ 311.005(12): "'Year' means 12 consecutive months")
counted under § 311.014(c), so a February 29 death whose fourth anniversary
falls in a common year has its anniversary on February 28. See `leap_day_readings_differ`. -/
def fourthAnniversary (death : Date) : Date := addMonths death 48

/-- The other reading of a missing anniversary: it rolls over to the 1st of the next month. -/
def fourthAnniversaryRollover (death : Date) : Date :=
  if death.day ≤ daysInMonth (death.year + 4) death.month then
    { death with year := death.year + 4 }
  else { year := death.year + 4, month := death.month + 1, day := 1 }

/-- Day of the week, 0 = Sunday (Sakamoto's method, Gregorian calendar). -/
def weekday (d : Date) : Nat :=
  let y := if d.month < 3 then d.year - 1 else d.year
  let t := [0, 3, 2, 5, 0, 3, 5, 1, 4, 6, 2, 4].getD (d.month - 1) 0
  (y + y / 4 - y / 100 + y / 400 + t + d.day) % 7

def nextDay (d : Date) : Date :=
  if d.day < daysInMonth d.year d.month then { d with day := d.day + 1 }
  else if d.month < 12 then { d with month := d.month + 1, day := 1 }
  else { year := d.year + 1, month := 1, day := 1 }

/-- Gov't Code § 311.014(b): "If the last day of any period is a Saturday,
Sunday, or legal holiday, the period is extended to include the next day that
is not". Legal holidays are not modelled, so only weekends extend. -/
def extendPastWeekend (d : Date) : Date :=
  if weekday d == 6 then nextDay (nextDay d)
  else if weekday d == 0 then nextDay d else d

/-! ### § 256.003 -/

/-- The fourth anniversary of this testator's death. -/
def Probate.anniv (p : Probate) : Date := fourthAnniversary p.death

/-- The last day of the period, in (a) and (b), "on or before the fourth
anniversary": the anniversary, extended past a weekend by § 311.014(b), which
§ 21.002(a) applies to this code as it does § 311.014(c). -/
def Probate.deadline (p : Probate) : Date := extendPastWeekend p.anniv

/-- (a): the applicant presented the will for probate "on or before the fourth
anniversary", i.e. filed the application by the deadline (§ 256.053(a) has the
will filed with it). **A choice:** filing counts as presenting even when the
applicant cannot "produce the will in court" (§ 256.054). See `lost_will_readings_differ`. -/
def presentedInTime (p : Probate) : Bool := p.filed.onOrBefore p.deadline

/-- The other reading: a will not produced was not presented. -/
def presentedInTimeStrict (p : Probate) : Bool := presentedInTime p && p.willProduced

/-- § 501.001, the exception to (a): a foreign will "may be admitted to probate
at any time" if (1) and (2) are met. -/
def foreign501_001 (p : Probate) : Bool := p.notDomiciled && p.affectsTexasProperty && p.probatedElsewhere

/-- § 256.003(a): no admission "after the fourth anniversary ... unless it is
shown by proof that the applicant ... was not in default in failing to present
the will for probate on or before the fourth anniversary". An applicant who
presented the will in time did not fail to present it, and the filing date on
the record shows it, so timely presentment satisfies the exception without a
further showing. -/
def s003a (p : Probate) : Bool :=
  p.admitted.onOrBefore p.deadline || presentedInTime p || p.notInDefaultShown || foreign501_001 p

/-- § 256.003(b): letters testamentary may not be issued on a will admitted
"after the fourth anniversary ... unless it is shown that the application for
probate was filed on or before the fourth anniversary". -/
def s003b (p : Probate) : Bool := p.admitted.onOrBefore p.deadline || p.filed.onOrBefore p.deadline

/-- § 501.006(a), the exception to (b): ancillary letters for the executor of a
foreign will admitted under § 501.001, needing, if admitted "after the fourth
anniversary", that "the executor continues to serve" in the other jurisdiction.
**A choice:** the unextended anniversary, since (a)(3) sets no period for anyone to act. -/
def foreign501_006 (p : Probate) : Bool :=
  foreign501_001 p && p.executorQualified
    && (p.admitted.onOrBefore p.anniv || p.executorContinuesToServe)

/-- The § 256.003 gate on letters: the will is admissible under (a), and (b) or
§ 501.006 allows letters. Not sufficient for letters: § 301.002's own deadline
for the application for letters, and everything else in the Code, is not modelled. -/
def s003bAllowsLetters (p : Probate) : Bool := s003a p && (s003b p || foreign501_006 p)

/-- § 256.003(c): a purchaser "for value, in good faith, and without knowledge
of the existence of a will" who buys from the heirs "after the fourth
anniversary" has good title against "any will that is subsequently offered for
probate". **A choice:** "subsequently" means after the purchase; and the
anniversary is not extended past a weekend, since (c) sets no period for anyone
to act and extending it would only delay the protection. -/
def s003c (q : Purchase) : Bool :=
  q.forValue && q.goodFaith && q.withoutKnowledge
    && (fourthAnniversary q.death).key < q.purchased.key
    && q.purchased.key < q.willOffered.key

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.ES, "251.001"), (.ES, "251.051"), (.ES, "251.052"), (.ES, "251.053"), (.ES, "256.003"),
   (.ES, "256.053"), (.ES, "256.054"), (.ES, "301.002"),
   (.ES, "501.001"), (.ES, "501.006"), (.ES, "251.104"), (.ES, "251.107"),
   (.ES, "22.034"), (.ES, "21.002"), (.GV, "311.005"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### Who may make a will -/

/-- § 251.107(2)–(3), which asks about a testator under 18 only as a fallback,
says the same as § 251.001: the two statements of capacity agree on every testator. -/
theorem capacity_two_ways (t : Testator) : mayMakeWill t = affidavit107 t := by
  cases h1 : t.soundMind <;> cases h2 : t.isOrHasBeenMarried <;> cases h3 : t.armedForces <;>
    simp [mayMakeWill, affidavit107, s001_1, s001_2, s001_3, h1, h2, h3] <;> omega

/-- Capacity is gained, never lost, with age, other facts fixed. -/
theorem capacity_monotone_in_age (t : Testator) (n : Nat) (h : t.age ≤ n)
    (ht : mayMakeWill t = true) : mayMakeWill { t with age := n } = true := by
  simp only [mayMakeWill, s001_1, s001_2, s001_3, Bool.and_eq_true, Bool.or_eq_true,
    decide_eq_true_eq] at *
  refine ⟨ht.1, ?_⟩
  rcases ht.2 with (h1 | h2) | h3
  · exact Or.inl (Or.inl (Nat.le_trans h1 h))
  · exact Or.inl (Or.inr h2)
  · exact Or.inr h3

/-- Marriage that has ended still counts: "is or has been married". A divorced
17-year-old of sound mind may make a will; an unmarried civilian 17-year-old may not. -/
example : mayMakeWill { age := 17, isOrHasBeenMarried := true } = true ∧
    mayMakeWill { age := 17 } = false := by decide

/-- A 15-year-old can witness a will under § 251.051(3) but, unmarried and a
civilian, cannot make one under § 251.001. -/
theorem may_witness_but_not_make :
    qualifies { age := 15 } = true ∧ mayMakeWill { age := 15 } = false := by decide

/-! ### Execution and the holographic exception -/

/-- Within §§ 251.051–251.052 (that is, when § 251.053 does not apply), a will
that passes without attestation is holographic, in writing, and signed. -/
theorem exception_reaches_only_holographic (w : Will) (hv : formallyValid w = true)
    (h3 : s051_3 w = false) (h53 : s053 w = false) :
    s052 w = true ∧ s051_1 w = true ∧ s051_2 w = true := by
  simp [formallyValid, h3, h53] at hv
  exact ⟨hv.2, hv.1.1, hv.1.2⟩

/-- **The holographic exception is strictly narrower than "no attestation".**
Among signed, written wills with no witnesses and no § 251.053 compliance, a
typed one fails and a holographic one passes; and an unsigned holographic will
still fails, because § 251.052 lifts only attestation. -/
theorem holographic_strictly_narrower :
    (∃ w : Will, s051_3 w = false ∧ s051_1 w = true ∧ s051_2 w = true ∧ s053 w = false ∧
      formallyValid w = false) ∧
    (∃ w : Will, s051_3 w = false ∧ s051_2 w = true ∧ s053 w = false ∧ formallyValid w = true) ∧
    (∃ w : Will, s051_3 w = false ∧ s051_2 w = false ∧ w.writing = .whollyTestatorHand ∧
      formallyValid w = false) :=
  ⟨⟨{ writing := .other, signature := .testator }, by decide⟩,
   ⟨{ writing := .whollyTestatorHand, signature := .testator }, by decide⟩,
   ⟨{ writing := .whollyTestatorHand, signature := .none }, by decide⟩⟩

/-- **The text leaves open a handwritten will signed by another.** A will whose
text is in the testator's hand, signed by another in the testator's presence and
at the testator's direction, and not attested: invalid if the signature must be
in the testator's hand too (`s052`), valid if only the body must (`s052Loose`). -/
theorem holographic_signed_by_other_readings_differ :
    let w : Will := { writing := .whollyTestatorHand, signature := .other true true }
    formallyValid w = false ∧
    (s051_1 w && s051_2 w && (s051_3 w || s052Loose w)) = true := by decide

/-- A signature by another counts only with both presence and direction. -/
example :
    formallyValid { writing := .other, signature := .other true false,
                    witnesses := [{ age := 30 }, { age := 30 }] } = false ∧
    formallyValid { writing := .other, signature := .other true true,
                    witnesses := [{ age := 30 }, { age := 30 }] } = true := by decide

/-- A typed will with witnesses aged 14 and 13 fails; replace the 13-year-old
with a 14-year-old and it passes. A third, unqualified witness does no harm. -/
example :
    formallyValid
        { writing := .other, signature := .testator, witnesses := [{ age := 14 }, { age := 13 }] }
      = false ∧
    formallyValid
        { writing := .other, signature := .testator,
          witnesses := [{ age := 14 }, { age := 14 }, { age := 13 }] }
      = true := by decide

/-- § 251.053 reaches a typed, unattested will valid where it was made, but not
an unwritten one. -/
example :
    formallyValid { writing := .other, signature := .testator, compliesOtherLaw := true } = true ∧
    formallyValid { writing := .other, signature := .testator } = false ∧
    formallyValid { writing := .none, signature := .testator, compliesOtherLaw := true } = false := by
  decide

/-! ### The fourth anniversary -/

/-- For a valid date, 48 months under § 311.014(c) equals the same date four
years on, clamped to the month's end. (Both build in the same clamp; the
rollover reading differs, see below.) -/
theorem fourth_anniversary_two_ways (d : Date) (hd : d.valid = true) :
    fourthAnniversary d = addYears d 4 := by
  simp [Date.valid] at hd
  have hq : (d.month - 1 + 48) / 12 = 4 := by omega
  have hr : (d.month - 1 + 48) % 12 + 1 = d.month := by omega
  simp [fourthAnniversary, addMonths, addYears, hq, hr]

/-- Except for a February 29 death, the deadline is the same date four years on. -/
theorem anniversary_same_date (d : Date) (hd : d.valid = true) (h : ¬(d.month = 2 ∧ d.day = 29)) :
    fourthAnniversary d = { d with year := d.year + 4 } := by
  rw [fourth_anniversary_two_ways d hd]
  simp [Date.valid, daysInMonth] at hd
  simp only [addYears, daysInMonth]
  congr 1
  split <;> split at hd <;> (try split at hd) <;> (try split) <;> simp_all <;> omega

/-- Except for a February 29 death, the clamp and rollover readings agree. -/
theorem anniversary_eq_rollover (d : Date) (hd : d.valid = true) (h : ¬(d.month = 2 ∧ d.day = 29)) :
    fourthAnniversary d = fourthAnniversaryRollover d := by
  rw [anniversary_same_date d hd h]
  have hle : d.day ≤ daysInMonth (d.year + 4) d.month := by
    simp [Date.valid, daysInMonth] at hd
    simp only [daysInMonth]
    split <;> split at hd <;> (try split at hd) <;> (try split) <;> simp_all <;> omega
  simp [fourthAnniversaryRollover, hle]

/-- The deadline falls after the death. -/
theorem anniversary_after_death (d : Date) (hd : d.valid = true) :
    d.key < (fourthAnniversary d).key := by
  rw [fourth_anniversary_two_ways d hd]
  simp [Date.valid] at hd
  simp only [addYears, Date.key]
  have h31 : daysInMonth d.year d.month ≤ 31 := by
    unfold daysInMonth; split <;> (try split) <;> omega
  have := Nat.min_le_left d.day (daysInMonth (d.year + 4) d.month)
  omega

/-- **The text leaves the anniversary of a leap day open.** A death on
February 29, 2096 has no February 29 four years on (2100 is not a leap year).
Under § 311.014(c) the deadline is February 28, 2100; read as "the day after
February 28" it is March 1. A filing on March 1, 2100 is timely on one reading only. -/
theorem leap_day_readings_differ :
    fourthAnniversary ⟨2096, 2, 29⟩ = ⟨2100, 2, 28⟩ ∧
    fourthAnniversaryRollover ⟨2096, 2, 29⟩ = ⟨2100, 3, 1⟩ ∧
    (Date.onOrBefore ⟨2100, 3, 1⟩ (fourthAnniversary ⟨2096, 2, 29⟩)) = false := by decide

/-- **The leap-day question is rare.** The two readings differ only for a death
on February 29 whose fourth year after is a century year not divisible by 400
(1896, 2096, 2196, ...). No death from March 1, 1904 through February 28, 2096
can raise it. -/
theorem leap_question_needs_century (d : Date) (hd : d.valid = true)
    (hne : fourthAnniversary d ≠ fourthAnniversaryRollover d) :
    d.month = 2 ∧ d.day = 29 ∧ (d.year + 4) % 100 = 0 ∧ (d.year + 4) % 400 ≠ 0 := by
  by_cases h : d.month = 2 ∧ d.day = 29
  · obtain ⟨hm, hdd⟩ := h
    refine ⟨hm, hdd, ?_⟩
    simp [Date.valid, daysInMonth, isLeap, hm, hdd] at hd
    have hy : d.year % 4 = 0 := by split at hd <;> omega
    apply Classical.byContradiction
    intro hc
    apply hne
    have hl : isLeap (d.year + 4) = true := by simp [isLeap]; omega
    simp [fourthAnniversary, addMonths, fourthAnniversaryRollover, daysInMonth, hm, hdd, hl]
  · exact absurd (anniversary_eq_rollover d hd h) hne

/-- Usually the question does not arise: four years after February 29, 2024
is February 29, 2028. -/
example : fourthAnniversary ⟨2024, 2, 29⟩ = ⟨2028, 2, 29⟩ := by decide

/-! ### § 256.003 -/

/-- **A weekend anniversary moves the filing deadline.** A death on May 3, 2021
has its fourth anniversary on Saturday, May 3, 2025. An application filed on
Monday, May 5 is after the anniversary but within the period as § 311.014(b)
extends it, so the will is admissible under (a) and letters are not barred by (b). -/
theorem weekend_extends_filing :
    let p : Probate := { death := ⟨2021, 5, 3⟩, filed := ⟨2025, 5, 5⟩, admitted := ⟨2025, 6, 2⟩ }
    p.anniv = ⟨2025, 5, 3⟩ ∧ weekday p.anniv = 6 ∧
    p.filed.onOrBefore p.anniv = false ∧ s003a p = true ∧ s003b p = true := by decide

/-- When the application precedes admission, the admission-date limb of (a)
adds nothing: (a) turns on timely presentment, the showing of no default, or
§ 501.001. So applying § 311.014(b) to that limb too changes no outcome. -/
theorem admission_limb_adds_nothing (p : Probate) (h : p.filed.onOrBefore p.admitted = true) :
    s003a p = (presentedInTime p || p.notInDefaultShown || foreign501_001 p) := by
  simp only [s003a, presentedInTime, Date.onOrBefore] at *
  cases ha : decide (p.admitted.key ≤ p.deadline.key) <;>
    cases hf : decide (p.filed.key ≤ p.deadline.key) <;> simp_all <;> omega

/-- **Whether a lost will is "presented".** An application filed on time for a
will that cannot be produced (§ 256.054), admitted after the anniversary with no
separate showing: admissible if filing is presenting (`s003a`), barred if the
will itself must be produced. -/
theorem lost_will_readings_differ :
    let p : Probate := { death := ⟨2020, 6, 1⟩, filed := ⟨2024, 5, 1⟩,
                         admitted := ⟨2024, 9, 3⟩, willProduced := false }
    s003a p = true ∧
    (p.admitted.onOrBefore p.deadline || presentedInTimeStrict p || p.notInDefaultShown
      || foreign501_001 p) = false := by decide

/-- (a) and (b) differ: a will offered late can still be admitted on proof of no
default, but the § 256.003 gate bars letters testamentary on it, because the
application was not filed by the anniversary. -/
theorem admitted_without_letters :
    ∃ p : Probate, s003a p = true ∧ s003bAllowsLetters p = false :=
  ⟨{ death := ⟨2018, 1, 10⟩, filed := ⟨2025, 3, 1⟩, admitted := ⟨2025, 4, 1⟩,
     notInDefaultShown := true }, by decide⟩

/-- § 501.006(a)(3) is a real condition: a foreign will admitted late on a late
application gets ancillary letters only if the executor still serves where it
was first probated. -/
theorem foreign_letters_need_continuing_service :
    let p : Probate :=
      { death := ⟨2015, 1, 1⟩, filed := ⟨2024, 1, 1⟩, admitted := ⟨2024, 2, 1⟩,
        notDomiciled := true, affectsTexasProperty := true, probatedElsewhere := true,
        executorQualified := true }
    s003bAllowsLetters { p with executorContinuesToServe := true } = true ∧
    s003bAllowsLetters p = false := by decide

/-- "On or before" the anniversary includes the day itself: on a Friday
anniversary, filing that day needs no showing; filing the next day does. -/
example :
    s003a { death := ⟨2020, 3, 15⟩, filed := ⟨2024, 3, 15⟩, admitted := ⟨2024, 4, 15⟩ } = true ∧
    s003a { death := ⟨2020, 3, 15⟩, filed := ⟨2024, 3, 16⟩, admitted := ⟨2024, 4, 15⟩ } = false := by
  decide

/-- (c) protects a purchaser even when the later will is admissible under (a):
admission and title are separate questions. -/
theorem purchaser_wins_against_admissible_will :
    ∃ (p : Probate) (q : Purchase), q.death = p.death ∧ q.willOffered = p.filed ∧
      s003a p = true ∧ s003c q = true :=
  ⟨{ death := ⟨2019, 9, 9⟩, filed := ⟨2024, 1, 5⟩, admitted := ⟨2024, 2, 5⟩,
     notInDefaultShown := true },
   { death := ⟨2019, 9, 9⟩, purchased := ⟨2023, 10, 1⟩, willOffered := ⟨2024, 1, 5⟩ }, by decide⟩

/-- (c) needs a purchase strictly "after" the anniversary. -/
example :
    s003c { death := ⟨2019, 9, 9⟩, purchased := ⟨2023, 9, 9⟩, willOffered := ⟨2024, 1, 1⟩ } = false ∧
    s003c { death := ⟨2019, 9, 9⟩, purchased := ⟨2023, 9, 10⟩, willOffered := ⟨2024, 1, 1⟩ } = true := by
  decide

/-! ### Questions for case law

Each answer above that needed a choice, written as a question the courts
settle (see `OpenQuestion` in `TxLaw.Rules.Core`). Each `Settled` stub is a sorry until case law is cited. -/

namespace CaseLaw

/-- `leap_day_readings_differ` -/
def leapDayAnniversary : OpenQuestion where
  sections := [(.ES, "256.003"), (.GV, "311.014")]
  question := "When the testator died on February 29 and the fourth year after is not a \
    leap year, is the fourth anniversary February 28 or March 1?"
  assumed := "February 28, by Gov't Code § 311.014(c) (`fourthAnniversary`)."

/-- `holographic_signed_by_other_readings_differ` -/
def holographicSignedByOther : OpenQuestion where
  sections := [(.ES, "251.051"), (.ES, "251.052")]
  question := "Is a will whose text is in the testator's handwriting, but signed by another \
    person under § 251.051(2)(B), 'written wholly in the testator's handwriting'?"
  assumed := "No: the signature must also be the testator's (`s052`)."

/-- `lost_will_readings_differ` -/
def lostWillPresented : OpenQuestion where
  sections := [(.ES, "256.003"), (.ES, "256.054")]
  question := "Does an applicant who files on time but cannot produce the will (§ 256.054) \
    'present the will for probate' within § 256.003(a)?"
  assumed := "Yes: filing the application is presenting (`presentedInTime`)."

/-- `s003c`, `foreign501_006`: § 311.014(b) applied only where someone must act. -/
def weekendOutsideFilingPeriods : OpenQuestion where
  sections := [(.ES, "256.003"), (.ES, "501.006"), (.GV, "311.014")]
  question := "Does Gov't Code § 311.014(b) move 'the fourth anniversary' in § 256.003(c) \
    and § 501.006(a)(3), where the anniversary sets no time for anyone to act?"
  assumed := "No: those use the unextended anniversary; (a) and (b) use `Probate.deadline`."

/-- `s051_3`, `formallyValid`: unqualified witnesses are ignored. -/
def unqualifiedExtraWitness : OpenQuestion where
  sections := [(.ES, "251.051")]
  question := "Under § 251.051(3), is a will attested by two qualifying witnesses still \
    validly attested when another person who does not qualify (under 14, not credible, or \
    not signing in the testator's presence) also subscribed as a witness?"
  assumed := "Yes: only qualifying witnesses are counted and two suffice (`s051_3`)."

/-- `s003c`: "subsequently offered" read as offered after the purchase. -/
def subsequentlyOffered : OpenQuestion where
  sections := [(.ES, "256.003")]
  question := "In § 256.003(c), is a will 'subsequently offered for probate' one offered \
    after the purchase from the heirs, or one offered after the fourth anniversary?"
  assumed := "After the purchase, and the purchase strictly after the unextended fourth \
    anniversary (`s003c`)."

theorem leapDayAnniversary_settled : Settled leapDayAnniversary := sorry
theorem holographicSignedByOther_settled : Settled holographicSignedByOther := sorry
theorem lostWillPresented_settled : Settled lostWillPresented := sorry
theorem weekendOutsideFilingPeriods_settled : Settled weekendOutsideFilingPeriods := sorry
theorem unqualifiedExtraWitness_settled : Settled unqualifiedExtraWitness := sorry
theorem subsequentlyOffered_settled : Settled subsequentlyOffered := sorry

end CaseLaw

end TxLaw.Rules.ES.WillFormalitiesAndProbateDeadline
