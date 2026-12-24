import TxLaw.Rules.Core

/-!
# Labor Code §§ 51.002, 51.003, 51.011–51.013, 51.014(d), (f), 51.031: child labor — minimum
# age, hours for 14- and 15-year-olds, exemptions, grade

What Chapter 51 says about who may be employed at all (§ 51.011, under 14 is an
offense), how long and how late a 14- or 15-year-old may work (§ 51.013), who
falls outside the chapter (§ 51.003, § 51.012) and how an offense is graded
(§ 51.031). Written from the official text as downloaded (current through 2025):

1. **Types** – the facts the sections ask about.
2. **The text, clause by clause** – one definition per subdivision, named
   `s003a1`, `s013b2` … after the section (last three digits) and subdivision.
3. **Statements and proofs** – what follows from the text as written.

Time: a child's work is described per calendar day as a list of hours, and
night work as one-hour slots `[h:00, h+1:00)`. A "week" is seven consecutive
days (Gov't Code § 311.005(10), applied by Labor Code § 1.002).

Things the text leaves open are stated as theorems rather than settled quietly:

* "between the hours of 10 p.m. and 5 a.m. on a day" spans two calendar days.
  Read either wholly by calendar day or wholly by the evening that starts the
  night, § 51.013(b)(1)–(2) forbid the same hours (`night_readings_agree`);
  read one way in (b)(1) and the other in (b)(2), they leave the small hours
  of a Sunday before a school week open (`mixed_reading_gap`).
* A 14- or 15-year-old who is not enrolled in a term of school and is not on
  summer recess has no night limit in § 51.013 (`no_night_rule_outside_term_or_summer`).
* An under-14 performer authorized under § 51.012 is reached by no hours rule in
  § 51.013 (`performer_hours_unreached`).
* § 51.031(b) grades "an offense under Section 51.014(d)" as Class A, while
  § 51.014(d) itself has no "commits an offense" words; the employment it
  describes (a child under 14) is otherwise reached by § 51.011, which
  § 51.031(a) grades Class B. **A choice:** following Gov't Code § 311.021(2)
  ("the entire statute is intended to be effective") and specific over general,
  such employment is graded Class A (`minAgeGrade`,
  `s014d_reference_needs_construction`).
* "Day" in § 51.013(a)(1) is read as the calendar day; a rolling 24-hour
  reading is possible but not representable with per-day totals (`s013a1`).

§ 51.014(d) (with (f)) is modelled to the extent that it makes an occupation
hazardous, which defeats the "nonhazardous" exemptions in § 51.003(a)(1) and
(a)(6) (`s014d_only_non_hazard_exemptions`).

Not modelled: hazardous occupations declared by rule and their rules
(§ 51.014(a)–(c), § 51.015), sales and solicitation (§ 51.0145, including its
own declaration of hazard in (b)), sexually oriented businesses (§ 51.016),
except as names of offenses for § 51.031(b); commission rules (§§ 51.003(c), 51.012,
51.013(d), 51.023) beyond a yes/no fact that a rule or determination exists;
what makes an occupation "nonhazardous", "casual" or "agriculture" beyond
§ 51.003(b); culpable mental states; certificates of age (§ 51.022) beyond the
defense in § 51.032; administrative penalties (§§ 51.033–51.039).
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.LA.ChildLaborHours

/-! ## 1. Types -/

/-- What §§ 51.003, 51.011–51.013 and 51.032 ask about one child's employment. -/
structure Job where
  /-- Age in whole years. § 51.002(1) ("under 18"), § 51.011, § 51.013 -/
  age : Nat
  /-- "a nonhazardous occupation", apart from § 51.014(d), which `s014d` tests
  separately. § 51.003(a)(1)(A), (a)(6) -/
  nonhazardous : Bool := false
  /-- "under the direct supervision of the child's parent or an adult having
  custody of the child". § 51.003(a)(1)(B) -/
  parentSupervises : Bool := false
  /-- "a business or enterprise owned or operated by the parent or custodian".
  § 51.003(a)(1)(C) -/
  parentBusiness : Bool := false
  /-- "delivery of newspapers to the consumer": distribution or a route, not
  direct sales to the general public. § 51.003(a)(2), § 51.002(3) -/
  newspaperDelivery : Bool := false
  /-- A school-supervised, school-administered work-study program approved by
  the commission. § 51.003(a)(3) -/
  workStudy : Bool := false
  /-- "employed in agriculture" (producing crops or livestock). § 51.003(a)(4), (b) -/
  agriculture : Bool := false
  /-- "a period when the child is not legally required to be attending school".
  § 51.003(a)(4) -/
  notRequiredAtSchool : Bool := false
  /-- "a rehabilitation program supervised by a county judge". § 51.003(a)(5) -/
  rehabProgram : Bool := false
  /-- "casual employment". § 51.003(a)(6) -/
  casual : Bool := false
  /-- The employment will endanger the safety, health, or well-being of the
  child. § 51.003(a)(6) -/
  endangers : Bool := false
  /-- "the parent or adult having custody of the child has consented". § 51.003(a)(6) -/
  parentConsented : Bool := false
  /-- A commission rule defines this casual employment as dangerous. § 51.003(c) -/
  ruleDeemsDangerous : Bool := false
  /-- "engaged in the direct sale of newspapers to the general public". § 51.003(a)(7) -/
  directNewspaperSales : Bool := false
  /-- A performer in a motion picture or a theatrical, radio, or television
  production, employed as a commission rule authorizes. § 51.012 -/
  authorizedPerformer : Bool := false
  /-- The commission, on the child's application, has determined that a hardship
  exists for that child. § 51.013(d) -/
  hardship : Bool := false
  /-- The employer "relied in good faith on an apparently valid certificate of
  age presented by the child" showing the required age. § 51.032 -/
  goodFaithCertificate : Bool := false
  /-- Employed to sell items or services or solicit donations for a person other
  than an exempt organization (as § 51.014(e) defines it) or a business owned or
  operated by a parent, conservator, guardian, or court-ordered possessor.
  § 51.014(d), (e) -/
  sellsForOthers : Bool := false
  /-- "selling items or services as a self-employed person with the consent of a
  parent". § 51.014(f) -/
  selfEmployedWithParentConsent : Bool := false
  /-- Accompanied by a parent, conservator, guardian, or other person with
  possession under a court order. § 51.014(d)(2) -/
  accompanied : Bool := false

/-- One hour of night work: the slot `[hour:00, hour+1:00)` on a calendar day. -/
structure Slot where
  /-- Starting hour, 0–23. § 51.013(b), (c) -/
  hour : Nat
  /-- The calendar day the slot falls on is a school day. § 51.013(b) -/
  isSchoolDay : Bool := false
  /-- The next calendar day is a school day ("a day that is followed by a
  school day"). § 51.013(b)(1)–(2) -/
  nextIsSchoolDay : Bool := false
  /-- "enrolled in a term of a public or private school". § 51.013(b) -/
  enrolledInTerm : Bool := false
  /-- "the time that school is recessed for the summer". § 51.013(c) -/
  summerRecess : Bool := false
  /-- "enrolled in summer school". § 51.013(c) -/
  summerSchool : Bool := false

/-- Offenses in Chapter 51, by the section that creates them. § 51.031 -/
inductive Offense where
  | s011 | s013 | s014c | s014d | s0145 | s016i3 | other
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 51.002(1): "'Child' means an individual under 18 years of age." -/
def s002_1 (j : Job) : Bool := j.age < 18

/-- § 51.014(d): the employment of a child to sell or solicit for others "is a
hazardous occupation for purposes of this chapter if the child is (1) younger
than 14 years of age; and (2) unaccompanied"; § 51.014(f): "Subsection (d) does
not apply to a child younger than 14 years of age selling items or services as a
self-employed person with the consent of a parent." -/
def s014d (j : Job) : Bool :=
  j.sellsForOthers && j.age < 14 && !j.accompanied && !j.selfEmployedWithParentConsent

/-- § 51.003(a)(1): "(A) in a nonhazardous occupation; (B) under the direct
supervision of the child's parent ...; and (C) in a business ... owned or
operated by the parent or custodian". An occupation that § 51.014(d) makes
hazardous "for purposes of this chapter" is not nonhazardous. -/
def s003a1 (j : Job) : Bool :=
  j.nonhazardous && !s014d j && j.parentSupervises && j.parentBusiness

/-- § 51.003(a)(2): "11 years or older engaged in delivery of newspapers to the consumer". -/
def s003a2 (j : Job) : Bool := 11 ≤ j.age && j.newspaperDelivery

/-- § 51.003(a)(3): an approved school work-study program. -/
def s003a3 (j : Job) : Bool := j.workStudy

/-- § 51.003(a)(4): "employed in agriculture during a period when the child is
not legally required to be attending school". -/
def s003a4 (j : Job) : Bool := j.agriculture && j.notRequiredAtSchool

/-- § 51.003(a)(5): "a rehabilitation program supervised by a county judge". -/
def s003a5 (j : Job) : Bool := j.rehabProgram

/-- § 51.003(a)(6): "nonhazardous casual employment that will not endanger the
safety, health, or well-being of the child and to which the parent ... has
consented". **A choice:** (c) lets the commission define casual employment that
it determines is dangerous; such employment is read as failing "will not
endanger". As in (a)(1), a § 51.014(d) occupation is not "nonhazardous". -/
def s003a6 (j : Job) : Bool :=
  j.nonhazardous && !s014d j && j.casual && !j.endangers && !j.ruleDeemsDangerous &&
    j.parentConsented

/-- § 51.003(a)(7): "16 years or older engaged in the direct sale of newspapers
to the general public". -/
def s003a7 (j : Job) : Bool := 16 ≤ j.age && j.directNewspaperSales

/-- § 51.003(a): "This chapter does not apply to employment of a child" in any
of (1)–(7). -/
def s003 (j : Job) : Bool :=
  s003a1 j || s003a2 j || s003a3 j || s003a4 j || s003a5 j || s003a6 j || s003a7 j

/-- § 51.012: the commission "by rule may authorize the employment of children
under 14 years of age as performers". -/
def s012 (j : Job) : Bool := j.age < 14 && j.authorizedPerformer

/-- § 51.011: "Except as provided by this chapter, a person commits an offense
if the person employs a child under 14 years of age."
**A choice:** "except as provided by this chapter" is read as § 51.003 and
§ 51.012, the only provisions of the chapter that permit employing a child
under 14 (§ 51.023 forbids rules permitting it "unless expressly authorized"). -/
def s011 (j : Job) : Bool := j.age < 14 && !s003 j && !s012 j

/-- § 51.032: "a defense to prosecution of a person employing a child who does
not meet the minimum age requirement" if the person relied in good faith on an
apparently valid certificate of age. -/
def s032 (j : Job) : Bool := j.goodFaithCertificate

/-- A § 51.011 offense with no § 51.032 defense. -/
def minAgeLiable (j : Job) : Bool := s011 j && !s032 j

/-- § 51.013(d): if the commission determines that a hardship exists for the
child, "this section does not apply to that child". -/
def s013d (j : Job) : Bool := j.hardship

/-- Whom § 51.013 reaches: "a child who is 14 or 15 years of age", outside
§ 51.003 (the chapter does not apply) and § 51.013(d). -/
def s013reaches (j : Job) : Bool := (j.age == 14 || j.age == 15) && !s003 j && !s013d j

/-- § 51.013(a)(1): "more than ... eight hours in one day". `days` lists the
hours worked on each of a run of consecutive calendar days.
**A choice:** "day" is the calendar day. By parity with "week" in (a)(2) (any
seven consecutive days), "day" could be any 24 consecutive hours; then shifts of
2–8 p.m. and 10 p.m.–6 a.m. are 14 hours within 24, though neither calendar day
has more than eight (8 and 6). Per-day totals cannot represent that reading. -/
def s013a1 (days : List Nat) : Bool := days.any (8 < ·)

/-- Hours worked in the seven consecutive days starting at day `i`; days past
the end of the list are days with no work. -/
def weekFrom (days : List Nat) (i : Nat) : Nat := ((days.drop i).take 7).sum

/-- § 51.013(a)(2): "more than ... 48 hours in one week".
**A choice:** "week" is any seven consecutive days (Gov't Code § 311.005(10)),
so every seven-day window is tested, not only fixed calendar weeks. See
`rolling_week_is_stricter`. -/
def s013a2 (days : List Nat) : Bool := (List.range days.length).any fun i => 48 < weekFrom days i

/-- The other reading of "one week": fixed weeks of seven days, the first
starting on the first listed day. -/
def s013a2Calendar (days : List Nat) : Bool :=
  (List.range ((days.length + 6) / 7)).any fun k => 48 < weekFrom days (7 * k)

/-- § 51.013(b)(1): "between the hours of 10 p.m. and 5 a.m. on a day that is
followed by a school day".
**A choice:** "on a day" is the calendar day the slot falls on, so both the
small hours and the late evening of such a day are covered. See
`night_readings_agree` for the other reading. -/
def s013b1 (s : Slot) : Bool := s.nextIsSchoolDay && (s.hour < 5 || 22 ≤ s.hour)

/-- § 51.013(b)(2): "between the hours of midnight and 5 a.m. on a day that is
not followed by a school day". Same reading of "on a day" as `s013b1`. -/
def s013b2 (s : Slot) : Bool := !s.nextIsSchoolDay && s.hour < 5

/-- § 51.013(b)(1), the overnight reading: the night that begins at 10 p.m. on
a day followed by a school day, running to 5 a.m. on that school day. -/
def s013b1Night (s : Slot) : Bool :=
  (22 ≤ s.hour && s.nextIsSchoolDay) || (s.hour < 5 && s.isSchoolDay)

/-- § 51.013(b)(2), the overnight reading: midnight to 5 a.m. ending the night
of a day not followed by a school day, i.e. the small hours of a non-school day. -/
def s013b2Night (s : Slot) : Bool := s.hour < 5 && !s.isSchoolDay

/-- § 51.013(b): the slot is forbidden for a child "enrolled in a term". -/
def s013b (s : Slot) : Bool := s.enrolledInTerm && (s013b1 s || s013b2 s)

/-- § 51.013(c): a child "not enrolled in summer school" may not work "between
the hours of midnight and 5 a.m. on any day during the time that school is
recessed for the summer". -/
def s013c (s : Slot) : Bool := s.summerRecess && !s.summerSchool && s.hour < 5

/-- An hours offense under § 51.013(a). -/
def hoursOffense (j : Job) (days : List Nat) : Bool :=
  s013reaches j && (s013a1 days || s013a2 days)

/-- A night offense under § 51.013(b) or (c). -/
def nightOffense (j : Job) (s : Slot) : Bool := s013reaches j && (s013b s || s013c s)

/-- § 51.031(b): "An offense under Section 51.014(d), 51.0145, or 51.016(i)(3)
is a Class A misdemeanor." -/
def s031b : Offense → Bool
  | .s014d | .s0145 | .s016i3 => true
  | _ => false

/-- § 51.031(a): "Except as provided by Subsection (b), an offense under this
chapter is a Class B misdemeanor." -/
def s031 (o : Offense) : Grade := if s031b o then .classA else .classB

/-- The grade of employing `j` in violation of § 51.011.
**A choice:** § 51.014(d) contains no "commits an offense" words of its own, so
read alone, employing a child in a (d) occupation is charged only as § 51.011
and is Class B under § 51.031(a). But § 51.031(b) names "Section 51.014(d)"
expressly, Gov't Code § 311.021(2) (applied by Labor Code § 1.002) presumes
"the entire statute is intended to be effective", and the specific grading
provision controls the general one. This file gives the reference effect: when
the employment is in the (d) occupation, the § 51.011 offense is Class A. -/
def minAgeGrade (j : Job) : Grade := if s014d j then s031 .s014d else s031 .s011

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.LA, "51.001"), (.LA, "51.002"), (.LA, "51.003"), (.LA, "51.011"), (.LA, "51.012"),
   (.LA, "51.013"), (.LA, "51.014"), (.LA, "51.0145"), (.LA, "51.015"), (.LA, "51.016"),
   (.LA, "51.022"), (.LA, "51.023"), (.LA, "51.031"), (.LA, "51.032"),
   (.LA, "1.002"), (.LA, "1.003"), (.GV, "311.002"), (.GV, "311.005"), (.GV, "311.021"),
   (.PE, "12.22")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### Ages: three bands -/

/-- § 51.011 and § 51.013 never reach the same child: under 14 the question is
whether the child may be employed at all; at 14 and 15, how long and how late. -/
theorem min_age_and_hours_disjoint (j : Job) (days : List Nat) (s : Slot) :
    ¬ (s011 j = true ∧ (hoursOffense j days = true ∨ nightOffense j s = true)) := by
  simp only [s011, hoursOffense, nightOffense, s013reaches]
  cases h14 : (j.age == 14) <;> cases h15 : (j.age == 15) <;> simp_all <;> omega

/-- At 16 and 17 neither section reaches the child: the chapter sets no
minimum-age or hours offense here for them. -/
theorem sixteen_unreached (j : Job) (h : 16 ≤ j.age) (days : List Nat) (s : Slot) :
    s011 j = false ∧ hoursOffense j days = false ∧ nightOffense j s = false := by
  have h14 : (j.age == 14) = false := by simp; omega
  have h15 : (j.age == 15) = false := by simp; omega
  refine ⟨?_, ?_, ?_⟩ <;>
    simp [s011, hoursOffense, nightOffense, s013reaches, h14, h15] <;> omega

/-! ### Exemptions -/

/-- § 51.003: an exempt employment is outside every offense modelled here,
whatever the hours or the time of night. -/
theorem exempt_no_offense (j : Job) (h : s003 j = true) (days : List Nat) (s : Slot) :
    s011 j = false ∧ hoursOffense j days = false ∧ nightOffense j s = false := by
  simp [s011, hoursOffense, nightOffense, s013reaches, h]

/-- § 51.003(a)(7) changes nothing under §§ 51.011 and 51.013: it reaches only
children of 16 or more, whom neither section reaches. (It may matter elsewhere
in the chapter, e.g. § 51.0145, which is not modelled.) -/
theorem s003a7_idle_here (j : Job) (days : List Nat) (s : Slot) :
    s011 { j with directNewspaperSales := true } = s011 { j with directNewspaperSales := false } ∧
    hoursOffense { j with directNewspaperSales := true } days
      = hoursOffense { j with directNewspaperSales := false } days ∧
    nightOffense { j with directNewspaperSales := true } s
      = nightOffense { j with directNewspaperSales := false } s := by
  by_cases h : 16 ≤ j.age
  · have h14 : (j.age == 14) = false := by simp; omega
    have h15 : (j.age == 15) = false := by simp; omega
    have h13 : ¬ j.age < 14 := by omega
    simp [s011, hoursOffense, nightOffense, s013reaches, h14, h15, h13]
  · simp [s011, s012, hoursOffense, nightOffense, s013reaches, s003, s003a1, s003a2, s003a3,
      s003a4, s003a5, s003a6, s003a7, s013d, s014d, h]

/-- The newspaper exemption is narrower than it looks. Delivery is exempt from
11 (§ 51.003(a)(2)); a 10-year-old carrier is not; and a 12-year-old *selling*
papers to the public is not, because "delivery" excludes direct sales
(§ 51.002(3)) and (a)(7) starts at 16. -/
theorem newspaper_lines :
    s011 { age := 11, newspaperDelivery := true } = false ∧
    s011 { age := 10, newspaperDelivery := true } = true ∧
    s011 { age := 12, directNewspaperSales := true } = true := by decide

/-- Agriculture is exempt only "during a period when the child is not legally
required to be attending school" (§ 51.003(a)(4)): the same 15-year-old's
nine-hour farm day is an offense in term time and not in the holidays. -/
theorem agriculture_only_out_of_school :
    hoursOffense { age := 15, agriculture := true } [9] = true ∧
    hoursOffense { age := 15, agriculture := true, notRequiredAtSchool := true } [9] = false := by
  decide

/-- A family business is exempt only with all three of § 51.003(a)(1)(A)–(C):
a 13-year-old in a parent's business but supervised by someone else is
employed in violation of § 51.011. -/
theorem family_business_needs_supervision :
    s011 { age := 13, nonhazardous := true, parentBusiness := true, parentSupervises := true } = false ∧
    s011 { age := 13, nonhazardous := true, parentBusiness := true } = true := by decide

/-- A § 51.014(d) occupation ("a hazardous occupation for purposes of this
chapter") can leave the chapter only through an exemption that does not ask for
a nonhazardous occupation: (a)(2), (a)(3), (a)(4) or (a)(5). Neither the family
business exemption (a)(1) nor casual employment (a)(6) can apply, and (a)(7)
cannot either, since it starts at 16 and (d) ends at 13. -/
theorem s014d_only_non_hazard_exemptions (j : Job) (hd : s014d j = true) :
    s003 j = (s003a2 j || s003a3 j || s003a4 j || s003a5 j) := by
  have hd' := hd
  simp only [s014d, Bool.and_eq_true, decide_eq_true_eq] at hd'
  have h7 : s003a7 j = false := by simp [s003a7]; omega
  simp [s003, s003a1, s003a6, hd, h7]

/-- A 12-year-old selling, unaccompanied, for a non-parent
business, in work otherwise taken as nonhazardous, casual and parent-approved,
is not exempt under (a)(6) and is employed in violation of § 51.011. -/
theorem casual_selling_not_exempt :
    let j : Job := { age := 12, sellsForOthers := true, nonhazardous := true, casual := true,
                     parentConsented := true }
    s003a6 j = false ∧ s011 j = true ∧
    s003a6 { j with sellsForOthers := false } = true := by decide

/-- A hardship determination lifts § 51.013 only ("this section does not
apply"), never § 51.011. -/
theorem hardship_only_013 :
    hoursOffense { age := 15, hardship := true } [10] = false ∧
    s011 { age := 13, hardship := true } = true := by decide

/-- **Silent:** a 13-year-old performer authorized under § 51.012 is outside
§ 51.011, and § 51.013 reaches only 14- and 15-year-olds, so no hours or night
rule in these sections applies: twelve-hour days and work at 2 a.m. before a
school day are no offense here. Commission rules may say more; the statute does not. -/
theorem performer_hours_unreached :
    let j : Job := { age := 13, authorizedPerformer := true }
    s011 j = false ∧ hoursOffense j [12, 12, 12, 12, 12, 12, 12] = false ∧
    nightOffense j { hour := 2, nextIsSchoolDay := true, enrolledInTerm := true } = false := by
  decide

/-! ### Hours: the two caps -/

/-- Neither cap implies the other: seven eight-hour days break only the weekly
cap (56 > 48); one nine-hour day breaks only the daily cap. -/
theorem caps_independent :
    (s013a1 [8, 8, 8, 8, 8, 8, 8] = false ∧ s013a2 [8, 8, 8, 8, 8, 8, 8] = true) ∧
    (s013a1 [9] = true ∧ s013a2 [9] = false) := by decide

/-- Every fixed calendar week is one of the seven-day windows, so a breach on
the calendar reading is a breach on the rolling reading. -/
theorem calendar_breach_is_rolling_breach (days : List Nat) (h : s013a2Calendar days = true) :
    s013a2 days = true := by
  simp only [s013a2Calendar, s013a2, List.any_eq_true, List.mem_range, decide_eq_true_eq] at *
  obtain ⟨k, hk, hw⟩ := h
  exact ⟨7 * k, by omega, hw⟩

/-- The readings differ: two calendar weeks of exactly 48 hours each, with the
rest day first in one and last in the other, contain a seven-day run of 56. -/
theorem rolling_week_is_stricter :
    let days := [0, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 0]
    s013a2Calendar days = false ∧ s013a2 days = true ∧ s013a1 days = false := by decide

/-! ### Night windows -/

/-- Read wholly by calendar day or wholly by the evening that starts the night,
§ 51.013(b)(1)–(2) forbid the same slots: every hour from midnight to 5 a.m.,
and 10 p.m. to midnight before a school day. -/
theorem night_readings_agree (s : Slot) :
    (s013b1 s || s013b2 s) = (s013b1Night s || s013b2Night s) ∧
    (s013b1 s || s013b2 s) = (decide (s.hour < 5) || (decide (22 ≤ s.hour) && s.nextIsSchoolDay)) := by
  cases s with
  | mk h t n e r ss =>
    simp only [s013b1, s013b2, s013b1Night, s013b2Night]
    cases t <;> cases n <;> cases decide (h < 5) <;> cases decide (22 ≤ h) <;> decide

/-- **Two answers:** read the overnight way in (b)(1) and the calendar way in
(b)(2), 3 a.m. on a Sunday before a school Monday falls in neither: Sunday is
not a school day, and Sunday is followed by one. -/
theorem mixed_reading_gap :
    let s : Slot := { hour := 3, isSchoolDay := false, nextIsSchoolDay := true }
    (s013b1Night s || s013b2 s) = false ∧ (s013b1 s || s013b2 s) = true := by decide

/-- The windows nest: any hour the summer rule (c) forbids ("midnight and
5 a.m."), the term-time rule (b) forbids for the same hour for an enrolled
child, whether or not the next day is a school day; (b)(1) forbids more (11 p.m.
before a school day, `b1_larger_than_midnight_window`). -/
theorem windows_nest (s : Slot) (h : s013c s = true) :
    s013b { s with enrolledInTerm := true } = true := by
  simp only [s013c, Bool.and_eq_true, Bool.not_eq_true', decide_eq_true_eq] at h
  simp only [s013b, s013b1, s013b2]
  cases hn : s.nextIsSchoolDay <;> simp <;> omega

/-- (b)(1) reaches past the midnight window: 11 p.m. before a school day. -/
theorem b1_larger_than_midnight_window :
    let s : Slot := { hour := 23, nextIsSchoolDay := true }
    s013b1 s = true ∧ s013b2 s = false ∧ s.hour ≥ 5 := by decide

/-- **Silent:** a 15-year-old who is not enrolled in a term of school, at a time
when school is not recessed for the summer, has no night limit in § 51.013:
(b) needs enrollment and (c) needs summer recess. -/
theorem no_night_rule_outside_term_or_summer :
    nightOffense { age := 15 } { hour := 2, nextIsSchoolDay := true } = false ∧
    nightOffense { age := 15 } { hour := 2, nextIsSchoolDay := true, enrolledInTerm := true } = true := by
  decide

/-! ### Grade -/

/-- § 51.031(a)'s default: an offense under § 51.011 or § 51.013 is a Class B
misdemeanor, at most a $2,000 fine and 180 days in jail (Penal Code § 12.22).
The exception is a § 51.011 offense in a § 51.014(d) occupation, which this file
grades Class A (`minAgeGrade`, `min_age_class_B_iff`). -/
theorem default_offenses_class_B (o : Offense) (h : o = .s011 ∨ o = .s013) :
    s031 o = .classB ∧ maxFine (s031 o) = 2_000 ∧ maxConfinement (s031 o) = .days 180 := by
  rcases h with rfl | rfl <;> decide

/-- So a § 51.011 offense is Class B exactly when the employment is not in the
§ 51.014(d) occupation; otherwise `minAgeGrade` makes it Class A. -/
theorem min_age_class_B_iff (j : Job) : minAgeGrade j = .classB ↔ s014d j = false := by
  cases h : s014d j <;> simp [minAgeGrade, h, s031, s031b]

/-- **Two answers, a choice recorded:** a 12-year-old employed, unaccompanied,
to sell for a business that is not a parent's commits the employer to a
§ 51.011 offense. Charged only as § 51.011 it is Class B (§ 51.031(a)); giving
§ 51.031(b)'s express reference to § 51.014(d) effect (Gov't Code
§ 311.021(2), specific over general) it is Class A. `minAgeGrade` takes the
second. (The same facts may also be soliciting under § 51.0145, an offense
§ 51.031(b) makes Class A in its own right; that section is not modelled.) -/
theorem s014d_reference_needs_construction :
    let j : Job := { age := 12, sellsForOthers := true }
    s011 j = true ∧ s014d j = true ∧
    s031 .s011 = .classB ∧ minAgeGrade j = .classA ∧ s031 .s011 ≠ minAgeGrade j := by
  decide

-- The choice does not reach a self-employed seller with a parent's consent
-- (§ 51.014(f)) or an accompanied one (§ 51.014(d)(2)): Class B.
example : minAgeGrade { age := 12, sellsForOthers := true, selfEmployedWithParentConsent := true }
    = .classB := by decide
example : minAgeGrade { age := 12, sellsForOthers := true, accompanied := true } = .classB := by
  decide

/-! ### Worked cases -/

-- A 13-year-old bagging groceries: § 51.011 offense; good-faith reliance on an
-- apparently valid certificate of age is a defense (§ 51.032).
example : minAgeLiable { age := 13 } = true := by decide
example : minAgeLiable { age := 13, goodFaithCertificate := true } = false := by decide
-- A 15-year-old in term time working 11 p.m. Sunday before a school Monday.
example : nightOffense { age := 15 } { hour := 23, nextIsSchoolDay := true, enrolledInTerm := true } = true := by decide
-- The same at 11 p.m. Friday: allowed (Saturday is not a school day).
example : nightOffense { age := 15 } { hour := 23, enrolledInTerm := true } = false := by decide
-- In summer, not in summer school: 11 p.m. is fine, 1 a.m. is not (§ 51.013(c)).
example : nightOffense { age := 14 } { hour := 23, summerRecess := true } = false := by decide
example : nightOffense { age := 14 } { hour := 1, summerRecess := true } = true := by decide
-- Six eight-hour days are 48 hours: allowed.
example : hoursOffense { age := 14 } [8, 8, 8, 8, 8, 8, 0] = false := by decide

namespace CaseLaw

/-- `s011`, `minAgeLiable`: which provisions are the "except as provided by this chapter". -/
def minAgeExceptions : OpenQuestion where
  sections := [(.LA, "51.011"), (.LA, "51.003"), (.LA, "51.012")]
  question := "Which provisions of Chapter 51 are the exceptions meant by § 51.011's \
    \"except as provided by this chapter\"?"
  assumed := "Only § 51.003 (the chapter does not apply) and § 51.012 (performers \
    authorized by rule) (`s011`)."

def minAgeExceptions_ag : AgOpinion minAgeExceptions where
  citation := "Tex. Att'y Gen. Op. No. JC-0309 (2000)"
  opinion := 3899790
  words := "And while the statute sets forth a mechanism for permitting solicitation by \
    children who are at least 14 years of age, section 51.011 nevertheless absolutely \
    prohibits the employment of persons under the age of 14 in a non-exempt occupation, \
    including solicitation. Furthermore, section 51.023 bars the Commission from adopting \
    \"a rule permitting the employment of a child under 14 years of age unless expressly \
    authorized by this chapter.\""
  holding := "§ 51.011 bars employing a child under 14 in any occupation not exempt under \
    § 51.003; a chapter provision that regulates an occupation without excluding it from the \
    chapter, here § 51.0145's conditions for employing a child to solicit, is not an \
    exception, and § 51.023 confirms that only what the chapter expressly authorizes may let \
    a child under 14 work. So a child under 14 may not be employed to solicit newspaper \
    subscriptions except as part of the § 51.003(a)(2) newspaper-delivery exemption. The \
    opinion does not mention § 51.012 (performers), which is an express authorization of the \
    kind § 51.023 contemplates. This is the reading assumed, as far as it goes."
  agrees := true
  currency := "The opinion is also in the collection as opinion 4129372. §§ 51.011, 51.012, \
    51.023 and 51.0145 are unchanged since the opinion (51.0145 was enacted in 1999, before \
    it). § 51.003 was amended in 2005 (H.B. 2930) and 2007 (H.B. 581): the newspaper-delivery \
    exemption in (a)(2) now reaches only a child '11 years or older', and (a)(6)-(7) and (c) \
    were added. That narrows which under-14 newspaper work is exempt, but not the opinion's \
    reasoning that only the chapter's exemptions and express authorizations are the \
    exceptions to § 51.011, and that § 51.0145 is not one. No later court decision departing \
    from it was found."

/-- `s003a6`, `s003`: the effect of a § 51.003(c) rule on the (a)(6) exemption. -/
def dangerousCasualRule : OpenQuestion where
  sections := [(.LA, "51.003")]
  question := "When the commission by rule under § 51.003(c) defines nonhazardous casual \
    employment that it determines is dangerous, does that employment fall outside \
    § 51.003(a)(6)?"
  assumed := "Yes: such employment fails (a)(6)'s \"will not endanger\" test \
    (`s003a6`, field `ruleDeemsDangerous`)."

/-- `minAgeGrade`, `s014d_reference_needs_construction`. -/
def s014dGrade : OpenQuestion where
  sections := [(.LA, "51.031"), (.LA, "51.014"), (.LA, "51.011"), (.GV, "311.021")]
  question := "§ 51.031(b) makes \"an offense under Section 51.014(d)\" Class A, but \
    § 51.014(d) has no offense words of its own. Is employing a child under 14 in a \
    (d) occupation Class A, or only the § 51.011 offense graded Class B by § 51.031(a)?"
  assumed := "Class A: § 51.031(b)'s reference is given effect (Gov't Code § 311.021(2), \
    specific over general) (`minAgeGrade`)."

/-- `s013a1`, `hoursOffense`. -/
def meaningOfDay : OpenQuestion where
  sections := [(.LA, "51.013")]
  question := "Is \"one day\" in § 51.013(a)(1) a calendar day or any 24 consecutive hours?"
  assumed := "A calendar day (`s013a1`, per-day totals)."

/-- `s013a2`, `rolling_week_is_stricter`. -/
def meaningOfWeek : OpenQuestion where
  sections := [(.LA, "51.013"), (.GV, "311.005")]
  question := "Is \"one week\" in § 51.013(a)(2) any seven consecutive days, or a fixed \
    calendar or workweek?"
  assumed := "Any seven consecutive days, every window tested (`s013a2`, not \
    `s013a2Calendar`)."

/-- `s013b1`, `s013b2`, `s013b`, `nightOffense`, `night_readings_agree`. -/
def meaningOfOnADay : OpenQuestion where
  sections := [(.LA, "51.013")]
  question := "In § 51.013(b)(1)-(2), does \"between the hours of ... and 5 a.m. on a day\" \
    mean hours falling on that calendar day, or the night that begins on that day?"
  assumed := "The calendar day the hour falls on, in both (b)(1) and (b)(2) (`s013b1`, \
    `s013b2`, not `s013b1Night`, `s013b2Night`)."

theorem minAgeExceptions_settled : Settled minAgeExceptions := sorry
theorem dangerousCasualRule_settled : Settled dangerousCasualRule := sorry
theorem s014dGrade_settled : Settled s014dGrade := sorry
theorem meaningOfDay_settled : Settled meaningOfDay := sorry
theorem meaningOfWeek_settled : Settled meaningOfWeek := sorry
theorem meaningOfOnADay_settled : Settled meaningOfOnADay := sorry

end CaseLaw

end TxLaw.Rules.LA.ChildLaborHours
