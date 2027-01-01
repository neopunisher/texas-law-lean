import TxLaw.Rules.Core

/-!
# Code of Criminal Procedure arts. 33.01, 33.011, 35.15: jury size, alternates, strikes

Written from the official text as downloaded (current through the 89th
Legislature, 2025).

**Modelled:**
* art. 33.01(a)–(b): twelve jurors in district court, six in county and
  inferior courts, six in district court for a misdemeanor;
* art. 33.011(a): at most four alternates in district court, two in county court;
* art. 35.15(a)–(c): peremptory challenges per side for one defendant and for
  defendants tried together; art. 35.15(d): the one or two extra challenges that
  come with alternates and may be used only against alternates;
* two neighbours the counts must be read with: art. 45A.159(a) (three
  challenges each in a justice or municipal court, the State's not multiplied by
  defendants) and art. 35.26(a) (how many names the clerk calls off);
* earlier versions of art. 35.15(a)–(b), by date (`baseOn`), as far as their
  words are quoted in opinions: before 1 September 1991 a capital case took (a)
  whether or not the State sought death (*Batten v. State*, 533 S.W.2d 788;
  *Rousseau v. State*, 855 S.W.2d 666, n.16); before 14 June 1973 it took (b)'s
  ten if the State had made known that it would not seek death (*Batten*).
Offense grades come from `TxLaw.Rules.Core`. A statutory county court is
treated as a county court, which is what Gov't Code § 25.0007(b) prescribes for
its practice in general.

**Stated as theorems, not settled quietly:**
* art. 35.26(a) has the clerk call twelve names in district court, while
  art. 33.01(b) makes a district court misdemeanor jury six
  (`clerk_and_jury_size_differ`). Gov't Code § 311.025(a) (latest enactment
  prevails; 33.01 was amended in 2003, 35.26(a) in 1981) points to six; that is
  the choice here.
* art. 33.011(a) names only district and county courts; whether a justice or
  municipal court may impanel alternates is not said there. The choice here is
  none (`inferior_courts_no_alternates`).

**Followed from the words, not a gap:**
* in a justice or municipal court the State gets three challenges however many
  defendants there are (art. 45A.159(a)), so there, unlike under art. 35.15(a)–(c),
  a joint trial leaves the State fewer strikes than the defendants together
  (`justice_court_state_has_fewer`);
* art. 35.15(d) gives "the State and the defendant" each one or two extra
  challenges, with no "for each defendant" as in (a)–(c); by Gov't Code
  § 311.012(b) "the defendant" includes every defendant, and the State, one
  party, gets the extra once. So once alternates are impaneled in a joint trial
  the State ends a little behind the defendants together
  (`extra_strikes_leave_state_behind`).

**Not modelled:** which court has jurisdiction of which offense (a felony is
assumed tried in district court); the exception in Gov't Code § 25.0007(b) for
matters of concurrent jurisdiction with district courts; joint trials of
defendants charged at different levels, or where death is sought against only
some of them; earlier versions of arts. 33.01, 33.011, 35.26 and 35.15(d)
(`jurySize`, `alt_a` and `p_d` read today's text); the transition clauses of the
amending acts (`baseOn` takes the day of jury selection); challenges for cause
(art. 35.16); art. 35.26(b) (two alternates
in a death case called as names thirteen and fourteen); replacement and
discharge of alternates (art. 33.011(b), art. 36.29); verdicts by fewer jurors.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CR.JurySizeAndPeremptoryChallenges

/-! ## 1. Types -/

/-- The trial court. `county` is a constitutional county court or a statutory
county court ("county court at law"): art. 35.15(c) names both, and Gov't Code
§ 25.0007(b) gives a statutory county court the practice of county courts.
`justice` and `municipal` are "inferior courts" for art. 33.01(a) and are the
courts of art. 45A.159(a). -/
inductive Court where
  | district | county | justice | municipal
  deriving DecidableEq, Repr

/-- The three kinds of case art. 35.15 counts challenges for. -/
inductive Level where
  /-- 35.15(a): "capital cases in which the State seeks the death penalty" -/
  | capitalDeath
  /-- 35.15(b): "non-capital felony cases and ... capital cases in which the
  State does not seek the death penalty" -/
  | felony
  /-- 35.15(c): "a misdemeanor" -/
  | misdemeanor
  deriving DecidableEq, Repr

/-- What the three articles ask about the trial. -/
structure Trial where
  /-- The court the case is tried in. 33.01(a), 33.011(a), 35.15(c) -/
  court : Court
  /-- Grade of the offense tried; felony or misdemeanor by Penal Code
  §§ 12.03–12.04. 33.01(b), 35.15(a)–(c) -/
  grade : Grade
  /-- The State seeks the death penalty. Matters only if `grade = .capital`. 35.15(a)–(b) -/
  deathSought : Bool := false
  /-- Number of defendants "tried together"; taken to be at least one. 35.15(a)–(c) -/
  defendants : Nat := 1
  /-- Alternate jurors "to be impaneled". 33.011(a), 35.15(d) -/
  alternates : Nat := 0
  deriving DecidableEq, Repr

/-- Which subsection of art. 35.15 the trial falls under. -/
def Trial.level (t : Trial) : Level :=
  if t.grade == .capital && t.deathSought then .capitalDeath
  else if t.grade.isFelony then .felony
  else .misdemeanor

/-- Peremptory challenges: the State's, and each defendant's. -/
structure Strikes where
  state : Nat
  eachDefendant : Nat
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- art. 33.01(a): "in the district court, the jury shall consist of twelve
qualified jurors. In the county court and inferior courts, the jury shall
consist of six". -/
def size_a : Court → Nat
  | .district => 12
  | .county | .justice | .municipal => 6

/-- art. 33.01(b): "In a trial involving a misdemeanor offense, a district court
jury shall consist of six qualified jurors." -/
def size_b (t : Trial) : Bool := t.court == .district && t.grade.isMisdemeanor

/-- art. 33.01: (a) "Except as provided by Subsection (b)". -/
def jurySize (t : Trial) : Nat := if size_b t then 6 else size_a t.court

/-- art. 33.011(a): "not more than four" alternates in district courts, "not
more than two" in county courts. **A choice:** justice and municipal courts,
which (a) does not name, get none; (a) is the provision that lets a judge
impanel alternates at all, and it grants that only to district and county courts. -/
def alt_a : Court → Nat
  | .district => 4
  | .county => 2
  | .justice | .municipal => 0

/-- The number of alternates is within art. 33.011(a). -/
def alternatesAllowed (t : Trial) : Bool := t.alternates ≤ alt_a t.court

/-- art. 35.15(a): "both the State and defendant shall be entitled to fifteen";
tried together, "the State ... eight ... for each defendant; and each defendant
... eight". -/
def p_a (n : Nat) : Strikes := if 2 ≤ n then ⟨8 * n, 8⟩ else ⟨15, 15⟩

/-- art. 35.15(b): "each ... ten"; tried together, "each defendant ... six
... and the State to six for each defendant". -/
def p_b (n : Nat) : Strikes := if 2 ≤ n then ⟨6 * n, 6⟩ else ⟨10, 10⟩

/-- art. 35.15(c): "five ... in a misdemeanor tried in the district court and
... three in the county court, or county court at law"; tried together, "each
defendant ... three ... and the State to three for each defendant in either court". -/
def p_c (inDistrict : Bool) (n : Nat) : Strikes :=
  if 2 ≤ n then ⟨3 * n, 3⟩ else if inDistrict then ⟨5, 5⟩ else ⟨3, 3⟩

/-- art. 45A.159(a): "In a jury trial in a justice or municipal court, the
state, and each defendant in the case, is entitled to three peremptory
challenges." The State's three are not multiplied by defendants. -/
def jp_a : Strikes := ⟨3, 3⟩

/-- Challenges "otherwise allowed by law", before art. 35.15(d). A misdemeanor
in a justice or municipal court falls outside 35.15(c), which names only the
district, county and county-at-law courts, and is governed by art. 45A.159(a). -/
def base (t : Trial) : Strikes :=
  match t.level, t.court with
  | .capitalDeath, _ => p_a t.defendants
  | .felony, _ => p_b t.defendants
  | .misdemeanor, .district => p_c true t.defendants
  | .misdemeanor, .county => p_c false t.defendants
  | .misdemeanor, .justice | .misdemeanor, .municipal => jp_a

/-- art. 35.15(d), first sentence: "one peremptory challenge in addition ... if
one or two alternate jurors are to be impaneled and two ... if three or four".
`none` where (d) says nothing: five or more alternates. -/
def p_d (alternates : Nat) : Option Nat :=
  if alternates = 0 then some 0
  else if alternates ≤ 2 then some 1
  else if alternates ≤ 4 then some 2
  else none

/-- art. 35.15(d), second sentence: the extra challenges "may be used against an
alternate juror only, and the other peremptory challenges ... may not be used
against an alternate juror". A party with `regular` ordinary and `extra`
additional challenges strikes `atRegular` prospective regular jurors and
`atAlternate` prospective alternates. -/
def d_usable (regular extra atRegular atAlternate : Nat) : Bool :=
  atRegular ≤ regular && atAlternate ≤ extra

/-- Each defendant's total, ordinary plus (d). -/
def defendantTotal (t : Trial) : Option Nat :=
  (p_d t.alternates).map fun k => (base t).eachDefendant + k

/-- The State's total. In a joint trial the State gets the (d) extra once, as
(d) says ("The State and the defendant shall each be entitled to one"); unlike
(a)–(c), (d) has no "for each defendant", and by Gov't Code § 311.012(b) "the
defendant" includes the plural, so each defendant gets the extra as well. -/
def stateTotal (t : Trial) : Option Nat :=
  (p_d t.alternates).map fun k => (base t).state + k

/-- art. 35.26(a): the clerk calls off "the first twelve names" in the district
court and "the first six" in the county court. Silent for other courts. -/
def clerk_a : Court → Option Nat
  | .district => some 12
  | .county => some 6
  | .justice | .municipal => none

/-- Seriousness of the case for counting challenges: a misdemeanor in a justice
or municipal court, in a county court, in a district court; a felony; a death case. -/
def seriousness (t : Trial) : Nat :=
  match t.level, t.court with
  | .capitalDeath, _ => 4
  | .felony, _ => 3
  | .misdemeanor, .district => 2
  | .misdemeanor, .county => 1
  | .misdemeanor, .justice | .misdemeanor, .municipal => 0

/-- `base` laid out by seriousness and number of defendants. -/
def table : Nat → Nat → Strikes
  | 0, _ => jp_a
  | 1, n => p_c false n
  | 2, n => p_c true n
  | 3, n => p_b n
  | _, n => p_a n

/-! ### Earlier versions of art. 35.15(a)–(b) -/

/-- The subsection of art. 35.15 a trial fell under on `on`. Before Acts 1991,
72nd Leg., ch. 652, § 5 (effective 1 September 1991) art. 35.15(a) read "In
capital cases both the State and defendant shall be entitled to fifteen
peremptory challenges", with nothing about whether death was sought. Before Acts
1973, 63rd Leg., ch. 426 (effective 14 June 1973) art. 35.15(b) also gave ten
"in capital cases where the State has made known to the court that it will not
seek the death penalty"; `noDeathMadeKnown` is that fact, and matters only then. -/
def levelOn (on : Day) (t : Trial) (noDeathMadeKnown : Bool := false) : Level :=
  if date 1991 9 1 ≤ on then t.level
  else if t.grade == .capital then
    if on < date 1973 6 14 && noDeathMadeKnown then .felony else .capitalDeath
  else t.level

/-- `base` as of the day of jury selection. `none` where this file does not have
the words then in force:
* a misdemeanor in a justice or municipal court before 1 January 2025, when art.
  45A.159 took effect;
* anything else before 1 January 1966, when the 1965 Code took effect;
* a misdemeanor before 29 August 1983, the last amendment of art. 35.15 before
  1991 (the 1991 act amended (a) and (b) only);
* two or more defendants tried together in a felony or capital case before
  1 September 1991: no opinion read here quotes the joint-trial sentences.
For one defendant the numbers are *Batten*'s: fifteen in a capital case, ten in
a non-capital one. -/
def baseOn (on : Day) (t : Trial) (noDeathMadeKnown : Bool := false) : Option Strikes :=
  if t.level == .misdemeanor && (t.court == .justice || t.court == .municipal)
      && on < date 2025 1 1 then none
  else if date 1991 9 1 ≤ on then some (base t)
  else if on < date 1966 1 1 then none
  else match levelOn on t noDeathMadeKnown with
    | .misdemeanor => if date 1983 8 29 ≤ on then some (base t) else none
    | .capitalDeath => if t.defendants ≤ 1 then some (p_a 1) else none
    | .felony => if t.defendants ≤ 1 then some (p_b 1) else none

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CR, "33.01"), (.CR, "33.011"), (.CR, "35.15"), (.CR, "35.26"), (.CR, "36.29"),
   (.CR, "45A.159"), (.GV, "25.0007"), (.GV, "311.002"), (.GV, "311.012"),
   (.GV, "311.025"), (.GV, "311.026"), (.PE, "12.03"), (.PE, "12.04")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- The sections whose amendments the dated rule (`baseOn`) accounts for, within
the limits it states: it answers `none` where the earlier words are not here. -/
def versioned : List (Code × String) := [(.CR, "35.15")]

/-- From 1 January 2025 every `Trial` is under the current words, so the dated
rule is `base`. -/
theorem baseOn_current (on : Day) (t : Trial) (h : date 2025 1 1 ≤ on) :
    baseOn on t = some (base t) := by
  have h1 : ¬ on < date 2025 1 1 := Nat.not_lt.mpr h
  have h2 : date 1991 9 1 ≤ on :=
    Nat.le_trans (show (date 1991 9 1).n ≤ (date 2025 1 1).n by decide) h
  simp [baseOn, h1, h2]

/-- Where a single defendant's death case is concerned nothing changed: from
1966 on, the dated rule and `base` agree. -/
theorem baseOn_death_single (on : Day) (t : Trial) (h : date 1966 1 1 ≤ on)
    (hg : t.grade = .capital) (hd : t.deathSought = true) (hn : t.defendants ≤ 1) :
    baseOn on t = some (base t) := by
  have h66 : ¬ on < date 1966 1 1 := Nat.not_lt.mpr h
  have hj : ¬ 2 ≤ t.defendants := by omega
  have hl : t.level = .capitalDeath := by simp [Trial.level, hg, hd]
  have hb : base t = p_a 1 := by simp [base, hl, p_a, hj]
  by_cases h91 : date 1991 9 1 ≤ on
  · simp [baseOn, hl, h91]
  · simp [baseOn, levelOn, hl, hg, hb, hn, h91, h66]

/-- **Before September 1991 the State's choice about death did not matter**
(after June 1973): one defendant tried for a capital offense had fifteen. -/
theorem capital_fifteen_1973_to_1991 (on : Day) (t : Trial)
    (h1 : date 1973 6 14 ≤ on) (h2 : on < date 1991 9 1)
    (hg : t.grade = .capital) (hn : t.defendants ≤ 1) (w : Bool) :
    baseOn on t w = some ⟨15, 15⟩ := by
  have h73 : ¬ on < date 1973 6 14 := Nat.not_lt.mpr h1
  have h91 : ¬ date 1991 9 1 ≤ on := Nat.not_le.mpr h2
  have h66 : ¬ on < date 1966 1 1 :=
    Nat.not_lt.mpr (Nat.le_trans (show (date 1966 1 1).n ≤ (date 1973 6 14).n by decide) h1)
  have hl : t.level ≠ .misdemeanor := by
    cases hd : t.deathSought <;> simp [Trial.level, hg, hd, Grade.isFelony, Grade.rank]
  simp [baseOn, levelOn, hl, hg, hn, h73, h91, h66, p_a]

/-- A jury of twelve exactly when a felony is tried in district court; every
other jury is six. Art. 33.01 leaves no court without a size. -/
theorem twelve_iff_district_felony (t : Trial) :
    jurySize t = 12 ↔ t.court = .district ∧ t.grade.isFelony = true := by
  obtain ⟨c, g, _, _, _⟩ := t
  cases c <;> cases g <;>
    simp [jurySize, size_b, size_a, Grade.isFelony, Grade.isMisdemeanor, Grade.rank]

/-- Art. 33.01 leaves no court and no offense without a size. -/
theorem six_or_twelve (t : Trial) : jurySize t = 6 ∨ jurySize t = 12 := by
  obtain ⟨c, g, _, _, _⟩ := t
  cases c <;> cases g <;>
    simp [jurySize, size_b, size_a, Grade.isMisdemeanor, Grade.rank]

/-- **Art. 35.26(a) and art. 33.01(b) give two numbers.** For a misdemeanor in
district court the clerk calls off "the first twelve names" and "those whose
names are called shall be the jury", but the jury "shall consist of six".
`jurySize` follows 33.01(b): amended in 2003, it is the later enactment, which
prevails under Gov't Code § 311.025(a) (applicable by § 311.002(2)), and it
is also the more specific provision (§ 311.026). So this is a choice backed by
the rules of construction, not a defect announced. -/
theorem clerk_and_jury_size_differ :
    ∃ t : Trial, clerk_a t.court = some 12 ∧ jurySize t = 6 :=
  ⟨{ court := .district, grade := .classA }, by decide⟩

/-- Outside that one case the two articles agree wherever 35.26(a) speaks. -/
theorem clerk_agrees_otherwise (t : Trial) (k : Nat) (h : clerk_a t.court = some k)
    (hb : size_b t = false) : jurySize t = k := by
  obtain ⟨c, g, _, _, _⟩ := t
  cases c <;> simp_all [clerk_a, jurySize, size_a]

/-- With one defendant the State and the defendant always get the same number,
in every court. -/
theorem single_defendant_parity (t : Trial) (h : t.defendants ≤ 1) :
    (base t).state = (base t).eachDefendant := by
  have hj : ¬ 2 ≤ t.defendants := by omega
  unfold base
  split <;> simp [p_a, p_b, p_c, jp_a, hj] <;> split <;> rfl

/-- **Under art. 35.15(a)–(c) the State's ordinary challenges equal the
defendants' together** when two or more are tried together: "for each
defendant". This is before (d): once (d) extras are counted the parity fails
(`extra_strikes_leave_state_behind`). -/
theorem joint_parity (t : Trial) (h : 2 ≤ t.defendants)
    (hc : t.court = .district ∨ t.court = .county ∨ t.level ≠ .misdemeanor) :
    (base t).state = t.defendants * (base t).eachDefendant := by
  unfold base
  split <;> simp_all [p_a, p_b, p_c, Nat.mul_comm]

/-- **In a justice or municipal court the State does not keep pace.** Art.
45A.159(a) gives the State three, not three per defendant, so two defendants
together have six to the State's three. -/
theorem justice_court_state_has_fewer (t : Trial) (h : 2 ≤ t.defendants)
    (hc : t.court = .justice ∨ t.court = .municipal) (hl : t.level = .misdemeanor) :
    (base t).state < t.defendants * (base t).eachDefendant := by
  have : base t = jp_a := by
    unfold base; rcases hc with hc | hc <;> simp [hl, hc]
  rw [this]; simp [jp_a]; omega

/-- `base` is `table` read at the case's seriousness. -/
theorem base_eq_table (t : Trial) : base t = table (seriousness t) t.defendants := by
  unfold base seriousness
  split <;> rfl

/-- Seriousness runs from 0 to 4. -/
theorem seriousness_le (t : Trial) : seriousness t ≤ 4 := by
  unfold seriousness
  split <;> decide

/-- Down each column of the table, the counts only grow. -/
theorem table_monotone (r s n : Nat) (h : r ≤ s) (hs : s ≤ 4) :
    (table r n).eachDefendant ≤ (table s n).eachDefendant ∧
    (table r n).state ≤ (table s n).state := by
  have hr : r = 0 ∨ r = 1 ∨ r = 2 ∨ r = 3 ∨ r = 4 := by omega
  have hs' : s = 0 ∨ s = 1 ∨ s = 2 ∨ s = 3 ∨ s = 4 := by omega
  rcases hr with rfl | rfl | rfl | rfl | rfl <;> rcases hs' with rfl | rfl | rfl | rfl | rfl <;>
    simp [table, p_a, p_b, p_c, jp_a] at h ⊢ <;> (repeat' split) <;> simp <;> omega

/-- **The count is monotone in seriousness**, the number of defendants held
fixed: each defendant 3 ≤ 3 ≤ 5 ≤ 10 ≤ 15 alone and 3 ≤ 3 ≤ 3 ≤ 6 ≤ 8 together;
the State the same alone and 3 ≤ 3n ≤ 3n ≤ 6n ≤ 8n together. -/
theorem count_monotone (t u : Trial) (hn : t.defendants = u.defendants)
    (h : seriousness t ≤ seriousness u) :
    (base t).eachDefendant ≤ (base u).eachDefendant ∧ (base t).state ≤ (base u).state := by
  rw [base_eq_table, base_eq_table, hn]
  exact table_monotone _ _ _ h (seriousness_le u)

/-- Joinder never gives a defendant more challenges than trying them alone, and
never gives the State fewer. -/
theorem joinder_effects (t : Trial) (h : 2 ≤ t.defendants) :
    (base t).eachDefendant ≤ (base { t with defendants := 1 }).eachDefendant ∧
    (base { t with defendants := 1 }).state ≤ (base t).state := by
  rw [base_eq_table, base_eq_table]
  show (table (seriousness t) t.defendants).eachDefendant
      ≤ (table (seriousness t) 1).eachDefendant ∧
    (table (seriousness t) 1).state ≤ (table (seriousness t) t.defendants).state
  have hr := seriousness_le t
  generalize seriousness t = r at hr ⊢
  have hr' : r = 0 ∨ r = 1 ∨ r = 2 ∨ r = 3 ∨ r = 4 := by omega
  have h1 : ¬ (2 ≤ 1) := by omega
  rcases hr' with rfl | rfl | rfl | rfl | rfl <;> simp [table, p_a, p_b, p_c, jp_a, h] <;> omega

/-- **(d) answers whenever 33.011(a) is obeyed.** It is silent only above four
alternates, which 33.011(a) does not allow in any court. -/
theorem d_answers_for_lawful_alternates (t : Trial) (h : alternatesAllowed t = true) :
    (p_d t.alternates).isSome = true := by
  obtain ⟨c, _, _, _, a⟩ := t
  have h' : a ≤ alt_a c := by simpa [alternatesAllowed] using h
  have ha : a ≤ 4 := by cases c <;> simp only [alt_a] at h' <;> omega
  simp only [p_d]
  by_cases h0 : a = 0 <;> by_cases h2 : a ≤ 2 <;> simp [h0, h2] <;> omega

/-- **Alternate strikes stay within the alternates.** The extra challenges are
at most two, never more than the alternates impaneled, and some whenever there
is an alternate. -/
theorem extra_within_alternates (a k : Nat) (h : p_d a = some k) :
    k ≤ a ∧ k ≤ 2 ∧ (0 < a ↔ 0 < k) := by
  simp only [p_d] at h
  repeat' split at h
  all_goals (simp at h <;> omega)

/-- In county court, with at most two alternates, the extra is at most one. -/
theorem county_extra_at_most_one (t : Trial) (hc : t.court = .county)
    (h : alternatesAllowed t = true) (k : Nat) (hk : p_d t.alternates = some k) : k ≤ 1 := by
  simp [alternatesAllowed, hc, alt_a] at h
  simp only [p_d] at hk
  repeat' split at hk
  all_goals (simp at hk <;> omega)

/-- **No party can strike more prospective alternates than are to be
impaneled.** Under (d)'s second sentence only the extra challenges reach
alternates, and (d)'s one or two never exceed the one to four alternates that
earn them, however many ordinary challenges a party holds. -/
theorem alternate_strikes_capped (regular a k atRegular atAlternate : Nat)
    (hk : p_d a = some k) (h : d_usable regular k atRegular atAlternate = true) :
    atAlternate ≤ a := by
  have := (extra_within_alternates a k hk).1
  simp [d_usable] at h
  omega

/-- **With alternates, a joint trial leaves the State behind.** (d) gives the
State one extra set and each defendant one, so the State's total falls short of
the defendants' together by (n − 1) × k. Two defendants, a felony, two
alternates: 12 + 1 = 13 against 2 × (6 + 1) = 14. This follows from the words
of (d), which lack (a)–(c)'s "for each defendant"; it is not a gap. -/
theorem extra_strikes_leave_state_behind (t : Trial) (h : 2 ≤ t.defendants)
    (hc : t.court = .district ∨ t.court = .county ∨ t.level ≠ .misdemeanor)
    (ha1 : 1 ≤ t.alternates) (ha4 : t.alternates ≤ 4) (s d : Nat)
    (hs : stateTotal t = some s) (hd : defendantTotal t = some d) :
    s < t.defendants * d := by
  have hp := joint_parity t h hc
  cases hk : p_d t.alternates with
  | none => simp [stateTotal, hk] at hs
  | some k =>
    have hk0 := (extra_within_alternates _ _ hk).2.2
    simp [stateTotal, hk] at hs
    simp [defendantTotal, hk] at hd
    subst hs hd
    have hkpos : 0 < k := hk0.mp (by omega)
    rw [hp, Nat.mul_add]
    have : 2 * k ≤ t.defendants * k := Nat.mul_le_mul_right k h
    omega

example :
    stateTotal { court := .district, grade := .second, defendants := 2, alternates := 2 }
      = some 13 ∧
    defendantTotal { court := .district, grade := .second, defendants := 2, alternates := 2 }
      = some 7 := by decide

/-- A justice or municipal court may impanel no alternates: a consequence of the
choice in `alt_a` (art. 33.011(a) names only district and county courts), not
of words that forbid it. -/
theorem inferior_courts_no_alternates (t : Trial)
    (hc : t.court = .justice ∨ t.court = .municipal) (h : alternatesAllowed t = true) :
    t.alternates = 0 := by
  rcases hc with hc | hc <;> simp [alternatesAllowed, alt_a, hc] at h <;> omega

/-! ### Worked cases -/

-- Death case, one defendant, two alternates (the number art. 35.26(b), not
-- modelled, contemplates): twelve jurors, 15 + 1 challenges a side.
example : jurySize { court := .district, grade := .capital, deathSought := true } = 12 := by
  decide
example :
    stateTotal { court := .district, grade := .capital, deathSought := true, alternates := 2 }
      = some 16 := by decide
-- Second-degree felony, one defendant, four alternates: 10 + 2 challenges a side.
example :
    stateTotal { court := .district, grade := .second, alternates := 4 } = some 12 ∧
    defendantTotal { court := .district, grade := .second, alternates := 4 } = some 12 := by
  decide
-- Capital murder, death not sought: 35.15(b), ten each.
example : base { court := .district, grade := .capital } = ⟨10, 10⟩ := by decide
-- Three defendants in a death case: eight each, the State twenty-four.
example :
    base { court := .district, grade := .capital, deathSought := true, defendants := 3 }
      = ⟨24, 8⟩ := by decide
-- Class A tried in district court: six jurors, five challenges each.
example : jurySize { court := .district, grade := .classA } = 6 := by decide
example : base { court := .district, grade := .classA } = ⟨5, 5⟩ := by decide
-- The same tried with a co-defendant: three each "in either court", the State six.
example : base { court := .district, grade := .classA, defendants := 2 } = ⟨6, 3⟩ := by decide
-- Class B in county court at law, one alternate: six jurors, 3 + 1 challenges each.
example : defendantTotal { court := .county, grade := .classB, alternates := 1 } = some 4 := by
  decide
-- Class C in municipal court, two defendants: three each, the State three.
example : base { court := .municipal, grade := .classC, defendants := 2 } = ⟨3, 3⟩ := by decide
-- *Batten*'s dates: capital murder tried in September 1974, death not sought.
-- Fifteen then; ten under today's words.
example :
    baseOn (date 1974 9 16) { court := .district, grade := .capital } = some ⟨15, 15⟩ ∧
    baseOn (date 1991 9 1) { court := .district, grade := .capital } = some ⟨10, 10⟩ := by
  decide
-- Before 14 June 1973, with the State's word that it would not seek death: ten.
example :
    baseOn (date 1972 5 1) { court := .district, grade := .capital } true = some ⟨10, 10⟩ := by
  decide

/-! ### Questions for case law

Each choice above, written as a question the courts settle. Proved by `sorry`
on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `alt_a`, `alternatesAllowed` and `inferior_courts_no_alternates` depend on this. -/
def alternatesInInferiorCourts : OpenQuestion where
  sections := [(.CR, "33.011")]
  question := "Art. 33.011(a) lets district and county courts impanel alternates. May a \
    justice or municipal court impanel any?"
  assumed := "No (`alt_a` is 0 for justice and municipal courts)."

/-- `jurySize` and `clerk_and_jury_size_differ` depend on this. -/
def clerkCountDistrictMisdemeanor : OpenQuestion where
  sections := [(.CR, "35.26"), (.CR, "33.01")]
  question := "For a misdemeanor tried in district court, art. 35.26(a) has the clerk call \
    the first twelve names as the jury, while art. 33.01(b) says the jury is six. Which governs?"
  assumed := "Art. 33.01(b), six (`jurySize`), as the later enactment under Gov't Code \
    § 311.025(a)."

theorem alternatesInInferiorCourts_settled : Settled alternatesInInferiorCourts := sorry

def clerkCountDistrictMisdemeanor_statute : StatuteAnswer clerkCountDistrictMisdemeanor where
  citation := "Tex. Const. art. V, § 13; Tex. Code Crim. Proc. art. 33.01(b)"
  code := .CN
  sect := "5.13"
  words := "except that petit juries in a criminal case below the grade of felony shall be composed of \
    six persons"
  holding := "Six. Tex. Const. art. V, § 13 fixes a six-person petit jury in a district court criminal \
    case below the grade of felony, and art. 33.01(b) says the same. Art. 35.26(a)'s direction \
    to call twelve names cannot override the Constitution."
  changed := false

end CaseLaw

end TxLaw.Rules.CR.JurySizeAndPeremptoryChallenges
