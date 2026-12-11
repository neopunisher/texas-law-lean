import TxLaw.Rules.Core

/-!
# Family Code §§ 2.003, 2.101, 2.201, 2.204, 6.702: marriage-license age, the 72-hour wait, the 90-day license, and the 60-day divorce wait

Written from the official text as downloaded (current through 2025), in three passes:

1. **Types** – the facts the sections ask about: each applicant, the course
   certificate of § 2.204(b)(4), the license, and a divorce suit.
2. **The text, clause by clause** – one definition per subdivision, named
   `s2003_a`, `s2204_b1`, `s6702_c2` … after the section and subdivision.
3. **Statements and proofs** – what follows from the text as written.

Time: the license's issuance and the ceremony are minutes counted from a
midnight (the clerk records "the time at which the license was issued",
§ 2.009(c)(3)), so a day is `minute / 1440`. Divorce filing and decree are
whole days. The one-year look-back of § 2.204(b)(4) uses calendar dates,
because Gov't Code § 311.005(12) makes a "year" 12 consecutive months.

What follows from the text, proved below:

* Ignoring any weekend/holiday extension under Gov't Code § 311.014(b)
  (not modelled), without any exemption the ceremony window is exactly
  `[issue + 72 hours, midnight starting the 90th day after the issue date)`
  (`window_without_exemption`); it is never empty, and is between 86 days and
  a minute and 87 days long, depending on the hour of issuance
  (`usable_window_length`). An exemption adds the first 72 hours and nothing
  else; it does not extend the 90-day life as modelled here
  (`exemption_adds_only_first_72_hours`).
* The age rule is cumulative: § 2.101 accepts an order "by this state or
  another state", but § 2.003(b) (and § 2.009(a)(3)) also require either a
  Texas Chapter 31 order or, for a nonresident, a copy filed under § 31.007
  (`age_requirements_combined`). A Texas resident with another state's order
  passes § 2.101 and fails § 2.003(b) (`resident_with_other_state_order`).
  A minor whose order comes from a nation that is not a "state" under
  § 101.030 is barred by § 2.101 whichever way § 31.007 is read
  (`foreign_nation_order_barred_either_way`).

Things the text leaves open, stated rather than settled quietly:

* § 2.204(b) exempts "an applicant", but (a) forbids "a marriage ceremony".
  When only one applicant is exempt the text gives two answers
  (`one_exempt_applicant_two_answers`). **A choice:** one exempt applicant
  suffices (`liftedAny`), because (c) lets "an applicant" obtain a waiver
  "permitting the marriage ceremony" itself.
* Whether the "at least eight hours" of § 2.013(a) is part of "a premarital
  education course described by Section 2.013" (`eight_hours_two_answers`).
* Whether an order of a foreign nation can be "filed with this state under
  Section 31.007" (§ 2.003(b)(2)): § 31.007(b) and its heading speak of
  "another state or nation", but (a), which authorizes the filing, covers a
  minor whose disabilities were removed "in the state of the minor's
  residence", and no definition of "state" reaches Chapter 31
  (`s31007_two_answers`). It makes no difference to whether a license may
  issue (`age_requirements_combined` holds on both readings).

Not modelled: who provides a premarital course (§ 2.013(c) says who "may
provide courses" and that a course "should be offered by" trained
instructors; neither is a "must", so no provider test is imposed — **a
choice**); the contents of the certificate (§ 2.013(f)); who may sign a waiver and what is "good cause" (§ 2.204(c));
the other conditions of issuance in § 2.009 and proof of age (§ 2.005);
absent applicants (§ 2.006); whether Gov't Code § 311.014(b) (weekend
extension) reaches the 90-day life or the 60-day wait; what counts as family
violence (§ 71.004) or an "active" protective order; the effect of a decree
rendered in violation of § 6.702(a) (it "is not subject to collateral
attack"); waiting periods "required in civil cases generally" (§ 6.702(b)).
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.FA.MarriageAndDivorceWaitingPeriods

/-! ## 1. Types -/

/-- Where a court order removing the disabilities of minority "for general
purposes" was granted. § 1.001(b) makes the Chapter 101 definitions apply to
Title 1, so "state" in §§ 2.003(a) and 2.101 has the meaning of § 101.030. -/
inductive Origin where
  /-- A Texas court, under Chapter 31. §§ 2.003(b)(1), 2.009(a)(3)(A) -/
  | texas
  /-- Another "state" under § 101.030: a state of the United States, D.C.,
  Puerto Rico, a territory or insular possession, an Indian tribe, or a
  foreign jurisdiction with substantially similar procedures. -/
  | otherState
  /-- A foreign nation that is not a "state" under § 101.030. Whether its
  order can be filed under § 31.007 is open; see `s2003_b2With`. -/
  | otherNation
  deriving DecidableEq, Repr

/-- A calendar date, used only for the one-year look-back of § 2.204(b)(4). -/
structure Date where
  year : Nat
  /-- 1 to 12 -/
  month : Nat
  day : Nat
  deriving DecidableEq, Repr

/-- `a` is on or before `b`. -/
def Date.le (a b : Date) : Bool :=
  a.year < b.year || (a.year == b.year && (a.month < b.month || (a.month == b.month && a.day ≤ b.day)))

/-- Gregorian leap year. -/
def leap (y : Nat) : Bool := y % 4 == 0 && (y % 100 != 0 || y % 400 == 0)

/-- Days in month `m` of year `y`. -/
def daysIn (y m : Nat) : Nat :=
  match m with
  | 2 => if leap y then 29 else 28
  | 4 | 6 | 9 | 11 => 30
  | _ => 31

/-- The date one year before `d`. Gov't Code § 311.005(12): "Year" means 12
consecutive months; § 311.014(c): a count of months ends on the same
numerical day, or the last day of the month if it has fewer days. So one year
before 29 February 2028 is 28 February 2027. -/
def Date.yearBefore (d : Date) : Date :=
  { year := d.year - 1, month := d.month, day := min d.day (daysIn (d.year - 1) d.month) }

/-- A premarital education course an applicant completed. § 2.013 -/
structure Course where
  /-- Length in hours. § 2.013(a): "at least eight hours" -/
  hours : Nat
  /-- Includes conflict management, communication skills, and the key
  components of a successful marriage. § 2.013(b)(1)–(3) -/
  requiredTopics : Bool := true
  /-- Curricula meet § 2.013(d). -/
  curriculaPerD : Bool := true
  /-- The completion date on the certificate. § 2.013(f) -/
  completed : Date
  deriving DecidableEq, Repr

/-- What §§ 2.003, 2.101 and 2.204(b) ask about one applicant. -/
structure Applicant where
  /-- Age in whole years. §§ 2.003, 2.101: "under 18 years of age" -/
  age : Nat
  /-- A court order removing the disabilities of minority for general
  purposes, and where it was granted; `none` if there is none. §§ 2.003, 2.101 -/
  order : Option Origin := none
  /-- The applicant is a nonresident minor. § 2.003(b)(2), § 31.007(a) -/
  nonresident : Bool := false
  /-- A certified copy of the order has been filed in a county's deed records
  as § 31.007(a) describes, and is provided to the clerk. § 2.003(b)(2) -/
  filed31007 : Bool := false
  /-- A member of the armed forces of the United States. § 2.204(b)(1)–(2) -/
  armedForces : Bool := false
  /-- On active duty. § 2.204(b)(1) -/
  activeDuty : Bool := false
  /-- Performs work for the U.S. Department of Defense as an employee or
  under a contract with it. § 2.204(b)(2) -/
  dodWork : Bool := false
  /-- Obtained a written waiver signed under § 2.204(c). § 2.204(b)(3) -/
  waiver : Bool := false
  /-- A premarital education course the applicant completed. § 2.204(b)(4) -/
  course : Option Course := none
  /-- Provided the completion certificate to the county clerk. § 2.204(b)(4) -/
  certificateProvided : Bool := false
  deriving DecidableEq, Repr

/-- Minutes in a day. -/
def minutesPerDay : Nat := 1440

/-- 72 hours, in minutes. § 2.204(a) -/
def waitMinutes : Nat := 72 * 60

/-- The day a minute falls on. -/
def dayOf (m : Nat) : Nat := m / minutesPerDay

/-- What § 6.702 asks about a suit for divorce. Days are whole days. -/
structure DivorceSuit where
  /-- "the date the suit was filed". § 6.702(a) -/
  filedDay : Nat
  /-- The respondent "has been finally convicted of or received deferred
  adjudication for" an offense. § 6.702(c)(1) -/
  respondentConvictedOrDeferred : Bool := false
  /-- The offense involves family violence as defined by § 71.004. § 6.702(c)(1) -/
  offenseFamilyViolence : Bool := false
  /-- Against the petitioner or a member of the petitioner's household. § 6.702(c)(1) -/
  againstPetitionerOrHousehold : Bool := false
  /-- The petitioner has an active protective order under Title 4 or an
  active magistrate's order for emergency protection under CCP art. 17.292,
  against the respondent. § 6.702(c)(2) -/
  activeOrderAgainstRespondent : Bool := false
  /-- The order is "based on a finding of family violence". § 6.702(c)(2) -/
  orderOnFamilyViolenceFinding : Bool := false
  /-- "because of family violence committed during the marriage". § 6.702(c)(2) -/
  violenceDuringMarriage : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- §§ 2.003(a), 2.101: an order "granted by this state or another state". -/
def orderFromAState (a : Applicant) : Bool :=
  a.order == some .texas || a.order == some .otherState

/-- § 2.003(a): "A person under 18 years of age may not marry unless the
person has been granted by this state or another state a court order removing
the disabilities of minority". `true` = not barred. -/
def s2003_a (a : Applicant) : Bool := 18 ≤ a.age || orderFromAState a

/-- § 2.003(b)(1): "a court order granted by this state under Chapter 31". -/
def s2003_b1 (a : Applicant) : Bool := a.order == some .texas

/-- § 2.003(b)(2): "if the person is a nonresident minor, a certified copy of
an order ... filed with this state under Section 31.007". Which orders can be
so filed is open. § 31.007(b) and the heading speak of "the order of a court of
another state or nation"; but (a), the only subsection that permits filing,
covers a minor whose disabilities were removed "in the state of the minor's
residence", and neither § 101.030 (Title 5) nor § 1.001(b) (Title 1) defines
"state" for Chapter 31 (Title 2). `nations = true` reads (a) with (b) to admit
a foreign nation's order; `nations = false` reads (a) to exclude it. -/
def s2003_b2With (nations : Bool) (a : Applicant) : Bool :=
  a.nonresident && a.filed31007 &&
    (a.order == some .otherState || (nations && a.order == some .otherNation))

/-- **A choice:** § 2.003(b)(2) read with § 31.007(b) ("another state or
nation"), so a foreign nation's order counts once filed. The other reading,
from § 31.007(a)'s "in the state of the minor's residence", is
`s2003_b2With false`; see `s31007_two_answers`. Nothing that matters for
issuance turns on it (`age_requirements_combined`). -/
def s2003_b2 (a : Applicant) : Bool := s2003_b2With true a

/-- § 2.003(b) on a given reading of § 31.007: "In addition to the other
requirements", a person under 18 applying for a license must provide (b)(1)
or (b)(2). § 2.009(a)(3) repeats the same test as a bar on issuance. -/
def s2003_bWith (nations : Bool) (a : Applicant) : Bool :=
  18 ≤ a.age || s2003_b1 a || s2003_b2With nations a

/-- § 2.003(b) on the chosen reading of `s2003_b2`. -/
def s2003_b (a : Applicant) : Bool := s2003_bWith true a

/-- § 2.101, for one applicant: under 18 is a bar "unless each underage
applicant shows" an order "granted by this state or another state". -/
def s2101_one (a : Applicant) : Bool := 18 ≤ a.age || orderFromAState a

/-- § 2.101: "A county clerk may not issue a marriage license if either
applicant is under 18 years of age, unless each underage applicant shows" an
order. `true` = not barred. -/
def s2101 (a₁ a₂ : Applicant) : Bool := s2101_one a₁ && s2101_one a₂

/-- The age requirements together, for one applicant: § 2.101 and § 2.003(b)
(the latter "in addition to the other requirements"). -/
def ageOkWith (nations : Bool) (a : Applicant) : Bool := s2101_one a && s2003_bWith nations a

/-- The age requirements on the chosen reading of § 31.007. -/
def ageOk (a : Applicant) : Bool := ageOkWith true a

/-- "a premarital education course described by Section 2.013". **A choice:**
the description includes § 2.013(a)'s "at least eight hours" as well as the
"must" requirements of (b) (topics) and (d) (curricula); (a) is where the
course is first described. The other reading is `describedBy2013NoHours`;
see `eight_hours_two_answers`. **A choice:** § 2.013(c) is not a test: its
list says who "may provide courses" and that a course "should be offered by"
trained instructors, and nothing makes the list exclusive. -/
def describedBy2013 (c : Course) : Bool :=
  8 ≤ c.hours && c.requiredTopics && c.curriculaPerD

/-- The other reading: only the "must" requirements of § 2.013(b) and (d)
(§ 2.013(c) has none). -/
def describedBy2013NoHours (c : Course) : Bool :=
  c.requiredTopics && c.curriculaPerD

/-- § 2.204(b)(1): "a member of the armed forces of the United States and on active duty". -/
def s2204_b1 (a : Applicant) : Bool := a.armedForces && a.activeDuty

/-- § 2.204(b)(2): "is not a member of the armed forces ... but performs work
for the United States Department of Defense". -/
def s2204_b2 (a : Applicant) : Bool := !a.armedForces && a.dodWork

/-- § 2.204(b)(3): "obtains a written waiver under Subsection (c)". -/
def s2204_b3 (a : Applicant) : Bool := a.waiver

/-- § 2.204(b)(4), for a given reading `desc` of "described by Section 2.013":
completes such a course and provides a certificate "indicating completion ...
not more than one year before the date the marriage license application is
filed". **A choice:** a completion date after the filing date does not count;
it is not "before" the filing date. -/
def s2204_b4With (desc : Course → Bool) (filed : Date) (a : Applicant) : Bool :=
  match a.course with
  | none => false
  | some c => desc c && a.certificateProvided
      && filed.yearBefore.le c.completed && c.completed.le filed

/-- § 2.204(b)(4) on the chosen reading `describedBy2013`. -/
def s2204_b4 (filed : Date) (a : Applicant) : Bool := s2204_b4With describedBy2013 filed a

/-- § 2.204(b): "The 72-hour waiting period ... does not apply to an applicant who" meets (1)–(4). -/
def s2204_b (filed : Date) (a : Applicant) : Bool :=
  s2204_b1 a || s2204_b2 a || s2204_b3 a || s2204_b4 filed a

/-- A license: the two applicants, when the application was filed, and the
minute the license was issued. -/
structure License where
  a₁ : Applicant
  a₂ : Applicant
  /-- "the date the marriage license application is filed". § 2.204(b)(4) -/
  filed : Date
  /-- Minute of issuance. § 2.009(c)(3) -/
  issuedAt : Nat
  deriving DecidableEq, Repr

/-- Whether § 2.204(a) is lifted for the ceremony. **A choice:** one exempt
applicant suffices. (b) speaks of "an applicant"; (c) lets "an applicant"
obtain a waiver "permitting the marriage ceremony to take place", which
supports this reading at least for (b)(3). See `one_exempt_applicant_two_answers`. -/
def liftedAny (l : License) : Bool := s2204_b l.filed l.a₁ || s2204_b l.filed l.a₂

/-- The other reading: the wait is lifted only if both applicants are exempt. -/
def liftedBoth (l : License) : Bool := s2204_b l.filed l.a₁ && s2204_b l.filed l.a₂

/-- § 2.204(a): "the 72-hour period immediately following the issuance". -/
def inWaitingPeriod (t c : Nat) : Bool := t ≤ c && c < t + waitMinutes

/-- § 2.204(a): "a marriage ceremony may not take place during" that period,
"except as provided by this section". `true` = not barred. -/
def s2204_a (lifted : Bool) (t c : Nat) : Bool := lifted || !inWaitingPeriod t c

/-- § 2.201: "If a marriage ceremony has not been conducted before the 90th
day after the date the license is issued, the marriage license expires." The
90th day after day `d` is `d + 90` (first day excluded, Gov't Code § 311.014(a)). -/
def s2201_expired (t c : Nat) : Bool := dayOf t + 90 ≤ dayOf c

/-- A ceremony at minute `c` on a license issued at minute `t`: after
issuance (§ 2.203(a), "on receiving an unexpired marriage license"), not
expired (§ 2.201), and not barred by § 2.204(a). -/
def ceremonyOk (lifted : Bool) (t c : Nat) : Bool :=
  t ≤ c && !s2201_expired t c && s2204_a lifted t c

/-- § 6.110(a)–(b): annulment of a marriage whose ceremony "took place in
violation of Section 2.204 during the 72-hour period", in a suit brought no
later than "the 30th day after the date of the marriage". -/
def s6110 (lifted : Bool) (t c suitDay : Nat) : Bool :=
  !lifted && inWaitingPeriod t c && suitDay ≤ dayOf c + 30

/-- § 6.702(c)(1): the respondent was finally convicted of or received
deferred adjudication for a family-violence offense "against the petitioner
or a member of the petitioner's household". -/
def s6702_c1 (s : DivorceSuit) : Bool :=
  s.respondentConvictedOrDeferred && s.offenseFamilyViolence && s.againstPetitionerOrHousehold

/-- § 6.702(c)(2): an active protective or emergency-protection order
"based on a finding of family violence, against the respondent because of
family violence committed during the marriage". -/
def s6702_c2 (s : DivorceSuit) : Bool :=
  s.activeOrderAgainstRespondent && s.orderOnFamilyViolenceFinding && s.violenceDuringMarriage

/-- § 6.702(c): "A waiting period is not required under Subsection (a)". -/
def s6702_c (s : DivorceSuit) : Bool := s6702_c1 s || s6702_c2 s

/-- § 6.702(a): "Except as provided by Subsection (c), the court may not grant
a divorce before the 60th day after the date the suit was filed." `true` = not barred on day `g`. -/
def s6702_a (s : DivorceSuit) (g : Nat) : Bool := s6702_c s || s.filedDay + 60 ≤ g

/-- The earliest day a divorce may be granted, as a date. -/
def earliestDivorceDay (s : DivorceSuit) : Nat := if s6702_c s then s.filedDay else s.filedDay + 60

/-- The kinds of "suit for dissolution of a marriage" (§ 1.003). -/
inductive Dissolution where
  | divorce | annulment | voidDeclaration
  deriving DecidableEq, Repr

/-- § 6.702(a)–(b): days of waiting this section imposes. (b): "A waiting
period is not required before a court may grant an annulment or declare a
marriage void other than as required in civil cases generally." -/
def s6702_b_wait (s : DivorceSuit) : Dissolution → Nat
  | .divorce => if s6702_c s then 0 else 60
  | .annulment | .voidDeclaration => 0

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.FA, "2.003"), (.FA, "2.101"), (.FA, "2.201"), (.FA, "2.204"), (.FA, "6.702"),
   (.FA, "2.013"), (.FA, "2.009"), (.FA, "2.203"), (.FA, "6.110"), (.FA, "31.007"),
   (.FA, "71.004"), (.FA, "1.001"), (.FA, "1.003"), (.FA, "101.001"), (.FA, "101.030"),
   (.GV, "311.002"), (.GV, "311.005"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The ceremony window -/

/-- Helper: the three conditions of `ceremonyOk` as arithmetic on minutes. -/
theorem ceremonyOk_iff (lifted : Bool) (t c : Nat) :
    ceremonyOk lifted t c = true ↔
      t ≤ c ∧ c / 1440 < t / 1440 + 90 ∧ (lifted = true ∨ t + 4320 ≤ c) := by
  unfold ceremonyOk s2201_expired s2204_a inWaitingPeriod dayOf waitMinutes minutesPerDay
  by_cases h1 : t ≤ c <;> by_cases h2 : t / 1440 + 90 ≤ c / 1440 <;>
    by_cases h3 : c < t + 72 * 60 <;> cases lifted <;> simp [h1, h2, h3] <;> omega

/-- Without an exemption, a ceremony is allowed exactly from 72 hours after
issuance up to the midnight that begins the 90th day after the issue date,
ignoring any weekend/holiday extension under Gov't Code § 311.014(b). -/
theorem window_without_exemption (t c : Nat) :
    ceremonyOk false t c = true ↔ t + waitMinutes ≤ c ∧ c < (dayOf t + 90) * minutesPerDay := by
  rw [ceremonyOk_iff]
  simp only [dayOf, waitMinutes, minutesPerDay]
  constructor
  · rintro ⟨h1, h2, h3 | h3⟩
    · cases h3
    · omega
  · intro h
    exact ⟨by omega, by omega, Or.inr (by omega)⟩

/-- The window is never empty: 72 hours after issuance is always in it. -/
theorem window_nonempty (t : Nat) : ceremonyOk false t (t + waitMinutes) = true := by
  rw [window_without_exemption]
  simp only [dayOf, waitMinutes, minutesPerDay]
  omega

/-- How long the window is: between 86 days and a minute and 87 days,
ignoring any weekend/holiday extension under Gov't Code § 311.014(b). The
72 hours run from the minute of issuance but the 90 days from the date, so
a license issued late in the day loses up to a day. -/
theorem usable_window_length (t : Nat) :
    86 * minutesPerDay < (dayOf t + 90) * minutesPerDay - (t + waitMinutes) ∧
    (dayOf t + 90) * minutesPerDay - (t + waitMinutes) ≤ 87 * minutesPerDay := by
  simp only [dayOf, waitMinutes, minutesPerDay]
  omega

/-- An exemption only widens the window: whatever is allowed without one is
allowed with one. -/
theorem exemption_only_widens (t c : Nat) (h : ceremonyOk false t c = true) :
    ceremonyOk true t c = true := by
  have h' := (ceremonyOk_iff false t c).mp h
  exact (ceremonyOk_iff true t c).mpr ⟨h'.1, h'.2.1, Or.inl rfl⟩

/-- What an exemption adds is exactly the 72-hour period; it does not lengthen
the license's 90-day life (as modelled, without § 311.014(b)). -/
theorem exemption_adds_only_first_72_hours (t c : Nat) :
    (ceremonyOk true t c = true ∧ ceremonyOk false t c = false) ↔ inWaitingPeriod t c = true := by
  have hw : inWaitingPeriod t c = true ↔ t ≤ c ∧ c < t + 4320 := by
    unfold inWaitingPeriod waitMinutes
    by_cases h1 : t ≤ c <;> by_cases h2 : c < t + 72 * 60 <;> simp [h1, h2] <;> omega
  rw [hw]
  constructor
  · rintro ⟨h1, h2⟩
    have a := (ceremonyOk_iff true t c).mp h1
    by_cases hc : t + 4320 ≤ c
    · have := (ceremonyOk_iff false t c).mpr ⟨a.1, a.2.1, Or.inr hc⟩
      rw [h2] at this
      cases this
    · exact ⟨a.1, by omega⟩
  · rintro ⟨h1, h2⟩
    refine ⟨(ceremonyOk_iff true t c).mpr ⟨h1, by omega, Or.inl rfl⟩, ?_⟩
    cases h : ceremonyOk false t c
    · rfl
    · rcases (ceremonyOk_iff false t c).mp h with ⟨_, _, h3 | h3⟩
      · cases h3
      · omega

/-- **One exempt applicant: the text gives two answers.** A civilian marries
a soldier on active duty, one hour after the license issues. (b)(1) lifts the
wait for "an applicant"; (a) bars "a marriage ceremony". If one exempt
applicant lifts it, the ceremony is allowed; if both must be exempt, it is
barred, and § 6.110 would let either spouse seek annulment. -/
theorem one_exempt_applicant_two_answers :
    ∃ l : License, ceremonyOk (liftedAny l) l.issuedAt (l.issuedAt + 60) = true ∧
      ceremonyOk (liftedBoth l) l.issuedAt (l.issuedAt + 60) = false ∧
      s6110 (liftedBoth l) l.issuedAt (l.issuedAt + 60) 10 = true :=
  ⟨{ a₁ := { age := 25 }, a₂ := { age := 25, armedForces := true, activeDuty := true },
     filed := ⟨2026, 6, 1⟩, issuedAt := 0 }, by decide⟩

/-- A § 6.110 annulment is open only where § 2.204 actually barred the ceremony. -/
theorem s6110_needs_a_barred_ceremony (lifted : Bool) (t c d : Nat)
    (h : s6110 lifted t c d = true) : ceremonyOk lifted t c = false := by
  cases lifted <;> simp_all [s6110, ceremonyOk, s2204_a]

/-! ### Who is exempt -/

/-- A reservist not on active duty who works for the Department of Defense
is exempt under neither (b)(1) (not "on active duty") nor (b)(2) ("is not a
member of the armed forces"), while a non-member co-worker is. -/
theorem reservist_dod_worker_not_exempt :
    s2204_b ⟨2026, 6, 1⟩ { age := 30, armedForces := true, dodWork := true } = false ∧
    s2204_b ⟨2026, 6, 1⟩ { age := 30, dodWork := true } = true := by decide

/-- **Whether "at least eight hours" is part of the description.** An
applicant who completed a six-hour course meeting the "must" requirements of
§ 2.013(b) and (d) a month before filing, and gave the certificate to the
clerk, is exempt under § 2.204(b)(4) on one reading of "described by Section
2.013" and not on the other. -/
theorem eight_hours_two_answers :
    ∃ (filed : Date) (a : Applicant),
      s2204_b4With describedBy2013 filed a = false ∧
      s2204_b4With describedBy2013NoHours filed a = true :=
  ⟨⟨2026, 6, 1⟩,
   { age := 30, certificateProvided := true, course := some { hours := 6, completed := ⟨2026, 5, 1⟩ } },
   by decide⟩

/-- An applicant who completed a qualifying course on the very day the
application is filed, and gave the certificate to the clerk, is exempt from
the 72-hour wait, whatever the date. -/
theorem same_day_course_exempts (filed : Date) (h : 1 ≤ filed.year) (c : Course)
    (hc : describedBy2013 c = true) (hd : c.completed = filed) :
    s2204_b filed { age := 30, course := some c, certificateProvided := true } = true := by
  subst hd
  have hy : c.completed.year - 1 < c.completed.year := by omega
  simp [s2204_b, s2204_b4, s2204_b4With, hc, Date.le, Date.yearBefore, hy]

/-- An applicant who finished an eight-hour course on `done`; `cert` says
whether the certificate was handed to the clerk. For the examples below. -/
def graduate (done : Date) (cert : Bool := true) : Applicant :=
  { age := 30, certificateProvided := cert, course := some { hours := 8, completed := done } }

/-- The look-back to the day: filed 15 March 2026, a course finished
15 March 2025 counts and one finished 14 March 2025 does not. -/
example :
    s2204_b4 ⟨2026, 3, 15⟩ (graduate ⟨2025, 3, 15⟩) = true ∧
    s2204_b4 ⟨2026, 3, 15⟩ (graduate ⟨2025, 3, 14⟩) = false := by decide

/-- Filed on a leap day: one year back is 28 February 2027. -/
example :
    s2204_b4 ⟨2028, 2, 29⟩ (graduate ⟨2027, 2, 28⟩) = true ∧
    s2204_b4 ⟨2028, 2, 29⟩ (graduate ⟨2027, 2, 27⟩) = false := by decide

/-- A course finished after the application was filed does not count (a choice; see `s2204_b4`). -/
example : s2204_b4 ⟨2026, 3, 15⟩ (graduate ⟨2026, 3, 16⟩) = false := by decide

/-- Completing the course without handing the certificate to the clerk does not exempt. -/
example : s2204_b4 ⟨2026, 3, 15⟩ (graduate ⟨2026, 1, 15⟩ false) = false := by decide

/-! ### Age -/

/-- The age requirements combined, on either reading of § 31.007: an
applicant passes §§ 2.101 and 2.003(b) together exactly when 18 or older, or
holding a Texas Chapter 31 order, or a nonresident whose order from another
§ 101.030 "state" is filed under § 31.007. The open question about foreign
nations' orders (`s31007_two_answers`) therefore never changes the result. -/
theorem age_requirements_combined (nations : Bool) (a : Applicant) :
    ageOkWith nations a = true ↔
      (18 ≤ a.age ∨ a.order = some .texas ∨
        (a.nonresident = true ∧ a.filed31007 = true ∧ a.order = some .otherState)) := by
  rcases a with ⟨age, order, nonres, filed, _, _, _, _, _, _⟩
  by_cases h : 18 ≤ age
  · simp [ageOkWith, s2101_one, s2003_bWith, h]
  · rcases order with _ | o
    · simp [ageOkWith, s2101_one, orderFromAState, s2003_bWith, s2003_b1, s2003_b2With, h]
    · cases o <;> cases nonres <;> cases filed <;> cases nations <;>
        simp [ageOkWith, s2101_one, orderFromAState, s2003_bWith, s2003_b1, s2003_b2With, h]

/-- § 2.101 accepts another state's order; § 2.003(b) does not, for a Texas
resident. A 17-year-old Texas resident emancipated by an Oklahoma court
passes § 2.101 and § 2.003(a) but cannot get a license under § 2.003(b).
The requirements are cumulative ("in addition to"), so this is not a conflict. -/
theorem resident_with_other_state_order :
    s2101_one { age := 17, order := some .otherState } = true ∧
    s2003_a { age := 17, order := some .otherState } = true ∧
    s2003_b { age := 17, order := some .otherState } = false := by decide

/-- **§ 31.007(a) against (b): two answers.** A nonresident 17-year-old
emancipated by a nation outside § 101.030 records a certified copy in a Texas
county's deed records. Read with (b) and the heading ("another state or
nation"), that is an order "filed with this state under Section 31.007" and
§ 2.003(b)(2) is met; read with (a) ("in the state of the minor's
residence"), it is not. -/
theorem s31007_two_answers :
    ∃ a : Applicant, s2003_b2With true a = true ∧ s2003_b2With false a = false :=
  ⟨{ age := 17, order := some .otherNation, nonresident := true, filed31007 := true }, by decide⟩

/-- Whichever way § 31.007 is read, an underage applicant whose only order
comes from a nation outside § 101.030 cannot marry (§ 2.003(a)) and cannot
get a license (§ 2.101). -/
theorem foreign_nation_order_barred_either_way (nations : Bool) (a : Applicant)
    (hage : a.age < 18) (ho : a.order = some .otherNation) :
    s2003_a a = false ∧ ageOkWith nations a = false := by
  have h1 : ¬ 18 ≤ a.age := by omega
  simp [s2003_a, ageOkWith, s2101_one, orderFromAState, ho, h1]

/-- One underage applicant without an order bars the license, whatever the other shows. -/
example : s2101 { age := 30 } { age := 17 } = false := by decide

/-! ### Divorce -/

/-- The 60-day wait computed two ways agrees: the day-by-day bar of
§ 6.702(a) with (c), and the earliest day. (A decree before filing is not
considered.) -/
theorem divorce_two_ways_agree (s : DivorceSuit) (g : Nat) (hg : s.filedDay ≤ g) :
    s6702_a s g = true ↔ earliestDivorceDay s ≤ g := by
  unfold s6702_a earliestDivorceDay
  cases s6702_c s <;> simp <;> omega

/-- Day 59 is too early; day 60 is not. -/
example : s6702_a { filedDay := 100 } 159 = false ∧ s6702_a { filedDay := 100 } 160 = true := by
  decide

/-- Each element of (c)(2) matters: a protective order for violence before
the marriage does not remove the wait. -/
example :
    s6702_c { filedDay := 0, activeOrderAgainstRespondent := true,
              orderOnFamilyViolenceFinding := true, violenceDuringMarriage := false } = false ∧
    s6702_c { filedDay := 0, activeOrderAgainstRespondent := true,
              orderOnFamilyViolenceFinding := true, violenceDuringMarriage := true } = true := by
  decide

/-- (c)(1) carries no "during the marriage" limit: a deferred adjudication for
family violence against the petitioner removes the wait whenever it happened. -/
example :
    earliestDivorceDay { filedDay := 10, respondentConvictedOrDeferred := true,
                         offenseFamilyViolence := true, againstPetitionerOrHousehold := true } = 10 := by
  decide

/-- A marriage celebrated 1 hour after the license issued, with no exemption:
an annulment suit on day 10 is in time under § 6.110 and § 6.702 imposes no
wait on it, while a divorce filed the same day waits until day 70. -/
example :
    s6110 false 0 60 10 = true ∧ s6702_b_wait { filedDay := 10 } .annulment = 0 ∧
    earliestDivorceDay { filedDay := 10 } = 70 := by decide

/-- § 6.110(b): day 31 after the marriage is too late. -/
example : s6110 false 0 60 30 = true ∧ s6110 false 0 60 31 = false := by decide

namespace CaseLaw

/-- `liftedAny` and `one_exempt_applicant_two_answers` depend on this. -/
def oneExemptApplicant : OpenQuestion where
  sections := [(.FA, "2.204"), (.FA, "6.110")]
  question := "§ 2.204(b) lifts the 72-hour wait for 'an applicant' who is exempt, but \
    § 2.204(a) bars 'a marriage ceremony'. When only one of the two applicants is exempt \
    under (b)(1)–(4), may the ceremony take place during the 72 hours?"
  assumed := "Yes: one exempt applicant lifts the wait for the ceremony (`liftedAny`), \
    because (c) lets 'an applicant' obtain a waiver 'permitting the marriage ceremony'; \
    not `liftedBoth`."

/-- `describedBy2013`, `s2204_b4` and `eight_hours_two_answers` depend on this. -/
def eightHoursRequired : OpenQuestion where
  sections := [(.FA, "2.204"), (.FA, "2.013")]
  question := "Is the 'at least eight hours' of § 2.013(a), a sentence that only \
    'encourage[s]' attendance, part of 'a premarital education course described by \
    Section 2.013' for the exemption in § 2.204(b)(4)?"
  assumed := "Yes: the course must be at least eight hours and meet the 'must' \
    requirements of § 2.013(b) and (d) (`describedBy2013`), not only (b) and (d) \
    (`describedBy2013NoHours`)."

/-- `describedBy2013` (no provider test) depends on this. -/
def providerNotATest : OpenQuestion where
  sections := [(.FA, "2.204"), (.FA, "2.013")]
  question := "Does § 2.013(c) (a course 'should be offered by' trained instructors; listed \
    individuals and organizations 'may provide courses') limit which courses are 'described \
    by Section 2.013' for § 2.204(b)(4)?"
  assumed := "No: § 2.013(c) imposes no requirement, so `describedBy2013` has no provider \
    or instructor test."

/-- `s2204_b4With` and the example of a course finished after filing depend on this. -/
def completionAfterFiling : OpenQuestion where
  sections := [(.FA, "2.204")]
  question := "Under § 2.204(b)(4), does a course completed after the marriage license \
    application is filed (but certified to the clerk before the ceremony) count, or must \
    completion fall within the year 'before the date the marriage license application is filed'?"
  assumed := "It does not count: completion must be on or before the filing date and not more \
    than one year before it (`s2204_b4With`)."

/-- `s2003_b2`, `s2003_b` and `ageOk` (but not `age_requirements_combined`) depend on this. -/
def foreignNationOrderFiled : OpenQuestion where
  sections := [(.FA, "2.003"), (.FA, "31.007")]
  question := "Can a nonresident minor's order removing disabilities granted by a foreign \
    nation that is not a 'state' under § 101.030 be 'filed with this state under Section \
    31.007' for § 2.003(b)(2)? § 31.007(b) and its heading speak of 'another state or \
    nation', but § 31.007(a) covers removal 'in the state of the minor's residence'."
  assumed := "Yes: such an order counts once filed (`s2003_b2 = s2003_b2With true`), not \
    `s2003_b2With false`. § 2.101 still bars the license either way \
    (`foreign_nation_order_barred_either_way`)."

theorem oneExemptApplicant_settled : Settled oneExemptApplicant := sorry
theorem eightHoursRequired_settled : Settled eightHoursRequired := sorry
theorem providerNotATest_settled : Settled providerNotATest := sorry
theorem completionAfterFiling_settled : Settled completionAfterFiling := sorry
theorem foreignNationOrderFiled_settled : Settled foreignNationOrderFiled := sorry

end CaseLaw

end TxLaw.Rules.FA.MarriageAndDivorceWaitingPeriods
