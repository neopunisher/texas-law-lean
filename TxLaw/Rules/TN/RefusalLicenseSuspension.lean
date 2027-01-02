import TxLaw.Rules.Core

/-!
# Transportation Code § 724.035: license suspension for refusing a breath or blood specimen

Written from the official text as downloaded (current through the 89th
Legislature, 2025): the facts asked about, the text subsection by subsection,
what follows.

A person who refuses an officer's request for a specimen loses the license for
180 days, or for two years if the driving record shows an alcohol-related or
drug-related enforcement contact in the 10 years before the arrest. A resident
with no license is instead denied one for the same period. "License" includes the
privilege to drive and a nonresident's operating privilege (§§ 521.001(6),
724.001(10)). No suspension is imposed after an acquittal on a charge from the
same arrest (§ 724.048(c)). The suspension starts
on the 40th day after the person gets, or is considered to have got, notice.

Modelled: the period ((a), (b)); suspension against denial ((a)(1), (a)(2)); the
acquittal bar of § 724.048(c); the start ((c)); the last day of the period.

Not modelled: what is an "alcohol-related or drug-related enforcement contact"
(§ 524.001(3); the contacts arrive as dated facts); notice under §§ 724.032 and
724.033 (the day notice is received or considered received is a fact); hearings
and stays under Chapter 724, Subchapter D; occupational licenses. This is a
reading aid, not legal advice.
-/

namespace TxLaw.Rules.TN.RefusalLicenseSuspension

open TxLaw.Rules

/-! ## 1. Types -/

/-- What § 724.035 asks about a person. -/
structure Facts where
  /-- "refuses the request of a peace officer to submit to the taking of a
  specimen". (a) -/
  refused : Bool
  /-- The person holds a driver's license. (a)(2) -/
  holdsDriversLicense : Bool
  /-- "the person is a resident without a license". (a)(2) -/
  resident : Bool
  /-- The date of the person's arrest. (b) -/
  arrest : Day
  /-- Dates of alcohol-related or drug-related enforcement contacts on the driving
  record. (b) -/
  contacts : List Day := []
  /-- The day the person received notice, or is considered to have received it.
  (c)(1), (c)(2) -/
  noticeDay : Day
  /-- "a criminal charge arising from the same arrest ... results in an
  acquittal". § 724.048(c) -/
  acquitted : Bool := false
  deriving DecidableEq, Repr

/-- What the department does. -/
inductive Action where
  /-- (a)(1): "suspend the person's license". -/
  | suspend
  /-- (a)(2): "issue an order denying the issuance of a license". -/
  | deny
  deriving DecidableEq, Repr

/-! ## 2. The text, subsection by subsection -/

/-- (a): denial for "a resident without a license"; otherwise suspension, since
"license" reaches a nonresident's operating privilege. **A choice:** see
`CaseLaw.unlicensedNonresident`. § 724.048(c) bars a suspension after an
acquittal; it does not speak of a denial (`CaseLaw.acquittalAndDenial`). -/
def action (f : Facts) : Option Action :=
  if !f.refused then none
  else if !f.holdsDriversLicense && f.resident then some .deny
  else if f.acquitted then none
  else some .suspend

/-- (b): a contact "during the 10 years preceding the date of the person's arrest".
**A choice:** a contact before the day of the arrest and no more than ten calendar
years before it (the arrest is on or before the tenth anniversary of the contact). See
`CaseLaw.tenYearsInclusive`. -/
def contactWithinTenYears (arrest c : Day) : Bool :=
  c < arrest && arrest ≤ plusYears c 10

/-- (b): the record shows one or more such contacts. -/
def priorContact (f : Facts) : Bool := f.contacts.any (contactWithinTenYears f.arrest)

/-- (a), (b): the period, as the day the suspension or denial ends once it has begun:
180 days, or two years. **A choice:** the effective day is excluded in counting
180 days (Gov't Code § 311.014(a)); see `CaseLaw.periodCounting`. -/
def periodEnd (f : Facts) (start : Day) : Day :=
  if priorContact f then plusYears start 2 else start.plus 180

/-- (c): "takes effect on the 40th day after the date on which the person" receives
notice or is considered to. -/
def effectiveDay (f : Facts) : Day := f.noticeDay.plus 40

/-- The length in days of the penalty on the first reading: 180, or two years. -/
def lengthDays (f : Facts) : Nat := (periodEnd f (effectiveDay f)).n - (effectiveDay f).n

/-! ## 3. Citations -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.TN, "724.035"), (.TN, "724.032"), (.TN, "724.033"), (.TN, "524.001"),
   (.TN, "724.048"), (.TN, "724.001"), (.TN, "521.001")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ## 4. Statements and proofs -/

/-- A licensed resident who refuses, no priors, notified 1 March 2027. -/
def clean : Facts :=
  { refused := true, holdsDriversLicense := true, resident := true,
    arrest := date 2027 2 20, noticeDay := date 2027 3 1 }

example : action clean = some .suspend := by decide
example : effectiveDay clean = date 2027 4 10 := by decide
example : lengthDays clean = 180 := by decide

/-- A contact within ten years doubles it to two years. -/
def repeatRefuser : Facts := { clean with contacts := [date 2020 5 5] }

example : priorContact repeatRefuser = true := by decide
example : periodEnd repeatRefuser (date 2027 4 10) = date 2029 4 10 := by decide

/-- A contact more than ten years back does not. -/
example : priorContact { clean with contacts := [date 2017 2 19] } = false := by decide

/-- A contact exactly ten years back counts (a choice). -/
example : priorContact { clean with contacts := [date 2017 2 20] } = true := by decide

/-- Neither a contact on the day of the arrest nor a later one is "preceding" it. -/
example : priorContact { clean with contacts := [date 2027 2 20] } = false ∧
    priorContact { clean with contacts := [date 2027 3 1] } = false := by decide

/-- An unlicensed resident is denied; an unlicensed nonresident's privilege is
suspended. -/
example : action { clean with holdsDriversLicense := false } = some .deny ∧
    action { clean with holdsDriversLicense := false, resident := false } = some .suspend := by
  decide

/-- Acquitted: the suspension may not be imposed. -/
example : action { clean with acquitted := true } = none := by decide

/-- No refusal, no action. -/
theorem no_refusal_no_action (f : Facts) (h : f.refused = false) : action f = none := by
  simp [action, h]

/-- Nothing happens before the 40th day. -/
theorem forty_day_wait (f : Facts) : (effectiveDay f).n = f.noticeDay.n + 40 := rfl

/-- A two-year period starting on 29 February ends on 28 February. -/
example : periodEnd repeatRefuser (date 2028 2 29) = date 2030 2 28 := by decide

/-- Without a qualifying contact the end is always 180 days after the start. -/
theorem clean_record_180 (f : Facts) (d : Day) (h : priorContact f = false) :
    periodEnd f d = d.plus 180 := by
  simp [periodEnd, h]

/-! ## 5. What the text leaves open -/

namespace CaseLaw

/-- `contactWithinTenYears`. -/
def tenYearsInclusive : OpenQuestion where
  sections := [(.TN, "724.035")]
  question := "Subsection (b) counts contacts 'during the 10 years preceding the date of \
    the person's arrest'. Is a contact on the tenth anniversary of the arrest date inside \
    the ten years?"
  assumed := "Yes: ten calendar years back to and including the same date \
    (`arrest ≤ plusYears c 10`)."

theorem tenYearsInclusive_settled : Settled tenYearsInclusive := sorry

/-- `periodEnd`. -/
def twoYearsCalendar : OpenQuestion where
  sections := [(.TN, "724.035")]
  question := "Subsection (b) makes the period 'two years'. Is that two calendar years from \
    the start (so 730 or 731 days), or 730 days?"
  assumed := "Two calendar years (`plusYears start 2`), the way Gov't Code § 311.005(12) \
    counts a year as 12 months."

def twoYearsCalendar_statute : StatuteAnswer twoYearsCalendar where
  citation := "Tex. Gov't Code § 311.005(12)"
  code := .GV
  sect := "311.005"
  words := "\"Year\" means 12 consecutive months."
  holding := "Two years is 24 consecutive months, measured by the calendar (730 or 731 days), not a flat \
    730 days. Chapter 311 applies through Transp. Code § 1.002, and § 724.035 supplies no \
    other definition."
  changed := false

/-- `action`. -/
def unlicensedNonresident : OpenQuestion where
  sections := [(.TN, "724.035"), (.TN, "521.001")]
  question := "Subsection (a)(2) denies a license to 'a resident without a license'. Is the \
    operating privilege of a nonresident who holds no license suspended under (a)(1)?"
  assumed := "Yes: § 521.001(6) makes that privilege a 'license' (`action`)."

def unlicensedNonresident_statute : StatuteAnswer unlicensedNonresident where
  citation := "Tex. Transp. Code §§ 521.001(a)(6), 724.001(10)"
  code := .TN
  sect := "521.001"
  words := "\"License\" means an authorization to operate a motor vehicle that is issued under or \
    granted by the laws of this state. The term includes: (A) a driver's license; (B) the \
    privilege of a person to operate a motor vehicle regardless of whether the person holds a \
    driver's license; and (C) a nonresident's operating privilege."
  holding := "Yes. Section 724.001(10) gives 'license' in chapter 724 the meaning in § 521.001, which \
    includes a person's privilege to operate a motor vehicle whether or not he holds a \
    driver's license, and a nonresident's operating privilege. Subsection (a)(2) of § 724.035 \
    reaches only residents without a license, so an unlicensed nonresident's privilege is \
    suspended under (a)(1)."
  changed := false

/-- `action` after an acquittal. -/
def acquittalAndDenial : OpenQuestion where
  sections := [(.TN, "724.048"), (.TN, "724.035")]
  question := "§ 724.048(c) says after an acquittal 'the suspension ... may not be imposed'. \
    Does it also undo a denial under § 724.035(a)(2)?"
  assumed := "No: it speaks only of a suspension."

theorem acquittalAndDenial_settled : Settled acquittalAndDenial := sorry

/-- `periodEnd`. -/
def periodCounting : OpenQuestion where
  sections := [(.TN, "724.035")]
  question := "A suspension takes effect on the 40th day and lasts 180 days. Is the \
    effective day the first of the 180?"
  assumed := "No: it is excluded and the 180th day after it is the last (`periodEnd`)."

theorem periodCounting_settled : Settled periodCounting := sorry

/-- `Facts.contacts`. -/
def contactDate : OpenQuestion where
  sections := [(.TN, "724.035"), (.TN, "524.001")]
  question := "§ 524.001(3) makes a contact a suspension, disqualification or prohibition \
    order. Which date places it within the 10 years: the order's, or the conduct's?"
  assumed := "Not decided here: `contacts` holds the dates the caller relies on."

theorem contactDate_settled : Settled contactDate := sorry

end CaseLaw

end TxLaw.Rules.TN.RefusalLicenseSuspension
