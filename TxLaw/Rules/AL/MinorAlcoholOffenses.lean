import TxLaw.Rules.Core

/-!
# Alcoholic Beverage Code §§ 106.01, 106.03, 106.04, 106.071, 109.61(e): minors and alcohol

Written from the official text as downloaded (current through 2025), in three passes:

1. **Types** – the buyer, the drinking minor, the defendant and his prior record.
2. **The text, clause by clause** – § 106.01 (`minor`), § 106.03 (sale to a
   minor, `a03`…`d03`), § 109.61(e) (the transaction-scan defence to it,
   `e1_109`, `e2_109`, `liable03`), § 106.04 (consumption, `a04`…`h04`), § 106.071
   (punishment, `a071`…`i071`).
3. **Statements and proofs.**

What the text leaves open is stated, not settled quietly:
* § 106.071(d)(1) names community-service hours for a minor with no prior and
  with one prior, and none for a minor with two or more, though its "shall
  order" reaches every minor (`d1_names_no_hours_exactly_from_two_priors`).
* § 106.071(h) says when a *suspension* takes effect; the same order may instead
  *deny issuance* of a license, and (h) is silent on when that starts. Two
  readings are modelled and shown to differ (`denial_readings_differ`).
* § 106.071(c) asks whether the defendant "is a minor who is not a child"; the
  file measures that at trial, as the present tense reads, and shows the other
  reading differs (`age_at_trial_or_at_offense`).

Choices, each marked "**A choice:**" where made: "this section" in
§ 106.071(f) read as "an offense to which this section applies"; a suspension
"for 30 days" covers 30 calendar days beginning the day it takes effect;
"a minor" in § 106.071(d) is not tested at trial, unlike (c).
Fines are in whole dollars, not cents, to match `Core.maxFine`.

Not modelled: what "criminal negligence" (§ 106.03(a)) or "alcoholic beverage"
means; burden of proof on an affirmative defense versus an exception;
§ 109.61(f) (the (e) defence does not apply in actions against a license or
permit, except under commission rules) and (a-2)–(a-4) (disciplinary action);
§§ 106.02, 106.025, 106.05, 106.07 beyond being sections § 106.071 applies to;
§ 106.115 (alcohol awareness, its extra community service and suspension);
§ 106.071(e) (what kind of community service); Penal Code § 8.07 (age limits on
prosecution); weekend and holiday extension under Gov't Code § 311.014(b);
when a prior must precede (the offense or the trial) to count as "previously
convicted" in § 106.04(d) and § 106.071(c), (d), (i) — priors carry no date.
A reading aid, not legal advice.
-/

namespace TxLaw.Rules.AL.MinorAlcoholOffenses

/-! ## 1. Types -/

/-- A proof of identification displayed to the seller, as § 106.03(b) asks about it. -/
structure Proof where
  /-- The proof was "apparently valid". -/
  apparentlyValid : Bool := false
  /-- The proof "contains a physical description and photograph consistent with
  the minor's appearance". -/
  photoAndDescriptionConsistent : Bool := false
  /-- The age in whole years the proof "purports to establish" for the person it
  names, on the day of the sale (from the date of birth it shows). (b) asks
  whether that is "21 years of age or older". -/
  purportedAge : Nat
  /-- The proof "was issued by a governmental agency" (a DPS license or card, a
  passport, a military ID). -/
  governmentIssued : Bool := false
  deriving DecidableEq, Repr

/-- A sale of an alcoholic beverage, as § 106.03 asks about it. -/
structure Sale where
  /-- The buyer's age in whole years. § 106.01, § 106.03(a) -/
  buyerAge : Nat
  /-- The seller sold "with criminal negligence". § 106.03(a) -/
  criminalNegligence : Bool := true
  /-- The proof of identification the minor displayed; `none` if he displayed
  none (he merely said he was 21). § 106.03(b) -/
  proof : Option Proof := none
  /-- The seller accessed electronically readable information under § 109.61
  that identifies the license or certificate as invalid. § 106.03(d) -/
  scanShowsInvalid : Bool := false
  /-- "a transaction scan device identified the license or certificate of the
  purchaser as valid and that the person is over 21". § 109.61(e)(1) -/
  scanShowsValidOver21 : Bool := false
  /-- "the defendant accessed the information". § 109.61(e)(1) -/
  defendantAccessedScan : Bool := false
  /-- The defendant "relied on the results in good faith". § 109.61(e)(1) -/
  reliedInGoodFaith : Bool := false
  /-- The defendant "is the owner of a store in which alcoholic beverages are sold
  at retail". § 109.61(e)(2) -/
  defendantIsStoreOwner : Bool := false
  /-- "the offense occurs in connection with a sale by an employee of the owner".
  § 109.61(e)(2) -/
  soldByOwnersEmployee : Bool := false
  /-- The owner had provided the employee with "a transaction scan device in
  working condition". § 109.61(e)(2)(A) -/
  providedWorkingScanner : Bool := false
  /-- The owner had provided the employee with "adequate training in the use of
  the transaction scan device". § 109.61(e)(2)(B) -/
  providedScanTraining : Bool := false
  /-- The defendant did "directly or indirectly encourage the employee to violate
  the law". § 109.61(e)(2)(C) -/
  encouragedViolation : Bool := false
  deriving DecidableEq, Repr

/-- Those to whom a sexual assault may be reported, § 106.04(f): (1) a health care
provider treating the victim; (2) a law enforcement employee, campus police
included; (3) a Title IX coordinator or other responsible employee. -/
inductive Recipient where
  | healthCareProvider | lawEnforcement | titleIX
  deriving DecidableEq, Repr

/-- A minor's drinking, as § 106.04 asks about it. -/
structure Consumption where
  /-- Age in whole years. § 106.01 -/
  age : Nat
  /-- The minor "consumes an alcoholic beverage". § 106.04(a) -/
  consumed : Bool := true
  /-- In "the visible presence of the minor's adult parent, guardian, or spouse". § 106.04(b) -/
  familyPresent : Bool := false
  /-- Requested emergency medical assistance for a possible alcohol overdose. § 106.04(e)(1) -/
  requestedEMS : Bool := false
  /-- The overdose was another person's, not (only) the minor's. § 106.04(e)(1), (e)(3) -/
  forAnother : Bool := false
  /-- "the first person to make a request". § 106.04(e)(2) -/
  firstToRequest : Bool := false
  /-- "remained on the scene until the medical assistance arrived". § 106.04(e)(3)(A) -/
  remained : Bool := false
  /-- "cooperated with medical assistance and law enforcement personnel". § 106.04(e)(3)(B) -/
  cooperated : Bool := false
  /-- The minor reported a sexual assault of himself or another. § 106.04(f), (g)(1) -/
  reportedAssault : Bool := false
  /-- The minor is the victim of a sexual assault reported by another person. § 106.04(f), (g)(2) -/
  victimReportedByOther : Bool := false
  /-- To whom the report was made; `none` if to no one listed. § 106.04(f)(1)–(3) -/
  reportedTo : Option Recipient := none
  /-- The minor was "in violation of this section at the time of the commission
  of" the assault. § 106.04(g) -/
  inViolationAtAssault : Bool := false
  /-- The minor committed the reported sexual assault. § 106.04(h) -/
  committedAssault : Bool := false
  deriving DecidableEq, Repr

/-- The sections a prior may be under. The first five are those § 106.071(a)
lists; `s106041` (a minor driving under the influence) stands for any other. -/
inductive Section where
  | s106_02 | s106_025 | s106_04 | s106_05 | s106_07 | s106_041
  deriving DecidableEq, Repr

/-- How a prior case ended: a conviction, an adjudication under Title 3, Family
Code, or an order of deferred disposition. § 106.04(d)(1)–(2), § 106.071(f)(1)–(2) -/
inductive Disposition where
  | conviction | title3Adjudication | deferredOrder
  deriving DecidableEq, Repr

/-- One prior case. -/
structure Prior where
  section_ : Section
  disposition : Disposition := .conviction
  deriving DecidableEq, Repr

/-- The defendant, as § 106.071 asks about him. -/
structure Defendant where
  /-- Age in whole years at trial. § 106.071(c), (i) -/
  ageAtTrial : Nat
  /-- Age in whole years when the offense was committed. Used only by the
  alternative reading `c071AtOffense`. -/
  ageAtOffense : Nat := ageAtTrial
  /-- The defendant's age in whole years when he committed the acts for which he
  "is alleged or found to have engaged in delinquent conduct or conduct
  indicating a need for supervision"; `none` if there is no such allegation or
  finding. Family Code § 51.02(2)(B) asks whether the acts were "committed
  before becoming 17 years of age". -/
  juvenileConductAge : Option Nat := none
  /-- Prior cases, of any section and disposition. § 106.071(c), (d), (f), (i) -/
  priors : List Prior := []
  deriving DecidableEq, Repr

/-- What happens in the present case. § 106.071(d) -/
inductive Outcome where
  | deferred | convicted
  deriving DecidableEq, Repr

/-- The punishment range of § 106.071: (b) Class C, or (c) $250–$2,000, up to
180 days in jail, or both. -/
inductive Range where
  | classC | enhanced
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 106.01: "'minor' means a person under 21 years of age" -/
def minor (age : Nat) : Bool := age < 21

/-! ### § 106.03: sale to minors -/

/-- (a): "with criminal negligence he sells an alcoholic beverage to a minor" -/
def a03 (s : Sale) : Bool := s.criminalNegligence && minor s.buyerAge

/-- (b): the minor "falsely represents himself to be 21 years old or older by
displaying an apparently valid proof of identification" with photograph and
description, purporting 21 or older, "issued by a governmental agency". The
falsity follows from his being a minor. -/
def b03 (s : Sale) : Bool :=
  minor s.buyerAge && s.proof.any fun p =>
    p.apparentlyValid && p.photoAndDescriptionConsistent && decide (21 ≤ p.purportedAge)
      && p.governmentIssued

/-- (d): "Subsection (b) does not apply" where electronically readable
information under § 109.61 identifies the license or certificate as invalid. -/
def d03 (s : Sale) : Bool := s.scanShowsInvalid

/-- § 106.03: an offense under (a), unless (b) applies and (d) does not displace it.
The affirmative defence of § 109.61(e) is taken off in `liable03`. -/
def offense03 (s : Sale) : Bool := a03 s && !(b03 s && !d03 s)

/-- § 109.61(e)(1): a scan device "identified the license or certificate of the
purchaser as valid and that the person is over 21, and the defendant accessed the
information and relied on the results in good faith". -/
def e1_109 (s : Sale) : Bool :=
  s.scanShowsValidOver21 && s.defendantAccessedScan && s.reliedInGoodFaith

/-- § 109.61(e)(2): the defendant is the store owner, an employee made the sale, the
owner had provided the employee a working scan device and adequate training, and
the owner did not encourage the employee to violate the law. The text does not ask
that the employee used the device. -/
def e2_109 (s : Sale) : Bool :=
  s.defendantIsStoreOwner && s.soldByOwnersEmployee && s.providedWorkingScanner
    && s.providedScanTraining && !s.encouragedViolation

/-- § 109.61(e): "an affirmative defense to prosecution under this code, for an
offense having as an element the age of a person", as a sale to a minor does:
(1) or (2). -/
def e109 (s : Sale) : Bool := e1_109 s || e2_109 s

/-- § 106.03 less the affirmative defence of § 109.61(e). -/
def liable03 (s : Sale) : Bool := offense03 s && !e109 s

/-- (c): "An offense under this section is a Class A misdemeanor." -/
def c03 : Grade := .classA

/-! ### § 106.04: consumption by a minor -/

/-- (b): affirmative defense, consumed "in the visible presence of the minor's
adult parent, guardian, or spouse". -/
def b04 (m : Consumption) : Bool := m.familyPresent

/-- (e)(1): "requested emergency medical assistance in response to the possible
alcohol overdose of the minor or another person" -/
def e1_04 (m : Consumption) : Bool := m.requestedEMS

/-- (e)(2): "the first person to make a request for medical assistance under Subdivision (1)" -/
def e2_04 (m : Consumption) : Bool := m.firstToRequest

/-- (e)(3): "if the minor requested ... for ... another person", he (A) "remained
on the scene" and (B) "cooperated". Nothing is asked if the request was for himself. -/
def e3_04 (m : Consumption) : Bool := !m.forAnother || (m.remained && m.cooperated)

/-- (e): "Subsection (a) does not apply" when (1), (2) and (3) all hold. -/
def e04 (m : Consumption) : Bool := e1_04 m && e2_04 m && e3_04 m

/-- (f): the minor "reports the sexual assault of the minor or another person,
or is the victim of a sexual assault reported by another person", to a
recipient listed in (f)(1)–(3). -/
def f04 (m : Consumption) : Bool :=
  (m.reportedAssault || m.victimReportedByOther) && m.reportedTo.isSome

/-- (g): (f) may be raised "only if the minor is in violation of this section at
the time of the commission of a sexual assault" (1) reported by the minor or (2)
committed against him and reported by another. -/
def g04 (m : Consumption) : Bool :=
  m.inViolationAtAssault && (m.reportedAssault || m.victimReportedByOther)

/-- (h): "A minor who commits a sexual assault that is reported under
Subsection (f) is not entitled to raise the defense". -/
def h04 (m : Consumption) : Bool := m.committedAssault

/-- (f) as limited by (g) and (h). -/
def fDefense04 (m : Consumption) : Bool := f04 m && g04 m && !h04 m

/-- (a): "A minor commits an offense if he consumes an alcoholic beverage", as
narrowed by (e) and (f)–(h). -/
def a04 (m : Consumption) : Bool :=
  minor m.age && m.consumed && !e04 m && !fDefense04 m

/-- (a) less the affirmative defense of (b). -/
def liable04 (m : Consumption) : Bool := a04 m && !b04 m

/-- (d): "previously convicted twice or more of offenses under this section";
by (d)(1)–(2) a Title 3 adjudication or a deferred order under § 106.04 counts. -/
def priors04 (ps : List Prior) : Nat := (ps.filter (·.section_ == .s106_04)).length

/-- (d): such a minor "is not eligible for deferred disposition". -/
def d04 (ps : List Prior) : Bool := 2 ≤ priors04 ps

/-! ### § 106.071: punishment -/

/-- (a): "This section applies to an offense under Section 106.02, 106.025,
106.04, 106.05, or 106.07." -/
def a071 : Section → Bool
  | .s106_02 | .s106_025 | .s106_04 | .s106_05 | .s106_07 => true
  | .s106_041 => false

/-- (f)(1)–(2): a prior Title 3 adjudication and a prior deferred order are
"considered a conviction". **A choice:** (f) speaks of "conduct described by
this section" and "an offense alleged under this section", but § 106.071
itself creates no offense. Since (a) describes the conduct by reference ("an
offense under Section 106.02, 106.025, 106.04, 106.05, or 106.07"), "this
section" is read as "an offense to which this section applies", as (a) suggests.
Every disposition then counts alike. -/
def f071 (p : Prior) : Bool := a071 p.section_

/-- Prior convictions, as (f) counts them, of offenses to which the section applies. -/
def priorCount (ps : List Prior) : Nat := (ps.filter f071).length

/-- (g) and Family Code § 51.02(2): a "child" is a person who is "(A) ten years
of age or older and under 17 years of age; or (B) seventeen years of age or
older and under 18 years of age who is alleged or found to have engaged in
delinquent conduct or conduct indicating a need for supervision as a result of
acts committed before becoming 17 years of age". `conductAge` is the age at
those acts, if there is such an allegation or finding. Literally, a person
under 10 is not a child, so (c) reaches a 9-year-old with two priors (see the
worked case at the end); Penal Code § 8.07(a), (d) bars prosecuting him. Not
modelled. -/
def child (age : Nat) (conductAge : Option Nat) : Bool :=
  (10 ≤ age && age < 17) || (age == 17 && conductAge.any (· < 17))

/-- 16 is a child and 17 is not, unless the acts alleged were done at 16; at 18
no one is; nor at 9. -/
example : child 16 none = true ∧ child 17 none = false ∧ child 17 (some 16) = true ∧
    child 17 (some 17) = false ∧ child 18 (some 16) = false ∧ child 9 none = false ∧
    child 10 none = true := by decide

/-- (c): "shown at the trial ... that the defendant is a minor who is not a
child and who has been previously convicted at least twice". **A choice:** age
is measured at trial, as "is shown at the trial ... is a minor" reads; see
`age_at_trial_or_at_offense`. -/
def c071 (d : Defendant) : Bool :=
  minor d.ageAtTrial && !child d.ageAtTrial d.juvenileConductAge && 2 ≤ priorCount d.priors

/-- The other reading of (c): age measured when the offense was committed. -/
def c071AtOffense (d : Defendant) : Bool :=
  minor d.ageAtOffense && !child d.ageAtOffense d.juvenileConductAge && 2 ≤ priorCount d.priors

/-- (b): "Except as provided by Subsection (c), ... a Class C misdemeanor." -/
def b071 (d : Defendant) : Range := if c071 d then .enhanced else .classC

/-- Fine limits in dollars, (least, most). Class C: Penal Code § 12.23; (c)(1):
"not less than $250 or more than $2,000". -/
def fineLimits : Range → Nat × Nat
  | .classC => (0, maxFine .classC)
  | .enhanced => (250, 2_000)

/-- Longest jail term in days. Class C: none (§ 12.23); (c)(2): "not to exceed 180 days". -/
def jailDays : Range → Nat
  | .classC => 0
  | .enhanced => 180

/-- (d)(1)(A): "not less than eight or more than 12 hours, if the minor has not
been previously convicted" -/
def d1A (n : Nat) : Bool := n == 0

/-- (d)(1)(B): "not less than 20 or more than 40 hours, if the minor has been
previously convicted once" -/
def d1B (n : Nat) : Bool := n == 1

/-- (d)(1): community-service hours (least, most), ordered on deferred
disposition or conviction alike. `none` where no subdivision names hours.
**A choice:** (d) is applied without testing minority at trial, unlike `c071`,
because the offense itself requires a minor when committed; so it takes a count
of priors, not a `Defendant`. -/
def d1Hours (n : Nat) : Option (Nat × Nat) :=
  if d1A n then some (8, 12) else if d1B n then some (20, 40) else none

/-- (d)(2)(A): 30 days, "not been previously convicted" -/
def d2A (n : Nat) : Bool := n == 0
/-- (d)(2)(B): 60 days, "previously convicted once" -/
def d2B (n : Nat) : Bool := n == 1
/-- (d)(2)(C): 180 days, "previously convicted twice or more" -/
def d2C (n : Nat) : Bool := 2 ≤ n

/-- (d)(2): days of suspension or denial of a "driver's license or permit",
ordered only on conviction ("a minor convicted"); 0 on deferred disposition.
The same length serves a suspension and a denial. **A choice:** as for
`d1Hours`, minority is not tested at trial. -/
def d2Days (o : Outcome) (n : Nat) : Nat :=
  match o with
  | .deferred => 0
  | .convicted => if d2A n then 30 else if d2B n then 60 else 180

/-- (h): "A driver's license suspension ... takes effect on the 11th day after
the date the minor is convicted". The first day is excluded (Gov't Code
§ 311.014(a), applied by § 1.02), so it starts 11 days after `convictedOn`. Is
the license (or permit — (d)(2) suspends either, (h) names only a license)
suspended on day `t`? **A choice:** a suspension "for 30 days" covers the 30
days beginning the day it takes effect. -/
def suspendedOn (convictedOn : Day) (len : Nat) (t : Day) : Bool :=
  convictedOn.plus 11 ≤ t && t < convictedOn.plus (11 + len)

/-- A denial of issuance under (d)(2), on one reading of (h)'s silence: it runs
from the day of conviction. The other reading carries (h) over to denials, which
is `suspendedOn`. The text of § 106.071 fixes no start for a denial. -/
def deniedOnFromConviction (convictedOn : Day) (len : Nat) (t : Day) : Bool :=
  convictedOn ≤ t && t < convictedOn.plus len

/-- (i): "A defendant who is not a child and who has been previously convicted
at least twice ... is not eligible to receive a deferred disposition or deferred
adjudication." Unlike (c), (i) does not say "minor". -/
def i071 (d : Defendant) : Bool :=
  !child d.ageAtTrial d.juvenileConductAge && 2 ≤ priorCount d.priors

/-- Deferred disposition is barred for a § 106.04 offense by § 106.04(d) or by § 106.071(i). -/
def deferredBarred04 (d : Defendant) : Bool := d04 d.priors || i071 d

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.AL, "106.01"), (.AL, "106.03"), (.AL, "106.04"), (.AL, "106.071"),
   (.AL, "106.02"), (.AL, "106.025"), (.AL, "106.05"), (.AL, "106.07"),
   (.AL, "106.115"), (.AL, "109.61"), (.AL, "1.02"), (.FA, "51.02"),
   (.GV, "311.014"), (.PE, "8.07"), (.PE, "12.21"), (.PE, "12.22"), (.PE, "12.23")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### § 106.03 -/

/-- Selling to someone 21 or older is never an offense under § 106.03, however careless. -/
theorem no_offense_selling_to_21 (s : Sale) (h : 21 ≤ s.buyerAge) : offense03 s = false := by
  have : minor s.buyerAge = false := by simp [minor]; omega
  simp [offense03, a03, this]

/-- (d) only takes the (b) defence away: a scan showing the license invalid never
turns an offense into a non-offense. A scan showing it valid is another matter
(`good_faith_scan_is_a_defence`). -/
theorem invalid_scan_never_helps_seller (s : Sale) (h : offense03 s = true) :
    offense03 { s with scanShowsInvalid := true } = true := by
  simp only [offense03, a03, b03, d03] at *
  cases s; simp_all

/-- § 109.61(e)(1): a scan reading "valid" and "over 21", relied on in good faith,
defeats liability whether or not § 106.03(b) is met. -/
theorem good_faith_scan_is_a_defence (s : Sale) (h1 : s.scanShowsValidOver21 = true)
    (h2 : s.defendantAccessedScan = true) (h3 : s.reliedInGoodFaith = true) :
    liable03 s = false := by
  simp [liable03, e109, e1_109, h1, h2, h3]

/-- A 19-year-old's card does not look like him, so (b) fails; the scan reading
it as valid and over 21, relied on in good faith, is still a defence. Without good
faith it is not. -/
example :
    let s : Sale := { buyerAge := 19,
                      proof := some { apparentlyValid := true, purportedAge := 22,
                                      governmentIssued := true },
                      scanShowsValidOver21 := true, defendantAccessedScan := true,
                      reliedInGoodFaith := true }
    offense03 s = true ∧ liable03 s = false ∧
      liable03 { s with reliedInGoodFaith := false } = true := by
  decide

/-- § 109.61(e)(2): an owner who supplied the scanner and training is not liable for
his employee's sale, unless he encouraged the violation. -/
example :
    let s : Sale := { buyerAge := 19, defendantIsStoreOwner := true,
                      soldByOwnersEmployee := true, providedWorkingScanner := true,
                      providedScanTraining := true }
    liable03 s = false ∧ liable03 { s with encouragedViolation := true } = true ∧
      liable03 { s with providedScanTraining := false } = true := by
  decide

/-- The (b) defence needs a displayed, government-issued document; a minor's
word alone is no defence, nor is a convincing private-issue card. -/
theorem word_or_private_card_is_no_defence :
    offense03 { buyerAge := 19 } = true ∧
    offense03 { buyerAge := 19,
                proof := some { apparentlyValid := true, photoAndDescriptionConsistent := true,
                                purportedAge := 22 } } = true ∧
    offense03 { buyerAge := 19,
                proof := some { apparentlyValid := true, photoAndDescriptionConsistent := true,
                                purportedAge := 22, governmentIssued := true } } = false := by
  decide

/-- The proof must purport "21 years of age or older": a good government card
that makes its holder 20 is no defence; one that makes him 21 is. -/
example :
    offense03 { buyerAge := 19,
                proof := some { apparentlyValid := true, photoAndDescriptionConsistent := true,
                                purportedAge := 20, governmentIssued := true } } = true ∧
    offense03 { buyerAge := 19,
                proof := some { apparentlyValid := true, photoAndDescriptionConsistent := true,
                                purportedAge := 21, governmentIssued := true } } = false := by
  decide

/-- The seller faces more than the minor ever does under § 106.071: Class A's
$4,000 and one year (Penal Code § 12.21, via `Core`) against at most $2,000 and 180 days. -/
theorem seller_faces_more (r : Range) :
    (fineLimits r).2 < maxFine c03 ∧ maxConfinement c03 = .years 1 ∧ jailDays r < 365 := by
  cases r <;> decide

/-! ### § 106.04 -/

/-- (e)(3) binds only a minor who called for someone else: one who called for
himself, was first, and then left, is outside (a); one who called for a friend
and left is not. -/
theorem leaving_matters_only_when_calling_for_another :
    a04 { age := 19, requestedEMS := true, firstToRequest := true } = false ∧
    a04 { age := 19, requestedEMS := true, firstToRequest := true, forAnother := true } = true := by
  decide

/-- (g) narrows (f): a minor who reports an assault to the police but was not
drinking when it happened is outside (f) once (g) is applied. -/
theorem g_is_strictly_narrower :
    ∃ m : Consumption, f04 m = true ∧ fDefense04 m = false :=
  ⟨{ age := 19, reportedAssault := true, reportedTo := some .lawEnforcement }, by decide⟩

/-! ### § 106.071: the bands of (d) -/

/-- (d)(2) leaves no gap and does not overlap: on conviction exactly one of
(A), (B), (C) applies for every count of priors. -/
theorem d2_bands_partition (n : Nat) :
    (d2A n && !d2B n && !d2C n) || (!d2A n && d2B n && !d2C n) || (!d2A n && !d2B n && d2C n) := by
  rcases (by omega : n = 0 ∨ n = 1 ∨ 2 ≤ n) with rfl | rfl | h
  · decide
  · decide
  · have : n ≠ 0 := by omega
    have : n ≠ 1 := by omega
    simp [d2A, d2B, d2C, *]

/-- **(d)(1) names no hours from two priors on.** Its opening words — "the
court shall order a minor ... to perform community service for" — reach every
minor placed on deferred disposition or convicted, but (A) covers no prior and
(B) exactly one. For two or more priors the text is silent: no community
service under (d)(1), or some in an amount the text does not give. -/
theorem d1_names_no_hours_exactly_from_two_priors (n : Nat) :
    d1Hours n = none ↔ 2 ≤ n := by
  rcases (by omega : n = 0 ∨ n = 1 ∨ 2 ≤ n) with rfl | rfl | h
  · decide
  · decide
  · have : n ≠ 0 := by omega
    have : n ≠ 1 := by omega
    simp [d1Hours, d1A, d1B, *]

/-- One more prior never lowers the count (f) gives. -/
theorem priorCount_cons (p : Prior) (ps : List Prior) :
    priorCount ps ≤ priorCount (p :: ps) := by
  simp only [priorCount, List.filter_cons]
  split <;> simp

/-- Suspension length is monotone in priors. -/
theorem d2_monotone (o : Outcome) (n m : Nat) (h : n ≤ m) : d2Days o n ≤ d2Days o m := by
  cases o
  · simp [d2Days]
  · simp only [d2Days, d2A, d2B, beq_iff_eq]
    by_cases h0 : n = 0 <;> by_cases h1 : n = 1 <;> by_cases h2 : m = 0 <;>
      by_cases h3 : m = 1 <;> simp [h0, h1, h2, h3] <;> omega

/-- One more prior never lowers the punishment range nor the suspension. -/
theorem one_more_prior_never_lowers (d : Defendant) (p : Prior) (o : Outcome) :
    (b071 d = .enhanced → b071 { d with priors := p :: d.priors } = .enhanced) ∧
    d2Days o (priorCount d.priors) ≤ d2Days o (priorCount (p :: d.priors)) := by
  have hc := priorCount_cons p d.priors
  refine ⟨?_, d2_monotone o _ _ hc⟩
  have key : c071 d = true → c071 { d with priors := p :: d.priors } = true := by
    simp only [c071, Bool.and_eq_true, decide_eq_true_eq]
    intro ⟨⟨a, b⟩, c⟩
    exact ⟨⟨a, b⟩, by omega⟩
  intro h
  unfold b071 at *
  cases hd : c071 d <;> simp [hd] at h
  simp [key hd]

/-! ### § 106.071(c) and (i) -/

/-- For a minor, (c) and (i) pick out the same defendants: whoever faces the
enhanced range cannot have a deferred disposition, and conversely. -/
theorem c_iff_i_for_minors (d : Defendant) (h : d.ageAtTrial < 21) :
    c071 d = i071 d := by
  simp [c071, i071, minor, h]

/-- (i) reaches past (c): it says "a defendant who is not a child", not "a
minor". A 21-year-old tried with two priors gets no enhanced range but is still
barred from deferred disposition. -/
theorem i_reaches_past_c :
    ∃ d : Defendant, c071 d = false ∧ i071 d = true :=
  ⟨{ ageAtTrial := 21, ageAtOffense := 20,
     priors := [⟨.s106_04, .conviction⟩, ⟨.s106_05, .deferredOrder⟩] }, by decide⟩

/-- **When is "is a minor who is not a child" measured?** The text says "shown
at the trial ... that the defendant is". Read at trial, one who drank at 20 and
is tried at 21 is not a minor and gets Class C; read at the offense, he gets
the enhanced range. The file follows the trial reading (`c071`). -/
theorem age_at_trial_or_at_offense :
    ∃ d : Defendant, d.ageAtOffense ≤ d.ageAtTrial ∧ c071 d = false ∧ c071AtOffense d = true :=
  ⟨{ ageAtTrial := 21, ageAtOffense := 20,
     priors := [⟨.s106_02, .conviction⟩, ⟨.s106_07, .conviction⟩] }, by decide⟩

/-- For a defendant who is not a child, § 106.04(d) adds nothing to § 106.071(i):
deferred disposition for consumption is barred exactly at two counted priors. -/
theorem deferred_barred_exactly_at_two (d : Defendant)
    (hc : child d.ageAtTrial d.juvenileConductAge = false) :
    deferredBarred04 d = true ↔ 2 ≤ priorCount d.priors := by
  have hsub : priors04 d.priors ≤ priorCount d.priors := by
    simp only [priors04, priorCount]
    induction d.priors with
    | nil => simp
    | cons p ps ih =>
      simp only [List.filter_cons]
      cases hs : p.section_ <;> simp [hs, f071, a071] <;> omega
  simp only [deferredBarred04, d04, i071, hc]
  constructor
  · intro h; simp at h; omega
  · intro h; simp [h]

/-- For a child, only § 106.04(d) bars deferral, and only for consumption
priors: a 16-year-old with a prior consumption deferral and a prior Title 3
adjudication for consumption is barred, one with two prior possession
convictions is not. -/
theorem child_barred_only_by_106_04_d :
    deferredBarred04 ⟨16, 16, none, [⟨.s106_04, .deferredOrder⟩, ⟨.s106_04, .title3Adjudication⟩]⟩
      = true ∧
    deferredBarred04 ⟨16, 16, none, [⟨.s106_05, .conviction⟩, ⟨.s106_05, .conviction⟩]⟩
      = false := by decide

/-! ### § 106.071(h): when the suspension runs -/

/-- The last day of a suspension, computed two ways: as the last day on which
`suspendedOn` holds, and as conviction day + 10 + length. -/
theorem last_day_two_ways (c : Day) (len : Nat) (t : Day) (hl : 0 < len) :
    (suspendedOn c len t = true ∧ suspendedOn c len (t.plus 1) = false) ↔
      t = c.plus (10 + len) := by
  obtain ⟨c⟩ := c
  obtain ⟨t⟩ := t
  simp only [suspendedOn, Day.plus, Day.le_def, Day.lt_def, Bool.and_eq_true, decide_eq_true_eq,
    Bool.and_eq_false_iff, decide_eq_false_iff_not, LawCore.Day.mk.injEq]
  omega

/-- Nothing is suspended in the ten days after conviction; the suspension is in
force on the 11th. -/
theorem first_ten_days_free (c : Day) (len k : Nat) (hk : k ≤ 10) (hl : 0 < len) :
    suspendedOn c len (c.plus k) = false ∧ suspendedOn c len (c.plus 11) = true := by
  simp [suspendedOn, Day.plus, Day.le_def, Day.lt_def]; omega

/-- **(h) is silent on denial, and the silence matters.** (d)(2) orders a
denial of issuance for a minor with no license, but (h) fixes a start only for
"a driver's license suspension". On every conviction (any count of priors) the
two readings disagree about the day of conviction itself: under (h) carried
over, he may still be issued a license that day; from conviction, he may not. -/
theorem denial_readings_differ (c : Day) (n : Nat) :
    suspendedOn c (d2Days .convicted n) c = false ∧
    deniedOnFromConviction c (d2Days .convicted n) c = true := by
  have : 0 < d2Days .convicted n := by
    simp only [d2Days]; repeat' split
    all_goals decide
  simp [suspendedOn, deniedOnFromConviction, Day.plus, Day.le_def, Day.lt_def]; omega

/-! ### Worked cases -/

-- A 19-year-old, third case: a prior possession conviction and a prior
-- consumption deferral. Enhanced range, 180 days, no (d)(1) hours, no deferral.
def thirdCase (age : Nat) : Defendant :=
  ⟨age, age, none, [⟨.s106_05, .conviction⟩, ⟨.s106_04, .deferredOrder⟩]⟩
example : b071 (thirdCase 19) = .enhanced ∧ deferredBarred04 (thirdCase 19) = true ∧
    d2Days .convicted (priorCount (thirdCase 19).priors) = 180 ∧
    d1Hours (priorCount (thirdCase 19).priors) = none := by decide
-- The same record at 16: Class C and deferral open, but the suspension is 180 days all the same.
example : b071 (thirdCase 16) = .classC ∧ deferredBarred04 (thirdCase 16) = false ∧
    d2Days .convicted (priorCount (thirdCase 16).priors) = 180 := by decide
-- First offense, convicted on 3 March 2025: 30 days, in force from 14 March (not the
-- 13th) through 12 April.
example : d2Days .convicted 0 = 30 ∧
    suspendedOn (date 2025 3 3) 30 (date 2025 3 13) = false ∧
    suspendedOn (date 2025 3 3) 30 (date 2025 3 14) = true ∧
    suspendedOn (date 2025 3 3) 30 (date 2025 4 12) = true ∧
    suspendedOn (date 2025 3 3) 30 (date 2025 4 13) = false := by decide
-- The same record tried at 17: a child if the earlier acts were done at 16 (Class C,
-- deferral open), not if they were done at 17 (enhanced, no deferral).
example : b071 { thirdCase 17 with juvenileConductAge := some 16 } = .classC ∧
    b071 { thirdCase 17 with juvenileConductAge := some 17 } = .enhanced ∧
    deferredBarred04 { thirdCase 17 with juvenileConductAge := some 16 } = false ∧
    deferredBarred04 { thirdCase 17 with juvenileConductAge := some 17 } = true := by decide
-- Literally, a 9-year-old is not a "child" (Family Code § 51.02(2)), so (c)'s
-- enhanced range reaches him; Penal Code § 8.07(a), (d) bars the prosecution.
example : b071 (thirdCase 9) = .enhanced := by decide
-- Drinking at home with a parent present: (a) is met, (b) is a defence.
example : a04 { age := 18, familyPresent := true } = true ∧
    liable04 { age := 18, familyPresent := true } = false := by decide

/-! ### Questions only case law can settle -/

namespace CaseLaw

/-- `f071`, `priorCount`, and through them `c071`, `i071`, `d1Hours`, `d2Days`. -/
def whatIsThisSectionInF : OpenQuestion where
  sections := [(.AL, "106.071")]
  question := "§ 106.071(f)(1) counts a Title 3 adjudication for \"conduct described by this \
    section\" and (f)(2) a deferred order \"for an offense alleged under this section\", but \
    § 106.071 itself describes no conduct and creates no offense. Do these reach every offense \
    to which the section applies under (a) (§§ 106.02, 106.025, 106.04, 106.05, 106.07)?"
  assumed := "Yes: \"this section\" in (f) means an offense to which the section applies \
    under (a), so every such prior disposition counts (`f071`, `priorCount`)."

/-- `c071` (and so `b071`); the other reading is `c071AtOffense` (`age_at_trial_or_at_offense`). -/
def whenIsMinorityMeasuredInC : OpenQuestion where
  sections := [(.AL, "106.071"), (.AL, "106.01"), (.FA, "51.02")]
  question := "§ 106.071(c) applies if \"shown at the trial ... that the defendant is a minor \
    who is not a child\". Is minority (and not being a child) measured at trial or when the \
    offense was committed?"
  assumed := "At trial (`c071`, using `ageAtTrial`), not at the offense (`c071AtOffense`)."

/-- `d1Hours`, `d2Days`, which take a count of priors and no age. -/
def doesDReachOneNoLongerAMinor : OpenQuestion where
  sections := [(.AL, "106.071")]
  question := "§ 106.071(d)(1) and (d)(2) order community service and a license suspension or \
    denial for \"a minor\" placed on deferred disposition or convicted. Do they apply to a \
    defendant who was a minor at the offense but is 21 or older at disposition?"
  assumed := "Yes: (d) is applied by the count of priors alone, without testing minority at \
    disposition (`d1Hours`, `d2Days`), unlike (c) as read by `c071`."

/-- `suspendedOn`, and so `last_day_two_ways` and the worked suspension case. -/
def whichDaysDoesASuspensionCover : OpenQuestion where
  sections := [(.AL, "106.071"), (.GV, "311.014"), (.AL, "1.02")]
  question := "§ 106.071(h) has a suspension take effect \"on the 11th day after the date the \
    minor is convicted\", and (d)(2) sets its length (\"30 days\" and so on). Is the 11th day \
    itself the first day of the suspension, so that a 30-day suspension after conviction on day \
    c runs from day c + 11 through day c + 40?"
  assumed := "Yes: the 11th day is c + 11 (first day excluded, Gov't Code § 311.014(a)) and \
    the suspension covers len days beginning that day (`suspendedOn`)."

/-- `suspendedOn`, applied to a permit as well as a license. -/
def doesHGovernPermits : OpenQuestion where
  sections := [(.AL, "106.071")]
  question := "§ 106.071(d)(2) suspends a \"driver's license or permit\", but (h) fixes the \
    start only of \"a driver's license suspension\". Does a permit suspension also take effect \
    on the 11th day after conviction?"
  assumed := "Yes: `suspendedOn` is used for a license or a permit alike."

theorem whatIsThisSectionInF_settled : Settled whatIsThisSectionInF := sorry
theorem whenIsMinorityMeasuredInC_settled : Settled whenIsMinorityMeasuredInC := sorry
theorem doesDReachOneNoLongerAMinor_settled : Settled doesDReachOneNoLongerAMinor := sorry
theorem whichDaysDoesASuspensionCover_settled : Settled whichDaysDoesASuspensionCover := sorry
theorem doesHGovernPermits_settled : Settled doesHGovernPermits := sorry

end CaseLaw

end TxLaw.Rules.AL.MinorAlcoholOffenses
