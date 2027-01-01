import TxLaw.Rules.Core

/-!
# Texas Constitution: vote thresholds, the veto clock, and when laws take effect

Art. III §§ 5, 10, 39; art. IV § 14; art. XV § 3; art. XVII § 1; art. III § 2
read in for the sizes of the houses (31 and 150). Written from the official
text as downloaded (current through 2025): types, the text clause by clause,
and what follows from it.

Modelled: the fractions — two-thirds "of all the members elected" (art. XVII
§ 1(a), art. III § 39), "of the members present" (art. IV § 14, art. XV § 3),
"of each House" for a quorum (art. III § 10), four-fifths "of its membership"
(art. III § 5(c)); the order of business (art. III § 5(b)); the Governor's ten
days "(Sundays excepted)" and twenty days after adjournment (art. IV § 14); the
ninety-day rule (art. III § 39); notice and adoption of amendments (art. XVII
§ 1(b)–(c)).
Votes are whole members, so "two-thirds of 31" needs 21.

Stated as theorems, not settled quietly: art. IV § 14 measures the second
house's override by "the members of that House", the first house's by "the
members present" (`second_house_wording_matters`); no section says whether
vacancies count in "each House", "membership" or "members elected"
(`vacancies_move_the_quorum`); nor whether a return on the Sunday after the
tenth counted day is in time (`sunday_after_the_tenth_day`).

Recorded choices that drive results: a quorum (art. III § 10) is required for
the override and impeachment votes, which art. IV § 14 and art. XV § 3 do not
themselves say (`fewest_override_votes_house`, `fewest_convicting_votes`);
art. III § 5(b) days are counted as calendar days from day 1, and (b) is read
as exclusive (`mayActOnBill`).

Not modelled: art. III § 5(a); which matters are "emergency" ones; which
adjournments "prevent" a return (an input; the text does require the
adjournment to fall inside the ten days, and the model enforces that,
`late_adjournment_changes_nothing`); the explanatory statement,
Attorney General approval and publication rate of art. XVII § 1(b); election
procedure; what a "general appropriation act" is; the Appendix transition
notes; any practice or case law reading these words. This is a reading aid,
not legal advice.
-/

namespace TxLaw.Rules.CN.LegislativeVoteThresholds

/-! ## 1. Types -/

/-- The two houses. -/
inductive Chamber where
  | senate | house
  deriving DecidableEq, Repr

/-- Art. III § 2: "The Senate shall consist of thirty-one members. The House of
Representatives shall consist of 150 members." -/
def seats : Chamber → Nat
  | .senate => 31
  | .house => 150

/-- One house, on one vote. -/
structure Vote where
  /-- "all the members elected" (art. III § 39, art. XVII § 1(a)), "each House"
  (art. III § 10), "its membership" (art. III § 5(c)), "the members of that
  House" (art. IV § 14). **A choice:** one number for all of these; with no
  vacancies, art. III § 2's size (`vacancies_move_the_quorum`). -/
  members : Nat
  /-- "members present": art. III § 10, art. IV § 14, art. XV § 3. -/
  present : Nat
  /-- Members voting for the measure. -/
  yeas : Nat
  /-- Taken "by yeas and nays" and entered on the journal: art. III § 39,
  art. IV § 14, art. XVII § 1(a). -/
  yeasAndNays : Bool := true
  deriving DecidableEq, Repr

/-- A vote whose numbers can happen: no more yeas than present, no more present
than members. -/
def Vote.ok (v : Vote) : Bool := v.yeas ≤ v.present && v.present ≤ v.members

/-- A full house (art. III § 2), with `present` there and `yeas` for. -/
def full (c : Chamber) (present yeas : Nat) : Vote :=
  { members := seats c, present := present, yeas := yeas }

/-- Art. XVII § 1(a): "at any regular session, or at any special session when
the matter is included within the purposes for which the session is convened". -/
inductive Session where
  | regular
  /-- `true` when proposing amendments is within the purposes of the call. -/
  | special (withinCall : Bool)
  deriving DecidableEq, Repr

/-- Art. III § 5(b): the three parts of a regular session. -/
inductive Phase where
  | introduction | hearings | action
  deriving DecidableEq, Repr

/-- What the Governor did with a bill presented to him (art. IV § 14). -/
inductive GovAction where
  | signs
  /-- Returned "with his objections, to the House in which it originated", on that day. -/
  | returns (day : Day)
  /-- Filed "with his objections, in the office of the Secretary of State", with
  proclamation, on that day. -/
  | files (day : Day)
  | nothing
  deriving DecidableEq, Repr

/-- A bill presented to the Governor (art. IV § 14). -/
structure Presentment where
  /-- Day the bill was presented to the Governor. -/
  presented : Day
  /-- Day of the adjournment that matters to the twenty-day clauses. -/
  adjournment : Day := ⟨0⟩
  /-- "the Legislature, by its adjournment, prevent its return". The text does
  not say which adjournments prevent a return, so this is an input; but a return
  can only be prevented while it is still due "within ten days (Sundays
  excepted)", so it takes effect only with `adjournsWithinTenDays`. -/
  returnPrevented : Bool := false
  action : GovAction := .nothing
  deriving DecidableEq, Repr

/-- Art. XVII § 1(b): the days that matter to notice of a proposed amendment. -/
structure Notice where
  /-- "the date of the election". -/
  election : Day
  /-- "The first notice". -/
  firstNotice : Day
  /-- "the second notice". -/
  secondNotice : Day
  /-- When the county clerk posted the amendment "in a public place in the courthouse". -/
  posted : Day
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- "`num`/`den` of `whole`" is met by `part`: at least that fraction, so
`part * den ≥ whole * num`. Whole members only, so it rounds up. -/
def atLeastFraction (num den part whole : Nat) : Bool := num * whole ≤ den * part

theorem atLeastFraction_iff (n d p w : Nat) :
    atLeastFraction n d p w = true ↔ n * w ≤ d * p := by
  simp [atLeastFraction]

/-- "two-thirds of". -/
def twoThirds (part whole : Nat) : Bool := atLeastFraction 2 3 part whole

/-- "four-fifths of". -/
def fourFifths (part whole : Nat) : Bool := atLeastFraction 4 5 part whole

/-- Art. III § 10: "Two-thirds of each House shall constitute a quorum to do
business". -/
def art3_10 (v : Vote) : Bool := twoThirds v.present v.members

/-- Art. III § 5(b): day `d` (day 1 is the first) of a regular session: "the
first thirty days", "the succeeding thirty days", "the remainder".

**A choice:** the text does not say calendar or legislative days; these are
calendar days counted from day 1, so days 1–30, 31–60, and 61 on. Day 0 is not
a day of the session; it is given `.introduction` only to keep the function
total. -/
def art3_5b (d : Nat) : Phase :=
  if d ≤ 30 then .introduction else if d ≤ 60 then .hearings else .action

/-- Art. III § 5(c): "either House may determine its order of business by an
affirmative vote of four-fifths of its membership". -/
def art3_5c (v : Vote) : Bool := fourFifths v.yeas v.members

/-- Art. III § 5(b)–(c): may a house act on a bill (not an emergency matter) on
day `d` of a regular session? (b) says that during "the remainder of the
session" the Legislature "shall act upon" pending bills; (c) lets four-fifths of
the membership order business otherwise.

**A choice:** (b) is read as exclusive — the first sixty days "shall be
devoted to" other work, so a bill is not acted on before day 61 without a (c)
vote. (b) does not say "only"; on a permissive reading every day would be
`true`. -/
def mayActOnBill (d : Nat) (orderVote : Vote) : Bool :=
  art3_5b d == .action || art3_5c orderVote

/-- Art. III § 39: "a vote of two-thirds of all the members elected to each
House ... taken by yeas and nays". -/
def art3_39vote (house senate : Vote) : Bool :=
  twoThirds house.yeas house.members && twoThirds senate.yeas senate.members
    && house.yeasAndNays && senate.yeasAndNays

/-- Art. III § 39: may a law be in force on `day`? "No law ..., except the
general appropriation act, shall take effect or go into force until ninety days
after the adjournment", "unless the Legislature shall, by" the § 39 vote,
"otherwise direct" (here: direct a day).

"Until ninety days after the adjournment" means ninety whole days after the day
of adjournment, so the first day in force is `adjournment.plus 91`, not the
ninetieth day (*Halbert v. San Saba Springs*, 34 S.W. 639 (Tex. 1896); see
`CaseLaw.firstDayInForce_ruling`). -/
def art3_39 (gaa : Bool) (adjournment : Day) (directed : Option Day)
    (house senate : Vote) (day : Day) : Bool :=
  gaa || adjournment.plus 91 ≤ day
    || (art3_39vote house senate && match directed with
        | some d => d ≤ day
        | none => false)

/-- The next day after `d` that is not a Sunday. -/
def nextNonSunday (d : Day) : Day := if isSunday (d.plus 1) then d.plus 2 else d.plus 1

/-- The `n`th day after `p`, Sundays not counted. -/
def nthNonSundayAfter (p : Day) : Nat → Day
  | 0 => p
  | n + 1 => nextNonSunday (nthNonSundayAfter p n)

/-- How many of the `n` days after `p` are not Sundays. -/
def nonSundaysIn (p : Day) : Nat → Nat
  | 0 => 0
  | n + 1 => nonSundaysIn p n + if isSunday (p.plus (n + 1)) then 0 else 1

/-- Art. IV § 14: the last day of "ten days (Sundays excepted) after it shall
have been presented to him". The day of presentation is not counted ("after"). -/
def vetoDeadline (presented : Day) : Day := nthNonSundayAfter presented 10

/-- Art. IV § 14: a return "within ten days (Sundays excepted)". **A choice:** a
return on a Sunday that follows the tenth counted day is late; counting only
non-Sundays would let it in (`sunday_after_the_tenth_day`). -/
def art4_14_tenDays (presented returned : Day) : Bool :=
  presented ≤ returned && returned ≤ vetoDeadline presented

/-- The other reading of "ten days (Sundays excepted)": no more than ten
non-Sundays have passed. -/
def tenDaysByCount (presented returned : Day) : Bool :=
  presented ≤ returned && nonSundaysIn presented (daysBetween presented returned) ≤ 10

/-- Art. IV § 14: "within twenty days after such adjournment". Calendar days;
Sundays are not excepted here. **A choice:** a filing on the day of adjournment
itself is counted as in time. -/
def art4_14_twentyDays (adjournment filed : Day) : Bool :=
  adjournment ≤ filed && filed ≤ adjournment.plus 20

/-- Art. IV § 14: an adjournment can "prevent its return" only while the return
is still due "within ten days (Sundays excepted)": on or after presentation and
before the last of the ten days. **A choice:** an adjournment on the tenth
counted day itself is treated as too late, matching the items clause's
"ten days (Sundays excepted) prior to adjournment" (`art4_14_itemsTwentyDays`). -/
def adjournsWithinTenDays (b : Presentment) : Bool :=
  b.presented ≤ b.adjournment && b.adjournment < vetoDeadline b.presented

/-- Art. IV § 14: "the Legislature, by its adjournment, prevent its return" —
the input `returnPrevented`, honoured only for an adjournment within the ten
days. -/
def prevented (b : Presentment) : Bool := b.returnPrevented && adjournsWithinTenDays b

/-- Art. IV § 14: does the bill become law without a vote to override?
- signed: "If he approve he shall sign it";
- not returned within ten days: "the same shall be a law, in like manner as if
  he had signed it";
- return prevented by adjournment: "it shall be a law, unless he shall file the
  same ... within twenty days after such adjournment".

A return made within the ten days and before the Legislature adjourned was not
prevented by the later adjournment, so the bill was "returned by the Governor
with his objections" and does not become law here.

**A choice:** where return is prevented, a "return" dated after the adjournment is
treated as no action; and where return is possible, filing with the Secretary of
State is not a return.

**A choice:** a return dated the day of adjournment itself is counted as made
before the house adjourned (a `Day` cannot order the two). -/
def art4_14_law (b : Presentment) : Bool :=
  match b.action with
  | .signs => true
  | .returns d => !art4_14_tenDays b.presented d || (prevented b && decide (b.adjournment < d))
  | .files d => !prevented b || !art4_14_twentyDays b.adjournment d
  | .nothing => true

/-- Art. IV § 14, the originating house: "two-thirds of the members present
agree to pass the bill", by yeas and nays.

**A choice:** a quorum under art. III § 10 ("Two-thirds of each House shall
constitute a quorum to do business") is also required; art. IV § 14 does not
say so. -/
def art4_14_firstHouse (v : Vote) : Bool :=
  art3_10 v && twoThirds v.yeas v.present && v.yeasAndNays

/-- Art. IV § 14, the other house, as written: "approved by two-thirds of the
members of that House".

**A choice:** read literally as all members of that House, not those present;
see `second_house_wording_matters`. A quorum (art. III § 10) is also required,
which art. IV § 14 does not say (here it follows anyway from the yeas). -/
def art4_14_secondHouse (v : Vote) : Bool :=
  art3_10 v && twoThirds v.yeas v.members && v.yeasAndNays

/-- Art. IV § 14, items of appropriation: "approved by two-thirds of the members
present of each House". The sentence does not require yeas and nays.

**A choice:** a quorum under art. III § 10 is also required in each house;
art. IV § 14 does not say so. -/
def art4_14_items (house senate : Vote) : Bool :=
  art3_10 house && twoThirds house.yeas house.present
    && art3_10 senate && twoThirds senate.yeas senate.present

/-- Art. IV § 14, items: the Governor has "twenty days from such adjournment"
when the bill, "not having been presented to the Governor ten days (Sundays
excepted) prior to adjournment", is "in the hands of the Governor at the time
of adjournment". Two conditions: the ten days had not run out by adjournment,
and `inHands` — the bill was still with him, not yet acted on, at
adjournment. -/
def art4_14_itemsTwentyDays (presented adjournment : Day) (inHands : Bool) : Bool :=
  presented ≤ adjournment && adjournment < vetoDeadline presented && inHands

/-- Art. XV § 3: "no person shall be convicted without the concurrence of
two-thirds of the Senators present".

**A choice:** a quorum under art. III § 10 is also required of the Senate
sitting as a Court of Impeachment; art. XV § 3 does not say so. -/
def art15_3 (senate : Vote) : Bool := art3_10 senate && twoThirds senate.yeas senate.present

/-- Art. XVII § 1(a): a regular session, or a special session whose call
includes the matter. -/
def art17_1a_session : Session → Bool
  | .regular => true
  | .special withinCall => withinCall

/-- Art. XVII § 1(a): "approved by a vote of two-thirds of all the members
elected to each House, entered by yeas and nays on the journals". -/
def art17_1a (s : Session) (house senate : Vote) : Bool :=
  art17_1a_session s && twoThirds house.yeas house.members
    && twoThirds senate.yeas senate.members && house.yeasAndNays && senate.yeasAndNays

/-- Art. XVII § 1(b): "The first notice shall be published not more than 60
days nor less than 50 days before the date of the election". -/
def art17_1b_first (n : Notice) : Bool :=
  n.firstNotice.plus 50 ≤ n.election && n.election ≤ n.firstNotice.plus 60

/-- Art. XVII § 1(b): "the second notice shall be published on the same day in
the succeeding week". -/
def art17_1b_second (n : Notice) : Bool := n.secondNotice == n.firstNotice.plus 7

/-- Art. XVII § 1(b): the county clerk posts "at least 30 days prior to the
election". -/
def art17_1b_posting (n : Notice) : Bool := n.posted.plus 30 ≤ n.election

/-- Art. XVII § 1(c): "a majority of the votes cast have been cast in favor". -/
def art17_1c (yes no : Nat) : Bool := yes + no < 2 * yes

/-! ## 3. Statements and proofs -/

/-- Every section read for this block. -/
def cites : List (Code × String) :=
  [(.CN, "17.1"), (.CN, "4.14"), (.CN, "3.39"), (.CN, "3.10"), (.CN, "15.3"),
   (.CN, "3.5"), (.CN, "3.2")]

#guard citesExist cites

/-- Exact counts for a full House (150) and Senate (31): two-thirds of all
members elected (art. XVII § 1(a), art. III § 39) is 100 and 21; a quorum
(art. III § 10) is 100 and 21 present; four-fifths of the membership
(art. III § 5(c)) is 120 and 25. -/
theorem counts_for_150_and_31 (y p : Nat) :
    (twoThirds y (seats .house) = true ↔ 100 ≤ y) ∧
    (twoThirds y (seats .senate) = true ↔ 21 ≤ y) ∧
    (art3_10 (full .house p y) = true ↔ 100 ≤ p) ∧
    (art3_10 (full .senate p y) = true ↔ 21 ≤ p) ∧
    (fourFifths y (seats .house) = true ↔ 120 ≤ y) ∧
    (fourFifths y (seats .senate) = true ↔ 25 ≤ y) := by
  simp only [art3_10, full, twoThirds, fourFifths, atLeastFraction_iff, seats]
  omega

/-- Four-fifths of the membership is never easier than two-thirds of it, and
100 representatives meet two-thirds but not four-fifths. -/
theorem four_fifths_is_stricter (y m : Nat) :
    (fourFifths y m = true → twoThirds y m = true) ∧
    (twoThirds 100 150 = true ∧ fourFifths 100 150 = false) := by
  refine ⟨?_, by decide⟩
  simp [fourFifths, twoThirds, atLeastFraction]
  omega

/-! ### "Members present" against "members elected" -/

/-- "Of all the members elected" is never easier to meet than "of the members
present": a vote that meets the first meets the second. -/
theorem elected_never_easier (v : Vote) (h : v.ok = true)
    (he : twoThirds v.yeas v.members = true) : twoThirds v.yeas v.present = true := by
  simp [Vote.ok, twoThirds, atLeastFraction] at *
  omega

/-- At a bare quorum, 67 representatives can override a veto in the
originating house (art. IV § 14), and no fewer can; proposing an amendment
takes 100. The lower bound of 67 rests on the choice to require an art. III
§ 10 quorum for the override vote (`art4_14_firstHouse`); art. IV § 14 alone
sets no minimum attendance. -/
theorem fewest_override_votes_house :
    (∀ v : Vote, v.members = 150 → v.ok = true →
      art4_14_firstHouse v = true → 67 ≤ v.yeas) ∧
    art4_14_firstHouse (full .house 100 67) = true ∧
    art17_1a .regular (full .house 100 67) (full .senate 31 31) = false := by
  refine ⟨?_, by decide, by decide⟩
  intro v hm hok h
  simp [Vote.ok, art4_14_firstHouse, art3_10, twoThirds, atLeastFraction, hm] at *
  omega

/-- At a bare quorum of the Senate, 14 senators can convict on impeachment
(art. XV § 3), and no fewer can; proposing an amendment takes 21. The lower
bound of 14 rests on the choice to require an art. III § 10 quorum of the
Court of Impeachment (`art15_3`); art. XV § 3 alone sets no minimum
attendance. -/
theorem fewest_convicting_votes :
    (∀ v : Vote, v.members = 31 → v.ok = true → art15_3 v = true → 14 ≤ v.yeas) ∧
    art15_3 (full .senate 21 14) = true ∧
    art17_1a .regular (full .house 150 150) (full .senate 21 14) = false := by
  refine ⟨?_, by decide, by decide⟩
  intro v hm hok h
  simp [Vote.ok, art15_3, art3_10, twoThirds, atLeastFraction, hm] at *
  omega

/-- **Art. IV § 14 words the two override votes differently.** The originating
house needs "two-thirds of the members present"; the other house, as written,
"two-thirds of the members of that House". The items clause says "members
present of each House". A Senate of 31 with 21 present and 14 for meets the
first standard and not the second. The section does not say whether the
different words mean different things. -/
theorem second_house_wording_matters :
    art4_14_firstHouse (full .senate 21 14) = true ∧
    art4_14_secondHouse (full .senate 21 14) = false ∧
    art4_14_items (full .house 150 100) (full .senate 21 14) = true := by decide

/-- **Vacancies are not addressed.** With three House seats vacant, 98 present
is two-thirds of the 147 members serving but not of the 150 seats of art. III
§ 2. Art. III § 10 says "two-thirds of each House", and does not say which. -/
theorem vacancies_move_the_quorum :
    art3_10 { members := 147, present := 98, yeas := 0 } = true ∧
    art3_10 (full .house 98 0) = false := by decide

/-! ### The veto clock -/

theorem isSunday_shift (d : Day) (q : Nat) : isSunday (d.plus (7 * q)) = isSunday d := by
  have h : (d.n + 7 * q + 2) % 7 = (d.n + 2) % 7 := by omega
  simp only [isSunday, Day.weekday, Day.plus, h]

theorem plus_comm (d : Day) (a b : Nat) : (d.plus a).plus b = (d.plus b).plus a :=
  congrArg LawCore.Day.mk (by simp only [Day.plus]; omega)

theorem nth_shift (p : Day) (q n : Nat) :
    nthNonSundayAfter (p.plus (7 * q)) n = (nthNonSundayAfter p n).plus (7 * q) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [nthNonSundayAfter, ih, nextNonSunday]
    rw [plus_comm _ (7 * q) 1, plus_comm _ (7 * q) 2, isSunday_shift]
    split <;> rfl

theorem count_shift (p : Day) (q n : Nat) :
    nonSundaysIn (p.plus (7 * q)) n = nonSundaysIn p n := by
  induction n with
  | zero => rfl
  | succ n ih => simp only [nonSundaysIn, ih]; rw [plus_comm, isSunday_shift]

/-- Write any day as one of seven days in a row plus whole weeks. -/
theorem by_week (p : Day) : ∃ r q, r < 7 ∧ p = Day.plus ⟨r⟩ (7 * q) :=
  ⟨p.n % 7, p.n / 7, Nat.mod_lt _ (by decide),
    congrArg LawCore.Day.mk (Nat.mod_add_div p.n 7).symm⟩

/-- Ten days with Sundays excepted always run out 11 or 12 calendar days after
presentation, depending on the weekday. -/
theorem veto_deadline_11_or_12 (p : Day) :
    vetoDeadline p = p.plus 11 ∨ vetoDeadline p = p.plus 12 := by
  obtain ⟨r, q, hr, rfl⟩ := by_week p
  have base : ∀ r, r < 7 →
      (vetoDeadline ⟨r⟩ = Day.plus ⟨r⟩ 11 ∨ vetoDeadline ⟨r⟩ = Day.plus ⟨r⟩ 12) := by decide
  unfold vetoDeadline at *
  rw [nth_shift, plus_comm _ (7 * q) 11, plus_comm _ (7 * q) 12]
  exact (base r hr).imp (congrArg fun x : Day => x.plus (7 * q))
    (congrArg fun x : Day => x.plus (7 * q))

/-- The deadline computed two ways agrees: stepping to the tenth non-Sunday
lands on a day by which exactly ten non-Sundays have passed, and that day is
never a Sunday. -/
theorem veto_deadline_two_ways (p : Day) :
    nonSundaysIn p (daysBetween p (vetoDeadline p)) = 10 ∧ isSunday (vetoDeadline p) = false := by
  obtain ⟨r, q, hr, rfl⟩ := by_week p
  have base : ∀ r, r < 7 → (nonSundaysIn ⟨r⟩ (daysBetween ⟨r⟩ (vetoDeadline ⟨r⟩)) = 10 ∧
      isSunday (vetoDeadline ⟨r⟩) = false) := by
    decide
  obtain ⟨h1, h2⟩ := base r hr
  unfold vetoDeadline at *
  rw [nth_shift, count_shift, isSunday_shift]
  have h : daysBetween (Day.plus ⟨r⟩ (7 * q)) ((nthNonSundayAfter ⟨r⟩ 10).plus (7 * q))
      = daysBetween ⟨r⟩ (nthNonSundayAfter ⟨r⟩ 10) := by
    simp only [daysBetween, Day.plus]; omega
  rw [h]
  exact ⟨h1, h2⟩

/-- A return 11 days after presentation is always in time; one 13 days after
never is. -/
theorem eleven_safe_thirteen_late (p : Day) :
    art4_14_tenDays p (p.plus 11) = true ∧ art4_14_tenDays p (p.plus 13) = false := by
  rcases veto_deadline_11_or_12 p with h | h <;>
    simp [art4_14_tenDays, h, Day.le_def, Day.plus]

/-- **Whether the Sunday after the tenth day counts is not said.** A bill
presented on Tuesday, 3 June 2025: the tenth non-Sunday is 14 June, a Saturday.
Returned on Sunday, 15 June, it is late if the ten days end on the 14th, but
only ten non-Sundays have passed. -/
theorem sunday_after_the_tenth_day :
    vetoDeadline (date 2025 6 3) = date 2025 6 14 ∧ isSunday (date 2025 6 15) = true ∧
    art4_14_tenDays (date 2025 6 3) (date 2025 6 15) = false ∧
    tenDaysByCount (date 2025 6 3) (date 2025 6 15) = true := by decide

/-- For items of appropriation: a bill still in the Governor's hands and
presented 10 or fewer days before adjournment always gets the twenty days after
it; one presented 13 or more days before never does, nor does one no longer in
his hands. -/
theorem item_window_by_days (p a : Day) (inHands : Bool) :
    (p ≤ a → a ≤ p.plus 10 → art4_14_itemsTwentyDays p a true = true) ∧
    (p.plus 13 ≤ a → art4_14_itemsTwentyDays p a inHands = false) ∧
    art4_14_itemsTwentyDays p a false = false := by
  rcases veto_deadline_11_or_12 p with h | h <;>
    simp [art4_14_itemsTwentyDays, h, Day.le_def, Day.lt_def, Day.plus] <;> omega

/-- An adjournment that comes only after the ten days have run cannot "prevent"
a return that was already due: the outcome is the same as if nothing were
prevented, so a bill that had become law stays law. -/
theorem late_adjournment_changes_nothing (b : Presentment)
    (h : vetoDeadline b.presented ≤ b.adjournment) :
    art4_14_law b = art4_14_law { b with returnPrevented := false } := by
  have not_lt : ∀ x y : Day, x ≤ y → ¬ y < x := fun _ _ h => Nat.not_lt.mpr h
  have hp : prevented b = false := by
    simp [prevented, adjournsWithinTenDays, not_lt _ _ h]
  have hq : prevented { b with returnPrevented := false } = false := by
    simp [prevented]
  unfold art4_14_law
  rw [hp, hq]

-- Presented on Monday, 2 June 2025 and returned on 12 June: no law. On 16 June: law.
example : art4_14_law { presented := date 2025 6 2, action := .returns (date 2025 6 12) }
    = false := by decide
example : art4_14_law { presented := date 2025 6 2, action := .returns (date 2025 6 16) }
    = true := by decide
-- Return prevented by an adjournment on 7 June; filed on 27 June: no law. 28 June: law.
example : art4_14_law ⟨date 2025 6 2, date 2025 6 7, true, .files (date 2025 6 27)⟩ = false := by
  decide
example : art4_14_law ⟨date 2025 6 2, date 2025 6 7, true, .files (date 2025 6 28)⟩ = true := by
  decide
-- Returned on 4 June, before the adjournment of 7 June could prevent it: no law. So too a
-- return on the day of adjournment. A "return" on 9 June, after it, is no action: law.
#guard art4_14_law ⟨date 2025 6 2, date 2025 6 7, true, .returns (date 2025 6 4)⟩ = false
#guard art4_14_law ⟨date 2025 6 2, date 2025 6 7, true, .returns (date 2025 6 7)⟩ = false
#guard art4_14_law ⟨date 2025 6 2, date 2025 6 7, true, .returns (date 2025 6 9)⟩ = true
-- Adjournment on 10 September, long after the ten days ran out on 13 June: the bill was
-- already law, and a "prevented" flag and a filing on 20 September do not undo that.
example : art4_14_law ⟨date 2025 6 2, date 2025 9 10, true, .files (date 2025 9 20)⟩ = true := by
  decide

/-! ### When laws take effect -/

/-- Art. III § 39 never takes back permission: a law that may be in force on one
day may be in force on every later day. -/
theorem art3_39_monotone (gaa : Bool) (a : Day) (dir : Option Day) (h s : Vote) (d e : Day)
    (hde : d ≤ e) (hd : art3_39 gaa a dir h s d = true) : art3_39 gaa a dir h s e = true := by
  revert hd
  unfold art3_39
  cases gaa <;> cases art3_39vote h s <;> cases dir <;>
    simp [Day.le_def] at * <;> omega

/-- 99 representatives cannot give a law immediate effect: it waits for the
ninety days, which after an adjournment on 2 June 2025 end before 1 September.
100 can. -/
theorem immediate_effect_needs_100 :
    art3_39 false (date 2025 6 2) (some (date 2025 6 2)) (full .house 150 99) (full .senate 31 31)
      (date 2025 6 3) = false ∧
    art3_39 false (date 2025 6 2) (some (date 2025 6 2)) (full .house 150 100) (full .senate 31 31)
      (date 2025 6 3) = true ∧
    art3_39 false (date 2025 6 2) none (full .house 150 0) (full .senate 31 0)
      (date 2025 9 1) = true := by decide

/-! ### Amending the Constitution -/

/-- If the first notice is in its window and the second follows a week later,
the second falls 43 to 53 days before the election. -/
theorem second_notice_window (n : Notice) (h1 : art17_1b_first n = true)
    (h2 : art17_1b_second n = true) :
    n.secondNotice.plus 43 ≤ n.election ∧ n.election ≤ n.secondNotice.plus 53 := by
  simp only [art17_1b_first, art17_1b_second, Bool.and_eq_true, decide_eq_true_eq,
    beq_iff_eq] at *
  rw [h2]
  simp only [Day.le_def, Day.plus] at *
  omega

/-- A majority of the votes cast means more for than against; a tie fails. -/
theorem majority_iff_more_for (yes no : Nat) : art17_1c yes no = true ↔ no < yes := by
  simp [art17_1c]
  omega

-- A special session can propose an amendment only if it is within the call.
example : art17_1a (.special false) (full .house 150 150) (full .senate 31 31) = false := by decide
example : art17_1a (.special true) (full .house 150 100) (full .senate 31 21) = true := by decide

/-! ### Order of business -/

-- Day 45 of a regular session: committee hearings, so a bill waits unless 120 vote to reorder.
example : mayActOnBill 45 (full .house 150 119) = false := by decide
example : mayActOnBill 45 (full .house 150 120) = true := by decide
example : mayActOnBill 61 (full .house 150 0) = true := by decide

namespace CaseLaw

/-- `Vote.members`, `art3_10`, `art3_5c`, `art3_39vote`, `art17_1a`,
`art4_14_secondHouse` (`vacancies_move_the_quorum`). -/
def whoCountsAsAMember : OpenQuestion where
  sections := [(.CN, "3.2"), (.CN, "3.10"), (.CN, "3.5"), (.CN, "3.39"), (.CN, "4.14"),
    (.CN, "17.1")]
  question := "Do \"each House\" (art. III § 10), \"its membership\" (art. III § 5(c)), \
    \"all the members elected\" (art. III § 39, art. XVII § 1(a)) and \"the members of \
    that House\" (art. IV § 14) all mean the same number, and does it shrink when seats \
    are vacant?"
  assumed := "One number (`Vote.members`) for all of them, which with no vacancies is the \
    art. III § 2 size, 31 or 150 (`seats`, `full`)."

/-- `art4_14_firstHouse`, `art4_14_items`, `art15_3` (`fewest_override_votes_house`,
`fewest_convicting_votes`). -/
def quorumForOverrideAndImpeachment : OpenQuestion where
  sections := [(.CN, "3.10"), (.CN, "4.14"), (.CN, "15.3")]
  question := "Must an art. III § 10 quorum (two-thirds of each House) be present for a \
    veto override or item override by \"two-thirds of the members present\" (art. IV § 14) \
    and for a conviction by \"two-thirds of the Senators present\" (art. XV § 3), which do \
    not themselves say so?"
  assumed := "Yes: `art4_14_firstHouse`, `art4_14_secondHouse`, `art4_14_items` and \
    `art15_3` all require `art3_10`."

/-- `art4_14_secondHouse` (`second_house_wording_matters`). -/
def secondHouseOverrideBase : OpenQuestion where
  sections := [(.CN, "4.14")]
  question := "In art. IV § 14, is the other house's override, \"approved by two-thirds of \
    the members of that House\", two-thirds of all its members or, like the originating \
    house, two-thirds of the members present?"
  assumed := "Two-thirds of all members of that House (`art4_14_secondHouse` uses \
    `Vote.members`)."

/-- `art3_5b`, `mayActOnBill`. -/
def sessionDaysCounted : OpenQuestion where
  sections := [(.CN, "3.5")]
  question := "In art. III § 5(b), are \"the first thirty days\" and \"the succeeding \
    thirty days\" of a regular session calendar days or legislative days, and from which \
    day are they counted?"
  assumed := "Calendar days counted from day 1 of the session: days 1-30 introduction, \
    31-60 hearings, 61 on action (`art3_5b`)."

/-- `mayActOnBill`. -/
def phasesAreExclusive : OpenQuestion where
  sections := [(.CN, "3.5")]
  question := "Does art. III § 5(b) forbid a house to act on (pass) a non-emergency bill \
    during the first sixty days unless four-fifths of its membership vote otherwise under \
    § 5(c), although (b) does not say \"only\"?"
  assumed := "Yes: before day 61 a bill may be acted on only with an `art3_5c` vote \
    (`mayActOnBill`)."

/-- `art3_39`, `immediate_effect_needs_100`. -/
def firstDayInForce : OpenQuestion where
  sections := [(.CN, "3.39")]
  question := "Under art. III § 39, \"until ninety days after the adjournment\", is a law \
    first in force on the ninetieth day after adjournment or on the ninety-first?"
  assumed := "The ninety-first: in force from `adjournment.plus 91` (`art3_39`)."

/-- `art4_14_tenDays` (`sunday_after_the_tenth_day`). -/
def sundayAfterTenthDay : OpenQuestion where
  sections := [(.CN, "4.14")]
  question := "Under art. IV § 14, \"within ten days (Sundays excepted)\", is a return \
    made on a Sunday that falls right after the tenth counted day in time?"
  assumed := "No: the deadline is the tenth non-Sunday after presentation, and anything \
    later is late (`art4_14_tenDays`, `vetoDeadline`), not the count-only reading \
    `tenDaysByCount`."

/-- `art4_14_twentyDays`. -/
def twentyDaysWindow : OpenQuestion where
  sections := [(.CN, "4.14")]
  question := "Under art. IV § 14, \"within twenty days after such adjournment\", are the \
    twenty days calendar days (Sundays included), and is a filing on the day of \
    adjournment itself in time?"
  assumed := "Calendar days, and yes: filed on any day from adjournment to adjournment + 20 \
    (`art4_14_twentyDays`)."

/-- `adjournsWithinTenDays`, `prevented`, `art4_14_law`. -/
def adjournmentOnTenthDay : OpenQuestion where
  sections := [(.CN, "4.14")]
  question := "Under art. IV § 14, can an adjournment on the tenth counted day after \
    presentation \"prevent its return\", so that the Governor gets twenty days after \
    adjournment to file his objections?"
  assumed := "No: an adjournment prevents a return only if it falls on or after \
    presentation and before the tenth counted day (`adjournsWithinTenDays`), matching the \
    items clause's \"ten days (Sundays excepted) prior to adjournment\"."

/-- `art4_14_law`. -/
def wrongFormOfVeto : OpenQuestion where
  sections := [(.CN, "4.14")]
  question := "Under art. IV § 14, what is the effect of a veto in the wrong form: a \
    return to the originating house when adjournment has prevented return, or a filing \
    with the Secretary of State when a return was possible?"
  assumed := "Neither is a veto: where return is prevented a return made after the \
    adjournment counts as no action, and where return is possible a filing is not a \
    return, so the bill becomes law (`art4_14_law`)."

/-- `art4_14_law`. -/
def returnOnAdjournmentDay : OpenQuestion where
  sections := [(.CN, "4.14")]
  question := "Under art. IV § 14, is a veto returned to the originating house on the day \
    the Legislature adjourns within the ten days a completed return, or did the \
    adjournment \"prevent its return\"?"
  assumed := "A completed return: a return dated on or before the day of adjournment counts, \
    so the bill is not law without an override (`art4_14_law`)."

theorem whoCountsAsAMember_settled : Settled whoCountsAsAMember := sorry

def quorumForOverrideAndImpeachment_statute : StatuteAnswer quorumForOverrideAndImpeachment where
  citation := "Tex. Const. art. III, § 10"
  code := .CN
  sect := "3.10"
  words := "Two-thirds of each House shall constitute a quorum to do business"
  holding := "Yes. Reconsidering and passing a vetoed bill or item, and the Senate's vote to convict, \
    are business of a House, and a smaller number may only adjourn and compel attendance. The \
    'members present' and 'Senators present' clauses of art. IV § 14 and art. XV § 3 set the \
    fraction, not the attendance needed to act. The Senate sitting as a Court of Impeachment \
    is still the Senate (see also Gov't Code § 665.026, which requires each member to attend)."
  changed := false

theorem secondHouseOverrideBase_settled : Settled secondHouseOverrideBase := sorry
theorem sessionDaysCounted_settled : Settled sessionDaysCounted := sorry
theorem phasesAreExclusive_settled : Settled phasesAreExclusive := sorry
/-- Halbert: asked whether a repealed article was still in force on 29 June 1885,
ninety days after adjournment, the Supreme Court answered that it was, and that
the repealing act took effect on 30 June. -/
def firstDayInForce_ruling : Ruling firstDayInForce where
  citation := "Halbert v. San Saba Springs Land & Live Stock Ass'n, 34 S.W. 639 (Tex. 1896)"
  opinion := 3956367
  court := .highest
  words := "the day of adjournment of the Legislature and the day that the law shall take \
    effect would be likewise excluded in the computation of time prescribed by the \
    constitution; that is, ninety full days must expire between the adjournment of the \
    Legislature and the taking effect of the law."
  holding := "A law waiting out art. III § 39 is first in force on the ninety-first day after \
    adjournment: ninety full days must pass, neither the day of adjournment nor the day of \
    taking effect counted among them."
  changed := false
  currency := "§ 39 was amended on 2 November 1999, after the opinion, which quoted the 1876 \
    text with its emergency exception. The words construed, \"shall take effect or go into \
    force until ninety days after the adjournment of the session at which it was enacted\", \
    are unchanged."
theorem sundayAfterTenthDay_settled : Settled sundayAfterTenthDay := sorry
theorem twentyDaysWindow_settled : Settled twentyDaysWindow := sorry
theorem adjournmentOnTenthDay_settled : Settled adjournmentOnTenthDay := sorry
theorem wrongFormOfVeto_settled : Settled wrongFormOfVeto := sorry
theorem returnOnAdjournmentDay_settled : Settled returnOnAdjournmentDay := sorry

end CaseLaw

end TxLaw.Rules.CN.LegislativeVoteThresholds
