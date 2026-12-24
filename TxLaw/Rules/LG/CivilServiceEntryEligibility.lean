import TxLaw.Rules.Core

/-!
# Local Government Code §§ 143.023, 143.105, 143.1051: who may enter fire and police civil service

Chapter 143 is the fire fighters' and police officers' civil service law for
municipalities that adopt it (§ 143.002). § 143.023 says who may take the
entrance examination for a beginning position and who may be certified as
eligible for one. Subchapter G (§ 143.101(a): "applies only to a municipality
with a population of 1.5 million or more") adds, for the police department,
§ 143.105 (age 21 at the end of probation, and military service, 60 college
hours or five years as a licensed peace officer) and, for the fire department,
§ 143.1051 (military service or 15 college hours). § 143.023(g) points police
applicants in such a municipality to § 143.105. The probationary period that
§ 143.105 measures age against is set by § 143.027(a). Certification is from
an eligibility list that only the examination produces (§§ 143.025(b),
143.026(a), 143.1041(d)), so `certifiable` includes the examination age rule.

Ages are in whole months (`years 18` is 216), so "at least 18 years of age"
and "36 years of age or older" meet exactly and age at the end of a probation
counted in months is exact. College credit is in hours.

What the text gives, stated as theorems:
* The fire examination band is exactly [18, 36) (`fire_exam_band`); every age
  that may sit the fire examination may sit the police one, not conversely
  (`fire_exam_ages_are_police_exam_ages`, `police_exam_has_no_upper_age`).
* (b) bars certification at 36 measured at certification, not at the
  examination, so a fire applicant can age out in between
  (`aged_out_between_exam_and_certification`); with the examination first,
  the certified age is again in [18, 36) (`fire_certified_age_band`).
* The big-city rules only add requirements: whoever can be certified in a
  city of 1.5 million or more can be certified, on the same facts, in a smaller
  one (`big_city_only_adds`); and they do add some
  (`big_city_adds_something_police`, `big_city_adds_something_fire`).
* The 12-hour academy cap: "of which" refers to the 60 qualifying hours, so
  academy hours beyond 12 simply do not count (`academy_hours_over_12_do_not_count`),
  extra credit never hurts (`more_academy_credit_never_hurts`), and at least 48
  other hours are needed (`route2_needs_48_other_hours`).
* "21 years of age at the end of the probationary period" means 20 at hire
  under an unextended one-year probation (`age_rule_at_hire`); a § 143.027(a)
  extension, possible only below 1.9 million, can decide the question
  (`extension_can_decide_age_rule`). `certifiable` counts no extension outside
  the length and population limits of § 143.027(a) (`lawful`,
  `extension_ignored_at_1_9_million`).

Drafting note, not a defect: § 143.023(d) names the "Commission on Fire
Protection Personnel Standards and Education", while § 143.003(4)(A) and
§ 143.027(a) name the Texas Commission on Fire Protection. GV § 419.008(c)
resolves it: the Texas Commission "shall perform duties assigned by law to" the
older commission.

Not modelled: what the legal requirements of (d) and (e) are (Gov't Code ch.
419, Occ. Code ch. 1701) — each is one fact; the age and physical requirements
the commission sets under § 143.022(a), which could add to (a) and (b); the
physical and mental examinations of § 143.022(b); the examination itself
(§§ 143.025, 143.1041: passing grade, ranking, the rule of three in
§ 143.026), including that in the big city the police examination is taken by
academy trainees; the conditions on a § 143.027(a) extension other than
population and length (collective bargaining, academy attendance); how
population is counted for § 143.101 (§ 143.002(b) speaks only to (a)(1));
whether the chapter applies at all (§ 143.002). This is a reading aid, not
legal advice.
-/

namespace TxLaw.Rules.LG.CivilServiceEntryEligibility

/-! ## 1. Types -/

/-- Whole years as months. -/
abbrev years (n : Nat) : Nat := 12 * n

/-- The department with the beginning position. -/
inductive Dept where
  | police | fire
  deriving DecidableEq, Repr

/-- The municipality. -/
structure City where
  /-- Population; § 143.101(a) (1.5 million), § 143.027(a) (1.9 million). -/
  population : Nat := 0
  deriving DecidableEq, Repr

/-- What §§ 143.023, 143.105 and 143.1051 ask about the applicant. Ages are in
whole months. The text does not order the events (in the big city the police
examination comes after hire as an academy trainee, § 143.1041(c)), so no
order is assumed; theorems that need one say so. -/
structure Applicant where
  /-- Age at the entrance examination. § 143.023(a). -/
  ageAtExam : Nat := 0
  /-- Age when certified as eligible. § 143.023(b). -/
  ageAtCertification : Nat := 0
  /-- Age on the "date of employment as a fire fighter, police officer, or
  academy trainee", when probation begins. § 143.027(a), § 143.105. -/
  ageAtEmployment : Nat := 0
  /-- Months by which a commission rule extends this person's probation.
  § 143.027(a). -/
  probationExtension : Nat := 0
  /-- Meets "all legal requirements necessary to become eligible for future
  certification" by the fire commission. § 143.023(d). -/
  fireCertReqs : Bool := false
  /-- Meets "all legal requirements necessary to become eligible for future
  licensing by the Texas Commission on Law Enforcement". § 143.023(e). -/
  tcoleReqs : Bool := false
  /-- Able to "read and write English". § 143.023(f). -/
  english : Bool := false
  /-- "served in the United States armed forces and received an honorable
  discharge". § 143.105(1), § 143.1051(1). -/
  honorableMilitary : Bool := false
  /-- Hours of credit at an accredited college or university, other than for
  training at the municipality's police officer training academy.
  § 143.105(2), § 143.1051(2). -/
  otherHours : Nat := 0
  /-- Hours of college credit "earned for training at the police officer
  training academy operated or sponsored by the municipality". § 143.105(2). -/
  academyHours : Nat := 0
  /-- Months employed full-time as a peace officer licensed by the Texas
  Commission on Law Enforcement. § 143.105(3)(A). -/
  tcoleMonths : Nat := 0
  /-- Months employed full-time as a peace officer licensed by a licensing
  entity in another state, **not counting any month already counted in
  `tcoleMonths`** (an officer licensed in both places for the same month
  served that month once). § 143.105(3)(B). The invariant is the user's to
  keep: nothing in the type enforces it. -/
  otherStateMonths : Nat := 0
  /-- That entity is "acceptable" and its requirements are "substantially
  equivalent to those of Chapter 1701, Occupations Code". § 143.105(3)(B). -/
  otherStateEquivalent : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 143.101(a): subchapter G "applies only to a municipality with a
population of 1.5 million or more". Also § 143.023(g). -/
def big (c : City) : Bool := 1_500_000 ≤ c.population

/-- § 143.023(a), first sentence: no police entrance examination "unless the
person is at least 18 years of age". -/
def aPolice (p : Applicant) : Bool := years 18 ≤ p.ageAtExam

/-- § 143.023(a), second sentence: fire, "at least 18 years of age but not 36
years of age or older". -/
def aFire (p : Applicant) : Bool := years 18 ≤ p.ageAtExam && p.ageAtExam < years 36

/-- § 143.023(a), by department. -/
def a (d : Dept) (p : Applicant) : Bool :=
  match d with
  | .police => aPolice p
  | .fire => aFire p

/-- § 143.023(b): no fire certification "if the person is 36 years of age or older". -/
def b (p : Applicant) : Bool := p.ageAtCertification < years 36

/-- § 143.023(d): fire, the legal requirements for future certification. -/
def d (p : Applicant) : Bool := p.fireCertReqs

/-- § 143.023(e): police, the legal requirements for future TCOLE licensing. -/
def e (p : Applicant) : Bool := p.tcoleReqs

/-- § 143.023(f): "Each police officer and fire fighter affected by this
chapter must be able to read and write English." -/
def f (p : Applicant) : Bool := p.english

/-- § 143.027(a): probation is "one year", and "In a municipality with a
population of less than 1.9 million, the commission by rule may extend the
probationary period by not more than six months". This checks only length and
place: zero, or at most six months below 1.9 million. Whether a rule may
reach this person ((a)(1) bargaining status, (a)(2) academy attendance) is not
modelled. -/
def extensionWithinLimits (c : City) (p : Applicant) : Bool :=
  p.probationExtension == 0 || (c.population < 1_900_000 && p.probationExtension ≤ 6)

/-- The applicant with a probation extension that breaks the length or population
limit of § 143.027(a) removed: one that is not `extensionWithinLimits` counts for
nothing, leaving the "one year". At 1.9 million or more the commission has no
power to extend. **A choice:** below that, a rule extending by more than six
months also counts for nothing, not for six; the text does not say what such a
rule does. The conditions in (a)(1) and (2) on who may be extended are not
checked. -/
def lawful (c : City) (p : Applicant) : Applicant :=
  if extensionWithinLimits c p then p else { p with probationExtension := 0 }

/-- Age at the end of the probationary period, § 143.027(a): one year plus any
extension, from the date of employment. The extension is taken as lawful;
`certifiable` applies `lawful` first. -/
abbrev ageAtProbationEnd (p : Applicant) : Nat := p.ageAtEmployment + 12 + p.probationExtension

/-- § 143.105, opening words: "at least 21 years of age at the end of the
probationary period". -/
def s105age (p : Applicant) : Bool := years 21 ≤ ageAtProbationEnd p

/-- § 143.105(1): armed forces service and an honorable discharge. -/
def s105_1 (p : Applicant) : Bool := p.honorableMilitary

/-- Hours that count toward § 143.105(2): academy hours up to 12. -/
abbrev countedHours (p : Applicant) : Nat := p.otherHours + min p.academyHours 12

/-- § 143.105(2): "at least 60 hours' credit ..., of which not more than 12
hours' credit may be earned for training at the police officer training
academy". "Of which" refers to the 60 qualifying hours: the route is met when
some 60 hours earned include at most 12 academy hours, that is, when the other
hours plus at most 12 academy hours reach 60. Academy credit beyond 12 is not
counted; it does not disqualify. -/
def s105_2 (p : Applicant) : Bool := 60 ≤ countedHours p

/-- § 143.105(3)(A): months as a TCOLE-licensed peace officer. -/
def s105_3A (p : Applicant) : Nat := p.tcoleMonths

/-- § 143.105(3)(B): months as a peace officer licensed by an acceptable,
substantially equivalent entity in another state; zero if it is not one. -/
def s105_3B (p : Applicant) : Nat := if p.otherStateEquivalent then p.otherStateMonths else 0

/-- § 143.105(3): "employed full-time for at least five years as a peace
officer licensed by: (A) ...; or (B) ...". The disjunction names the licensing
body during the five years, so each month as an officer licensed by (A) or (B)
counts, once (see the invariant on `otherStateMonths`). The text has no words
requiring five years under one body alone. -/
def s105_3 (p : Applicant) : Bool := years 5 ≤ s105_3A p + s105_3B p

/-- § 143.105 as a whole: the age rule and one of (1)–(3). -/
def s105 (p : Applicant) : Bool := s105age p && (s105_1 p || s105_2 p || s105_3 p)

/-- § 143.1051: fire, military service with an honorable discharge, or "at
least 15 hours of credit in any area of study at an accredited college or
university". No academy cap is stated, so all hours count. -/
def s1051 (p : Applicant) : Bool := p.honorableMilitary || 15 ≤ p.otherHours + p.academyHours

/-- What § 143.023 asks of certification beyond the examination age: (b) and
(d) for fire, (e) for police, and (f) for both. (f) is phrased as a duty of
"each police officer and fire fighter", but the chapter treats all of
§ 143.023 as requirements an applicant must meet: § 143.023(g) ("In addition
to meeting the requirements prescribed by this section, an applicant"),
§§ 143.105 and 143.1051 ("In addition to meeting the eligibility requirements
prescribed by Section 143.023, to be certified as eligible"), and
§§ 143.025(a), 143.1041(b)(3) (examinations open to a person who "meets the
requirements prescribed by this chapter"). -/
def baseCertifiable (dp : Dept) (p : Applicant) : Bool :=
  f p && match dp with
    | .police => e p
    | .fire => b p && d p

/-- Certification as eligible for a beginning position: the person sat the
examination under (a) (certification is from an eligibility list the
examination alone creates, §§ 143.025(b), 143.026(a), 143.1041(d)), meets
`baseCertifiable`, and, in a municipality of 1.5 million or more, § 143.105
(police, also § 143.023(g)) or § 143.1051 (fire), counting only a probation
extension within the length and population limits of § 143.027(a) (`lawful`).
Passing the examination and ranking on the list are not modelled. -/
def certifiable (c : City) (dp : Dept) (p : Applicant) : Bool :=
  a dp p && baseCertifiable dp p &&
    (!big c || match dp with
      | .police => s105 (lawful c p)
      | .fire => s1051 p)

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.LG, "143.002"), (.LG, "143.003"), (.LG, "143.021"), (.LG, "143.022"),
   (.LG, "143.023"), (.LG, "143.025"), (.LG, "143.026"), (.LG, "143.027"),
   (.LG, "143.101"), (.LG, "143.1041"), (.LG, "143.105"), (.LG, "143.1051"),
   (.GV, "419.002"), (.GV, "419.008"), (.OC, "1701.001")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### Age at the examination and at certification -/

/-- For a whole number of years, the fire examination band is exactly [18, 36). -/
theorem fire_exam_band (n : Nat) :
    aFire { ageAtExam := years n } = true ↔ 18 ≤ n ∧ n < 36 := by
  simp [aFire, years]
  omega

/-- Every age that may sit the fire examination may sit the police one. -/
theorem fire_exam_ages_are_police_exam_ages (p : Applicant) (h : aFire p = true) :
    aPolice p = true := by
  simp [aFire, aPolice] at *
  omega

/-- § 143.023(a) sets no upper age for the police examination (former (c) was
repealed in 2023): a 60-year-old may sit it, not the fire one. -/
theorem police_exam_has_no_upper_age :
    aPolice { ageAtExam := years 60 } = true ∧ aFire { ageAtExam := years 60 } = false := by
  decide

/-- (b) is measured at certification. A fire applicant who sits the
examination at 35 years 11 months and is certified at 36 met (a) and fails (b),
so cannot be certified though every other requirement is met. -/
theorem aged_out_between_exam_and_certification :
    ∃ p : Applicant, aFire p = true ∧ b p = false ∧
      certifiable { population := 50_000 } .fire p = false ∧
      certifiable { population := 50_000 } .fire { p with ageAtCertification := years 35 + 11 } = true :=
  ⟨{ ageAtExam := years 35 + 11, ageAtCertification := years 36, fireCertReqs := true,
     english := true }, by decide⟩

/-- If the examination comes first, a fire applicant who passed (a) and meets
(b) is certified at an age in [18, 36). The order is a hypothesis: the text
does not fix it. -/
theorem fire_certified_age_band (p : Applicant) (hx : aFire p = true) (hb : b p = true)
    (order : p.ageAtExam ≤ p.ageAtCertification) :
    years 18 ≤ p.ageAtCertification ∧ p.ageAtCertification < years 36 := by
  simp [aFire, b, years] at *
  omega

/-! ### The big-city rules -/

/-- §§ 143.105 and 143.1051 only add requirements: on the same facts, whoever
can be certified in any city can be certified in a city below 1.5 million. -/
theorem big_city_only_adds (c c' : City) (dp : Dept) (p : Applicant)
    (hc' : c'.population < 1_500_000) (h : certifiable c dp p = true) :
    certifiable c' dp p = true := by
  have hb : big c' = false := by simp [big]; omega
  simp only [certifiable, Bool.and_eq_true] at h
  simp only [certifiable, hb, Bool.not_false, Bool.true_or, Bool.and_true, Bool.and_eq_true]
  exact h.1

/-- Below 1.5 million, § 143.023 (with the examination) is the whole test. -/
theorem small_city_is_base (c : City) (dp : Dept) (p : Applicant) (h : c.population < 1_500_000) :
    certifiable c dp p = (a dp p && baseCertifiable dp p) := by
  have : big c = false := by simp [big]; omega
  simp [certifiable, this]

/-- And they add something for police: an applicant examined and hired at 18,
with no degree, service or experience, can be certified in a city of 1 million
and not in one of 2 million (21 at the end of probation fails). -/
theorem big_city_adds_something_police :
    let p : Applicant := { ageAtExam := years 18, ageAtEmployment := years 18,
                           tcoleReqs := true, english := true }
    certifiable { population := 1_000_000 } .police p = true ∧
    certifiable { population := 2_000_000 } .police p = false := by
  decide

/-- ... and for fire: examined and certified at 25, no service, 12 college hours. -/
theorem big_city_adds_something_fire :
    let p : Applicant := { ageAtExam := years 25, ageAtCertification := years 25,
                           fireCertReqs := true, english := true, otherHours := 12 }
    certifiable { population := 1_000_000 } .fire p = true ∧
    certifiable { population := 2_000_000 } .fire p = false := by
  decide

/-! ### The 60-hour route and its academy cap -/

/-- Academy hours beyond 12 never count toward § 143.105(2). -/
theorem academy_hours_over_12_do_not_count (p : Applicant) (n : Nat) (h : 12 ≤ n) :
    s105_2 { p with academyHours := n } = s105_2 { p with academyHours := 12 } := by
  simp [s105_2, countedHours, Nat.min_eq_right h]

/-- More academy credit never takes the route away. -/
theorem more_academy_credit_never_hurts (p : Applicant) (k : Nat) (h : s105_2 p = true) :
    s105_2 { p with academyHours := p.academyHours + k } = true := by
  simp only [s105_2, countedHours, decide_eq_true_eq] at *
  omega

/-- So the 60-hour route needs at least 48 hours from somewhere other than the academy. -/
theorem route2_needs_48_other_hours (p : Applicant) (h : s105_2 p = true) : 48 ≤ p.otherHours := by
  simp [s105_2, countedHours] at h
  omega

/-- 55 other hours and 15 academy hours: 55 + 5 academy hours make 60 of which
no more than 12 are academy credit, so (2) is met. -/
example : s105_2 { otherHours := 55, academyHours := 15 } = true := by decide

/-- 47 other hours and 13 academy hours: only 59 hours count. -/
example : s105_2 { otherHours := 47, academyHours := 13 } = false := by decide

/-- § 143.1051 has no academy cap: 15 academy hours alone meet it. -/
example : s1051 { academyHours := 15 } = true := by decide

/-! ### Five years as a peace officer -/

/-- Three years under TCOLE and two in a state with an equivalent licensing
entity are five years "as a peace officer licensed by" (A) or (B). -/
example : s105_3 { tcoleMonths := years 3, otherStateMonths := years 2,
                   otherStateEquivalent := true } = true := by decide

/-- Service in a state whose entity is not substantially equivalent does not count. -/
theorem nonequivalent_state_does_not_count (p : Applicant) (h : p.otherStateEquivalent = false) :
    s105_3 p = (years 5 ≤ p.tcoleMonths) := by
  simp [s105_3, s105_3A, s105_3B, h]

/-! ### Age 21 at the end of probation -/

/-- With an unextended one-year probation, "at least 21 years of age at the end
of the probationary period" means 20 on the date of employment. -/
theorem age_rule_at_hire (p : Applicant) (h : p.probationExtension = 0) :
    s105age p = true ↔ years 20 ≤ p.ageAtEmployment := by
  simp [s105age, ageAtProbationEnd, years, h]

/-- In `s105age` an extension never hurts: a longer probation ends at a greater
age. In `certifiable` one past the limits of § 143.027(a) is not counted. -/
theorem extension_monotone (p : Applicant) (k : Nat) (h : s105age p = true) :
    s105age { p with probationExtension := p.probationExtension + k } = true := by
  simp [s105age, ageAtProbationEnd] at *
  omega

/-- **An extension can decide the age rule.** Hired at 19 years 8 months in a
city of 1.6 million: under the one-year probation the officer is 20 years 8
months at its end and fails; a four-month extension, within the length and
population limits of § 143.027(a), makes it 21. So the age rule depends on
whether a commission rule extends this person's probation; since such a rule
is made in advance for a class defined by (a)(1) bargaining status and (a)(2)
academy attendance, that is normally knowable at certification. The
definitions take the extension as a given fact. -/
theorem extension_can_decide_age_rule :
    let c : City := { population := 1_600_000 }
    let p : Applicant := { ageAtEmployment := years 19 + 8 }
    s105age p = false ∧ extensionWithinLimits c { p with probationExtension := 4 } = true ∧
      s105age { p with probationExtension := 4 } = true := by
  decide

/-- At 1.9 million or more no extension is within the limits. -/
theorem no_extension_at_1_9_million (c : City) (p : Applicant) (hc : 1_900_000 ≤ c.population)
    (ha : extensionWithinLimits c p = true) : p.probationExtension = 0 := by
  simp [extensionWithinLimits] at ha
  omega

/-- So there the age rule is fixed at hire: whatever extension the facts carry,
certification is as if there were none. -/
theorem extension_ignored_at_1_9_million (c : City) (dp : Dept) (p : Applicant)
    (hc : 1_900_000 ≤ c.population) :
    certifiable c dp p = certifiable c dp { p with probationExtension := 0 } := by
  have h : ∀ q : Applicant, lawful c q = { q with probationExtension := 0 } := by
    intro q
    have : ¬ c.population < 1_900_000 := by omega
    cases q
    simp [lawful, extensionWithinLimits, this]
  cases dp
  · simp only [certifiable, h]; rfl
  · rfl

/-- A city of 2.3 million cannot extend probation, so an applicant hired at 19
is 20 at its end and may not be certified, whatever extension is claimed. -/
example : certifiable { population := 2_300_000 } .police
    { ageAtExam := years 19, ageAtEmployment := years 19, probationExtension := 12,
      honorableMilitary := true, tcoleReqs := true, english := true } = false := by decide

/-- In a city of 1.6 million a four-month extension counts for the applicant
hired at 19 years 8 months, and a seven-month one counts for nothing (the choice
in `lawful`). -/
example :
    let p : Applicant := { ageAtExam := years 19, ageAtEmployment := years 19 + 8,
                           honorableMilitary := true, tcoleReqs := true, english := true }
    certifiable { population := 1_600_000 } .police { p with probationExtension := 4 } = true ∧
    certifiable { population := 1_600_000 } .police { p with probationExtension := 7 } = false := by
  decide

/-! ### Worked cases -/

-- Houston-sized city, police: examined and hired at 20, honorable discharge,
-- TCOLE requirements met, reads and writes English.
example : certifiable { population := 2_300_000 } .police
    { ageAtExam := years 20, ageAtEmployment := years 20, honorableMilitary := true,
      tcoleReqs := true, english := true } = true := by
  decide
-- The same applicant without English cannot be certified (§ 143.023(f) via § 143.105).
example : certifiable { population := 2_300_000 } .police
    { ageAtExam := years 20, ageAtEmployment := years 20, honorableMilitary := true,
      tcoleReqs := true, english := false } = false := by
  decide
-- The same applicant a month younger at hire fails the age rule.
example : certifiable { population := 2_300_000 } .police
    { ageAtExam := years 20, ageAtEmployment := years 20 - 1, honorableMilitary := true,
      tcoleReqs := true, english := true } = false := by
  decide
-- A 50-year-old with 60 college hours: no upper age for police.
example : certifiable { population := 2_300_000 } .police
    { ageAtExam := years 50, ageAtEmployment := years 50, otherHours := 60,
      tcoleReqs := true, english := true } = true := by
  decide
-- Fire, small city: examined at 35, certified at 35 years 11 months qualifies; at 36 does not.
example : certifiable { population := 50_000 } .fire
    { ageAtExam := years 35, ageAtCertification := years 35 + 11, fireCertReqs := true,
      english := true } = true := by decide
example : certifiable { population := 50_000 } .fire
    { ageAtExam := years 35, ageAtCertification := years 36, fireCertReqs := true,
      english := true } = false := by decide
-- Fire, small city: a 17-year-old could not have sat the examination.
example : certifiable { population := 50_000 } .fire
    { ageAtExam := years 17, ageAtCertification := years 18, fireCertReqs := true,
      english := true } = false := by decide

namespace CaseLaw

/-- `s105_2`, `countedHours`, `academy_hours_over_12_do_not_count`,
`more_academy_credit_never_hurts`, `route2_needs_48_other_hours`. -/
def academyCapReading : OpenQuestion where
  sections := [(.LG, "143.105")]
  question := "In § 143.105(2), does 'of which not more than 12 hours' credit may be earned \
    for training at the police officer training academy' only stop academy hours beyond 12 \
    from counting toward the 60, or does an applicant whose college credit includes more than \
    12 academy hours fail the route?"
  assumed := "Academy hours beyond 12 simply do not count; they do not disqualify: the route \
    is met when other hours plus at most 12 academy hours reach 60 (`s105_2`, `countedHours`)."

/-- `s105_3`, `s105_3A`, `s105_3B`, and the five-year worked example. -/
def fiveYearsAcrossLicensors : OpenQuestion where
  sections := [(.LG, "143.105")]
  question := "Under § 143.105(3), may the five years of full-time employment as a licensed \
    peace officer be made up of months licensed under (A) (TCOLE) and months licensed under (B) \
    (an equivalent entity in another state), or must all five years be under one of them?"
  assumed := "Months under (A) and (B) add up, each month counted once (`s105_3`, with the \
    invariant on `otherStateMonths`)."

/-- `baseCertifiable`, `certifiable`, and the worked case without English. -/
def englishAtCertification : OpenQuestion where
  sections := [(.LG, "143.023"), (.LG, "143.105"), (.LG, "143.1051")]
  question := "§ 143.023(f) says each police officer and fire fighter 'must be able to read and \
    write English'. Is that a bar to certifying an applicant as eligible for a beginning position \
    in either department, as §§ 143.023(g), 143.105 and 143.1051 ('eligibility requirements \
    prescribed by Section 143.023') suggest, or only a duty of serving officers?"
  assumed := "It is a certification requirement for both departments in every municipality \
    (`baseCertifiable`, hence `certifiable`)."

/-- `lawful`, hence `certifiable`. -/
def overlongExtension : OpenQuestion where
  sections := [(.LG, "143.027"), (.LG, "143.105")]
  question := "Below 1.9 million, if a commission rule extends probation by more than the six \
    months § 143.027(a) allows, is the extension void, leaving one year, or good for six months, \
    for the age at 'the end of the probationary period' under § 143.105?"
  assumed := "Void: `lawful` counts an extension only if `extensionWithinLimits` holds, so one \
    over six months adds nothing."

theorem academyCapReading_settled : Settled academyCapReading := sorry
theorem fiveYearsAcrossLicensors_settled : Settled fiveYearsAcrossLicensors := sorry
theorem englishAtCertification_settled : Settled englishAtCertification := sorry
theorem overlongExtension_settled : Settled overlongExtension := sorry

end CaseLaw

end TxLaw.Rules.LG.CivilServiceEntryEligibility
