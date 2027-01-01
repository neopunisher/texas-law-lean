import TxLaw.Rules.Court.CivilTime

/-!
# Tex. R. Disciplinary P. 1.03(C), 2.10, 2.15, 2.17, 17.06: lawyer grievances

The four-year limit on discipline and its exceptions, classification of a
grievance, the respondent's election, and the evidentiary panel's dates and
discovery limits. Written from `data/derived/text/TRDP.jsonl`.

Rule 1.03(C) counts days: the day of the event is left out, the last day is
kept, and a last day that is a Saturday, Sunday or legal holiday runs to the next
day that is none of these. Legal holidays are an input.

**Not modelled.** Rule 17.06(D)'s discovery of concealed misconduct is an input;
investigation and Just Cause (2.12–2.14), district court proceedings (Part III),
compulsory discipline (Part VIII), appeals, and the Sanction Guidelines. A
reading aid, not legal advice.
-/

namespace TxLaw.Rules.Court.LawyerDiscipline

open TxLaw.Rules TxLaw.Rules.Court.CivilTime

/-- 1.03(C): the last day of a period of `n` days after an event. -/
def rule1_03C (holiday : Holidays) (event : Day) (n : Nat) : Day := roll holiday (event.plus n)

/-- A grievance, for limitations. -/
structure Grievance where
  misconductOccurred : Day
  received : Day
  /-- A disciplinary action seeking compulsory discipline under Part VIII. -/
  compulsory : Bool := false
  /-- A prosecutor's violation of Disciplinary R. Prof'l Conduct 3.09(d) in a
  prosecution that resulted in wrongful imprisonment: the day of release. -/
  wrongfullyImprisonedReleased : Option Day := none
  /-- Fraud or concealment is involved: the day the complainant discovered, or
  should have discovered, the misconduct. -/
  concealedDiscovered : Option Day := none
  deriving DecidableEq

/-- 17.06(D): with fraud or concealment, a period does not begin to run until
the misconduct was, or should have been, discovered. -/
def rule17_06D (discovered : Option Day) (from_ : Day) : Day :=
  match discovered with
  | some d => from_.later d
  | none => from_

/-- 17.06(A)–(D): may the attorney be disciplined, so far as time goes? -/
def rule17_06 (g : Grievance) : Bool :=
  g.compulsory ||
  decide (g.received ≤ plusYears (rule17_06D g.concealedDiscovered g.misconductOccurred) 4) ||
  match g.wrongfullyImprisonedReleased with
  | some r => decide (g.received ≤ plusYears (rule17_06D g.concealedDiscovered r) 4)
  | none => false

/-- 2.10: the Chief Disciplinary Counsel classifies within thirty days. -/
def classifyBy (h : Holidays) (received : Day) : Day := rule1_03C h received 30

/-- 2.10(A), (B): an appeal of a classification, by either side, within thirty
days of notice. -/
def classificationAppealBy (h : Holidays) (notified : Day) : Day := rule1_03C h notified 30

/-- 2.10(A): after an affirmed Inquiry, one amendment within twenty days. -/
def amendBy (h : Holidays) (notifiedOfAffirmance : Day) : Day :=
  rule1_03C h notifiedOfAffirmance 20

/-- 2.10(B): the response to a Complaint, thirty days after receipt of the
notice; an appeal stays it, and after affirmance it runs thirty days from notice
of the affirmance. `none` while the appeal is pending. -/
def responseBy (h : Holidays) (received : Day) (appealed : Bool) (affirmedNotice : Option Day) :
    Option Day :=
  if appealed then affirmedNotice.map (rule1_03C h · 30) else some (rule1_03C h received 30)

/-- 2.15: the election of a district court, within twenty days. -/
def electionBy (h : Holidays) (noticeReceived : Day) : Day := rule1_03C h noticeReceived 20

inductive Forum where
  | districtCourt
  | evidentiaryPanel
  deriving DecidableEq, Repr

/-- 2.15: a timely election of a district court takes the case there; otherwise,
including by silence, it goes to an evidentiary panel. -/
def forum (h : Holidays) (noticeReceived : Day) (electsCourt : Option Day) : Forum :=
  match electsCourt with
  | some d =>
    if decide (d ≤ electionBy h noticeReceived) then .districtCourt else .evidentiaryPanel
  | none => .evidentiaryPanel

/-- 2.17: the panel is appointed within fifteen days of the earlier of receipt of
the election and the day after the right to elect expires. -/
def panelAppointedBy (h : Holidays) (noticeReceived : Day) (electionReceived : Option Day) : Day :=
  let after := (electionBy h noticeReceived).plus 1
  rule1_03C h ((electionReceived.getD after).earlier after) 15

/-- 2.17(A): the evidentiary petition, within sixty days of the earlier of
receipt of the election and the election deadline. -/
def petitionBy (h : Holidays) (noticeReceived : Day) (electionReceived : Option Day) : Day :=
  let deadline := electionBy h noticeReceived
  rule1_03C h ((electionReceived.getD deadline).earlier deadline) 60

/-- 2.17(B): the answer, by 5:00 p.m. on the first Monday following the
expiration of twenty days after service. -/
def answerBy (h : Holidays) (served : Day) : Day :=
  roll h ((served.plus 20).plus (7 - (served.plus 20).weekday))

/-- 2.17(O): a hearing needs forty-five days' notice unless all waive, and is set
no later than 180 days after the answer, except for good cause. -/
def hearingNoticeGood (noticed hearing : Day) (waived : Bool) : Bool :=
  waived || decide (noticed.plus 45 ≤ hearing)

def hearingLatest (h : Holidays) (answerFiled : Day) : Day := rule1_03C h answerFiled 180

/-- 2.17(E)(2), (3): discovery limits in an evidentiary proceeding. -/
def depositionHours : Nat := 6
def interrogatoryLimit : Nat := 25

/-- 2.17(P)(1): judgment within thirty days of the hearing. -/
def judgmentBy (h : Holidays) (hearingEnded : Day) : Day := rule1_03C h hearingEnded 30

def courtCites : List (RuleSet × String) :=
  [(.TRDP, "1.03"), (.TRDP, "2.10"), (.TRDP, "2.15"), (.TRDP, "2.17"), (.TRDP, "17.06")]

#guard courtCitesExist courtCites

/-! ## Statements and proofs -/

/-- **Limitations never bars compulsory discipline.** -/
theorem compulsory_never_barred (g : Grievance) (h : g.compulsory = true) :
    rule17_06 g = true := by
  simp [rule17_06, h]

/-- **Silence sends the case to a panel.** -/
theorem silence_is_a_panel (h : Holidays) (d : Day) : forum h d none = .evidentiaryPanel := rfl

/-- An appeal of the classification leaves no response date until it is
decided. -/
theorem appeal_stays_response (h : Holidays) (d : Day) : responseBy h d true none = none := rfl

/-- Misconduct on 4 December 2022: a grievance received 4 December 2026 is in
time, one the next day is not. -/
example : rule17_06 ⟨date 2022 12 4, date 2026 12 4, false, none, none⟩ = true := by decide
example : rule17_06 ⟨date 2022 12 4, date 2026 12 5, false, none, none⟩ = false := by decide
/-- Released in 2025: a prosecutor's 2010 violation can still be reached. -/
example : rule17_06 ⟨date 2010 1 4, date 2026 12 4, false, some (date 2025 1 6), none⟩ = true := by
  decide
/-- Served Tuesday 1 December 2026, the answer is due Monday the 28th. -/
example : answerBy noHolidays (date 2026 12 1) = date 2026 12 28 := by decide
/-- Twenty days from 14 December 2026 end on a Sunday, so the election may be
made on Monday 4 January. -/
example : electionBy noHolidays (date 2026 12 14) = date 2027 1 4 := by decide

/-! ## Questions the text leaves open -/

namespace CaseLaw

def fourYearsOnAWeekend : OpenQuestion where
  sections := []
  question := "Tex. R. Disciplinary P. 17.06(A) and 1.03(C): when the fourth anniversary of the misconduct is a Saturday, Sunday or legal holiday, is a grievance received the next business day in time? Rule 17.06(A) speaks of misconduct that occurred more than four years before the date of receipt, not of a period to act in."
  assumed := "No (`rule17_06` carries nothing forward): the test is the age of the misconduct on the day of receipt."

theorem fourYearsOnAWeekend_settled : Settled fourYearsOnAWeekend := sorry

end CaseLaw

end TxLaw.Rules.Court.LawyerDiscipline
