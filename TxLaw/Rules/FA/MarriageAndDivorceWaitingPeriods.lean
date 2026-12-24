import TxLaw.Rules.Core

/-!
# Family Code §§ 2.003, 2.101, 2.201, 2.204, 6.702: marriage-license age, the 72-hour wait, the 90-day license, and the 60-day divorce wait

Written from the official text as downloaded (current through 2025), in three passes:

1. **Types** – the facts the sections ask about: each applicant, the course
   certificate of § 2.204(b)(4), the license, and a divorce suit.
2. **The text, clause by clause** – one definition per subdivision, named
   `s2003_a`, `s2204_b1`, `s6702_c2` … after the section and subdivision.
3. **Statements and proofs** – what follows from the text as written.

Time: the license's issuance and the ceremony are minutes (the clerk records
"the time at which the license was issued", § 2.009(c)(3)), counted so that
minute `m` falls on day `m / 1440`; `minuteOn` writes one from a `Day` and a
time of day. Every other date is a `Day` from `TxLaw.Rules.Core`. The one-year
look-back of § 2.204(b)(4) counts a calendar year, because Gov't Code
§ 311.005(12) makes a "year" 12 consecutive months.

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
violence (§ 71.004) or an "active" protective order; the other grounds for
annulment in Chapter 6 (and § 6.111's death bar as to them); the effect of a decree
rendered in violation of § 6.702(a) (it "is not subject to collateral
attack"); waiting periods "required in civil cases generally" (§ 6.702(b)).
Gov't Code § 311.014(b) is applied to the 30-day filing period of § 6.110(b), by
`s6110`, which also applies the death bar of § 6.111.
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

/-- The day one year before `d`. Gov't Code § 311.005(12): "Year" means 12
consecutive months; § 311.014(c): a count of months ends on the same
numerical day, or the last day of the month if it has fewer days. So one year
before 29 February 2028 is 28 February 2027: Core's `minusYears`. -/
def yearBefore (d : Day) : Day := minusYears d 1

example : yearBefore (date 2026 3 15) = date 2025 3 15 ∧
    yearBefore (date 2028 2 29) = date 2027 2 28 ∧
    yearBefore (date 2028 3 1) = date 2027 3 1 ∧
    yearBefore (date 2029 2 28) = date 2028 2 28 ∧
    yearBefore (date 2029 1 1) = date 2028 1 1 := by decide

theorem yearBefore_le (d : Day) : yearBefore d ≤ d := minusMonths_le d 12

/-- A premarital education course an applicant completed. § 2.013 -/
structure Course where
  /-- Length in hours. § 2.013(a): "at least eight hours" -/
  hours : Nat
  /-- § 2.013(b): "must include instruction in: (1) conflict management;" -/
  conflictManagement : Bool := true
  /-- "(2) communication skills; and" -/
  communicationSkills : Bool := true
  /-- "(3) the key components of a successful marriage." -/
  keyComponents : Bool := true
  /-- Curricula meet § 2.013(d). -/
  curriculaPerD : Bool := true
  /-- The completion date on the certificate. § 2.013(f) -/
  completed : Day
  deriving DecidableEq, Repr

/-- § 2.013(b): the course "must include instruction in" all three. -/
def Course.requiredTopics (c : Course) : Bool :=
  c.conflictManagement && c.communicationSkills && c.keyComponents

/-- How an applicant who is not a member of the armed forces "performs work
for the United States Department of Defense". § 2.204(b)(2) -/
inductive DodWork where
  /-- "as a department employee" -/
  | employee
  /-- "under a contract with the department" -/
  | underContract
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
  /-- Work the applicant performs for the U.S. Department of Defense, if any.
  § 2.204(b)(2) -/
  dodWork : Option DodWork := none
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

/-- The number of the day a minute falls on (`Day.n`). -/
def dayOf (m : Nat) : Nat := m / minutesPerDay

/-- The minute `hour`:`minute` on day `d`. -/
def minuteOn (d : Day) (hour minute : Nat := 0) : Nat := d.n * minutesPerDay + hour * 60 + minute

/-- A minute written with `minuteOn` falls on the day it names. -/
theorem dayOf_minuteOn (d : Day) (h m : Nat) (hlt : h * 60 + m < 1440) :
    dayOf (minuteOn d h m) = d.n := by
  simp only [dayOf, minuteOn, minutesPerDay]
  omega

/-- How the respondent's prosecution ended. § 6.702(c)(1) -/
inductive Disposition where
  /-- "has been finally convicted of" -/
  | finalConviction
  /-- "or received deferred adjudication for" -/
  | deferredAdjudication
  deriving DecidableEq, Repr

/-- The orders § 6.702(c)(2) names. -/
inductive OrderKind where
  /-- "a protective order under Title 4" -/
  | title4ProtectiveOrder
  /-- "a magistrate's order for emergency protection under Article 17.292,
  Code of Criminal Procedure" -/
  | magistrateEmergencyOrder
  deriving DecidableEq, Repr

/-- What § 6.702 asks about a suit for divorce. -/
structure DivorceSuit where
  /-- "the date the suit was filed". § 6.702(a) -/
  filed : Day
  /-- The respondent "has been finally convicted of or received deferred
  adjudication for" an offense: which, if either. § 6.702(c)(1) -/
  respondentDisposition : Option Disposition := none
  /-- The offense involves family violence as defined by § 71.004. § 6.702(c)(1) -/
  offenseFamilyViolence : Bool := false
  /-- Against the petitioner or a member of the petitioner's household. § 6.702(c)(1) -/
  againstPetitionerOrHousehold : Bool := false
  /-- An "active" order the petitioner has "against the respondent", if any.
  The text does not say when an order is active. § 6.702(c)(2) -/
  activeOrderAgainstRespondent : Option OrderKind := none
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

/-- Each topic of § 2.013(b) matters: an eight-hour course that leaves out
conflict management is not one "described by Section 2.013". -/
example (d : Day) : describedBy2013 { hours := 8, completed := d } = true ∧
    describedBy2013 { hours := 8, completed := d, conflictManagement := false } = false := by
  simp [describedBy2013, Course.requiredTopics]

/-- The other reading: only the "must" requirements of § 2.013(b) and (d)
(§ 2.013(c) has none). -/
def describedBy2013NoHours (c : Course) : Bool :=
  c.requiredTopics && c.curriculaPerD

/-- § 2.204(b)(1): "a member of the armed forces of the United States and on active duty". -/
def s2204_b1 (a : Applicant) : Bool := a.armedForces && a.activeDuty

/-- § 2.204(b)(2): "is not a member of the armed forces ... but performs work
for the United States Department of Defense". -/
def s2204_b2 (a : Applicant) : Bool := !a.armedForces && a.dodWork.isSome

/-- § 2.204(b)(3): "obtains a written waiver under Subsection (c)". -/
def s2204_b3 (a : Applicant) : Bool := a.waiver

/-- § 2.204(b)(4), for a given reading `desc` of "described by Section 2.013":
completes such a course and provides a certificate "indicating completion ...
not more than one year before the date the marriage license application is
filed". **A choice:** a completion date after the filing date does not count;
it is not "before" the filing date. -/
def s2204_b4With (desc : Course → Bool) (filed : Day) (a : Applicant) : Bool :=
  match a.course with
  | none => false
  | some c => desc c && a.certificateProvided
      && yearBefore filed ≤ c.completed && c.completed ≤ filed

/-- § 2.204(b)(4) on the chosen reading `describedBy2013`. -/
def s2204_b4 (filed : Day) (a : Applicant) : Bool := s2204_b4With describedBy2013 filed a

/-- § 2.204(b): "The 72-hour waiting period ... does not apply to an applicant who" meets (1)–(4). -/
def s2204_b (filed : Day) (a : Applicant) : Bool :=
  s2204_b1 a || s2204_b2 a || s2204_b3 a || s2204_b4 filed a

/-- A license: the two applicants, when the application was filed, and the
minute the license was issued. -/
structure License where
  a₁ : Applicant
  a₂ : Applicant
  /-- "the date the marriage license application is filed". § 2.204(b)(4) -/
  filed : Day
  /-- Minute of issuance (`minuteOn`). § 2.009(c)(3) -/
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

/-- § 6.110(b): "A suit may not be brought under this section after the 30th day
after the date of the marriage." The last day of that period: the 30th day after
the day of the ceremony, carried past a Saturday, Sunday or legal holiday (Gov't
Code § 311.014(b)). Civil Practice and Remedies Code § 16.072 extends a
limitations period that ends on such a day to "the next day that the county
offices are open for business", so `holiday` should also be true on a day they
are closed. -/
def s6110_b_lastDay (holiday : Holidays) (c : Nat) : Day :=
  (⟨dayOf c + 30⟩ : Day).rollPast fun x => isWeekend x || holiday x

/-- § 6.111: "a marriage subject to annulment may not be challenged in a
proceeding instituted after the death of either party". `true` = barred. `died`
is the day the first party to die did, `none` if both are living. A suit filed on
that day is not barred here: a `Day` does not say which came first. The exception,
"as provided by Subchapter C, Chapter 123, Estates Code", is for voiding a
marriage for lack of mental capacity (Estates Code §§ 123.101–123.103), so it
does not reach a § 6.110 annulment. -/
def s6111 (died : Option Day) (suit : Day) : Bool := died.any fun x => x < suit

/-- § 6.110(a)–(b): annulment of a marriage whose ceremony "took place in
violation of Section 2.204 during the 72-hour period", in a suit brought within
the time of § 6.110(b) (`s6110_b_lastDay`) and not after a party's death
(§ 6.111, `s6111`). -/
def s6110 (lifted : Bool) (t c : Nat) (suit : Day) (holiday : Holidays := noHolidays)
    (died : Option Day := none) : Bool :=
  !lifted && inWaitingPeriod t c && suit ≤ s6110_b_lastDay holiday c && !s6111 died suit

/-- § 6.702(c)(1): the respondent was finally convicted of or received
deferred adjudication for a family-violence offense "against the petitioner
or a member of the petitioner's household". -/
def s6702_c1 (s : DivorceSuit) : Bool :=
  s.respondentDisposition.isSome && s.offenseFamilyViolence && s.againstPetitionerOrHousehold

/-- § 6.702(c)(2): an active protective or emergency-protection order
"based on a finding of family violence, against the respondent because of
family violence committed during the marriage". -/
def s6702_c2 (s : DivorceSuit) : Bool :=
  s.activeOrderAgainstRespondent.isSome && s.orderOnFamilyViolenceFinding && s.violenceDuringMarriage

/-- § 6.702(c): "A waiting period is not required under Subsection (a)". -/
def s6702_c (s : DivorceSuit) : Bool := s6702_c1 s || s6702_c2 s

/-- § 6.702(a): "Except as provided by Subsection (c), the court may not grant
a divorce before the 60th day after the date the suit was filed." `true` = not barred on day `g`. -/
def s6702_a (s : DivorceSuit) (g : Day) : Bool := s6702_c s || s.filed.plus 60 ≤ g

/-- The earliest day a divorce may be granted. -/
def earliestDivorceDay (s : DivorceSuit) : Day := if s6702_c s then s.filed else s.filed.plus 60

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
   (.FA, "6.111"), (.ES, "123.101"), (.ES, "123.102"), (.ES, "123.103"), (.CP, "16.072"),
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
      s6110 (liftedBoth l) l.issuedAt (l.issuedAt + 60) (date 2026 6 11) = true :=
  ⟨{ a₁ := { age := 25 }, a₂ := { age := 25, armedForces := true, activeDuty := true },
     filed := date 2026 6 1, issuedAt := minuteOn (date 2026 6 1) 9 }, by decide⟩

/-- A § 6.110 annulment is open only where § 2.204 actually barred the ceremony. -/
theorem s6110_needs_a_barred_ceremony (lifted : Bool) (t c : Nat) (d : Day)
    (holiday : Holidays) (died : Option Day)
    (h : s6110 lifted t c d holiday died = true) : ceremonyOk lifted t c = false := by
  cases lifted <;> simp_all [s6110, ceremonyOk, s2204_a]

/-- § 6.111: no § 6.110 annulment is open to a suit filed after a party's death. -/
theorem s6110_closed_after_death (lifted : Bool) (t c : Nat) (suit x : Day)
    (holiday : Holidays) (h : x < suit) : s6110 lifted t c suit holiday (some x) = false := by
  simp [s6110, s6111, h]

/-! ### Who is exempt -/

/-- A reservist not on active duty who works for the Department of Defense
is exempt under neither (b)(1) (not "on active duty") nor (b)(2) ("is not a
member of the armed forces"), while a non-member co-worker is. -/
theorem reservist_dod_worker_not_exempt :
    s2204_b (date 2026 6 1) { age := 30, armedForces := true, dodWork := some .employee } = false ∧
    s2204_b (date 2026 6 1) { age := 30, dodWork := some .employee } = true ∧
    s2204_b (date 2026 6 1) { age := 30, dodWork := some .underContract } = true := by decide

/-- **Whether "at least eight hours" is part of the description.** An
applicant who completed a six-hour course meeting the "must" requirements of
§ 2.013(b) and (d) a month before filing, and gave the certificate to the
clerk, is exempt under § 2.204(b)(4) on one reading of "described by Section
2.013" and not on the other. -/
theorem eight_hours_two_answers :
    ∃ (filed : Day) (a : Applicant),
      s2204_b4With describedBy2013 filed a = false ∧
      s2204_b4With describedBy2013NoHours filed a = true :=
  ⟨date 2026 6 1,
   { age := 30, certificateProvided := true, course := some { hours := 6, completed := date 2026 5 1 } },
   by decide⟩

/-- An applicant who completed a qualifying course on the very day the
application is filed, and gave the certificate to the clerk, is exempt from
the 72-hour wait, whatever the date. -/
theorem same_day_course_exempts (filed : Day) (c : Course)
    (hc : describedBy2013 c = true) (hd : c.completed = filed) :
    s2204_b filed { age := 30, course := some c, certificateProvided := true } = true := by
  subst hd
  have hy : yearBefore c.completed ≤ c.completed := yearBefore_le _
  have hr : c.completed ≤ c.completed := Nat.le_refl _
  simp [s2204_b, s2204_b4, s2204_b4With, hc, hy, hr]

/-- An applicant who finished an eight-hour course on `done`; `cert` says
whether the certificate was handed to the clerk. For the examples below. -/
def graduate (done : Day) (cert : Bool := true) : Applicant :=
  { age := 30, certificateProvided := cert, course := some { hours := 8, completed := done } }

/-- The look-back to the day: filed 15 March 2026, a course finished
15 March 2025 counts and one finished 14 March 2025 does not. -/
example :
    s2204_b4 (date 2026 3 15) (graduate (date 2025 3 15)) = true ∧
    s2204_b4 (date 2026 3 15) (graduate (date 2025 3 14)) = false := by decide

/-- Filed on a leap day: one year back is 28 February 2027. -/
example :
    s2204_b4 (date 2028 2 29) (graduate (date 2027 2 28)) = true ∧
    s2204_b4 (date 2028 2 29) (graduate (date 2027 2 27)) = false := by decide

/-- A course finished after the application was filed does not count (a choice; see `s2204_b4`). -/
example : s2204_b4 (date 2026 3 15) (graduate (date 2026 3 16)) = false := by decide

/-- Completing the course without handing the certificate to the clerk does not exempt. -/
example : s2204_b4 (date 2026 3 15) (graduate (date 2026 1 15) false) = false := by decide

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
theorem divorce_two_ways_agree (s : DivorceSuit) (g : Day) (hg : s.filed ≤ g) :
    s6702_a s g = true ↔ earliestDivorceDay s ≤ g := by
  unfold s6702_a earliestDivorceDay
  cases s6702_c s <;> simp [Day.le_def, Day.plus] at hg ⊢ <;> omega

/-- Day 59 is too early; day 60 is not: filed 2 March 2026, 30 April is too
early and 1 May is not. -/
example : s6702_a { filed := date 2026 3 2 } (date 2026 4 30) = false ∧
    s6702_a { filed := date 2026 3 2 } (date 2026 5 1) = true := by
  decide

/-- Each element of (c)(2) matters: a protective order for violence before
the marriage does not remove the wait. -/
example :
    s6702_c { filed := date 2026 3 2, activeOrderAgainstRespondent := some .title4ProtectiveOrder,
              orderOnFamilyViolenceFinding := true, violenceDuringMarriage := false } = false ∧
    s6702_c { filed := date 2026 3 2, activeOrderAgainstRespondent := some .magistrateEmergencyOrder,
              orderOnFamilyViolenceFinding := true, violenceDuringMarriage := true } = true := by
  decide

/-- (c)(1) carries no "during the marriage" limit: a deferred adjudication for
family violence against the petitioner removes the wait whenever it happened. -/
example :
    earliestDivorceDay { filed := date 2026 3 2, respondentDisposition := some .deferredAdjudication,
                         offenseFamilyViolence := true, againstPetitionerOrHousehold := true }
      = date 2026 3 2 := by
  decide

/-- A marriage celebrated 1 hour after the license issued at 9:00 on 1 June
2026, with no exemption: an annulment suit on 11 June is in time under § 6.110
and § 6.702 imposes no wait on it, while a divorce filed the same day waits
until 10 August. -/
example :
    s6110 false (minuteOn (date 2026 6 1) 9) (minuteOn (date 2026 6 1) 10) (date 2026 6 11) = true ∧
    s6702_b_wait { filed := date 2026 6 11 } .annulment = 0 ∧
    earliestDivorceDay { filed := date 2026 6 11 } = date 2026 8 10 := by decide

/-- § 6.110(b): day 31 after the marriage is too late when day 30 is a working day
(Wednesday 1 July 2026). -/
example :
    s6110 false (minuteOn (date 2026 6 1) 9) (minuteOn (date 2026 6 1) 10) (date 2026 7 1) = true ∧
    s6110 false (minuteOn (date 2026 6 1) 9) (minuteOn (date 2026 6 1) 10) (date 2026 7 2) = false := by
  decide

/-- Married Thursday 4 June 2026: day 30 is Saturday 4 July, so under Gov't Code
§ 311.014(b) a suit on Monday the 6th is in time and one on the 7th is not. If the
6th is a legal holiday, the 7th is in time. -/
example :
    s6110 false (minuteOn (date 2026 6 4) 9) (minuteOn (date 2026 6 4) 10) (date 2026 7 6) = true ∧
    s6110 false (minuteOn (date 2026 6 4) 9) (minuteOn (date 2026 6 4) 10) (date 2026 7 7) = false ∧
    s6110 false (minuteOn (date 2026 6 4) 9) (minuteOn (date 2026 6 4) 10) (date 2026 7 7)
      (holiday := fun d => d == date 2026 7 6) = true := by
  decide

/-- § 6.111: married 1 June 2026, one spouse dies on the 5th. The survivor's suit
on the 11th is barred; a suit filed on the 4th, before the death, is not. -/
example :
    s6110 false (minuteOn (date 2026 6 1) 9) (minuteOn (date 2026 6 1) 10) (date 2026 6 11)
      (died := some (date 2026 6 5)) = false ∧
    s6110 false (minuteOn (date 2026 6 1) 9) (minuteOn (date 2026 6 1) 10) (date 2026 6 4)
      (died := some (date 2026 6 5)) = true := by
  decide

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
