import TxLaw.Rules.Core

/-!
# Education Code §§ 25.085, 25.086, 25.092: compulsory attendance and the 90 percent rule

Who must attend school, who is exempt, and how much attendance a class credit
needs, written from the official text as downloaded (current through the 89th
Legislature, 2025), in three passes:

1. **Types** – the facts the three sections ask about.
2. **The text, clause by clause** – one definition per subdivision, named
   `s85_…`, `s86_…`, `s92_…` after §§ 25.085, 25.086, 25.092.
3. **Statements and proofs** – what follows from the text as written.

Ages are whole years completed. Attendance is counted in whole days.

Things the text leaves open are stated rather than settled quietly:

* § 25.092(a-3) says a serious-illness absence "may not be considered" but not
  how: the day can be dropped from the count or counted as attended, and the
  two give different answers (`a3_readings_differ`,
  `a3_reading_decides_who_needs_the_committee`). The reading is a parameter.
* § 25.085(g) says "after the third unexcused absence" without a period; (e)
  counts "in a semester" (`g_period_matters`). The reading is a parameter.
* § 25.085(e) allows revocation for "more than five absences in a semester"
  without saying which semester; any semester of the current school year is
  counted, a choice marked at `s85_e_mayRevoke` (`e_not_only_this_semester`).
* § 25.092(b) reaches students who "have not earned" credit under (a-1), where
  credit "may be given": eligibility is not treated as earning, marked at
  `s92_b` (`a1_eligible_but_not_given_may_petition`).
* § 25.085(c) lacks the "Unless specifically exempted by Section 25.086" that
  (b) and (d) carry (`c_has_no_exemption_clause`). § 25.086(a) exempts from
  "the requirements of compulsory school attendance" generally, so it is
  applied to (c) here: a choice marked at `s85_required`.
* § 25.087(d) says a student excused under the subsections it lists (not (a))
  "may not be penalized for that absence" and that a made-up day "shall be
  counted as a day of compulsory attendance". Neither is read to add a day to
  § 25.092's count, as the Attorney General read it in 2001, or to settle (a-3):
  a choice marked at `s92_a` (`made_up_days_reading_matters`).
* § 25.085(e) begins "after the person's 19th birthday"; (b) ends when the
  birthday is "reached". The birthday itself is put in (e), marked at `s85_e`.

Cross-references: the 22 references the three sections make to 18 other
sections, and the 3 to whole chapters or subchapters, all resolve on disk
(`crossRefs`, `chapterRefs`, checked by `#guard`). § 25.086(a)(9)–(11) name
three academies without a citation; each is found (§§ 96.707, 79.10, 87.505).
Outside the corpus, and unchecked: the federal Workforce Investment Act in
§ 25.086(a)(6)(B), and "another law" in § 25.086(a)(12).

Not modelled: what an excused absence is (§ 25.087), beyond counting them; the
date on which age is taken (§ 25.085 names none); § 25.085(a)'s "entire
period"; § 25.085(h) (behavior improvement plan instead of revocation) and the
§ 37.107 consequence of revocation; the contents of the physician's certificate
in § 25.086(a)(3); § 25.086(b); in § 25.092, the limit of (a) to kindergarten
through grade 12 (every student is assumed in that range), the committee's make-up,
guidelines and fee-free option ((b), (f)), immunity (c), appeals (d), and holy
days (e); enforcement (§§ 25.093–25.095, Family Code ch. 65).
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.ED.SchoolAttendance

/-! ## 1. Types -/

/-- What §§ 25.085 and 25.086 ask about a person. -/
structure Person where
  /-- Age in whole years. § 25.085(b), (e), (f); § 25.086(a)(5)–(7). -/
  age : Nat
  /-- § 25.085(b): "has previously been enrolled in first grade". -/
  previouslyInFirstGrade : Bool := false
  /-- § 25.085(c): enrolled in prekindergarten or kindergarten. -/
  enrolledPreKOrK : Bool := false
  /-- § 25.085(d), (i): "a student enrolled in a school district". -/
  enrolledInDistrict : Bool := true
  /-- § 25.085(d): eligible for or assigned to a program of (d)(1)–(5). -/
  inDProgram : Bool := false
  /-- § 25.085(e): "voluntarily enrolls in school or voluntarily attends school". -/
  voluntary : Bool := false
  /-- § 25.086(a)(1): a private or parochial school teaching good citizenship. -/
  privateSchool : Bool := false
  /-- § 25.086(a)(2): eligible for special education under § 29.003. -/
  specialEdEligible : Bool := false
  /-- § 25.086(a)(2): "cannot be appropriately served by the resident district". -/
  cannotBeServed : Bool := false
  /-- § 25.086(a)(3): a temporary, remediable condition making attendance infeasible. -/
  temporaryCondition : Bool := false
  /-- § 25.086(a)(3): holds the physician's certificate the subdivision describes. -/
  physicianCertificate : Bool := false
  /-- § 25.086(a)(4): expelled in a district outside a mandatory § 37.011 program. -/
  expelledNoJJAEP : Bool := false
  /-- § 25.086(a)(5)(A), (6): attending a high school equivalency preparation course. -/
  equivalencyCourse : Bool := false
  /-- § 25.086(a)(5)(A)(i): parent or guardian permits the course. -/
  parentPermission : Bool := false
  /-- § 25.086(a)(5)(A)(ii): "is required by court order to attend the course". -/
  courtOrderedCourse : Bool := false
  /-- § 25.086(a)(5)(A)(iii): has established a separate residence. -/
  separateResidence : Bool := false
  /-- § 25.086(a)(5)(A)(iv): "is homeless". -/
  homeless : Bool := false
  /-- § 25.086(a)(5)(B): has a high school diploma or equivalency certificate. -/
  diplomaOrCertificate : Bool := false
  /-- § 25.086(a)(6)(A): recommended for the course by a supervising public agency. -/
  agencyRecommends : Bool := false
  /-- § 25.086(a)(6)(B): enrolled in a Job Corps training program. -/
  jobCorps : Bool := false
  /-- § 25.086(a)(7): enrolled in a high school diploma program under Chapter 18. -/
  chapter18Diploma : Bool := false
  /-- § 25.086(a)(8)–(11): enrolled in one of the four named academies. -/
  academy : Bool := false
  /-- § 25.086(a)(12): "specifically exempted under another law". -/
  otherLaw : Bool := false

/-- What § 25.085(e) and (g) ask about a voluntary student's absences, all
"not excused under Section 25.087". -/
structure Absences where
  /-- (e), (g): unexcused absences so far this semester. -/
  thisSemester : Nat
  /-- (e): the most unexcused absences in any one earlier semester of the
  current school year. -/
  earlierSemesterMax : Nat := 0
  /-- (g): all unexcused absences in earlier semesters of the current school year. -/
  earlierThisYear : Nat := 0
  /-- (g): all unexcused absences in earlier school years since enrollment. -/
  earlierYears : Nat := 0
  /-- (e): the person is "physically present at school" on the day in question. -/
  presentToday : Bool := false

/-- The record makes sense: one earlier semester holds no more than all of them. -/
def Absences.consistent (a : Absences) : Bool := a.earlierSemesterMax ≤ a.earlierThisYear

/-- Periods § 25.085(g)'s "third unexcused absence" could be counted over. The
text names none; the letter's own wording speaks of "a semester", the
revocation it warns of runs "for the remainder of the school year", and the
words alone also allow counting since enrollment. -/
inductive GPeriod where
  | semester | schoolYear | sinceEnrollment
  deriving DecidableEq, Repr

/-- What § 25.092 asks about a student and a class. -/
structure Record where
  /-- (a): "the days the class is offered". -/
  offered : Nat
  /-- (a): days the student "is in attendance". A day excused under § 25.087 is
  not one of them, made up or not (the choice at `s92_a`). -/
  attended : Nat
  /-- (a-3): absences excused under § 25.087(b)(3) (serious or life-threatening
  illness); not among `attended`. -/
  illnessAbsences : Nat := 0
  /-- (a-1): the student "completes a plan approved by the school's principal". -/
  planCompleted : Bool := false
  /-- (a-1): "under the jurisdiction of a court in a criminal or juvenile justice proceeding". -/
  underCourt : Bool := false
  /-- (a-1): "the consent of the judge presiding over the student's case". -/
  judgeConsents : Bool := false
  /-- (a-1), (b): credit or a final grade was in fact given under (a-1), which
  says only that it "may be given". -/
  a1CreditGiven : Bool := false
  /-- (a-2): receives credit by examination under § 28.023. -/
  creditByExam : Bool := false

/-- The record makes sense: days attended and illness absences are distinct
days among those offered. The definitions below do not need it except where
a theorem says so; `offered - illnessAbsences` truncates at zero. -/
def Record.consistent (sr : Record) : Bool := sr.attended + sr.illnessAbsences ≤ sr.offered

/-- Two ways not to "consider" an absence under § 25.092(a-3). -/
inductive A3Reading where
  /-- The day leaves the count: neither attended nor offered. -/
  | dayDropped
  /-- The day counts as attended. -/
  | countedPresent
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 25.086(a): exemptions -/

/-- § 25.086(a)(1): "attends a private or parochial school that includes in its
course a study of good citizenship". -/
def s86_a1 (p : Person) : Bool := p.privateSchool

/-- § 25.086(a)(2): eligible for special education under § 29.003 "and cannot
be appropriately served by the resident district". -/
def s86_a2 (p : Person) : Bool := p.specialEdEligible && p.cannotBeServed

/-- § 25.086(a)(3): a temporary, remediable condition that makes attendance
infeasible "and holds a certificate from a qualified physician". -/
def s86_a3 (p : Person) : Bool := p.temporaryCondition && p.physicianCertificate

/-- § 25.086(a)(4): expelled "in a school district that does not participate
in a mandatory juvenile justice alternative education program". -/
def s86_a4 (p : Person) : Bool := p.expelledNoJJAEP

/-- § 25.086(a)(5)(A): "is attending a course of instruction to prepare for the
high school equivalency examination, and" one of (i)–(iv). -/
def s86_a5A (p : Person) : Bool :=
  p.equivalencyCourse &&
    (p.parentPermission || p.courtOrderedCourse || p.separateResidence || p.homeless)

/-- § 25.086(a)(5)(B): "has received a high school diploma or high school
equivalency certificate". -/
def s86_a5B (p : Person) : Bool := p.diplomaOrCertificate

/-- § 25.086(a)(5): "is at least 17 years of age and" (A) or (B). The age
governs both paragraphs. -/
def s86_a5 (p : Person) : Bool := 17 ≤ p.age && (s86_a5A p || s86_a5B p)

/-- § 25.086(a)(6): "is at least 16 years of age and is attending" the
equivalency course, "if" (A) a supervising agency recommends it or (B) the
child is in a Job Corps training program. -/
def s86_a6 (p : Person) : Bool :=
  16 ≤ p.age && p.equivalencyCourse && (p.agencyRecommends || p.jobCorps)

/-- § 25.086(a)(7): "is at least 16 years of age and is enrolled in a high
school diploma program under Chapter 18". -/
def s86_a7 (p : Person) : Bool := 16 ≤ p.age && p.chapter18Diploma

/-- § 25.086(a): "A child is exempt from the requirements of compulsory school
attendance if the child" meets any of (1)–(12). -/
def s86_a (p : Person) : Bool :=
  s86_a1 p || s86_a2 p || s86_a3 p || s86_a4 p || s86_a5 p || s86_a6 p || s86_a7 p ||
    p.academy || p.otherLaw

/-! ### § 25.085: who must attend -/

/-- § 25.085(b): "Unless specifically exempted by Section 25.086, a child who
is at least six years of age, or who is younger than six years of age and has
previously been enrolled in first grade, and who has not yet reached the
child's 19th birthday shall attend school." -/
def s85_b (p : Person) : Bool :=
  !s86_a p && (6 ≤ p.age || (p.age < 6 && p.previouslyInFirstGrade)) && p.age < 19

/-- § 25.085(c): "On enrollment in prekindergarten or kindergarten, a child
shall attend school." The subsection as written: no age and no exemption. -/
def s85_c (p : Person) : Bool := p.enrolledPreKOrK

/-- § 25.085(d): "Unless specifically exempted by Section 25.086, a student
enrolled in a school district must attend" the programs of (1)–(5). -/
def s85_d (p : Person) : Bool := !s86_a p && p.enrolledInDistrict && p.inDProgram

/-- § 25.085(e), first sentence: "A person who voluntarily enrolls in school or
voluntarily attends school after the person's 19th birthday shall attend
school each school day".

**A choice:** with ages in whole years, "after the person's 19th birthday" is
read as age 19 or more, which puts the birthday itself in (e). (b) stops when
the birthday is "reached", so on the other reading that one day is in neither.
§ 25.086 exempts "a child" and (e) does not mention it; it is not applied here. -/
def s85_e (p : Person) : Bool := 19 ≤ p.age && p.voluntary

/-- § 25.085(e), second sentence: the district "may revoke for the remainder of
the school year the enrollment of a person who has more than five absences in a
semester that are not excused under Section 25.087, except ... on a day on
which the person is physically present at school." The warning letter of (g)
is not among the conditions (e) states.

**A choice:** "a semester" is any semester of the current school year, this one
or an earlier one. The text does not limit it to the current semester; it is
limited to the current school year because the revocation runs "for the
remainder of the school year" (`e_not_only_this_semester`). -/
def s85_e_mayRevoke (p : Person) (a : Absences) : Bool :=
  s85_e p && (5 < a.thisSemester || 5 < a.earlierSemesterMax) && !a.presentToday

/-- § 25.085(f): a board policy may require "a person described by Subsection
(e) who is under 21 years of age to attend school until the end of the school
year." Whom such a policy can reach. -/
def s85_f (p : Person) : Bool := s85_e p && p.age < 21

/-- § 25.085(g): "After the third unexcused absence of a person described by
Subsection (e), a school district shall issue a warning letter". Is the letter
due? The period the three absences are counted over is the parameter `r`. -/
def s85_g (r : GPeriod) (p : Person) (a : Absences) : Bool :=
  s85_e p && 3 ≤ (match r with
    | .semester => a.thisSemester
    | .schoolYear => a.thisSemester + a.earlierThisYear
    | .sinceEnrollment => a.thisSemester + a.earlierThisYear + a.earlierYears)

/-- § 25.085(i): "Notwithstanding any other provision of this section, a
student enrolled in a school district is not required to attend school for any
additional instructional days described by Section 48.0051." -/
def s85_i (p : Person) (additionalDay : Bool) : Bool := p.enrolledInDistrict && additionalDay

/-- "Required to attend school under this section", § 25.085(a): (b), (c) or (e).
(d) is a duty to attend particular programs and is kept separate.

**A choice:** § 25.086 is applied to (c) although (c), unlike (b) and (d), does
not say "Unless specifically exempted by Section 25.086". § 25.086(a) exempts
"from the requirements of compulsory school attendance" in its own words, and
(c) is one of them. -/
def s85_required (p : Person) : Bool := s85_b p || (s85_c p && !s86_a p) || s85_e p

/-- Required to attend on a given day: (a) with the exception in (i). -/
def s85_requiredOn (p : Person) (additionalDay : Bool) : Bool :=
  s85_required p && !s85_i p additionalDay

/-! ### § 25.092: attendance for credit -/

/-- "At least `pct` percent of the days": `x` is (days attended, days offered).

**A choice:** whole days. The text counts "days the class is offered"; a day
attended in part is not modelled. The comparison is exact, and
`a_in_whole_days` shows it is the same test as a day count rounded up.

**A choice:** a class offered on no days is met at every percentage
(`0 ≤ 100 * attended`). The text does not address it; nothing turns on it in
practice, but it also means that under `.dayDropped` a student whose every
offered day was a § 25.087(b)(3) absence meets (a) with no day attended. -/
def pctAtLeast (pct : Nat) (x : Nat × Nat) : Bool := pct * x.2 ≤ 100 * x.1

/-- § 25.092(a-3): an absence excused under § 25.087(b)(3) "may not be
considered in determining whether the student has satisfied the attendance
requirement under Subsection (a) or (a-1)". The (attended, offered) pair that
(a) and (a-1) then look at, under each reading. The text does not choose.
§ 25.087(d) reaches (b)(3) absences. Its "shall be counted as if the student
attended school" is only "for purposes of calculating the average daily
attendance". But it also says the student "may not be penalized for that
absence" and, "If the student satisfactorily completes the school work, the day
of absence shall be counted as a day of compulsory attendance", and neither is
so limited. Both can be argued for `.countedPresent`; neither is read here to
settle (a-3), whether or not the work is made up (the choice at `s92_a`). -/
def s92_a3 (r : A3Reading) (sr : Record) : Nat × Nat :=
  match r with
  | .dayDropped => (sr.attended, sr.offered - sr.illnessAbsences)
  | .countedPresent => (sr.attended + sr.illnessAbsences, sr.offered)

/-- § 25.092(a): no credit or final grade "unless the student is in attendance
for at least 90 percent of the days the class is offered."

**A choice:** a day excused under § 25.087 is not a day "in attendance", even
when the school work is made up, although § 25.087(d) says the student "may not
be penalized for that absence" and the day "shall be counted as a day of
compulsory attendance". Those words are read not to reach this count, which
makes no allowance for excused absences (Tex. Att'y Gen. Op. No. JC-0398
(2001), `CaseLaw.madeUpExcusedDay_ag`); (a-3) then takes out (b)(3) days only.
The other reading is `s92_madeUpCounted`. § 25.092(e), which saves § 25.087(b)'s
provision on religious holy days, is not modelled. -/
def s92_a (r : A3Reading) (sr : Record) : Bool := pctAtLeast 90 (s92_a3 r sr)

/-- The other reading of § 25.087(d) at `s92_a`: `n` days excused under the
subsections (d) lists (not (a)), other than (b)(3) days, whose school work was
made up count as days attended. -/
def s92_madeUpCounted (n : Nat) (sr : Record) : Record := { sr with attended := sr.attended + n }

/-- § 25.092(a-1), the band: "at least 75 percent but less than 90 percent of
the days a class is offered". -/
def s92_a1_band (r : A3Reading) (sr : Record) : Bool :=
  pctAtLeast 75 (s92_a3 r sr) && !pctAtLeast 90 (s92_a3 r sr)

/-- § 25.092(a-1): in the band, credit may be given "if the student completes a
plan approved by the school's principal"; a student under a court's
jurisdiction "may not receive credit or a final grade under this subsection
without the consent of the judge". -/
def s92_a1 (r : A3Reading) (sr : Record) : Bool :=
  s92_a1_band r sr && sr.planCompleted && (!sr.underCourt || sr.judgeConsents)

/-- § 25.092(a-2): "Subsection (a) does not apply to a student who receives
credit by examination for a class as provided by Section 28.023." -/
def s92_a2 (sr : Record) : Bool := sr.creditByExam

/-- Credit actually given under (a-1): the student qualifies and the school
in fact gives it. -/
def s92_a1_given (r : A3Reading) (sr : Record) : Bool := s92_a1 r sr && sr.a1CreditGiven

/-- § 25.092(b): committees hear petitions "by students who are in attendance
fewer than the number of days required under Subsection (a) and have not
earned class credit or a final grade under Subsection (a-1)".

**A choice:** "earned ... under Subsection (a-1)" is read as credit actually
given under (a-1), not mere eligibility, because (a-1) says credit "may be
given". A student who qualified under (a-1) but was not given credit can still
petition (`a1_eligible_but_not_given_may_petition`). -/
def s92_b (r : A3Reading) (sr : Record) : Bool := !s92_a r sr && !s92_a1_given r sr

/-- May credit or a final grade be given? (a) "Except as provided by this
section": met outright, or through (a-1), (a-2), or a committee that gives
credit "because of extenuating circumstances" under (b). -/
def creditMayBeGiven (r : A3Reading) (sr : Record) (committeeGives : Bool) : Bool :=
  s92_a r sr || s92_a1 r sr || s92_a2 sr || (s92_b r sr && committeeGives)

/-- Fewest whole days that are "at least 90 percent" of the days offered. -/
def minDays90 (offered : Nat) : Nat := (90 * offered + 99) / 100

/-- Fewest whole days that are "at least 75 percent" of the days offered. -/
def minDays75 (offered : Nat) : Nat := (75 * offered + 99) / 100

/-! ## 3. Statements and proofs -/

/-! ### §§ 25.085–25.086 -/

/-- Below 16 none of the age-based exemptions (a)(5)–(7) applies. -/
theorem no_age_exemption_under_16 (p : Person) (h : p.age < 16) :
    s86_a5 p = false ∧ s86_a6 p = false ∧ s86_a7 p = false := by
  simp [s86_a5, s86_a6, s86_a7]
  omega

/-- At 16 the only age-based exemptions run through a listed program: the
equivalency course on an agency's recommendation or with Job Corps, (a)(6), or
a Chapter 18 diploma program, (a)(7). -/
theorem sixteen_needs_a_listed_program (p : Person) (h : p.age = 16)
    (hx : (s86_a5 p || s86_a6 p || s86_a7 p) = true) :
    (p.equivalencyCourse = true ∧ (p.agencyRecommends = true ∨ p.jobCorps = true))
      ∨ p.chapter18Diploma = true := by
  simp [s86_a5, s86_a6, s86_a7, h] at hx
  omega

/-- (a)(5)(B) sits under "is at least 17 years of age and": before 17 a diploma
or equivalency certificate changes nothing in § 25.086(a). -/
theorem diploma_before_17_changes_nothing (p : Person) (h : p.age < 17) :
    s86_a { p with diplomaOrCertificate := true }
      = s86_a { p with diplomaOrCertificate := false } := by
  have h' : ¬ 17 ≤ p.age := by omega
  simp [s86_a, s86_a1, s86_a2, s86_a3, s86_a4, s86_a5, s86_a5A, s86_a5B, s86_a6, s86_a7, h']

/-- So a 16-year-old who has already graduated is still within (b), unless
some other subdivision or "another law" (a)(12) exempts the child. At 17 the
same child is exempt. -/
theorem graduate_at_16_still_within_b :
    s85_b { age := 16, diplomaOrCertificate := true } = true ∧
    s85_b { age := 17, diplomaOrCertificate := true } = false := by decide

/-- A court order to attend the equivalency course exempts at 17, (a)(5)(A)(ii),
but not at 16: (a)(6)(A) asks for an agency's recommendation, not an order. -/
theorem court_order_alone_exempts_only_from_17 :
    s86_a { age := 16, equivalencyCourse := true, courtOrderedCourse := true } = false ∧
    s86_a { age := 17, equivalencyCourse := true, courtOrderedCourse := true } = true := by
  decide

/-- An exemption under § 25.086(a) is never lost by growing older, other facts
held fixed. -/
theorem exemption_survives_birthdays (p : Person) (n : Nat) (h : p.age ≤ n)
    (hx : s86_a p = true) : s86_a { p with age := n } = true := by
  simp [s86_a, s86_a1, s86_a2, s86_a3, s86_a4, s86_a5, s86_a5A, s86_a5B, s86_a6, s86_a7]
    at hx ⊢
  grind

/-- A check on the choice at `s85_e`, not a finding about the text: with ages
in whole years, (b) is "age < 19" and (e) is "19 ≤ age", so the two never both
apply, and a non-exempt person of six or more who, if 19 or older, is in
school voluntarily falls under one of them. Both halves hold because of that
encoding. Whether the birthday day itself falls in neither (b) nor (e) cannot
be asked with whole-year ages; it is recorded as a choice at `s85_e`. -/
theorem b_e_boundary_on_whole_years (p : Person) :
    (s85_b p && s85_e p) = false ∧
    (6 ≤ p.age → s86_a p = false → (19 ≤ p.age → p.voluntary = true) →
      s85_b p = true ∨ s85_e p = true) := by
  refine ⟨by simp [s85_b, s85_e]; omega, fun h6 hx hv => ?_⟩
  by_cases h19 : 19 ≤ p.age <;> simp_all [s85_b, s85_e] <;> omega

/-- **(c) has no exemption clause.** A five-year-old enrolled in kindergarten
who holds the physician's certificate of § 25.086(a)(3) "shall attend school"
by (c) read alone, and is exempt by § 25.086(a). `s85_required` follows
§ 25.086. -/
theorem c_has_no_exemption_clause :
    ∃ p : Person, s85_c p = true ∧ s86_a p = true ∧ s85_required p = false :=
  ⟨{ age := 5, enrolledPreKOrK := true, temporaryCondition := true,
     physicianCertificate := true }, by decide⟩

/-- Whenever (e) lets the district revoke, the warning letter of (g) is due on
the school-year and since-enrollment readings of (g). (On the semester reading
the letter may belong to an earlier semester: `e_not_only_this_semester`.) -/
theorem revocable_means_letter_due (r : GPeriod) (hr : r ≠ .semester) (p : Person)
    (a : Absences) (hc : a.consistent = true) (h : s85_e_mayRevoke p a = true) :
    s85_g r p a = true := by
  cases r <;> simp_all [Absences.consistent, s85_e_mayRevoke, s85_g] <;> omega

/-- **(e) does not say which semester.** Six unexcused absences in the fall and
none yet in the spring: on the reading chosen at `s85_e_mayRevoke` the district
may revoke in the spring, although this semester's count is under six and (g)'s
letter, counted by the semester, is not due this semester. -/
theorem e_not_only_this_semester :
    ∃ (p : Person) (a : Absences), a.consistent = true ∧
      s85_e_mayRevoke p a = true ∧ a.thisSemester ≤ 5 ∧ s85_g .semester p a = false :=
  ⟨{ age := 19, voluntary := true },
   { thisSemester := 0, earlierSemesterMax := 6, earlierThisYear := 6 }, by decide⟩

/-- **(g) does not say over what period the "third unexcused absence" is
counted.** Two unexcused absences in the fall and one in the spring: the
letter is due if the school year is meant, not if the semester is, which is
the period (e) and the letter's own wording use. Likewise three absences in an
earlier school year and none this year: due if counted since enrollment, not if
counted by the school year. -/
theorem g_period_matters :
    (∃ (p : Person) (a : Absences),
      s85_g .schoolYear p a = true ∧ s85_g .semester p a = false) ∧
    (∃ (p : Person) (a : Absences),
      s85_g .sinceEnrollment p a = true ∧ s85_g .schoolYear p a = false) :=
  ⟨⟨{ age := 19, voluntary := true }, { thisSemester := 1, earlierThisYear := 2 }, by decide⟩,
   ⟨{ age := 20, voluntary := true }, { thisSemester := 0, earlierYears := 3 }, by decide⟩⟩

/-! ### § 25.092 -/

/-- The text names two bands, (a) and (a-1). What is left over is exactly
attendance below 75 percent: the three bands partition every count of days,
and the (a) band lies wholly above 75 percent. -/
theorem bands_partition (attended offered : Nat) :
    let x := (attended, offered)
    (pctAtLeast 90 x = true ∧ 100 * attended ≥ 75 * offered) ∨
    (pctAtLeast 90 x = false ∧ pctAtLeast 75 x = true) ∨
    (pctAtLeast 90 x = false ∧ pctAtLeast 75 x = false ∧ 100 * attended < 75 * offered) := by
  simp [pctAtLeast]
  omega

/-- Who may petition the committee under (b): everyone below 75 percent, and
those in the 75–90 band who have no completed plan, lack the judge's consent,
or were not in fact given credit under (a-1) (the choice at `s92_b`). -/
theorem b_reaches_two_groups (r : A3Reading) (sr : Record) :
    s92_b r sr = true ↔
      pctAtLeast 75 (s92_a3 r sr) = false ∨
      (s92_a1_band r sr = true ∧
        (sr.planCompleted = false ∨ (sr.underCourt = true ∧ sr.judgeConsents = false) ∨
          sr.a1CreditGiven = false)) := by
  cases h90 : pctAtLeast 90 (s92_a3 r sr) <;> cases h75 : pctAtLeast 75 (s92_a3 r sr) <;>
    cases hp : sr.planCompleted <;> cases hc : sr.underCourt <;>
    cases hj : sr.judgeConsents <;> cases hg : sr.a1CreditGiven <;>
    simp_all [s92_b, s92_a, s92_a1_given, s92_a1, s92_a1_band, pctAtLeast] <;> omega

/-- A student at 80 percent with a completed plan qualifies under (a-1), but
(a-1) only says credit "may be given". If the school does not give it, the
student has not "earned" credit under (a-1) and may petition under (b). -/
theorem a1_eligible_but_not_given_may_petition :
    let sr : Record := { offered := 100, attended := 80, planCompleted := true }
    s92_a1 .dayDropped sr = true ∧ s92_b .dayDropped sr = true ∧
      s92_b .dayDropped { sr with a1CreditGiven := true } = false := by decide

/-- Below 75 percent the committee is the only route short of (a-2). -/
theorem below_75_only_by_committee (r : A3Reading) (sr : Record)
    (h : pctAtLeast 75 (s92_a3 r sr) = false) (hx : sr.creditByExam = false) :
    creditMayBeGiven r sr false = false ∧ s92_b r sr = true := by
  simp [creditMayBeGiven, s92_b, s92_a, s92_a1_given, s92_a1, s92_a1_band, s92_a2, hx,
    pctAtLeast] at h ⊢
  omega

/-- The judge's consent is required only for credit "under this subsection"
(a-1). A student under a court's jurisdiction at 80 percent with a completed
plan and no consent gets nothing under (a-1) but may still petition under (b),
and a committee may give credit without the judge. -/
theorem judge_consent_is_only_for_a1 :
    let sr : Record := { offered := 100, attended := 80, planCompleted := true,
                          underCourt := true }
    s92_a1 .dayDropped sr = false ∧ s92_b .dayDropped sr = true ∧
      creditMayBeGiven .dayDropped sr true = true := by decide

/-- (a) in whole days: "at least 90 percent" of the days offered is the count
rounded up, and likewise 75 percent. -/
theorem a_in_whole_days (attended offered : Nat) :
    (pctAtLeast 90 (attended, offered) = true ↔ minDays90 offered ≤ attended) ∧
    (pctAtLeast 75 (attended, offered) = true ↔ minDays75 offered ≤ attended) := by
  simp [pctAtLeast, minDays90, minDays75]
  omega

/-- Either percentage test is met at least as well by more days attended. -/
theorem pctAtLeast_more_days (pct : Nat) (r : A3Reading) (sr : Record) (n : Nat)
    (h : sr.attended ≤ n) (hx : pctAtLeast pct (s92_a3 r sr) = true) :
    pctAtLeast pct (s92_a3 r { sr with attended := n }) = true := by
  cases r <;> simp only [pctAtLeast, s92_a3] at hx ⊢ <;> apply decide_eq_true
  · exact Nat.le_trans (of_decide_eq_true hx) (Nat.mul_le_mul_left 100 h)
  · exact Nat.le_trans (of_decide_eq_true hx)
      (Nat.mul_le_mul_left 100 (Nat.add_le_add_right h _))

/-- More days attended never moves a student off a route to credit that needs
no committee, other facts held fixed. -/
theorem more_attendance_never_hurts (r : A3Reading) (sr : Record) (n : Nat)
    (h : sr.attended ≤ n) (hx : (s92_a r sr || s92_a1 r sr) = true) :
    (s92_a r { sr with attended := n } || s92_a1 r { sr with attended := n }) = true := by
  have k90 := pctAtLeast_more_days 90 r sr n h
  have k75 := pctAtLeast_more_days 75 r sr n h
  simp only [s92_a, s92_a1, s92_a1_band] at hx ⊢
  generalize pctAtLeast 90 (s92_a3 r sr) = a at hx k90
  generalize pctAtLeast 75 (s92_a3 r sr) = b at hx k75
  generalize pctAtLeast 90 (s92_a3 r { sr with attended := n }) = c at k90 ⊢
  generalize pctAtLeast 75 (s92_a3 r { sr with attended := n }) = d at k75 ⊢
  cases a <;> cases b <;> cases c <;> cases d <;> simp_all

/-- Counting the day as attended is never the stricter reading of (a-3). -/
theorem a3_counted_present_never_stricter (sr : Record) :
    (s92_a .dayDropped sr = true → s92_a .countedPresent sr = true) ∧
    (pctAtLeast 75 (s92_a3 .dayDropped sr) = true →
      pctAtLeast 75 (s92_a3 .countedPresent sr) = true) := by
  simp only [s92_a, s92_a3, pctAtLeast]
  constructor <;> intro h <;> apply decide_eq_true <;> have h' := of_decide_eq_true h <;> omega

/-- **(a-3) does not say how the absence is left out, and it matters.** A class
offered 100 days; the student attends 86 and misses 4 for a serious illness.
Counted as attended, that is 90 of 100: (a) is met. Dropped from the count, it
is 86 of 96, under 90 percent: (a) is not. -/
theorem a3_readings_differ :
    ∃ sr : Record, s92_a .countedPresent sr = true ∧ s92_a .dayDropped sr = false :=
  ⟨{ offered := 100, attended := 86, illnessAbsences := 4 }, by decide⟩

/-- The same at the lower line: 71 days attended and 4 illness absences out of
100, with a completed plan. One reading gives credit under (a-1); the other
leaves the student below 75 percent, to the committee. -/
theorem a3_reading_decides_who_needs_the_committee :
    ∃ sr : Record, s92_a1 .countedPresent sr = true ∧
      pctAtLeast 75 (s92_a3 .dayDropped sr) = false ∧ s92_b .dayDropped sr = true :=
  ⟨{ offered := 100, attended := 71, illnessAbsences := 4, planCompleted := true }, by decide⟩

/-- **Whether a made-up excused day counts decides credit.** A class offered 100
days; the student attends 86, is excused for 4 more to visit a parent home from
deployment (§ 25.087(b-4)) and makes up the work. On the chosen reading that is
86 of 100: (a) is not met. Counted as attended, it is 90 of 100: (a) is met. -/
theorem made_up_days_reading_matters :
    let sr : Record := { offered := 100, attended := 86 }
    s92_a .dayDropped sr = false ∧ s92_a .dayDropped (s92_madeUpCounted 4 sr) = true := by
  decide

/-! ### Cross-references and citations -/

/-- Every reference the three sections make to another section: where it is
made, then the section pointed to. -/
def crossRefs : List (String × Code × String) :=
  [("25.085(b)", .ED, "25.086"), ("25.085(d)", .ED, "25.086"),
   ("25.085(d)(1)", .ED, "29.084"), ("25.085(d)(2)", .ED, "28.0064"),
   ("25.085(d)(3)", .ED, "28.0211"), ("25.085(d)(4)", .ED, "29.086"),
   ("25.085(d)(5)", .ED, "37.008"), ("25.085(d)(5)", .ED, "37.021"),
   ("25.085(e)", .ED, "25.087"), ("25.085(e)", .ED, "37.107"),
   ("25.085(f)", .FA, "65.003"), ("25.085(f)", .ED, "25.093"),
   ("25.085(f)", .ED, "25.095"), ("25.085(h)", .ED, "25.0915"),
   ("25.085(i)", .ED, "48.0051"),
   ("25.086(a)(2)", .ED, "29.003"), ("25.086(a)(4)", .ED, "37.011"),
   ("25.092(a-2)", .ED, "28.023"), ("25.092(a-3)", .ED, "25.087"),
   ("25.092(b)", .ED, "11.158"), ("25.092(e)", .ED, "25.087"),
   ("25.092(f)", .ED, "11.158")]

/-- References to a whole chapter or subchapter: § 25.086(a)(7) (Chapter 18),
(a)(8) (Subchapter G, Chapter 105) and (b) (Subchapter A, Chapter 29). -/
def chapterRefs : List (String × Code × String) :=
  [("25.086(a)(7)", .ED, "18"), ("25.086(a)(8)", .ED, "105"), ("25.086(b)", .ED, "29")]

/-- Every section read for this file. -/
def cites : List (Code × String) :=
  [(.ED, "25.085"), (.ED, "25.086"), (.ED, "25.092")] ++ crossRefs.map (·.2) ++
  [(.ED, "18.001"), (.ED, "18.002"), (.ED, "79.01"), (.ED, "79.10"), (.ED, "87.505"),
   (.ED, "96.707"), (.ED, "105.301")]

#guard citesExist cites
#guard (crossRefs.map (·.2)).eraseDups.length == 18
#guard chapterRefs.all fun (_, c, id) => (corpus c).any fun ch => ch.id == id

/-! ### Worked cases -/

-- Six years old: must attend. Five: not yet. Five, once in first grade: yes.
example : s85_required { age := 6 } = true := by decide
example : s85_required { age := 5 } = false := by decide
example : s85_required { age := 5, previouslyInFirstGrade := true } = true := by decide
-- Eighteen: within (b). Nineteen: only if in school voluntarily, under (e).
example : s85_b { age := 18 } = true := by decide
example : s85_required { age := 19 } = false := by decide
example : s85_required { age := 19, voluntary := true } = true := by decide
-- Sixteen in the equivalency course with a parent's permission only: not exempt.
example : s86_a { age := 16, equivalencyCourse := true, parentPermission := true } = false := by
  decide
-- (i): no one enrolled in a district must attend an additional day under § 48.0051.
example : s85_requiredOn { age := 10 } true = false := by decide
-- (e): five unexcused absences in a semester do not allow revocation; six do,
-- but not on a day the person is at school.
example : s85_e_mayRevoke { age := 19, voluntary := true } { thisSemester := 5 } = false := by
  decide
example : s85_e_mayRevoke { age := 19, voluntary := true }
    { thisSemester := 6, presentToday := true } = false := by decide
-- A class offered 177 days: 90 percent is 159.3 days, so 160 are needed.
example : minDays90 177 = 160 := by decide
example : s92_a .dayDropped { offered := 177, attended := 159 } = false := by decide
-- 150 of 180 days (83 percent): credit under (a-1) only with a completed plan.
example : s92_a1 .dayDropped { offered := 180, attended := 150, planCompleted := true } = true := by
  decide
example : creditMayBeGiven .dayDropped { offered := 180, attended := 150 } false = false := by
  decide
-- The zero-day choice at `pctAtLeast`: every one of 10 days a (b)(3) illness
-- absence. Dropped from the count, (a) is met with no day attended.
example : let sr : Record := { offered := 10, attended := 0, illnessAbsences := 10 }
    sr.consistent = true ∧ s92_a3 .dayDropped sr = (0, 0) ∧ s92_a .dayDropped sr = true := by
  decide

namespace CaseLaw

/-- `s85_e`, `s85_e_mayRevoke`, `s85_f`, `s85_g`, `s85_required`. -/
def nineteenthBirthday : OpenQuestion where
  sections := [(.ED, "25.085")]
  question := "Is a person on the day of the 19th birthday under § 25.085(b) (\"has not yet \
    reached the child's 19th birthday\"), under (e) (\"after the person's 19th birthday\"), \
    or under neither?"
  assumed := "Under (e): `s85_e` reads (e) as age 19 or more, so the birthday itself is in (e) \
    and not in (b)."

/-- `s85_e`, and through it `s85_required`, `s85_e_mayRevoke`, `s85_g`. -/
def exemptionsReachE : OpenQuestion where
  sections := [(.ED, "25.085"), (.ED, "25.086")]
  question := "Do the § 25.086(a) exemptions, which apply to \"a child\", relieve a person who \
    voluntarily enrolls or attends after the 19th birthday of the duty in § 25.085(e)?"
  assumed := "No: `s85_e` does not apply § 25.086."

/-- `s85_e_mayRevoke` (`e_not_only_this_semester`). -/
def revocationSemester : OpenQuestion where
  sections := [(.ED, "25.085")]
  question := "Under § 25.085(e), may enrollment be revoked for \"more than five absences in a \
    semester\" that occurred in an earlier semester of the same school year, or only in the \
    current semester (or in any semester, including earlier years)?"
  assumed := "Any semester of the current school year (`s85_e_mayRevoke`)."

/-- `s85_required`, `s85_requiredOn`. -/
def exemptionsReachC : OpenQuestion where
  sections := [(.ED, "25.085"), (.ED, "25.086")]
  question := "Does § 25.086(a) exempt a child enrolled in prekindergarten or kindergarten from \
    § 25.085(c), which, unlike (b) and (d), lacks \"Unless specifically exempted by \
    Section 25.086\"?"
  assumed := "Yes: `s85_required` applies § 25.086(a) to (c)."

/-- `pctAtLeast`, and through it `s92_a`, `s92_a1_band`, `creditMayBeGiven`. -/
def zeroDaysOffered : OpenQuestion where
  sections := [(.ED, "25.092")]
  question := "When no days remain to count under § 25.092(a) (no days offered, or under the \
    (a-3) reading that drops them, every day a § 25.087(b)(3) absence), is the 90 percent \
    attendance requirement met?"
  assumed := "Yes: `pctAtLeast` treats zero days offered as meeting every percentage."

/-- `s92_b`, `creditMayBeGiven` (`a1_eligible_but_not_given_may_petition`). -/
def earnedUnderA1 : OpenQuestion where
  sections := [(.ED, "25.092")]
  question := "In § 25.092(b), has a student who qualifies under (a-1) (in the 75-90 percent band \
    with a completed plan) but was not given credit \"earned class credit or a final grade \
    under Subsection (a-1)\", so as to be barred from petitioning the committee?"
  assumed := "No: `s92_b` reads \"earned\" as credit actually given (`a1CreditGiven`), so such a \
    student may petition."

/-- `s92_a3`, `s92_a`, `s92_a1` (`made_up_days_reading_matters`). -/
def madeUpExcusedDay : OpenQuestion where
  sections := [(.ED, "25.087"), (.ED, "25.092")]
  question := "Do § 25.087(d)'s \"may not be penalized for that absence\" and \"counted as a \
    day of compulsory attendance\" make an excused day whose school work is made up count \
    toward the attendance § 25.092(a) and (a-1) require, and for a (b)(3) day does that \
    decide how (a-3) leaves it out?"
  assumed := "No: neither reaches § 25.092's count. A day excused other than under (b)(3) is \
    not a day in attendance, and a (b)(3) day is left to (a-3) whether or not it is made up \
    (`s92_a3`)."

/-- The Attorney General on excused absences, before (a-3) was enacted. -/
def madeUpExcusedDay_ag : AgOpinion madeUpExcusedDay where
  citation := "Tex. Att'y Gen. Op. No. JC-0398 (2001)"
  opinion := 3897085
  words := "a student, in order to receive credit under section 25.092, is required actually \
    to attend class for the requisite period regardless of whether his absences are excused \
    or unexcused."
  holding := "Excused absences are not attendance for § 25.092, although the opinion quoted \
    § 25.087's sentences on penalty and compulsory attendance. It says nothing on (a-3)."
  agrees := true
  currency := "§ 25.087 has since added grounds for excuse and keeps the quoted sentences in \
    (d). § 25.092 has since added final grades, (a-1) and, in 2021, (a-3), which takes out \
    (b)(3) absences only; the opinion does not govern those. No court decision departing from it \
    was found in the downloaded opinions."

theorem madeUpExcusedDay_settled : Settled madeUpExcusedDay := sorry
theorem nineteenthBirthday_settled : Settled nineteenthBirthday := sorry
theorem exemptionsReachE_settled : Settled exemptionsReachE := sorry
theorem revocationSemester_settled : Settled revocationSemester := sorry
theorem exemptionsReachC_settled : Settled exemptionsReachC := sorry
theorem zeroDaysOffered_settled : Settled zeroDaysOffered := sorry
theorem earnedUnderA1_settled : Settled earnedUnderA1 := sorry

end CaseLaw

end TxLaw.Rules.ED.SchoolAttendance
