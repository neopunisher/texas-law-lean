import TxLaw.Rules.Core

/-!
# Election Code §§ 11.002, 13.001, 13.143: qualified voter, eligibility to register, effective date

Written from the official text as downloaded (current through the 89th
Legislature, 2025): types, then the text clause by clause, then what follows.
Each subdivision is its own test, in a namespace named after its section
(`s11_002.a4`, `s13_001.b`, `s13_143.e`). Section 1.020 (capacity restored) and
§ 1.005(16) ("registered voter") are read in because §§ 11.002 and 13.001
cannot be applied without them.

What is modelled: the six tests of § 11.002(a) and the five of § 13.001(a);
deferred adjudication (§ 11.002(b), § 13.001(c)); applying at 17 years and 10
months (§ 13.001(b)); the effective date of § 13.143(a), early voting (b),
cancellation (c), and the weekend and holiday rule (e).

Where the text is silent it is said so, not settled quietly: (e) calls a late
application "timely" without giving the registration a date
(`e_names_no_effective_date`). Section 13.001(b) lets a person apply whom
§ 13.001(a)(1) does not yet make eligible (`b_admits_whom_a_excludes`); the
reading taken of that is marked as one.

Not modelled: § 13.143(d)–(d-2), which fix the date of submission for mail and
fax (the date is an input); what residence is (§ 1.015); the rest of § 11.001;
the registrar's approval or rejection (§§ 13.002, 13.072, 13.073); when a
conviction is "final"; which days are holidays (§ 1.006(f), an input); the
grounds of cancellation (ch. 16). This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.EL.VoterEligibility

/-! ## 1. Types -/

/-- How a felony prosecution stands. -/
inductive Outcome where
  /-- § 11.002(b), § 13.001(c): "deferred without an adjudication of guilt". -/
  | deferred
  /-- Convicted, but the conviction is not final. (a)(4) says "finally". -/
  | convictedNotFinal
  /-- "finally convicted of a felony", (a)(4). -/
  | convictedFinal
  deriving DecidableEq, Repr

/-- One felony matter and what has happened since. (a)(4) of both sections. -/
structure Felony where
  outcome : Outcome
  /-- (a)(4)(A): "fully discharged the person's sentence", every term of it. -/
  sentenceDischarged : Bool := false
  /-- (a)(4)(A): "completed a period of probation ordered by any court". -/
  probationCompleted : Bool := false
  /-- (a)(4)(B): "been pardoned". -/
  pardoned : Bool := false
  /-- (a)(4)(B): "otherwise released from the resulting disability to vote". -/
  otherwiseReleased : Bool := false
  deriving DecidableEq, Repr

/-- Judgments of a court exercising probate jurisdiction. (a)(3), § 1.020. -/
structure Capacity where
  /-- (a)(3)(A): determined by a final judgment "totally mentally incapacitated". -/
  determinedTotal : Bool := false
  /-- (a)(3)(B): "partially mentally incapacitated without the right to vote". -/
  determinedPartialNoVote : Bool := false
  /-- § 1.020(a), (b): capacity since "completely restored by a final judgment". -/
  capacityRestored : Bool := false
  /-- § 1.020(b): guardianship since "modified to include the right to vote". -/
  guardianshipModifiedToVote : Bool := false
  deriving DecidableEq, Repr

/-- A person on the day in question: the day the person offers to vote
(§ 11.001(a)(1)) or the day an application is submitted (§ 13.001(b)). -/
structure Person where
  /-- (a)(1), § 13.001(b): age in completed months. 18 years is 216; 17 years
  and 10 months is 214. -/
  ageMonths : Nat
  /-- (a)(2): "a United States citizen". -/
  citizen : Bool := true
  /-- (a)(3). -/
  capacity : Capacity := {}
  /-- (a)(4): every felony matter there has been. -/
  felonies : List Felony := []
  /-- § 11.002(a)(5): "a resident of this state". -/
  residentOfState : Bool := true
  /-- § 13.001(a)(5): resident of the county where the application is made. -/
  residentOfCounty : Bool := true
  /-- § 11.002(a)(6): "a registered voter"; § 1.005(16): "a person registered
  to vote in this state whose registration is effective". -/
  registeredVoter : Bool := false
  deriving DecidableEq, Repr

/-- An application and the registration it produces. § 13.143. Days are whole
numbers, numbered so that `d % 7 = 5` is a Saturday and `d % 7 = 6` a Sunday. -/
structure Registration where
  /-- (a): "the date the application is submitted to the registrar". -/
  submitted : Nat
  /-- (a): "the date the applicant becomes 18 years of age". -/
  turns18 : Nat
  /-- (a): "if an applicant's registration application is approved". -/
  approved : Bool := true
  /-- (c): the day the registration was "canceled under this code", if it was. -/
  canceledOn : Option Nat := none
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

namespace s1_020

/-- § 1.020(a): a person determined totally mentally incapacitated "is not
subject to a voting disability" if afterwards "the person's mental capacity has
been completely restored by a final judgment". -/
def a (c : Capacity) : Bool := c.capacityRestored

/-- § 1.020(b): for a person determined partially incapacitated without the
right to vote, "the person's guardianship has been modified to include the
right to vote or the person's mental capacity has been completely restored". -/
def b (c : Capacity) : Bool := c.guardianshipModifiedToVote || c.capacityRestored

end s1_020

namespace s11_002

/-- (a)(1): "is 18 years of age or older" -/
def a1 (p : Person) : Bool := 216 ≤ p.ageMonths

/-- (a)(2): "is a United States citizen" -/
def a2 (p : Person) : Bool := p.citizen

/-- (a)(3)(A), the words alone: not determined "totally mentally incapacitated" -/
def a3A (p : Person) : Bool := !p.capacity.determinedTotal

/-- (a)(3)(B), the words alone: nor "partially ... without the right to vote" -/
def a3B (p : Person) : Bool := !p.capacity.determinedPartialNoVote

/-- (a)(3), read with § 1.020, which lifts the "voting disability ... under
this code" of a person within (A) or (B): § 1.020(a) for (A), complete
restoration only; § 1.020(b) for (B), restoration or a guardianship "modified to
include the right to vote". Section 13.002(f), (g) pair them the same way: the
modified-guardianship statement is for a partial finding, and an applicant
found totally incapacitated, eligible "because of Section 1.020(a)", states
that capacity "has been completely restored". On the words of (a)(3) alone a
restored person "has been determined" incapacitated; § 1.020, the specific
rule, governs. -/
def a3 (p : Person) : Bool :=
  (a3A p || s1_020.a p.capacity) && (a3B p || s1_020.b p.capacity)

/-- Is this matter a final conviction for (a)(4)? "Finally" in (a)(4) leaves
out `convictedNotFinal`; (b) leaves out `deferred`: "a person is not considered
to have been finally convicted of an offense for which the criminal
proceedings are deferred without an adjudication of guilt." -/
def finallyConvicted (f : Felony) : Bool :=
  match f.outcome with
  | .deferred => false
  | .convictedNotFinal => false
  | .convictedFinal => true

/-- (a)(4)(A): "fully discharged the person's sentence, including any term of
incarceration, parole, or supervision, or completed a period of probation
ordered by any court".

**A choice:** "completed a period of probation" is read as a second way to
satisfy (A), and as the probation ordered for this conviction; the words do not
tie it to any conviction. -/
def a4A (f : Felony) : Bool := f.sentenceDischarged || f.probationCompleted

/-- (a)(4)(B): "been pardoned or otherwise released from the resulting
disability to vote" -/
def a4B (f : Felony) : Bool := f.pardoned || f.otherwiseReleased

/-- (a)(4): "has not been finally convicted of a felony or, if so convicted,
has" met (A) or (B).

**A choice:** the text speaks of "a felony" and "the person's sentence" in the
singular. With several convictions, (A) or (B) is required for each. -/
def a4 (p : Person) : Bool := p.felonies.all fun f => !finallyConvicted f || a4A f || a4B f

/-- (a)(5): "is a resident of this state" -/
def a5 (p : Person) : Bool := p.residentOfState

/-- (a)(6): "is a registered voter" -/
def a6 (p : Person) : Bool := p.registeredVoter

/-- (a): "'qualified voter' means a person who" meets (1) through (6). -/
def a (p : Person) : Bool := a1 p && a2 p && a3 p && a4 p && a5 p && a6 p

end s11_002

namespace s13_001

/-- (a)(5): "be a resident of the county in which application for registration
is made" -/
def a5 (p : Person) : Bool := p.residentOfCounty

/-- (a): "To be eligible for registration as a voter in this state, a person
must" meet (1) through (5).

**A choice:** (a)(1)–(4) and (c) repeat § 11.002(a)(1)–(4) and (b) word for
word ("be" for "is", "must have" for "has"), so they are not written out twice;
§ 1.020 is read into (3) as there (§ 13.002(f), (g) speak of an applicant
"eligible to register because of Section 1.020"). -/
def a (p : Person) : Bool :=
  s11_002.a1 p && s11_002.a2 p && s11_002.a3 p && s11_002.a4 p && a5 p

/-- (b): "on the date the registration application is submitted to the
registrar, be at least 17 years and 10 months of age and satisfy the
requirements of Subsection (a) except for age." `p` is the person on that date. -/
def b (p : Person) : Bool :=
  214 ≤ p.ageMonths && s11_002.a2 p && s11_002.a3 p && s11_002.a4 p && a5 p

end s13_001

namespace s13_143

/-- (a): "the registration becomes effective on the 30th day after the date the
application is submitted to the registrar or on the date the applicant becomes
18 years of age, whichever is later." -/
def a (r : Registration) : Nat := max (r.submitted + 30) r.turns18

/-- (c): "A registration is effective until canceled under this code."
**A choice:** it is no longer effective on the day of cancellation itself. -/
def c (r : Registration) (day : Nat) : Bool :=
  match r.canceledOn with
  | none => true
  | some k => day < k

/-- Is the registration effective on `day`, by (a) and (c) alone? -/
def effectiveOn (r : Registration) (day : Nat) : Bool := r.approved && a r ≤ day && c r day

/-- (e)'s test of a day: "a Saturday, Sunday, or legal state or national
holiday". `holidays` lists the days that are such holidays (§ 1.006(f)). -/
def eClosed (holidays : List Nat) (day : Nat) : Bool :=
  day % 7 == 5 || day % 7 == 6 || holidays.contains day

/-- (e): "the next regular business day" after `day`.

**A choice:** a regular business day is any day that is not a Saturday, Sunday,
or legal state or national holiday; the code does not define the phrase. The
search looks `within` days ahead so that it stops; `next_is_first_open` says
the bound never hides a day that is there. -/
def nextRegularBusinessDay (holidays : List Nat) (day : Nat) : (within : Nat) → Nat
  | 0 => day + 1
  | within + 1 =>
    if eClosed holidays (day + 1) then nextRegularBusinessDay holidays (day + 1) within
    else day + 1

/-- (e): "If the 30th day before the date of an election is a Saturday, Sunday,
or legal state or national holiday, an application is considered to be timely
if it is submitted to the registrar on or before the next regular business day." -/
def e (holidays : List Nat) (electionDay submitted : Nat) : Bool :=
  30 ≤ electionDay && eClosed holidays (electionDay - 30)
    && submitted ≤ nextRegularBusinessDay holidays (electionDay - 30) 14

/-- Is the registration effective on election day, by (a), (c) and (e)?

**A choice:** (a) opens "Except as provided by Subsections (b) and (e)", and (e)
says only that the application is "timely". Here a timely application meets
the 30-day limb of (a) for that election; the age limb and (c) are untouched. -/
def effectiveOnElectionDay (holidays : List Nat) (r : Registration) (electionDay : Nat) : Bool :=
  r.approved && r.turns18 ≤ electionDay
    && (r.submitted + 30 ≤ electionDay || e holidays electionDay r.submitted)
    && c r electionDay

/-- (b): "A registration is effective for purposes of early voting if it will
be effective on election day." -/
def b (holidays : List Nat) (r : Registration) (electionDay : Nat) : Bool :=
  effectiveOnElectionDay holidays r electionDay

end s13_143

/-- The person `p` on `day`, with § 11.002(a)(6) read from the registration
`r` through § 1.005(16): registered exactly when `r` is effective that day. -/
def personOn (r : Registration) (day : Nat) (p : Person) : Person :=
  { p with registeredVoter := s13_143.effectiveOn r day }

/-- `r.turns18` is `p`'s 18th birthday: `p` is 18 on `day` exactly when `day`
is on or after it. -/
abbrev birthdayAgrees (r : Registration) (day : Nat) (p : Person) : Prop :=
  216 ≤ p.ageMonths ↔ r.turns18 ≤ day

/-! ## 3. Statements and proofs -/

/-- Every section read. Only §§ 11.002, 13.001 and 13.143 are formalized, with
§ 1.020 and § 1.005(16) read into them; the rest were read for context. -/
def cites : List (Code × String) :=
  [(.EL, "11.002"), (.EL, "13.001"), (.EL, "13.143"), (.EL, "1.005"), (.EL, "1.006"),
   (.EL, "1.007"), (.EL, "1.015"), (.EL, "1.020"), (.EL, "11.001"), (.EL, "11.003"),
   (.EL, "11.004"), (.EL, "13.002"), (.EL, "13.042"), (.EL, "13.072"), (.EL, "13.073"),
   (.EL, "13.144"), (.EL, "15.025"), (.EL, "16.002"), (.EL, "16.003"), (.EL, "16.031"),
   (.EL, "82.005"), (.GV, "311.005"), (.GV, "311.014"), (.GV, "662.003"), (.CN, "6.1"),
   (.CN, "6.2")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

open s13_143

/-! ### Qualified voter and eligibility to register -/

/-- A person eligible for registration under § 13.001(a) who resides in this
state and is a registered voter is a qualified voter under § 11.002(a). -/
theorem eligible_and_registered_is_qualified (p : Person) (h : s13_001.a p = true)
    (hs : p.residentOfState = true) (hr : p.registeredVoter = true) : s11_002.a p = true := by
  simp_all [s13_001.a, s11_002.a, s11_002.a5, s11_002.a6]

/-- The other way: a qualified voter is eligible for registration in the county
where the voter resides. § 11.002 adds state residence and registration;
§ 13.001 adds the county. -/
theorem qualified_is_eligible_where_resident (p : Person) (h : s11_002.a p = true)
    (hc : p.residentOfCounty = true) : s13_001.a p = true := by
  simp_all [s13_001.a, s11_002.a, s13_001.a5]

/-- § 11.002(b), § 13.001(c): a person whose only felony matters were deferred
without an adjudication of guilt passes (a)(4), whether or not any supervision
has been completed. -/
theorem deferred_is_not_final_conviction (p : Person)
    (h : ∀ f ∈ p.felonies, f.outcome = .deferred) : s11_002.a4 p = true := by
  simp only [s11_002.a4, List.all_eq_true]
  intro f hf
  simp [s11_002.finallyConvicted, h f hf]

/-- A guardianship "modified to include the right to vote" lifts a partial
finding (§ 1.020(b)) but not a total one, for which § 1.020(a) names complete
restoration alone; § 13.002(f), (g) say the same of applicants. So such a
modification leaves a person found totally incapacitated outside (a)(3). -/
theorem modification_cures_partial_not_total :
    s11_002.a3 { ageMonths := 480, capacity :=
      { determinedPartialNoVote := true, guardianshipModifiedToVote := true } } = true ∧
    s11_002.a3 { ageMonths := 480, capacity :=
      { determinedTotal := true, guardianshipModifiedToVote := true } } = false := by
  decide

/-- § 13.001(b) is wider than (a), and wider only in age: everyone eligible for
registration may apply, and a person who may apply is eligible once 18, other
facts unchanged. -/
theorem b_differs_from_a_only_in_age (p : Person) :
    (s13_001.a p = true → s13_001.b p = true) ∧
    (s13_001.b p = true → s13_001.a { p with ageMonths := 216 } = true) := by
  constructor <;> intro h <;>
    simp_all [s13_001.a, s13_001.b, s11_002.a1, s11_002.a2, s11_002.a3, s11_002.a3A,
      s11_002.a3B, s11_002.a4, s13_001.a5]
  omega

/-- **(b) admits a person (a) does not.** At 17 years and 10 months a person is
"eligible to apply for registration" and not "eligible for registration".
Section 13.072(a)(1), (c) has the registrar approve an application that
"indicates that the applicant is eligible for registration" and reject one that
does not. **A reading:** since § 13.143(a) dates such a registration from "the
date the applicant becomes 18", the registrar is taken to ask whether the
applicant will be eligible on that date. § 13.072 is not formalized here. -/
theorem b_admits_whom_a_excludes :
    ∃ p : Person, s13_001.b p = true ∧ s13_001.a p = false :=
  ⟨{ ageMonths := 214 }, by decide⟩

/-! ### The effective date, § 13.143(a)–(c) -/

/-- "Whichever is later": a registration is effective on a day exactly when it
was approved, the 30th day after submission has come, the applicant has become
18, and it has not been canceled. -/
theorem effectiveOn_iff (r : Registration) (day : Nat) :
    effectiveOn r day = true ↔
      r.approved = true ∧ r.submitted + 30 ≤ day ∧ r.turns18 ≤ day ∧ c r day = true := by
  simp only [effectiveOn, a, Bool.and_eq_true, decide_eq_true_eq, Nat.max_le, and_assoc]

/-- The deadline counted both ways agrees. For an adult, "the 30th day after"
submission falls on or before election day exactly when the application was
submitted on or before "the 30th day before the date of an election", the day
(e) speaks of. -/
theorem adult_deadline_is_the_30th_day_before (r : Registration) (electionDay : Nat)
    (hE : 30 ≤ electionDay) (ha : r.approved = true) (h18 : r.turns18 ≤ electionDay)
    (hc : r.canceledOn = none) :
    effectiveOn r electionDay = true ↔ r.submitted ≤ electionDay - 30 := by
  rw [effectiveOn_iff]
  simp [c, ha, hc, h18]
  omega

/-- For a person whose registration is under § 13.143(a), § 11.002(a)(6) carries
the age test of (a)(1): if `p`'s registration `r` is effective on `day`, and
`r.turns18` is `p`'s 18th birthday, `p` is 18 on `day`. -/
theorem a6_carries_a1 (r : Registration) (day : Nat) (p : Person)
    (hb : birthdayAgrees r day p) (h : s11_002.a6 (personOn r day p) = true) :
    s11_002.a1 (personOn r day p) = true := by
  simp only [s11_002.a6, personOn] at h
  have h18 := ((effectiveOn_iff r day).mp h).2.2.1
  exact decide_eq_true (hb.mpr h18)

/-- **Except in early voting.** Under (b) a registration "effective on election
day" is effective for early voting, so (with § 1.005(16)) the voter counts as
registered under (a)(6) during early voting, even one who turns 18 only on
election day. Section 82.005 makes "any qualified voter" eligible for early
voting by personal appearance, and § 11.001(a)(1) asks for a qualified voter
"on the day the person offers to vote"; on an early day before the birthday,
(a)(1) alone keeps that person from being one. -/
theorem b_reaches_a_minor_and_a1_stops_it :
    (∀ (hol : List Nat) (r : Registration) (electionDay earlyDay : Nat) (p : Person),
      birthdayAgrees r earlyDay p → earlyDay < r.turns18 →
      s11_002.a { p with registeredVoter := b hol r electionDay } = false) ∧
    ∃ (r : Registration) (electionDay earlyDay : Nat) (p : Person),
      birthdayAgrees r earlyDay p ∧ earlyDay < electionDay ∧
      s11_002.a6 { p with registeredVoter := b [] r electionDay } = true ∧
      s11_002.a2 p && s11_002.a3 p && s11_002.a4 p && s11_002.a5 p := by
  refine ⟨fun hol r electionDay earlyDay p hb hlt => ?_,
    ⟨{ submitted := 0, turns18 := 60 }, 60, 50, { ageMonths := 215 }, by decide⟩⟩
  have : ¬ 216 ≤ p.ageMonths := fun h => by have := hb.mp h; omega
  simp [s11_002.a, s11_002.a1, this]

/-! ### Counting 17 years and 10 months: calendar arithmetic, not Texas text -/

/-- Days in month `m` (1 to 12), Gregorian; `leap` says February has 29. -/
def monthLength (leap : Bool) (m : Nat) : Nat :=
  if m = 2 then (if leap then 29 else 28)
  else if m = 4 ∨ m = 6 ∨ m = 9 ∨ m = 11 then 30
  else 31

/-- The month before month `m`. -/
def monthBefore (m : Nat) : Nat := if m = 1 then 12 else m - 1

/-- Days from the first day a person is "17 years and 10 months of age"
(§ 13.001(b)) to the 18th birthday, for a birthday on day `day` of `month`.

**A choice:** the text does not say how the 10 months are counted. They are
counted to the same numbered day two calendar months before the birthday month,
or that month's last day if shorter, as Government Code § 311.014(c) counts
months; a person becomes 18 on the birthday. -/
def daysFrom17y10mTo18 (leap : Bool) (month day : Nat) : Nat :=
  monthLength leap (monthBefore (monthBefore month))
    - min day (monthLength leap (monthBefore (monthBefore month)))
    + monthLength leap (monthBefore month) + day

/-- Two calendar months are never fewer than 59 days. -/
theorem two_months_are_at_least_59_days (leap : Bool) (month day : Nat)
    (hm : 1 ≤ month ∧ month ≤ 12) : 59 ≤ daysFrom17y10mTo18 leap month day := by
  have h : month = 1 ∨ month = 2 ∨ month = 3 ∨ month = 4 ∨ month = 5 ∨ month = 6 ∨ month = 7
      ∨ month = 8 ∨ month = 9 ∨ month = 10 ∨ month = 11 ∨ month = 12 := by omega
  rcases h with h | h | h | h | h | h | h | h | h | h | h | h <;> subst h <;> cases leap <;>
    simp [daysFrom17y10mTo18, monthLength, monthBefore] <;> omega

/-- The two months of § 13.001(b) are longer than the 30 days of § 13.143(a):
an application submitted on the first day (b) allows, `first`, takes effect on
the 18th birthday and no later. -/
theorem earliest_application_matures_on_the_birthday (leap : Bool) (month day first : Nat)
    (hm : 1 ≤ month ∧ month ≤ 12) :
    a { submitted := first, turns18 := first + daysFrom17y10mTo18 leap month day }
      = first + daysFrom17y10mTo18 leap month day := by
  have := two_months_are_at_least_59_days leap month day hm
  simp only [a]
  omega

/-! ### The weekend and holiday rule, § 13.143(e) -/

/-- If any business day lies within the bound, the search stops on a business
day no later than it: on the first one. -/
theorem next_is_first_open (hol : List Nat) (day within k : Nat) (hk1 : 1 ≤ k)
    (hk : k ≤ within) (ho : eClosed hol (day + k) = false) :
    eClosed hol (nextRegularBusinessDay hol day within) = false
      ∧ nextRegularBusinessDay hol day within ≤ day + k := by
  induction within generalizing day k with
  | zero => omega
  | succ w ih =>
    simp only [nextRegularBusinessDay]
    split
    · rename_i hc
      have hk2 : k ≠ 1 := by
        intro h1
        subst h1
        simp [hc] at ho
      have hi := ih (day + 1) (k - 1) (by omega) (by omega)
        (by rw [show day + 1 + (k - 1) = day + k by omega]; exact ho)
      exact ⟨hi.1, by omega⟩
    · rename_i hc
      exact ⟨by simpa using hc, by omega⟩

/-- With no holiday in the way, the business day after a Sunday is the Monday. -/
theorem after_sunday_is_monday (day : Nat) (h : day % 7 = 6) :
    nextRegularBusinessDay [] day 14 = day + 1 := by
  have ho : eClosed [] (day + 1) = false := by
    simp [eClosed]
    omega
  simp [nextRegularBusinessDay, ho]

/-- (e) changes nothing when the 30th day before the election is a business day. -/
theorem e_needs_a_closed_30th_day (hol : List Nat) (r : Registration) (electionDay : Nat)
    (ho : eClosed hol (electionDay - 30) = false) :
    effectiveOnElectionDay hol r electionDay = effectiveOn r electionDay := by
  rw [Bool.eq_iff_iff, effectiveOn_iff]
  simp [effectiveOnElectionDay, e, ho]
  constructor <;> intro h <;> simp [h]

/-- For an election held on a Tuesday the 30th day before is always a Sunday,
so (e) always applies; with no holiday on the Monday, the last day to submit is
the 29th day before the election. -/
theorem tuesday_election_deadline_is_the_monday (electionDay submitted : Nat)
    (hE : 30 ≤ electionDay) (ht : electionDay % 7 = 1) :
    e [] electionDay submitted = true ↔ submitted ≤ electionDay - 29 := by
  have hs : (electionDay - 30) % 7 = 6 := by omega
  simp [e, eClosed, hs, hE, after_sunday_is_monday _ hs]
  omega

/-- **(e) names no effective date.** An application submitted on the Monday
after a Saturday 30th day is "timely", but the 30th day after it is submitted,
the only date (a) gives, falls two days after the election. (e) does not say
on what date the registration becomes effective; `effectiveOnElectionDay`
records the reading taken. -/
theorem e_names_no_effective_date :
    ∃ (r : Registration) (electionDay : Nat),
      e [] electionDay r.submitted = true ∧ electionDay < a r ∧
      effectiveOn r electionDay = false ∧ effectiveOnElectionDay [] r electionDay = true :=
  ⟨{ submitted := 7, turns18 := 0 }, 35, by decide⟩

/-! ### Worked cases -/

-- A citizen of 30, resident and registered, with nothing against her: a qualified voter;
-- the same on deferred adjudication, supervision not finished: still qualified.
example : s11_002.a { ageMonths := 360, registeredVoter := true } = true ∧ s11_002.a
    { ageMonths := 360, registeredVoter := true, felonies := [{ outcome := .deferred }] } = true := by
  decide
-- Two final convictions, one pardoned and one still on parole: not eligible for registration.
example : s13_001.a { ageMonths := 360, felonies :=
    [{ outcome := .convictedFinal, pardoned := true }, { outcome := .convictedFinal }] } = false := by
  decide
-- 17 years 9 months: may not yet apply. 17 years 10 months: may.
example : s13_001.b { ageMonths := 213 } = false ∧ s13_001.b { ageMonths := 214 } = true := by decide
-- An adult who submits on day 10 is registered from day 40; 45 days before the
-- 18th birthday, from the birthday.
example : a { submitted := 10, turns18 := 0 } = 40 ∧ a { submitted := 10, turns18 := 55 } = 55 := by
  decide
-- The 30th day before is a Sunday and the Monday a holiday: Tuesday is timely, Wednesday is not.
example : e [7] 36 8 = true ∧ e [7] 36 9 = false := by decide
-- Canceled on day 100: no longer effective that day.
example : effectiveOn { submitted := 0, turns18 := 0, canceledOn := some 100 } 100 = false := by decide

namespace CaseLaw

/-- `s11_002.a4A` (and through it `s11_002.a4`, `s11_002.a`, `s13_001.a`, `s13_001.b`). -/
def whichProbationCounts : OpenQuestion where
  sections := [(.EL, "11.002"), (.EL, "13.001")]
  question := "Under § 11.002(a)(4)(A) and § 13.001(a)(4)(A), does 'completed a period of \
    probation ordered by any court' restore eligibility only when the probation is the one \
    ordered for the felony conviction in question, or does any completed probation suffice?"
  assumed := "It is an alternative to discharging the sentence, and means the probation \
    ordered for that conviction (`s11_002.a4A`)."

/-- `s11_002.a4` (and `s11_002.a`, `s13_001.a`, `s13_001.b`). -/
def severalConvictions : OpenQuestion where
  sections := [(.EL, "11.002"), (.EL, "13.001")]
  question := "Where a person has more than one final felony conviction, does § 11.002(a)(4) \
    (and § 13.001(a)(4)) require (A) or (B) to be met for each conviction?"
  assumed := "Yes: each final conviction must satisfy (A) or (B) (`s11_002.a4`)."

/-- `s13_143.c`, `s13_143.effectiveOn`, `s13_143.effectiveOnElectionDay`. -/
def effectiveOnCancellationDay : OpenQuestion where
  sections := [(.EL, "13.143")]
  question := "Under § 13.143(c), 'effective until canceled', is a registration still \
    effective on the day it is canceled?"
  assumed := "No: it is effective only on days before the day of cancellation (`s13_143.c`)."

/-- `s13_143.nextRegularBusinessDay`, `s13_143.e`. -/
def regularBusinessDay : OpenQuestion where
  sections := [(.EL, "13.143"), (.EL, "1.006")]
  question := "In § 13.143(e), is 'the next regular business day' simply the next day that is \
    not a Saturday, Sunday, or legal state or national holiday, or does it depend on whether \
    the registrar's office is in fact open?"
  assumed := "The next day that is not a Saturday, Sunday, or legal state or national holiday \
    (`s13_143.eClosed`, `s13_143.nextRegularBusinessDay`)."

/-- `s13_143.effectiveOnElectionDay`, `s13_143.b`; see `e_names_no_effective_date`. -/
def timelyUnderE : OpenQuestion where
  sections := [(.EL, "13.143")]
  question := "When § 13.143(e) makes an application submitted after the 30th day before an \
    election 'timely', is the registration effective for that election (and for early voting \
    under (b)), though the 30th day after submission, the date (a) gives, falls after it?"
  assumed := "Yes: a timely application under (e) meets the 30-day limb of (a) for that \
    election; the age limb of (a) and cancellation under (c) still apply \
    (`s13_143.effectiveOnElectionDay`)."

/-- `daysFrom17y10mTo18`, `two_months_are_at_least_59_days`,
`earliest_application_matures_on_the_birthday`. -/
def countingTenMonths : OpenQuestion where
  sections := [(.EL, "13.001"), (.GV, "311.014")]
  question := "How is '17 years and 10 months of age' in § 13.001(b) counted: by calendar \
    months as Gov't Code § 311.014(c) counts them, and does a person become 18 on the birthday?"
  assumed := "Calendar months counted back from the 18th birthday to the same numbered day, \
    or the shorter month's last day, as § 311.014(c) counts; a person is 18 on the birthday \
    (`daysFrom17y10mTo18`)."

/-- The reading stated with `b_admits_whom_a_excludes`. -/
def registrarAsksEligibilityWhen : OpenQuestion where
  sections := [(.EL, "13.072"), (.EL, "13.001"), (.EL, "13.143")]
  question := "For an applicant under 18 who may apply under § 13.001(b), does § 13.072(a)(1), \
    (c) ('indicates that the applicant is eligible for registration') ask whether the \
    applicant will be eligible on the date the registration takes effect under § 13.143(a)?"
  assumed := "Yes: the registrar asks about eligibility on the § 13.143(a) effective date \
    (the reading recorded at `b_admits_whom_a_excludes`)."

theorem whichProbationCounts_settled : Settled whichProbationCounts := sorry
theorem severalConvictions_settled : Settled severalConvictions := sorry
theorem effectiveOnCancellationDay_settled : Settled effectiveOnCancellationDay := sorry
theorem regularBusinessDay_settled : Settled regularBusinessDay := sorry
theorem timelyUnderE_settled : Settled timelyUnderE := sorry
theorem countingTenMonths_settled : Settled countingTenMonths := sorry
theorem registrarAsksEligibilityWhen_settled : Settled registrarAsksEligibilityWhen := sorry

end CaseLaw

end TxLaw.Rules.EL.VoterEligibility
