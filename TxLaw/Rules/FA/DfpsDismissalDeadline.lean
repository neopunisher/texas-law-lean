import TxLaw.Rules.Core

/-!
# Family Code § 263.401: the one-year dismissal date in a state termination suit

Written from the official text as downloaded (current through the 89th
Legislature, 2025): the facts asked about, the text subsection by subsection,
what follows.

A suit by the Department of Family and Protective Services that asks to end
the parent-child relationship, or to be named conservator, is dismissed
automatically on the first Monday after the first anniversary of the temporary
order naming the department temporary managing conservator, unless trial has
begun or the court has extended the date. An extension runs at most 180 days
from that Monday (§ 263.401(b)); a new trial, mistrial or remand starts a new
period of at most 180 days from that event ((b-1)).

Modelled: the first dismissal Monday ((a)); the extension and its findings
((b), (b-2), (b-3)); the new-trial period ((b-1)); the bar on a further
extension ((c)); the 60-day notice of the dismissal date ((a)).

Not modelled: what a "trial on the merits" is and when it has "commenced"
(`trialCommencedOnOrBefore` takes the fact as a day); the contents of the
orders (b)(2) and (b-1)(2) (further temporary orders); the "extraordinary
circumstances" and best-interest findings themselves, which are taken as facts;
the good-faith test of (b-2). No date is moved for a weekend or holiday; see
`CaseLaw.weekendAndHolidayDates`. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.FA.DfpsDismissalDeadline

open TxLaw.Rules

/-! ## 1. Types -/

/-- What § 263.401 asks about a suit. -/
structure Suit where
  /-- The day the court "rendered a temporary order appointing the department
  as temporary managing conservator". § 263.401(a) -/
  orderDate : Day
  /-- The suit was "filed by the department". § 263.401(a) -/
  filedByDepartment : Bool := true
  /-- It "requests termination of the parent-child relationship or requests that
  the department be named conservator of the child". § 263.401(a) -/
  seeksTerminationOrConservatorship : Bool := true
  /-- The court found "extraordinary circumstances necessitate the child
  remaining in the temporary managing conservatorship of the department".
  § 263.401(b) -/
  extraordinaryCircumstances : Bool := false
  /-- The court found that "continuing the appointment of the department as
  temporary managing conservator is in the best interest of the child".
  § 263.401(b) -/
  bestInterest : Bool := false
  /-- (b-3)(1): "a parent of a child has made a good faith effort to
  successfully complete the service plan but needs additional time". -/
  goodFaithNeedsTime : Bool := false
  /-- (b-3)(2): "on completion of the service plan the court intends to order
  the child returned to the parent". -/
  intendsReturn : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, subsection by subsection -/

/-- The first anniversary of the temporary order. -/
def anniversary (s : Suit) : Day := plusYears s.orderDate 1

/-- "The first Monday after" a day: always strictly later, so a day that is
itself a Monday gives the Monday a week on. `weekday` counts from Monday = 0. -/
def firstMondayAfter (d : Day) : Day := d.plus (7 - d.weekday)

/-- § 263.401(a): "on the first Monday after the first anniversary of the date
the court rendered a temporary order", the suit is dismissed unless trial has
begun or an extension was granted. -/
def s263401_a_date (s : Suit) : Day := firstMondayAfter (anniversary s)

/-- The dismissal date (a) sets for this suit; `none` if (a) does not reach it. -/
def dismissalDate (s : Suit) : Option Day :=
  if s.filedByDepartment && s.seeksTerminationOrConservatorship then some (s263401_a_date s)
  else none

/-- § 263.401(a): "Not later than the 60th day before the day the suit is
automatically dismissed, the court shall notify all parties" of the date. -/
def noticeDeadline (dismissal : Day) : Day := dismissal.minus 60

/-- § 263.401(b), first sentence: the court may keep the suit past (a) only if
it finds both extraordinary circumstances and best interest. -/
def s263401_b_findings (s : Suit) : Bool := s.extraordinaryCircumstances && s.bestInterest

/-- § 263.401(b-3): "A court shall find ... that extraordinary circumstances
necessitate" the child staying if both (1) and (2) hold. -/
def s263401_b3_mustFind (s : Suit) : Bool := s.goodFaithNeedsTime && s.intendsReturn

/-- § 263.401(b), second sentence: "for a period not to exceed 180 days after
the time described by Subsection (a)". The last day the new dismissal date may
be set. -/
def s263401_b_latest (s : Suit) : Day := (s263401_a_date s).plus 180

/-- § 263.401(b)(1): the new automatic-dismissal date "must be not later than
the 180th day after the time described by Subsection (a)". -/
def validExtensionDate (s : Suit) (newDate : Day) : Bool :=
  s263401_b_findings s && newDate ≤ s263401_b_latest s

/-- § 263.401(b-1)(1): after a new trial is granted, a mistrial, or a remand,
the new date "must be a date not later than the 180th day after the date on
which" the motion was granted or the appellate court remanded.

It applies only where the initial trial commenced "within the time required by
Subsection (a) or (b)". -/
def validNewTrialDate (initialTrialInTime : Bool) (event newDate : Day) : Bool :=
  initialTrialInTime && newDate ≤ event.plus 180

/-- § 263.401(c), second sentence: no additional extension "that extends the suit
beyond the required date for dismissal under Subsection (b) or (b-1)". `required`
is the date the court's order set. -/
def validFurtherExtension (required newDate : Day) : Bool := newDate ≤ required

/-- Whether trial "commenced" in time. **A choice:** a trial that begins on the
dismissal Monday itself is in time ("Unless the court has commenced the trial
on the merits" is read as on or before the day dismissal would occur). See
`CaseLaw.trialOnDismissalDay`. -/
def trialCommencedOnOrBefore (trial : Option Day) (d : Day) : Bool :=
  match trial with
  | some t => t ≤ d
  | none => false

/-- § 263.401(a), (c): on day `today`, is the suit gone, given the dismissal date
in force and when trial began, if it did? Dismissal is "automatic ... without a
court order". `extended` says the date was set under (b) or (b-1), for which (c)
asks that trial commence "before the dismissal date". -/
def dismissed (dismissalDate today : Day) (trial : Option Day) (extended : Bool := false) :
    Bool :=
  dismissalDate ≤ today &&
    !(if extended then trial.any (fun t => decide (t < dismissalDate))
      else trialCommencedOnOrBefore trial dismissalDate)

/-! ## 3. Citations -/

/-- The sections this file reads. -/
def cites : List (Code × String) := [(.FA, "263.401")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ## 4. Statements and proofs -/

/-- The first Monday after a day is a Monday. -/
theorem firstMondayAfter_is_monday (d : Day) : (firstMondayAfter d).weekday = 0 := by
  simp only [firstMondayAfter, Day.weekday, LawCore.Day.plus]
  omega

/-- It is strictly later than the day, and at most a week later. -/
theorem firstMondayAfter_bounds (d : Day) :
    d.n < (firstMondayAfter d).n ∧ (firstMondayAfter d).n ≤ d.n + 7 := by
  simp only [firstMondayAfter, Day.weekday, LawCore.Day.plus]
  omega

/-- The dismissal Monday falls after the first anniversary and within a week of it. -/
theorem dismissal_within_a_week_of_anniversary (s : Suit) :
    (anniversary s).n < (s263401_a_date s).n ∧ (s263401_a_date s).n ≤ (anniversary s).n + 7 :=
  firstMondayAfter_bounds _

/-- The dismissal date is always a Monday. -/
theorem dismissal_is_monday (s : Suit) : (s263401_a_date s).weekday = 0 :=
  firstMondayAfter_is_monday _

/-- A temporary order on Monday 7 December 2026: the anniversary is Tuesday
7 December 2027, and the suit is dismissed on Monday 13 December 2027. -/
example : s263401_a_date { orderDate := date 2026 12 7 } = date 2027 12 13 := by decide

/-- An order on a day whose anniversary is a Monday: the next Monday, a week later. -/
example : s263401_a_date { orderDate := date 2025 12 8 } = date 2026 12 14 := by decide

/-- An order on 29 February 2028: the anniversary is 28 February 2029
(`plusYears`), a Wednesday; the first Monday after is 5 March 2029. -/
example : s263401_a_date { orderDate := date 2028 2 29 } = date 2029 3 5 := by decide

/-- The 60-day notice for a dismissal on 13 December 2027 is due by 14 October 2027. -/
example : noticeDeadline (date 2027 12 13) = date 2027 10 14 := by decide

/-- No findings, no extension: an extension date is invalid without (b)'s two findings. -/
theorem no_extension_without_findings (s : Suit) (d : Day)
    (h : s263401_b_findings s = false) : validExtensionDate s d = false := by
  simp [validExtensionDate, h]

/-- The longest an extension can run is exactly 180 days past the first Monday. -/
theorem extension_cap (s : Suit) (d : Day) (h : validExtensionDate s d = true) :
    d.n ≤ (s263401_a_date s).n + 180 := by
  simp only [validExtensionDate, Bool.and_eq_true, decide_eq_true_eq] at h
  have := h.2
  simp only [s263401_b_latest, LawCore.Day.plus, Day.le_def] at this
  omega

/-- (c): "The court may not grant an additional extension": nothing later than the
date already required. -/
theorem no_further_extension (required d : Day) (h : required < d) :
    validFurtherExtension required d = false := by
  simp only [validFurtherExtension, decide_eq_false_iff_not, Day.le_def, Day.lt_def] at h ⊢
  omega

/-- A new trial restarts a 180-day count from the event, if the first trial was in
time. -/
example : validNewTrialDate true (date 2027 3 1) (date 2027 8 28) = true ∧
    validNewTrialDate true (date 2027 3 1) (date 2027 8 29) = false ∧
    validNewTrialDate false (date 2027 3 1) (date 2027 8 28) = false := by decide

/-- Under an extension, trial beginning on the dismissal date is too late. -/
example : dismissed (date 2028 6 9) (date 2028 6 9) (some (date 2028 6 9)) true = true ∧
    dismissed (date 2028 6 9) (date 2028 6 9) (some (date 2028 6 8)) true = false := by decide

/-- A suit the department did not file has no dismissal date under (a). -/
example : dismissalDate { orderDate := date 2026 12 7, filedByDepartment := false } = none := by
  decide

/-- (b-3): a parent who needs more time and whom the court means to give the
child back makes the extraordinary-circumstances finding mandatory. -/
example : s263401_b3_mustFind { orderDate := date 2026 12 7, goodFaithNeedsTime := true, intendsReturn := true } = true := by
  decide

/-- (b-3) needs both limbs. -/
example : s263401_b3_mustFind { orderDate := date 2026 12 7, goodFaithNeedsTime := true } = false := by
  decide

/-- Trial begun before the Monday saves the suit; not begun, it is gone that Monday. -/
example : dismissed (date 2027 12 13) (date 2027 12 13) (some (date 2027 12 1)) = false ∧
    dismissed (date 2027 12 13) (date 2027 12 13) none = true ∧
    dismissed (date 2027 12 13) (date 2027 12 12) none = false := by decide

/-- Trial that begins after the dismissal day is too late. -/
example : dismissed (date 2027 12 13) (date 2027 12 14) (some (date 2027 12 14)) = true := by decide

/-! ## 5. What the text leaves open -/

namespace CaseLaw

/-- `trialCommencedOnOrBefore`, and so `dismissed`. -/
def trialOnDismissalDay : OpenQuestion where
  sections := [(.FA, "263.401")]
  question := "Subsection (a) dismisses the suit 'on the first Monday after the first \
    anniversary' 'unless the court has commenced the trial on the merits'. If trial begins on \
    that Monday itself, is the suit saved?"
  assumed := "Yes: a trial that starts on or before the dismissal Monday has commenced in time \
    (`trialCommencedOnOrBefore` uses `≤`)."

theorem trialOnDismissalDay_settled : Settled trialOnDismissalDay := sorry

/-- `validExtensionDate`, and so `extension_cap`. -/
def extensionCountsFromMonday : OpenQuestion where
  sections := [(.FA, "263.401")]
  question := "Subsection (b) allows 180 days 'after the time described by Subsection (a)'. \
    Is the count from the dismissal Monday, or from the anniversary?"
  assumed := "From the dismissal Monday, the 'time described by Subsection (a)': that is the \
    moment the suit would otherwise be dismissed (`s263401_b_latest`)."

def extensionCountsFromMonday_statute : StatuteAnswer extensionCountsFromMonday where
  citation := "Tex. Fam. Code § 263.401(a)-(b)"
  code := .FA
  sect := "263.401"
  words := "the court may retain the suit on the court's docket for a period not to exceed 180 days \
    after the time described by Subsection (a)."
  holding := "From the dismissal Monday. The time (a) describes for termination of jurisdiction and \
    automatic dismissal is the first Monday after the first anniversary. (b) uses the same \
    phrase for the time after which the court may not otherwise keep the suit. The anniversary \
    is only the reference point for finding that Monday."
  changed := false

/-- `s263401_a_date`, `s263401_b_latest`. -/
def weekendAndHolidayDates : OpenQuestion where
  sections := [(.FA, "263.401")]
  question := "A Monday under (a) can be a legal holiday, and the 180th day after a Monday \
    is always a Saturday. Does Gov't Code § 311.014(b) move either date?"
  assumed := "No: (a) names a day and (b)(1) caps the date the court may set; neither is \
    moved. The case law has not been searched for this."

theorem weekendAndHolidayDates_settled : Settled weekendAndHolidayDates := sorry

end CaseLaw

end TxLaw.Rules.FA.DfpsDismissalDeadline
