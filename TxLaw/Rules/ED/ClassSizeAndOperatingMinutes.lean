import TxLaw.Rules.Core

/-!
# Education Code §§ 25.081 and 25.112: operating minutes and class size

Two numeric rules for school districts, written from the official text as
downloaded (current through the 89th Legislature, 2025), in three passes:

1. **Types** – the facts the two sections ask about.
2. **The text, clause by clause** – one definition per subdivision, named
   `op_…` for § 25.081 and `cs_…` for § 25.112.
3. **Statements and proofs** – what follows from the text as written.

§ 25.081: each district "must operate for at least 75,600 minutes" a school
year, unless the commissioner approves fewer after a calamity ((b), and must
approve fewer under (g) when the make-up would otherwise land on Memorial
Day), the district is exempt under (e), or a § 25.0815 safety-training waiver
(at most 420 minutes) applies. No instruction on Memorial Day, ever ((g)).

§ 25.112: no more than 22 students in a prekindergarten to fourth grade
class, except during a 12-week window ((a)(1) or (a)(2)) or under a hardship
exception ((d)), applied for by the later of October 1 or 30 days after the
limit is first exceeded ((e)).

Minutes are whole minutes. Days are whole days in one running count (day 0
can be any fixed date, e.g. July 1); "12 weeks" is 84 calendar days.

Things the text leaves open are stated rather than settled quietly:

* (g) says the commissioner "shall approve" fewer minutes but not how many
  fewer (`g_amount_silent`). The approval is read as excusing the year.
* (f) reaches a calendar that "provides fewer minutes of operation than
  required under Subsection (a)". Whether that requirement is 75,600 or
  75,600 less a § 25.0815 waiver (which (a) itself excepts) is open
  (`f_waiver_reading_open`); and (f) looks at the *calendar* where (a)
  looks at minutes *operated* (`a_and_f_measure_different_things`).
* § 25.112(b) sets a notice deadline but not what a late notice costs
  (`b_notice_consequence_silent`); (d) does not say from when an exception
  runs (`d_exception_start_silent`); "the last 12 weeks of any school year"
  depends on whether the year ends on the last day of school or later,
  which neither section says (`school_year_end_matters`).
* For a district under (a)(1), the (e) deadline can fall after the school
  year ends, on either reading of where it ends
  (`e_deadline_after_year_for_a1_district`); for other districts it cannot,
  on the reading chosen at `cs_e` (days in the (a)(1)/(a)(2) window do not
  count as exceeding the limit)
  (`e_deadline_within_year_for_other_districts`).
* § 25.112(f) cites § 39.131, which is not in the current code on disk.
* The § 25.112(b) and (e) deadlines: `cs_b` and `cs_e` give the 30th day or
  October 1 itself; `cs_bOn` and `cs_eOn` add the weekend and holiday extension
  of Gov't Code § 311.014(b). The statements above about the (e) deadline are
  about `cs_e`. Which days are closed is supplied by the case.

Not modelled: § 25.081(d) (commissioner rules, including what a "minute of
operation" is and how many minutes make a day); the year-round system of
§ 25.084 and the flexible year of § 29.0821, both named in (a) but stated in
*days*, which (a) no longer uses (see the note at `op_a`); § 25.0815(a)
eligibility (the district "requires each educator ... to attend an approved
school safety training course"), (b)(1) (sufficient time for training) and
(b)(2)(A) (no "inadequate number of minutes of instructional time") – only
the 420-minute cap of (b)(2)(B) is modelled; § 25.112(c) (factors to
consider) and (f) (enforcement); § 25.113 (notice to parents); how the
commissioner decides "undue hardship". This is a reading aid, not legal
advice.
-/

namespace TxLaw.Rules.ED.ClassSizeAndOperatingMinutes

/-! ## 1. Types -/

/-- The 75,600 minutes of § 25.081(a). -/
def minMinutes : Nat := 75_600

/-- The largest § 25.0815 waiver: "by more than 420 minutes" is barred. (b)(2)(B) -/
def maxSafetyWaiver : Nat := 420

/-- One district's school year, as § 25.081 asks about it. -/
structure OperationYear where
  /-- Minutes of operation the district's calendar provides, "including time
  allocated for instruction, intermissions, and recesses". (a), (f) -/
  calendarMinutes : Nat
  /-- Minutes lost to school closures caused by "disaster, flood, extreme
  weather conditions, fuel curtailment, or another calamity". (b), (c), (g) -/
  calamityLost : Nat := 0
  /-- Minutes added back after closures, e.g. "to the end of the district's
  normal school hours". (c) -/
  madeUp : Nat := 0
  /-- Further make-up minutes the district could still schedule on days other
  than Memorial Day. (g) -/
  makeupRoom : Nat := 0
  /-- The commissioner approved fewer minutes under (b). -/
  bApproved : Bool := false
  /-- Average daily attendance "is calculated under Section 48.005(j)". (e) -/
  adaUnder48005j : Bool := false
  /-- Minutes of a § 25.0815 safety-training waiver; 0 if none. A positive
  value presumes a district eligible under § 25.0815(a) (it requires each
  educator to attend an approved course); eligibility is not modelled. -/
  safetyWaiver : Nat := 0
  /-- The district provided student instruction on Memorial Day. (g) -/
  instructionOnMemorialDay : Bool := false
  deriving DecidableEq, Repr

/-- The grade level of a class. `grade n` is grade `n`, 1 to 12. -/
inductive Level where
  | prek | kinder
  | grade (n : Nat)
  deriving DecidableEq, Repr

/-- One school year's calendar, for § 25.112. Days in one running count. -/
structure SchoolYear where
  /-- First day of school. -/
  firstDay : Nat
  /-- Last day of school (§ 25.0812 speaks of "the last day of school"). The
  chosen reading of (a)(2) counts back 12 weeks from it. -/
  lastDay : Nat
  /-- End of the school year if it runs past the last day of school (e.g.
  June 30); the other reading of (a)(2). Expected, not enforced, to be at
  least `lastDay`. -/
  yearEnd : Nat := lastDay
  /-- October 1 of the school year. (e)(1) -/
  oct1 : Nat
  deriving DecidableEq, Repr

/-- What § 25.112 asks about a district. -/
structure District where
  /-- Average daily attendance "is adjusted under Section 48.005(c)"
  (migratory children). (a)(1), (b) -/
  migratoryAdjusted : Bool := false
  /-- First day of the 12-week period the district selected. (a)(1) -/
  selectedStart : Option Nat := none
  /-- Day the district notified the commissioner of its claim. (b) -/
  noticeDay : Option Nat := none
  /-- Day a hardship exception for this school year was granted. (d) -/
  exceptionGranted : Option Nat := none
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause

### § 25.081 -/

/-- Minutes operated: the calendar, less closures, plus make-up. **A choice:**
the text never defines minutes "operate[d]" ((d)(3) leaves that to rule); this
is the plain arithmetic of a calendar cut by closures and topped up under (c). -/
def operated (y : OperationYear) : Nat := y.calendarMinutes - y.calamityLost + y.madeUp

/-- § 25.081(a): "each school district must operate for at least 75,600
minutes". (a) still excepts § 25.084 and § 29.0821, which speak of *days* of
operation; (d)(1)–(2) leave the conversion of days to minutes to commissioner
rule, so those two are not modelled. -/
def op_a (y : OperationYear) : Bool := minMinutes ≤ operated y

/-- § 25.081(b): the commissioner "may approve" fewer minutes "if disaster,
flood, extreme weather conditions, fuel curtailment, or another calamity causes
the closing of schools". **A choice:** an approval counts only if there were
closures, since (b) authorizes one only on that condition. -/
def op_b (y : OperationYear) : Bool := y.bApproved && 0 < y.calamityLost

/-- § 25.081(c): if the commissioner "does not approve reduced operation time
under Subsection (b)", the district "may add additional minutes to the end of
the district's normal school hours". -/
def op_c (y : OperationYear) : Bool := !y.bApproved && 0 < y.calamityLost

/-- § 25.081(e): exempt "if the district's or program's average daily
attendance is calculated under Section 48.005(j)". -/
def op_e (y : OperationYear) : Bool := y.adaUnder48005j

/-- § 25.081(f): the commissioner may cut funding "if the district operates on
a calendar that provides fewer minutes of operation than required under
Subsection (a)". **A choice:** the minutes "required under Subsection (a)" are
read as the 75,600, matching how (b) and (g) use "fewer than the number of
minutes required under Subsection (a)" and § 25.0815(a) "fewer minutes ... than
required under Section 25.081(a)". The other reading is `op_fNet`. A district
exempt under (e) "from the minimum minutes of operation requirement" has no
minutes required of it, so (f) does not reach it. (`op_g2` measures whether
Memorial Day instruction "would be required" against the waived minimum, since
that asks what the district must actually reach.) -/
def op_f (y : OperationYear) : Bool := !op_e y && y.calendarMinutes < minMinutes

/-- The minimum a district on a § 25.0815 waiver is held to: 75,600 less the
waiver, capped at 420. -/
def waivedMinimum (y : OperationYear) : Nat := minMinutes - min y.safetyWaiver maxSafetyWaiver

/-- § 25.081(f), the other reading: (a) opens "Except as authorized under ...
Section 25.0815", so for a waived district the requirement is 75,600 less the
waiver (capped at 420). The (e) exemption applies on this reading too. -/
def op_fNet (y : OperationYear) : Bool := !op_e y && y.calendarMinutes < waivedMinimum y

/-- § 25.081(f): the cut is "proportional". **A choice:** in proportion to the
calendar's share of 75,600 minutes; the text does not give the formula. -/
def fundingAfterF (funding : Nat) (y : OperationYear) : Nat :=
  if op_f y then funding * y.calendarMinutes / minMinutes else funding

/-- § 25.081(g), first sentence: "A school district may not provide student
instruction on Memorial Day." -/
def op_g1 (y : OperationYear) : Bool := !y.instructionOnMemorialDay

/-- § 25.081(g), second sentence: the district "would be required to provide
student instruction on Memorial Day to compensate for minutes of instruction
lost because of school closures" caused by a calamity; the commissioner then
"shall approve" fewer minutes. **A choice:** "would be required" is read as: no
(b) approval, the calendar itself met (a) (so the shortfall comes from the
closures), and even all make-up possible on other days leaves it short. The
minimum measured against is the one the district is held to, 75,600 less any
§ 25.0815 waiver ((a): "Except as authorized under ... Section 25.0815"): a
district that can reach that without Memorial Day is not required to use it.
A district exempt under (e) is held to no minimum, so nothing requires it to
make up minutes. -/
def op_g2 (y : OperationYear) : Bool :=
  !op_e y && !y.bApproved && 0 < y.calamityLost && waivedMinimum y ≤ y.calendarMinutes
    && operated y + y.makeupRoom < waivedMinimum y

/-- § 25.0815(a), (b)(2)(B): a waiver allowing "fewer minutes ... than required
under Section 25.081(a)", but not "by more than 420 minutes". -/
def s0815 (y : OperationYear) : Bool := waivedMinimum y ≤ operated y

/-- The year complies with § 25.081. **A choice:** an approval under (b) or (g)
excuses the year whatever the minutes, as neither says how many fewer are
approved (`g_amount_silent`). The Memorial Day bar has no exception. -/
def complies (y : OperationYear) : Bool :=
  op_g1 y && (op_a y || op_b y || op_g2 y || op_e y || s0815 y)

/-- The narrower reading of (g): the approval covers only the minutes Memorial
Day would have supplied (`memorialDayMinutes`, one day's operation, a figure
left to (d)(2) rule), so the (g) approval excuses the district only if it is
short by no more than that. -/
def op_g2Narrow (memorialDayMinutes : Nat) (y : OperationYear) : Bool :=
  op_g2 y && waivedMinimum y ≤ operated y + memorialDayMinutes

/-! ### § 25.112 -/

/-- "Twelve weeks", in days. -/
def twelveWeeks : Nat := 84

/-- § 25.112(a): "a prekindergarten, kindergarten, first, second, third, or
fourth grade class". -/
def cs_covered : Level → Bool
  | .prek | .kinder => true
  | .grade n => 1 ≤ n && n ≤ 4

/-- § 25.112(a): "may not enroll more than 22 students". True when the class
is within the limit. -/
def cs_a (lvl : Level) (enrolled : Nat) : Bool := !cs_covered lvl || enrolled ≤ 22

/-- Day `d` is a school day of the year (first to last day of school). -/
def inYear (y : SchoolYear) (d : Nat) : Bool := y.firstDay ≤ d && d ≤ y.lastDay

/-- § 25.112(a)(1): "any 12-week period of the school year selected by the
district", for a district whose attendance "is adjusted under Section
48.005(c)". The period must lie within the school days of the year.
**A choice:** one period, as (b) speaks of "the period stated in the notice". -/
def cs_a1 (y : SchoolYear) (dist : District) (d : Nat) : Bool :=
  dist.migratoryAdjusted &&
    match dist.selectedStart with
    | some s => y.firstDay ≤ s && s + twelveWeeks ≤ y.lastDay + 1 && s ≤ d && d < s + twelveWeeks
    | none => false

/-- § 25.112(a)(2): "the last 12 weeks of any school year in the case of any
other district", counted back from the last day of school. -/
def cs_a2School (y : SchoolYear) (dist : District) (d : Nat) : Bool :=
  !dist.migratoryAdjusted && y.lastDay < d + twelveWeeks && d ≤ y.lastDay

/-- § 25.112(a)(2), counted back from the end of the school year (`yearEnd`). -/
def cs_a2YearEnd (y : SchoolYear) (dist : District) (d : Nat) : Bool :=
  !dist.migratoryAdjusted && y.yearEnd < d + twelveWeeks && d ≤ y.yearEnd

/-- § 25.112(a)(2) as used below. **A choice:** the last day of school ends the
school year (`school_year_end_matters` shows the other reading differs). -/
def cs_a2 (y : SchoolYear) (dist : District) (d : Nat) : Bool := cs_a2School y dist d

/-- Gov't Code § 311.014(b), for a day in the running count: a last day that is
a Saturday, Sunday or legal holiday "is extended to include the next day that is
not". `closed d` says day `d` is one of those; the case supplies it. -/
def extended (closed : Nat → Bool) (d : Nat) : Nat :=
  ((⟨d⟩ : Day).rollPast fun x => closed x.n).n

/-- § 25.112(b): notice "not later than the 30th day after the first day of the
12-week period". This tests the 30th day itself; see `cs_bOn`. -/
def cs_b (dist : District) : Bool :=
  match dist.selectedStart, dist.noticeDay with
  | some s, some n => n ≤ s + 30
  | _, _ => false

/-- § 25.112(b) with Gov't Code § 311.014(b): a 30th day that is a Saturday,
Sunday or legal holiday is extended. Chapter 311 applies to this code
(§ 311.002(1)). **A choice**, recorded as `CaseLaw.weekendExtension`. -/
def cs_bOn (closed : Nat → Bool) (dist : District) : Bool :=
  match dist.selectedStart, dist.noticeDay with
  | some s, some n => n ≤ extended closed (s + 30)
  | _, _ => false

/-- § 25.112(d): a hardship exception is in force. "An exception expires at the
end of the school year for which it is granted." **A choice:** it covers the
whole school year it is granted for, including days before the grant
(`d_exception_start_silent`). -/
def cs_d (y : SchoolYear) (dist : District) (d : Nat) : Bool :=
  dist.exceptionGranted.isSome && inYear y d

/-- The other reading of (d): in force from the day of the grant. -/
def cs_dFromGrant (y : SchoolYear) (dist : District) (d : Nat) : Bool :=
  match dist.exceptionGranted with
  | some g => g ≤ d && inYear y d
  | none => false

/-- The 22-student limit applies on day `d`: a school day outside the
(a)(1) or (a)(2) window, with no (d) exception in force. -/
def capApplies (y : SchoolYear) (dist : District) (d : Nat) : Bool :=
  inYear y d && !cs_a1 y dist d && !cs_a2 y dist d && !cs_d y dist d

/-- The same, but an (a)(1) window counts only if (b) notice was timely
(`cs_bOn`). With no closed days supplied, that is by the 30th day itself. -/
def capAppliesStrict (y : SchoolYear) (dist : District) (d : Nat)
    (closed : Nat → Bool := fun _ => false) : Bool :=
  inYear y d && !(cs_a1 y dist d && cs_bOn closed dist) && !cs_a2 y dist d && !cs_d y dist d

/-- The class is lawful on day `d`. -/
def classLawful (y : SchoolYear) (dist : District) (d : Nat) (lvl : Level) (n : Nat) : Bool :=
  !capApplies y dist d || cs_a lvl n

/-- § 25.112(e): apply "not later than the later of: (1) October 1; or (2) the
30th day after the first school day the district exceeds the limit".
**A choice:** a day on which the limit "does not apply" ((a)(1), (a)(2)) is not
a day the district "exceeds the limit". This is the date before any weekend or
holiday extension; see `cs_eOn`. -/
def cs_e (y : SchoolYear) (firstExceed : Nat) : Nat := max y.oct1 (firstExceed + 30)

/-- (e), the same unextended date computed by cases. -/
def cs_eByCases (y : SchoolYear) (firstExceed : Nat) : Nat :=
  if firstExceed + 30 ≤ y.oct1 then y.oct1 else firstExceed + 30

/-- § 25.112(e) with Gov't Code § 311.014(b): the last day to apply, extended
past a Saturday, Sunday or legal holiday. **A choice:** the later of the two
dates is treated as the last day of a period, also when it is October 1
(`CaseLaw.weekendExtension`). -/
def cs_eOn (closed : Nat → Bool) (y : SchoolYear) (firstExceed : Nat) : Nat :=
  extended closed (cs_e y firstExceed)

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.ED, "25.081"), (.ED, "25.112"), (.ED, "25.0815"), (.ED, "25.084"),
   (.ED, "29.0821"), (.ED, "48.005"), (.ED, "25.0811"), (.ED, "25.0812"),
   (.ED, "25.113"), (.ED, "39A.002"), (.GV, "311.002"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/- **§ 25.112(f) cites a section that is not there.** It points to "Section
39.131" for the commissioner's powers; chapter 39 on disk has no section
between § 39.086 and § 39.151, and "authorized commissioner actions" is
§ 39A.002. Executable check: the cited section is absent from the corpus. -/
#guard !citesExist [(.ED, "39.131")]

/-! ### § 25.081 -/

/-- A § 25.0815 waiver never takes a district below 75,180 minutes, however
many minutes the waiver names. -/
theorem safety_waiver_floor (y : OperationYear) (h : s0815 y = true) : 75_180 ≤ operated y := by
  unfold s0815 at h
  have h' := of_decide_eq_true h
  simp only [waivedMinimum, minMinutes, maxSafetyWaiver] at h'
  omega

/-- A waiver naming more than 420 minutes gives no more than one naming 420. -/
theorem safety_waiver_capped (y : OperationYear) (h : 420 ≤ y.safetyWaiver) :
    s0815 y = s0815 { y with safetyWaiver := 420 } := by
  simp [s0815, waivedMinimum, operated, maxSafetyWaiver, Nat.min_eq_right h]

/-- A district that could reach the shortfall back with make-up on other days
never gets the (g) approval: (g) reaches only a district whose make-up, done
and still possible, is less than what the closures took. -/
theorem g_only_when_makeup_falls_short (y : OperationYear) (h : op_g2 y = true) :
    y.madeUp + y.makeupRoom < y.calamityLost := by
  simp only [op_g2, Bool.and_eq_true, Bool.not_eq_true', decide_eq_true_eq] at h
  simp only [operated, waivedMinimum, minMinutes, maxSafetyWaiver] at h
  omega

/-- Making up minutes never costs compliance: moving `k` minutes from "could
still be made up" to "made up" keeps a complying year complying. -/
theorem makeup_never_hurts (y : OperationYear) (k : Nat) (hk : k ≤ y.makeupRoom)
    (h : complies y = true) :
    complies { y with madeUp := y.madeUp + k, makeupRoom := y.makeupRoom - k } = true := by
  obtain ⟨c, l, m, r, b, e, w, md⟩ := y
  simp only at hk
  cases b <;> cases e <;> cases md <;>
    simp [complies, op_g1, op_a, op_b, op_g2, op_e, s0815] at h ⊢ <;>
    simp only [operated, waivedMinimum, minMinutes, maxSafetyWaiver] at h ⊢ <;> omega

/-- **(g) does not say how many fewer minutes are approved.** A calendar of
75,600 minutes loses 3,000 to a flood; 1,000 could still be made up on other
days but none is. Read as excusing the year, the district complies; read as
covering only what Memorial Day (taken as 420 minutes) would have supplied, it
does not. -/
theorem g_amount_silent :
    ∃ y : OperationYear, op_g2 y = true ∧ complies y = true ∧ op_g2Narrow 420 y = false :=
  ⟨{ calendarMinutes := 75_600, calamityLost := 3_000, makeupRoom := 1_000 }, by decide⟩

/-- **(a) and (f) measure different things.** (a) counts minutes operated; (f)
looks at the minutes the calendar "provides". A full calendar cut short by
1,200 minutes of closures, with no approval and room to make them up that the
district does not use, breaks (a) but is outside (f) on either reading of (f). -/
theorem a_and_f_measure_different_things :
    ∃ y : OperationYear, complies y = false ∧ op_f y = false ∧ op_fNet y = false :=
  ⟨{ calendarMinutes := 75_600, calamityLost := 1_200, makeupRoom := 5_000 }, by decide⟩

/-- **Whether (f) reaches a district on a § 25.0815 waiver is open.** A district
with a 420-minute waiver and a 75,200-minute calendar complies. Read with (a)'s
requirement as 75,600, its calendar "provides fewer minutes of operation than
required under Subsection (a)" and its funding may be cut; read with (a)'s
opening "Except as authorized under ... Section 25.0815", the requirement for
it is 75,180 and (f) does not reach it. -/
theorem f_waiver_reading_open :
    ∃ y : OperationYear, complies y = true ∧ op_f y = true ∧ op_fNet y = false ∧
      fundingAfterF 1_000_000 y < 1_000_000 :=
  ⟨{ calendarMinutes := 75_200, safetyWaiver := 420 }, by decide⟩

/-- The net reading of (f) never reaches a calendar the 75,600 reading spares. -/
theorem fNet_narrower (y : OperationYear) (h : op_fNet y = true) : op_f y = true := by
  simp only [op_fNet, op_f, waivedMinimum, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  exact ⟨h.1, Nat.lt_of_lt_of_le (of_decide_eq_true h.2) (Nat.sub_le _ _)⟩

/-- A proportional cut never raises funding. -/
theorem fundingAfterF_le (funding : Nat) (y : OperationYear) : fundingAfterF funding y ≤ funding := by
  unfold fundingAfterF
  split
  · next h =>
    simp only [op_f, Bool.and_eq_true, decide_eq_true_eq] at h
    apply Nat.div_le_of_le_mul
    rw [Nat.mul_comm minMinutes]
    exact Nat.mul_le_mul_left _ (Nat.le_of_lt h.2)
  · exact Nat.le_refl _

/-- A district exempt under (e) has no funding cut under (f), however short its
calendar. -/
theorem exempt_funding_uncut (funding : Nat) (y : OperationYear) (h : op_e y = true) :
    fundingAfterF funding y = funding := by
  simp [fundingAfterF, op_f, h]

/-! ### § 25.112 -/

/-- The (e) deadline, computed two ways, agrees. -/
theorem e_two_ways (y : SchoolYear) (e : Nat) : cs_e y e = cs_eByCases y e := by
  simp only [cs_e, cs_eByCases]
  split <;> omega

/-- The (e) deadline is the later of its two dates: no earlier than either,
and equal to one of them. -/
theorem e_is_the_later (y : SchoolYear) (e : Nat) :
    y.oct1 ≤ cs_e y e ∧ e + 30 ≤ cs_e y e ∧ (cs_e y e = y.oct1 ∨ cs_e y e = e + 30) := by
  simp only [cs_e]
  omega

/-- For a district outside (a)(1) with no exception, the limit applies on
exactly the school days at least 12 weeks before the last day of school. -/
theorem cap_for_other_district (y : SchoolYear) (dist : District) (d : Nat)
    (hm : dist.migratoryAdjusted = false) (hx : dist.exceptionGranted = none) :
    capApplies y dist d = true ↔ y.firstDay ≤ d ∧ d + twelveWeeks ≤ y.lastDay := by
  unfold capApplies inYear cs_a1 cs_a2 cs_a2School cs_d
  rw [hm, hx]
  by_cases h1 : y.firstDay ≤ d <;> by_cases h2 : d ≤ y.lastDay <;>
    by_cases h3 : y.lastDay < d + twelveWeeks <;> simp [h1, h2, h3] <;> omega

/-- A district under (a)(1) that selects no period gets no exempt weeks at all:
(a)(2)'s last 12 weeks are only for "any other district". -/
theorem a1_district_without_selection (y : SchoolYear) (dist : District) (d : Nat)
    (hm : dist.migratoryAdjusted = true) (hs : dist.selectedStart = none)
    (hx : dist.exceptionGranted = none) :
    capApplies y dist d = inYear y d := by
  simp [capApplies, cs_a1, cs_a2, cs_a2School, cs_d, hm, hs, hx]

/-- For any other district, the (e) deadline falls within the school year: the
limit can first be exceeded no later than 12 weeks before the last day of
school, and 30 days later is still before it. This holds on the reading chosen
at `cs_e` (days in the (a)(1)/(a)(2) window do not count as exceeding the
limit), which the hypothesis `capApplies y dist e` builds in; on the other
reading a district could first exceed within the last 12 weeks. Assumes
October 1 is in the school year. -/
theorem e_deadline_within_year_for_other_districts (y : SchoolYear) (dist : District) (e : Nat)
    (hm : dist.migratoryAdjusted = false) (hcap : capApplies y dist e = true)
    (hoct : y.oct1 ≤ y.lastDay) :
    cs_e y e ≤ y.lastDay := by
  unfold capApplies inYear cs_a2 cs_a2School at hcap
  rw [hm] at hcap
  by_cases h2 : e ≤ y.lastDay <;> by_cases h3 : y.lastDay < e + twelveWeeks <;>
    simp [h2, h3] at hcap
  simp only [cs_e, twelveWeeks] at *
  omega

/-- The § 311.014(b) extension never shortens the (e) deadline, and moves it at
most 31 days (the reach of Core's `rollPast`). -/
theorem e_extension_bounds (closed : Nat → Bool) (y : SchoolYear) (e : Nat) :
    cs_e y e ≤ cs_eOn closed y e ∧ cs_eOn closed y e ≤ cs_e y e + 31 :=
  ⟨Day.le_rollPast _ _ 31, Day.rollPast_le _ _ 31⟩

/-- For any other district the extended deadline is within the school year too,
if October 1 is at least 31 days before the last day of school. -/
theorem eOn_deadline_within_year_for_other_districts (closed : Nat → Bool) (y : SchoolYear)
    (dist : District) (e : Nat) (hm : dist.migratoryAdjusted = false)
    (hcap : capApplies y dist e = true) (hoct : y.oct1 + 31 ≤ y.lastDay) :
    cs_eOn closed y e ≤ y.lastDay := by
  have hx := (e_extension_bounds closed y e).2
  unfold capApplies inYear cs_a2 cs_a2School at hcap
  rw [hm] at hcap
  by_cases h2 : e ≤ y.lastDay <;> by_cases h3 : y.lastDay < e + twelveWeeks <;>
    simp [h2, h3] at hcap
  simp only [cs_e, twelveWeeks] at *
  omega

/-- **For an (a)(1) district the (e) deadline can fall after the school year
ends.** The district picks its first 12 weeks; school runs to June 16 (day 350)
and the year to June 30 (day 364); the limit is first exceeded on the last day
of school, so the deadline is day 380, after the year ends on either reading.
(e) sets only a latest date, so the district may still apply in time; but an
application that is timely under (e) and filed after the year ends can only
win an exception that (d) says has already expired ("expires at the end of the
school year for which it is granted"). -/
theorem e_deadline_after_year_for_a1_district :
    ∃ (y : SchoolYear) (dist : District) (e : Nat),
      capApplies y dist e = true ∧ y.lastDay < cs_e y e ∧ y.yearEnd < cs_e y e :=
  ⟨{ firstDay := 56, lastDay := 350, yearEnd := 364, oct1 := 92 },
   { migratoryAdjusted := true, selectedStart := some 56 }, 350, by decide⟩

/-- **(b) does not say what a late notice costs.** A district selects a window
starting on day 120 and gives notice on day 160, ten days late. (a)(1) does not
make notice a condition, so the limit is lifted; read with (b) as a condition,
it is not. -/
theorem b_notice_consequence_silent :
    ∃ (y : SchoolYear) (dist : District) (d : Nat),
      capApplies y dist d = false ∧ capAppliesStrict y dist d = true :=
  ⟨{ firstDay := 56, lastDay := 332, oct1 := 92 },
   { migratoryAdjusted := true, selectedStart := some 120, noticeDay := some 160 }, 130, by decide⟩

/-- **(d) does not say from when an exception runs.** Granted on October 1
(day 92) for the year: on day 60 the limit is lifted if the exception covers
"the school year for which it is granted", and applies if it runs from the grant. -/
theorem d_exception_start_silent :
    ∃ (y : SchoolYear) (dist : District) (d : Nat),
      cs_d y dist d = true ∧ cs_dFromGrant y dist d = false :=
  ⟨{ firstDay := 56, lastDay := 332, oct1 := 92 }, { exceptionGranted := some 92 }, 60, by decide⟩

/-- **Where the school year ends decides which weeks are "the last 12 weeks".**
Neither section says. One year: the last day of school is May 29 (day 332) and
the school year runs to June 30 (day 364). On mid-March (day 260) the limit is
lifted if the year ends with the last day of school, and not if it ends June 30.
§ 25.0812 speaks of "the last day of school" but does not say it ends the
school year. -/
theorem school_year_end_matters :
    ∃ (y : SchoolYear) (d : Nat), cs_a2School y {} d = true ∧ cs_a2YearEnd y {} d = false :=
  ⟨{ firstDay := 56, lastDay := 332, yearEnd := 364, oct1 := 92 }, 260, by decide⟩

/-- Only prekindergarten to fourth grade is limited: a fifth grade class of 30
is lawful on any day. -/
theorem fifth_grade_unlimited (y : SchoolYear) (dist : District) (d n : Nat) :
    classLawful y dist d (.grade 5) n = true := by
  simp [classLawful, cs_a, cs_covered]

/-- More students never turns an unlawful class lawful. -/
theorem lawful_antitone (y : SchoolYear) (dist : District) (d : Nat) (lvl : Level) (m n : Nat)
    (hmn : m ≤ n) (h : classLawful y dist d lvl n = true) : classLawful y dist d lvl m = true := by
  simp only [classLawful, cs_a, Bool.or_eq_true, Bool.not_eq_true', decide_eq_true_eq] at h ⊢
  rcases h with h | h | h
  · exact Or.inl h
  · exact Or.inr (Or.inl h)
  · exact Or.inr (Or.inr (by omega))

/-! ### Worked cases

A year with day 0 = July 1: first day August 26 (56), October 1 (92), last
day May 29 (332). -/

/-- The example school year. -/
def ex : SchoolYear := { firstDay := 56, lastDay := 332, oct1 := 92 }

-- A kindergarten class of 22 is lawful in November; 23 is not.
example : classLawful ex {} 130 .kinder 22 = true := by decide
example : classLawful ex {} 130 .kinder 23 = false := by decide
-- 23 in the same class on May 1 (day 304), in the last 12 weeks: lawful.
example : classLawful ex {} 304 .kinder 23 = true := by decide
-- Day 248 is the last day the limit applies; day 249 is the first exempt day.
example : capApplies ex {} 248 = true ∧ capApplies ex {} 249 = false := by decide
-- An (a)(1) window that would run past the last day of school is not one "of the school year".
example : cs_a1 ex { migratoryAdjusted := true, selectedStart := some 300 } 310 = false := by decide
-- First exceeded August 26: apply by October 1. First exceeded October 15 (day 106): by day 136.
example : cs_e ex 56 = 92 ∧ cs_e ex 106 = 136 := by decide
-- 75,600 minutes on the calendar, 1,200 lost to a flood, all made up: complies.
example : complies { calendarMinutes := 75_600, calamityLost := 1_200, madeUp := 1_200 } = true := by
  decide
-- An (e)-exempt district that teaches on Memorial Day breaks (g): no exception reaches it.
example : complies
    ({ calendarMinutes := 80_000, adaUnder48005j := true, instructionOnMemorialDay := true } :
      OperationYear) = false := by decide
-- A calendar of 75,000 minutes with no waiver or approval does not.
example : complies { calendarMinutes := 75_000 } = false := by decide
-- An (e)-exempt district on a 43,200-minute calendar: (f) reaches it on neither reading.
#guard
  let y : OperationYear := { calendarMinutes := 43_200, adaUnder48005j := true }
  complies y && !op_f y && !op_fNet y && fundingAfterF 1_000_000 y == 1_000_000
-- A waived district that can reach 75,180 without Memorial Day and does not: no (g) approval.
#guard
  let y : OperationYear :=
    { calendarMinutes := 75_600, calamityLost := 1_000, makeupRoom := 700, safetyWaiver := 420 }
  !op_g2 y && !complies y
-- A waived district whose 75,300-minute calendar met its own minimum can get the (g) approval.
#guard
  let y : OperationYear := { calendarMinutes := 75_300, calamityLost := 1_000, safetyWaiver := 420 }
  op_g2 y && complies y
-- An (e)-exempt district short after a calamity has no Memorial Day instruction "required" of it.
#guard
  let y : OperationYear :=
    { calendarMinutes := 75_600, calamityLost := 1_000, adaUnder48005j := true }
  !op_g2 y && complies y
-- Day 0 = 1 July 2025. Day 130 is Saturday 8 November: (e) and (b) run to Monday, day 132.
#guard
  let closed := fun d => isWeekend ((date 2025 7 1).plus d)
  cs_e ex 100 == 130 && cs_eOn closed ex 100 == 132 &&
    !cs_b { selectedStart := some 100, noticeDay := some 132 } &&
    cs_bOn closed { selectedStart := some 100, noticeDay := some 132 } &&
    !cs_bOn closed { selectedStart := some 100, noticeDay := some 133 }
-- The same Monday notice keeps the (a)(1) window on the strict reading of (b).
#guard
  let closed := fun d => isWeekend ((date 2025 7 1).plus d)
  let dist : District :=
    { migratoryAdjusted := true, selectedStart := some 100, noticeDay := some 132 }
  !capAppliesStrict ex dist 130 closed && capAppliesStrict ex dist 130

namespace CaseLaw

/-- `op_f`, `fundingAfterF` (and `op_fNet`, `f_waiver_reading_open`). -/
def fRequirementWithWaiver : OpenQuestion where
  sections := [(.ED, "25.081"), (.ED, "25.0815")]
  question := "Under § 25.081(f), for a district with a § 25.0815 safety-training waiver, are the \
    minutes 'required under Subsection (a)' the full 75,600, or 75,600 less the waiver that (a) \
    itself excepts?"
  assumed := "The full 75,600 (`op_f`), not 75,600 less the waiver (`op_fNet`)."

/-- `fundingAfterF`. -/
def fProportionalFormula : OpenQuestion where
  sections := [(.ED, "25.081")]
  question := "§ 25.081(f) lets the commissioner 'proportionally reduce' funding for a short \
    calendar. Proportional to what?"
  assumed := "Funding times the calendar's minutes over 75,600 (`fundingAfterF`)."

/-- `op_g2`, `complies`, `g_only_when_makeup_falls_short`. -/
def gWouldBeRequired : OpenQuestion where
  sections := [(.ED, "25.081")]
  question := "When 'would' a district 'be required to provide student instruction on Memorial \
    Day' under § 25.081(g), second sentence?"
  assumed := "When the district is not exempt under (e), there is no (b) approval, the calendar \
    itself met the minimum the district is held to (75,600 minutes less any § 25.0815 waiver), \
    there were calamity closures, and all make-up possible on other days still leaves it short of \
    that minimum (`op_g2`)."

/-- `complies` (and `op_g2Narrow`, `g_amount_silent`). -/
def approvalExcusesYear : OpenQuestion where
  sections := [(.ED, "25.081")]
  question := "Does an approval of fewer minutes under § 25.081(b) or (g) excuse the year whatever \
    the shortfall, or only up to the minutes approved (for (g), one Memorial Day's worth)?"
  assumed := "It excuses the year whatever the minutes (`complies`), not only the Memorial Day \
    minutes (`op_g2Narrow`)."

/-- `cs_a1`. -/
def a1OnePeriod : OpenQuestion where
  sections := [(.ED, "25.112")]
  question := "Under § 25.112(a)(1), may a district select only one 12-week period a school year, \
    and must it lie within the school days of the year?"
  assumed := "One period, lying within the first to last day of school (`cs_a1`)."

/-- `cs_a2`, `capApplies`, `school_year_end_matters`. -/
def a2YearEnd : OpenQuestion where
  sections := [(.ED, "25.112")]
  question := "For 'the last 12 weeks of any school year' in § 25.112(a)(2), does the school year \
    end on the last day of school or at some later date?"
  assumed := "On the last day of school (`cs_a2` = `cs_a2School`), not a later year end \
    (`cs_a2YearEnd`)."

/-- `cs_d`, `capApplies`, `d_exception_start_silent`. -/
def dExceptionStart : OpenQuestion where
  sections := [(.ED, "25.112")]
  question := "Does a § 25.112(d) hardship exception cover the whole school year it is granted \
    for, including days before the grant, or only from the grant on?"
  assumed := "The whole school year (`cs_d`), not only from the grant (`cs_dFromGrant`)."

/-- `cs_e`, `e_deadline_within_year_for_other_districts`. -/
def eWindowDaysNotExceeding : OpenQuestion where
  sections := [(.ED, "25.112")]
  question := "For § 25.112(e)(2), is a school day in the (a)(1) or (a)(2) window, when the limit \
    'does not apply', a day the district 'exceeds the limit in Subsection (a)'?"
  assumed := "No: only days on which the limit applies count toward 'first school day the \
    district exceeds the limit' (`cs_e`)."

/-- `cs_bOn`, `cs_eOn` (against `cs_b`, `cs_e`). -/
def weekendExtension : OpenQuestion where
  sections := [(.ED, "25.112"), (.GV, "311.002"), (.GV, "311.014")]
  question := "Does Government Code § 311.014(b) extend the § 25.112(b) and (e) deadlines past a \
    Saturday, Sunday or legal holiday, including an (e) deadline that is October 1, a date the \
    text names rather than the end of a counted number of days?"
  assumed := "Yes, both, October 1 included (`cs_bOn`, `cs_eOn`)."

theorem fRequirementWithWaiver_settled : Settled fRequirementWithWaiver := sorry
theorem fProportionalFormula_settled : Settled fProportionalFormula := sorry
theorem gWouldBeRequired_settled : Settled gWouldBeRequired := sorry
theorem approvalExcusesYear_settled : Settled approvalExcusesYear := sorry
theorem a1OnePeriod_settled : Settled a1OnePeriod := sorry
theorem a2YearEnd_settled : Settled a2YearEnd := sorry
theorem dExceptionStart_settled : Settled dExceptionStart := sorry
theorem eWindowDaysNotExceeding_settled : Settled eWindowDaysNotExceeding := sorry
theorem weekendExtension_settled : Settled weekendExtension := sorry

end CaseLaw

end TxLaw.Rules.ED.ClassSizeAndOperatingMinutes
