import TxLaw.Rules.Core

/-!
# Transportation Code § 724.035: license suspension for refusing a breath or blood specimen

Written from the official text as downloaded (current through the 89th
Legislature, 2025): the facts asked about, the text subsection by subsection,
what follows.

A person who refuses an officer's request for a specimen loses the license for
180 days, or for two years if the driving record shows an alcohol-related or
drug-related enforcement contact in the 10 years before the arrest. A resident
with no license is instead denied one for the same period. The suspension starts
on the 40th day after the person gets, or is considered to have got, notice.

Modelled: the period ((a), (b)); suspension against denial ((a)(1), (a)(2)); the
start ((c)); the last day of the period.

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
  /-- The person holds a license to operate a motor vehicle. (a)(1) -/
  hasLicense : Bool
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
  deriving DecidableEq, Repr

/-- What the department does. -/
inductive Action where
  /-- (a)(1): "suspend the person's license". -/
  | suspend
  /-- (a)(2): "issue an order denying the issuance of a license". -/
  | deny
  deriving DecidableEq, Repr

/-! ## 2. The text, subsection by subsection -/

/-- (a): suspension for a licensee; denial for "a resident without a license". A
non-resident without a license gets neither; the text names no action. -/
def action (f : Facts) : Option Action :=
  if !f.refused then none
  else if f.hasLicense then some .suspend
  else if f.resident then some .deny
  else none

/-- (b): a contact "during the 10 years preceding the date of the person's arrest".
**A choice:** a contact on or before the arrest and no more than ten calendar years
before it (the arrest is on or before the tenth anniversary of the contact). See
`CaseLaw.tenYearsInclusive`. -/
def contactWithinTenYears (arrest c : Day) : Bool :=
  c ≤ arrest && arrest ≤ plusYears c 10

/-- (b): the record shows one or more such contacts. -/
def priorContact (f : Facts) : Bool := f.contacts.any (contactWithinTenYears f.arrest)

/-- (a), (b): the period, as the day the suspension or denial ends once it has begun:
180 days, or two years. -/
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
  [(.TN, "724.035"), (.TN, "724.032"), (.TN, "724.033"), (.TN, "524.001")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ## 4. Statements and proofs -/

/-- A licensed resident who refuses, no priors, notified 1 March 2027. -/
def clean : Facts :=
  { refused := true, hasLicense := true, resident := true,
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

/-- A contact after the arrest does not count: it is not "preceding". -/
example : priorContact { clean with contacts := [date 2027 3 1] } = false := by decide

/-- An unlicensed resident is denied; an unlicensed non-resident gets nothing. -/
example : action { clean with hasLicense := false } = some .deny ∧
    action { clean with hasLicense := false, resident := false } = none := by decide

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

theorem twoYearsCalendar_settled : Settled twoYearsCalendar := sorry

end CaseLaw

end TxLaw.Rules.TN.RefusalLicenseSuspension
