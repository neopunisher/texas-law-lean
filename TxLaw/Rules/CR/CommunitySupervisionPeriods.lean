import TxLaw.Rules.Core

/-!
# Code of Criminal Procedure arts. 42A.053, 42A.103, 42A.753: who may get judge-ordered community supervision, and for how long

Written from the official text as downloaded (Chapter 42A, added by Acts 2015,
84th Leg., ch. 770 (H.B. 2299), eff. Jan. 1, 2017; current through 2025).

**Modelled:**
* Art. 42A.053(c): the two sentences that bar judge-ordered community
  supervision (imprisonment over 10 years; confinement under Penal Code § 12.35).
* Art. 42A.053(d)–(f): the minimum and maximum periods of judge-ordered
  supervision. The felony minimum is the minimum prison term of the grade
  (Penal Code §§ 12.32–12.34, through `minConfinement` in Core); (e) raises it
  to five years for a felony described by art. 42A.453(b).
* Art. 42A.103(a)–(b): the periods of deferred adjudication supervision.
* Art. 42A.753(a)–(b): the ceilings on an extension after a violation, and
  (c): when the extension may be made.

**Stated as theorems:** every base maximum is within the 42A.753 ceiling where
that article states one (`regular_max_le_cap`, `deferred_max_le_cap`); for a
first, second or third degree felony on deferred adjudication the 42A.753(a)
ceiling equals the 42A.103(a) maximum, so the 42A.753 route alone cannot carry
the period past 10 years (`felony_deferred_ceiling_is_base`; 42A.757(e) lifts
that ceiling for 21.11/22.011/22.021 defendants, not modelled); 42A.753(a)
states no ceiling for a state jail felony, though 42A.103(c) lets a state jail
felony's deferred period be extended "in the manner provided by" 42A.753
(`stateJail_deferred_no_753_ceiling`); the minimum never exceeds the
maximum (`regular_min_le_max`, `deferred_min_le_max`); (e) only raises the
minimum (`e_never_lowers_minimum`); a Title 7 third degree felony can run
twice as long on deferred adjudication, or after extension, as under (d)
(`title7_deferred_twice_regular`, `title7_extension_doubles`); a motion filed
on the last day of the period does not open the 42A.753(c)(2) window
(`motion_on_last_day_is_late`); 42A.055(c), for jury-recommended supervision,
points to 42A.053(d) and (f) but not (e), so the five-year floor of (e) is not
carried over by those words (`jury_floor_omits_e`).

**Not modelled:** whether community supervision should be granted, and its
conditions; the offense bars of arts. 42A.054, 42A.056, 42A.059 and 42A.102;
jury-recommended supervision (art. 42A.055) beyond the period its (c) borrows; state jail felony supervision under Subchapter L (art.
42A.553 is read only to place the state jail gap); the extension for sex
offenders under art. 42A.757 (and its 42A.757(e), which lifts the 10-year
ceiling of 42A.753(a)); art. 42A.057 (vehicle burglary minimum); enhanced
punishment ranges (Penal Code § 12.42) and § 12.35(c); which offenses are
"under Title 7" or "under Chapter 481" (taken as given). Periods are in whole
months (10 years is 120 months); dates in 42A.753(c) are day numbers. This is
a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CR.CommunitySupervisionPeriods

/-! ## 1. Types -/

/-- What the period rules ask about the offense. -/
structure Offense where
  /-- The grade of the offense; "felony case" and "misdemeanor case" follow from it.
  42A.053(d)–(f), 42A.103(a)–(b), 42A.753(a). -/
  grade : Grade
  /-- The offense is under Title 7, Penal Code. 42A.053(d)(2)(B)(i) -/
  title7 : Bool := false
  /-- The offense is under Chapter 481, Health and Safety Code. 42A.053(d)(2)(B)(ii) -/
  ch481 : Bool := false
  /-- The offense is "a felony described by Article 42A.453(b)" (the child
  safety zone offenses). 42A.053(e), 42A.103(a) -/
  childSafetyZoneFelony : Bool := false
  /-- The defendant is charged with an offense "under Section 21.11, 22.011, or
  22.021, Penal Code". 42A.103(a) -/
  sexOffense : Bool := false
  deriving DecidableEq, Repr

/-- The sentence the defendant is "sentenced to serve". 42A.053(c) -/
inductive Sentence where
  /-- A term of imprisonment of so many whole months. 42A.053(c)(1) -/
  | imprisonment (months : Nat)
  /-- Imprisonment for life. 42A.053(c)(1) -/
  | life
  /-- A term of confinement under Penal Code § 12.35 (state jail). 42A.053(c)(2) -/
  | stateJail (days : Nat)
  /-- Anything else: county jail, or a fine only. -/
  | other
  deriving DecidableEq, Repr

/-- What 42A.753(b) asks about a misdemeanor defendant. -/
structure Unpaid where
  /-- "the defendant fails to pay a previously assessed fine, cost, or restitution". 42A.753(b)(1) -/
  failedToPay : Bool := false
  /-- "the judge determines that extending the supervision period increases the
  likelihood that the defendant will fully pay". 42A.753(b)(2) -/
  likelierToPay : Bool := false
  deriving DecidableEq, Repr

/-- When an extension under 42A.752(a)(2) is made, as day numbers. 42A.753(c).
The anniversary is an input because it is a calendar date; it is meant to be
the first anniversary of `periodEnd`. -/
structure Timing where
  /-- First day of the supervision period. 42A.753(c)(1). Expected to be at or
  before `periodEnd` (see `wellFormed`). -/
  periodStart : Nat
  /-- "the date the supervision period ends". 42A.753(c)(1)–(2) -/
  periodEnd : Nat
  /-- "the first anniversary of the date the supervision period ends".
  42A.753(c)(2). Expected to fall after `periodEnd` (see `wellFormed`). -/
  firstAnniversaryOfEnd : Nat
  /-- The day the court extends the period. 42A.753(c) -/
  actDay : Nat
  /-- The day "a motion for revocation of community supervision is filed", if any. 42A.753(c)(2) -/
  motionFiled : Option Nat := none
  deriving DecidableEq, Repr

/-- The timing inputs are consistent with the text's picture of a period: it
starts no later than it ends, and its first anniversary comes after its end
(`periodStart ≤ periodEnd < firstAnniversaryOfEnd`). Not a rule of 42A.753; a
condition on the inputs, used as a hypothesis where it matters. -/
def wellFormed (t : Timing) : Bool :=
  t.periodStart ≤ t.periodEnd && t.periodEnd < t.firstAnniversaryOfEnd

/-- Months in a year; "10 years" is `10 * monthsPerYear`. -/
def monthsPerYear : Nat := 12

/-- A term from Core in whole months, when it is a number of years (or none at
all). Days and life are not converted. -/
def termMonths : Term → Option Nat
  | .none => some 0
  | .years n => some (n * monthsPerYear)
  | .days _ => none
  | .life => none

/-! ## 2. The text, clause by clause -/

/-- 42A.053(c)(1): not eligible if sentenced to "a term of imprisonment that
exceeds 10 years". **A choice:** life imprisonment counts as exceeding 10 years;
the text speaks of "a term" and does not name life. -/
def c1 : Sentence → Bool
  | .imprisonment m => 10 * monthsPerYear < m
  | .life => true
  | _ => false

/-- 42A.053(c)(2): not eligible if sentenced to "a term of confinement under
Section 12.35, Penal Code". -/
def c2 : Sentence → Bool
  | .stateJail _ => true
  | _ => false

/-- 42A.053(c): eligible for community supervision "under this article" unless
(c)(1) or (c)(2) applies. -/
def eligible (s : Sentence) : Bool := !(c1 s || c2 s)

/-- 42A.053(d)(1): in a felony case, "the minimum period of community
supervision is the same as the minimum term of imprisonment applicable to the
offense". `none` where the grade's minimum is not a term of years (state jail,
capital) or the case is not a felony. **A choice:** "applicable to the offense"
is read as the grade's ordinary range (Penal Code §§ 12.32–12.34), not an
enhanced one. -/
def d1 (o : Offense) : Option Nat :=
  if o.grade.isFelony then termMonths (minConfinement o.grade) else none

/-- 42A.053(d)(2)(B): "five years, for any of the following third degree
felonies: (i) ... under Title 7, Penal Code; and (ii) ... under Chapter 481,
Health and Safety Code". -/
def d2B (o : Offense) : Bool := o.grade == .third && (o.title7 || o.ch481)

/-- 42A.053(d)(2)(A): "10 years, for a felony other than a third degree felony
described by Paragraph (B)". -/
def d2A (o : Offense) : Bool := o.grade.isFelony && !d2B o

/-- 42A.053(d)(2): the felony maximum, in months. -/
def d2 (o : Offense) : Nat := if d2B o then 5 * monthsPerYear else 10 * monthsPerYear

/-- 42A.053(e): "Notwithstanding Subsection (d), the minimum period ... for a
felony described by Article 42A.453(b) is five years." -/
def e (o : Offense) : Bool := o.grade.isFelony && o.childSafetyZoneFelony

/-- 42A.053(f): "The maximum period of community supervision in a misdemeanor
case is two years." -/
def f : Nat := 2 * monthsPerYear

/-- The minimum period of judge-ordered supervision, in months: (e) if it
applies, else (d)(1). `none`: 42A.053 states no minimum in months (every
misdemeanor; state jail and capital felonies). -/
def minRegular (o : Offense) : Option Nat := if e o then some (5 * monthsPerYear) else d1 o

/-- The maximum period of judge-ordered supervision, in months: (d)(2) for a
felony, (f) for a misdemeanor. For a state jail felony the value (10 years) is
the literal (d)(2)(A) reading, "a felony other than" a (d)(2)(B) felony; it is
reached only if 42A.053 applies at all, which it does not for a defendant
sentenced to confinement under § 12.35 (`c2`). State jail supervision on
conviction under Subchapter L (art. 42A.553: five years, extendable to ten) is
not modelled. -/
def maxRegular (o : Offense) : Nat := if o.grade.isFelony then d2 o else f

/-- Art. 42A.055(c): when a jury recommends supervision, "the judge shall place
the defendant on community supervision for any period permitted under Articles
42A.053(d) and (f)". **A choice:** the literal reading, floor (d)(1) alone:
42A.055(c) names (d) and (f) only, and (e) is limited to supervision "under this
article" (42A.053). Whether (e) also binds the jury case is not settled by the
text (see `jury_floor_omits_e`).

The other side: (e) begins "Notwithstanding Subsection (d)", so it can be
argued that under five years is not a period "permitted under" 42A.053(d) for
such a felony.

Earlier text (former art. 42.12; no dated rule is modelled, because the words
of its § 3(f) are not in this project). § 4(b) likewise named only §§ 3(b) and
3(c). Before H.B. 1678 (80th Leg., 2007), § 3(b) opened "Except as provided by
Subsection (f)", so the provision § 4(b) pointed to itself gave way to § 3(f);
H.B. 1678 struck those words for a defendant initially placed on community
supervision on or after 1 September 2007. By contrast, H.B. 1887 (80th Leg.)
wrote the vehicle burglary floor twice, as § 3(h) for the judge and § 4(f) for
the jury. H.B. 2299 (2015), which made 42A.053(e) out of the former article,
says "no substantive change in the law is intended" (§ 4.01).

*Mayes v. State*, No. PD-1633-10 (Tex. Crim. App. 2011), applying former art.
42.12, said a jury charged with a five-year minimum on its recommendation "was
properly instructed"; the opinion does not discuss whether § 4(b) reached
§ 3(f). -/
def minJury (o : Offense) : Option Nat := d1 o

/-- 42A.103(a), first sentence: "In a felony case, the period of deferred
adjudication community supervision may not exceed 10 years." -/
def a103max : Nat := 10 * monthsPerYear

/-- 42A.103(a), second sentence: for a defendant charged with a felony under
§ 21.11, 22.011 or 22.021 "regardless of the age of the victim", or a felony
described by 42A.453(b), the period "may not be less than five years". -/
def a103min (o : Offense) : Bool :=
  o.grade.isFelony && (o.sexOffense || o.childSafetyZoneFelony)

/-- 42A.103(b): "In a misdemeanor case, the period ... may not exceed two years." -/
def b103max : Nat := 2 * monthsPerYear

/-- The maximum deferred adjudication period, in months. -/
def maxDeferred (o : Offense) : Nat := if o.grade.isFelony then a103max else b103max

/-- The minimum deferred adjudication period, in months; 0 where 42A.103 states none. -/
def minDeferred (o : Offense) : Nat := if a103min o then 5 * monthsPerYear else 0

/-- 42A.753(a): "the period of community supervision in a first, second, or
third degree felony case may not exceed 10 years and ... in a misdemeanor case
may not exceed three years". `none`: the subsection names no ceiling for the
grade (state jail, capital). -/
def a753 : Grade → Option Nat
  | .first | .second | .third => some (10 * monthsPerYear)
  | .classA | .classB | .classC => some (3 * monthsPerYear)
  | .stateJail | .capital => none

/-- 42A.753(b): both "the defendant fails to pay" and the judge's determination. -/
def b753 (u : Unpaid) : Bool := u.failedToPay && u.likelierToPay

/-- The ceiling on an extended period under 42A.753(a)–(b), in months: in a
misdemeanor case meeting (b), "an additional two years beyond the three-year
limit". -/
def cap753 (g : Grade) (u : Unpaid) : Option Nat :=
  if g.isMisdemeanor && b753 u then some ((3 + 2) * monthsPerYear) else a753 g

/-- 42A.753(c)(1): "at any time during the supervision period". **A choice:**
both the first and the last day are in the period. -/
def c1_753 (t : Timing) : Bool := t.periodStart ≤ t.actDay && t.actDay ≤ t.periodEnd

/-- 42A.753(c)(2): "before the first anniversary of the date the supervision
period ends, if a motion for revocation ... is filed before the date the
supervision period ends". -/
def c2_753 (t : Timing) : Bool :=
  t.actDay < t.firstAnniversaryOfEnd &&
    match t.motionFiled with
    | some m => m < t.periodEnd
    | none => false

/-- 42A.753(c): the extension is timely under (c)(1) or (c)(2). -/
def timely (t : Timing) : Bool := c1_753 t || c2_753 t

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CR, "42A.053"), (.CR, "42A.103"), (.CR, "42A.753"), (.CR, "42A.001"),
   (.CR, "42A.054"), (.CR, "42A.055"), (.CR, "42A.056"), (.CR, "42A.057"),
   (.CR, "42A.102"), (.CR, "42A.453"), (.CR, "42A.551"), (.CR, "42A.553"),
   (.CR, "42A.752"), (.CR, "42A.757"), (.PE, "12.32"), (.PE, "12.33"),
   (.PE, "12.34"), (.PE, "12.35"), (.PE, "25.02"), (.PE, "30.02")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- The 10-year line of 42A.053(c)(1) is exclusive: exactly 10 years of
imprisonment leaves the defendant eligible; one month more does not. -/
theorem ten_years_is_the_line (m : Nat) :
    eligible (.imprisonment m) = true ↔ m ≤ 120 := by
  by_cases hm : 120 < m
  · have : ¬ m ≤ 120 := by omega
    simp [eligible, c1, c2, monthsPerYear, hm, this]
  · have : m ≤ 120 := by omega
    simp [eligible, c1, c2, monthsPerYear, hm, this]

/-- The felony minimum under (d)(1) for the three grades where it is a term of
years: five years for first degree, two for second and third (§§ 12.32–12.34). -/
theorem d1_values :
    d1 { grade := .first } = some 60 ∧ d1 { grade := .second } = some 24 ∧
    d1 { grade := .third } = some 24 := by decide

/-- (e) works only as a floor: for a first, second or third degree felony, the
minimum with (e) is never below the (d)(1) minimum. -/
theorem e_never_lowers_minimum (o : Offense)
    (h : o.grade = .first ∨ o.grade = .second ∨ o.grade = .third) :
    ∃ m n, d1 o = some m ∧ minRegular o = some n ∧ m ≤ n := by
  obtain ⟨g, t7, c, z, s⟩ := o
  rcases h with h | h | h <;> subst h <;> cases z <;>
    simp [d1, minRegular, e, termMonths, minConfinement, Grade.isFelony, Grade.rank,
      monthsPerYear]

/-- Under 42A.053, for a first, second or third degree felony the minimum
never exceeds the maximum, whatever (d)(2)(B) and (e) say about the offense.
(The tightest case: a third degree felony that met both (e) and (d)(2)(B)
would have its period fixed at exactly five years.) -/
theorem regular_min_le_max (o : Offense)
    (h : o.grade = .first ∨ o.grade = .second ∨ o.grade = .third) :
    ∃ n, minRegular o = some n ∧ n ≤ maxRegular o := by
  obtain ⟨g, t7, c, z, s⟩ := o
  rcases h with h | h | h <;> subst h <;> cases t7 <;> cases c <;> cases z <;>
    simp [d1, d2, d2B, minRegular, maxRegular, e, termMonths, minConfinement,
      Grade.isFelony, Grade.rank, monthsPerYear]

/-- **The five-year floor of 42A.053(e) is not carried into jury-recommended
supervision.** For a third degree felony described by 42A.453(b), such as
prohibited sexual conduct under Penal Code § 25.02 (not barred by 42A.056), a
judge placing the defendant under 42A.053 must impose at least five years, but
42A.055(c) directs a judge following a jury's recommendation to "any period
permitted under Articles 42A.053(d) and (f)", whose floor is two years. The
text does not say whether (e) also binds the jury case. -/
theorem jury_floor_omits_e :
    ∃ o : Offense, minRegular o = some 60 ∧ minJury o = some 24 :=
  ⟨{ grade := .third, childSafetyZoneFelony := true }, by decide⟩

/-- Under 42A.103 the minimum never exceeds the maximum. -/
theorem deferred_min_le_max (o : Offense) : minDeferred o ≤ maxDeferred o := by
  unfold minDeferred maxDeferred a103min
  cases h : o.grade.isFelony <;> simp [a103max, b103max, monthsPerYear] <;> split <;> omega

/-- **The extension ceilings are at least the base maxima.** Wherever 42A.753(a)
names a ceiling, it is at least the 42A.053 maximum, so 42A.053(g) never meets
a ceiling lower than the period it extends. -/
theorem regular_max_le_cap (o : Offense) (u : Unpaid)
    (h₁ : o.grade ≠ .stateJail) (h₂ : o.grade ≠ .capital) :
    ∃ c, cap753 o.grade u = some c ∧ maxRegular o ≤ c := by
  obtain ⟨g, t7, ch, z, s⟩ := o
  cases g <;> simp at h₁ h₂ <;>
    simp [cap753, a753, maxRegular, d2, d2B, f, Grade.isFelony, Grade.isMisdemeanor,
      Grade.rank, monthsPerYear] <;> split <;> simp

/-- The same for deferred adjudication under 42A.103(c). -/
theorem deferred_max_le_cap (o : Offense) (u : Unpaid)
    (h₁ : o.grade ≠ .stateJail) (h₂ : o.grade ≠ .capital) :
    ∃ c, cap753 o.grade u = some c ∧ maxDeferred o ≤ c := by
  obtain ⟨g, t7, ch, z, s⟩ := o
  cases g <;> simp at h₁ h₂ <;>
    simp [cap753, a753, maxDeferred, a103max, b103max, Grade.isFelony,
      Grade.isMisdemeanor, Grade.rank, monthsPerYear] <;> split <;> simp

/-- For a first, second or third degree felony on deferred adjudication, the
42A.753(a) ceiling equals the 42A.103(a) maximum: an extension made through
42A.753 alone can lengthen a shorter period but never past 10 years. This says
nothing about the other route 42A.103(c) names: for a defendant on deferred
adjudication for § 21.11, 22.011 or 22.021, 42A.757(b) allows up to 10
additional years and 42A.757(e) lifts the 42A.753(a) ceiling (not modelled). -/
theorem felony_deferred_ceiling_is_base (o : Offense) (u : Unpaid)
    (h : o.grade = .first ∨ o.grade = .second ∨ o.grade = .third) :
    cap753 o.grade u = some (maxDeferred o) := by
  rcases h with h | h | h <;>
    simp [h, cap753, a753, maxDeferred, a103max, Grade.isFelony, Grade.isMisdemeanor,
      Grade.rank]

/-- (d)(2)(A) and (d)(2)(B) split the felonies between them: for every felony
exactly one applies, and the maximum is 10 years exactly when (d)(2)(A) does. -/
theorem d2A_iff_not_d2B (o : Offense) (h : o.grade.isFelony = true) :
    d2A o = !d2B o ∧ (d2 o = 120 ↔ d2A o = true) := by
  cases hb : d2B o <;> simp [d2A, d2, h, hb, monthsPerYear]

/-- 42A.753(a) names a ceiling for every grade except state jail and capital
felonies. -/
theorem no_ceiling_iff (g : Grade) (u : Unpaid) :
    cap753 g u = none ↔ g = .stateJail ∨ g = .capital := by
  cases g <;> simp [cap753, a753, Grade.isMisdemeanor, Grade.rank] <;> split <;> simp

/-- **42A.753(a) is silent on state jail felonies.** A state jail felony on
deferred adjudication has a 10-year maximum under 42A.103(a), and 42A.103(c)
lets the judge "extend the maximum period ... in the manner provided by Article
42A.753"; 42A.753(a) caps only "a first, second, or third degree felony case"
and "a misdemeanor case". So these sections state no ceiling on the extended
period. Art. 42A.553(a), which caps state jail supervision at 10 years after
extension, speaks only of supervision "under this subchapter" (Subchapter L,
supervision on conviction), and does not by its words reach deferred
adjudication. Whether 42A.103(a)'s "may not exceed 10 years", or 42A.553(a) by
analogy, still bounds the extended period is not settled by this text.
The `none` below comes from `a753`'s choice not to invent a number where
42A.753(a) names none: the theorem records that silence; it does not prove the
extended period is unbounded. -/
theorem stateJail_deferred_no_753_ceiling :
    ∃ (o : Offense) (u : Unpaid), o.grade = .stateJail ∧ o.grade.isFelony = true ∧
      maxDeferred o = 120 ∧ cap753 o.grade u = none :=
  ⟨{ grade := .stateJail }, {}, by decide⟩

/-- For a misdemeanor, (b) adds exactly two years to the three-year ceiling of
(a), and only when both (b)(1) and (b)(2) hold. -/
theorem misdemeanor_ceiling (g : Grade) (u : Unpaid) (h : g.isMisdemeanor = true) :
    cap753 g u = some (if u.failedToPay && u.likelierToPay then 60 else 36) := by
  cases g <;> simp [Grade.isMisdemeanor, Grade.rank] at h <;>
    cases u with
    | mk p l => cases p <;> cases l <;>
        simp [cap753, a753, b753, Grade.isMisdemeanor, Grade.rank, monthsPerYear]

/-- A third degree felony under Title 7 (or Chapter 481) can run twice as long
on deferred adjudication as under 42A.053: (d)(2)(B)'s five-year cap has no
counterpart in 42A.103(a). -/
theorem title7_deferred_twice_regular (o : Offense) (h : o.grade = .third) (ht : o.title7 = true) :
    maxRegular o = 60 ∧ maxDeferred o = 120 := by
  simp [maxRegular, maxDeferred, d2, d2B, a103max, h, ht, Grade.isFelony, Grade.rank,
    monthsPerYear]

/-- After a violation, the same Title 7 third degree felony can be extended to
10 years: 42A.053(g) lifts (d)(2) and 42A.753(a) caps any third degree felony
at 10 years. -/
theorem title7_extension_doubles (o : Offense) (u : Unpaid) (h : o.grade = .third)
    (ht : o.title7 = true) :
    cap753 o.grade u = some (2 * maxRegular o) := by
  simp [cap753, a753, maxRegular, d2, d2B, h, ht, Grade.isFelony, Grade.isMisdemeanor,
    Grade.rank, monthsPerYear]

/-- Past the end of the period, an extension is timely only through (c)(2):
before the first anniversary, on a motion filed before the period ended. -/
theorem late_extension_needs_motion (t : Timing) (h : t.periodEnd < t.actDay) :
    timely t = true ↔
      t.actDay < t.firstAnniversaryOfEnd ∧ ∃ m, t.motionFiled = some m ∧ m < t.periodEnd := by
  obtain ⟨s, en, an, d, mo⟩ := t
  simp only at h
  cases mo <;> simp [timely, c1_753, c2_753] <;> omega

/-- On well-formed inputs, an extension made on the last day of the period is
timely under (c)(1), with or without a motion. -/
theorem last_day_is_timely (t : Timing) (hw : wellFormed t = true)
    (hd : t.actDay = t.periodEnd) : timely t = true := by
  simp [wellFormed] at hw
  simp [timely, c1_753, hd, hw.1]

/-- **A motion filed on the last day is late for (c)(2).** The motion must be
filed "before the date the supervision period ends". With the period ending on
day 1000 and the court acting on day 1001, a motion filed on day 1000 does not
support the extension; one filed on day 999 does. -/
theorem motion_on_last_day_is_late :
    timely { periodStart := 0, periodEnd := 1000, firstAnniversaryOfEnd := 1365,
             actDay := 1001, motionFiled := some 1000 } = false ∧
    timely { periodStart := 0, periodEnd := 1000, firstAnniversaryOfEnd := 1365,
             actDay := 1001, motionFiled := some 999 } = true := by
  simp [timely, c1_753, c2_753]

/-! ### Worked cases -/

-- The timing used in `motion_on_last_day_is_late` is well formed.
example : wellFormed { periodStart := 0, periodEnd := 1000, firstAnniversaryOfEnd := 1365,
                       actDay := 1001, motionFiled := some 1000 } = true := by
  simp [wellFormed]
-- Ten years in prison: eligible; life or state jail confinement: not.
example : eligible (.imprisonment 120) = true := by decide
example : eligible .life = false := by decide
example : eligible (.stateJail 365) = false := by decide
-- Third degree theft (Title 7): 2 to 5 years of supervision under 42A.053.
example : minRegular { grade := .third, title7 := true } = some 24 ∧
    maxRegular { grade := .third, title7 := true } = 60 := by decide
-- Third degree possession under Chapter 481: the same cap.
example : maxRegular { grade := .third, ch481 := true } = 60 := by decide
-- Third degree assault (not Title 7 or ch. 481): up to 10 years.
example : maxRegular { grade := .third } = 120 := by decide
-- Third degree prohibited sexual conduct (§ 25.02, a 42A.453(b) felony not barred by
-- 42A.054(a)): minimum five years by (e).
example : minRegular { grade := .third, childSafetyZoneFelony := true } = some 60 := by decide
-- Deferred adjudication for second degree sexual assault: 5 to 10 years.
example : minDeferred { grade := .second, sexOffense := true } = 60 ∧
    maxDeferred { grade := .second, sexOffense := true } = 120 := by decide
-- Class A misdemeanor: 2 years; extended to 3, or 5 with unpaid restitution.
example : maxRegular { grade := .classA } = 24 := by decide
example : cap753 .classA {} = some 36 := by decide
example : cap753 .classA { failedToPay := true, likelierToPay := true } = some 60 := by decide
-- Unpaid restitution alone, without the judge's determination, adds nothing.
example : cap753 .classA { failedToPay := true } = some 36 := by decide

namespace CaseLaw

/-- `c1`, `eligible` and the `eligible .life` example depend on this. -/
def lifeExceedsTenYears : OpenQuestion where
  sections := [(.CR, "42A.053")]
  question := "Does a sentence of life imprisonment count as \"a term of imprisonment that \
    exceeds 10 years\" under art. 42A.053(c)(1), which does not name life?"
  assumed := "Yes: `c1` treats life as exceeding 10 years, so a life sentence bars \
    judge-ordered community supervision."

/-- `d1`, `minRegular`, `minJury`, `d1_values` and the worked cases depend on this. -/
def minimumTermIsOrdinaryRange : OpenQuestion where
  sections := [(.CR, "42A.053"), (.PE, "12.32"), (.PE, "12.33"), (.PE, "12.34")]
  question := "Is \"the minimum term of imprisonment applicable to the offense\" in \
    art. 42A.053(d)(1) the minimum of the offense grade's ordinary range (Penal Code \
    §§ 12.32–12.34), or the minimum of the range that applies after enhancement?"
  assumed := "The grade's ordinary range: `d1` uses `minConfinement` of the grade, \
    ignoring enhancement under Penal Code § 12.42."

/-- `minJury` and `jury_floor_omits_e` depend on this. -/
def juryCaseFiveYearFloor : OpenQuestion where
  sections := [(.CR, "42A.055"), (.CR, "42A.053")]
  question := "When a jury recommends community supervision, art. 42A.055(c) permits \
    \"any period permitted under Articles 42A.053(d) and (f)\". Does the five-year minimum \
    of art. 42A.053(e) for a felony described by art. 42A.453(b), which applies \
    \"under this article\", also bind the jury-recommended case?"
  assumed := "No: `minJury` is the (d)(1) minimum alone, so a third degree felony \
    described by 42A.453(b) has a two-year floor on a jury recommendation. Against it: \
    Mayes v. State (Tex. Crim. App. 2011), applying former art. 42.12, stated a five-year \
    minimum for a jury recommendation without discussing this point."

/-- `a753`, `cap753`, `no_ceiling_iff` and `stateJail_deferred_no_753_ceiling` depend on this. -/
def stateJailExtensionCeiling : OpenQuestion where
  sections := [(.CR, "42A.753"), (.CR, "42A.103"), (.CR, "42A.553")]
  question := "Art. 42A.753(a) caps extended supervision only in \"a first, second, or \
    third degree felony case\" and \"a misdemeanor case\". When a state jail felony \
    deferred adjudication period is extended under art. 42A.103(c) \"in the manner \
    provided by\" art. 42A.753, what ceiling applies: none, the 10-year maximum of \
    art. 42A.103(a), or the 10-year cap of art. 42A.553(a) by analogy?"
  assumed := "The model states no number: `a753` returns `none` for a state jail (and \
    capital) felony rather than inventing a ceiling the text of 42A.753(a) does not name."

/-- `c1_753`, `timely` and `last_day_is_timely` depend on this. -/
def periodIncludesLastDay : OpenQuestion where
  sections := [(.CR, "42A.753")]
  question := "Under art. 42A.753(c)(1), is an extension made on the day the supervision \
    period ends (or the day it begins) made \"during the supervision period\"?"
  assumed := "Yes: `c1_753` includes both the first and the last day of the period."

def lifeExceedsTenYears_statute : StatuteAnswer lifeExceedsTenYears where
  citation := "Tex. Code Crim. Proc. art. 42A.053(c)(1)"
  code := .CR
  sect := "42A.053"
  words := "a term of imprisonment that exceeds 10 years"
  holding := "A life sentence is imprisonment for longer than 10 years, so the defendant is not eligible \
    for judge-ordered community supervision. The contrary reading would allow suspending a \
    life sentence but not an 11-year one."
  changed := false

theorem minimumTermIsOrdinaryRange_settled : Settled minimumTermIsOrdinaryRange := sorry
theorem juryCaseFiveYearFloor_settled : Settled juryCaseFiveYearFloor := sorry
theorem stateJailExtensionCeiling_settled : Settled stateJailExtensionCeiling := sorry
theorem periodIncludesLastDay_settled : Settled periodIncludesLastDay := sorry

end CaseLaw

end TxLaw.Rules.CR.CommunitySupervisionPeriods
