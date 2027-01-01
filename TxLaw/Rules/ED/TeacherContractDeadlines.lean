import TxLaw.Rules.Core

/-!
# Education Code §§ 21.105, 21.206, 21.210, 21.401: teacher resignation, nonrenewal notice, minimum service

Written from the official text as downloaded (current through the 89th
Legislature, 2025), in three passes:

1. **Types** – the facts the four sections ask about.
2. **The text, clause by clause** – one definition per subdivision, named
   `s105_…`, `s206_…`, `s210_…`, `s401_…` after the section.
3. **Statements and proofs** – what follows from the text as written.

Days are whole-day numbers on one running calendar (day 0, 1, 2, …). "Not later
than the 45th day before" day `F` is read as "on or before day `F − 45`",
counting as Gov't Code § 311.014(a) does (the day `F` itself is excluded).

What is modelled:

* § 21.105 (probationary) and § 21.210 (term): the 45-day resignation without
  penalty, the mailbox rule, resignation with consent, when the State Board for
  Educator Certification (SBEC) may sanction, the 30-day protection of the
  certificate in (f), and the four excuses of (g). Subsections (b) and (f) of
  the two sections differ only in wording and are defined once. Subsections
  (a) and (c) differ in substance, with the limits in opposite places:
  § 21.105(a) reaches only "a teacher employed under a probationary contract for
  the following school year", while § 21.210(a) has no such limit; § 21.210(c)
  reaches only a term contract "that obligates the district to employ the person
  for the following school year", while § 21.105(c) has no such limit. (g)
  differs only through the (a) it refers to. Where the teacher has a contract
  for the following year the two sections agree
  (`probationary_and_term_agree`); otherwise they can differ
  (`probationary_and_term_can_differ`).
* § 21.206: the 10-day notice of renewal or nonrenewal, how it must be
  delivered, the postmark rule, and automatic renewal when it is missed.
* § 21.401: the 10-month and 187-day minimums, the diagnostician exception, and
  the district's proportionate reduction under (c-1).

Choices the definitions make, each recorded under `CaseLaw` at the end:

* §§ 21.105(c)(2), 21.210(c)(2): "fails … to comply with Subsection (a) or (b)"
  can mean complying with neither or failing either; the second reading would
  let SBEC sanction a teacher who resigned exactly as (a) allows
  (`either_reading_penalizes_a`). The "complied with neither" reading is
  chosen, marked at `s105_c2`.
* §§ 21.105(g), 21.210(g): "after the 45th day before the first day of
  instruction for the upcoming school year" is measured from the school year
  upcoming when the teacher leaves; measured from the year the contract covers,
  (g) also reaches a mid-year departure (`g_upcoming_year_readings_differ`).
  Marked at `s105_g`.
* § 21.206(a): an express delivery that carries no postmark is timely by the
  day it is delivered, by the first sentence ("shall notify") read with the
  postmark rule's negative implication. Marked at `s206_a_timely`.
* § 21.206(b): "failure to give the notice required by Subsection (a) within
  the time specified" is read to include a timely notice delivered another way
  than (a) requires; on the other reading only lateness renews
  (`manner_readings_differ`). Marked at `s206_b`.
* § 21.401(c-1) says "proportionately" but 187 × days ÷ 180 is never a whole
  number for a year of 1 to 179 instruction days (`rounding_always_matters`).
  Rounding up is chosen, marked at `s401_c1_required`.

Also stated: § 21.401(b) sets a day minimum only for "a 10-month contract"; an
11- or 12-month contract has none in this section (`b_silent_on_longer_contracts`).

Not modelled: what "good cause" is (an input); the notice SBEC must send under
§§ 21.105(d), 21.210(d) and the mitigating factors of (e); whether a person is a
"teacher" (§§ 21.101, 21.201) or which contract a district must use (§ 21.002);
the weekend-and-holiday extension of Gov't Code § 311.014(b), whose effect on a
deadline counted backward from a date is not obvious; any substantial-compliance
doctrine for a § 21.206 notice delivered the wrong way (case law, not text); the
commissioner's reduction under § 21.401(c) and § 25.081(b), and whether a (c-1)
reduction stacks on it; salary (§ 21.401(c), (c-1) say a reduction does not
reduce it). This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.ED.TeacherContractDeadlines

/-! ## 1. Types -/

/-- What a sanction under §§ 21.105(c), 21.210(c) does; (f) bars only the first two. -/
inductive Sanction where
  | suspension | revocation
  /-- Any other sanction, e.g. a reprimand; (f) does not reach it. -/
  | other
  deriving DecidableEq, Repr

/-- (f): "may not suspend or revoke the teacher's certificate". -/
def Sanction.suspendsOrRevokes : Sanction → Bool
  | .suspension | .revocation => true
  | .other => false

/-- A teacher's departure, with what §§ 21.105 and 21.210 ask about it. -/
structure Departure where
  /-- (a), (f), (g): the first day of instruction of the school year following
  the departure (for (g), the "upcoming school year" on the reading chosen). -/
  firstDay : Nat
  /-- (a): the day the written resignation reached the board of trustees or its designee. -/
  received : Nat
  /-- (a), second sentence: the day it was mailed "by prepaid certified or
  registered mail to the president of the board of trustees or the board's
  designee at the post office address of the district", if it was. -/
  mailed : Option Nat := none
  /-- (a): the teacher leaves "at the end of a school year". -/
  endOfYear : Bool := true
  /-- § 21.105(a): "employed under a probationary contract for the following
  school year"; § 21.210(c): a term contract "that obligates the district to
  employ the person for the following school year". One field serves both: each
  asks whether the teacher's contract covers the following school year. -/
  contractForFollowingYear : Bool := true
  /-- (g): the day the teacher relinquishes the position and leaves the
  employment of the district. For a summer resignation, the day of resigning. -/
  leaveDay : Nat
  /-- (g), on the reading not chosen: if the contract the teacher leaves covers a
  school year that has already begun, that year's first day of instruction;
  `none` when the contract year is the following school year (`firstDay`). -/
  contractYearFirstDay : Option Nat := none
  /-- (b): "the consent of the board of trustees or the board's designee". -/
  consent : Bool := false
  /-- (c): a "written complaint by the employing district". -/
  complaint : Bool := true
  /-- (c)(1): the teacher "resigns". -/
  resigns : Bool := true
  /-- (c)(2): good cause for not complying. What counts is not modelled. -/
  goodCause : Bool := false
  /-- (c)(3): the teacher performs the contract. -/
  performs : Bool := false
  /-- (g)(1): failure due to serious illness or health condition of the teacher
  or a close family member. -/
  illness : Bool := false
  /-- (g)(2): relocation because a spouse or resident partner changes employers
  or location of employment. -/
  partnerRelocation : Bool := false
  /-- (g)(3)(A): a significant change in family needs requiring relocation. -/
  familyRelocate : Bool := false
  /-- (g)(3)(B): … requiring the teacher to forgo employment during the contract. -/
  familyForgo : Bool := false
  /-- (g)(4): reasonable belief in written permission from the administration to resign. -/
  believedPermission : Bool := false
  deriving DecidableEq, Repr

/-- How a § 21.206 notice reached the teacher. -/
inductive Delivery where
  /-- Hand delivery on the teacher's campus, on that day. -/
  | hand (day : Nat)
  /-- Prepaid certified mail to the address of record, with its postmark day. -/
  | mail (postmark : Nat)
  /-- Express delivery service: the day delivered, and its postmark day if it
  carries one (e.g. Priority Mail Express). -/
  | express (delivered : Nat) (postmark : Option Nat)
  deriving DecidableEq, Repr

/-- What § 21.206 asks about a notice. -/
structure Notice where
  /-- (a): "the last day of instruction in a school year". -/
  lastDay : Nat
  /-- (a): how the notice was given, if at all. -/
  delivery : Option Delivery
  /-- (a): hand delivery was attempted and the teacher "is not present on the
  campus on the date that hand delivery is attempted". -/
  absentOnAttempt : Bool := false
  /-- (c): "a term contract with a superintendent". -/
  superintendent : Bool := false
  deriving DecidableEq, Repr

/-- What § 21.401 asks about a contract and the district's calendar. -/
structure ServiceContract where
  /-- (a), (b): the contract's length in months. -/
  months : Nat
  /-- (d): a contract "with an educational diagnostician". -/
  diagnostician : Bool := false
  /-- (c-1): days of instruction the academic calendar shows for the year. -/
  calendarDays : Nat := 180
  /-- (c-1): the district exercises its power to reduce. -/
  districtReduces : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### §§ 21.105 and 21.210: resignation -/

/-- (a), second sentence: a properly mailed resignation "is considered filed at
the time of mailing"; otherwise it is filed when it reaches the board or designee. -/
def filedDay (d : Departure) : Nat := d.mailed.getD d.received

/-- (a): filed "not later than the 45th day before the first day of instruction
of the following school year". -/
def filedBy45 (d : Departure) : Bool := filedDay d + 45 ≤ d.firstDay

/-- § 21.210(a): "A teacher employed under a term contract … may relinquish the
teaching position and leave … at the end of a school year without penalty" by a
timely written resignation. -/
def s210_a (d : Departure) : Bool := d.endOfYear && filedBy45 d

/-- § 21.105(a): the same, but only for "A teacher employed under a probationary
contract for the following school year". -/
def s105_a (d : Departure) : Bool := d.contractForFollowingYear && d.endOfYear && filedBy45 d

/-- §§ 21.105(b), 21.210(b): may resign "with the consent of the board of
trustees or the board's designee, at any other time". -/
def s105_b (d : Departure) : Bool := d.consent

/-- § 21.105(c)(2): "fails without good cause to comply with Subsection (a) or (b)".
**A choice:** read as complying with *neither* (a) nor (b). The other reading,
failing *either*, would let SBEC sanction a teacher who resigned exactly as (a)
allows "without penalty" (`either_reading_penalizes_a`); (g)'s "in violation of
Subsection (a) and without the consent … under Subsection (b)" also pairs the two. -/
def s105_c2 (d : Departure) : Bool := !d.goodCause && !(s105_a d || s105_b d)

/-- § 21.210(c)(2), with the same choice, against § 21.210(a). -/
def s210_c2 (d : Departure) : Bool := !d.goodCause && !(s210_a d || s105_b d)

/-- § 21.105(c)(2) on the other reading: failing (a) or failing (b). -/
def s105_c2_either (d : Departure) : Bool := !d.goodCause && (!s105_a d || !s105_b d)

/-- § 21.105(c) with a given reading of (c)(2): on written complaint, SBEC "may
impose sanctions against a teacher employed under a probationary contract who:
(1) resigns; (2) fails …; and (3) fails to perform the contract". -/
def s105_c_with (c2 : Departure → Bool) (d : Departure) : Bool :=
  d.complaint && d.resigns && c2 d && !d.performs

/-- § 21.105(c), with the chosen reading of (c)(2). -/
def s105_c (d : Departure) : Bool := s105_c_with s105_c2 d

/-- § 21.210(c): the same, but only for "a term contract that obligates the
district to employ the person for the following school year". -/
def s210_c (d : Departure) : Bool :=
  d.complaint && d.contractForFollowingYear && d.resigns && s210_c2 d && !d.performs

/-- (f): "fails to timely file … as required by Subsection (a) but files … not
later than the 30th day before the first day of instruction". -/
def s105_f (d : Departure) : Bool := !filedBy45 d && filedDay d + 30 ≤ d.firstDay

/-- (g)(1)–(4): one of the four reasons. -/
def gReason (d : Departure) : Bool :=
  d.illness || d.partnerRelocation || d.familyRelocate || d.familyForgo || d.believedPermission

/-- § 21.105(g), measured from a given first day `F`: leaves "after the 45th day
before the first day of instruction for the upcoming school year in violation
of Subsection (a) and without the consent of the board … under Subsection (b)",
and the failure "was due to" a (g) reason. -/
def s105_g_at (F : Nat) (d : Departure) : Bool :=
  F < d.leaveDay + 45 && !s105_a d && !s105_b d && gReason d

/-- § 21.105(g). **A choice:** "the upcoming school year" is the one upcoming when
the teacher leaves (`firstDay`), so a mid-year walkout is never "after the 45th
day before" it. "After" has no end point, and (g)(3)(B) ("forgo employment
during a period of required employment under the teacher's contract") fits a
departure during the contract year, so the year the contract covers is a fair
reading too (`s105_g_contractYear`, `g_upcoming_year_readings_differ`). -/
def s105_g (d : Departure) : Bool := s105_g_at d.firstDay d

/-- § 21.105(g) on the other reading: measured from the first day of the school
year the contract covers. -/
def s105_g_contractYear (d : Departure) : Bool :=
  s105_g_at (d.contractYearFirstDay.getD d.firstDay) d

/-- § 21.210(g), with the same choice, against § 21.210(a). -/
def s210_g (d : Departure) : Bool :=
  d.firstDay < d.leaveDay + 45 && !s210_a d && !s105_b d && gReason d

/-- May SBEC impose sanction `s`, given the (c) and (g) tests: (c), less what (f)
and (g) forbid. -/
def sanctionWith (c g : Departure → Bool) (d : Departure) (s : Sanction) : Bool :=
  c d && !g d && !(s.suspendsOrRevokes && s105_f d)

/-- § 21.105, on the chosen readings. -/
def s105_mayImpose (d : Departure) (s : Sanction) : Bool := sanctionWith s105_c s105_g d s

/-- § 21.210, on the chosen readings. -/
def s210_mayImpose (d : Departure) (s : Sanction) : Bool := sanctionWith s210_c s210_g d s

/-- § 21.105 with the "fails either" reading of (c)(2). -/
def s105_mayImpose_either (d : Departure) (s : Sanction) : Bool :=
  sanctionWith (s105_c_with s105_c2_either) s105_g d s

/-- § 21.105 with (g) measured from the contract year. -/
def s105_mayImpose_contractYear (d : Departure) (s : Sanction) : Bool :=
  sanctionWith s105_c s105_g_contractYear d s

/-! ### § 21.206: notice of renewal or nonrenewal -/

/-- § 21.206(a), manner: "must be delivered personally by hand delivery …
except that if the teacher is not present on the campus on the date that hand
delivery is attempted", by certified mail or express delivery. -/
def s206_a_manner (n : Notice) : Bool :=
  match n.delivery with
  | some (.hand _) => true
  | some (.mail _) | some (.express _ _) => n.absentOnAttempt
  | none => false

/-- § 21.206(a), time: "Not later than the 10th day before the last day of
instruction …, the board … shall notify"; "Notice that is postmarked on or
before the 10th day … is considered timely given". The postmark rule reaches any
postmarked notice, express included. **A choice:** an express delivery with no
postmark is measured by the day it is delivered: the first sentence sets the
time for giving notice, and the postmark rule's deeming of only "Notice that is
postmarked" implies (expressio unius) that other notice is not timely when sent. -/
def s206_a_timely (n : Notice) : Bool :=
  match n.delivery with
  | some (.hand day) => day + 10 ≤ n.lastDay
  | some (.mail p) => p + 10 ≤ n.lastDay
  | some (.express r none) => r + 10 ≤ n.lastDay
  | some (.express r (some p)) => r + 10 ≤ n.lastDay || p + 10 ≤ n.lastDay
  | none => false

/-- § 21.206(c): "does not apply to a term contract with a superintendent". -/
def s206_c_applies (n : Notice) : Bool := !n.superintendent

/-- § 21.206(b): "failure to give the notice required by Subsection (a) within
the time specified constitutes an election to employ the teacher in the same
professional capacity for the following school year".

**A choice:** "the notice required by Subsection (a)" includes (a)'s mandatory
manner ("must be delivered personally by hand delivery … except that …"), so a
notice given another way is a failure even when on time. (b) can also be read
to reach only a failure "within the time specified", so that a timely written
notice delivered the wrong way does not renew (`s206_b_timeOnly`). Any
substantial-compliance doctrine (case law) is not modelled. -/
def s206_b (n : Notice) : Bool := s206_c_applies n && !(s206_a_manner n && s206_a_timely n)

/-- § 21.206(b) on the other reading: only a failure of time renews. -/
def s206_b_timeOnly (n : Notice) : Bool := s206_c_applies n && !s206_a_timely n

/-! ### § 21.401: minimum service -/

/-- § 21.401(a), with (d): "a minimum of 10 months' service", except for an
educational diagnostician. -/
def s401_a (c : ServiceContract) : Bool := c.diagnostician || 10 ≤ c.months

/-- § 21.401(b), with (d): "an educator employed under a 10-month contract must
provide a minimum of 187 days of service". `none`: (b) sets no number. -/
def s401_b (c : ServiceContract) : Option Nat :=
  if !c.diagnostician && c.months == 10 then some 187 else none

/-- § 21.401(c-1): the district "anticipates providing less than 180 days of
instruction … as indicated by the district's academic calendar". -/
def s401_c1_eligible (c : ServiceContract) : Bool := c.calendarDays < 180

/-- 187 days reduced "proportionately" to `i` days of instruction, rounded down. -/
def propDown (i : Nat) : Nat := 187 * i / 180

/-- The same, rounded up. -/
def propUp (i : Nat) : Nat := (187 * i + 179) / 180

/-- § 21.401(b) and (c-1): the days of service required. **A choice:** the
proportionate figure is rounded up, so the district never reduces by more than
the proportion; the text gives no rounding rule (`rounding_always_matters`). -/
def s401_c1_required (c : ServiceContract) : Option Nat :=
  match s401_b c with
  | some n => if c.districtReduces && s401_c1_eligible c then some (propUp c.calendarDays) else some n
  | none => none

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.ED, "21.105"), (.ED, "21.206"), (.ED, "21.210"), (.ED, "21.401"), (.ED, "21.002"),
   (.ED, "21.101"), (.ED, "21.102"), (.ED, "21.201"), (.ED, "25.081"),
   (.GV, "311.014"), (.GV, "311.016")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### Resignation -/

/-- The 30-day line of (f) sits inside the 45-day line of (a): anything filed by
the 45th day was filed by the 30th. -/
theorem by45_implies_by30 (d : Departure) (h : filedBy45 d = true) :
    filedDay d + 30 ≤ d.firstDay := by
  simp only [filedBy45, decide_eq_true_eq] at h
  omega

/-- (f) is a window of exactly the 15 filing days from the 44th through the 30th
day before the first day of instruction. -/
theorem f_window (d : Departure) (hF : 45 ≤ d.firstDay) :
    s105_f d = true ↔ d.firstDay - 44 ≤ filedDay d ∧ filedDay d ≤ d.firstDay - 30 := by
  simp only [s105_f, filedBy45, Bool.and_eq_true, Bool.not_eq_true', decide_eq_false_iff_not,
    decide_eq_true_eq]
  omega

/-- The mailbox rule never hurts: if the resignation was mailed no later than it
arrived, mailing it meets the 45-day line whenever arrival does. -/
theorem mailbox_rule_helps (d : Departure) (m : Nat) (hm : m ≤ d.received)
    (h : d.received + 45 ≤ d.firstDay) : filedBy45 { d with mailed := some m } = true := by
  show decide (m + 45 ≤ d.firstDay) = true
  simp only [decide_eq_true_eq]
  omega

/-- A teacher who resigns as (a) allows can never be sanctioned, under either
section. This rests on the chosen reading of (c)(2) (`CaseLaw.failsToComplyAOrB`);
on the other reading it fails (`either_reading_penalizes_a`). -/
theorem a_is_without_penalty (d : Departure) (s : Sanction) :
    (s105_a d = true → s105_mayImpose d s = false) ∧
    (s210_a d = true → s210_mayImpose d s = false) := by
  constructor <;> intro h <;>
    simp [s105_mayImpose, s210_mayImpose, sanctionWith, s105_c, s105_c_with, s210_c,
      s105_c2, s210_c2, h]

/-- **Two readings of (c)(2).** If "fails … to comply with Subsection (a) or (b)"
meant failing either, a teacher who files by the 45th day and leaves at year's
end, without the board's consent, could have her certificate revoked: (a)'s
"without penalty" would mean nothing. On the chosen reading she cannot. -/
theorem either_reading_penalizes_a :
    ∃ d : Departure, s105_a d = true ∧ s105_mayImpose_either d .revocation = true ∧
      s105_mayImpose d .revocation = false :=
  ⟨{ firstDay := 200, received := 100, leaveDay := 100 }, by decide⟩

/-- (f) protects only the certificate from suspension and revocation; a teacher
who files on the 35th day, with no (g) reason and no good cause, can still be
given another sanction. -/
theorem f_bars_only_suspension_and_revocation :
    ∃ d : Departure, s105_mayImpose d .other = true ∧
      s105_mayImpose d .suspension = false ∧ s105_mayImpose d .revocation = false :=
  ⟨{ firstDay := 200, received := 165, leaveDay := 165 }, by decide⟩

/-- **Two readings of (g)'s "upcoming school year".** A teacher whose contract
year began on day 50 walks out on day 100 for a serious illness, without
consent. Measured from the next year's first day (day 300), she left long before
the 45th day before it, so (g) does not apply and her certificate can be
revoked; measured from the contract year's first day, she left after the 45th
day before it, so (g) bars every sanction. -/
theorem g_upcoming_year_readings_differ :
    ∃ d : Departure, d.illness = true ∧
      s105_mayImpose d .revocation = true ∧ s105_mayImpose_contractYear d .revocation = false ∧
      s105_mayImpose_contractYear d .other = false :=
  ⟨{ firstDay := 300, received := 100, leaveDay := 100, endOfYear := false,
     contractYearFirstDay := some 50, illness := true }, by decide⟩

/-- Where the teacher's contract covers the following school year, §§ 21.105 and
21.210 give the same answer on every set of facts: the limit § 21.105 puts in
(a) and the limit § 21.210 puts in (c) are then both met. -/
theorem probationary_and_term_agree (d : Departure) (h : d.contractForFollowingYear = true)
    (s : Sanction) : s105_mayImpose d s = s210_mayImpose d s := by
  simp [s105_mayImpose, s210_mayImpose, sanctionWith, s105_c, s105_c_with, s210_c,
    s105_c2, s210_c2, s105_g, s105_g_at, s210_g, s105_a, s210_a, h]

/-- Otherwise they differ: a teacher who quits mid-year without consent, with no
contract for the following year, is within § 21.105(c) on a probationary
contract and outside § 21.210(c) on a term contract. -/
theorem probationary_and_term_can_differ :
    ∃ d : Departure, s105_mayImpose d .other = true ∧ s210_mayImpose d .other = false :=
  ⟨{ firstDay := 300, received := 100, leaveDay := 100, endOfYear := false,
     contractForFollowingYear := false }, by decide⟩

/-! ### Notice of renewal or nonrenewal -/

/-- The last day for hand delivery is the 10th day before the last day of
instruction; one day later is too late. -/
theorem hand_delivery_last_day (L : Nat) (hL : 10 ≤ L) :
    s206_a_timely { lastDay := L, delivery := some (.hand (L - 10)) } = true ∧
    s206_a_timely { lastDay := L, delivery := some (.hand (L - 9)) } = false := by
  simp only [s206_a_timely, decide_eq_true_eq, decide_eq_false_iff_not]
  omega

/-- The postmark rule reaches express delivery: a postmarked express notice
mailed on time is timely however late it arrives. -/
theorem postmark_rule_reaches_express (L r p : Nat) (hp : p + 10 ≤ L) :
    s206_a_timely { lastDay := L, delivery := some (.express r (some p)) } = true := by
  simp [s206_a_timely, hp]

/-- Worked consequence of the choice at `s206_b`: a mailed notice with an
on-time postmark, sent without first attempting hand delivery, is not "the
notice required by Subsection (a)", so the contract renews. -/
theorem mail_without_attempt_renews :
    s206_a_timely { lastDay := 150, delivery := some (.mail 100) } = true ∧
    s206_b { lastDay := 150, delivery := some (.mail 100) } = true := by decide

/-- **Two readings of (b).** The same notice does not renew the contract if only
a failure "within the time specified" counts. -/
theorem manner_readings_differ :
    ∃ n : Notice, s206_a_timely n = true ∧ s206_b n = true ∧ s206_b_timeOnly n = false :=
  ⟨{ lastDay := 150, delivery := some (.mail 100) }, by decide⟩

/-- No notice at all means renewal, except for a superintendent's term contract. -/
theorem no_notice_renews (L : Nat) (sup : Bool) :
    s206_b { lastDay := L, delivery := none, superintendent := sup } = !sup := by
  cases sup <;> rfl

/-! ### Minimum service -/

/-- With no reduction, a 10-month contract needs 187 days. -/
example : s401_c1_required { months := 10 } = some 187 := by decide

/-- A proportionate reduction never raises the requirement above 187. -/
theorem propUp_le_187 (i : Nat) (h : i ≤ 180) : propUp i ≤ 187 := by
  unfold propUp; omega

/-- A shorter calendar never needs more days of service. -/
theorem propUp_monotone (i j : Nat) (h : i ≤ j) : propUp i ≤ propUp j := by
  unfold propUp; omega

/-- **"Proportionately" needs a rounding rule.** For every calendar of 1 to 179
days of instruction, 187 × days ÷ 180 is not a whole number, so rounding down
and rounding up always give different requirements. -/
theorem rounding_always_matters (i : Nat) (h₀ : 0 < i) (h₁ : i < 180) :
    propDown i ≠ propUp i := by
  unfold propDown propUp; omega

/-- Worked case: a calendar of 175 days of instruction. 187 × 175 ÷ 180 is
181.8…; this file requires 182 days, rounding down would give 181. -/
example : s401_c1_required { months := 10, calendarDays := 175, districtReduces := true }
    = some 182 ∧ propDown 175 = 181 := by decide

/-- (c-1) starts below 180: at exactly 180 days of instruction the district
cannot reduce. -/
example : s401_c1_required { months := 10, calendarDays := 180, districtReduces := true }
    = some 187 := by decide

/-- **(b) is silent on longer contracts.** An 11-month contract meets (a) but
(b), which speaks only of "a 10-month contract", sets no day minimum for it. -/
theorem b_silent_on_longer_contracts :
    s401_a { months := 11 } = true ∧ s401_b { months := 11 } = none ∧
    s401_b { months := 10 } = some 187 := by decide

/-- (d): a diagnostician's contract is outside both minimums. -/
theorem diagnostician_exempt (m : Nat) :
    s401_a { months := m, diagnostician := true } = true ∧
    s401_b { months := m, diagnostician := true } = none := by
  simp [s401_a, s401_b]

/-! ### Questions for case law

Each answer above that needed a choice, written as a question the courts
settle. Proved by `sorry` on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `s105_c2`, `s210_c2`, and through them `s105_mayImpose`, `s210_mayImpose`,
`a_is_without_penalty`. -/
def failsToComplyAOrB : OpenQuestion where
  sections := [(.ED, "21.105"), (.ED, "21.210")]
  question := "Under §§ 21.105(c)(2) and 21.210(c)(2), does \"fails without good cause to \
    comply with Subsection (a) or (b)\" mean failing to comply with both (neither met), or \
    failing to comply with either one?"
  assumed := "Neither met: the teacher complied with neither (a) nor (b) (`s105_c2`, \
    `s210_c2`), not `s105_c2_either`."

/-- `s105_g`, `s210_g`, and through them `s105_mayImpose`, `s210_mayImpose`. -/
def gUpcomingSchoolYear : OpenQuestion where
  sections := [(.ED, "21.105"), (.ED, "21.210")]
  question := "Under §§ 21.105(g) and 21.210(g), is \"after the 45th day before the first \
    day of instruction for [of] the upcoming school year\" measured from the school year \
    upcoming when the teacher leaves, or from the school year the contract covers, so that \
    a mid-year departure for a (g)(1)-(4) reason is excused?"
  assumed := "The school year upcoming when the teacher leaves (`s105_g`, `s210_g`, using \
    `firstDay`), not the contract year (`s105_g_contractYear`)."

/-- `s206_a_timely`, and through it `s206_b`. -/
def expressDeliveryTiming : OpenQuestion where
  sections := [(.ED, "21.206")]
  question := "Under § 21.206(a), is a notice sent by an express delivery service that \
    carries no postmark timely by the day it is sent or by the day it is delivered?"
  assumed := "The day it is delivered (`s206_a_timely`), by the first sentence and the \
    negative implication of the postmark rule; postmarked express notice uses its postmark."

/-- `s206_b` (`mail_without_attempt_renews`, `manner_readings_differ`). -/
def wrongMannerRenews : OpenQuestion where
  sections := [(.ED, "21.206")]
  question := "Under § 21.206(b), does a written notice given in time but not delivered as \
    § 21.206(a) requires (for example mailed without first attempting hand delivery) elect \
    to employ the teacher for the following school year?"
  assumed := "Yes: `s206_b` counts (a)'s manner of delivery as part of \"the notice required \
    by Subsection (a)\", not `s206_b_timeOnly`."

/-- `s401_c1_required`. -/
def proportionateRounding : OpenQuestion where
  sections := [(.ED, "21.401")]
  question := "Under § 21.401(c-1), when 187 days are reduced proportionately to a calendar \
    of fewer than 180 instruction days, is the fractional result rounded up, rounded down, \
    or left to the district?"
  assumed := "Rounded up (`propUp`), so the reduction never exceeds the proportion."

def failsToComplyAOrB_statute : StatuteAnswer failsToComplyAOrB where
  citation := "Tex. Educ. Code §§ 21.105(a), (c)(2); 21.210(a), (c)(2)"
  code := .ED
  sect := "21.105"
  words := "may relinquish the position and leave the employment of the district at the end of a \
    school year without penalty by filing with the board of trustees or its designee a written \
    resignation"
  holding := "The teacher must have complied with neither. (a) and (b) are alternative lawful ways to \
    resign, and (a) says a timely resignation is 'without penalty'; requiring compliance with \
    both would reach teachers who properly used one of them. § 21.105(g) likewise pairs \
    violation of (a) with lack of consent under (b). § 21.210 has parallel words."
  changed := false

theorem gUpcomingSchoolYear_settled : Settled gUpcomingSchoolYear := sorry
theorem expressDeliveryTiming_settled : Settled expressDeliveryTiming := sorry
theorem wrongMannerRenews_settled : Settled wrongMannerRenews := sorry
theorem proportionateRounding_settled : Settled proportionateRounding := sorry

end CaseLaw

end TxLaw.Rules.ED.TeacherContractDeadlines
