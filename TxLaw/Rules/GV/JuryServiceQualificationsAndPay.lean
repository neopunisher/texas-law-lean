import TxLaw.Rules.Core

/-!
# Government Code §§ 62.102, 62.103, 62.106, 61.001: who may sit on a petit jury, who may decline, and the minimum daily pay

Written from the official text as downloaded (current through the 89th
Legislature, 2025), in three passes:

1. **Types** – the prospective juror, the summoning county and court, days of attendance.
2. **The text, clause by clause** – each subdivision under a name `sNNN…`:
   `s102a1` is § 62.102(a)(1), `s103b` is § 62.103(b), `s106a8` is
   § 62.106(a)(8), and `s001a2` is § 61.001(a)(2) (Chapter 61 is the only
   chapter whose section numbers start with 0 here).
3. **Statements and proofs** – what follows from the text as written.

Money is in cents (`20_00` is $20). Prior service for § 62.106(a)(6) and (a)(8)
is measured in whole calendar months back from the date the person is to
appear, because the text counts in months and years.

What is modelled: the ten qualifications of § 62.102(a) and the small-county
exception of (b); the court's power to suspend (a)(6) and (a)(10) under
§ 62.103; the nine exemptions of § 62.106(a) and the wheel-reconstitution
proviso of (b); the minimum reimbursement of § 61.001(a), the municipal-court
exclusion of (c), the per-day floor that (b) puts on a county's rate, the
parties' share under (d), and the 90-day forfeiture of (f); the state's
reimbursement to the county under § 61.0015(a).

Choices, each also written as a question for case law at the end:
* § 62.102(a)(10): days in county court and days in district court are counted
  separately, not added (`s102a10`; the other reading is `s102a10Combined`,
  and `a10_readings_differ` shows they differ).
* § 62.106(a)(6): a § 62.011 plan that uses one record "until that record is
  exhausted" specifies no period, so it has no period that "exceeds two years"
  (`longPlan`; the other reading is `longPlanIndefinite`, and
  `exhaustion_plan_readings_differ` shows they differ).
* § 62.106(a)(6): the final "and the person has served" joins the population
  test, not the "unless" clause (`s106a6`).

What the text leaves loose, stated rather than settled:
* § 61.001(b) requires the county's daily rate to be "within the minimum and
  maximum amounts prescribed by this section", but the section prescribes only
  minimums ((a)(1)–(2)); `s001b` checks the floor alone.
* Whether a county with a § 62.011 plan has a "jury wheel" that "has been
  reconstituted" for § 62.106(b): § 62.011(c) says the jury-wheel provisions
  "do not apply" in such a county, while § 62.001(h) speaks of a plan's
  deadlines for "reconstituting the wheel". The file takes
  `wheelReconstitutedSinceService` as an input and does not decide this.

Modelling note: § 61.001(d) is modelled for one juror (`s001d`); the parties'
equal shares are not computed, since the judge and parties set the increase.

Not modelled: whether a fact such as "sound mind and good moral character" is
true (an input); whether the preconditions of § 62.103 (no readers to be found;
"sparse population" making enforcement "seriously inconvenient") hold — the
suspension is an input; the census figure used for population; the calendar
boundary day of a 24-month or three-year period (inputs are whole months);
disqualification for a particular case (§ 62.105), blindness (§ 62.104), and
the § 62.109 exemption; how an exemption is claimed (§§ 62.107, 62.108); the
commissioners court's choice of different rates under § 61.001(b)(1)–(2);
§ 61.001(e); the fund into which forfeited money goes under (f)(2); the claim
and payment of the state's reimbursement under § 61.0015(b)–(e), including the
pro-rata reduction of (d) when funds run short. This is a reading aid, not
legal advice.
-/

namespace TxLaw.Rules.GV.JuryServiceQualificationsAndPay

/-! ## 1. Types -/

/-- The summoning county, and what the summoning court has done. -/
structure Venue where
  /-- Population of the summoning county. § 62.102(b), § 62.106(a)(6), (a)(8). -/
  population : Nat
  /-- The county uses a jury plan under § 62.011. § 62.106(a)(6). -/
  usesJuryPlan : Bool := false
  /-- § 62.011(b)(5): `some n` if the plan uses one record of names for a period
  of `n` months; `none` if it uses one record "until that record is exhausted".
  Read only when `usesJuryPlan`. § 62.106(a)(6). -/
  planPeriodMonths : Option Nat := none
  /-- The court has suspended the read-and-write qualification. § 62.103(a).
  Whether its precondition held is not checked. -/
  readWriteSuspended : Bool := false
  /-- The court has suspended the six-day service limit. § 62.103(b). Whether
  "the county's sparse population makes its enforcement seriously inconvenient"
  is not checked. -/
  serviceLimitSuspended : Bool := false
  deriving DecidableEq, Repr

/-- What §§ 62.102 and 62.106 ask about the person. The qualification fields
default to the qualifying answer and the exemption fields to "no", so a worked
case names only what is unusual. -/
structure Person where
  /-- Age in years. § 62.102(a)(1), § 62.106(a)(1). -/
  age : Nat
  /-- § 62.102(a)(2) -/
  usCitizen : Bool := true
  /-- Resident of this state. § 62.102(a)(3) -/
  stateResident : Bool := true
  /-- Resident of the county in which the person is to serve. § 62.102(a)(3) -/
  countyResident : Bool := true
  /-- Qualified under the constitution and laws to vote in that county.
  Eligibility, not registration: § 62.1031. § 62.102(a)(4) -/
  qualifiedVoterInCounty : Bool := true
  /-- Of sound mind and good moral character. § 62.102(a)(5) -/
  soundMindGoodCharacter : Bool := true
  /-- Able to read and write. § 62.102(a)(6) -/
  canReadWrite : Bool := true
  /-- Convicted of misdemeanor theft. § 62.102(a)(7) -/
  convictedMisdemeanorTheft : Bool := false
  /-- Convicted of a felony. § 62.102(a)(8) -/
  convictedFelony : Bool := false
  /-- Under indictment or other legal accusation for misdemeanor theft or a felony. § 62.102(a)(9) -/
  underAccusation : Bool := false
  /-- Days served as a petit juror in the county court during the preceding three months. § 62.102(a)(10) -/
  daysCountyCourt3Mo : Nat := 0
  /-- Days served as a petit juror in the district court during the preceding six months. § 62.102(a)(10) -/
  daysDistrictCourt6Mo : Nat := 0
  /-- Resident of a county contiguous to and within the same judicial district
  as the summoning county. § 62.102(b)(1) -/
  residentContiguousCounty : Bool := false
  /-- Qualified to vote in that contiguous county. § 62.102(b)(2) -/
  qualifiedVoterContiguous : Bool := false
  /-- Age of the youngest child in the person's legal custody, if any. § 62.106(a)(2) -/
  youngestChildAge : Option Nat := none
  /-- Service would leave that child without adequate supervision. § 62.106(a)(2) -/
  childWouldLackSupervision : Bool := false
  /-- Student of a public or private secondary school. § 62.106(a)(3) -/
  secondaryStudent : Bool := false
  /-- Enrolled and in actual attendance at an institution of higher education. § 62.106(a)(4) -/
  higherEdAttending : Bool := false
  /-- Officer or employee of the senate, house, or a legislative-branch agency. § 62.106(a)(5) -/
  legislativeEmployee : Bool := false
  /-- Whole months from the person's last service as a petit juror in the
  county to the date the person is to appear; `none` if never. § 62.106(a)(6), (a)(8) -/
  monthsSinceServedInCounty : Option Nat := none
  /-- Primary caretaker of a person unable to care for himself or herself. § 62.106(a)(7) -/
  primaryCaretaker : Bool := false
  /-- The county's jury wheel has been reconstituted after the person served. § 62.106(b) -/
  wheelReconstitutedSinceService : Bool := false
  /-- On active duty, deployed away from home station and out of the county of residence. § 62.106(a)(9) -/
  deployedMilitary : Bool := false
  deriving DecidableEq, Repr

/-- The courts § 61.001 names: (c) excludes municipal courts; the rest are the
courts of (b)(2)(A). -/
inductive CourtKind where
  | municipal | smallClaims | justice | constitutionalCounty | countyAtLaw | district
  deriving DecidableEq, Repr

/-- Where a juror stands under Chapter 62, Subchapter B. -/
inductive Status where
  /-- Fails § 62.102. -/
  | disqualified
  /-- Qualified, and may establish an exemption under § 62.106. -/
  | mayClaimExemption
  /-- Qualified, and no exemption applies. § 62.101: "liable for jury service". -/
  | liable
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 62.102: general qualifications -/

/-- (a)(1): "is at least 18 years of age" -/
def s102a1 (p : Person) : Bool := 18 ≤ p.age
/-- (a)(2): "is a citizen of the United States" -/
def s102a2 (p : Person) : Bool := p.usCitizen
/-- (a)(3): "a resident of this state and of the county in which the person is to serve" -/
def s102a3 (p : Person) : Bool := p.stateResident && p.countyResident
/-- (a)(4): "qualified under the constitution and laws to vote in the county" -/
def s102a4 (p : Person) : Bool := p.qualifiedVoterInCounty
/-- (a)(5): "of sound mind and good moral character" -/
def s102a5 (p : Person) : Bool := p.soundMindGoodCharacter
/-- (a)(6): "able to read and write" -/
def s102a6 (p : Person) : Bool := p.canReadWrite
/-- (a)(7): "has not been convicted of misdemeanor theft" -/
def s102a7 (p : Person) : Bool := !p.convictedMisdemeanorTheft
/-- (a)(8): "has not been convicted of a felony" -/
def s102a8 (p : Person) : Bool := !p.convictedFelony
/-- (a)(9): "not under indictment or other legal accusation for misdemeanor theft or a felony" -/
def s102a9 (p : Person) : Bool := !p.underAccusation

/-- (a)(10): "has not served as a petit juror for six days during the preceding
three months in the county court or during the preceding six months in the
district court". "For six days" is six or more: § 62.103(b) restates the
requirement as "less than six days of service".
**A choice:** the two courts are counted separately, each against its own
window; the text does not say whether days in both courts add up. -/
def s102a10 (p : Person) : Bool := p.daysCountyCourt3Mo < 6 && p.daysDistrictCourt6Mo < 6

/-- The other reading of (a)(10): six days in all, counting county-court days in
the last three months and district-court days in the last six. Not used by `qualified`. -/
def s102a10Combined (p : Person) : Bool := p.daysCountyCourt3Mo + p.daysDistrictCourt6Mo < 6

/-- (b): in "a county with a population of less than 1,000", a resident of a
contiguous county in the same judicial district, qualified to vote there, "is
not disqualified under Subsections (a)(3) and (4)". -/
def s102b (v : Venue) (p : Person) : Bool :=
  v.population < 1_000 && p.residentContiguousCounty && p.qualifiedVoterContiguous

/-- § 62.103(a): the court "may suspend the qualification ... to be able to read and write". -/
def s103a (v : Venue) (p : Person) : Bool := s102a6 p || v.readWriteSuspended

/-- § 62.103(b): the court may suspend the six-day service limit of § 62.102(a)(10). -/
def s103b (v : Venue) (p : Person) : Bool := s102a10 p || v.serviceLimitSuspended

/-- § 62.102(a), with (b) and § 62.103: "disqualified ... unless" every
subdivision is met, (a)(3)–(4) being excused by (b) and (a)(6), (a)(10) by a suspension. -/
def qualified (v : Venue) (p : Person) : Bool :=
  s102a1 p && s102a2 p && ((s102a3 p && s102a4 p) || s102b v p) && s102a5 p
    && s103a v p && s102a7 p && s102a8 p && s102a9 p && s103b v p

/-! ### § 62.106: exemptions -/

/-- Served as a petit juror in the county fewer than `n` whole months ago. -/
def servedWithin (p : Person) (n : Nat) : Bool :=
  match p.monthsSinceServedInCounty with
  | some m => m < n
  | none => false

/-- (a)(6)'s carve-out: the county "uses a jury plan under Section 62.011 and the
period authorized under Section 62.011(b)(5) exceeds two years".
**A choice:** a plan that uses one record "until that record is exhausted"
(§ 62.011(b)(5), first option) authorizes no period, so it is not a long plan. -/
def longPlan (v : Venue) : Bool :=
  v.usesJuryPlan && match v.planPeriodMonths with
    | some m => 24 < m
    | none => false

/-- The other reading of the carve-out: a plan that uses one record "until that
record is exhausted" authorizes an indefinite period, which "exceeds two years".
Not used by `s106a6`. -/
def longPlanIndefinite (v : Venue) : Bool :=
  v.usesJuryPlan && match v.planPeriodMonths with
    | some m => 24 < m
    | none => true

/-- (a)(1): "75 years of age or older" -/
def s106a1 (p : Person) : Bool := 75 ≤ p.age
/-- (a)(2): legal custody of "a child younger than 12 years of age" and service
"requires leaving the child without adequate supervision" -/
def s106a2 (p : Person) : Bool :=
  (match p.youngestChildAge with | some a => a < 12 | none => false) && p.childWouldLackSupervision
/-- (a)(3): "a student of a public or private secondary school" -/
def s106a3 (p : Person) : Bool := p.secondaryStudent
/-- (a)(4): "enrolled and in actual attendance at an institution of higher education" -/
def s106a4 (p : Person) : Bool := p.higherEdAttending
/-- (a)(5): an officer or employee of the legislative branch -/
def s106a5 (p : Person) : Bool := p.legislativeEmployee
/-- (a)(6): summoned in "a county with a population of at least 200,000, unless"
it uses a long plan, "and the person has served as a petit juror in the county
during the 24-month period preceding" the appearance date.
**A choice:** the final "and" joins the service requirement to the population
test, not to the "unless" clause. Grammatically it could attach to the
"unless" clause, but that parse would exempt everyone in a large county who had
*not* served, which the words "has served" exclude. -/
def s106a6 (v : Venue) (p : Person) : Bool :=
  200_000 ≤ v.population && !longPlan v && servedWithin p 24

/-- (a)(6) under the other reading of the carve-out (`longPlanIndefinite`). Not
used by `anyGround`. -/
def s106a6Alt (v : Venue) (p : Person) : Bool :=
  200_000 ≤ v.population && !longPlanIndefinite v && servedWithin p 24
/-- (a)(7): "the primary caretaker of a person who is unable to care for himself or herself" -/
def s106a7 (p : Person) : Bool := p.primaryCaretaker
/-- (b): "Subsection (a)(8) does not apply if the jury wheel in the county has
been reconstituted after the date the person served as a petit juror." -/
def s106b (p : Person) : Bool := p.wheelReconstitutedSinceService
/-- (a)(8): "except as provided by Subsection (b)", summoned in "a county with a
population of at least 250,000" and served as a petit juror in the county
"during the three-year period preceding" the appearance date. -/
def s106a8 (v : Venue) (p : Person) : Bool :=
  250_000 ≤ v.population && servedWithin p 36 && !s106b p
/-- (a)(9): active duty, deployed away from home station and out of the county of residence -/
def s106a9 (p : Person) : Bool := p.deployedMilitary

/-- Any ground of § 62.106(a). -/
def anyGround (v : Venue) (p : Person) : Bool :=
  s106a1 p || s106a2 p || s106a3 p || s106a4 p || s106a5 p || s106a6 v p
    || s106a7 p || s106a8 v p || s106a9 p

/-- § 62.106(a) opens "A person qualified to serve as a petit juror may
establish an exemption": the grounds are reached only after § 62.102. -/
def status (v : Venue) (p : Person) : Status :=
  if !qualified v p then .disqualified
  else if anyGround v p then .mayClaimExemption
  else .liable

/-- The two prior-service grounds together. -/
def priorServiceExempt (v : Venue) (p : Person) : Bool := s106a6 v p || s106a8 v p

/-! ### § 61.001: reimbursement of jurors -/

/-- (a)(1): "not less than $20 for the first day or fraction of the first day".
`days` counts days or fractions of days in attendance on which the person
"discharges the person's duty"; a fraction counts as a day. -/
def s001a1 (days : Nat) : Cents := if 1 ≤ days then 20_00 else 0

/-- (a)(2): "not less than $58 for each day or fraction of each day ... after the first day" -/
def s001a2 (days : Nat) : Cents := 58_00 * (days - 1)

/-- (c): "A person who reports for jury service in a municipal court is not
entitled to reimbursement under this chapter". -/
def s001c (court : CourtKind) : Bool := court == .municipal

/-- The least a person is entitled to under (a), "except as provided by Subsection (c)". -/
def minimumPay (court : CourtKind) (days : Nat) : Cents :=
  if s001c court then 0 else s001a1 days + s001a2 days

/-- The floor for one day, numbered from 0: the first day $20, every later day $58. -/
def dayFloor : Nat → Cents
  | 0 => 20_00
  | _ + 1 => 58_00

/-- The floor computed the other way: day by day. -/
def floorDayByDay : Nat → Cents
  | 0 => 0
  | n + 1 => floorDayByDay n + dayFloor n

/-- (b): the daily amounts the commissioners court sets "must be within the
minimum and maximum amounts prescribed by this section". Only minimums are
prescribed (no maximum appears in § 61.001), so only the floor is checked. -/
def s001b (firstDay laterDay : Cents) : Bool := 20_00 ≤ firstDay && 58_00 ≤ laterDay

/-- Pay at a county's own rates, for a court other than a municipal court. -/
def payAtRates (firstDay laterDay : Cents) (days : Nat) : Cents :=
  (if 1 ≤ days then firstDay else 0) + laterDay * (days - 1)

/-- (d): "The difference between the usual daily amount ... and the daily
amount ... in a specific case shall be paid, in equal amounts, by the parties".
The total the parties owe, together, for one juror over `days` days. -/
def s001d (usual increased : Cents) (days : Nat) : Cents := (increased - usual) * days

/-- (f): a check or other payment "not presented for payment or redeemed before
the 90th day after it is issued" is "forfeited and is void". `presentedOnDay`
is the day after issue it was presented, if ever. -/
def s001f (presentedOnDay : Option Nat) : Bool :=
  match presentedOnDay with
  | some d => !(d < 90)
  | none => true

/-- § 61.0015(a): the state reimburses the county $14 for the first day and $52
for each later day "for the reimbursement paid under Section 61.001(a)". -/
def stateReimbursement (court : CourtKind) (days : Nat) : Cents :=
  if s001c court then 0 else (if 1 ≤ days then 14_00 else 0) + 52_00 * (days - 1)

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.GV, "62.102"), (.GV, "62.103"), (.GV, "62.1031"), (.GV, "62.101"), (.GV, "62.106"),
   (.GV, "62.011"), (.GV, "62.001"), (.GV, "62.107"), (.GV, "62.108"),
   (.GV, "62.104"), (.GV, "62.105"), (.GV, "62.109"),
   (.GV, "61.001"), (.GV, "61.0011"), (.GV, "61.0015")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### Qualification and exemption -/

/-- Disqualification is not an exemption: § 62.106(a) is open only to "a person
qualified to serve". An 80-year-old with a felony conviction meets (a)(1) of
§ 62.106 but is disqualified, not exempt. -/
theorem felon_over_75_is_disqualified :
    s106a1 { age := 80, convictedFelony := true } = true ∧
    status { population := 50_000 } { age := 80, convictedFelony := true } = .disqualified := by
  decide

/-- The six-day limit of § 62.102(a)(10) is a qualification, not an exemption.
In a sparsely populated county of 5,000, six district-court days in the last six
months disqualify. If the court suspends the limit under § 62.103(b) (its
"sparse population" precondition is an unchecked input here), the same person
is liable to serve: recent service gives no exemption below 200,000. -/
theorem service_limit_is_qualification :
    let p : Person := { age := 40, daysDistrictCourt6Mo := 6, monthsSinceServedInCounty := some 2 }
    status { population := 5_000 } p = .disqualified ∧
    status { population := 5_000, serviceLimitSuspended := true } p = .liable := by
  decide

/-- § 62.102(b) works only below 1,000: the same non-resident, living in a
contiguous county of the same judicial district and qualified to vote there,
is qualified in a county of 999 and disqualified in a county of 1,000. -/
theorem small_county_line :
    let p : Person := { age := 30, countyResident := false, qualifiedVoterInCounty := false,
                        residentContiguousCounty := true, qualifiedVoterContiguous := true }
    qualified { population := 999 } p = true ∧ qualified { population := 1_000 } p = false := by
  decide

/-- Age bands: § 62.102 has a floor (18) and no ceiling; § 62.106(a)(1) turns
the ceiling into an option at 75. A qualified person of any age 75 or over may
claim an exemption; one of 18 through 74 with no other ground is liable. -/
theorem age_bands (v : Venue) (n : Nat) :
    status v { age := n } =
      if n < 18 then .disqualified else if 75 ≤ n then .mayClaimExemption else .liable := by
  simp only [status, qualified, anyGround, s102a1, s102a2, s102a3, s102a4, s102a5, s103a,
    s102a6, s102a7, s102a8, s102a9, s103b, s102a10, s106a1, s106a2, s106a3, s106a4, s106a5,
    s106a6, s106a7, s106a8, s106a9, servedWithin, s106b]
  by_cases h1 : n < 18
  · have : ¬ 18 ≤ n := by omega
    simp [h1, this]
  · by_cases h2 : 75 ≤ n
    · have : 18 ≤ n := by omega
      simp [h1, h2, this]
    · have : 18 ≤ n := by omega
      simp [h1, h2, this]

/-! ### The population bands of § 62.106(a)(6) and (a)(8) -/

/-- Below 200,000 neither prior-service exemption exists. -/
theorem below_200k_no_prior_service (v : Venue) (p : Person) (h : v.population < 200_000) :
    priorServiceExempt v p = false := by
  have h1 : ¬ 200_000 ≤ v.population := by omega
  have h2 : ¬ 250_000 ≤ v.population := by omega
  simp [priorServiceExempt, s106a6, s106a8, h1, h2]

/-- From 200,000 to 249,999 only (a)(6) is available. -/
theorem between_200k_and_250k_only_a6 (v : Venue) (p : Person) (h : v.population < 250_000) :
    priorServiceExempt v p = s106a6 v p := by
  have h2 : ¬ 250_000 ≤ v.population := by omega
  simp [priorServiceExempt, s106a8, h2]

/-- At 250,000 or more, (a)(6) adds nothing while the wheel has not been
reconstituted: service within 24 months is service within three years, and
(a)(8) has no long-plan carve-out. -/
theorem a6_inside_a8 (v : Venue) (p : Person) (hv : 250_000 ≤ v.population)
    (hw : p.wheelReconstitutedSinceService = false) (h : s106a6 v p = true) :
    s106a8 v p = true := by
  simp only [s106a6, s106a8, s106b, servedWithin, Bool.and_eq_true, decide_eq_true_eq] at *
  refine ⟨⟨hv, ?_⟩, by simp [hw]⟩
  obtain ⟨_, h3⟩ := h
  cases hm : p.monthsSinceServedInCounty with
  | none => simp [hm] at h3
  | some m => simp [hm] at h3 ⊢; omega

/-- § 62.106(b) does not reach (a)(6). In a county of 300,000 a juror who served
12 months ago is still exempt under (a)(6) after the wheel is reconstituted,
though (b) takes away (a)(8). -/
theorem reconstitution_leaves_a6 :
    let p : Person := { age := 40, monthsSinceServedInCounty := some 12,
                        wheelReconstitutedSinceService := true }
    s106a8 { population := 300_000 } p = false ∧ s106a6 { population := 300_000 } p = true := by
  decide

/-- At 250,000 or more, while the wheel has not been reconstituted since the
person served, the long-plan carve-out of (a)(6) changes nothing: whatever the
plan, the prior-service result is the one with no plan, because (a)(8) has no
carve-out and covers every (a)(6) case. -/
theorem long_plan_idle_at_250k_unreconstituted (v : Venue) (p : Person)
    (hv : 250_000 ≤ v.population) (hw : p.wheelReconstitutedSinceService = false) :
    priorServiceExempt v p = priorServiceExempt { v with usesJuryPlan := false } p := by
  have h2 : 200_000 ≤ v.population := by omega
  simp only [priorServiceExempt, s106a6, s106a8, s106b, longPlan, servedWithin, hw]
  cases hm : p.monthsSinceServedInCounty with
  | none => simp
  | some m =>
    by_cases h : m < 36
    · simp [h, hv]
    · have : ¬ m < 24 := by omega
      simp [h, this]

/-- Below 250,000 the carve-out decides the case: the same juror, 12 months
after serving, under a 36-month plan, has no prior-service exemption in a
county of 220,000 and has one (under (a)(8)) in a county of 260,000. -/
theorem long_plan_bites_below_250k :
    let p : Person := { age := 40, monthsSinceServedInCounty := some 12 }
    priorServiceExempt { population := 220_000, usesJuryPlan := true, planPeriodMonths := some 36 } p
      = false ∧
    priorServiceExempt { population := 260_000, usesJuryPlan := true, planPeriodMonths := some 36 } p
      = true := by
  decide

/-- At 250,000 or more the carve-out still decides the case once the wheel has
been reconstituted, because § 62.106(b) then removes (a)(8). In a county of
300,000 with a 36-month plan, a juror who served 12 months ago, the wheel
reconstituted since, has no prior-service exemption; without the plan, (a)(6)
would give one. -/
theorem long_plan_bites_after_reconstitution :
    let p : Person := { age := 40, monthsSinceServedInCounty := some 12,
                        wheelReconstitutedSinceService := true }
    priorServiceExempt { population := 300_000, usesJuryPlan := true, planPeriodMonths := some 36 } p
      = false ∧
    priorServiceExempt { population := 300_000 } p = true := by
  decide

/-- A larger county never takes a prior-service exemption away. -/
theorem prior_service_monotone_in_population (v : Venue) (p : Person) (n : Nat)
    (h : v.population ≤ n) (hx : priorServiceExempt v p = true) :
    priorServiceExempt { v with population := n } p = true := by
  simp only [priorServiceExempt, s106a6, s106a8, longPlan, Bool.or_eq_true,
    Bool.and_eq_true, decide_eq_true_eq] at *
  rcases hx with ⟨⟨h1, h2⟩, h3⟩ | ⟨⟨h1, h2⟩, h3⟩
  · exact Or.inl ⟨⟨by omega, h2⟩, h3⟩
  · exact Or.inr ⟨⟨by omega, h2⟩, h3⟩

/-- **The two readings of the (a)(6) carve-out differ for an "until exhausted"
plan.** In a county of 220,000 using such a plan, a juror who served 12 months
ago is exempt if that plan has no period (`s106a6`), and not exempt if its
indefinite period "exceeds two years" (`s106a6Alt`). -/
theorem exhaustion_plan_readings_differ :
    let v : Venue := { population := 220_000, usesJuryPlan := true, planPeriodMonths := none }
    let p : Person := { age := 40, monthsSinceServedInCounty := some 12 }
    s106a6 v p = true ∧ s106a6Alt v p = false := by
  decide

/-- **The two readings of § 62.102(a)(10) differ.** Three days in county court
and three in district court, all last month: qualified if the courts are
counted separately, disqualified if the days add up. -/
theorem a10_readings_differ :
    let p : Person := { age := 40, daysCountyCourt3Mo := 3, daysDistrictCourt6Mo := 3 }
    s102a10 p = true ∧ s102a10Combined p = false := by
  decide

/-! ### Reimbursement -/

/-- Day by day, the floor after `n + 1` days is $20 + $58 × n. -/
theorem floorDayByDay_succ (n : Nat) : floorDayByDay (n + 1) = 20_00 + 58_00 * n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    show floorDayByDay (k + 1) + dayFloor (k + 1) = 20_00 + 58_00 * (k + 1)
    rw [ih]
    show 20_00 + 58_00 * k + 58_00 = 20_00 + 58_00 * (k + 1)
    omega

/-- The floor of § 61.001(a), counted day by day, agrees with (a)(1) + (a)(2). -/
theorem floor_two_ways (days : Nat) : floorDayByDay days = s001a1 days + s001a2 days := by
  cases days with
  | zero => rfl
  | succ n =>
    rw [floorDayByDay_succ]
    simp only [s001a1, s001a2, Nat.add_sub_cancel]
    simp

/-- More days never lower the floor. -/
theorem floor_monotone (court : CourtKind) (m n : Nat) (h : m ≤ n) :
    minimumPay court m ≤ minimumPay court n := by
  have hmul : 58_00 * (m - 1) ≤ 58_00 * (n - 1) := Nat.mul_le_mul_left _ (by omega)
  unfold minimumPay s001a1 s001a2 Cents
  repeat' split
  all_goals omega

/-- Rates that meet (b) always pay at least the (a) floor. -/
theorem county_rates_meet_floor (court : CourtKind) (first later days : Cents)
    (h : s001b first later = true) : minimumPay court days ≤ payAtRates first later days := by
  simp only [s001b, Bool.and_eq_true, decide_eq_true_eq] at h
  have hmul : 58_00 * (days - 1) ≤ later * (days - 1) := Nat.mul_le_mul_right _ h.2
  have h1 : 20_00 ≤ first := h.1
  unfold minimumPay payAtRates s001a1 s001a2 Cents at *
  repeat' split
  all_goals omega

/-- With § 61.0015(a), a county that pays exactly the floor bears $6 a day:
$20 − $14 on the first day and $58 − $52 on each later one — when the
comptroller pays the claim in full (the pro-rata reduction of § 61.0015(d) is
not modelled). -/
theorem county_net_cost_at_floor (court : CourtKind) (days : Nat) (hc : court ≠ .municipal) :
    minimumPay court days - stateReimbursement court days = 6_00 * days := by
  have : s001c court = false := by cases court <;> simp_all [s001c]
  unfold minimumPay stateReimbursement s001a1 s001a2 Cents
  simp only [this, Bool.false_eq_true, ↓reduceIte]
  split
  · omega
  · omega


/-- (f): a check presented on the 89th day after issue stands; on the 90th it is void. -/
theorem f_ninety_day_line : s001f (some 89) = false ∧ s001f (some 90) = true ∧ s001f none = true := by
  decide

/-! ### Worked cases -/

-- One morning at the courthouse, not selected (§ 61.0011): $20.
example : minimumPay .district 1 = 20_00 := by decide
-- A three-day trial in county court at law: $20 + $58 + $58 = $136.
example : minimumPay .countyAtLaw 3 = 136_00 := by decide
-- A five-day trial: $252 at least; the state returns $222 to the county.
example : minimumPay .district 5 = 252_00 ∧ stateReimbursement .district 5 = 222_00 := by decide
-- (d): the judge, with the parties' agreement, raises a $58 day to $68 for a
-- three-day stretch; the parties together owe $30 for that juror.
example : s001d 58_00 68_00 3 = 30_00 := by decide
-- A parent of a 10-year-old who would be left unsupervised may claim an exemption.
example : status { population := 50_000 }
    { age := 35, youngestChildAge := some 10, childWouldLackSupervision := true }
      = .mayClaimExemption := by decide
-- A 17-year-old high school student is disqualified, not exempt.
example : status { population := 50_000 } { age := 17, secondaryStudent := true }
    = .disqualified := by decide
-- Failure to read and write, suspended by the court under § 62.103(a): liable to serve.
example : status { population := 500, readWriteSuspended := true } { age := 50, canReadWrite := false }
    = .liable := by decide
-- Served 30 months ago in a county of 300,000: exempt under (a)(8), not (a)(6).
example : s106a6 { population := 300_000 } { age := 50, monthsSinceServedInCounty := some 30 } = false ∧
    s106a8 { population := 300_000 } { age := 50, monthsSinceServedInCounty := some 30 } = true := by
  decide

/-! ### Questions for case law

Each answer above that needed a choice, written as a question the courts
settle. Proved by `sorry` on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `s102a10`, `qualified`, `status`; see `a10_readings_differ`. -/
def sixDayLimitCombined : OpenQuestion where
  sections := [(.GV, "62.102"), (.GV, "62.103")]
  question := "Under § 62.102(a)(10), are days served in the county court (preceding three \
    months) and days served in the district court (preceding six months) counted separately, \
    or added toward the six-day limit?"
  assumed := "Counted separately (`s102a10`), not added (`s102a10Combined`)."

/-- `longPlan`, `s106a6`; see `exhaustion_plan_readings_differ`. -/
def exhaustionPlanPeriod : OpenQuestion where
  sections := [(.GV, "62.106"), (.GV, "62.011")]
  question := "Under § 62.106(a)(6), does a § 62.011 jury plan that uses one record of names \
    until it is exhausted (§ 62.011(b)(5), first option) have a 'period authorized under \
    Section 62.011(b)(5)' that 'exceeds two years'?"
  assumed := "No: only a plan stating a period longer than 24 months is excepted (`longPlan`)."

/-- `s106a6`, `anyGround`, `priorServiceExempt`. -/
def a6ServiceClauseAttachment : OpenQuestion where
  sections := [(.GV, "62.106")]
  question := "In § 62.106(a)(6), does the final clause 'and the person has served as a \
    petit juror in the county during the 24-month period preceding' the appearance date join \
    the population test (so service is required for the exemption), or the 'unless' clause \
    (so it narrows only the long-plan carve-out)?"
  assumed := "It joins the population test: (a)(6) requires a county of at least 200,000, \
    no long plan, and service within 24 months (`s106a6`)."

theorem sixDayLimitCombined_settled : Settled sixDayLimitCombined := sorry
theorem exhaustionPlanPeriod_settled : Settled exhaustionPlanPeriod := sorry
theorem a6ServiceClauseAttachment_settled : Settled a6ServiceClauseAttachment := sorry

end CaseLaw

end TxLaw.Rules.GV.JuryServiceQualificationsAndPay
