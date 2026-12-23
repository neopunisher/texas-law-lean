import TxLaw.Rules.Core

/-!
# Special District Local Laws Code §§ 7887.0103, .0201, .0202:
# a utility district's board, its staggered terms, and its temporary directors

These three sections are boilerplate: the same sentences, with the chapter
number changed, stand in hundreds of district chapters. This file reads them
once, in chapter 7887, from the official text as downloaded (current through
2025), with the two Water Code sections they lean on (§§ 49.102 and 49.103).

The usual three parts: types, the text clause by clause, statements and proofs.
Dates are `Day`s (`date 2019 6 7`). Initial terms of office are counted in months, May to
November taken as six.

Places where the words leave something open are stated as theorems, not
settled quietly: § 7887.0202(a) has no closing date though the term in (b)(2)
runs from the Act's effective date (`a_stays_open_after_b_has_run`); nothing
says what happens when two petitions both qualify
(`two_petitions_can_both_qualify`); nothing limits how often a slate is
reappointed (`no_limit_on_reappointment`); § 7887.0201(a) says "elected" of a
board that § 7887.0202 fills by appointment
(`temporary_board_is_not_a_board_of_elected_directors`); § 7887.0201(b)
excepts only § 7887.0202 from "four-year terms", yet a staggered first board
has some term shorter than four years (`staggered_first_board_has_a_shorter_term`);
and the chapter does not say how five seats divide between the two election
years (`splits_the_text_allows`). Most of these are settled by reading the
sections together and with Water Code § 49.102(h); none is announced here as
an error. Every cross-reference in chapter 7887's three sections resolves;
three sister chapters with similar boilerplate point at a section that is not
in the code (`sisterDangling`).

Not modelled: who may be a director (Water Code § 49.052) and how a director
qualifies; municipal consent before the election (§ 7887.0104); how
the election is called, noticed and canvassed, and what follows if the voters
reject the district (Water Code § 49.102(a)–(g)); vacancies and a failed
election (Water Code § 49.105); a district whose directors' election is moved
to another date by statute (Water Code § 49.103(b)); holding over after a term
ends (Tex. Const. art. XVI, § 17); how long the commission may take to act on
a petition; the anniversary of a 29 February. This is a reading aid, not legal
advice.
-/

namespace TxLaw.Rules.SD.MudBoardAndDirectors

/-! ## 1. Types -/

/-- "The fourth anniversary" of a date (§ 7887.0202(b)(2), (c)(2)): the same
month and day, four years later. -/
def fourthAnniversary (d : Day) : Day := plusYears d 4

/-- The district, as § 7887.0202 sees it. -/
structure District where
  /-- "The effective date of the Act enacting this chapter" ((a), (b)(2)). The
  section does not give the date; for chapter 7887 the source note gives
  June 7, 2019. -/
  effective : Day
  /-- "The assessed value of the real property in the district", in cents
  ((a), (d)). The text does not say as of what date or on which roll. -/
  assessedReal : Cents
  /-- "The date permanent directors are elected under Section 7887.0103", once
  they have been ((b)(1), (c)(1)). **A choice:** this is the election day.
  Under Water Code § 49.102(d), (g) the temporary board canvasses the returns
  and declares the winners elected "at the earliest practicable time", which
  may be later; the text does not say which date (1) means. -/
  elected : Option Day := none
  deriving DecidableEq, Repr

/-- A petition to the commission under § 7887.0202(a) or (d). -/
structure Petition where
  /-- The day the petition is submitted. **A choice:** the appointment is
  dated the same day; the text sets no time for the commission to act. -/
  submitted : Day
  /-- Assessed value of the real property in the district owned by "the owner
  or owners" who submit the petition, in cents. -/
  ownersValue : Cents
  /-- How many persons the petition names; the text speaks of "the five
  persons named in the petition". -/
  named : Nat := 5
  /-- A label for which persons are named, used only to tell two slates apart. -/
  slate : Nat := 0
  deriving DecidableEq, Repr

/-- Who sits on the board at a given moment (§ 7887.0201(a)). -/
structure Board where
  /-- Directors who hold office by election. -/
  elected : Nat := 0
  /-- Directors who hold office by appointment (§ 7887.0202(a), (d)). -/
  appointed : Nat := 0
  deriving DecidableEq, Repr

/-- The two uniform election dates of a year. Election Code § 41.001(a). -/
inductive UniformDate where
  /-- (a)(1)–(2): "the first Saturday in May". -/
  | may
  /-- (a)(3): "the first Tuesday after the first Monday in November". -/
  | november
  deriving DecidableEq, Repr

/-- A uniform election date (Election Code § 41.001(a)) of a year. Water Code
§ 49.102(a) puts the confirmation election on such a date. -/
structure Uniform where
  /-- The calendar year. -/
  year : Nat
  /-- Which of the year's two dates. -/
  on : UniformDate := .may
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- The number in all three sections: "five permanent directors" (§ 7887.0103),
"a board of five elected directors" (§ 7887.0201(a)), "the five persons named
in the petition" (§ 7887.0202(a), (d)). -/
def seats : Nat := 5

/-- § 7887.0201(a): "The district is governed by a board of five elected
directors." Read as written: five, all of them elected. -/
def s0201a (b : Board) : Bool := b.elected == seats && b.appointed == 0

/-- "The owner or owners of a majority of the assessed value of the real
property in the district" (§ 7887.0202(a), (d)): more than half of it. -/
def ownsMajority (d : District) (p : Petition) : Bool := d.assessedReal < 2 * p.ownersValue

/-- § 7887.0202(a): "On or after the effective date", such owners "may submit
a petition" naming five persons, and the commission "shall appoint as
temporary directors the five persons named". True when the commission must
appoint. The subsection sets no last day. -/
def s0202a (d : District) (p : Petition) : Bool :=
  d.effective ≤ p.submitted && ownsMajority d p && p.named == seats

/-- "The earlier of" a fixed date and the date permanent directors are elected
(§ 7887.0202(b), (c)). While no election has been held, (1) names no date and
the fixed date stands. -/
def earlier (cap : Day) : Option Day → Day
  | none => cap
  | some e => e.earlier cap

/-- § 7887.0202(b): temporary directors "serve until the earlier of: (1) the
date permanent directors are elected under Section 7887.0103; or (2) the
fourth anniversary of the effective date of the Act". The day the term ends. -/
def s0202b (d : District) : Day := earlier (fourthAnniversary d.effective) d.elected

/-- Have permanent directors been elected by day `t`? -/
def electedBy (d : District) (t : Day) : Bool :=
  match d.elected with
  | none => false
  | some e => e ≤ t

/-- § 7887.0202(c), the condition: "If permanent directors have not been
elected under Section 7887.0103 and the terms of the temporary directors have
expired". `prevEnd` is the day the sitting slate's term ends.
**A choice:** a term that expires "on" a day has expired on that day. -/
def s0202c (d : District) (prevEnd t : Day) : Bool := !electedBy d t && prevEnd ≤ t

/-- § 7887.0202(c), the term: successors "serve terms that expire on the
earlier of: (1) the date permanent directors are elected ...; or (2) the
fourth anniversary of the date of the appointment or reappointment". -/
def s0202cEnd (d : District) (appointed : Day) : Day :=
  earlier (fourthAnniversary appointed) d.elected

/-- § 7887.0202(d): "If Subsection (c) applies", the same owners may petition
and the commission "shall appoint as successor temporary directors the five
persons named". The words of (a) again, with (c) in place of the date. -/
def s0202d (d : District) (prevEnd : Day) (p : Petition) : Bool :=
  s0202c d prevEnd p.submitted && ownsMajority d p && p.named == seats

/-- The board an appointment under (a) or (d) seats: the persons named. -/
def appointedBoard (p : Petition) : Board := { appointed := p.named }

/-- A run of successor slates, given by their appointment days in order: each
must be appointed when (c) applies to the slate before it. -/
def successorsOK (d : District) (prevEnd : Day) : List Day → Bool
  | [] => true
  | t :: rest => s0202c d prevEnd t && successorsOK d (s0202cEnd d t) rest

/-- `n` slates, each appointed the day the one before it expires. -/
def backToBack (start : Day) : Nat → List Day
  | 0 => []
  | n + 1 => start :: backToBack (fourthAnniversary start) n

/-- Water Code § 49.103(b): after confirmation, directors are elected "on the
uniform election date ... in May of each even-numbered year". -/
def wa49_103b (u : Uniform) : Bool := u.on == .may && u.year % 2 == 0

/-- The year of "the next directors election" after a confirmation election
held on `u`: the first May of an even-numbered year that comes after it.
**A choice:** an election held on that May date is not its own "next". -/
def nextDirectorsElection (u : Uniform) : Nat :=
  if u.year % 2 = 0 then u.year + 2 else u.year + 1

/-- Water Code § 49.102(h), the shorter initial term: "the remaining elected
directors serving until the next directors election". In months. -/
def wa49_102h_next (u : Uniform) : Nat :=
  12 * (nextDirectorsElection u - u.year) - (if u.on = .november then 6 else 0)

/-- Water Code § 49.102(h), the longer initial term: "serving until the second
succeeding directors election", two years after the next one. In months. -/
def wa49_102h_second (u : Uniform) : Nat := wa49_102h_next u + 24

/-- Water Code § 49.102(h): "Unless otherwise agreed, ... a simple majority of
the elected directors" draw the longer term. `long` is how many do.
**A choice:** tested as "more than half", which three, four or five of five
all meet; the ordinary sense is the bare majority, three. -/
def wa49_102h_majority (long : Nat) : Bool := seats < 2 * long && long ≤ seats

/-- The initial terms of the five first permanent directors, in months, when
`long` of them serve until the second succeeding election. -/
def firstTerms (u : Uniform) (long : Nat) : List Nat :=
  List.replicate long (wa49_102h_second u) ++ List.replicate (seats - long) (wa49_102h_next u)

/-- § 7887.0201(b): "directors serve staggered four-year terms". The length,
in months. -/
def s0201bTerm : Nat := 48

/-- "Staggered" (§ 7887.0201(b); Water Code § 49.103(a)), of terms that begin
together. **A choice:** the text does not define the word; this is its weakest
sense, that the terms do not all end together. -/
def staggered (terms : List Nat) : Bool := terms.any (· != terms.headD 0)

/-- Seats filled at the `k`-th directors election after confirmation
(`k = 1` is the next one): the short class at odd `k`, the long class at even
`k`, each then serving four years (§ 7887.0201(b)). -/
def seatsUp (long k : Nat) : Nat := if k % 2 = 1 then seats - long else long

/-! ## 3. Statements and proofs -/

/-- Every section read for this file. -/
def cites : List (Code × String) :=
  [(.SD, "7887.0101"), (.SD, "7887.0102"), (.SD, "7887.0103"), (.SD, "7887.0104"),
   (.SD, "7887.0201"), (.SD, "7887.0202"), (.SD, "7887.0302"), (.WA, "49.002"),
   (.WA, "49.052"), (.WA, "49.101"), (.WA, "49.102"), (.WA, "49.103"), (.WA, "49.105"),
   (.WA, "54.022"), (.EL, "41.001"), (.CN, "16.17"), (.CN, "16.30"), (.GV, "311.014"),
   (.GV, "311.021"), (.GV, "311.026"), (.SD, "3901.051"), (.SD, "8117.021"), (.SD, "8118.021")]

#guard citesExist cites

/-- The sections the three sections themselves point to: § 7887.0103 to Water
Code § 49.102, § 7887.0201(b) to § 7887.0202, § 7887.0202(b)–(c) to
§ 7887.0103. Subsections (c) and (d) of § 7887.0202 point to each other. -/
def refersTo : List (Code × String) :=
  [(.WA, "49.102"), (.SD, "7887.0202"), (.SD, "7887.0103")]

-- None of the block's cross-references dangles.
#guard citesExist refersTo

/-- Similar boilerplate in three sister chapters does dangle. The wording is
not the same: § 3901.051(a) speaks of directors "elected or appointed", and
§§ 8117.021 and 8118.021 take a petition from "a person who owns land" and
appoint from "the first petition received", with no fourth-anniversary limit
in (d). Only §§ 8117.021(e)–(f) and 8118.021(e)–(f) match § 7887.0202(c)–(d)
word for word. § 3901.051(b) says "Except as provided by Section 3901.053";
§§ 8117.021(d)–(e) and 8118.021(d)–(e) end the temporary directors' terms when
directors "are elected under Section 8117.023" and "8118.023". None of the
three sections pointed to is in the code as downloaded. The text does not show
why they are absent. -/
def sisterDangling : List (Code × String) :=
  [(.SD, "3901.053"), (.SD, "8117.023"), (.SD, "8118.023")]

#guard sisterDangling.all fun c => !citesExist [c]

/-! ### The petition: § 7887.0202(a), (d) -/

/-- Two petitions can both come from owners of a majority only if some owner
joined both. `both` is the assessed value owned by those who did; the
hypothesis says the two groups together own no more than the whole district. -/
theorem rival_petitions_share_an_owner (d : District) (p q : Petition) (both : Cents)
    (h : p.ownersValue + q.ownersValue ≤ d.assessedReal + both)
    (hp : ownsMajority d p = true) (hq : ownsMajority d q = true) : 0 < both := by
  simp [ownsMajority, Cents] at *
  omega

/-- **The text does not say what happens when two petitions qualify.** An
owner of a fifth of the value joins two groups that each hold 40 percent more,
and each group names its own five. Of each petition (a) says the commission
"shall appoint ... the five persons named". -/
theorem two_petitions_can_both_qualify :
    ∃ (d : District) (p q : Petition), p.slate ≠ q.slate ∧
      s0202a d p = true ∧ s0202a d q = true :=
  ⟨{ effective := date 2019 6 7, assessedReal := 100_000_00 },
   { submitted := date 2019 7 1, ownersValue := 60_000_00, slate := 1 },
   { submitted := date 2019 7 1, ownersValue := 60_000_00, slate := 2 }, by decide⟩

/-! ### Temporary directors' terms: § 7887.0202(b), (c) -/

/-- A later day has a fourth anniversary that is no earlier. -/
theorem fourthAnniversary_mono {a b : Day} (h : a ≤ b) :
    fourthAnniversary a ≤ fourthAnniversary b := plusYears_mono (Nat.le_refl 4) h

/-- The fourth anniversary comes after the day itself. -/
theorem lt_fourthAnniversary (t : Day) : t < fourthAnniversary t := by
  obtain ⟨hv, hn, hx⟩ := Date.ofDay_spec t
  have hb := (Date.valid_iff _).1 hv
  have hp : (Date.ofDay t).plusYears 4 = (Date.ofDay t).plusMonths (12 * 4) :=
    Date.plusYears_eq_plusMonths 4 ⟨hb.1, hb.2.1⟩
  have hpv : ((Date.ofDay t).plusYears 4).valid = true :=
    hp ▸ Date.plusMonths_valid _ hb.2.2.1
  have hd : fourthAnniversary t = ((Date.ofDay t).plusYears 4).toDay := by
    rw [hp]; exact plusMonths_eq t _
  have h := Date.toDay_lt hv hpv hn
    ((Date.lt_iff _ _).2 (Or.inl (by simp only [Date.plusYears]; omega)))
  rwa [hx, ← hd] at h

/-- "The earlier of" two dates, said the long way: no later than either, and
equal to one of them. -/
theorem the_earlier_of_two_dates (cap e x : Day) :
    x = earlier cap (some e) ↔ x ≤ e ∧ x ≤ cap ∧ (x = e ∨ x = cap) := by
  obtain ⟨c⟩ := cap
  obtain ⟨e⟩ := e
  obtain ⟨x⟩ := x
  simp only [earlier, Day.earlier, Day.le_def]
  split <;> simp only [LawCore.Day.mk.injEq] <;> omega

/-- "The earlier of" is no later than the fixed date. -/
theorem earlier_le_cap (cap : Day) (o : Option Day) : earlier cap o ≤ cap := by
  cases o with
  | none => exact Nat.le_refl _
  | some e => exact ((the_earlier_of_two_dates cap e _).mp rfl).2.1

/-- No appointment lasts more than four years: a successor's term ends by the
fourth anniversary of the appointment, and so does the term of a slate
appointed under (a) on or after the effective date. Within the four years that
Tex. Const. art. XVI, § 30(c) allows. -/
theorem four_years_per_appointment (d : District) (t : Day) :
    s0202cEnd d t ≤ fourthAnniversary t ∧
      (d.effective ≤ t → s0202b d ≤ fourthAnniversary t) :=
  ⟨earlier_le_cap _ _,
    fun h => Nat.le_trans (earlier_le_cap _ d.elected) (fourthAnniversary_mono h)⟩

/-- The election ends the temporary board for good: every temporary term ends
on or before the day permanent directors are elected, and from that day (c)
never applies again. -/
theorem election_ends_the_temporary_board (d : District) (e : Day) (h : d.elected = some e) :
    s0202b d ≤ e ∧ (∀ t, s0202cEnd d t ≤ e) ∧
      (∀ prevEnd t, e ≤ t → s0202c d prevEnd t = false) := by
  refine ⟨?_, fun t => ?_, fun prevEnd t ht => ?_⟩
  · simp only [s0202b, earlier, Day.earlier, h, Day.le_def]; split <;> omega
  · simp only [s0202cEnd, earlier, Day.earlier, h, Day.le_def]; split <;> omega
  · simp [s0202c, electedBy, h, ht]

/-- Holding the election later never makes a temporary term end sooner. -/
theorem later_election_never_shortens (cap e e' : Day) (h : e ≤ e') :
    earlier cap (some e) ≤ earlier cap (some e') := by
  simp only [earlier, Day.earlier, Day.le_def] at *
  repeat' split
  all_goals omega

/-- **(a) stays open after (b) has run.** (a) allows a petition any day "on or
after the effective date"; (b)(2) ends the term on the fourth anniversary of
that date, whenever the appointment was made. So a slate first appointed under
(a) on or after that anniversary has a term that ended on or before the day of
its appointment, and (c) applies to it at once: the same petition meets (d).
The text does not say whether the commission may treat it as a (d) petition
in the first place. -/
theorem a_stays_open_after_b_has_run (d : District) (p : Petition)
    (ha : s0202a d p = true) (hlate : fourthAnniversary d.effective ≤ p.submitted)
    (hno : electedBy d p.submitted = false) :
    s0202b d ≤ p.submitted ∧ s0202d d (s0202b d) p = true := by
  have hb : s0202b d ≤ p.submitted := by
    simp only [s0202b, earlier, Day.earlier, Day.le_def] at *
    cases d.elected with
    | none => exact hlate
    | some e => simp only; split <;> omega
  simp [s0202a] at ha
  simp [s0202d, s0202c, hno, hb, ha]

/-- A successor's term, by contrast, is never empty: (c) dates it from the
appointment, and the appointment can only be made before any election. -/
theorem successor_term_is_never_empty (d : District) (prevEnd t : Day)
    (h : s0202c d prevEnd t = true) : t < s0202cEnd d t := by
  have hlt := lt_fourthAnniversary t
  simp only [s0202c, electedBy, s0202cEnd] at *
  cases hE : d.elected with
  | none => exact hlt
  | some e =>
    simp [hE, Day.le_def] at h
    simp only [earlier, Day.earlier, Day.le_def, Day.lt_def] at *
    split <;> omega

/-- **Four years is a limit on each appointment, not on the temporary board.**
(c) says "appointed or reappointed" and sets no number: while no election is
held, any number of slates may follow one another, each appointed the day the
last expires. -/
theorem no_limit_on_reappointment (d : District) (h : d.elected = none) (n : Nat) (start : Day) :
    successorsOK d start (backToBack start n) = true := by
  induction n generalizing start with
  | zero => rfl
  | succ n ih =>
    simp only [backToBack, successorsOK, s0202c, electedBy, s0202cEnd, earlier, h]
    simpa [Day.le_def] using ih (fourthAnniversary start)

/-! ### The board and its terms: §§ 7887.0103, 7887.0201 -/

/-- **(a) says "elected" without the exception (b) has.** Every board that
§ 7887.0202 seats has five members, none of them elected, so it is not the
"board of five elected directors" of § 7887.0201(a). Only (b) opens with
"Except as provided by Section 7887.0202". This is a witness of wording: it
holds once an appointed board is modelled as having no elected members, as
`appointedBoard` does. It is not announced as a conflict. Read as a whole the
chapter answers it: § 7887.0103 has the temporary directors themselves hold
the election of the "five permanent directors", so (a) describes the permanent
board, and Gov't Code § 311.021(2) presumes "the entire statute is intended to
be effective". (Gov't Code § 311.026 does not settle it by its terms: it
governs a conflict between a general provision and a special or local one, and
both of these are local provisions of the same chapter.) -/
theorem temporary_board_is_not_a_board_of_elected_directors (d : District) (p : Petition)
    (h : s0202a d p = true ∨ ∃ prevEnd, s0202d d prevEnd p = true) :
    (appointedBoard p).appointed = seats ∧ s0201a (appointedBoard p) = false := by
  have hn : p.named = seats := by
    rcases h with h | ⟨_, h⟩
    · simp [s0202a] at h; exact h.2
    · simp [s0202d] at h; exact h.2
  simp [appointedBoard, s0201a, hn, seats]

/-- How long the first permanent directors serve. The short class serves from
six months to two years; the long class at most four years, and exactly four
only when the district was confirmed at a May election in an even-numbered
year. Nobody on a first board is promised more than four years, and at least
the short class gets less. -/
theorem first_term_lengths (u : Uniform) :
    6 ≤ wa49_102h_next u ∧ wa49_102h_next u ≤ 24 ∧ wa49_102h_second u ≤ s0201bTerm ∧
      (wa49_102h_second u = s0201bTerm ↔ wa49_103b u = true) := by
  cases u with
  | mk year on =>
    cases on <;>
      simp only [wa49_102h_second, wa49_102h_next, nextDirectorsElection, wa49_103b,
        s0201bTerm] <;>
      split <;> simp <;> omega

/-- The first terms are staggered exactly when both lots are drawn by someone:
from one to four of the five take the longer term. -/
theorem first_terms_staggered_iff (u : Uniform) (long : Nat) (h : long ≤ seats) :
    staggered (firstTerms u long) = true ↔ 1 ≤ long ∧ long ≤ 4 := by
  have h' : long = 0 ∨ long = 1 ∨ long = 2 ∨ long = 3 ∨ long = 4 ∨ long = 5 := by
    simp [seats] at h
    omega
  rcases h' with rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp [firstTerms, staggered, seats, List.replicate, wa49_102h_second]

/-- **A staggered first board has a term shorter than four years.**
§ 7887.0201(b) excepts only § 7887.0202 from "four-year terms", yet whenever
the first permanent directors' terms are staggered, some director serves less
than `s0201bTerm`: the short class is not empty, and it serves at most two
years (`first_term_lengths`). The shorter first terms come from Water Code
§ 49.102(h), which Water Code § 49.103(a) does except and which § 7887.0103
brings in; so this is a reading of the sections together, not a conflict. -/
theorem staggered_first_board_has_a_shorter_term (u : Uniform) (long : Nat) (h : long ≤ seats)
    (hs : staggered (firstTerms u long) = true) :
    ∃ t, t ∈ firstTerms u long ∧ t < s0201bTerm := by
  have hl := (first_terms_staggered_iff u long h).mp hs
  have hlen := first_term_lengths u
  refine ⟨wa49_102h_next u, ?_, ?_⟩
  · have hpos : seats - long ≠ 0 := by simp only [seats] at *; omega
    exact List.mem_append_right _ (List.mem_replicate.mpr ⟨hpos, rfl⟩)
  · simp only [s0201bTerm] at *; omega

/-- **The chapter does not say how the five seats divide.** "Staggered" is met
by one, two, three or four long terms. Water Code § 49.102(h) narrows that to
three or four under the chosen reading of "simple majority" (more than half,
`wa49_102h_majority`); to three only under the bare-majority reading
(`splits_under_bare_majority`); and either way only "unless otherwise
agreed". -/
theorem splits_the_text_allows (u : Uniform) (long : Nat) (h : long ≤ seats) :
    (staggered (firstTerms u long) = true ∧ wa49_102h_majority long = true) ↔
      (long = 3 ∨ long = 4) := by
  rw [first_terms_staggered_iff u long h]
  have hs : seats = 5 := rfl
  simp [wa49_102h_majority]
  omega

/-- Water Code § 49.102(h), the other reading of "a simple majority": the bare
majority, the fewest that are more than half. -/
def wa49_102h_bareMajority (long : Nat) : Bool := seats < 2 * long && 2 * (long - 1) ≤ seats

/-- Under the bare-majority reading of § 49.102(h), the split is three long
terms and two short: the 3/2 division, never 4/1. -/
theorem splits_under_bare_majority (u : Uniform) (long : Nat) (h : long ≤ seats) :
    (staggered (firstTerms u long) = true ∧ wa49_102h_bareMajority long = true) ↔ long = 3 := by
  rw [first_terms_staggered_iff u long h]
  have hs : seats = 5 := rfl
  simp [wa49_102h_bareMajority]
  omega

/-- Five seats never divide evenly, so one of the two election years always
fills a majority of the board; and the divisions nearest to even are three and
two or two and three. The text does not ask for the nearest to even. -/
theorem five_seats_never_split_evenly (a b : Nat) (h : a + b = seats) :
    a ≠ b ∧ (3 ≤ a ∨ 3 ≤ b) ∧
      ((a ≤ b + 1 ∧ b ≤ a + 1) ↔ (a = 3 ∧ b = 2) ∨ (a = 2 ∧ b = 3)) := by
  simp [seats] at h
  omega

/-- Under § 49.102(h) the majority stands together: at the first, third,
fifth ... election after confirmation at most two seats are filled, and at the
second, fourth ... at least three. A majority of the board can be replaced
only at every other election. -/
theorem majority_stands_every_other_election (long j : Nat)
    (h : wa49_102h_majority long = true) :
    seatsUp long (2 * j + 1) ≤ 2 ∧ 3 ≤ seatsUp long (2 * j + 2) := by
  have hs : seats = 5 := rfl
  simp [wa49_102h_majority] at h
  simp only [seatsUp]
  constructor <;> split <;> omega

/-! ### Worked cases -/

/-- Chapter 7887's district (Harris County Improvement District No. 27): Act
effective June 7, 2019; the assessed value is made up. -/
def ch7887 : District := { effective := date 2019 6 7, assessedReal := 80_000_000_00 }

-- Exactly half the value is not a majority; a cent more is.
example : ownsMajority ch7887 { submitted := date 2019 7 1, ownersValue := 40_000_000_00 } = false ∧
    ownsMajority ch7887 { submitted := date 2019 7 1, ownersValue := 40_000_000_01 } = true := by
  decide
-- A petition naming four persons is not the petition (a) describes.
example : s0202a ch7887 { submitted := date 2019 7 1, ownersValue := 50_000_000_00, named := 4 }
    = false := by decide
-- With no election, the first temporary directors' terms end June 7, 2023.
example : s0202b ch7887 = date 2023 6 7 := by decide
-- An election on November 2, 2021 ends them that day.
example : s0202b { ch7887 with elected := some (date 2021 11 2) } = date 2021 11 2 := by decide
-- An election after the fourth anniversary does not extend them.
example : s0202b { ch7887 with elected := some (date 2024 5 4) } = date 2023 6 7 := by decide
-- A first petition on December 10, 2026 must be granted under (a), for a term
-- that ended in 2023.
example : s0202a ch7887 { submitted := date 2026 12 10, ownersValue := 50_000_000_00 } = true ∧
    s0202b ch7887 < date 2026 12 10 := by decide
-- Successors appointed August 1, 2023 serve to August 1, 2027 unless an
-- election comes first; they could not have been appointed in May 2023.
example : s0202c ch7887 (s0202b ch7887) (date 2023 8 1) = true ∧
    s0202cEnd ch7887 (date 2023 8 1) = date 2027 8 1 ∧
    s0202c ch7887 (s0202b ch7887) (date 2023 5 1) = false := by decide
-- Confirmed in November 2021 with three long terms: three directors serve
-- thirty months, to May 2024, and two serve six, to May 2022.
example : firstTerms { year := 2021, on := .november } 3 = [30, 30, 30, 6, 6] := by decide
-- Confirmed in May 2022: four years and two years.
example : firstTerms { year := 2022 } 3 = [48, 48, 48, 24, 24] := by decide
-- Five four-year terms from one election are not staggered.
example : staggered (List.replicate seats s0201bTerm) = false := by decide

namespace CaseLaw

/-- `District.elected`, `s0202b`, `s0202cEnd`, `electedBy` and the theorems built on them. -/
def electionOrDeclarationDate : OpenQuestion where
  sections := [(.SD, "7887.0202"), (.WA, "49.102")]
  question := "Is \"the date permanent directors are elected under Section 7887.0103\" in \
    § 7887.0202(b)(1) and (c)(1) the day of the election, or the later day the temporary board \
    canvasses the returns and declares the winners elected under Water Code § 49.102(d), (g)?"
  assumed := "The election day (`District.elected`, used by `s0202b`, `s0202cEnd`, `electedBy`)."

/-- `Petition.submitted`, `s0202cEnd` and the worked cases dating successor terms. -/
def appointmentDate : OpenQuestion where
  sections := [(.SD, "7887.0202")]
  question := "Under § 7887.0202(a), (c)(2) and (d), the commission \"shall appoint\" the persons \
    named but no time is set: is the \"date of the appointment or reappointment\" from which the \
    fourth anniversary in (c)(2) runs the day the petition is submitted, or a later day the \
    commission acts?"
  assumed := "The appointment is dated the day the petition is submitted (`Petition.submitted`, \
    `s0202cEnd`, `s0202d`)."

/-- `s0202c`, `s0202d`, `successorsOK`, `backToBack` and `no_limit_on_reappointment`. -/
def expiresOnTheDay : OpenQuestion where
  sections := [(.SD, "7887.0202")]
  question := "When a temporary director's term ends on a day under § 7887.0202(b) or (c), have \
    \"the terms of the temporary directors ... expired\" in (c) on that day, so that successors \
    may be appointed under (d) the same day, or only on the day after?"
  assumed := "Expired on that day (`s0202c` tests `prevEnd ≤ t`)."

/-- `nextDirectorsElection`, `wa49_102h_next`, `wa49_102h_second`, `firstTerms`. -/
def nextElectionAfterMayConfirmation : OpenQuestion where
  sections := [(.WA, "49.102"), (.WA, "49.103")]
  question := "When the confirmation and directors election is held on the May uniform election \
    date of an even-numbered year, is \"the next directors election\" in Water Code § 49.102(h) \
    the May election two years later, or is the confirmation election itself the § 49.103(b) \
    election for that year?"
  assumed := "Two years later; the confirmation election is not its own next \
    (`nextDirectorsElection`, so `firstTerms { year := 2022 } 3 = [48, 48, 48, 24, 24]`)."

/-- `wa49_102h_majority` (with `wa49_102h_bareMajority` as the alternative), `splits_the_text_allows`. -/
def simpleMajority : OpenQuestion where
  sections := [(.WA, "49.102")]
  question := "Does \"a simple majority of the elected directors\" in Water Code § 49.102(h) mean \
    any number more than half (three, four or five of five), or exactly the bare majority (three \
    of five)?"
  assumed := "Any number more than half (`wa49_102h_majority`); the bare-majority reading is \
    stated separately as `wa49_102h_bareMajority`."

/-- `staggered`, `first_terms_staggered_iff`, `staggered_first_board_has_a_shorter_term`. -/
def meaningOfStaggered : OpenQuestion where
  sections := [(.SD, "7887.0201"), (.WA, "49.103")]
  question := "What does \"staggered\" require of directors' terms in § 7887.0201(b) and Water \
    Code § 49.103(a): only that terms beginning together do not all end together, or a stronger \
    pattern such as roughly half the seats up at each biennial election?"
  assumed := "Only that the terms do not all end together (`staggered`)."

theorem electionOrDeclarationDate_settled : Settled electionOrDeclarationDate := sorry
theorem appointmentDate_settled : Settled appointmentDate := sorry
theorem expiresOnTheDay_settled : Settled expiresOnTheDay := sorry
theorem nextElectionAfterMayConfirmation_settled : Settled nextElectionAfterMayConfirmation := sorry
theorem simpleMajority_settled : Settled simpleMajority := sorry
theorem meaningOfStaggered_settled : Settled meaningOfStaggered := sorry

end CaseLaw

end TxLaw.Rules.SD.MudBoardAndDirectors
