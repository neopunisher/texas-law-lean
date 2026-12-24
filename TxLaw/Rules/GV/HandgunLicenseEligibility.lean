import TxLaw.Rules.Core

/-!
# Government Code § 411.172: who is eligible for a license to carry a handgun

Written from the official text as downloaded (current through the 89th
Legislature, 2025), with the definition of "convicted" in § 411.171(4), the
deferred-adjudication exemption of § 411.1711, and the nonresident route of
§ 411.173(a) that (a)(1) points to.

What is modelled:
* the fourteen requirements of (a), each its own test;
* (b) and (b-1): when an offense of this or another jurisdiction counts as a
  felony or a Class A misdemeanor, tested at two different times;
* (c): two alcohol- or drug-element convictions within 10 years mean chemical dependence;
* (d) and (f): incapacity of sound judgment, and the psychiatrist's certificate, which
  lifts it only for the disorder it covers;
* (e) as evidence only (it says what "constitutes evidence", not what is decisive);
* (g) and (i): the two routes for applicants aged 18 to 20.

Dates are `Day`s (`date 2025 9 1`). Core's `minusYears` counts years back: the same day of
the month `n` years earlier, except that February 29 becomes February 28 in a year
without one, following § 311.014(c).

Not modelled: what federal law requires to purchase a handgun ((a)(9) and the
"minimum age required by federal law" of (g)(3) and (i)(2) are facts here, since
the section does not state that age); what makes someone a chemically dependent
person apart from (c) (§ 411.171(2) is a fact here); (h), which is about federal
purchase rights, not eligibility; which offenses § 411.1711(1)–(2) lists (a fact);
the application itself under § 411.174. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.GV.HandgunLicenseEligibility

/-! ## 1. Types -/

/-- An offense, described by what (b) and (b-1) ask about it. Both are about
Texas law, but at two different times. -/
structure Offense where
  /-- "designated by a law of this state as a felony", at the time the offense
  was committed. (b)(1)(A) -/
  txFelonyWhenCommitted : Bool := false
  /-- "contains all the elements of an offense designated by a law of this state
  as a felony", at the time the offense was committed. (b)(1)(B) -/
  txFelonyElementsWhenCommitted : Bool := false
  /-- "punishable by confinement for one year or more in a penitentiary", at the
  time the offense was committed. (b)(1)(C) -/
  penitentiaryYearOrMore : Bool := false
  /-- Designated by Texas law as a felony at the time of application. (b-1)(1) -/
  txFelonyNow : Bool := txFelonyWhenCommitted
  /-- Contains all the elements of some Texas felony at the time of application. (b-1)(2) -/
  txFelonyElementsNow : Bool := txFelonyElementsWhenCommitted
  /-- "confinement in a jail other than a state jail felony facility is affixed
  as a possible punishment". (b)(2) -/
  jailPossible : Bool := false
  /-- An offense under Penal Code § 42.01 (disorderly conduct) "or equivalent
  offense". (a)(4), (a)(8) -/
  disorderlyConduct : Bool := false
  /-- "involves the use of alcohol or a controlled substance as a statutory
  element of the offense". (c) -/
  alcoholOrDrugElement : Bool := false
  deriving DecidableEq, Repr

/-- An adjudication of guilt or an order of deferred adjudication. § 411.171(4). -/
structure Conviction where
  offense : Offense
  /-- The date the adjudication or the order was entered. (a)(8), (c), § 411.1711 -/
  date : Day
  /-- An order of deferred adjudication rather than an adjudication of guilt.
  § 411.171(4), § 411.1711 -/
  deferred : Bool := false
  /-- The offense is one § 411.1711(1)–(2) lists, so age does not exempt the order.
  Set it only for a felony offense under the Penal Code provisions of (1)(A)–(D),
  or an offense of another state with elements substantially similar to one of
  them (2); a Texas misdemeanor is never listed. -/
  listed1711 : Bool := false
  /-- Later expunged, pardoned, or otherwise vacated, set aside, annulled,
  invalidated, voided or sealed. § 411.171(4)(A)–(C) -/
  setAside : Bool := false
  deriving DecidableEq, Repr

/-- A pending charge. (a)(4) -/
structure Charge where
  offense : Offense
  /-- Charged "under an information or indictment". (a)(4) -/
  informationOrIndictment : Bool := false
  deriving DecidableEq, Repr

/-- What (d), (e) and (f) ask about the applicant's mental health. Where there
is a certificate, `d1Diagnosed`, `d2ARemission`, `d2BTreatment`, `e5Listed` and
`fOtherPriorDiagnosis` describe the disorder or condition it covers; any other
(d)(1)–(2) disorder goes in `dNotCovered`. An (e)(5) diagnosis of a disorder the
certificate does not cover is left out of `e5Listed`, so that it does not satisfy
(f)'s "previously been diagnosed" for the covered one; `e` then does not see it,
which changes no result, since (e) is evidence only. -/
structure Psych where
  /-- Diagnosed by a licensed physician with a disorder that causes or is likely
  to cause substantial impairment. (d)(1) -/
  d1Diagnosed : Bool := false
  /-- Such a disorder "in remission but is reasonably likely to redevelop". (d)(2)(A) -/
  d2ARemission : Bool := false
  /-- Such a disorder that "requires continuous medical treatment to avoid
  redevelopment". (d)(2)(B) -/
  d2BTreatment : Bool := false
  /-- Diagnosed, determined or declared incompetent to manage own affairs. (d)(3) -/
  d3Incompetent : Bool := false
  /-- Entered a plea of not guilty by reason of insanity. (d)(4) -/
  d4InsanityPlea : Bool := false
  /-- (e)(1) -/
  e1InvoluntaryHospitalization : Bool := false
  /-- (e)(2) -/
  e2Hospitalization : Bool := false
  /-- Dates of inpatient or residential substance abuse treatment. (e)(3) -/
  e3Treatment : List Day := []
  /-- Dates of diagnoses of dependence on alcohol or a controlled or similar substance. (e)(4) -/
  e4Dependence : List Day := []
  /-- Diagnosed at any time with a disorder listed in (e)(5)(A)–(F). -/
  e5Listed : Bool := false
  /-- A certificate from a licensed physician whose primary practice is
  psychiatry that the disorder "is in remission and is not reasonably likely to
  develop at a future time". (f) -/
  fCertificate : Bool := false
  /-- Previously diagnosed with a disorder or condition "described by Subsection
  (d) or listed in Subsection (e)" other than by `d1Diagnosed` or `e5Listed`
  (for instance a diagnosis of a (d)(2) disorder, or of dependence under (e)(4)). (f) -/
  fOtherPriorDiagnosis : Bool := false
  /-- A (d)(1) or (d)(2) disorder or condition that (f) does not reach: one the
  certificate does not cover, or one never previously diagnosed, alongside one it
  does. (f) says "not because of that disorder or condition". -/
  dNotCovered : Bool := false
  deriving DecidableEq, Repr

/-- The applicant. Defaults describe a 21-year-old with nothing against them. -/
structure Applicant where
  /-- "the date of application". (a)(1), (a)(8), (a)(13), (c) -/
  applicationDate : Day := date 2025 9 1
  /-- Age in whole years. (a)(2), (g), (i) -/
  age : Nat := 21
  /-- Months of legal residence in Texas immediately before applying. (a)(1) -/
  texasResidenceMonths : Nat := 6
  /-- A legal resident of another state. (a)(1) via § 411.173(a) -/
  residentOfAnotherState : Bool := false
  /-- Relocated to Texas "with the intent to establish residency". (a)(1) via § 411.173(a) -/
  relocatedWithIntent : Bool := false
  /-- (a)(3), (a)(8), (c) -/
  convictions : List Conviction := []
  /-- (a)(4) -/
  charges : List Charge := []
  /-- Offenses of which the applicant is a fugitive from justice. (a)(5) -/
  fugitiveFrom : List Offense := []
  /-- Shown chemically dependent by evidence other than (c). (a)(6), (c) last sentence -/
  otherEvidenceChemicallyDependent : Bool := false
  /-- (a)(7), (d)–(f) -/
  psych : Psych := {}
  /-- Qualified under federal and state law to purchase a handgun, leaving aside
  the federal minimum age. (a)(9), (g)(3), (i)(2) -/
  qualifiedApartFromFederalAge : Bool := true
  /-- Old enough under federal law to purchase a handgun. (a)(9), (g)(3), (i)(2) -/
  meetsFederalPurchaseAge : Bool := true
  /-- (a)(10) -/
  childSupportDelinquent : Bool := false
  /-- (a)(11) -/
  taxDelinquent : Bool := false
  /-- "currently restricted under a court protective order". (a)(12) -/
  restrictedByProtectiveOrder : Bool := false
  /-- Subject to a restraining order affecting the spousal relationship. (a)(12) -/
  spousalRestrainingOrder : Bool := false
  /-- That restraining order solely affects property interests. (a)(12) -/
  restrainingOrderPropertyOnly : Bool := false
  /-- Dates of adjudications of delinquent conduct violating a penal law of the
  grade of felony. (a)(13) -/
  juvenileFelonyAdjudications : List Day := []
  /-- (a)(14) -/
  materialMisrepresentation : Bool := false
  /-- A member or veteran of the armed forces, reserves or national guard. (g)(1) -/
  militaryOrVeteran : Bool := false
  /-- Discharged from the armed forces, reserves or national guard. (g)(2) -/
  discharged : Bool := false
  /-- That discharge was under honorable conditions. (g)(2) -/
  honorablyDischarged : Bool := false
  /-- Protected under an active protective order under Family Code Title 4 or
  Code of Criminal Procedure ch. 7B, subch. A. (i)(1)(A) -/
  protectedByProtectiveOrder : Bool := false
  /-- Protected under an active magistrate's order for emergency protection
  under CCP art. 17.292. (i)(1)(B) -/
  protectedByMagistrateOrder : Bool := false
  deriving Repr

/-! ## 2. The text, clause by clause -/

/-- "in the `n` years preceding" the application date `app`. **A choice:** the
period is counted as § 311.014 counts periods, though (a) there speaks of "a
period of days" and (c) of "a number of months", and both count forward: the
first day, the application day, is excluded ((a)), and the period ends on the
same numerical day `12 * n` months earlier, or the last day of that month if
there is no such day ((c)), which is included. § 311.014(b), which extends a
period ending on a weekend or holiday, is not applied to a look-back. -/
def inWindow (app : Day) (n : Nat) (e : Day) : Bool := minusYears app n ≤ e && e < app

/-! ### Offenses: (b), (b-1) -/

/-- (b)(1)(A): "designated by a law of this state as a felony" when committed. -/
def b1A (o : Offense) : Bool := o.txFelonyWhenCommitted
/-- (b)(1)(B): "contains all the elements of" a Texas felony when committed. -/
def b1B (o : Offense) : Bool := o.txFelonyElementsWhenCommitted
/-- (b)(1)(C): "punishable by confinement for one year or more in a penitentiary". -/
def b1C (o : Offense) : Bool := o.penitentiaryYearOrMore

/-- (b-1): "not considered a felony" if, at application, it is neither (1)
designated a Texas felony nor (2) contains all elements of any Texas felony. -/
def b_1 (o : Offense) : Bool := !o.txFelonyNow && !o.txFelonyElementsNow

/-- (b)(1), "except as provided by Subsection (b-1)": a felony. -/
def felony (o : Offense) : Bool := (b1A o || b1B o || b1C o) && !b_1 o

/-- (b)(2): "a Class A misdemeanor if the offense is not a felony and
confinement in a jail ... is affixed as a possible punishment". -/
def b2 (o : Offense) : Bool := !felony o && o.jailPossible

/-- "a Class A or Class B misdemeanor or equivalent offense", (a)(4), (a)(5),
(a)(8). **A choice:** the section does not define "equivalent offense"; this
takes it to be what (b)(2) makes a Class A misdemeanor (any non-felony for which
jail is possible, which includes every Texas Class B). -/
def classAB (o : Offense) : Bool := b2 o

/-! ### Convictions: § 411.171(4), § 411.1711 -/

/-- § 411.1711: an order of deferred adjudication "entered ... on a date not
less than 10 years preceding the date of the person's application" is not a
conviction, unless for an offense the section lists. -/
def deferredExempt (app : Day) (c : Conviction) : Bool :=
  c.deferred && !c.listed1711 && c.date ≤ minusYears app 10

/-- § 411.171(4): an adjudication of guilt or order of deferred adjudication,
not later expunged, pardoned or vacated, and not exempt under § 411.1711. -/
def counts (app : Day) (c : Conviction) : Bool := !c.setAside && !deferredExempt app c

/-! ### (a)(1)–(14) -/

/-- (a)(1): a legal resident "for the six-month period preceding the date of
application" or "otherwise eligible ... under Section 411.173(a)" (a legal
resident of another state, or relocating with intent to establish residency). -/
def a1 (p : Applicant) : Bool :=
  6 ≤ p.texasResidenceMonths || p.residentOfAnotherState || p.relocatedWithIntent

/-- (a)(2): "is at least 21 years of age". -/
def a2 (p : Applicant) : Bool := 21 ≤ p.age

/-- (a)(3): "has not been convicted of a felony". No time limit. -/
def a3 (p : Applicant) : Bool :=
  p.convictions.all fun c => !(counts p.applicationDate c && felony c.offense)

/-- (a)(4): not charged with a Class A or B misdemeanor or equivalent, or a
§ 42.01 offense or equivalent, "or of a felony under an information or
indictment". **A choice:** "under an information or indictment" is read to
qualify only "a felony", the last item; see `a4_readings_differ`. -/
def a4 (p : Applicant) : Bool :=
  p.charges.all fun ch =>
    !(classAB ch.offense || ch.offense.disorderlyConduct
      || (felony ch.offense && ch.informationOrIndictment))

/-- The other reading of (a)(4): every listed charge counts only if brought by
information or indictment. -/
def a4AllByInformation (p : Applicant) : Bool :=
  p.charges.all fun ch =>
    !((classAB ch.offense || ch.offense.disorderlyConduct || felony ch.offense)
      && ch.informationOrIndictment)

/-- (a)(5): "not a fugitive from justice for a felony or a Class A or Class B
misdemeanor or equivalent offense". -/
def a5 (p : Applicant) : Bool := p.fugitiveFrom.all fun o => !(felony o || classAB o)

/-- (c): an offense "of the grade of Class B misdemeanor or greater that involves
the use of alcohol or a controlled substance as a statutory element". -/
def cOffense (o : Offense) : Bool := (felony o || b2 o) && o.alcoholOrDrugElement

/-- How many (c) convictions fall in the 10 years preceding application. -/
def cCount (p : Applicant) : Nat :=
  p.convictions.countP fun c =>
    counts p.applicationDate c && inWindow p.applicationDate 10 c.date && cOffense c.offense

/-- (c): "convicted two times within the 10-year period preceding the date on
which the person applies" of such an offense "is a chemically dependent person".
Three times includes two. -/
def c (p : Applicant) : Bool := 2 ≤ cCount p

/-- (a)(6): "is not a chemically dependent person"; (c) is one way to be one,
and "other evidence" another. -/
def a6 (p : Applicant) : Bool := !c p && !p.otherEvidenceChemicallyDependent

/-- (d)(1) and (d)(2)(A)–(B): the psychiatric disorder grounds. -/
def dDisorder (s : Psych) : Bool := s.d1Diagnosed || s.d2ARemission || s.d2BTreatment

/-- (f), its subject: "a person who has previously been diagnosed as suffering
from a psychiatric disorder or condition described by Subsection (d) or listed
in Subsection (e)". -/
def fDiagnosed (s : Psych) : Bool := s.d1Diagnosed || s.e5Listed || s.fOtherPriorDiagnosis

/-- (f): "Notwithstanding Subsection (d)", such a person with a psychiatrist's
certificate is "not because of that disorder or condition" incapable. It lifts
the disorder grounds (d)(1)–(2) for that disorder only, not for another one
(`dNotCovered`; see `d`). It does not reach (d)(4): a plea of
not guilty by reason of insanity is not a "disorder or condition" and cannot be
"in remission". **A choice:** nor does it reach (d)(3), a diagnosis,
determination or declaration of incompetence to manage one's own affairs, read
as a finding about the person rather than a disorder; (d)(3) begins "has been
diagnosed by a licensed physician", so the other reading is open. -/
def f (s : Psych) : Bool := fDiagnosed s && s.fCertificate

/-- (d): "incapable of exercising sound judgment", as limited by (f). -/
def d (s : Psych) : Bool :=
  (dDisorder s && !f s) || s.dNotCovered || s.d3Incompetent || s.d4InsanityPlea

/-- (e): what "constitutes evidence" of a (d)(1) disorder. Evidence only: it
feeds nothing below, since the section makes no item of (e) decisive. -/
def e (app : Day) (s : Psych) : Bool :=
  s.e1InvoluntaryHospitalization || s.e2Hospitalization
    || s.e3Treatment.any (inWindow app 5) || s.e4Dependence.any (inWindow app 5) || s.e5Listed

/-- (a)(7): "is not incapable of exercising sound judgment". -/
def a7 (p : Applicant) : Bool := !d p.psych

/-- (a)(8): no conviction "in the five years preceding the date of application"
of a Class A or B misdemeanor or equivalent, or a § 42.01 offense or equivalent. -/
def a8 (p : Applicant) : Bool :=
  p.convictions.all fun c =>
    !(counts p.applicationDate c && inWindow p.applicationDate 5 c.date
      && (classAB c.offense || c.offense.disorderlyConduct))

/-- (a)(9): "fully qualified under applicable federal and state law to purchase a handgun". -/
def a9 (p : Applicant) : Bool := p.qualifiedApartFromFederalAge && p.meetsFederalPurchaseAge

/-- (a)(10) -/
def a10 (p : Applicant) : Bool := !p.childSupportDelinquent
/-- (a)(11) -/
def a11 (p : Applicant) : Bool := !p.taxDelinquent

/-- (a)(12): not restricted under a protective order, nor subject to a
spousal restraining order "other than a restraining order solely affecting
property interests". -/
def a12 (p : Applicant) : Bool :=
  !p.restrictedByProtectiveOrder && !(p.spousalRestrainingOrder && !p.restrainingOrderPropertyOnly)

/-- (a)(13): no felony-grade delinquent-conduct adjudication "in the 10 years
preceding the date of application". -/
def a13 (p : Applicant) : Bool :=
  p.juvenileFelonyAdjudications.all fun j => !inWindow p.applicationDate 10 j

/-- (a)(14) -/
def a14 (p : Applicant) : Bool := !p.materialMisrepresentation

/-- (a), all fourteen. -/
def a (p : Applicant) : Bool :=
  a1 p && a2 p && a3 p && a4 p && a5 p && a6 p && a7 p && a8 p && a9 p && a10 p
    && a11 p && a12 p && a13 p && a14 p

/-- "the other eligibility requirements of Subsection (a) except for the minimum
age required by federal law to purchase a handgun": (g)(3), (i)(2). Everything
in (a) but (a)(2), with (a)(9) less the federal age. -/
def aOther (p : Applicant) : Bool :=
  a1 p && a3 p && a4 p && a5 p && a6 p && a7 p && a8 p && p.qualifiedApartFromFederalAge
    && a10 p && a11 p && a12 p && a13 p && a14 p

/-- "at least 18 years of age but not yet 21 years of age": (g), (i). -/
def eighteenToTwenty (p : Applicant) : Bool := 18 ≤ p.age && p.age < 21

/-- (g)(1) -/
def g1 (p : Applicant) : Bool := p.militaryOrVeteran
/-- (g)(2): "discharged under honorable conditions, if discharged". -/
def g2 (p : Applicant) : Bool := !p.discharged || p.honorablyDischarged
/-- (g) -/
def g (p : Applicant) : Bool := eighteenToTwenty p && g1 p && g2 p && aOther p

/-- (i)(1)(A)–(B) -/
def i1 (p : Applicant) : Bool := p.protectedByProtectiveOrder || p.protectedByMagistrateOrder
/-- (i) -/
def i (p : Applicant) : Bool := eighteenToTwenty p && i1 p && aOther p

/-- Eligible for a license: (a), or (g), or (i). -/
def eligible (p : Applicant) : Bool := a p || g p || i p

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.GV, "411.172"), (.GV, "411.171"), (.GV, "411.1711"), (.GV, "411.173"),
   (.GV, "311.014"), (.PE, "42.01"), (.PE, "46.06")]

#guard citesExist cites

/-- (a) is (a)(2), the rest, and the federal purchase age; (g)(3) and (i)(2)
take away exactly the first and the last. -/
theorem a_split (p : Applicant) :
    a p = (a2 p && aOther p && p.meetsFederalPurchaseAge) := by
  simp only [a, aOther, a9]
  cases a1 p <;> cases a2 p <;> cases a3 p <;> cases a4 p <;> cases a5 p <;> cases a6 p <;>
    cases a7 p <;> cases a8 p <;> cases p.qualifiedApartFromFederalAge <;>
    cases p.meetsFederalPurchaseAge <;> simp

/-! ### The under-21 routes only relax (a)(2) -/

/-- Whoever is eligible, by any route, meets every requirement of (a) except
(a)(2) and the federal purchase age, and is at least 18. -/
theorem routes_only_relax_age (p : Applicant) (h : eligible p = true) :
    aOther p = true ∧ 18 ≤ p.age := by
  simp only [eligible, Bool.or_eq_true, a_split, g, i, eighteenToTwenty, a2,
    Bool.and_eq_true, decide_eq_true_eq] at h
  rcases h with (⟨⟨h1, h2⟩, _⟩ | ⟨⟨⟨⟨h1, _⟩, _⟩, _⟩, h2⟩) | ⟨⟨⟨h1, _⟩, _⟩, h2⟩
  · exact ⟨h2, by omega⟩
  · exact ⟨h2, h1⟩
  · exact ⟨h2, h1⟩

/-- At 21 or older, (g) and (i) add nothing: eligibility is (a). -/
theorem adult_route_is_a (p : Applicant) (h : 21 ≤ p.age) : eligible p = a p := by
  have : eighteenToTwenty p = false := by simp [eighteenToTwenty]; omega
  simp [eligible, g, i, this]

/-- From 18 to 20, (a) never applies: eligibility is (g) or (i). -/
theorem young_route_is_g_or_i (p : Applicant) (h : p.age < 21) :
    eligible p = (g p || i p) := by
  have : a2 p = false := by simp [a2]; omega
  simp [eligible, a_split, this]

/-- Under 18, no route applies. -/
theorem under_18_never (p : Applicant) (h : p.age < 18) : eligible p = false := by
  have h1 : a2 p = false := by simp [a2]; omega
  have h2 : eighteenToTwenty p = false := by simp [eighteenToTwenty]; omega
  simp [eligible, a_split, g, i, h1, h2]

/-- **(g)(3) and (a)(9).** (a)(9) asks that the applicant be "fully qualified
under applicable federal ... law to purchase a handgun"; (g)(3) and (i)(2)
excuse "the minimum age required by federal law to purchase a handgun". So a
20-year-old honorably discharged veteran whom federal law is too young to sell a handgun to fails
(a)(9), yet is eligible under (g). Without that exception (g) would reach no
one federal age law bars. The section does not say what the federal age is;
here it is a fact. -/
theorem g3_excuses_federal_age :
    ∃ p : Applicant, a9 p = false ∧ eligible p = true ∧ g p = true :=
  ⟨{ age := 20, militaryOrVeteran := true, discharged := true, honorablyDischarged := true,
      meetsFederalPurchaseAge := false }, by decide⟩

/-- Only the federal age is excused: a 19-year-old serving member disqualified from
purchasing by some other federal or state bar is not eligible. -/
theorem g3_excuses_only_age :
    ∃ p : Applicant, p.militaryOrVeteran = true ∧ eighteenToTwenty p = true ∧ eligible p = false :=
  ⟨{ age := 19, militaryOrVeteran := true, qualifiedApartFromFederalAge := false }, by decide⟩

/-- (g)(2) binds only those discharged: a serving member never discharged
meets it; a veteran discharged otherwise than honorably does not. -/
example : eligible { age := 19, militaryOrVeteran := true } = true := by decide
example : eligible { age := 19, militaryOrVeteran := true, discharged := true } = false := by decide

/-- **(i) and (a)(12).** (i)(1) asks that the person be protected under an
active protective order; (i)(2) still requires (a)(12), not being "currently
restricted under a court protective order". A person both protected and
restricted (for instance by two orders, one in each direction) meets (i)(1) but
is not eligible. This is the text's own result, not a defect. -/
theorem protected_but_restricted :
    ∃ p : Applicant, i1 p = true ∧ eighteenToTwenty p = true ∧ eligible p = false :=
  ⟨{ age := 19, protectedByProtectiveOrder := true, restrictedByProtectiveOrder := true },
    by decide⟩

/-! ### (b) and (b-1) -/

/-- If Texas law did not change between the offense and the application, the
penitentiary test (b)(1)(C) adds nothing: the offense is a felony exactly when
(b)(1)(A) or (B) holds. (b-1) cancels (C) whenever Texas law has no felony
counterpart. -/
theorem b1C_adds_nothing_if_texas_law_unchanged (o : Offense)
    (hA : o.txFelonyNow = o.txFelonyWhenCommitted)
    (hB : o.txFelonyElementsNow = o.txFelonyElementsWhenCommitted) :
    felony o = (b1A o || b1B o) := by
  simp only [felony, b1A, b1B, b1C, b_1, hA, hB]
  cases o.txFelonyWhenCommitted <;> cases o.txFelonyElementsWhenCommitted <;> simp

/-- So an out-of-state offense that meets (b)(1)(C), punishable by a year or
more in a penitentiary, but has no Texas felony counterpart at application, is
not a felony for this section, and a conviction of it does not fail (a)(3).
This is about the section's own felony tests only ((a)(3), and the felony parts
of (a)(4), (a)(5) and (c)). (a)(9) still asks that the applicant be "fully
qualified under applicable federal and state law to purchase a handgun", and
federal law may bar someone convicted of such an offense; the model leaves that
to the fact `qualifiedApartFromFederalAge`. -/
theorem penitentiary_alone_not_felony :
    let o : Offense := { penitentiaryYearOrMore := true }
    let p : Applicant := { convictions := [⟨o, date 2023 6 1, false, false, false⟩] }
    b1C o = true ∧ felony o = false ∧ a3 p = true := by decide

/-- (b-1) looks at Texas law at application: an offense that was a Texas felony
when committed, but whose conduct is no felony now, is not a felony. -/
example : felony
    { txFelonyWhenCommitted := true, txFelonyNow := false, txFelonyElementsNow := false } = false := by
  decide

/-! ### Look-back windows -/

/-- A shorter window lies inside a longer one: every date in the five-year
window of (a)(8) is in the ten-year window of (a)(13) and (c). -/
theorem window_nested (app e : Day) (n m : Nat) (hnm : n ≤ m) (h : inWindow app n e = true) :
    inWindow app m e = true := by
  have := minusYears_mono hnm (Nat.le_refl app.n : app ≤ app)
  simp only [inWindow, Bool.and_eq_true, decide_eq_true_eq, Day.le_def, Day.lt_def] at *
  omega

/-- § 311.014(c) at February 29: counted back from February 29, 2028, five
years end on February 28, 2023, which is inside the window, and the
application day itself is not. Likewise under § 411.1711 an order of deferred
adjudication entered February 28, 2018 is "not less than 10 years preceding"
February 29, 2028, and one entered March 1, 2018 is not. -/
theorem feb29_window :
    inWindow (date 2028 2 29) 5 (date 2023 2 28) = true ∧ inWindow (date 2028 2 29) 5 (date 2023 2 27) = false ∧
    inWindow (date 2028 2 29) 5 (date 2028 2 29) = false ∧
    deferredExempt (date 2028 2 29) ⟨{}, date 2018 2 28, true, false, false⟩ = true ∧
    deferredExempt (date 2028 2 29) ⟨{}, date 2018 3 1, true, false, false⟩ = false := by decide

/-- An event already past drops out of a window as the application moves later,
and never comes back in. -/
theorem window_later (app app' e : Day) (n : Nat) (hpast : e < app) (hle : app ≤ app')
    (h : inWindow app' n e = true) : inWindow app n e = true := by
  have := minusYears_mono (Nat.le_refl n) hle
  simp only [inWindow, Bool.and_eq_true, decide_eq_true_eq, Day.le_def, Day.lt_def] at *
  omega

/-- An old deferred order stays exempt as time passes. -/
theorem counts_later (app app' : Day) (cv : Conviction) (hle : app ≤ app')
    (h : counts app' cv = true) : counts app cv = true := by
  have := minusYears_mono (Nat.le_refl 10) hle
  unfold counts deferredExempt at *
  cases hs : cv.setAside <;> cases hd : cv.deferred <;> cases hl : cv.listed1711 <;>
    simp_all [Day.le_def]
  omega

/-- The application date moved to `d`. -/
def Applicant.at (p : Applicant) (d : Day) : Applicant := { p with applicationDate := d }

/-- (a)(3) is monotone in time: once met, applying later still meets it. -/
theorem a3_later (p : Applicant) (d : Day) (hle : p.applicationDate ≤ d) (h : a3 p = true) :
    a3 (p.at d) = true := by
  simp only [a3, Applicant.at, List.all_eq_true, Bool.not_eq_true', Bool.and_eq_false_iff] at *
  intro cv hc
  rcases h cv hc with h1 | h1
  · left
    cases h2 : counts d cv
    · rfl
    · have := counts_later _ _ cv hle h2; simp_all
  · exact Or.inr h1

/-- (a)(8) is monotone in time, for convictions already entered when first applying. -/
theorem a8_later (p : Applicant) (d : Day) (hle : p.applicationDate ≤ d)
    (hpast : ∀ cv ∈ p.convictions, cv.date < p.applicationDate) (h : a8 p = true) :
    a8 (p.at d) = true := by
  simp only [a8, Applicant.at, List.all_eq_true] at *
  intro cv hc
  have h1 := h cv hc
  cases h2 : counts d cv
  · simp
  · cases h3 : inWindow d 5 cv.date
    · simp
    · have := counts_later _ _ cv hle h2
      have := window_later _ _ _ 5 (hpast cv hc) hle h3
      simp_all

/-- (a)(13) is monotone in time, for adjudications already made. -/
theorem a13_later (p : Applicant) (d : Day) (hle : p.applicationDate ≤ d)
    (hpast : ∀ j ∈ p.juvenileFelonyAdjudications, j < p.applicationDate) (h : a13 p = true) :
    a13 (p.at d) = true := by
  simp only [a13, Applicant.at, List.all_eq_true] at *
  intro j hj
  have h1 := h j hj
  cases h3 : inWindow d 10 j
  · rfl
  · have := window_later _ _ _ 10 (hpast j hj) hle h3; simp_all

/-- The (c) count never rises as the application moves later. -/
theorem cCount_later (p : Applicant) (d : Day) (hle : p.applicationDate ≤ d)
    (hpast : ∀ cv ∈ p.convictions, cv.date < p.applicationDate) :
    cCount (p.at d) ≤ cCount p := by
  simp only [cCount, Applicant.at]
  apply List.countP_mono_left
  intro cv hc hx
  simp only [Bool.and_eq_true] at hx ⊢
  exact ⟨⟨counts_later _ _ cv hle hx.1.1, window_later _ _ _ 10 (hpast cv hc) hle hx.1.2⟩, hx.2⟩

/-- (a)(6) is monotone in time, for convictions already entered: (c) can only
stop applying as the application moves later. -/
theorem a6_later (p : Applicant) (d : Day) (hle : p.applicationDate ≤ d)
    (hpast : ∀ cv ∈ p.convictions, cv.date < p.applicationDate) (h : a6 p = true) :
    a6 (p.at d) = true := by
  have hc := cCount_later p d hle hpast
  have ho : (p.at d).otherEvidenceChemicallyDependent = p.otherEvidenceChemicallyDependent := rfl
  simp only [a6, c, ho, Bool.and_eq_true, Bool.not_eq_true', decide_eq_false_iff_not,
    Nat.not_le] at h ⊢
  exact ⟨by omega, h.2⟩

/-! ### Worked cases -/

/-- A first-offense DWI: a Class B with alcohol as an element, jail possible. -/
def dwi : Offense := { jailPossible := true, alcoholOrDrugElement := true }

/-- **The five-year window does not clear two DWIs.** Convictions six and seven
years before application pass (a)(8), but (c) still makes the applicant a
chemically dependent person, so (a)(6) fails. -/
theorem two_old_dwis :
    let p : Applicant := { convictions := [⟨dwi, date 2019 6 1, false, false, false⟩,
                                            ⟨dwi, date 2018 6 1, false, false, false⟩] }
    a8 p = true ∧ a6 p = false ∧ eligible p = false := by decide

/-- One such conviction seven years ago disqualifies under nothing. -/
example : eligible { convictions := [⟨dwi, date 2018 6 1, false, false, false⟩] } = true := by decide

/-- A felony-grade juvenile adjudication 11 years back passes (a)(13); an adult
felony conviction 30 years back still fails (a)(3), which has no window. -/
example : eligible { juvenileFelonyAdjudications := [date 2014 6 1] } = true := by decide
example : eligible { convictions := [⟨{ txFelonyWhenCommitted := true }, date 1995 6 1,
    false, false, false⟩] } = false := by decide

/-- § 411.1711: the same felony, as a deferred-adjudication order over 10 years
old for an unlisted offense, is not a conviction; for a listed offense it is. -/
example : eligible { convictions := [⟨{ txFelonyWhenCommitted := true }, date 1995 6 1,
    true, false, false⟩] } = true := by decide
example : eligible { convictions := [⟨{ txFelonyWhenCommitted := true }, date 1995 6 1,
    true, true, false⟩] } = false := by decide

/-- (a)(1): a person who moved to Texas last month qualifies through § 411.173(a). -/
example : a1 { texasResidenceMonths := 1, relocatedWithIntent := true } = true := by decide

/-- (f) lifts a diagnosis but not an insanity plea. -/
example : a7 { psych := { d1Diagnosed := true, fCertificate := true } } = true := by decide
example : a7 { psych := { d4InsanityPlea := true, fCertificate := true } } = false := by decide

/-- (f) speaks only to "a person who has previously been diagnosed": a person
whose (d)(2)(B) disorder was never diagnosed is not helped by a certificate,
while the same person with a prior diagnosis is. -/
theorem f_needs_prior_diagnosis :
    a7 { psych := { d2BTreatment := true, fCertificate := true } } = false ∧
    a7 { psych := { d2BTreatment := true, fCertificate := true,
                    fOtherPriorDiagnosis := true } } = true := by decide

/-- (f) excuses incapacity only "because of that disorder or condition": a
certificate for a diagnosed (e)(5) disorder does not clear a second disorder that
requires continuous treatment and that no certificate covers. -/
theorem f_only_that_disorder :
    a7 { psych := { d1Diagnosed := true, e5Listed := true } } = false ∧
    a7 { psych := { d1Diagnosed := true, e5Listed := true, fCertificate := true } } = true ∧
    a7 { psych := { d1Diagnosed := true, e5Listed := true, fCertificate := true,
                    dNotCovered := true } } = false := by
  decide

/-- **(a)(4) has two readings.** A pending Class B charge filed by complaint,
without an information: disqualifying if "under an information or indictment"
qualifies only "a felony", not if it qualifies the whole list. -/
theorem a4_readings_differ :
    let p : Applicant := { charges := [⟨dwi, false⟩] }
    a4 p = false ∧ a4AllByInformation p = true := by decide

/-! ### Questions for case law -/

namespace CaseLaw

/-- `minusYears`, `inWindow`, and with them `a8`, `a13`, `c`, `e` and `deferredExempt`;
see `feb29_window`. -/
def windowEndpoints : OpenQuestion where
  sections := [(.GV, "411.172"), (.GV, "411.1711"), (.GV, "311.014")]
  question := "Do § 311.014(a) (first day excluded, in 'a period of days') and (c) (same \
    numerical day, or the last day of a shorter month, when 'a number of months' is counted \
    forward) govern the periods of years counted backward from the application date in \
    § 411.172(a)(8), (a)(13), (c) and (e)(3)-(4) and in § 411.1711?"
  assumed := "Yes, by analogy: the application day is excluded, the same calendar day n years \
    earlier is included, and February 29 counts back to February 28 in a year without one \
    (`minusYears`, `inWindow`)."

/-- `a4`; see `a4_readings_differ`. -/
def informationOrIndictment : OpenQuestion where
  sections := [(.GV, "411.172")]
  question := "In § 411.172(a)(4), does 'under an information or indictment' qualify only \
    'a felony', or also the Class A and B misdemeanor and § 42.01 charges listed before it?"
  assumed := "Only 'a felony' (`a4`), not the whole list (`a4AllByInformation`)."

/-- `classAB`, and with it `a4`, `a5`, `a8`. -/
def equivalentOffense : OpenQuestion where
  sections := [(.GV, "411.172")]
  question := "What is a 'Class A or Class B misdemeanor or equivalent offense' in \
    § 411.172(a)(4), (5) and (8), beyond what (b)(2) makes a Class A misdemeanor?"
  assumed := "Exactly the non-felonies for which jail is a possible punishment, (b)(2) (`classAB`)."

/-- `f`, `d`, `a7`. -/
def certificateScope : OpenQuestion where
  sections := [(.GV, "411.172")]
  question := "Is a person 'diagnosed by a licensed physician ... to be incompetent to manage \
    the person's own affairs' under § 411.172(d)(3) a person diagnosed with a 'psychiatric \
    disorder or condition described by Subsection (d)', so that a psychiatrist's certificate \
    under (f) overcomes that ground?"
  assumed := "No: (f) overcomes only the disorder grounds of (d)(1)-(2), never (d)(3) (`f`, `d`)."

theorem windowEndpoints_settled : Settled windowEndpoints := sorry
theorem informationOrIndictment_settled : Settled informationOrIndictment := sorry
theorem equivalentOffense_settled : Settled equivalentOffense := sorry
theorem certificateScope_settled : Settled certificateScope := sorry

end CaseLaw

end TxLaw.Rules.GV.HandgunLicenseEligibility
