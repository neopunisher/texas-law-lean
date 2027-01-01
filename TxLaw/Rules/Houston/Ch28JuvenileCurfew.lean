import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 28, Article V: juvenile curfew

Written from the printed code (Supplement No. 92), §§ 28-171 to 28-176: the
curfew hours, who is a minor, the minor's and the parent's offenses, the
thirteen defenses, the citation conditions and the $50 fine.

What the text leaves open, each stated as a theorem:

* **State law now forbids the article.** Local Government Code § 370.008,
  added in 2023, says a political subdivision "may not adopt or enforce an
  order, ordinance, or other measure that imposes a curfew to regulate the
  movements or actions of persons younger than 18 years of age", except
  emergency-management curfews under Government Code chapter 418. Article V
  is such a curfew and is still printed (`curfew_preempted`). The editor's
  note still describes three-year reviews under § 370.002, which is no longer
  in the Local Government Code.
* **Friday and Saturday nights start later.** Night curfew runs from 11 p.m.
  Sunday to Thursday, but only from midnight on Saturday and Sunday mornings;
  every day's midnight-to-6 a.m. is covered (`every_early_morning_covered`,
  `friday_eleven_pm_free`).
* **A 17-year-old is neither minor nor adult.** "Minor means any person under
  17"; "Adult means an individual who has attained the age of 18". A
  17-year-old is free of the curfew, but cannot be the "adult designated by
  his or her parent" whose company is a defense (`seventeen_is_neither`).

Not modelled: whether a constitutional right is at stake (defense (9)), the
teen-court referral and expunction notice (§ 28-176(b), (c)).
A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch28JuvenileCurfew

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state prohibition, and the Family Code chapter defense (10) cites. -/
def cites : List (Code × String) := [(.LG, "370.008"), (.FA, "31.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String := ["28-171", "28-172", "28-173", "28-175", "28-176"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Definitions: § 28-171 -/

/-- "Sunday, Monday, Tuesday, Wednesday or Thursday". -/
def Weekday.schoolNight : Weekday → Bool
  | .friday | .saturday => false
  | _ => true

def Weekday.isWeekday : Weekday → Bool
  | .saturday | .sunday => false
  | _ => true

/-- "Minor means any person under 17 years of age." -/
def isMinor (age : Nat) : Bool := age < 17

/-- "Adult means an individual who has attained the age of 18." -/
def isAdult (age : Nat) : Bool := 18 ≤ age

/-- § 28-171 "Curfew hours", night part, by minute of the day: "between the
hours of 11:00 p.m. on any Sunday, Monday, Tuesday, Wednesday or Thursday and
6:00 a.m. of the following day, or between the hours of 12:00 a.m. (midnight)
and 6:00 a.m. on any Saturday or Sunday". **A choice:** 11:00 p.m. and
midnight included, 6:00 a.m. excluded. -/
def nightCurfew (d : Weekday) (minute : Nat) : Bool :=
  (Weekday.schoolNight d && hm 23 0 ≤ minute) ||                   -- 11 p.m. to midnight
  (Weekday.schoolNight d.prev && minute < hm 6 0) ||                -- the following morning
  ((d == .saturday || d == .sunday) && minute < hm 6 0)     -- weekend mornings

/-- The daytime part, "between 9:00 a.m. and 2:30 p.m. on a Monday ...
Friday", only when ordered, "not to exceed 180 consecutive days". -/
def dayCurfew (d : Weekday) (minute : Nat) (ordered : Bool) : Bool :=
  ordered && Weekday.isWeekday d && hm 9 0 ≤ minute && minute < hm 14 30

def dayOrderOk (consecutiveDays : Nat) : Bool := consecutiveDays ≤ 180

/-! ## 2. Offense and defenses: §§ 28-172, 28-173 -/

/-- § 28-173: the defenses as facts. -/
structure Defenses where
  withParent : Bool
  /-- age of a companion the parent designated, if any -/
  designatedCompanionAge : Option Nat
  emergencyErrand : Bool
  schoolReligiousGovActivity : Bool
  work : Bool
  sidewalkInFrontOfHome : Bool
  parentErrand : Bool
  inInterstateVehicle : Bool
  constitutionalActivity : Bool
  marriedOrEmancipated : Bool
  /-- (11): summer break, school holiday, or graduated -/
  noSchoolToday : Bool
  /-- (12): the next day is a school holiday -/
  holidayTomorrow : Bool
  supervisedRecreation : Bool

/-- Whether any defense applies at this minute. -/
def defense (f : Defenses) (minute : Nat) (daytime : Bool) : Bool :=
  f.withParent ||
  (match f.designatedCompanionAge with
   | some a => isAdult a
   | none => false) ||
  f.emergencyErrand || f.schoolReligiousGovActivity || f.work || f.sidewalkInFrontOfHome ||
  f.parentErrand || f.inInterstateVehicle || f.constitutionalActivity || f.marriedOrEmancipated ||
  (daytime && f.noSchoolToday) ||                           -- (11)
  (hm 23 0 ≤ minute && f.holidayTomorrow) ||                -- (12) 11 p.m. to midnight
  f.supervisedRecreation

/-- § 28-172(a): a minor knowingly in a public place during curfew hours,
with no § 28-173 defense. -/
def offense (age : Nat) (d : Weekday) (minute : Nat) (dayOrdered inPublic knowingly : Bool)
    (f : Defenses) : Bool :=
  let day := dayCurfew d minute dayOrdered
  isMinor age && inPublic && knowingly && (nightCurfew d minute || day) && !defense f minute day

/-- § 28-172(b): "unlawful for the parent or guardian having legal custody of a
minor to knowingly allow or permit the minor to be in violation of the curfew
imposed in section 28-172(a)". **A choice:** `minorInViolation` is `offense`
for the child, so the child must be out "knowingly", as (a) requires, and not
merely out during curfew hours. It already takes the § 28-173 defenses; they
are defenses "to prosecution under section 28-172", so they reach the parent
too. -/
def parentOffense (hasLegalCustody knowinglyAllows minorInViolation : Bool) : Bool :=
  hasLegalCustody && knowinglyAllows && minorInViolation

/-- No defenses. -/
def none_ : Defenses :=
  ⟨false, none, false, false, false, false, false, false, false, false, false, false, false⟩

/-! ## 3. Enforcement and penalty: §§ 28-175, 28-176 -/

/-- § 28-175(a)–(c): a citation only if the officer concluded the minor is
not homeless and could not reach a parent. -/
def citationAllowed (homeless parentReached : Bool) : Bool := !homeless && !parentReached

/-- § 28-175(f): daytime curfew posted "at least seven days before". -/
def dayNoticeOk (days : Nat) : Bool := 7 ≤ days

/-- § 28-176(a): "a fine not to exceed $50.00". -/
def maxFine : Cents := dollars 50

/-! ## 4. Statements and proofs -/

/-- Local Government Code § 370.008 forbids a curfew on persons younger than
18 except under Government Code chapter 418; Article V imposes one on persons
younger than 17, outside any emergency. -/
def stateAllowsCurfew (youngestCovered : Nat) (emergencyManagement : Bool) : Bool :=
  emergencyManagement || 18 ≤ youngestCovered

/-- Article V covers ages 0 to 16, so § 370.008 forbids it outside chapter 418;
yet as printed it still makes a 16-year-old out at midnight an offender. -/
theorem curfew_preempted :
    stateAllowsCurfew 0 false = false ∧ stateAllowsCurfew 0 true = true ∧
    offense 16 .monday 0 false true true none_ = true := by decide

/-- From midnight to 6 a.m. every day of the week is under curfew. -/
theorem every_early_morning_covered (d : Weekday) (m : Nat) (h : m < hm 6 0) : nightCurfew d m = true := by
  cases d <;> simp [nightCurfew, Weekday.schoolNight, Weekday.prev, h]

/-- 11:30 p.m. Friday and Saturday is free; 11:30 p.m. Thursday is not. -/
theorem friday_eleven_pm_free :
    nightCurfew .friday (hm 23 30) = false ∧ nightCurfew .saturday (hm 23 30) = false ∧
    nightCurfew .thursday (hm 23 30) = true := by decide

/-- 6 a.m. to 11 p.m. has no night curfew on any day. -/
theorem day_free (d : Weekday) (m : Nat) (h1 : hm 6 0 ≤ m) (h2 : m < hm 23 0) :
    nightCurfew d m = false := by
  have a : ¬ m < hm 6 0 := by simp only [hm] at *; omega
  have b : ¬ hm 23 0 ≤ m := by simp only [hm] at *; omega
  cases d <;> simp [nightCurfew, a, b]

/-- A 17-year-old is neither: not under curfew, and not an adult companion. -/
theorem seventeen_is_neither :
    isMinor 17 = false ∧ isAdult 17 = false ∧
    offense 16 .monday (hm 1 0) false true true { none_ with designatedCompanionAge := some 17 } = true ∧
    offense 16 .monday (hm 1 0) false true true { none_ with designatedCompanionAge := some 18 } = false ∧
    offense 17 .monday (hm 1 0) false true true none_ = false := by decide

/-- Defense (12) reaches only 11 p.m. to midnight: at 12:30 a.m. before a
holiday the minor is not covered. -/
example : offense 15 .sunday (hm 23 20) false true true { none_ with holidayTomorrow := true } = false ∧
    offense 15 .monday (hm 0 30) false true true { none_ with holidayTomorrow := true } = true := by decide

/-- The daytime curfew runs 9:00 a.m. to 2:30 p.m. when ordered. -/
example : offense 15 .tuesday (hm 10 0) true true true none_ = true ∧
    offense 15 .tuesday (hm 10 0) false true true none_ = false ∧
    offense 15 .tuesday (hm 14 30) true true true none_ = false := by decide

/-- A parent with custody who knowingly lets a 15-year-old stay out at 1 a.m.
commits an offense; not if the child is with that parent, or the parent did not
know. -/
example :
    parentOffense true true (offense 15 .monday (hm 1 0) false true true none_) = true ∧
    parentOffense true true (offense 15 .monday (hm 1 0) false true true { none_ with withParent := true }) = false ∧
    parentOffense true false (offense 15 .monday (hm 1 0) false true true none_) = false := by decide

/-- § 28-175: a parent who answers the phone means no citation. -/
example : citationAllowed false true = false ∧ citationAllowed false false = true := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def preemption : OpenQuestion where
  sections := [(.LG, "370.008")]
  question := "Is Houston Code chapter 28, article V (juvenile curfew) unenforceable since \
    1 September 2023 under Local Government Code § 370.008?"
  assumed := "Yes on the statute's words; the article is modelled as printed \
    (`curfew_preempted`)."

theorem preemption_settled : Settled preemption := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch28JuvenileCurfew
