import TxLaw.Rules.Core

/-!
# Code of Criminal Procedure arts. 12.01, 12.02, 12.03, 12.05: criminal limitation

Written from the official text as downloaded (current through the 89th
Legislature, 2nd Called Session, 2025; art. 12.01 as in force Dec. 4, 2025).

**Modelled:** which period an offense carries. Felonies: the eleven
subdivisions of art. 12.01, each paragraph its own test. Misdemeanors: art.
12.02(a)–(c). Attempt, conspiracy, organized criminal activity, solicitation
and "aggravated" offenses: art. 12.03. Whether an instrument is in time:
art. 12.04 (which days count) and art. 12.05 (absence and pendency). Gov't Code
§ 311.014(b), which carries the last day of "any period" past a weekend or
holiday, is applied by `lastDayOn` and `timelyOn`; `lastDay` and `timely` give
the day arts. 12.01–12.05 reach without it. Years
are calendar years (`plusYears`). Ages are facts (`victimAge`, `partnerAge`):
"younger than 17", "child" and "elderly individual" are computed from them.

**Earlier text** (`periodOn`, § 4 below): 1 September 1975 to 25 August 1985
(the article as Lindsey v. State, 760 S.W.2d 649, quotes it, with the two 1983
amendments it quotes), 1 September 2015 to 31 August 2017 (from the enrolled
bills), and the current text from 4 December 2025. Every other day answers
`none`. Each amending act's savings clause is `extended`. Every other rule
reads today's text.

**Stated as theorems, not settled quietly:** the situations in which two
subdivisions of art. 12.01 name one offense (`overlaps_are_exactly_these`);
arts. 12.01 and 12.03(d) each yielding to the other (`aggravated_readings_differ`;
settled for 12.03(d) by State v. Schunior);
art. 12.02(a) against art. 12.03(a) (`attempt_misdemeanor_keeps_felony_period`);
art. 12.03(b) on equally serious objects (`conspiracy_tie_gives_two_periods`).

**Not modelled:** art. 12.015 (Penal Code ch. 72 racketeering: five years,
suspended during a civil action) — do not run a ch. 72 offense through this
file; whether an offense was committed and which one (so whether intoxication
manslaughter is "manslaughter" in 12.01(1)(A)); what "discovered" and "the
investigation of the offense shows" require; which days of absence or pendency
fall inside the running period (the caller counts them); which court is "of
competent jurisdiction"; pendency that ends other than by the order art.
12.05(c) describes; any condition art. 12.05(b) does not state, such as that
the pending charge allege the same conduct (State v. West, Tex. Crim. App.
2021); how tolled days that reach into a leap year change the length of a
period.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CR.CriminalLimitations

/-! ## 1. Types -/

/-- A limitation period: none, or years from one of three starting dates. -/
inductive Period where
  | noLimit
  | fromCommission (years : Nat)
  | fromVictim18 (years : Nat)
  | fromDiscovery (years : Nat)
  deriving DecidableEq, Repr

/-- The offenses arts. 12.01–12.03 name, and a few needed to show what they
leave out. `otherCh32` is a Penal Code ch. 32 offense other than forgery and
§ 32.60; `motorFuelTax` is Tax Code ch. 162; `other` is anything not named. -/
inductive Kind where
  | murder | capitalMurder | manslaughter | negligentHomicide | sexualAssault
  | aggSexualAssault | continuousSexualAbuse | indecency | leavingScene | trafficking
  | continuousTrafficking | compellingProstitution | tampering | custodyInterference
  | burglary | failureToStopOrReport | continuousPromotion | theft | realPropertyTheft
  | robbery | aggRobbery | forgery | injury | arson | realPropertyFraud | otherCh32
  | motorFuelTax | moneyLaundering | healthCareFraud | bigamy | childPornography
  | kidnapping | aggKidnapping | abandonEndanger | insuranceFraud | assault
  | continuousFamilyViolence | aggAssault | sexualPerformance | failureToReport
  | perjury | aggPerjury | other
  deriving DecidableEq, Repr

/-- For a burglary punishable under Penal Code § 30.02(d) (a habitation entered
with intent to commit a felony), the offense intended, as 12.01(1)(L)(i) and
(5)(B) sort it: `sexOffense` is § 22.011 or § 22.021 other than the (1)(B)
offenses; `childSexOffense` is § 22.011(a)(2) or § 22.021(a)(1)(B), the (1)(B)
offenses; `continuousAbuse` is § 21.02, (1)(D); `kidnapping` is § 20.03 or
§ 20.04, (5)(A); `other` is anything else, or no § 30.02(d) burglary. One value,
so intent to commit a (1)(B) offense is always intent to commit an offense
"under Section 22.011 or 22.021". -/
inductive BurglaryIntent where
  | other | sexOffense | childSexOffense | continuousAbuse | kidnapping
  deriving DecidableEq, Repr

/-- What arts. 12.01 and 12.02 ask about one offense. -/
structure Facts where
  /-- The offense charged. -/
  kind : Kind
  /-- How it is punishable: art. 12.01 or 12.02; also 12.01(2)(D), (4)(D), (9), (10), 12.02(b)–(c). -/
  grade : Grade := .third
  /-- Subdivision of Penal Code § 20A.02(a), § 43.05(a) or § 25.03(a) charged.
  12.01(1)(G), (1)(I), (1)(K), (2)(G), (2)(H), (6)(A), (8) -/
  sub : Nat := 0
  /-- The offense is under § 22.011(a)(2) or § 22.021(a)(1)(B): the victim is a child. (1)(B), (10) -/
  childVictim : Bool := false
  /-- Biological matter collected: untested, or matching no known person. (1)(C)(i), (1)(L)(ii) -/
  dna : Bool := false
  /-- Probable cause of a same or similar sex offense against five or more victims. (1)(C)(ii) -/
  fiveVictims : Bool := false
  /-- The actor lacked the express consent described by § 22.011(b)(12), the element of
  § 22.011(f)(2). (10) -/
  noDonorConsent : Bool := false
  /-- The collision resulted in the death of a person. (1)(F) -/
  deathResulted : Bool := false
  /-- The tampering is under § 37.09(a)(1) or (d)(1). (1)(J) -/
  tamperA1orD1 : Bool := false
  /-- The evidence tampered with is a human corpse. (1)(J)(i) -/
  corpse : Bool := false
  /-- A reasonable person would have cause to believe it related to a homicide. (1)(J)(ii) -/
  homicideEvidence : Bool := false
  /-- The burglary's § 30.02(d) intent. (1)(L)(i), (5)(B) -/
  burglaryIntent : BurglaryIntent := .other
  /-- Theft of an estate by its executor, administrator, guardian or trustee, to defraud. (2)(A) -/
  estateFiduciary : Bool := false
  /-- Theft by a public servant of government property in the servant's official control. (2)(B) -/
  publicServant : Bool := false
  /-- The victim's age in completed years "at the time the offense is committed", as the
  investigation or the charge shows it; `none` if it is not shown. (5) asks whether it is
  "younger than 17"; "child" in (6)(A), (7)(A), (7)(C) and "elderly individual" in (2)(D),
  (4)(D), (4)(E) are ages too (`under17`, `traffickedChild`, `child`, `elderly`). -/
  victimAge : Option Nat := none
  /-- The victim is a disabled individual. (2)(D), (4)(D), (4)(E), (8) -/
  victimDisabled : Bool := false
  /-- The age in completed years, "at the time the offense is committed", of "the person,
  other than the legal spouse of the defendant, whom the defendant marries or purports to
  marry or with whom the defendant lives under the appearance of being married", as the
  investigation shows it. (7)(B) -/
  partnerAge : Option Nat := none
  /-- Victim described by Family Code § 71.0021(b), 71.003 or 71.005. 12.01(4)(G), 12.02(b) -/
  familyOrDating : Bool := false
  /-- The failure to report is punishable under Family Code § 261.109(c). 12.01(9), 12.02(c) -/
  professional : Bool := false
  /-- Former rape, aggravated rape, sexual abuse, aggravated sexual abuse, rape of a child
  or sexual abuse of a child, for an offense under the law before 1 September 1983. Today's
  text names none; read only by `periodOn`. -/
  formerSexOffense : Bool := false
  /-- For aggravated assault, the grade of the assault it is built on (§ 22.02(a):
  "commits assault as defined in § 22.01"), which is its "primary crime" under 12.03(d).
  A Class A misdemeanor unless the charge alleges a felony assault, such as one on a
  public servant (§ 22.01(b)(1)). -/
  assaultGrade : Grade := .classA
  deriving DecidableEq, Repr

/-- The eleven subdivisions of art. 12.01. -/
inductive Sub where
  | s1 | s2 | s3 | s4 | s5 | s6 | s7 | s8 | s9 | s10 | s11
  deriving DecidableEq, Repr

/-- The dates and day counts arts. 12.04 and 12.05 need. -/
structure Dates where
  /-- The day the offense was committed. -/
  committed : Day
  /-- The victim's 18th birthday. 12.01(5)–(7). Left out, a period counted from it
  has long run. -/
  victim18 : Day := ⟨0⟩
  /-- The day the offense was discovered. 12.01(8)–(10), 12.02(c) -/
  discovered : Day := committed
  /-- The day the indictment or information is presented. 12.04 -/
  presented : Day
  /-- Days within the running period (after its start, before presentment) on which the
  person was absent from the state. 12.05(a) -/
  absentDays : Nat := 0
  /-- Days within the running period (after its start, before presentment) during the
  pendency of an indictment, information or complaint, each day once however many were
  pending on it (`pendencyDays`; the sum of `t_c` only if no two overlap).
  Pendency begins only when the charge "is filed in a court of competent jurisdiction"
  (12.05(c)), so a charge filed in a court without it adds no days. 12.05(b) -/
  pendingDays : Nat := 0
  /-- Days counted in both `pendingDays` and the tolled part of `absentDays`. -/
  bothDays : Nat := 0
  /-- Of `absentDays`, those before the person had become "the accused": before any
  arrest, complaint or other accusation. They do not toll. 12.05(a);
  `CaseLaw.absenceBeforeAccusation_ruling` -/
  absentUnaccused : Nat := 0
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause

`s1A` is art. 12.01(1)(A); `m_a` is art. 12.02(a); `d_a` is art. 12.03(a);
`excluded` is art. 12.05(a)–(b) and `t_c` art. 12.05(c). Subdivisions (10), (5)
and (7) of art. 12.01 come before (2)–(4), which say "except as provided by" them. -/

/-- 12.01(5): "the investigation of the offense shows that the victim is younger than 17
years of age at the time the offense is committed". -/
def under17 (f : Facts) : Bool := f.victimAge.any (· < 17)
/-- "Child" in "injury to a child under Section 22.04" and "abandoning or endangering a
child": "a person 14 years of age or younger", Penal Code § 22.04(c)(1), which
§ 22.041(a)(2) adopts. 12.01(7)(A), (7)(C) -/
def child (f : Facts) : Bool := f.victimAge.any (· ≤ 14)
/-- "Child" in "trafficking of a child under Section 20A.02(a)(5) or (6)": "a person
younger than 18 years of age", Penal Code § 20A.01(1). 12.01(6)(A) -/
def traffickedChild (f : Facts) : Bool := f.victimAge.any (· < 18)
/-- "Elderly individual": "a person 65 years of age or older", Penal Code § 22.04(c)(2),
which § 22.041(a)(2) adopts. 12.01(2)(D), (4)(D), (4)(E) -/
def elderly (f : Facts) : Bool := f.victimAge.any isElderly
/-- 12.01(7)(B): the investigation shows the person married "is younger than 18 years of
age at the time the offense is committed". -/
def partnerUnder18 (f : Facts) : Bool := f.partnerAge.any (· < 18)

/-- Each age test turns at the year the text names: 16 and 17 for (5); 14 and 15 for a
child under § 22.04, 17 and 18 for a trafficked child; 64 and 65 for an elderly
individual; 17 and 18 for the person married. An age not shown meets none. -/
example : under17 { kind := .kidnapping, victimAge := some 16 } = true ∧
    under17 { kind := .kidnapping, victimAge := some 17 } = false ∧
    child { kind := .injury, victimAge := some 14 } = true ∧
    child { kind := .injury, victimAge := some 15 } = false ∧
    traffickedChild { kind := .trafficking, victimAge := some 17 } = true ∧
    traffickedChild { kind := .trafficking, victimAge := some 18 } = false ∧
    elderly { kind := .injury, victimAge := some 64 } = false ∧
    elderly { kind := .injury, victimAge := some 65 } = true ∧
    partnerUnder18 { kind := .bigamy, partnerAge := some 17 } = true ∧
    partnerUnder18 { kind := .bigamy, partnerAge := some 18 } = false ∧
    under17 { kind := .kidnapping } = false := by decide

/-- No one is both a child and an elderly individual under § 22.04(c): one age cannot
be 14 or younger and 65 or older. -/
theorem child_not_elderly (f : Facts) (h : child f = true) : elderly f = false := by
  cases hv : f.victimAge <;> simp_all [child, elderly, isElderly]; omega

/-- 12.01(1)(A): "murder and manslaughter". **A choice:** capital murder is
counted, because Penal Code § 19.03(a) defines it as committing murder plus more. -/
def s1A (f : Facts) : Bool :=
  f.kind == .murder || f.kind == .capitalMurder || f.kind == .manslaughter
/-- 12.01(1)(B): sexual assault under § 22.011(a)(2), aggravated under § 22.021(a)(1)(B). -/
def s1B (f : Facts) : Bool :=
  (f.kind == .sexualAssault || f.kind == .aggSexualAssault) && f.childVictim
/-- 12.01(1)(C): "sexual assault, if" the DNA condition of (i) or the five victims of (ii). -/
def s1C (f : Facts) : Bool := f.kind == .sexualAssault && (f.dna || f.fiveVictims)
/-- 12.01(1)(D): continuous sexual abuse under § 21.02. -/
def s1D (f : Facts) : Bool := f.kind == .continuousSexualAbuse
/-- 12.01(1)(E): indecency with a child under § 21.11. -/
def s1E (f : Facts) : Bool := f.kind == .indecency
/-- 12.01(1)(F): leaving the scene, "if the collision resulted in the death of a person". -/
def s1F (f : Facts) : Bool := f.kind == .leavingScene && f.deathResulted
/-- 12.01(1)(G): trafficking under § 20A.02(a)(7) or (8). -/
def s1G (f : Facts) : Bool := f.kind == .trafficking && (f.sub == 7 || f.sub == 8)
/-- 12.01(1)(H): continuous trafficking under § 20A.03. -/
def s1H (f : Facts) : Bool := f.kind == .continuousTrafficking
/-- 12.01(1)(I): compelling prostitution under § 43.05(a)(2) or (3). -/
def s1I (f : Facts) : Bool := f.kind == .compellingProstitution && (f.sub == 2 || f.sub == 3)
/-- 12.01(1)(J): tampering under § 37.09(a)(1) or (d)(1), if (i) a corpse or (ii) homicide. -/
def s1J (f : Facts) : Bool :=
  f.kind == .tampering && f.tamperA1orD1 && (f.corpse || f.homicideEvidence)
/-- 12.01(1)(K): interference with child custody under § 25.03(a)(3). -/
def s1K (f : Facts) : Bool := f.kind == .custodyInterference && f.sub == 3
/-- 12.01(1)(L): burglary, if (i) entry with intent to commit "an offense under Section
22.011 or 22.021" "and" (ii) the DNA condition. -/
def s1L (f : Facts) : Bool :=
  f.kind == .burglary && f.dna &&
    (f.burglaryIntent == .sexOffense || f.burglaryIntent == .childSexOffense)
/-- 12.01(1)(M): failure to stop or report under § 38.17. -/
def s1M (f : Facts) : Bool := f.kind == .failureToStopOrReport
/-- 12.01(1)(N): continuous promotion of prostitution under § 43.032. -/
def s1N (f : Facts) : Bool := f.kind == .continuousPromotion
/-- 12.01(1), "no limitation": any of (A)–(N). -/
def sub1 (f : Facts) : Bool :=
  s1A f || s1B f || s1C f || s1D f || s1E f || s1F f || s1G f || s1H f || s1I f || s1J f
    || s1K f || s1L f || s1M f || s1N f

/-- 12.01(10): "sexual assault punishable as a state jail felony under Section
22.011(f)(2)". Section 22.011(f)(2) reaches only an offense "committed under
Subsection (a)(1)", so not one under (a)(2) (`childVictim`). -/
def s10 (f : Facts) : Bool :=
  f.kind == .sexualAssault && !f.childVictim && f.noDonorConsent && f.grade == .stateJail

/-- 12.01(5)(A): victim younger than 17; kidnapping under § 20.03 or aggravated under § 20.04. -/
def s5A (f : Facts) : Bool := (f.kind == .kidnapping || f.kind == .aggKidnapping) && under17 f
/-- 12.01(5)(B): victim younger than 17; "subject to Subdivision (1)(L), burglary" with
intent to commit an offense described by (1)(B), (1)(D) or (5)(A). -/
def s5B (f : Facts) : Bool :=
  f.kind == .burglary && under17 f && !s1L f &&
    (f.burglaryIntent == .childSexOffense || f.burglaryIntent == .continuousAbuse
      || f.burglaryIntent == .kidnapping)
/-- 12.01(5): either paragraph. -/
def sub5 (f : Facts) : Bool := s5A f || s5B f

/-- 12.01(7)(A): "injury to a child under Section 22.04". -/
def s7A (f : Facts) : Bool := f.kind == .injury && child f
/-- 12.01(7)(B): bigamy, if the person married is "younger than 18 years of age". -/
def s7B (f : Facts) : Bool := f.kind == .bigamy && partnerUnder18 f
/-- 12.01(7)(C): "abandoning or endangering a child" (§ 22.041, whose title it repeats). -/
def s7C (f : Facts) : Bool := f.kind == .abandonEndanger && child f
/-- 12.01(7): any of (A)–(C). -/
def sub7 (f : Facts) : Bool := s7A f || s7B f || s7C f

/-- 12.01(2)(A): theft of an estate by its fiduciary. -/
def s2A (f : Facts) : Bool := f.kind == .theft && f.estateFiduciary
/-- 12.01(2)(B): theft by a public servant of government property. -/
def s2B (f : Facts) : Bool := f.kind == .theft && f.publicServant
/-- 12.01(2)(C): "forgery or the uttering, using, or passing of forged instruments". -/
def s2C (f : Facts) : Bool := f.kind == .forgery
/-- 12.01(2)(D): injury to an elderly or disabled individual, "a felony of the first degree". -/
def s2D (f : Facts) : Bool :=
  f.kind == .injury && (elderly f || f.victimDisabled) && f.grade == .first
/-- 12.01(2)(E): "sexual assault, except as provided by Subdivision (1) or (10)". -/
def s2E (f : Facts) : Bool := f.kind == .sexualAssault && !sub1 f && !s10 f
/-- 12.01(2)(F): arson. -/
def s2F (f : Facts) : Bool := f.kind == .arson
/-- 12.01(2)(G): trafficking under § 20A.02(a)(1), (2), (3) or (4). -/
def s2G (f : Facts) : Bool := f.kind == .trafficking && 1 ≤ f.sub && f.sub ≤ 4
/-- 12.01(2)(H): compelling prostitution under § 43.05(a)(1). -/
def s2H (f : Facts) : Bool := f.kind == .compellingProstitution && f.sub == 1
/-- 12.01(2)(I): real property theft under § 31.23. **A choice:** kept apart
from "theft" in (4)(A); if it is also theft, it joins `fiduciary_theft_fits_two`. -/
def s2I (f : Facts) : Bool := f.kind == .realPropertyTheft
/-- 12.01(2)(J): real property fraud under § 32.60. -/
def s2J (f : Facts) : Bool := f.kind == .realPropertyFraud
/-- 12.01(2), ten years from commission: any of (A)–(J). -/
def sub2 (f : Facts) : Bool :=
  s2A f || s2B f || s2C f || s2D f || s2E f || s2F f || s2G f || s2H f || s2I f || s2J f

/-- 12.01(3)(A): "an offense under Chapter 32, Penal Code, except as provided
by Subdivision (2)(C) or (J)". Forgery (§ 32.21) and § 32.60 are in that chapter. -/
def s3A (f : Facts) : Bool :=
  (f.kind == .otherCh32 || f.kind == .forgery || f.kind == .realPropertyFraud) && !s2C f && !s2J f
/-- 12.01(3)(B): "a felony violation under Chapter 162, Tax Code". -/
def s3B (f : Facts) : Bool := f.kind == .motorFuelTax
/-- 12.01(3)(C): money laundering. -/
def s3C (f : Facts) : Bool := f.kind == .moneyLaundering
/-- 12.01(3)(D): health care fraud under § 35A.02. -/
def s3D (f : Facts) : Bool := f.kind == .healthCareFraud
/-- 12.01(3)(E): bigamy, "except as provided by Subdivision (7)". -/
def s3E (f : Facts) : Bool := f.kind == .bigamy && !sub7 f
/-- 12.01(3)(F): possession or promotion of child pornography under § 43.26. -/
def s3F (f : Facts) : Bool := f.kind == .childPornography
/-- 12.01(3), seven years from commission: any of (A)–(F). -/
def sub3 (f : Facts) : Bool := s3A f || s3B f || s3C f || s3D f || s3E f || s3F f

/-- 12.01(4)(A): "theft or robbery". No "except as provided by Subdivision (2)". -/
def s4A (f : Facts) : Bool := f.kind == .theft || f.kind == .robbery
/-- 12.01(4)(B): "except as provided by Subdivision (5), kidnapping". -/
def s4B (f : Facts) : Bool := f.kind == .kidnapping && !sub5 f
/-- 12.01(4)(C): "except as provided by Subdivision (1) or (5), burglary". -/
def s4C (f : Facts) : Bool := f.kind == .burglary && !sub1 f && !sub5 f
/-- 12.01(4)(D): the same injury "not punishable as a felony of the first degree". -/
def s4D (f : Facts) : Bool :=
  f.kind == .injury && (elderly f || f.victimDisabled) && f.grade != .first
/-- 12.01(4)(E): "abandoning or endangering an elderly or disabled individual". -/
def s4E (f : Facts) : Bool := f.kind == .abandonEndanger && (elderly f || f.victimDisabled)
/-- 12.01(4)(F): insurance fraud. -/
def s4F (f : Facts) : Bool := f.kind == .insuranceFraud
/-- 12.01(4)(G): assault under § 22.01 against a family, household or dating victim. -/
def s4G (f : Facts) : Bool := f.kind == .assault && f.familyOrDating
/-- 12.01(4)(H): continuous violence against the family under § 25.11. -/
def s4H (f : Facts) : Bool := f.kind == .continuousFamilyViolence
/-- 12.01(4)(I): aggravated assault under § 22.02. -/
def s4I (f : Facts) : Bool := f.kind == .aggAssault
/-- 12.01(4), five years from commission: any of (A)–(I). -/
def sub4 (f : Facts) : Bool :=
  s4A f || s4B f || s4C f || s4D f || s4E f || s4F f || s4G f || s4H f || s4I f

/-- 12.01(6)(A): "trafficking of a child under Section 20A.02(a)(5) or (6)". -/
def s6A (f : Facts) : Bool :=
  f.kind == .trafficking && (f.sub == 5 || f.sub == 6) && traffickedChild f
/-- 12.01(6)(B): sexual performance by a child under § 43.25. -/
def s6B (f : Facts) : Bool := f.kind == .sexualPerformance
/-- 12.01(8): "trafficking of a disabled individual under Section 20A.02(a)(5) or (6)". -/
def s8 (f : Facts) : Bool :=
  f.kind == .trafficking && (f.sub == 5 || f.sub == 6) && f.victimDisabled
/-- 12.01(9): failure to report, "punishable as a state jail felony under Section 261.109(c)". -/
def s9 (f : Facts) : Bool := f.kind == .failureToReport && f.professional && f.grade == .stateJail

/-- Art. 12.01, read literally: subdivision `s` names this offense. (11),
"all other felonies", is the case where none of (1)–(10) does. -/
def fits (f : Facts) : Sub → Bool
  | .s1 => sub1 f | .s2 => sub2 f | .s3 => sub3 f | .s4 => sub4 f | .s5 => sub5 f
  | .s6 => s6A f || s6B f | .s7 => sub7 f | .s8 => s8 f | .s9 => s9 f | .s10 => s10 f
  | .s11 => !(sub1 f || sub2 f || sub3 f || sub4 f || sub5 f || s6A f || s6B f || sub7 f
      || s8 f || s9 f || s10 f)

/-- The subdivision of (1)–(10) that names the offense, if any. **A choice:**
where two fit and neither yields to the other, the one printed first is taken:
(1) over (10), (6) over (8), (2) or (4) over (7), (2) over (4). Only the last
rests on a rule of construction. See `overlaps_are_exactly_these`. -/
def named (f : Facts) : Option Sub :=
  [Sub.s1, .s2, .s3, .s4, .s5, .s6, .s7, .s8, .s9, .s10].find? (fits f)

/-- The subdivision applied: the one named, else (11). -/
def subdivision (f : Facts) : Sub := (named f).getD .s11

/-- The period each subdivision of art. 12.01 states. -/
def Sub.period : Sub → Period
  | .s1 => .noLimit | .s2 => .fromCommission 10 | .s3 => .fromCommission 7
  | .s4 => .fromCommission 5 | .s5 => .fromVictim18 20 | .s6 => .fromVictim18 20
  | .s7 => .fromVictim18 10 | .s8 => .fromDiscovery 10 | .s9 => .fromDiscovery 4
  | .s10 => .fromDiscovery 2 | .s11 => .fromCommission 3

/-- 12.02(a): any Class A, B or C misdemeanor, two years from commission. -/
def m_a (g : Grade) : Bool := g.isMisdemeanor
/-- 12.02(b): assault under § 22.01, "punishable as a misdemeanor", family or dating victim. -/
def m_b (f : Facts) : Bool := f.kind == .assault && f.grade.isMisdemeanor && f.familyOrDating
/-- 12.02(c): failure to report, "punishable as a Class A misdemeanor under Section 261.109(c)". -/
def m_c (f : Facts) : Bool := f.kind == .failureToReport && f.professional && f.grade == .classA

/-- Art. 12.02 as a whole: (a) "except as provided by Subsections (b) and (c)". -/
def misdemeanor (f : Facts) : Period :=
  if m_c f then .fromDiscovery 3 else if m_b f then .fromCommission 3 else .fromCommission 2

/-- Arts. 12.01 and 12.02 on the offense as charged, before art. 12.03. -/
def base (f : Facts) : Period :=
  if f.grade.isFelony then (subdivision f).period else misdemeanor f

/-- The "primary crime" of an offense that "bears the title 'aggravated'",
with the grade its own section gives it (Penal Code §§ 22.011(f), 20.03(c),
29.02(b), 22.01(b), 37.02(b)); for assault, which § 22.01(b) grades by the facts,
`assaultGrade`. Only these five aggravated offenses are modelled. -/
def primaryOf (f : Facts) : Option Facts :=
  match f.kind with
  | .aggSexualAssault => some { f with kind := .sexualAssault, grade := .second }
  | .aggKidnapping => some { f with kind := .kidnapping, grade := .third }
  | .aggRobbery => some { f with kind := .robbery, grade := .second }
  | .aggAssault => some { f with kind := .assault, grade := f.assaultGrade }
  | .aggPerjury => some { f with kind := .perjury, grade := .classA }
  | _ => none

/-- 12.03(d): "Except as otherwise provided by this chapter", an aggravated
offense carries "the same limitation period as the primary crime". An offense
named in 12.01(1)–(10) is "otherwise provided" for; the residual (11) is not,
or (d) would never reach a felony. So held in State v. Schunior (Tex. Crim.
App. 2016): `CaseLaw.aggravatedOtherwiseProvided_ruling`. See
`aggravated_readings_differ`. -/
def periodOf (f : Facts) : Period :=
  match named f, primaryOf f with
  | none, some p => base p
  | _, _ => base f

/-- 12.03(a): attempt, "the same as that of the offense attempted". -/
def d_a (attempted : Facts) : Period := periodOf attempted
/-- 12.03(c): solicitation, "the same as that of the felony solicited". Solicitation
(§ 15.03) is of a felony only, so a misdemeanor object gives `none`. -/
def d_c (solicited : Facts) : Option Period :=
  if solicited.grade.isFelony then some (periodOf solicited) else none

/-- "The most serious offense that is the object". **A choice:** seriousness
is the grade, and of two objects of one grade the first listed is taken; the
article says neither. See `conspiracy_tie_gives_two_periods`. -/
def mostSerious : List Facts → Option Facts
  | [] => none
  | o :: os =>
    match mostSerious os with
    | none => some o
    | some m => if m.grade.rank ≤ o.grade.rank then some o else some m

/-- 12.03(b): conspiracy or organized criminal activity, "the same as that of
the most serious offense that is the object". -/
def d_b (objects : List Facts) : Option Period := (mostSerious objects).map periodOf

/-- 12.05(a)–(b): the time "the accused is absent from the state" and the time
during pendency "shall not be computed in the period of limitation". Absence
before the person was "the accused" is not such time. A day that is both is one
day, so it comes off once. -/
def excluded (d : Dates) : Nat := d.absentDays - d.absentUnaccused + d.pendingDays - d.bothDays

/-- 12.05(c): pendency is the time "beginning with the day the indictment,
information, or complaint is filed in a court of competent jurisdiction, and
ending with the day such accusation is, by an order of a trial court having
jurisdiction thereof, determined to be invalid for any reason": both days in.
A charge filed in a court without competent jurisdiction has no pendency. -/
def t_c (filed invalidated : Day) (competentCourt : Bool := true) : Nat :=
  if competentCourt then daysBetween filed (invalidated.plus 1) else 0

private def insertByFiled (c : Day × Day) : List (Day × Day) → List (Day × Day)
  | [] => [c]
  | x :: xs => if c.1.n ≤ x.1.n then c :: x :: xs else x :: insertByFiled c xs

/-- 12.05(b)–(c) over several charges: "The time during the pendency of an indictment,
information, or complaint shall not be computed", so the days on which any charge was
pending, each once. A superseding indictment returned before the first is held invalid
adds no day the first already covers. Each pair is (filed, determined invalid), both
days in (12.05(c)). Give the days within the running period (for a charge still pending,
end on the day before presentment), and leave out a charge filed in a court without
competent jurisdiction. -/
def pendencyDays (charges : List (Day × Day)) : Nat :=
  -- `.1` is the days counted so far; `.2` is the first day not yet covered.
  ((charges.foldr insertByFiled []).foldl (init := (0, 0)) fun (acc : Nat × Nat) c =>
    (acc.1 + (c.2.n + 1 - max c.1.n acc.2), max acc.2 (c.2.n + 1))).1

/-- Where a period starts. -/
def Period.start : Period → Dates → Option Day
  | .noLimit, _ => none
  | .fromCommission _, d => some d.committed
  | .fromVictim18 _, d => some d.victim18
  | .fromDiscovery _, d => some d.discovered

/-! Calendar years are Core's `plusYears`: "'Year' means 12 consecutive months",
Gov't Code § 311.005(12), and from 29 February, in a year with none, the anniversary is
the 28th, "the last day of that month", § 311.014(c). -/

/-- The length in days of a period counted from day `start`, in calendar years
(`CaseLaw.calendarYears_ruling`). With no `start`, the nominal 365 days a year. -/
def Period.days (p : Period) (start : Option Day := none) : Nat :=
  match p with
  | .noLimit => 0
  | .fromCommission y | .fromVictim18 y | .fromDiscovery y =>
    match start with
    | none => 365 * y
    | some s => daysBetween s (plusYears s y)

/-- Days computed in the period. Art. 12.04 excludes the day of commission and
the day of presentment; art. 12.05 takes out `excluded`. **A choice:** a period
running from a birthday or from discovery excludes its first day the same way;
art. 12.04 speaks only of the day "the offense was committed". -/
def counted (start : Day) (d : Dates) : Nat := daysBetween start d.presented - 1 - excluded d

/-- "May be presented within" the period, "and not afterward". -/
def timely (p : Period) (d : Dates) : Bool :=
  match p.start d with
  | none => true
  | some s => counted s d ≤ p.days (some s)

/-- The last day on which presentment is in time under arts. 12.01–12.05, if there
is one. `lastDayOn` adds the weekend and holiday rule. -/
def lastDay (p : Period) (d : Dates) : Option Day :=
  (p.start d).map fun s => s.plus (p.days (some s) + excluded d + 1)

/-- Gov't Code § 311.014(b): "If the last day of any period is a Saturday, Sunday, or
legal holiday, the period is extended to include the next day that is not" one.
Chapter 311 applies to "each amendment ... and reenactment of a code or code
provision by the 60th or a subsequent legislature" (§ 311.002(2)), as arts. 12.01,
12.02 and 12.04 have been. **A choice:** it moves `lastDay`. Against it: Ex parte
Vieira (Tex. Crim. App. 2023), refusing a day claimed through § 311.014(c)'s count of
months, called it "at least arguable" that art. 12.04 "overrides the more general scheme
in the Government Code"; no weekend was in issue. `holiday` marks the legal holidays.
See `CaseLaw.weekendExtendsLimitation`. -/
def lastDayOn (holiday : Holidays) (p : Period) (d : Dates) : Option Day :=
  (lastDay p d).map fun l => l.rollPast fun x => isWeekend x || holiday x

/-- `timely` with § 311.014(b). -/
def timelyOn (holiday : Holidays) (p : Period) (d : Dates) : Bool :=
  (lastDayOn holiday p d).all fun l => d.presented ≤ l

/-! ## 3. Statements and proofs -/

/-- The sections this file reads: the six articles, the other sections arts.
12.01–12.03 cite by number, and the sections needed to read those. -/
def cites : List (Code × String) :=
  [(.CR, "12.01"), (.CR, "12.015"), (.CR, "12.02"), (.CR, "12.03"), (.CR, "12.04"),
   (.CR, "12.05"), (.PE, "15.01"), (.PE, "15.02"), (.PE, "15.03"), (.PE, "19.01"),
   (.PE, "19.02"), (.PE, "19.03"), (.PE, "19.04"), (.PE, "19.05"), (.PE, "20.03"),
   (.PE, "20.04"), (.PE, "20A.01"), (.PE, "20A.02"), (.PE, "20A.03"), (.PE, "21.02"),
   (.PE, "21.11"), (.PE, "22.01"), (.PE, "22.011"), (.PE, "22.02"), (.PE, "22.021"),
   (.PE, "22.04"), (.PE, "22.041"), (.PE, "25.01"), (.PE, "25.03"), (.PE, "25.11"),
   (.PE, "28.02"), (.PE, "29.02"), (.PE, "29.03"), (.PE, "30.02"), (.PE, "31.23"),
   (.PE, "32.21"), (.PE, "32.60"), (.PE, "34.02"), (.PE, "35.02"), (.PE, "35A.02"),
   (.PE, "37.02"), (.PE, "37.03"), (.PE, "37.09"), (.PE, "38.17"), (.PE, "42.08"),
   (.PE, "43.032"), (.PE, "43.05"), (.PE, "43.25"), (.PE, "43.26"), (.PE, "71.02"),
   (.TN, "550.021"), (.FA, "71.0021"), (.FA, "71.003"), (.FA, "71.005"), (.FA, "261.109"),
   (.TX, "162.405"), (.GV, "311.002"), (.GV, "311.005"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- The subdivision applied always fits: every felony has a period, the
residual three years of (11) leaving no gap. -/
theorem chosen_subdivision_fits (f : Facts) : fits f (subdivision f) = true := by
  simp only [subdivision, named, List.find?]
  repeat' split
  all_goals simp_all [fits]

private theorem s11_stands_alone (f : Facts) (t : Sub) (h : fits f .s11 = true)
    (ht : fits f t = true) : t = .s11 := by
  cases t <;> simp_all [fits]

attribute [local simp] fits sub1 sub2 sub3 sub4 sub5 sub7 s1A s1B s1C s1D s1E s1F s1G s1H s1I s1J
  s1K s1L s1M s1N s2A s2B s2C s2D s2E s2F s2G s2H s2I s2J s3A s3B s3C s3D s3E s3F s4A s4B s4C
  s4D s4E s4F s4G s4H s4I s5A s5B s6A s6B s7A s7B s7C s8 s9 s10

/-- The facts on which two different subdivisions of art. 12.01 both name the
offense: sexual assault under § 22.011(a)(1) punishable under § 22.011(f)(2)
that also meets (1)(C); trafficking of a disabled child under § 20A.02(a)(5)
or (6); injury to, or abandoning or endangering, a disabled child; theft by a
fiduciary or public servant. -/
def overlapCase (f : Facts) : Bool :=
  (f.kind == .sexualAssault && !f.childVictim && f.noDonorConsent && f.grade == .stateJail
      && (f.dna || f.fiveVictims))
    || (f.kind == .trafficking && (f.sub == 5 || f.sub == 6) && traffickedChild f
          && f.victimDisabled)
    || ((f.kind == .injury || f.kind == .abandonEndanger) && child f && f.victimDisabled)
    || (f.kind == .theft && (f.estateFiduciary || f.publicServant))

/-- **Where art. 12.01 gives two answers.** Two different subdivisions name one
offense in the four situations of `overlapCase`, and in no other. Everywhere
else the "except as provided by" and "subject to" clauses do their work. The
`Facts` fields are independent, but the pairs the cited sections make
impossible are kept out: a child who is elderly by `victimAge` being one age
(`child_not_elderly`), § 22.011(a)(2) with § 22.011(f)(2) by `s10`. So every
case listed can occur. -/
theorem overlaps_are_exactly_these (f : Facts) :
    (∃ s t, s ≠ t ∧ fits f s = true ∧ fits f t = true) ↔ overlapCase f = true := by
  constructor
  · rintro ⟨s, t, hne, hs, ht⟩
    by_cases h1 : s = .s11
    · subst h1; exact absurd (s11_stands_alone f t hs ht).symm hne
    by_cases h2 : t = .s11
    · subst h2; exact absurd (s11_stands_alone f s ht hs) hne
    have hce := child_not_elderly f
    obtain ⟨k, _⟩ := f
    cases k <;> cases s <;> first | exact absurd rfl h1 | cases (show false = true from hs) | skip
    all_goals cases t <;>
      first | exact absurd rfl hne | exact absurd rfl h2 | cases (show false = true from ht) | skip
    all_goals (try simp [overlapCase] at hs ht ⊢)
    all_goals grind
  · intro h
    obtain ⟨k, g, _⟩ := f
    cases k <;> simp [overlapCase] at h
    · exact ⟨.s1, .s10, by decide, by simp; grind, by simp; grind⟩
    · exact ⟨.s6, .s8, by decide, by simp [h] <;> grind, by simp [h]⟩
    · exact ⟨.s2, .s4, by decide, by simpa using h, by simp⟩
    · by_cases e : g = .first
      · exact ⟨.s7, .s2, by decide, by simp [h] <;> grind, by simp [h, e]⟩
      · exact ⟨.s7, .s4, by decide, by simp [h] <;> grind, by simp [h, e]⟩
    · exact ⟨.s7, .s4, by decide, by simp [h] <;> grind, by simp [h]⟩

/-- Outside those four situations exactly one subdivision fits, and it is the
one applied: the article leaves no gap and no overlap. -/
theorem one_subdivision_unless_listed (f : Facts) (h : overlapCase f = false) (s : Sub) :
    fits f s = true ↔ s = subdivision f := by
  constructor
  · intro hs
    by_cases e : s = subdivision f
    · exact e
    · have := (overlaps_are_exactly_these f).mp ⟨s, _, e, hs, chosen_subdivision_fits f⟩
      simp [h] at this
  · rintro rfl
    exact chosen_subdivision_fits f

/-- **(1)(C)(ii) against (10).** Sexual assault by a fertility provider under
§ 22.011(a)(1) and (f)(2), with probable cause as to five or more victims: no
limitation under (1)(C), two years from discovery under (10). (2)(E) yields to
both; neither yields to the other. -/
theorem sexual_assault_two_periods : ∃ f : Facts,
    fits f .s1 = true ∧ fits f .s10 = true ∧ Sub.s1.period ≠ Sub.s10.period :=
  ⟨{ kind := .sexualAssault, grade := .stateJail, noDonorConsent := true, fiveVictims := true },
   by decide⟩

/-- **(6)(A) against (8), and (7)(A) against (4)(D).** A victim can be both a
child and a disabled individual (§§ 20A.02(a)(5), 22.04(c)). Trafficking under
§ 20A.02(a)(5): 20 years from the 18th birthday, or ten from discovery. Injury
under § 22.04: ten years from the 18th birthday, or five from commission. The
answer may turn on which status the indictment alleges; the article does not say. -/
theorem disabled_child_two_periods : ∃ f g : Facts,
    fits f .s6 = true ∧ fits f .s8 = true ∧ fits g .s7 = true ∧ fits g .s4 = true :=
  ⟨{ kind := .trafficking, sub := 5, victimAge := some 16, victimDisabled := true },
   { kind := .injury, victimAge := some 10, victimDisabled := true }, by decide⟩

/-- (2)(A) against (4)(A): an executor's theft from the estate is "theft",
five years, and also the ten-year offense of (2)(A). Unlike (4)(B) and (4)(C),
(4)(A) has no "except as provided by". The specific provision controls the
general, so this is a reading recorded (`named` gives ten years), not a defect. -/
theorem fiduciary_theft_fits_two : ∃ f : Facts,
    fits f .s2 = true ∧ fits f .s4 = true ∧ (subdivision f).period = .fromCommission 10 :=
  ⟨{ kind := .theft, estateFiduciary := true }, by decide⟩

/-- **Arts. 12.01 and 12.03(d) each defer to the other.** Art. 12.01 applies
"except as provided in" art. 12.03; art. 12.03(d) applies "except as otherwise
provided by this chapter". Aggravated robbery (§ 29.03) is named nowhere in
12.01(1)–(10): five years as robbery if (d) governs, three if (11) does.
Aggravated perjury (§ 37.03), a third degree felony: two years as perjury, a
Class A misdemeanor, if (d) governs, three if (11) does. State v. Schunior
(Tex. Crim. App. 2016) held that (d) governs (`periodOf`). -/
theorem aggravated_readings_differ :
    periodOf { kind := .aggRobbery, grade := .first } = .fromCommission 5 ∧
    base { kind := .aggRobbery, grade := .first } = .fromCommission 3 ∧
    periodOf { kind := .aggPerjury } = .fromCommission 2 ∧
    base { kind := .aggPerjury } = .fromCommission 3 := by decide

/-- Art. 12.02(a) against art. 12.03(a), on one offense. An attempt to commit
state jail felony theft is itself a Class A misdemeanor (Penal Code § 15.01(d)).
Art. 12.02(a) gives "any Class A" misdemeanor two years and excepts only its
own (b) and (c), not art. 12.03; art. 12.03(a) gives the attempt the five years
of the theft attempted. The specific controls the general: a reading recorded
(`d_a`), not a defect. -/
theorem attempt_misdemeanor_keeps_felony_period :
    misdemeanor { kind := .theft, grade := .classA } = .fromCommission 2 ∧
    d_a { kind := .theft, grade := .stateJail } = .fromCommission 5 := by decide

/-- **Art. 12.03(b) does not rank equally serious objects.** A conspiracy to
commit murder and aggravated kidnapping, both first degree felonies (§§ 19.02(c),
20.04(c)): no limitation if murder is "the most serious", five years if
aggravated kidnapping is. Here the answer follows the order of the list. -/
theorem conspiracy_tie_gives_two_periods : ∃ a b : Facts, a.grade = b.grade ∧
    d_b [a, b] = some .noLimit ∧ d_b [b, a] = some (.fromCommission 5) :=
  ⟨{ kind := .murder, grade := .first }, { kind := .aggKidnapping, grade := .first }, by decide⟩

/-- Counting the days computed and comparing with a last day agree. -/
theorem timely_iff_by_last_day (p : Period) (d : Dates) :
    timely p d = true ↔ ∀ last, lastDay p d = some last → d.presented ≤ last := by
  cases p <;>
    simp [timely, lastDay, Period.start, Period.days, counted, daysBetween, Day.plus, Day.le_def]
    <;> omega

/-- § 311.014(b) only extends: what is in time without it is in time with it. -/
theorem holiday_rule_only_extends (holiday : Holidays) (p : Period) (d : Dates)
    (h : timely p d = true) : timelyOn holiday p d = true := by
  have key := (timely_iff_by_last_day p d).mp h
  unfold timelyOn lastDayOn
  cases hl : lastDay p d with
  | none => rfl
  | some l =>
    have := Day.le_rollPast (fun x => isWeekend x || holiday x) l 31
    have := key l hl
    simp only [Option.map_some, Option.all_some, decide_eq_true_eq, Day.le_def] at *
    omega

/-- Art. 12.05 only extends: an instrument in time with no absence and no
pendency is in time with any. -/
theorem tolling_only_extends (p : Period) (d : Dates)
    (h : timely p { d with absentDays := 0, pendingDays := 0, bothDays := 0 } = true) :
    timely p d = true := by
  cases p <;> simp_all [timely, Period.start, Period.days, counted, excluded, daysBetween] <;> omega

/-- A period that starts later and is no shorter never bars what the earlier
one allows. So (5)–(7), from the 18th birthday, outlast the (2)–(4) periods
they displace, and discovery periods outlast commission periods of equal length. -/
theorem later_start_never_shortens (d : Dates) (y z : Nat) (hyz : y ≤ z)
    (h : timely (.fromCommission y) d = true) :
    (d.committed ≤ d.victim18 → timely (.fromVictim18 z) d = true) ∧
    (d.committed ≤ d.discovered → timely (.fromDiscovery z) d = true) := by
  have key : ∀ v : Day, d.committed ≤ v →
      d.presented.n - v.n - 1 - excluded d ≤ (plusYears v z).n - v.n := by
    intro v hv
    have h1 := plusYears_mono hyz hv
    have h2 := le_plusYears d.committed y
    have h3 := le_plusYears v z
    simp [timely, Period.start, Period.days, counted, daysBetween] at h
    rw [Day.le_def] at hv h1 h2 h3
    omega
  refine ⟨fun hv => ?_, fun hv => ?_⟩ <;>
    simpa [timely, Period.start, Period.days, counted, daysBetween] using key _ hv

/-- **A misdemeanor can outlast a felony.** Failure to report child abuse as a
state jail felony under Family Code § 261.109(b) is not in 12.01(9), which
reaches only § 261.109(c): three years from commission. The Class A
misdemeanor under § 261.109(c) has three years from discovery, art. 12.02(c). -/
theorem misdemeanor_can_outlast_felony : ∃ d : Dates,
    timely (periodOf { kind := .failureToReport, grade := .stateJail }) d = false ∧
    timely (periodOf { kind := .failureToReport, grade := .classA, professional := true }) d
      = true :=
  ⟨{ committed := ⟨0⟩, discovered := ⟨2000⟩, presented := ⟨2500⟩ }, by decide⟩

/-! ### Worked cases -/

-- Homicide (§ 19.01(b)): capital murder has no limitation; criminally negligent
-- homicide (§ 19.05, a state jail felony) falls to (11). Aggravated sexual assault
-- of an adult is not in (1)(B); by 12.03(d) it takes the ten years of sexual assault.
example : periodOf { kind := .capitalMurder, grade := .capital } = .noLimit ∧
    periodOf { kind := .negligentHomicide, grade := .stateJail } = .fromCommission 3 ∧
    periodOf { kind := .aggSexualAssault, grade := .first } = .fromCommission 10 := by decide
-- Kidnapping: a victim of 16 gives 20 years from the 18th birthday; of 17, five years.
-- Assault on a household member: three years as a misdemeanor, five as a felony.
example : periodOf { kind := .kidnapping, victimAge := some 16 } = .fromVictim18 20 ∧
    periodOf { kind := .kidnapping, victimAge := some 17 } = .fromCommission 5 ∧
    periodOf { kind := .assault, grade := .classA, familyOrDating := true } = .fromCommission 3 ∧
    periodOf { kind := .assault, familyOrDating := true } = .fromCommission 5 := by decide
-- The age decides the period. Injury (§ 22.04), first degree: to a child of 14, ten years
-- from the 18th birthday; at 15, the residual three years; at 64 the same, at 65 ten
-- years. Trafficking under § 20A.02(a)(5): at 17, 20 years from the 18th birthday; at 18,
-- three years. Bigamy: with a person of 17, ten years from the 18th birthday; of 18, seven.
example : periodOf { kind := .injury, grade := .first, victimAge := some 14 } = .fromVictim18 10 ∧
    periodOf { kind := .injury, grade := .first, victimAge := some 15 } = .fromCommission 3 ∧
    periodOf { kind := .injury, grade := .first, victimAge := some 64 } = .fromCommission 3 ∧
    periodOf { kind := .injury, grade := .first, victimAge := some 65 } = .fromCommission 10 ∧
    periodOf { kind := .trafficking, sub := 5, victimAge := some 17 } = .fromVictim18 20 ∧
    periodOf { kind := .trafficking, sub := 5, victimAge := some 18 } = .fromCommission 3 ∧
    periodOf { kind := .bigamy, partnerAge := some 17 } = .fromVictim18 10 ∧
    periodOf { kind := .bigamy, partnerAge := some 18 } = .fromCommission 7 := by decide
-- Burglary of a habitation to sexually assault a child of 15, no DNA: (5)(B), 20 years
-- from the 18th birthday; with untested DNA, (1)(L) takes it: no limitation.
example : periodOf
      { kind := .burglary, grade := .first, victimAge := some 15,
        burglaryIntent := .childSexOffense } = .fromVictim18 20 ∧
    periodOf
      { kind := .burglary, grade := .first, victimAge := some 15, dna := true,
        burglaryIntent := .childSexOffense } = .noLimit := by decide
-- The most serious object need not carry the longest period: a conspiracy to
-- compel prostitution (first degree, ten years) and to commit indecency with a
-- child (second degree, no limitation) is barred after ten years. Solicitation of
-- a misdemeanor is outside art. 12.03(c).
example : d_b [{ kind := .compellingProstitution, grade := .first, sub := 1 },
    { kind := .indecency, grade := .second }] = some (.fromCommission 10) ∧
    d_c { kind := .assault, grade := .classA } = none := by decide
-- A Class B misdemeanor committed on day 0: day 731 is the last day, the day of
-- commission and the day of presentment being left out (art. 12.04). With the
-- accused out of state for the 100 days an indictment filed on day 200 and held
-- invalid on day 299 was pending, 100 days come off, not 200.
example : timely (.fromCommission 2) { committed := ⟨0⟩, presented := ⟨731⟩ } = true ∧
    timely (.fromCommission 2) { committed := ⟨0⟩, presented := ⟨732⟩ } = false ∧
    t_c ⟨200⟩ ⟨299⟩ = 100 ∧
    lastDay (.fromCommission 2)
      { committed := ⟨0⟩, presented := ⟨0⟩, absentDays := 100,
        pendingDays := t_c ⟨200⟩ ⟨299⟩, bothDays := 100 } = some ⟨831⟩ := by decide
-- Two charges pending on the same days: A filed on day 500 and a superseding B on day
-- 1000, both held invalid on day 1500. 1001 days come off, not 1001 + 501, so a
-- three-year felony of day 0 is barred on day 2500. Order does not matter; charges that
-- do not overlap add up.
example : pendencyDays [(⟨500⟩, ⟨1500⟩), (⟨1000⟩, ⟨1500⟩)] = 1001 ∧
    pendencyDays [(⟨1000⟩, ⟨1500⟩), (⟨500⟩, ⟨1500⟩)] = 1001 ∧
    pendencyDays [(⟨200⟩, ⟨299⟩), (⟨400⟩, ⟨449⟩)] = t_c ⟨200⟩ ⟨299⟩ + t_c ⟨400⟩ ⟨449⟩ ∧
    timely (.fromCommission 3)
      { committed := ⟨0⟩, presented := ⟨2500⟩,
        pendingDays := pendencyDays [(⟨500⟩, ⟨1500⟩), (⟨1000⟩, ⟨1500⟩)] } = false := by decide
-- Two years from Thursday 13 June 2024: the last day under arts. 12.02 and 12.04 is
-- Sunday 14 June 2026, so § 311.014(b) lets presentment be made on Monday the 15th, or
-- on Tuesday the 16th if the Monday is a holiday.
example :
    let d : Dates := { committed := date 2024 6 13, presented := date 2026 6 15 }
    lastDay (.fromCommission 2) d = some (date 2026 6 14) ∧
    timely (.fromCommission 2) d = false ∧
    timelyOn noHolidays (.fromCommission 2) d = true ∧
    lastDayOn (· == date 2026 6 15) (.fromCommission 2) d = some (date 2026 6 16) := by
  decide +kernel

/-! ## 4. Earlier text, and the savings clauses -/

/-- The texts of arts. 12.01–12.03 modelled, each named for the year it began. -/
inductive Version where
  | v1975 | v1983 | v2015 | v2025
  deriving DecidableEq, Repr

/-- Each day the text modelled changes, with the text from that day on (`none`: a
text that is not modelled). -/
def changes : List (Day × Option Version) :=
  [(date 1975 9 1, some .v1975), (date 1983 9 1, some .v1983), (date 1985 8 26, none),
   (date 2015 9 1, some .v2015), (date 2017 9 1, none), (date 2025 12 4, some .v2025)]

/-- The modelled text in force on day `d`: 1 September 1975 (Acts 1975, ch. 203),
1 September 1983 (Acts 1983, chs. 85 and 977) until 26 August 1985 (ch. 330, whose
words are not at hand); 1 September 2015 (H.B. 10, H.B. 189) until 1 September 2017
(S.B. 998); and 4 December 2025 (S.B. 16) on. `none`: not modelled. -/
def versionOn (d : Day) : Option Version := (inForceOn (·.1) changes d).bind (·.2)

/-- 1975 and 1983 texts. Art. 12.01: "(1) no limitation: murder and manslaughter;
(2) ten years ...: (A) theft of any estate ... by an executor, administrator,
guardian or trustee ...; (B) theft by a public servant of government property ...;
(C) forgery or the uttering, using or passing of forged instruments; (3) five years
...: (A) theft, burglary, robbery; (B) arson; (4) three years ...: all other
felonies." In 1983 (3) gained (C): "rape, aggravated rape, sexual abuse, aggravated
sexual abuse, rape of a child, sexual abuse of a child" (ch. 85) and "sexual
assault" (ch. 977). Art. 12.02 then gave any misdemeanor two years. -/
private def base1975 (since1983 : Bool) (f : Facts) : Period :=
  if !f.grade.isFelony then .fromCommission 2
  else if s1A f then .noLimit
  else if s2A f || s2B f || s2C f then .fromCommission 10
  else if f.kind == .theft || f.kind == .burglary || f.kind == .robbery || f.kind == .arson then
    .fromCommission 5
  else if since1983 && (f.kind == .sexualAssault || f.formerSexOffense) then .fromCommission 5
  else .fromCommission 3

/-- 2015 text, subdivisions (1)–(6); `none` is the residual (7). -/
private def named2015 (f : Facts) : Option Period :=
  if s1A f || s1B f || (f.kind == .sexualAssault && f.fiveVictims) || s1D f || s1E f || s1F f
      || s1G f || s1H f || (f.kind == .compellingProstitution && f.sub == 2) then
    some .noLimit
  else if under17 f && (f.kind == .sexualPerformance || (f.kind == .burglary
      && (f.burglaryIntent == .childSexOffense || f.burglaryIntent == .continuousAbuse))) then
    some (.fromVictim18 20)
  else if s2A f || s2B f || s2C f || s2D f || f.kind == .sexualAssault || s2F f || s2G f
      || s2H f then
    some (.fromCommission 10)
  else if s3B f || s3C f || s3D f || (f.kind == .bigamy && !partnerUnder18 f) then
    some (.fromCommission 7)
  else if f.kind == .theft || f.kind == .robbery || f.kind == .kidnapping || f.kind == .burglary
      || s4D f || s7C f || s4F f then
    some (.fromCommission 5)
  else if (f.kind == .trafficking && (f.sub == 5 || f.sub == 6)) || s7A f || s7B f then
    some (.fromVictim18 10)
  else none

/-- Where `Facts` cannot say what the 2015 text asks: its (1)(C)(i) needs matter that was
"subjected to forensic DNA testing" (`dna` also covers untested matter); its (3) names
particular chapter 32 offenses (`otherCh32` does not say which); its (5)(B) reaches
aggravated kidnapping only under § 20.04(a)(4) with intent to violate or abuse the victim
sexually, and (5)(C) burglary with that intent. -/
private def undecided2015 (f : Facts) : Bool :=
  (f.kind == .sexualAssault && f.dna && !f.childVictim && !f.fiveVictims) || f.kind == .otherCh32
    || (f.kind == .aggKidnapping && under17 f)
    || (f.kind == .burglary && under17 f && f.burglaryIntent == .kidnapping)

private def base2015 (f : Facts) : Period :=
  if f.grade.isFelony then (named2015 f).getD (.fromCommission 3) else .fromCommission 2

private def periodIn (v : Version) (f : Facts) : Option Period :=
  match v with
  -- art. 12.03(d) then had no exception: "Any offense that bears the title "aggravated" shall
  -- carry the same limitation period as the primary crime."
  | .v1975 => some (base1975 false ((primaryOf f).getD f))
  | .v1983 => some (base1975 true ((primaryOf f).getD f))
  | .v2015 =>
    if undecided2015 f || (primaryOf f).any undecided2015 then none
    else some <| match named2015 f, primaryOf f with
      | none, some p => base2015 p
      | _, _ => base2015 f
  | .v2025 => some (periodOf f)

/-- The period arts. 12.01–12.03 stated for the offense in the text in force on
`inForce`. That is not by itself the period that governs a prosecution: a later
act lengthens it unless it had already run (`extended`). `none`: that day's text
is not modelled, or `Facts` cannot say what it asks. -/
def periodOn (inForce : Day) (f : Facts) : Option Period :=
  (versionOn inForce).bind (periodIn · f)

/-- The prosecution "becomes barred by limitation before the effective date" of an
act: the first day too late (the day after the last day) is before that day. The
days excluded in `d` should be days before it. `last` is `lastDay`, or
`lastDayOn holiday` to apply § 311.014(b). -/
def barredBefore (p : Period) (d : Dates) (effective : Day)
    (last : Period → Dates → Option Day := lastDay) : Bool :=
  (last p d).any fun l => l.plus 1 < effective

/-- The period after later acts that lengthen it, listed oldest first as
(effective date, new period). Each carries the savings clause, in the words of
S.B. 998 (2017): it "does not apply to an offense if the prosecution of that
offense becomes barred by limitation before the effective date of this Act. The
prosecution of that offense remains barred as if this Act had not taken effect."
Acts 1983, ch. 85, § 2(b) says the same ("on or before August 31, 1983"). So once
the prosecution is barred, no later act is applied. An act that took effect after
the day of presentment is not applied.

`d` is the case as presented. `asOf e` is the case with only the days art. 12.05
excludes that fall before day `e`, within the period then running: absence or
pendency after an act took effect, or after the old period ran out, cannot show
that the prosecution was not barred before it. With no excluded days, `asOf` is
`fun _ => d`. `last` is as in `barredBefore`.

The result is a period, not a finding that it has run. `timely` on it needs the
days excluded while that period was running (`Dates`): where a period comes back
because it had run out, absence or pendency after that day is left out, or `timely`
can answer `true` for a barred prosecution. -/
def extended (original : Period) (d : Dates) (asOf : Day → Dates) (acts : List (Day × Period))
    (last : Period → Dates → Option Day := lastDay) : Period :=
  match acts with
  | [] => original
  | (effective, new) :: later =>
    if barredBefore original (asOf effective) effective last then original
    else extended (if effective ≤ d.presented then new else original) d asOf later last

/-- The cited sections whose amendments a dated claim accounts for: `periodOn`
reads the version in force or answers `none`, and `extended` takes the later
acts from the caller. -/
def versioned : List (Code × String) := [(.CR, "12.01"), (.CR, "12.02"), (.CR, "12.03")]

theorem versionOn_boundaries :
    versionOn (date 1975 8 31) = none ∧ versionOn (date 1975 9 1) = some .v1975 ∧
    versionOn (date 1983 8 31) = some .v1975 ∧ versionOn (date 1983 9 1) = some .v1983 ∧
    versionOn (date 1985 8 25) = some .v1983 ∧ versionOn (date 1985 8 26) = none ∧
    versionOn (date 2015 8 31) = none ∧ versionOn (date 2015 9 1) = some .v2015 ∧
    versionOn (date 2017 8 31) = some .v2015 ∧ versionOn (date 2017 9 1) = none ∧
    versionOn (date 2025 12 3) = none ∧ versionOn (date 2025 12 4) = some .v2025 := by decide

-- Calendar years. Two years from 7 July 2019 include 29 February 2020: the last
-- day is 8 July 2021. A year from 29 February ends on 28 February.
example : lastDay (.fromCommission 2)
      { committed := date 2019 7 7, presented := date 2021 7 9 }
        = some (date 2021 7 8) ∧
    plusYears (date 2020 2 29) 1 = date 2021 2 28 ∧
    plusYears (date 2020 2 29) 4 = date 2024 2 29 := by decide +kernel

-- Former aggravated rape of 25 August 1981: three years; the 1983 act made it
-- five before it had run (Lindsey v. State).
example : periodOn (date 1981 8 25) { kind := .other, grade := .first, formerSexOffense := true }
      = some (.fromCommission 3) ∧
    periodOn (date 1983 9 1) { kind := .other, grade := .first, formerSexOffense := true }
      = some (.fromCommission 5) ∧
    let d : Dates := { committed := date 1981 8 25, presented := date 1985 5 23 }
    timely (extended (.fromCommission 3) d (fun _ => d) [(date 1983 9 1, .fromCommission 5)]) d
      = true := by decide

-- Aggravated sexual assault of 1 November 1983: five years. Ten years (the period
-- Phillips v. State reports from later acts) had run before 1 September 1997, so
-- neither the 1997 act nor today's "no limitation" revives it.
example : periodOn (date 1983 11 1)
      { kind := .aggSexualAssault, grade := .first, childVictim := true }
        = some (.fromCommission 5) ∧
    let d : Dates := { committed := date 1983 11 1, presented := date 2007 1 10 }
    extended (.fromCommission 10) d (fun _ => d)
      [(date 1997 9 1, .fromVictim18 10), (date 2007 9 1, .noLimit)] = .fromCommission 10 := by
  decide

-- A three-year felony of 1 January 2001 was barred in January 2004. Two thousand days'
-- absence, all after 1 January 2008, does not let the 2007 act reach it, and, coming
-- after the period ran out, is left out of `timely` too. Counted as of the act, it
-- would wrongly let the act apply.
example :
    let d : Dates := { committed := date 2001 1 1, presented := date 2015 1 1 }
    let away : Dates := { d with absentDays := 2000 }
    let p := extended (.fromCommission 3) d (fun _ => d) [(date 2007 9 1, .noLimit)]
    p = .fromCommission 3 ∧ timely p d = false ∧
    extended (.fromCommission 3) away (fun _ => away) [(date 2007 9 1, .noLimit)]
      = .noLimit := by decide +kernel

-- An act in force on the day of presentment is applied; one that takes effect the day
-- after is not.
example :
    let d : Dates := { committed := date 2005 1 1, presented := date 2007 9 1 }
    extended (.fromCommission 3) d (fun _ => d) [(date 2007 9 1, .noLimit)] = .noLimit ∧
    extended (.fromCommission 3) d (fun _ => d) [(date 2007 9 2, .noLimit)]
      = .fromCommission 3 := by decide +kernel

-- The last day is Saturday 30 August 2025 and Monday 1 September is Labor Day. By the
-- day art. 12.04 reaches, the prosecution was barred before an act of 1 September 2025;
-- with § 311.014(b) it runs through 2 September and was not.
example :
    let d : Dates := { committed := date 2023 8 29, presented := date 2025 9 2 }
    barredBefore (.fromCommission 2) d (date 2025 9 1) = true ∧
    barredBefore (.fromCommission 2) d (date 2025 9 1) (lastDayOn (· == date 2025 9 1))
      = false := by decide +kernel

-- Aggravated assault on a public servant in 2015: not named, so the period of the
-- felony assault it is built on, three years (Lee v. State).
example : periodOn (date 2015 11 12) { kind := .aggAssault, grade := .first, assaultGrade := .third }
      = some (.fromCommission 3) ∧
    periodOn (date 2015 11 12) { kind := .aggAssault, grade := .second }
      = some (.fromCommission 2) := by decide

namespace CaseLaw

/-- `s1A`, and so `periodOf` for capital murder (first worked case). -/
def capitalMurderIsMurder : OpenQuestion where
  sections := [(.CR, "12.01"), (.PE, "19.03")]
  question := "Is capital murder (Penal Code § 19.03) \"murder\" for art. 12.01(1)(A), \
    so that it has no limitation, or does it fall elsewhere?"
  assumed := "It is murder for (1)(A), since § 19.03(a) defines it as committing murder \
    plus more (`s1A`)."

/-- `named`, `subdivision`, `periodOf`; see `overlaps_are_exactly_these`,
`sexual_assault_two_periods`, `disabled_child_two_periods`. -/
def whichSubdivisionGoverns : OpenQuestion where
  sections := [(.CR, "12.01")]
  question := "When two subdivisions of art. 12.01 name one offense and neither says \
    \"except as provided by\" the other (sexual assault under (1)(C) and (10); trafficking \
    of a disabled child under (6)(A) and (8); injury to, or abandoning or endangering, a \
    disabled child under (7) and (2)(D) or (4)(D)-(E)), which period applies?"
  assumed := "The subdivision printed first: (1) over (10), (6) over (8), (2) or (4) over \
    (7) (`named`)."

/-- `named` on (2)(A)-(B) theft; see `fiduciary_theft_fits_two`. -/
def fiduciaryTheftTenYears : OpenQuestion where
  sections := [(.CR, "12.01")]
  question := "Theft of an estate by its fiduciary, or of government property by a public \
    servant, is named by art. 12.01(2)(A)-(B) (ten years) and is also \"theft\" in (4)(A) \
    (five years), which has no \"except as provided by Subdivision (2)\". Which applies?"
  assumed := "Ten years under (2): the specific provision controls the general (`named`)."

/-- `s2I`, `s4A`. -/
def realPropertyTheftApart : OpenQuestion where
  sections := [(.CR, "12.01"), (.PE, "31.23")]
  question := "Is real property theft under Penal Code § 31.23, named in art. 12.01(2)(I), \
    also \"theft\" in (4)(A)?"
  assumed := "No: it is kept apart from (4)(A) and takes ten years under (2)(I) only \
    (`s2I`, `s4A`)."

/-- `periodOf`, `d_a`, `d_b`, `d_c`; see `aggravated_readings_differ`. -/
def aggravatedOtherwiseProvided : OpenQuestion where
  sections := [(.CR, "12.01"), (.CR, "12.03")]
  question := "Art. 12.03(d) gives an aggravated offense the period of its primary crime \
    \"except as otherwise provided by this chapter\", and art. 12.01 applies \"except as \
    provided in Article 12.03\". Is an aggravated offense that falls only in the residual \
    12.01(11) (e.g. aggravated robbery, aggravated perjury) \"otherwise provided\" for?"
  assumed := "No: only an offense named in 12.01(1)-(10) is otherwise provided for; one \
    left to (11) takes its primary crime's period under 12.03(d) (`periodOf`)."

/-- `d_a`; see `attempt_misdemeanor_keeps_felony_period`. -/
def attemptOverMisdemeanor : OpenQuestion where
  sections := [(.CR, "12.02"), (.CR, "12.03"), (.PE, "15.01")]
  question := "An attempt that is itself a Class A misdemeanor (Penal Code § 15.01(d)): \
    two years under art. 12.02(a), or the period of the offense attempted under 12.03(a)?"
  assumed := "The period of the offense attempted under 12.03(a), the specific provision \
    (`d_a`)."

/-- `mostSerious`, `d_b`; see `conspiracy_tie_gives_two_periods`. -/
def mostSeriousObject : OpenQuestion where
  sections := [(.CR, "12.03")]
  question := "For art. 12.03(b), what makes one object offense \"the most serious\", and \
    which governs when two objects are equally serious (e.g. murder and aggravated \
    kidnapping, both first degree felonies)?"
  assumed := "The highest grade; on a tie, the object listed first (`mostSerious`)."

/-- `plusYears`, `Period.days`, so `timely` and `lastDay`. -/
def calendarYears : OpenQuestion where
  sections := [(.CR, "12.01"), (.CR, "12.02"), (.GV, "311.005")]
  question := "Are the years of arts. 12.01 and 12.02 counted as calendar years (so leap \
    days count) or as a fixed number of days?"
  assumed := "Calendar years: a period ends on the anniversary, and the next day is the \
    last for presentment (`plusYears`, `lastDay`)."

/-- `Dates.absentUnaccused`, `excluded`. -/
def absenceBeforeAccusation : OpenQuestion where
  sections := [(.CR, "12.05")]
  question := "Does time \"the accused is absent from the state\" (art. 12.05(a)) toll \
    limitations before the person has been accused of the offense?"
  assumed := "No: absence before the person is effectively accused is still computed \
    (`Dates.absentUnaccused`, `excluded`)."

/-- `counted`, so `timely` and `lastDay` for `fromVictim18` and `fromDiscovery`. -/
def firstDayExcluded : OpenQuestion where
  sections := [(.CR, "12.01"), (.CR, "12.04")]
  question := "Art. 12.04 excludes \"the day on which the offense was committed\". For a \
    period running from the victim's 18th birthday (12.01(5)-(7)) or from discovery \
    (12.01(8)-(10), 12.02(c)), is that first day also excluded?"
  assumed := "Yes: every period excludes its first day as 12.04 excludes the day of \
    commission (`counted`)."

/-- `lastDayOn`, `timelyOn`, and `barredBefore` and `extended` given `lastDayOn`. -/
def weekendExtendsLimitation : OpenQuestion where
  sections := [(.CR, "12.01"), (.CR, "12.02"), (.CR, "12.04"), (.GV, "311.002"),
    (.GV, "311.014")]
  question := "When the last day to present an indictment, information or complaint is a \
    Saturday, Sunday or legal holiday, does Gov't Code § 311.014(b) let it be presented on \
    the next day that is none of these?"
  assumed := "Yes: `lastDayOn` and `timelyOn` carry the last day forward; `lastDay` and \
    `timely` give the day arts. 12.01-12.05 reach without it."

theorem weekendExtendsLimitation_settled : Settled weekendExtendsLimitation := sorry

def capitalMurderIsMurder_statute : StatuteAnswer capitalMurderIsMurder where
  citation := "Tex. Penal Code § 19.03(a)"
  code := .PE
  sect := "19.03"
  words := "A person commits an offense if the person commits murder as defined under Section \
    19.02(b)(1)"
  holding := "Yes. Capital murder is murder under Penal Code § 19.02(b)(1) with an added circumstance (§ \
    19.03(a)), so art. 12.01(1)(A), which sets no limitation for \"murder\", covers it. \
    Leaving it to the three-year residual period would give the graver homicide a limitation \
    that manslaughter does not have."
  changed := false

theorem whichSubdivisionGoverns_settled : Settled whichSubdivisionGoverns := sorry

def fiduciaryTheftTenYears_statute : StatuteAnswer fiduciaryTheftTenYears where
  citation := "Tex. Code Crim. Proc. art. 12.01(2)(A)-(B); Tex. Gov't Code § 311.026(b)"
  code := .CR
  sect := "12.01"
  words := "theft of any estate, real, personal or mixed, by an executor, administrator, guardian or \
    trustee"
  holding := "Ten years applies. Subdivision (2) names these particular thefts and (4)(A) names theft \
    generally. Reading (4)(A) to control would leave (2)(A)-(B) with no effect, and under § \
    311.026(b) the special provision prevails over an irreconcilable general one."
  changed := false

def realPropertyTheftApart_statute : StatuteAnswer realPropertyTheftApart where
  citation := "Tex. Code Crim. Proc. art. 12.01(2)(I)"
  code := .CR
  sect := "12.01"
  words := "real property theft under Section 31.23, Penal Code"
  holding := "Real property theft takes ten years. Art. 12.01(2)(I) names it by section, and that \
    specific entry controls over the general word \"theft\" in (4)(A) even if the word could \
    reach it."
  changed := false

def aggravatedOtherwiseProvided_ruling : Ruling aggravatedOtherwiseProvided where
  citation := "State v. Schunior, 506 S.W.3d 29 (Tex. Crim. App. 2016)"
  opinion := 4095862
  court := .highest
  words := "We hold that aggravated assault is governed by Article 12.03(d), not Article \
    12.01(7)... If the \"Except as otherwise provided in this chapter\" referred to 12.01(7), \
    then all aggravated offenses would fall under the \"all other felonies\" designation in \
    12.01(7). There would be no purpose for the existence of Article 12.03(d)."
  holding := "The residual \"all other felonies\" subdivision of art. 12.01 is not an \
    \"otherwise provided\" exception to art. 12.03(d): an aggravated offense that art. 12.01 \
    does not name takes the limitation period of its primary crime (aggravated assault, then \
    unnamed, charged on facts alleging only misdemeanor assault, took the two years of \
    misdemeanor assault), not the residual three years."
  changed := false
  currency := "Art. 12.03(d) has not been amended since 1997, before the opinion. Art. 12.01 \
    was amended after Nov. 2, 2016 (2017 S.B. 998; 2019 H.B. 2894, H.B. 8, S.B. 1259; 2021 \
    H.B. 375, S.B. 109; 2023, many bills incl. H.B. 467; 2025 H.B. 1778, S.B. 127, S.B. 2798, \
    S.B. 16): offenses were added to the named subdivisions (aggravated assault itself is now \
    (4)(I)), the residual was renumbered (7) to (11), and the opening clause now also names \
    art. 12.015. The residual still reads \"all other felonies\" and art. 12.01 still yields to \
    art. 12.03, so the reasoning applies unchanged to aggravated offenses still left to (11). \
    Ex parte Vieira (Tex. Crim. App. 2023) applied Schunior again."
theorem attemptOverMisdemeanor_settled : Settled attemptOverMisdemeanor := sorry
theorem mostSeriousObject_settled : Settled mostSeriousObject := sorry
def calendarYears_ruling : Ruling calendarYears where
  citation := "Ex parte Vieira, No. PD-0690-22 (Tex. Crim. App. Sept. 27, 2023)"
  opinion := 9881356
  court := .highest
  words := "Because 2020 was a leap year, there was an extra day in the two-year period in \
    this case, meaning the two-year period was 731 days instead of the usual 730 ... the \
    last day on which an indictment may be filed for an offense committed on July 7th is \
    July 8th two years later."
  holding := "Calendar years, not 365 days each: two years from July 7, 2019, took in 29 \
    February 2020, and the last day to indict was July 8, 2021. The court did not have a 29 \
    February offense; `plusYears` ends such a year on 28 February, as § 311.014(c) counts \
    months, which the opinion did not decide for limitations."
  changed := true
  currency := "Art. 12.04 and Gov't Code § 311.005(12) are unchanged. Arts. 12.01 and 12.02 \
    still state their periods in years."
def absenceBeforeAccusation_ruling : Ruling absenceBeforeAccusation where
  citation := "Ex parte Matthews, 933 S.W.2d 134 (Tex. Crim. App. 1996)"
  opinion := 1517216
  court := .highest
  words := "we hold that Article 12.05(a) operates to toll the statutory limitations period \
    only when the citizen has been effectively accused of an offense."
  holding := "No. \"The accused\" is one effectively accused; a person who left Texas before \
    any complaint, arrest or charge was not, and limitations ran while she was away. One judge \
    concurred only in the judgment (he would require an arrest); one dissented, reading \
    \"the accused\" as the person now accused."
  changed := true
  currency := "Art. 12.05(a) has not been amended since 1973; the court read the words now in \
    force. Later decisions were not searched."
theorem firstDayExcluded_settled : Settled firstDayExcluded := sorry

end CaseLaw

end TxLaw.Rules.CR.CriminalLimitations
