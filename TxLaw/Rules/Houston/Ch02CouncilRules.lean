import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 2, § 2-2: the council's rules of procedure

Written from the printed code (Supplement No. 92; § 2-2 as amended through
Ord. No. 2026-0437). § 2-2 is one section of 24 numbered rules; this file
writes out the ones with a number, a time, a count or a condition in them:

* Rules 1, 2 and 7: the session clock (1:30 p.m. Tuesday, 9:00 a.m. Wednesday,
  5:00 p.m. on the month's last Tuesday), the 5 p.m.–9 a.m. recess, the agenda
  reading window, the three ten-minute presentations, the monthly financial report;
* Rule 3: the consent agenda (posted and sent to members 72 hours ahead; removing
  one related item removes all);
* Rule 4: the tag (one week; not for a mayoral appointment noticed 14 days ahead,
  nor, by Rule 19b, for council-appointment nominations);
* Rule 5: the $10 attendance fine;
* Rule 6: the code of conduct's deadlines, the strike lists and the two-thirds votes;
* Rules 8 and 10: public speakers (1, 2 or 3 minutes; one minute when more than
  150 minutes are asked for), five-minute questioning and debate rounds (an
  answer under way may be finished);
* Rules 9, 11–14, 16–20: readings, appeals (24 hours, 60 days), roll call,
  silence as "aye", 90 days before reconsideration, council appointments,
  suspension by two-thirds;
* Rules 22–24: decorum (not an offense), agenda items by three to eight
  members, the committee route (14 days, 7 days, 48 hours).

The Charter numbers this file relies on are taken from the Charter text in the
same printed code: the council is "the Mayor and the number of Council Members
hereinafter prescribed" (Art. V, § 1), sixteen Council Members (Art. V, § 2), a
quorum is "a majority of the members elected" unless vacancies leave fewer than
two-thirds of them, and then all who remain (Art. VII, § 3), and a member is
impeached and removed "by a vote of a two-thirds majority of the members
elected" (Art. VII, § 6).

What the text leaves open, each stated as a theorem:

* **The month's last Tuesday session starts in recess.** Rule 1a sets it at
  5:00 p.m.; Rule 7a puts regular meetings "in recess between the hours of
  5:00 p.m. on Tuesdays and 9:00 a.m. on Wednesdays"
  (`final_tuesday_session_starts_in_recess`). Rule 8a repeats the 5 p.m. time
  for public appearances, so the evening session is plainly intended; read as
  the more specific rule it displaces Rule 7a for that day. (Rule 2a(4)'s
  appearances "promptly at 2:00 p.m." are "as provided in Rule 8", and Rule 8a
  carries the 5:00 p.m. exception, so that is no second conflict:
  `final_tuesday_appearances_not_at_two`.)
* **Two-thirds of whom.** Rule 6 counts "council members" without the mayor,
  and only those "currently serving" (16 with no seat vacant, so 11 votes), for a
  finding of misconduct and for discipline, impeachment and removal included;
  the Charter's impeachment vote is two-thirds "of the members elected", which is
  12 if the mayor is one of them (`impeachment_votes_differ`). Rule 20's "2/3 of
  the members of council" has the same two readings.
* **"Those two candidates having the greatest number of votes"** (Rule 19c) is
  not always two candidates: with 5, 4 and 4 votes nobody has a majority and
  the second place is shared (`runoff_pair_undetermined`).
* **The strike lists cannot fail with one complainant and one respondent.** In
  Rule 6 II.B(3) each side strikes at most three names from a list of the
  members not party to the complaint (fourteen, at least twelve), so names
  approved on both lists remain (`strike_lists_leave_a_name`). Chance can still
  decide: B(4) also sends the choice to "an impartial means of chance" if a
  mutually agreed member "is unable or unwilling to serve" (`chosenByChance`).
  With several complainants or respondents the list is shorter and the "fail to
  identify" branch can be reached.

Worked examples: three ten-minute presentations total half an hour, but they
follow roll call and minutes, so they can run past 2:00; 50 speakers
asking three minutes each speak for 150 minutes, 51 for 51 minutes
(`rule8b_cliff`); with no seat vacant, a Rule 23 request never carries a
quorum's signatures (`rule23_signers_below_quorum`); the monthly report, a
Wednesday item, usually falls in the next calendar month
(`financial_report_month`).

Choices, each marked "**A choice:**" where made. Not modelled: Robert's Rules
(Rule 21), the content of the standards of conduct (Rule 6 I), what is
"germane and relevant" (Rule 8a), orderly conduct (Rule 22e, Penal Code
§§ 42.01, 42.05). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch02CouncilRules

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- Rule 22e measures conduct against Penal Code §§ 42.01 and 42.05. -/
def cites : List (Code × String) := [(.PE, "42.01"), (.PE, "42.05")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String := ["2-2"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. The council and its votes -/

/- Clock times are minutes since midnight, `Common.hm`: `hm 13 30` is 1:30 p.m. -/

/-- Charter Art. V, § 2: sixteen Council Members (eleven district, five at-large). -/
def councilMembers : Nat := 16

/-- Charter Art. V, § 1: the council is "the Mayor and the number of Council
Members hereinafter prescribed": seventeen with the mayor. -/
def councilWithMayor : Nat := councilMembers + 1

/-- The least whole number of votes that is at least two-thirds of `n`. -/
def twoThirds (n : Nat) : Nat := (2 * n + 2) / 3

/-- The least whole number that is a majority (more than half) of `n`. -/
def majorityOf (n : Nat) : Nat := n / 2 + 1

/-- `twoThirds n` is the least `k` with `3k ≥ 2n`. -/
theorem twoThirds_spec (n k : Nat) : twoThirds n ≤ k ↔ 2 * n ≤ 3 * k := by
  simp only [twoThirds]; omega

/-- Charter Art. VII, § 3: "A quorum shall consist of a majority of the members
elected, except where the number of members, due to vacancies, is reduced to less
than two-thirds of the total number of members elected, in which event a quorum
shall consist of all the remaining members". `elected`: the total number of
members elected; `remaining`: those left after vacancies. -/
def quorum (elected remaining : Nat) : Nat :=
  if 3 * remaining < 2 * elected then remaining else majorityOf elected

/-- With no seat vacant the quorum is nine, whether or not the mayor is counted. -/
theorem quorum_is_nine :
    quorum councilWithMayor councilWithMayor = 9 ∧ quorum councilMembers councilMembers = 9 := by
  decide

/-- Ten of seventeen left is less than two-thirds: all ten are needed. Twelve
left is not, and the quorum stays nine. -/
example : quorum councilWithMayor 10 = 10 ∧ quorum councilWithMayor 12 = 9 := by decide

/-! ## 2. Sessions and recess: Rules 1, 2, 7, 8a -/

/-- The two daily sessions of the regular weekly meeting. -/
inductive SessionDay where
  | tuesday | wednesday
  deriving DecidableEq, Repr

/-- Rule 1a: "two daily sessions commencing at 1:30 p.m. on Tuesday and at
9:00 a.m. on Wednesday ... The final nonconsolidated Tuesday session of each
month shall take place at 5:00 p.m." `finalTuesday`: the month's last
nonconsolidated Tuesday session. -/
def sessionStart : SessionDay → (finalTuesday : Bool) → Nat
  | .tuesday, false => hm 13 30
  | .tuesday, true => hm 17 0
  | .wednesday, _ => hm 9 0

/-- Rule 7a: "Regular meetings of the city council shall be in recess between
the hours of 5:00 p.m. on Tuesdays and 9:00 a.m. on Wednesdays."
**A choice:** the recess begins at 5:00 p.m. itself and ends when 9:00 a.m.
Wednesday begins, the Wednesday session's starting time. -/
def inRecess : SessionDay → Nat → Bool
  | .tuesday, t => hm 17 0 ≤ t
  | .wednesday, t => t < hm 9 0

/-- Rules 2a(4) and 8a: public appearances "shall commence promptly at 2:00 p.m."
(Rule 2a(4)); "The last non-consolidated Tuesday session of each month shall be
scheduled for 5:00 p.m." (Rule 8a). This follows Rule 8a. -/
def appearancesStart (finalTuesday : Bool) : Nat :=
  if finalTuesday then hm 17 0 else hm 14 0

/-- Rule 7b: when public appearances are not finished by the 5:00 p.m. recess
and speakers who timely asked to speak on identifiable Wednesday agenda items
remain, council may, "at the discretion of a majority of the members present",
continue or reconvene to hear them. Rule 7c: subsection b "shall not be
construed to require" that for a speaker who was called and was not present. It
takes away a duty, not the discretion, so whether only absent speakers remain
does not change the answer. -/
def mayContinuePast5 (unfinished speakersOnWednesdayItems _calledAndAbsentOnly : Bool)
    (yes present : Nat) : Bool :=
  unfinished && speakersOnWednesdayItems && decide (majorityOf present ≤ yes)

/-- Only absent speakers remain: council need not continue, but may. -/
example : mayContinuePast5 true true true 9 9 = true := by decide

/-- Ordinary sessions start outside the recess. -/
theorem regular_sessions_start_outside_recess :
    inRecess .tuesday (sessionStart .tuesday false) = false ∧
    inRecess .wednesday (sessionStart .wednesday false) = false := by decide

/-- The month's last Tuesday session starts at the minute the Rule 7a recess
begins, and every minute of it that evening is within the recess. -/
theorem final_tuesday_session_starts_in_recess :
    sessionStart .tuesday true = hm 17 0 ∧
    ∀ t, sessionStart .tuesday true ≤ t → inRecess .tuesday t = true := by
  refine ⟨rfl, fun t h => ?_⟩
  simp only [sessionStart, inRecess, hm] at *
  exact decide_eq_true h

/-- On the month's last Tuesday the session has not begun at 2:00 p.m. This is
not a conflict: Rule 2a(4)'s appearances "commence promptly at 2:00 p.m. as
provided in Rule 8", and Rule 8a itself moves the month's last Tuesday session
to 5:00 p.m., so appearances that day begin at 5:00 p.m. -/
theorem final_tuesday_appearances_not_at_two :
    hm 14 0 < sessionStart .tuesday true ∧ appearancesStart true = sessionStart .tuesday true := by
  decide

/-- On an ordinary Tuesday the public has three hours, 2:00 to 5:00 p.m.,
before the recess; on the month's last Tuesday it has none. -/
theorem appearance_window :
    hm 17 0 - appearancesStart false = 180 ∧ hm 17 0 - appearancesStart true = 0 := by decide

/-- Rules 1d and 2b(1): the agenda captions are read "beginning not earlier
than 60 minutes before the scheduled commencement time". -/
def readingMayBegin (sessionAt readingAt : Nat) : Bool := sessionAt ≤ readingAt + 60

example : readingMayBegin (sessionStart .wednesday false) (hm 8 0) = true := by decide
example : readingMayBegin (sessionStart .wednesday false) (hm 7 59) = false := by decide

/-- Rule 2a(3): "No more than three presentations, each not to exceed ten
minutes, shall be scheduled for any council meeting." -/
def presentationsOk (lens : List Nat) : Bool := lens.length ≤ 3 && lens.all (· ≤ 10)

/-- The presentations' lengths total at most half an hour, the time from the
session's 1:30 start to 2:00: at most three of ten minutes each. This does not
keep them before 2:00; see the example below. -/
theorem presentations_fit (lens : List Nat) (h : presentationsOk lens = true) :
    lens.sum ≤ hm 14 0 - sessionStart .tuesday false := by
  simp only [presentationsOk, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at h
  obtain ⟨hl, ha⟩ := h
  have : lens.sum ≤ 10 * lens.length := by
    clear hl
    induction lens with
    | nil => simp
    | cons x xs ih =>
      simp only [List.sum_cons, List.length_cons]
      have hx := ha x (by simp)
      have := ih (fun y hy => ha y (by simp [hy]))
      omega
  simp only [hm, sessionStart]; omega

example : presentationsOk [10, 10, 10] = true := by decide
example : presentationsOk [10, 10, 10, 1] = false := by decide

/-- Presentations are third in the order of business, after roll call and the
minutes (Rule 2a). Begun at 1:35, three of ten minutes end at 2:05. -/
example : presentationsOk [10, 10, 10] = true ∧ hm 14 0 < hm 13 35 + [10, 10, 10].sum := by
  decide

/-- Rule 1e: the financial report "at the third city council meeting following
the 15th day of each month", the director of finance and the controller
"limited to a combined time of 30 minutes", and "presented to city council 12
times each year". -/
def reportMinutesOk (financeMinutes controllerMinutes : Nat) : Bool :=
  financeMinutes + controllerMinutes ≤ 30

/-- The day of the month on which the third weekly meeting after the 15th opens
(its Tuesday session), when the first Tuesday after the 15th is `d` days later
(1 to 7). -/
def thirdMeetingAfter15 (d : Nat) : Nat := 15 + d + 14

/-- The report itself is a Wednesday item: Rule 2b(3), "Monthly financial and
operations report (when scheduled)", is in the Wednesday session's order of
business, a day after that meeting opens. Holiday rescheduling and Rule 1e's
one-week postponement are left out. A day past the month's length is in the next
month. -/
def reportDay (d : Nat) : Nat := thirdMeetingAfter15 d + 1

/-- The report falls on the 31st at the earliest and the 37th at the latest: it
is in the same month only in a 31-day month whose next Tuesday is the 16th, so
the "monthly" report usually comes in the following calendar month. One report
per month still gives twelve a year. -/
theorem financial_report_month (d : Nat) (h1 : 1 ≤ d) (h7 : d ≤ 7) :
    31 ≤ reportDay d ∧ reportDay d ≤ 37 ∧ (reportDay d ≤ 31 ↔ d = 1) := by
  simp only [reportDay, thirdMeetingAfter15]; omega

/-- 15 March 2026 is a Sunday (`d = 2`): the report is on 1 April. -/
example : (date 2026 3 15).weekday = 6 ∧ reportDay 2 = 32 ∧
    (date 2026 3 1).plus (reportDay 2 - 1) = date 2026 4 1 := by decide

/-! ## 3. Consent agenda and tag: Rules 3, 4 -/

/-- Rule 3: "No item may be considered as part of the consent agenda unless it
has been publicly posted and submitted to council members at least 72 hours in
advance of the scheduled time for the council meeting." Both the posting and the
submission to members must be 72 hours ahead. -/
def consentEligible (hoursPostedBefore hoursSubmittedBefore : Nat) : Bool :=
  72 ≤ hoursPostedBefore && 72 ≤ hoursSubmittedBefore

/-- Posted 100 hours ahead but given to the members 24 hours ahead: not eligible. -/
example : consentEligible 100 24 = false ∧ consentEligible 72 72 = true := by decide

/-- An agenda item: related items share a number (`num`) and carry letters
a, b, c (`letter`); `related` is false for items the city secretary grouped as
"similar but unrelated". -/
structure AgendaItem where
  num : Nat
  letter : Nat
  related : Bool
  deriving DecidableEq, Repr

/-- Rule 3: a request to remove one of a group of related items "shall be deemed
to constitute a request to remove all of the items that are related"; for
similar but unrelated items it removes only the one. Returns the items left on
the consent agenda. -/
def removeFromConsent (items : List AgendaItem) (req : AgendaItem) : List AgendaItem :=
  if req.related then items.filter (fun i => !(i.related && i.num == req.num))
  else items.filter (· != req)

/-- Removing one related item leaves none of its group on the consent agenda. -/
theorem remove_takes_the_group (items : List AgendaItem) (req : AgendaItem)
    (h : req.related = true) (i : AgendaItem) (hi : i ∈ removeFromConsent items req)
    (hr : i.related = true) : i.num ≠ req.num := by
  simp only [removeFromConsent, h, ite_true, List.mem_filter] at hi
  intro heq
  simp [hr, heq] at hi

/-- Facts for a Rule 4 tag. -/
structure TagFacts where
  /-- a procedural motion (not taggable) -/
  procedural : Bool
  /-- the matter is presented for the first time at this meeting -/
  firstPresentation : Bool
  /-- the member was marked absent for the entire session when it was first considered -/
  absentAtFirst : Bool
  /-- the matter has been finally approved -/
  finallyApproved : Bool
  /-- a week's delay would render the subject matter moot -/
  wouldBeMoot : Bool
  /-- voting on the matter has been completed -/
  votingCompleted : Bool
  /-- a roll call was requested and the first member polled has voted -/
  rollCallBegun : Bool
  /-- for a mayoral appointment: calendar days between written notice (with
  résumé, or a reappointment) and the meeting; `none` for anything else -/
  appointmentNoticeDays : Option Nat
  /-- Rule 19b: the item to consider nominations to a council appointment, or a
  council member's nomination -/
  councilNomination : Bool := false
  deriving DecidableEq, Repr

/-- Rule 4: a member may tag a non-procedural matter presented for the first
time (or, if absent for the whole session when it was, at a later meeting
before final approval) "for a period of one week when such action will not
render the subject matter moot", any time "before voting on the matter has been
completed" or, on a roll call, "before the first member polled has cast a
vote"; an appointment is not taggable if notice was delivered "at least 14
calendar days prior". The 14 days are counted by § 1-2 ("Computation of time"):
the notice day is not counted, the meeting day is. Rule 19b: "Neither the item to
consider nominations to such council appointment or the nomination or nominations
by a council member shall be subject to tag." -/
def tagAvailable (f : TagFacts) : Bool :=
  !f.procedural && !f.wouldBeMoot && !f.votingCompleted && !f.rollCallBegun &&
  (f.firstPresentation || (f.absentAtFirst && !f.finallyApproved)) &&
  (match f.appointmentNoticeDays with
   | some d => d < 14
   | none => true) &&
  !f.councilNomination

/-- A tagged appointment noticed 14 days ahead cannot be tagged; 13 days can. -/
example : tagAvailable ⟨false, true, false, false, false, false, false, some 14, false⟩ = false := by decide
example : tagAvailable ⟨false, true, false, false, false, false, false, some 13, false⟩ = true := by decide

/-- A nominations item presented for the first time cannot be tagged. -/
example : tagAvailable ⟨false, true, false, false, false, false, false, none, true⟩ = false := by
  decide

/-- The absent member's later tag is lost once the matter is finally approved. -/
example : tagAvailable ⟨false, false, true, true, false, false, false, none, false⟩ = false := by decide

/-! ## 4. Attendance and conduct: Rules 5, 6 -/

/-- Rule 5: "The council may impose a fine of not more than $10.00 upon any
member failing to attend a meeting without just cause." `justCause` is a
judgment, given as a Bool. -/
def attendanceFineOk (justCause : Bool) (fine : Cents) : Bool :=
  !justCause && fine ≤ dollars 10

/-- Rule 6 II: the deadlines of the disciplinary procedure, in business days
unless named. -/
structure Rule6Deadlines where
  /-- B(1) city attorney forwards the complaint: "Not later than five business days" -/
  forward : Nat := 5
  /-- B(3) agreeing on the third panel member: "within five business days" -/
  agreeOnMember : Nat := 5
  /-- B(3) returning the strike list: "five business days from the date of the receipt" -/
  returnList : Nat := 5
  /-- B(3)a "Strike not more than three names" -/
  maxStrikes : Nat := 3
  /-- C(1) initial review "within five business days of its formation" -/
  initialReview : Nat := 5
  /-- C(2) ethics commission report "within 30 days" (calendar days) -/
  ethicsReportDays : Nat := 30
  /-- C(6) council meeting "not earlier than 20 business days following" the panel's action -/
  councilAfterPanel : Nat := 20
  /-- C(6) response "not later than seven business days prior to" the meeting -/
  responseBefore : Nat := 7
  /-- C(6) "a one-time extension of two weeks" -/
  extensionWeeks : Nat := 2
  /-- III acknowledgment "within ten business days of adoption" -/
  acknowledgment : Nat := 10
  deriving Repr

def rule6 : Rule6Deadlines := {}

/-- Rule 6 II.C(6): the council meeting is posted no earlier than 20 business
days after the panel's action. -/
def councilDateOk (panelDay meetingDay : Nat) : Bool := panelDay + rule6.councilAfterPanel ≤ meetingDay

/-- Rule 6 II.C(6): a response is timely if filed no later than seven business
days before the meeting. -/
def responseTimely (meetingDay filedDay : Nat) : Bool := filedDay + rule6.responseBefore ≤ meetingDay

/-- The respondent always has at least 13 business days after the panel acts
to file a response. -/
theorem response_window (panelDay meetingDay : Nat) (h : councilDateOk panelDay meetingDay = true) :
    responseTimely meetingDay (panelDay + 13) = true := by
  have h20 : rule6.councilAfterPanel = 20 := rfl
  have h7 : rule6.responseBefore = 7 := rfl
  simp only [councilDateOk, responseTimely, h20, h7, decide_eq_true_eq] at *; omega

/-- Rule 6 II.B(3): names approved on both strike lists. Each side strikes at
most three, so at least `listSize - 6` names remain approved by both. -/
def approvedAtLeast (listSize strikesA strikesB : Nat) : Nat := listSize - strikesA - strikesB

/-- The list is "council members not a party to the complaint": with one
complainant and one respondent, 16 less the two, 14; at least 12 even if the
mayor pro tem and vice mayor pro tem, already on the panel, are left off. With at
most three strikes a side, names approved on both lists remain. The hypothesis
`12 ≤ n` fails when the complaint has several parties ("complainant(s)",
"respondent(s)", Rule 6 II.A), and then B(4)'s "fail to identify" can happen. -/
theorem strike_lists_leave_a_name (n a b : Nat) (hn : 12 ≤ n) (ha : a ≤ rule6.maxStrikes)
    (hb : b ≤ rule6.maxStrikes) : 6 ≤ approvedAtLeast n a b := by
  have h3 : rule6.maxStrikes = 3 := rfl
  simp only [approvedAtLeast, h3] at *; omega

/-- Rule 6 II.B(4): "If the complainant and respondent fail to identify a mutually
agreed upon council member from the names submitted in order of preference, or if
any mutually agreed upon council members identified on their respective lists is
unable or unwilling to serve on the review panel", the mayor pro tem selects "by
an impartial means of chance". Either is enough. -/
def chosenByChance (mutualNameIdentified someMutualUnableOrUnwilling : Bool) : Bool :=
  !mutualNameIdentified || someMutualUnableOrUnwilling

/-- Names are approved on both lists, but the one invited declines: chance. -/
example : chosenByChance true true = true ∧ chosenByChance true false = false := by decide

/-- Rule 6 II.D(3), E(1): "A vote of not less than two-thirds majority of council
members shall be required", where by II.D "council members" excludes the mayor
and means "only those individuals who have been elected to and are currently
serving". `serving`: the district and at-large seats filled, 16 with none
vacant. -/
def rule6VoteCarries (serving yes : Nat) : Bool := twoThirds serving ≤ yes

/-- With one seat vacant, ten votes carry; with none vacant they do not. -/
example : rule6VoteCarries 15 10 = true ∧ rule6VoteCarries 16 10 = false := by decide

/-- Charter Art. VII, § 6: impeachment and removal "by a vote of a two-thirds
majority of the members elected". `mayorCounted`: whether the mayor is one of
the members elected (Art. V, § 1 makes the council the mayor and the members). -/
def charterRemovalCarries (mayorCounted : Bool) (yes : Nat) : Bool :=
  twoThirds (if mayorCounted then councilWithMayor else councilMembers) ≤ yes

/-- With no seat vacant, Rule 6 removes a member with 11 votes; the Charter needs
12 if the mayor is a member elected. With 11 votes the two disagree. -/
theorem impeachment_votes_differ :
    twoThirds councilMembers = 11 ∧ twoThirds councilWithMayor = 12 ∧
    rule6VoteCarries councilMembers 11 = true ∧ charterRemovalCarries true 11 = false ∧
    charterRemovalCarries false 11 = true := by decide

/-- Rule 6 II.E(1): the discipline, "in the following progressive order of
seriousness". -/
inductive Discipline where
  | verbalReprimand | writtenReprimand | censure | impeachment
  deriving DecidableEq, Repr

def Discipline.rank : Discipline → Nat
  | .verbalReprimand => 0 | .writtenReprimand => 1 | .censure => 2 | .impeachment => 3

/-- Rule 6 II.C(3): the three-member review panel decides "by majority vote". -/
def panelFinds (yes : Nat) : Bool := majorityOf 3 ≤ yes

example : panelFinds 2 = true ∧ panelFinds 1 = false := by decide

/-! ## 5. Public speakers and debate: Rules 8, 10 -/

/-- Rule 8a's three priorities. -/
inductive SpeakerClass where
  /-- 1. not heard at any of the four previous meetings, on an identifiable agenda item -/
  | newOnAgenda
  /-- 2. not heard at any of the four previous meetings, not on an agenda item -/
  | newOffAgenda
  /-- 3. heard at one of the four previous meetings -/
  | repeatSpeaker
  deriving DecidableEq, Repr

/-- A request to speak. `minutes` is the 1, 2 or 3 minutes a new speaker states. -/
structure Speaker where
  cls : SpeakerClass
  minutes : Nat
  received : Nat
  deriving DecidableEq, Repr

/-- Rule 8a: new speakers are limited "to one, two or three minutes as
specified in the request"; repeat speakers "for no more than one minute". -/
def Speaker.asked (s : Speaker) : Nat :=
  match s.cls with
  | .repeatSpeaker => 1
  | _ => min 3 (max 1 s.minutes)

/-- The total of the times requested. -/
def totalAsked (ss : List Speaker) : Nat := (ss.map Speaker.asked).sum

/-- Rule 8b: "if the total of the times requested by speakers at any council
meeting is greater than 150 minutes, ... each speaker's time shall be one minute." -/
def allotted (ss : List Speaker) (s : Speaker) : Nat :=
  if 150 < totalAsked ss then 1 else s.asked

/-- Minutes of speaking at the session. -/
def speakingTime (ss : List Speaker) : Nat := (ss.map (allotted ss)).sum

private theorem sum_map_const_one {α} (l : List α) : (l.map (fun _ => 1)).sum = l.length := by
  induction l with
  | nil => rfl
  | cons _ _ ih => simp [ih]; omega

/-- Either Rule 8b is not triggered and speaking time is at most 150 minutes,
within the three hours before the 5 p.m. recess, or it is and every speaker
gets one minute. -/
theorem speaking_time_bound (ss : List Speaker) :
    speakingTime ss ≤ 150 ∨ speakingTime ss = ss.length := by
  by_cases h : 150 < totalAsked ss
  · right
    have : ss.map (allotted ss) = ss.map (fun _ => 1) := by
      apply List.map_congr_left; intro s _; simp [allotted, h]
    simp only [speakingTime, this, sum_map_const_one]
  · left
    have : ss.map (allotted ss) = ss.map Speaker.asked := by
      apply List.map_congr_left; intro s _; simp [allotted, h]
    simp only [speakingTime, this]
    simp only [totalAsked] at h; omega

/-- Fifty new speakers asking three minutes each speak for 150 minutes; a
fifty-first cuts the session to 51 minutes. -/
theorem rule8b_cliff :
    let s : Speaker := ⟨.newOnAgenda, 3, 0⟩
    speakingTime (List.replicate 50 s) = 150 ∧ speakingTime (List.replicate 51 s) = 51 := by
  decide

/-- Rule 8a's order of hearing: priority class, then (for new speakers) one-,
two-, then three-minute requests, then order of receipt. -/
def Speaker.key (s : Speaker) : Nat × Nat × Nat :=
  match s.cls with
  | .newOnAgenda => (0, s.asked, s.received)
  | .newOffAgenda => (1, s.asked, s.received)
  | .repeatSpeaker => (2, 0, s.received)

/-- `a` is heard before `b`. -/
def heardBefore (a b : Speaker) : Bool :=
  let (x1, x2, x3) := a.key
  let (y1, y2, y3) := b.key
  x1 < y1 || (x1 == y1 && (x2 < y2 || (x2 == y2 && x3 < y3)))

/-- A one-minute speaker on an agenda item who asked late is still heard before
a three-minute speaker who asked first. -/
example : heardBefore ⟨.newOnAgenda, 1, 9⟩ ⟨.newOnAgenda, 3, 1⟩ = true := by decide

/-- Rule 8a: questioning after a presentation is suspended when "not completed
within five minutes"; under Rule 8b, council members' question time is "a
cumulative total of one minute for each speaker". -/
def questionLimit (rule8b : Bool) : Nat := if rule8b then 1 else 5

/-- Rule 10: each council member's turn, in each round, is at most five
minutes, "including time used by the speaker to answer"; but "A person answering
a question shall be permitted to complete the answer, despite the expiration of
the five-minute limit." `answerPastFive`: the minutes after the five ran out that
went to completing an answer. A second round opens to a member "only after all
other council members desiring to be heard on the matter have exercised their
initial opportunity". -/
def debateTurnOk (minutes answerPastFive : Nat) : Bool := minutes ≤ 5 + answerPastFive

/-- A question at 4:30 answered until 6:00 is within the rule; six minutes of
anything else is not. -/
example : debateTurnOk 6 1 = true ∧ debateTurnOk 6 0 = false := by decide

def secondRoundOpen (wantFirst hadFirst : List Nat) : Bool := wantFirst.all (hadFirst.contains ·)

/-- A member's time over `k` rounds is at most `5 * k` minutes plus the time
spent completing answers after a limit ran out. Each turn is (minutes, minutes of
answer past five). -/
theorem debate_bound (turns : List (Nat × Nat))
    (h : (turns.all fun t => debateTurnOk t.1 t.2) = true) :
    (turns.map (·.1)).sum ≤ 5 * turns.length + (turns.map (·.2)).sum := by
  induction turns with
  | nil => simp
  | cons x xs ih =>
    simp only [List.all_cons, Bool.and_eq_true, debateTurnOk, decide_eq_true_eq] at h
    simp only [List.map_cons, List.sum_cons, List.length_cons]
    have := ih h.2; omega

/-! ## 6. Readings, appeals, votes: Rules 9, 11–14, 16–20 -/

/-- Rule 9: council may, "by suspension of the rules, elect to hear from or
question an individual who is not seated at the council table"; suspension is
not necessary "for inquiries from city council to city officials who are present
at the council table". Only a person away from the table needs a suspension; the
officials' exception restates that for those at the table. -/
def needsSuspension (atCouncilTable _cityOfficial : Bool) : Bool := !atCouncilTable

/-- How an ordinance comes to council. -/
inductive OrdinanceRoute where
  | consent
  /-- a public emergency, with `writtenRequest` from the mayor -/
  | emergency (writtenRequest : Bool)
  | regular
  deriving DecidableEq, Repr

/-- Rule 11: ordinances other than on the consent agenda pass "by reading the
same at two regular meetings"; a public emergency may pass "on the date of
their introduction when so requested by the mayor in writing, by one reading".
The consent agenda's one vote is Rule 3's. Charter Art. VII, § 7 likewise bars
final passage on the day of introduction except an emergency requested in
writing. -/
def readingsRequired : OrdinanceRoute → Nat
  | .consent => 1
  | .emergency true => 1
  | .emergency false => 2
  | .regular => 2

/-- An emergency without the mayor's written request needs two readings. -/
example : readingsRequired (.emergency false) = 2 := rfl

/-- Rule 12: an appeal to council is on the record, which requires a court
reporter. The party must request one "not less than 24 hours prior to such
evidentiary hearing" and submit the certified record "within 60 days of the
decision"; otherwise the appeal is "untimely" and waived. -/
def appealTimely (hoursRequestedBefore daysToRecord : Nat) : Bool :=
  24 ≤ hoursRequestedBefore && daysToRecord ≤ 60

example : appealTimely 24 60 = true ∧ appealTimely 23 1 = false ∧ appealTimely 48 61 = false := by
  decide

/-- A council member's vote. Rule 13: "A council member may not abstain or pass
on any vote." -/
inductive Vote where
  | aye | nay | silent
  deriving DecidableEq, Repr

/-- Rule 16: "silence during a voice vote shall be recorded as an 'aye' or
'yes' vote." -/
def Vote.recorded : Vote → Bool
  | .nay => false
  | _ => true

/-- Rule 16: confirmations and approvals "by a majority vote of the members
present". -/
def confirmed (votes : List Vote) : Bool :=
  majorityOf votes.length ≤ (votes.filter Vote.recorded).length

/-- Nine members present, four saying "nay" and five silent: confirmed. -/
example : confirmed (List.replicate 4 .nay ++ List.replicate 5 .silent) = true := by decide

/-- Rule 14: a ruling of the presiding officer stands unless "the majority of"
the city council overrides it on appeal. **A choice:** a majority of the
seventeen members, not of those present. -/
def rulingOverridden (yes : Nat) : Bool := majorityOf councilWithMayor ≤ yes

/-- Rule 17: "All oral motions must be seconded"; "Written motions shall
require no second." -/
def motionMayBePut (written seconded : Bool) : Bool := written || seconded

/-- Rule 18: a question once determined is not considered again "until 90 days
thereafter, and then only by motion to reconsider made by a member who voted
with the prevailing side". **A choice:** the 90th day is the first allowed. -/
def mayReconsider (daysSince : Nat) (moverPrevailing : Bool) : Bool :=
  90 ≤ daysSince && moverPrevailing

/-- Rule 19a, c: nominations are on the agenda "not less than seven days"
after the motion, and the vote "seven days after nominations", unless the rule
is suspended and the matter properly posted. Rule 19b: a nomination without a
résumé "shall be void". -/
def appointmentVoteOk (daysAfterMotion daysAfterNominations : Nat)
    (suspendedAndPosted resume : Bool) : Bool :=
  7 ≤ daysAfterMotion && resume && (7 ≤ daysAfterNominations || suspendedAndPosted)

/-- Rule 19c: a nominee wins outright with "a majority of the votes cast". -/
def wins (votes total : Nat) : Bool := total < 2 * votes

/-- The largest count, and the largest after removing one copy of it. -/
def best (cs : List Nat) : Nat := cs.foldl max 0
def secondBest (cs : List Nat) : Nat := best (cs.erase (best cs))

/-- Rule 19c's runoff is "between those two candidates having the greatest
number of votes": determined when no more than two candidates have at least the
second-best count. -/
def runoffPairDetermined (cs : List Nat) : Bool :=
  (cs.filter (secondBest cs ≤ ·)).length ≤ 2

/-- Votes of 5, 4 and 4: 13 cast, no majority, and three candidates have at
least the second-best count, so the runoff pair is not determined. -/
theorem runoff_pair_undetermined :
    (([5, 4, 4] : List Nat).all fun v => !wins v 13) = true ∧
    runoffPairDetermined [5, 4, 4] = false ∧ runoffPairDetermined [5, 4, 3] = true := by
  decide

/-- Rule 19c: in a runoff, "In the event of a tie, the council shall vote
again. If the result is again a tie, then the election shall be decided by the
drawing of lots." -/
inductive RunoffResult where
  | winner (first : Bool)
  | lots
  deriving DecidableEq, Repr

def runoff (a1 b1 a2 b2 : Nat) : RunoffResult :=
  if a1 ≠ b1 then .winner (b1 < a1)
  else if a2 ≠ b2 then .winner (b2 < a2)
  else .lots

example : runoff 8 8 8 8 = .lots := by decide

/-- Rule 20: rules "may be suspended by a vote of at least 2/3 of the members
of council", except rules embodying Charter provisions. The two readings of
"members of council": seventeen (with the mayor) or sixteen. -/
def suspensionCarries (mayorCounted : Bool) (yes : Nat) (embodiesCharter : Bool) : Bool :=
  !embodiesCharter && twoThirds (if mayorCounted then councilWithMayor else councilMembers) ≤ yes

example : suspensionCarries true 11 false = false ∧ suspensionCarries false 11 false = true := by
  decide

/-! ## 7. Decorum and member agenda items: Rules 22–24 -/

/-- Rule 22f: "Violation of this rule shall not be a municipal offense"; a
person who continues after being advised of noncompliance "shall be ejected". -/
def ejected (advised continues : Bool) : Bool := advised && continues

/-- Rule 22b: one person at the podium, unless an interpreter or other
assistance is needed, or during a council member's presentation. -/
def podiumOk (people : Nat) (assistance memberPresentation : Bool) : Bool :=
  people ≤ 1 || assistance || memberPresentation

/-- Rule 23b(2): a request signed by "three or more council members (but no
more than eight)". -/
def signersOk (n : Nat) : Bool := 3 ≤ n && n ≤ 8

/-- With no seat vacant, eight signatures are short of a quorum however the
council is counted. Heavy vacancy changes that: with eight members left, all
eight are the quorum. -/
theorem rule23_signers_below_quorum (n : Nat) (h : signersOk n = true) :
    n < majorityOf councilWithMayor ∧ n < majorityOf councilMembers := by
  simp only [signersOk, Bool.and_eq_true, decide_eq_true_eq] at h
  simp only [majorityOf, councilWithMayor, councilMembers]; omega

example : signersOk 8 = true ∧ quorum councilWithMayor 8 = 8 := by decide

/-- Rule 23c, d, g: the legal department answers "within seven days of receipt"
(unless the item needs more time); a lawful item is placed "within the next two
regular council meetings"; departments answer questions "at least 48 hours
prior to council consideration". -/
structure Rule23Timing where
  legalDays : Nat
  complex : Bool
  meetingsUntilPlaced : Nat
  answerHoursBefore : Nat
  deriving Repr

def rule23Ok (t : Rule23Timing) : Bool :=
  (t.legalDays ≤ 7 || t.complex) && t.meetingsUntilPlaced ≤ 2 && 48 ≤ t.answerHoursBefore

/-- Rule 24a: an item goes to the committee "at least 14 days before the next
scheduled meeting"; legal review "within seven days", or an update "within 14
days" when more time is needed; c(2) a special meeting "no later than 14 days
after the legal department completes its review". -/
def rule24SubmissionOk (daysBeforeCommittee : Nat) : Bool := 14 ≤ daysBeforeCommittee

def rule24LegalOk (complex : Bool) (days : Nat) : Bool := if complex then days ≤ 14 else days ≤ 7

def rule24SpecialMeetingOk (daysAfterLegal : Nat) : Bool := daysAfterLegal ≤ 14

/-- Rule 24e(2): committee action "requires an affirmative record vote of the
majority of the members present". -/
def committeeActs (yes present : Nat) : Bool := majorityOf present ≤ yes

/-! ### Questions for case law -/

namespace CaseLaw

def lastTuesdayRecess : OpenQuestion where
  sections := [(.PE, "42.01")]
  question := "Houston Code § 2-2, Rules 1a, 7a and 8a: the month's last Tuesday session \
    is set for 5:00 p.m., the hour at which Rule 7a puts regular meetings in recess until \
    9:00 a.m. Wednesday. Does the specific 5:00 p.m. session displace Rule 7a's recess?"
  assumed := "Yes; the file states the conflict (`final_tuesday_session_starts_in_recess`) \
    and models appearances at 5:00 p.m. on that day (`appearancesStart`)."

def twoThirdsOfWhom : OpenQuestion where
  sections := [(.PE, "42.01")]
  question := "Houston Code § 2-2, Rules 6 and 20, and Charter Art. VII, § 6: is \
    two-thirds of the council counted on sixteen members or on seventeen with the mayor, \
    and does Rule 6's eleven votes suffice for impeachment and removal?"
  assumed := "Rule 6 as written (council members currently serving, without the \
    mayor: sixteen and eleven votes with no seat vacant); both counts are modelled \
    (`charterRemovalCarries`, `suspensionCarries`)."

def runoffPair : OpenQuestion where
  sections := [(.PE, "42.01")]
  question := "Houston Code § 2-2, Rule 19c: when the second-highest count is shared, \
    which candidates are 'those two candidates having the greatest number of votes'?"
  assumed := "Not decided; the file only detects the case (`runoffPairDetermined`)."

theorem lastTuesdayRecess_settled : Settled lastTuesdayRecess := sorry
theorem twoThirdsOfWhom_settled : Settled twoThirdsOfWhom := sorry
theorem runoffPair_settled : Settled runoffPair := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch02CouncilRules
