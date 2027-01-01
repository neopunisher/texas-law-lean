import TxLaw.Rules.Core

/-!
# Civil Practice and Remedies Code §§ 27.003–27.005, 27.008, 27.009: the TCPA motion to dismiss

The Texas Citizens Participation Act (ch. 27) motion to dismiss: when it is
due, when it must be heard, when the court must rule, what happens if it does
not, how the court decides, and who pays. Written from the official text as
downloaded (current through 2025), in three passes:

1. **Types** – the dates of the motion's life, the showings the court weighs,
   and the facts § 27.009 asks about.
2. **The text, clause by clause** – § 27.003(b)–(e), § 27.004(a)–(c),
   § 27.005(a)–(d), § 27.008(a), § 27.009(a)–(c).
3. **Statements and proofs** – the latest possible ruling date, the order of
   the deadlines, the dismissal outcome table, the fee table.

Days are whole days counted from a common day 0. "Not later than the 60th day
after" day `s` is `≤ s311014b t (s + 60)`: Gov't Code § 311.014(b), which CPRC
§ 1.002 applies to this chapter, carries a last day that is a Saturday, Sunday
or legal holiday to the next day that is none of those. The calendar is
`Timeline.day0` and `Timeline.holidays`; with no `day0` no day is moved. "Not
later than 21 days before" day `h` is `+ 21 ≤ h`.

Points the words leave open are stated, not settled quietly, each with a
witness and a `CaseLaw` entry at the end:
* § 27.004 bounds when the hearing may "**occur**", and § 27.005(a) counts from
  when it "**concludes**". If "occur" bounds only the start, a timely hearing
  can put the ruling deadline arbitrarily late (`start_reading_leaves_ruling_unbounded`).
* § 27.003(c) suspends discovery "until the court has ruled"; if the motion is
  denied by operation of law, the court never rules (`literal_stay_never_ends`).
* § 27.004 says "in no event" after 90 or 120 days; whether § 311.014(b) still
  carries such a last day past a weekend or holiday (`s004ab`, `s004c`).
* § 27.003(d) and (e) count back from the hearing; whether § 311.014(b) moves a
  last day that falls on a weekend or holiday (`s003d`, `s003e`; not moved here).

One point first left open has since been answered by the Supreme Court of
Texas (`CaseLaw.lateRuling_ruling`): a ruling made after the § 27.005(a)
deadline is not void and displaces the denial by operation of law under
§ 27.008(a); a late grant is error, but harmless if made within the 20 days in
which the movant could have appealed the denial (`disposition`,
`lateGrantHarmless`, `late_ruling_displaces_denial`).

§ 27.009(a) opens "Except as provided by Subsection (c)". A court of appeals
has held that this removes only the fee award for a dismissed compulsory
counterclaim: court costs stay mandatory and sanctions discretionary
(`CaseLaw.counterclaimException_ruling`, `compulsory_counterclaim_table`).

Two points that look open are settled by the printed text and are recorded as
such, not as questions: § 27.004(a)'s "must be set" limits the hearing date
(see `s004a`), and § 27.005(d) reaches only a party who may move under
§ 27.003(a) (see `s003a`, `d_alone_adds_only_non_movants`).

Not modelled: what counts as free speech, petition, association or a
§ 27.010(b) act (ch. 27 definitions in § 27.001), taken as the caller's
findings; whether § 27.010(a) exempts the action (taken as a fact); the
evidence the court may consider (§ 27.006(a)); what "good cause", "docket
conditions", "frivolous", "reasonable" fees, and "clear and specific evidence"
mean; which days are a "legal holiday" (the case supplies them); the amount of
fees or sanctions; § 27.007 findings; the effect of the
ruling under § 27.0075; appellate procedure beyond § 27.008(a); what becomes of a motion filed
after the § 27.003(b) deadline (`s003b` is computed, but the text attaches no
consequence to failing it, so nothing here uses it). This is a reading aid,
not legal advice.
-/

namespace TxLaw.Rules.CP.TcpaMotionTimeline

open TxLaw.Rules

/-! ## 1. Types -/

/-- Grounds § 27.004 recognises for a hearing after the 60th day. -/
structure Excuse where
  /-- § 27.004(a), (b): "the docket conditions of the court require a later
  hearing" (of which (b) lets the court take judicial notice). -/
  docket : Bool := false
  /-- § 27.004(a): "upon a showing of good cause". -/
  goodCause : Bool := false
  /-- § 27.004(a): "by agreement of the parties". -/
  agreement : Bool := false
  /-- § 27.004(c): "the court allows discovery under Section 27.006(b)". -/
  discovery : Bool := false
  deriving DecidableEq, Repr

/-- The dates in one motion's life, as whole days from a common day 0. -/
structure Timeline where
  /-- § 27.003(b): "the date of service of the legal action". -/
  actionServed : Nat := 0
  /-- § 27.003(b): days by which the parties' agreement or the court, "on a
  showing of good cause", extends the time to file. 0 if none. -/
  motionExtension : Nat := 0
  /-- § 27.003(b): the day the motion is filed. -/
  motionFiled : Nat := 0
  /-- § 27.004(a)–(c): "the date of service of the motion". The text does not
  tie it to the filing date. -/
  motionServed : Nat := 0
  /-- § 27.004: grounds for a later hearing. -/
  excuse : Excuse := {}
  /-- § 27.003(d), (e), § 27.004: "the date of the hearing". -/
  hearingStarts : Nat := 0
  /-- § 27.005(a): "the date the hearing on the motion concludes".
  `hearingTimely` requires `hearingStarts ≤ hearingConcludes`. -/
  hearingConcludes : Nat := 0
  /-- § 27.003(d): the day the movant gives written notice of the hearing. -/
  noticeGiven : Nat := 0
  /-- § 27.003(d): "21 days", unless "otherwise provided by agreement of the
  parties or an order of the court". -/
  noticeLead : Nat := 21
  /-- § 27.003(e): the day the response is filed; `none` if there is none
  ("the response, if any"). -/
  response : Option Nat := none
  /-- § 27.003(e): "seven days", unless otherwise agreed or ordered. -/
  responseLead : Nat := 7
  /-- § 27.005(a), § 27.008(a): the day the court rules; `none` if it never does. -/
  ruling : Option Nat := none
  /-- Gov't Code § 311.014(b): the calendar date of day 0, which says which days
  are a "Saturday" or "Sunday". `none`: no calendar is given, and every last day
  is the day the count reaches. -/
  day0 : Option Day := none
  /-- § 311.014(b): the dates that are a "legal holiday", as the case supplies
  them. Read only when `day0` is given. -/
  holidays : List Day := []
  deriving DecidableEq, Repr

/-- What the court weighs under § 27.003(a), § 27.005(b)–(d) and § 27.010.
The protected-activity fields serve both § 27.003(a) (who "may file") and
§ 27.005(b) (what the movant "demonstrates"); they are taken as the court's
findings, so one field serves both. -/
structure Showing where
  /-- § 27.003(a): the movant is "a government entity, agency, or an official
  or employee acting in an official capacity", which "a party under this
  section does not include". -/
  governmentMovant : Bool := false
  /-- § 27.010(a): "This chapter does not apply", and neither § 27.010(b) nor
  (c) brings the action back in. Taken as a fact. -/
  exempt : Bool := false
  /-- § 27.003(a), § 27.005(b)(1)(A): the action is based on or in response to
  the party's exercise of "the right of free speech". -/
  freeSpeech : Bool := false
  /-- § 27.003(a), § 27.005(b)(1)(B): "the right to petition". -/
  petition : Bool := false
  /-- § 27.003(a), § 27.005(b)(1)(C): "the right of association". -/
  association : Bool := false
  /-- § 27.003(a) ("any act of that party in furtherance of the party's
  communication or conduct described by Section 27.010(b)"), § 27.005(b)(2)
  ("the act of a party described by Section 27.010(b)"). One finding for both. -/
  act27010b : Bool := false
  /-- § 27.005(c): the nonmovant "establishes by clear and specific evidence a
  prima facie case for each essential element of the claim". -/
  primaFacie : Bool := false
  /-- § 27.005(d): the movant "establishes an affirmative defense or other
  grounds on which the moving party is entitled to judgment as a matter of law". -/
  defenseAsMatterOfLaw : Bool := false
  deriving DecidableEq, Repr

/-- How the motion ends. -/
inductive Disposition where
  | dismissed | denied | deniedByOperationOfLaw
  deriving DecidableEq, Repr

/-- What § 27.009 lets or makes a court award. -/
inductive Award where
  | mandatory | discretionary | unavailable
  deriving DecidableEq, Repr

/-- What § 27.009 asks about. -/
structure FeeFacts where
  /-- § 27.009(c): the action dismissed is "a compulsory counterclaim". -/
  compulsoryCounterclaim : Bool := false
  /-- § 27.009(c): "the counterclaim is frivolous or solely intended for delay". -/
  counterclaimFrivolous : Bool := false
  /-- § 27.009(b): "a motion to dismiss ... is frivolous or solely intended to delay". -/
  motionFrivolous : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- Gov't Code § 311.014(b), applied by CPRC § 1.002: "If the last day of any
period is a Saturday, Sunday, or legal holiday, the period is extended to
include the next day that is not a Saturday, Sunday, or legal holiday." `d` is
the last day the count reaches; the result is the last day of the period. -/
def s311014b (t : Timeline) (d : Nat) : Nat :=
  match t.day0 with
  | none => d
  | some z =>
    daysBetween z ((z.plus d).rollPast fun x => isWeekend x || t.holidays.contains x)

-- Day 0 is Tuesday 6 January 2026. Day 60 is Saturday 7 March, carried to Monday
-- the 9th (day 62), or to the 10th if the 9th is a holiday. Day 59 is a Friday.
#guard s311014b { day0 := some (date 2026 1 6) } 60 = 62
#guard s311014b { day0 := some (date 2026 1 6), holidays := [date 2026 3 9] } 60 = 63
#guard s311014b { day0 := some (date 2026 1 6) } 59 = 59
#guard s311014b {} 60 = 60

/-- § 27.003(b): the last day to file, "not later than the 60th day after the
date of service of the legal action", plus any extension, carried past a weekend
or holiday (§ 311.014(b)). -/
def s003bDeadline (t : Timeline) : Nat :=
  s311014b t (t.actionServed + 60 + t.motionExtension)

/-- § 27.003(b): the motion is filed in time. -/
def s003b (t : Timeline) : Bool := t.motionFiled ≤ s003bDeadline t

/-- § 27.003(d): notice of the hearing "not later than 21 days before the date
of the hearing" (or the agreed or ordered lead).
**A choice:** § 311.014(b) is not applied to this day counted back from the
hearing, so a last notice day on a weekend or holiday stays where it falls. -/
def s003d (t : Timeline) : Bool := t.noticeGiven + t.noticeLead ≤ t.hearingStarts

/-- § 27.003(e): the response, "if any", "not later than seven days before the
date of the hearing" (or the agreed or ordered lead). The same choice on
§ 311.014(b) as `s003d`. -/
def s003e (t : Timeline) : Bool :=
  match t.response with
  | none => true
  | some r => r + t.responseLead ≤ t.hearingStarts

/-- § 27.004(a): an excuse for a hearing after the 60th day — docket
conditions, good cause, or agreement. -/
def excused (e : Excuse) : Bool := e.docket || e.goodCause || e.agreement

/-- § 27.004(a): "must be set not later than the 60th day after the date of
service of the motion unless" excused; (c) also lets the court "extend the
hearing date" to allow discovery. "Set" limits the hearing date, not the day
the setting is made: (a)'s own excuse speaks of docket conditions that
"require a later hearing", and (b) applies when "the court cannot hold a
hearing in the time required by Subsection (a)". Both treat the 60-day limit
as a limit on when the hearing is held. A 60th day on a weekend or holiday is
carried forward (§ 311.014(b)). -/
def s004a (t : Timeline) : Bool :=
  excused t.excuse || t.excuse.discovery ||
    t.hearingStarts ≤ s311014b t (t.motionServed + 60)

/-- § 27.004(a), (b): "in no event shall the hearing occur more than 90 days
after service of the motion ..., except as provided by Subsection (c)".
**A choice:** the whole hearing must "occur" in time, so the limit is on the
day it concludes (`start_reading_leaves_ruling_unbounded`).
**A choice:** § 311.014(b) reaches this limit too; "in no event" is not read as
the code "expressly" providing otherwise (§ 1.002). -/
def s004ab (t : Timeline) : Bool :=
  t.excuse.discovery || t.hearingConcludes ≤ s311014b t (t.motionServed + 90)

/-- § 27.004(c): with discovery, "in no event shall the hearing occur more than
120 days after the service of the motion". Same reading of "occur", and the
same choice on § 311.014(b). -/
def s004c (t : Timeline) : Bool := t.hearingConcludes ≤ s311014b t (t.motionServed + 120)

/-- § 27.004 as a whole, for a hearing that concludes no earlier than it
starts (the text assumes this; the structure does not enforce it). -/
def hearingTimely (t : Timeline) : Bool :=
  t.hearingStarts ≤ t.hearingConcludes && s004a t && s004ab t && s004c t

/-- The other reading of "occur": only the hearing's first day is limited. -/
def hearingTimelyByStart (t : Timeline) : Bool :=
  t.hearingStarts ≤ t.hearingConcludes && s004a t &&
    (t.excuse.discovery || t.hearingStarts ≤ s311014b t (t.motionServed + 90)) &&
    t.hearingStarts ≤ s311014b t (t.motionServed + 120)

/-- § 27.003(d) restated as a day: the last day notice can be given, `noticeLead`
days before the hearing. -/
def noticeLastDay (t : Timeline) : Nat := t.hearingStarts - t.noticeLead

/-- § 27.003(e) restated as a day: the last day a response can be filed. -/
def responseLastDay (t : Timeline) : Nat := t.hearingStarts - t.responseLead

/-- § 27.005(a): rule "not later than the 30th day following the date the
hearing on the motion concludes". A 30th day on a weekend or holiday is carried
to the next day that is neither (§ 311.014(b)). -/
def s005aDeadline (t : Timeline) : Nat := s311014b t (t.hearingConcludes + 30)

/-- § 27.005(a): the court rules in time. -/
def s005a (t : Timeline) : Bool :=
  match t.ruling with
  | none => false
  | some r => r ≤ s005aDeadline t

/-- § 27.005(b)(1)(A)–(C) and (b)(2): the movant's showing. -/
def s005b (s : Showing) : Bool := s.freeSpeech || s.petition || s.association || s.act27010b

/-- § 27.003(a): "If a legal action is based on or is in response to" the
party's free speech, petition or association, or "arises from any act of that
party in furtherance of" § 27.010(b) conduct, "that party may file a motion to
dismiss"; "A party under this section does not include a government entity,
agency, or an official or employee acting in an official capacity." -/
def s003a (s : Showing) : Bool :=
  (s.freeSpeech || s.petition || s.association || s.act27010b) && !s.governmentMovant

/-- § 27.010(a): "This chapter does not apply to" the listed actions (the
exemption is taken as a fact, after § 27.010(b), (c)). -/
def s010a (s : Showing) : Bool := !s.exempt

/-- § 27.005(c): "may not dismiss" if the nonmovant makes its prima facie case. -/
def s005c (s : Showing) : Bool := s.primaFacie

/-- § 27.005(d): "Notwithstanding ... (c), the court shall dismiss" on an
affirmative defense or judgment as a matter of law. -/
def s005d (s : Showing) : Bool := s.defenseAsMatterOfLaw

/-- § 27.005(b)–(d) together, for a motion "under Section 27.003" by a party
who may move under § 27.003(a), in an action § 27.010(a) does not exempt.
(d)'s "Notwithstanding the provisions of Subsection (c)" displaces (c) only,
and (d) speaks of "the moving party", which § 27.003(a) limits to a party
whose action is based on protected activity; so (d) does not reach a movant
who fails (b). -/
def dismiss (s : Showing) : Bool :=
  s003a s && s010a s && s005b s && (!s005c s || s005d s)

/-- For contrast only, a reading the text excludes: (d) applied to any
non-governmental movant in a non-exempt action, ignoring § 27.003(a)'s
protected-activity condition. -/
def dismissDAlone (s : Showing) : Bool :=
  !s.governmentMovant && s010a s && ((s005b s && !s005c s) || s005d s)

/-- § 27.008(a): "If a court does not rule ... in the time prescribed by
Section 27.005, the motion is considered to have been denied by operation of
law and the moving party may appeal." The denial happens whenever there is no
timely ruling; whether a later ruling undoes it is `disposition`'s business. -/
def s008a (t : Timeline) : Bool := !s005a t

/-- How the motion ends. Following *First Sabrepoint* (`CaseLaw.lateRuling_ruling`),
a ruling made after the § 27.005(a) deadline is not void: the trial court keeps
its power over the denial by operation of law and a later ruling displaces it.
Only a court that never rules leaves the denial standing. (The model tracks no
appeal or final judgment; the court spoke of a ruling made while "no final
judgment was in place" and the movant "had not appealed".) -/
def disposition (t : Timeline) (s : Showing) : Disposition :=
  match t.ruling with
  | none => .deniedByOperationOfLaw
  | some _ => if dismiss s then .dismissed else .denied

/-- Kept under its earlier name, for callers: a late ruling takes effect.
Now the same as `disposition` (`dispositionLateCounts_eq`). -/
def dispositionLateCounts (t : Timeline) (s : Showing) : Disposition :=
  disposition t s

/-- For contrast only, the reading *First Sabrepoint* rejected: a ruling after
the deadline is void and the motion stays denied by operation of law. -/
def dispositionLateVoid (t : Timeline) (s : Showing) : Disposition :=
  if s008a t then .deniedByOperationOfLaw else if dismiss s then .dismissed else .denied

/-- *First Sabrepoint*: granting the motion after the § 27.005(a) deadline is
error, but "harmless and does not warrant reversal if made within the
twenty-day period in which the movant could have filed a notice of appeal from
the motion's denial by operation of law" (Tex. R. App. P. 26.1(b)), provided
the grant is right on the merits. The 20 days are counted here from the
deadline day (a ruling 35 days after the hearing was "five days after the
expiration"), and a 20th day on a weekend or holiday is carried forward, since
the movant could still have filed then (Tex. R. App. P. 4.1(a), which counts as
§ 311.014(b) does; the rule is not in the statute corpus). Whether a late grant
outside that window is reversible the court did not decide; this is `false`
there, meaning only "not shown harmless". -/
def lateGrantHarmless (t : Timeline) (s : Showing) : Bool :=
  match t.ruling with
  | none => false
  | some r => s005aDeadline t < r && r ≤ s311014b t (s005aDeadline t + 20) && dismiss s

/-- § 27.003(c), read literally: from the filing of the motion, discovery not
allowed under § 27.006(b) is "suspended until the court has ruled". -/
def s003cLiteral (t : Timeline) (allowed : Bool) (day : Nat) : Bool :=
  !allowed && t.motionFiled ≤ day &&
    match t.ruling with
    | none => true
    | some r => day < r

/-- § 27.003(c). **A choice:** a denial by operation of law ends the stay
like a ruling, on the day after the § 27.005(a) deadline
(`literal_stay_never_ends`). -/
def s003c (t : Timeline) (allowed : Bool) (day : Nat) : Bool :=
  !allowed && t.motionFiled ≤ day && day ≤ s005aDeadline t &&
    match t.ruling with
    | none => true
    | some r => day < r

/-- § 27.009(a)(1), the **attorney's fees**: on dismissal the court "shall award
to the moving party ... reasonable attorney's fees", "Except as provided by
Subsection (c)", which gives a dismissed compulsory counterclaim its own fee
rule. -/
def s009a1 (dismissed : Bool) (f : FeeFacts) : Award :=
  if dismissed && !f.compulsoryCounterclaim then .mandatory else .unavailable

/-- § 27.009(a)(1), the **court costs**: mandatory on every dismissal. The
exception for (c) speaks only to fees (*Doe v. Cruz*). -/
def s009a1Costs (dismissed : Bool) : Award := if dismissed then .mandatory else .unavailable

/-- § 27.009(a)(2): the court "may award ... sanctions"; the exception for (c)
does not reach them (*Doe v. Cruz*). -/
def s009a2 (dismissed : Bool) (_ : FeeFacts) : Award :=
  if dismissed then .discretionary else .unavailable

/-- § 27.009(b): if the motion "is frivolous or solely intended to delay, the
court may award court costs and reasonable attorney's fees to the responding
party". -/
def s009b (f : FeeFacts) : Award := if f.motionFrivolous then .discretionary else .unavailable

/-- § 27.009(c): dismissal of a compulsory counterclaim — the court "may award
... reasonable attorney's fees" if it is "frivolous or solely intended for delay". -/
def s009c (dismissed : Bool) (f : FeeFacts) : Award :=
  if dismissed && f.compulsoryCounterclaim && f.counterclaimFrivolous then .discretionary
  else .unavailable

/-- The movant's attorney's fees: under (a)(1), else under (c). -/
def movantFees (dismissed : Bool) (f : FeeFacts) : Award :=
  match s009a1 dismissed f with
  | .mandatory => .mandatory
  | _ => s009c dismissed f

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CP, "27.003"), (.CP, "27.004"), (.CP, "27.005"), (.CP, "27.006"), (.CP, "27.008"),
   (.CP, "27.009"), (.CP, "27.010"), (.CP, "1.002"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The timeline -/

/-- § 311.014(b) never moves a last day back. -/
theorem le_s311014b (t : Timeline) (d : Nat) : d ≤ s311014b t d := by
  unfold s311014b
  split
  · exact Nat.le_refl _
  · rename_i z _
    have h := Day.le_rollPast (fun x => isWeekend x || t.holidays.contains x) (z.plus d) 31
    simp only [Day.le_def, Day.plus] at h
    simp only [daysBetween, Day.plus]
    omega

private theorem rollPast_mono (closed : Day → Bool) (fuel : Nat) (a b : Day) (h : a ≤ b) :
    a.rollPast closed fuel ≤ b.rollPast closed fuel := by
  induction fuel generalizing a b with
  | zero => exact h
  | succ k ih =>
    simp only [Day.le_def] at h
    by_cases ha : closed a = true <;> by_cases hb : closed b = true <;>
      simp only [LawCore.Day.rollPast, ha, hb, ite_true, Bool.false_eq_true, ite_false]
    · exact ih _ _ (Nat.succ_le_succ h)
    · have hne : a.n ≠ b.n := fun e => hb (by
        have : a = b := congrArg LawCore.Day.mk e
        exact this ▸ ha)
      have h1 := ih (a.plus 1) b (show a.n + 1 ≤ b.n by omega)
      have h2 : b.rollPast closed k = b := by cases k <;> simp [LawCore.Day.rollPast, hb]
      exact h2 ▸ h1
    · exact Nat.le_trans h (Nat.le_trans (Nat.le_succ b.n) (Day.le_rollPast closed (b.plus 1) k))
    · exact h

/-- A later count never has an earlier last day. -/
theorem s311014b_mono (t : Timeline) {a b : Nat} (h : a ≤ b) : s311014b t a ≤ s311014b t b := by
  unfold s311014b
  split
  · exact h
  · rename_i z _
    have h' := rollPast_mono (fun x => isWeekend x || t.holidays.contains x) 31
      (z.plus a) (z.plus b) (show z.n + a ≤ z.n + b by omega)
    simp only [Day.le_def] at h'
    simp only [daysBetween]
    omega

/-- With no calendar, no day moves. -/
theorem s311014b_noCalendar (t : Timeline) (h : t.day0 = none) (d : Nat) : s311014b t d = d := by
  simp [s311014b, h]

/-- **The latest possible ruling date.** If the hearing complies with § 27.004
and the court rules within § 27.005(a), the ruling comes no later than 30 days
after the last day the hearing may conclude: day 120 after service of the motion
with discovery under § 27.006(b), day 90 without it — even with no excuse at
all, because the 60-day limit is on the hearing date while the 90-day limit is
on its conclusion. Each of the two last days is carried past a weekend or
holiday (§ 311.014(b)). -/
theorem latest_ruling (t : Timeline) (r : Nat) (hh : hearingTimely t = true)
    (hr : t.ruling = some r) (hok : s005a t = true) :
    r ≤ s311014b t
      (s311014b t (t.motionServed + (if t.excuse.discovery then 120 else 90)) + 30) := by
  simp only [hearingTimely, s004a, s004ab, s004c, s005a, s005aDeadline, hr,
    Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at hh hok
  have hok := of_decide_eq_true hok
  obtain ⟨⟨⟨_, _⟩, h90⟩, h120⟩ := hh
  have hc : t.hearingConcludes ≤
      s311014b t (t.motionServed + (if t.excuse.discovery then 120 else 90)) := by
    split
    · exact h120
    · rename_i hd
      rcases h90 with h | h
      · exact absurd h hd
      · exact h
  exact Nat.le_trans hok (s311014b_mono t (Nat.add_le_add_right hc 30))

/-- With no calendar (`day0 = none`), that is day 150 after service of the
motion with discovery and day 120 without. -/
theorem latest_ruling_noCalendar (t : Timeline) (r : Nat) (h0 : t.day0 = none)
    (hh : hearingTimely t = true) (hr : t.ruling = some r) (hok : s005a t = true) :
    r ≤ t.motionServed + (if t.excuse.discovery then 150 else 120) := by
  have h := latest_ruling t r hh hr hok
  simp only [s311014b_noCalendar t h0] at h
  split at h <;> split <;> simp_all <;> omega

/-- Both bounds are reached. -/
theorem latest_ruling_attained :
    (∃ t : Timeline, hearingTimely t ∧ s005a t ∧ t.ruling = some 150) ∧
    (∃ t : Timeline, t.excuse = {} ∧ hearingTimely t ∧ s005a t ∧ t.ruling = some 120) :=
  ⟨⟨{ excuse := { discovery := true }, hearingStarts := 120, hearingConcludes := 120,
      ruling := some 150 }, by decide⟩,
   ⟨{ hearingStarts := 60, hearingConcludes := 90, ruling := some 120 }, by decide⟩⟩

-- With a calendar the count of days is not the limit. Day 0 is Monday 5 January
-- 2026 and day 90 a Sunday: the hearing may conclude on Monday, day 91, and a
-- ruling on day 121 is in time, one day past the 120 of a count without weekends.
#guard
  let t : Timeline :=
    { day0 := some (date 2026 1 5), hearingStarts := 60, hearingConcludes := 91,
      ruling := some 121 }
  hearingTimely t && s005a t

/-- Counted from service of the suit: with no extension of the filing time and
the motion served the day it is filed, a timely ruling comes no later than 30
days after the hearing's last day, itself 120 (with discovery under
§ 27.006(b)) or 90 days after the last day to file, day 60 after the suit was
served; each last day carried past a weekend or holiday. The equality of filing
and service is a hypothesis; the text does not require it. -/
theorem latest_ruling_from_suit (t : Timeline) (r : Nat) (hf : s003b t = true)
    (hx : t.motionExtension = 0) (hs : t.motionServed = t.motionFiled)
    (hh : hearingTimely t = true) (hr : t.ruling = some r) (hok : s005a t = true) :
    r ≤ s311014b t (s311014b t (s311014b t (t.actionServed + 60) +
      (if t.excuse.discovery then 120 else 90)) + 30) := by
  have h := latest_ruling t r hh hr hok
  have hf' : t.motionFiled ≤ s311014b t (t.actionServed + 60) := by
    have := of_decide_eq_true hf
    simpa [s003bDeadline, hx] using this
  refine Nat.le_trans h (s311014b_mono t (Nat.add_le_add_right (s311014b_mono t ?_) 30))
  omega

/-- With no calendar, that is day 210 (60 + 120 + 30) after the suit was served
if discovery is allowed, and day 180 (60 + 90 + 30) if not. -/
theorem latest_ruling_from_suit_noCalendar (t : Timeline) (r : Nat) (h0 : t.day0 = none)
    (hf : s003b t = true) (hx : t.motionExtension = 0) (hs : t.motionServed = t.motionFiled)
    (hh : hearingTimely t = true) (hr : t.ruling = some r) (hok : s005a t = true) :
    r ≤ t.actionServed + (if t.excuse.discovery then 210 else 180) := by
  have h := latest_ruling_from_suit t r hf hx hs hh hr hok
  simp only [s311014b_noCalendar t h0] at h
  split at h <;> split <;> simp_all <;> omega

/-- **The deadlines come in order.** With the default leads and no excuse,
the last day for notice under § 27.003(d) falls exactly 14 days before the
last day for a response under (e), which falls before the hearing, which
falls before the § 27.005(a) ruling deadline; and by § 27.004(a) the notice
must be given 21 days, and the response filed 7 days, before the last day for
the hearing (days 39 and 53 after service of the motion when day 60 is not a
weekend or holiday). -/
theorem deadline_order (t : Timeline) (r : Nat) (hx : t.excuse = {})
    (hl : t.noticeLead = 21) (hrl : t.responseLead = 7) (hresp : t.response = some r)
    (ha : s004a t = true) (hn : s003d t = true) (he : s003e t = true)
    (hc : t.hearingStarts ≤ t.hearingConcludes) :
    noticeLastDay t + 14 = responseLastDay t ∧ responseLastDay t < t.hearingStarts ∧
      t.hearingStarts < s005aDeadline t ∧
      t.noticeGiven ≤ noticeLastDay t ∧ r ≤ responseLastDay t ∧
      noticeLastDay t + 21 ≤ s311014b t (t.motionServed + 60) ∧
      responseLastDay t + 7 ≤ s311014b t (t.motionServed + 60) := by
  have := le_s311014b t (t.hearingConcludes + 30)
  simp only [noticeLastDay, responseLastDay, s004a, s003d, s003e, excused, s005aDeadline,
    hx, hl, hrl, hresp, Bool.or_false, Bool.false_or, decide_eq_true_eq] at *
  omega

/-- Without an excuse, and with notice given no earlier than service of the
motion, the hearing must begin between day 21 and day 60 after service: a
40-day window, longer when day 60 is a weekend or holiday (§ 311.014(b)). -/
theorem window_without_excuse (t : Timeline) (he : t.excuse = {}) (hl : t.noticeLead = 21)
    (hn : t.motionServed ≤ t.noticeGiven) (hd : s003d t = true) (ha : s004a t = true) :
    t.motionServed + 21 ≤ t.hearingStarts ∧
      t.hearingStarts ≤ s311014b t (t.motionServed + 60) := by
  simp only [s003d, s004a, excused, he, hl, Bool.or_false, Bool.false_or,
    decide_eq_true_eq] at hd ha
  omega

/-- **If "occur" limits only the start, nothing bounds the ruling.** For any
day `n`, a hearing noticed on time that begins on day 30 but concludes on day
`30 + n` is timely on that reading and puts the § 27.005(a) deadline past
`n`. -/
theorem start_reading_leaves_ruling_unbounded (n : Nat) :
    ∃ t : Timeline, s003d t = true ∧ hearingTimelyByStart t = true ∧
      n < s005aDeadline t :=
  ⟨{ hearingStarts := 30, hearingConcludes := 30 + n }, by
    simp [s003d, hearingTimelyByStart, s004a, s005aDeadline, s311014b]; omega⟩

/-! ### Ruling and denial by operation of law -/

/-- A showing in a non-exempt action by a non-governmental movant whose only
possible (b) ground is free speech: `b` is that ground, `c` the nonmovant's
prima facie case, `d` the movant's defense as a matter of law. -/
def row (b c d : Bool) : Showing := { freeSpeech := b, primaFacie := c, defenseAsMatterOfLaw := d }

/-- **The outcome table of § 27.005(b)–(d)**, row by row. Without (b) there is
no dismissal (the movant is not even a party who may move under § 27.003(a));
with (b), a prima facie case under (c) blocks dismissal unless a (d) defense
restores it. -/
theorem outcome_table :
    dismiss (row false false false) = false ∧
    dismiss (row false false true) = false ∧
    dismiss (row false true false) = false ∧
    dismiss (row false true true) = false ∧
    dismiss (row true false false) = true ∧
    dismiss (row true false true) = true ∧
    dismiss (row true true false) = false ∧
    dismiss (row true true true) = true := by decide

/-- A government movant, or an exempt action, is never dismissed under ch. 27
(§ 27.003(a), § 27.010(a)). -/
theorem ineligible_never_dismissed (s : Showing) (h : s.governmentMovant ∨ s.exempt) :
    dismiss s = false := by
  rcases h with h | h <;> simp [dismiss, s003a, s010a, h]

/-- **(c) is an exception narrower than (b).** Every dismissal meets (b); some
(b) cases are dismissed; (c) removes some (b) cases; and (d) restores dismissal
in a (c) case. -/
theorem c_is_narrower :
    (∀ s, dismiss s = true → s005b s = true) ∧
    (∃ s, s005b s = true ∧ dismiss s = true) ∧
    (∃ s, s005b s = true ∧ s005c s = true ∧ dismiss s = false) ∧
    (∃ s, s005b s = true ∧ s005c s = true ∧ s005d s = true ∧ dismiss s = true) := by
  refine ⟨?_, ⟨row true false false, by decide⟩, ⟨row true true false, by decide⟩,
    ⟨row true true true, by decide⟩⟩
  intro s h
  simp only [dismiss, Bool.and_eq_true] at h
  exact h.1.2

/-- **Reading (d) without § 27.003(a) adds only parties who cannot move.**
Among parties who may move under § 27.003(a), the chosen reading and the
excluded "(d) alone" reading agree; they differ only for a movant whose action
is not based on protected activity, who is not "the moving party" of a motion
"under Section 27.003" at all. -/
theorem d_alone_adds_only_non_movants :
    (∀ s, s003a s = true → dismiss s = dismissDAlone s) ∧
    (∃ s, s003a s = false ∧ dismissDAlone s = true) := by
  refine ⟨?_, ⟨row false false true, by decide⟩⟩
  intro s h
  cases s with
  | mk g e f p a x c d =>
    cases g <;> cases e <;> cases f <;> cases p <;> cases a <;> cases x <;> cases c <;>
      cases d <;> simp_all [dismiss, dismissDAlone, s003a, s010a, s005b, s005c, s005d]

/-- A court that never rules has denied the motion by operation of law, however
strong the motion: § 27.008(a). -/
example : disposition { hearingConcludes := 40 } { freeSpeech := true } =
    .deniedByOperationOfLaw := by decide

/-- A ruling on the 30th day after the hearing concludes is in time. -/
example : disposition { hearingConcludes := 40, ruling := some 70 } { freeSpeech := true } =
    .dismissed := by decide

/-- The earlier name for the late-ruling reading is now `disposition` itself. -/
theorem dispositionLateCounts_eq (t : Timeline) (s : Showing) :
    dispositionLateCounts t s = disposition t s := rfl

/-- **A late ruling displaces the denial by operation of law** (*First
Sabrepoint*). A dismissal signed on day 71, one day late: the motion was denied
by operation of law (§ 27.008(a)), yet it ends dismissed, and the lateness is
harmless; on the rejected "void" reading it would stay denied. -/
theorem late_ruling_displaces_denial :
    let t : Timeline := { hearingConcludes := 40, ruling := some 71 }
    let s : Showing := { freeSpeech := true }
    s008a t = true ∧ disposition t s = .dismissed ∧ lateGrantHarmless t s = true ∧
      dispositionLateVoid t s = .deniedByOperationOfLaw := by decide

/-- The harmless window closes 20 days after the deadline: a grant on day 90
(hearing concluded day 40) is harmless, on day 91 not shown so. Both still
take effect. -/
example :
    lateGrantHarmless { hearingConcludes := 40, ruling := some 90 } { freeSpeech := true } = true ∧
    lateGrantHarmless { hearingConcludes := 40, ruling := some 91 } { freeSpeech := true } = false ∧
    disposition { hearingConcludes := 40, ruling := some 91 } { freeSpeech := true } = .dismissed := by
  decide

/-! ### Weekends and holidays (§ 311.014(b)) -/

-- § 27.005(a). The hearing concludes Thursday 5 March 2026; day 30 is Saturday 4
-- April, so a grant on Monday the 6th (day 32) is in time: no denial by operation
-- of law, no error, and the stay runs until the ruling.
#guard
  let t : Timeline := { day0 := some (date 2026 3 5), ruling := some 32 }
  let s : Showing := { freeSpeech := true }
  s005aDeadline t = 32 && s005a t && !s008a t && disposition t s = .dismissed &&
    !lateGrantHarmless t s && s003c t false 31

-- One day later is late. The 20th day after Monday 6 April is Sunday the 26th,
-- so the window for a harmless late grant runs to Monday the 27th (day 53).
#guard
  let t : Timeline := { day0 := some (date 2026 3 5), ruling := some 33 }
  s008a t && lateGrantHarmless t { freeSpeech := true } &&
    lateGrantHarmless { t with ruling := some 53 } { freeSpeech := true } &&
    !lateGrantHarmless { t with ruling := some 54 } { freeSpeech := true }

-- § 27.003(b). Suit served Tuesday 6 January 2026; a motion filed Monday 9 March
-- (day 62) is in time, one filed the 10th is not.
#guard s003b { day0 := some (date 2026 1 6), motionFiled := 62 }
#guard !s003b { day0 := some (date 2026 1 6), motionFiled := 63 }

-- The dates of *Montelongo v. Abrea*, 622 S.W.3d 290 (Tex. 2021): amended
-- petition filed 22 January 2019 (the opinion gives no service date; service that
-- day is assumed), motion filed Monday 25 March, "within sixty days" though day 62.
#guard s003b { day0 := some (date 2019 1 22), motionFiled := 62 }

-- § 27.004(a). Motion served Tuesday 6 January 2026: a hearing on Monday 9 March
-- needs no excuse.
#guard
  let t : Timeline :=
    { day0 := some (date 2026 1 6), hearingStarts := 62, hearingConcludes := 62 }
  s004a t && hearingTimely t && !s004a { t with hearingStarts := 63 }

-- § 27.004(a)-(c), the "in no event" limits: with day 0 Monday 5 January 2026, day
-- 90 is Sunday 5 April and day 120 Tuesday 5 May.
#guard s004ab { day0 := some (date 2026 1 5), hearingConcludes := 91 }
#guard !s004ab { day0 := some (date 2026 1 5), hearingConcludes := 92 }
#guard s004c { day0 := some (date 2026 1 5), hearingConcludes := 120 }
#guard !s004c { day0 := some (date 2026 1 5), hearingConcludes := 121 }

/-- **The literal discovery stay never ends when the court never rules.** With
no ruling, § 27.003(c) read literally still suspends discovery on any later
day `n`, though the motion was denied by operation of law on day 71; the chosen
reading ends the stay then. -/
theorem literal_stay_never_ends (n : Nat) (hn : 71 ≤ n) :
    s008a { hearingConcludes := 40 } = true ∧
    s003cLiteral { hearingConcludes := 40 } false n = true ∧
    s003c { hearingConcludes := 40 } false n = false := by
  refine ⟨by decide, by simp [s003cLiteral], ?_⟩
  simp [s003c, s005aDeadline, s311014b]
  exact decide_eq_false (by omega)

/-! ### Fees -/

/-- **The fee table.** On dismissal, the movant's attorney's fees are
mandatory unless the action is a compulsory counterclaim; then they are
discretionary if it is frivolous or solely for delay, and unavailable
otherwise. Without dismissal § 27.009(a) and (c) give the movant nothing. -/
theorem fee_table (f : FeeFacts) :
    movantFees true f =
      (if !f.compulsoryCounterclaim then .mandatory
       else if f.counterclaimFrivolous then .discretionary else .unavailable) ∧
    movantFees false f = .unavailable := by
  cases f with
  | mk cc fr mf => cases cc <;> cases fr <;> exact ⟨rfl, rfl⟩

/-- § 27.009(b) does not turn on how the motion ended: in one case, a motion
found frivolous can carry fees for the responding party even though the
action is dismissed and the movant's own fees are mandatory. -/
example : let f : FeeFacts := { motionFrivolous := true }
    movantFees true f = .mandatory ∧ s009b f = .discretionary := by
  decide

/-- **A dismissed compulsory counterclaim.** Court costs stay mandatory and
sanctions discretionary; the movant's fees are discretionary under (c) only if
the counterclaim is frivolous or solely for delay. -/
theorem compulsory_counterclaim_table (frivolous : Bool) :
    let f : FeeFacts := { compulsoryCounterclaim := true, counterclaimFrivolous := frivolous }
    s009a1Costs true = .mandatory ∧ s009a2 true f = .discretionary ∧
    movantFees true f = if frivolous then .discretionary else .unavailable := by
  cases frivolous <;> exact ⟨rfl, rfl, rfl⟩

/-! ### Questions for case law

Each answer above that needed a choice, written as a question the courts
settle. Proved by `sorry` on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `s004ab`, `s004c`, `latest_ruling`; see `start_reading_leaves_ruling_unbounded`. -/
def meaningOfOccur : OpenQuestion where
  sections := [(.CP, "27.004"), (.CP, "27.005")]
  question := "Do the 90- and 120-day limits of § 27.004(a)-(c) on when the hearing may 'occur' \
    bound the day the hearing concludes (from which § 27.005(a) counts), or only its first day?"
  assumed := "The day it concludes (`s004ab`, `s004c`)."

/-- `s008a`, `disposition`, `lateGrantHarmless`; see `late_ruling_displaces_denial`. -/
def lateRuling : OpenQuestion where
  sections := [(.CP, "27.005"), (.CP, "27.008")]
  question := "Does a ruling made after the § 27.005(a) deadline displace the denial by \
    operation of law under § 27.008(a)?"
  assumed := "Yes; a late ruling is not void and displaces the denial (`disposition`). A late \
    grant is error, but harmless if made within 20 days after the deadline (`lateGrantHarmless`)."

/-- `s003c`; see `literal_stay_never_ends`. -/
def stayAfterDeemedDenial : OpenQuestion where
  sections := [(.CP, "27.003"), (.CP, "27.008")]
  question := "When the motion is denied by operation of law under § 27.008(a), does the \
    discovery stay of § 27.003(c), which lasts 'until the court has ruled', end?"
  assumed := "Yes, on the day after the § 27.005(a) deadline (`s003c`)."

/-- `s009a1`, `s009a1Costs`, `s009a2`, `movantFees`; see `compulsory_counterclaim_table`. -/
def counterclaimException : OpenQuestion where
  sections := [(.CP, "27.009")]
  question := "Does 'Except as provided by Subsection (c)' in § 27.009(a) remove all of (a) \
    (costs, fees and sanctions) when a compulsory counterclaim is dismissed, or only the fee award?"
  assumed := "Only the fee award (`s009a1Costs`, `s009a2`), following Doe v. Cruz; first \
    written as all of (a)."

/-- `s004ab`, `s004c`. -/
def capsPastWeekend : OpenQuestion where
  sections := [(.CP, "27.004"), (.CP, "1.002"), (.GV, "311.014")]
  question := "§ 27.004 says 'in no event shall the hearing occur more than' 90 or 120 days \
    after service of the motion. When that last day is a weekend or legal holiday, does Gov't \
    Code § 311.014(b) still extend it to the next business day?"
  assumed := "Yes; 'in no event' is not an express provision otherwise under § 1.002 (`s004ab`, \
    `s004c`)."

/-- `s003d`, `s003e`. -/
def backwardDaysPastWeekend : OpenQuestion where
  sections := [(.CP, "27.003"), (.CP, "1.002"), (.GV, "311.014")]
  question := "§ 27.003(d) and (e) require notice 'not later than 21 days before' and a \
    response 'not later than seven days before' the date of the hearing. When the last such day \
    is a weekend or legal holiday, does Gov't Code § 311.014(b) move it, and which way?"
  assumed := "It is not moved (`s003d`, `s003e`)."

theorem meaningOfOccur_settled : Settled meaningOfOccur := sorry
def lateRuling_ruling : Ruling lateRuling where
  citation := "First Sabrepoint Capital Mgmt., L.P. v. Farmland Partners Inc., 712 S.W.3d 75 \
    (Tex. 2025) (No. 23-0634, slip op. at 10-13, Apr. 25, 2025)"
  opinion := 11070332
  court := .highest
  words := "Consistent with Panchakarla, we conclude that the court of appeals erred by \
    declaring void the trial court’s order granting Sabrepoint’s TCPA motion to dismiss. ... \
    We hold that, while a trial court errs by granting a TCPA motion after the expiration of \
    Section 27.005(a)’s thirty-day window, the error is harmless and does not warrant reversal \
    if made within the twenty-day period in which the movant could have filed a notice of \
    appeal from the motion’s denial by operation of law."
  holding := "Yes. A ruling after the § 27.005(a) deadline is not void: the trial court keeps \
    its plenary power to reconsider the motion after it is denied by operation of law under \
    § 27.008(a), and its later ruling takes effect. Granting the motion late is error, but \
    harmless and not a ground for reversal if made within the 20 days in which the movant \
    could have appealed the denial."
  changed := true
  currency := "§ 27.005 was last amended by H.B. 2730 (eff. Sept. 1, 2019) and § 27.008 by \
    H.B. 2935 (eff. June 14, 2013), both before the 2025 opinion, which read § 27.005(a) in its \
    current 'hearing on the motion concludes' form. No amendment to either section since; the \
    answer applies to the current text."
theorem stayAfterDeemedDenial_settled : Settled stayAfterDeemedDenial := sorry
def counterclaimException_ruling : Ruling counterclaimException where
  citation := "John Doe v. Cruz, 683 S.W.3d 475 (Tex. App.—San Antonio 2023, no pet.) (op. on reh'g)"
  opinion := 9906855
  court := .appeals
  words := "Here, the clause “Except as provided by Subsection (c)” and the cross-reference to \
    subsection (c) indicates that subsection (a) applies, unless there is any conflict with \
    subsection (c), in which case subsection (c) applies. Because the only such conflict \
    concerns attorney’s fees related to compulsory counterclaims, subsection (a) applies in all \
    other respects."
  holding := "Only the fee award. When a compulsory counterclaim is dismissed, court costs are still \
    mandatory under § 27.009(a)(1) and sanctions still discretionary under (a)(2); attorney's \
    fees are available only under (c)."
  changed := true
  currency := "The opinion construed the words H.B. 2730 put in § 27.009 effective September 1, 2019; the \
    section has not been amended since."
theorem capsPastWeekend_settled : Settled capsPastWeekend := sorry
theorem backwardDaysPastWeekend_settled : Settled backwardDaysPastWeekend := sorry

end CaseLaw

end TxLaw.Rules.CP.TcpaMotionTimeline
