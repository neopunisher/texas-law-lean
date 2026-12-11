import TxLaw.Rules.Core

/-!
# Penal Code §§ 12.35, 12.42, 12.425: repeat and habitual felony offenders

What punishment the text sets once the grade of the felony on trial and the
defendant's previous final felony convictions are known. Written from the
official text as downloaded (current through 2025). `S35.c1`, `S42.a`,
`S425.b` … are § 12.35(c)(1), § 12.42(a), § 12.425(b) …, each a `Bool` test.

Modelled: § 12.35(a), (c); § 12.42(a), (b), (c)(1) (not its fine), (d), (e),
and (f) with its date and kinds of commitment taken as given in `Prior.juvenile`;
§ 12.42(c)(2)–(4) as flags (their lists of offenses are not spelled out) with
the "except as provided" and "notwithstanding" clauses that order them;
§ 12.425(a)–(c); Family Code § 51.13(d) so far as it counts a juvenile
adjudication as a conviction.

Where two provisions speak to one set of facts and neither mentions the other,
that is a theorem with a witness (`a_and_d_both_speak`, `e_and_a_both_speak`,
`one_prior_serves_twice`, `c2_reaches_a_state_jail_felony` …), and `punishment`
names its choice. Most are
settled by ordinary construction (Government Code § 311.026, the special
provision prevails); they are recorded as choices, not announced as errors.

Not modelled: fines (§§ 12.35(b), 12.42(c)(1)); whether a conviction is
"final" and whether "previously" means before the offense or before the trial;
pleading and proof of enhancement allegations; the offense lists of
§ 12.42(c)(2)–(4), (g), (h), including which reading of (h)(2) is right; death
and life without parole under § 12.31; § 12.44; community supervision and
parole. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.PE.RepeatFelonyOffenders

/-! ## 1. Types -/

/-- How §§ 12.42 and 12.425 sort a previous felony conviction. -/
inductive PriorKind where
  /-- "a state jail felony punishable under Section 12.35(a)" -/
  | stateJail
  /-- "a felony other than a state jail felony punishable under Section
  12.35(a)": first to third degree, a state jail felony punished under
  § 12.35(c), or a felony from outside the code (§ 12.41(1)). -/
  | other
  deriving DecidableEq, Repr

/-- One previous final felony conviction. -/
structure Prior where
  kind : PriorKind := .other
  /-- Day the previous offense occurred. § 12.42(d), § 12.425(b) -/
  offenseDay : Nat := 0
  /-- Days from that offense until its conviction became final, so that a
  conviction is never final before its own offense. § 12.42(d), § 12.425(b) -/
  daysToFinal : Nat := 0
  /-- Not a conviction but a juvenile adjudication of felony conduct followed
  by commitment, which § 12.42(f) and Family Code § 51.13(d) treat as a final
  felony conviction for some purposes only. -/
  juvenile : Bool := false
  /-- A felony under § 21.02 or § 21.03 or listed in Code of Criminal Procedure
  art. 42A.054(a), or one whose judgment has a deadly weapon finding under
  art. 42A.054(c) or (d). § 12.35(c)(2)(A)–(B) -/
  aggravated : Bool := false
  /-- Only for the dated rules of § 4: the day § 12.35(c)(2)(A) began to name
  this prior's offense in its own words (`date 2007 9 1` for § 21.02,
  `date 2011 9 1` for § 20A.03, `date 2025 9 1` for § 21.03). The default
  `⟨0⟩` is for a prior `aggravated` through the article 42.12 § 3g /
  article 42A.054 lists § 12.35(c)(2) has named since 1994. -/
  aggravatedListedSince : Day := ⟨0⟩
  /-- Only for the dated rules of § 4: a § 12.35(a) state jail felony
  (`kind := .stateJail`) whose punishment was raised under former
  § 12.42(a)(1)–(2) or § 12.425(a)–(b). It stays "punishable under Section
  12.35(a)" but was not "punished under" it, the words of former § 12.42(e)
  (1996–2011). -/
  enhanced : Bool := false
  /-- Only for the dated rules of § 4: a state jail felony punished under
  § 12.35(c) (so `kind := .other`). It is one of the "two state jail felonies"
  of former § 12.42(a)(1) (1996–2011). -/
  stateJailUnder35c : Bool := false
  deriving DecidableEq, Repr

/-- The day the previous conviction became final. -/
def Prior.finalDay (p : Prior) : Nat := p.offenseDay + p.daysToFinal

/-- "a felony other than a state jail felony punishable under Section 12.35(a)" -/
def Prior.isOther (p : Prior) : Bool :=
  match p.kind with
  | .other => true
  | .stateJail => false

/-- What is shown on the trial. -/
structure Facts where
  /-- Category of the offense on trial (§ 12.04), before any enhancement. -/
  grade : Grade
  /-- A deadly weapon was used or exhibited and the defendant used it or was a
  party who knew it would be. § 12.35(c)(1) -/
  deadlyWeapon : Bool := false
  /-- Previous final felony convictions (and counted adjudications). -/
  priors : List Prior := []
  /-- The offense on trial is one listed in § 12.42(c)(2)(A). -/
  c2A : Bool := false
  /-- The defendant "has been previously convicted" of an offense listed in
  § 12.42(c)(2)(B), as widened by (g) and narrowed by (c)(5). -/
  c2B : Bool := false
  /-- Everything § 12.42(c)(3) asks: an offense under § 22.021 otherwise
  punishable under § 22.021(f), and a previous conviction described in (A) or
  (B). Such facts are also within (c)(2)(A)(i) and (B)(ii) or (v), so `c2A` and
  `c2B` go with it. -/
  c3shown : Bool := false
  /-- Everything § 12.42(c)(4) asks apart from its exception for (c)(3). -/
  c4shown : Bool := false
  /-- "civilly committed as a sexually violent predator under Chapter 841,
  Health and Safety Code, at the time of the offense". § 12.42(e) -/
  civillyCommitted : Bool := false
  /-- A minimum term in years fixed by the offense's own section: 25 under
  §§ 20A.02(b-1), 20A.03(e), 21.02(h), 22.021(f); 0 if none. -/
  ownFloorYears : Nat := 0
  /-- Only for the dated rules of § 4: the day the offense on trial joined the
  list that `c2A` reads (§ 12.42(d)(2)(A) from 1 September 1995, (c)(2)(A) from
  1 September 1997). The default `⟨0⟩` is for §§ 22.021, 20.04(a)(4) and
  30.02(d), listed from 1995; `date 1997 9 1` for § 22.011; `date 2007 9 1` for
  § 21.11(a)(1); `date 2011 9 1` for § 20A.02(a)(7)–(8). -/
  c2AListedSince : Day := ⟨0⟩
  /-- Only for the dated rules of § 4: the day the previous conviction that
  makes `c2B` true joined the list ((d)(2)(B) from 1995, (c)(2)(B) from 1997).
  The default `⟨0⟩` is for §§ 43.25, 43.26, 21.11, 22.011, 22.021, 25.02,
  20.04(a)(4), 30.02(d); `date 1997 9 1` for a conviction in another state
  ((B)(v)) or a deferred adjudication ((g)); `date 2003 9 1` for § 43.23(h);
  `date 2007 9 1` for § 21.02; `date 2011 9 1` for § 20A.02(a)(7)–(8);
  `date 2025 9 1` for § 21.03. -/
  c2BListedSince : Day := ⟨0⟩
  deriving DecidableEq, Repr

/-- What the text says the defendant "shall be punished" by or for. -/
inductive Punishment where
  /-- "punished for a felony of the … degree", or the grade's own range. -/
  | forGrade (g : Grade)
  /-- "for life, or for any term of not more than 99 years or less than" `minYears`. -/
  | lifeOrTerm (minYears : Nat)
  /-- "for life". § 12.42(c)(2) -/
  | life
  /-- "for life without parole". § 12.42(c)(4) -/
  | lifeWithoutParole
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- "the second previous felony conviction is for an offense that occurred
subsequent to the first previous conviction having become final".
**A choice:** time is in whole days and "subsequent" is read as a later day. -/
def sequenced (ps : List Prior) : Bool :=
  ps.any fun p => ps.any fun q => decide (p.finalDay < q.offenseDay)

namespace S35

/-- § 12.35(c)(1): "a deadly weapon … was used or exhibited" -/
def c1 (f : Facts) : Bool := f.deadlyWeapon

/-- § 12.35(c)(2): "previously been finally convicted of any felony" of the
kinds in (A) or (B). A juvenile adjudication does not count: Family Code
§ 51.13(d) makes it a conviction "only for the purposes of" §§ 12.42(a), (b),
(c)(1) and 12.425. -/
def c2 (f : Facts) : Bool := f.priors.any fun p => p.aggravated && !p.juvenile

/-- § 12.35(c): a state jail felony that "shall be punished for a third degree felony". -/
def c (f : Facts) : Bool := f.grade == .stateJail && (c1 f || c2 f)

/-- § 12.35(a): "Except as provided by Subsection (c)", state jail for 180 days
to two years. This is the "state jail felony punishable under Section 12.35(a)". -/
def a (f : Facts) : Bool := f.grade == .stateJail && !(c1 f || c2 f)

end S35

namespace S42

/-- The condition (a), (b) and (c)(1) share: "previously been finally convicted
of a felony other than a state jail felony punishable under Section 12.35(a)".
By (f) a juvenile adjudication counts here. -/
def priorFelony (f : Facts) : Bool := f.priors.any (·.isOther)

/-- § 12.42(c)(2): convicted of a listed offense, and previously convicted of a listed offense. -/
def c2 (f : Facts) : Bool := f.c2A && f.c2B

/-- § 12.42(c)(3): "shall be punished for a capital felony". The offense on
trial is one under § 22.021, which § 22.021(e) makes a first degree felony. -/
def c3 (f : Facts) : Bool := f.c3shown && f.grade == .first

/-- § 12.42(c)(4): life without parole, "except as provided by Subdivision (3)". -/
def c4 (f : Facts) : Bool := f.c4shown && !c3 f

/-- § 12.42(a): "Except as provided by Subsection (c)(2)", third degree with a
previous felony "shall be punished for a felony of the second degree".
**A choice:** "trial of a felony of the third degree" is read by the offense's
category, so a state jail felony punished as third degree under § 12.35(c) is
not within (a); § 12.425(c) speaks to that case separately. The canon against
surplusage argues against this reading: on it, (a)'s "(c)(2)" exception has no
case, while on the other reading it has one (`a_exception_depends_on_reading`). -/
def a (f : Facts) : Bool := !c2 f && f.grade == .third && priorFelony f

/-- § 12.42(b): "Except as provided by Subsection (c)(2) or (c)(4)", second
degree with a previous felony "shall be punished for a felony of the first degree". -/
def b (f : Facts) : Bool := !(c2 f || c4 f) && f.grade == .second && priorFelony f

/-- § 12.42(c)(1): first degree with a previous felony, "for life, or for any
term of not more than 99 years or less than 15 years". -/
def c1 (f : Facts) : Bool := f.grade == .first && priorFelony f

/-- (d) and (e): "the trial of a felony offense other than a state jail felony
punishable under Section 12.35(a)". The words take in a state jail felony
within § 12.35(c), and a capital felony. -/
def reach (f : Facts) : Bool := f.grade.isFelony && !S35.a f

/-- § 12.42(e): "Notwithstanding Subsection (c) or (d)", civilly committed at
the time of the offense: life, or 25 to 99 years. -/
def e (f : Facts) : Bool := reach f && f.civillyCommitted

/-- § 12.42(d): "Except as provided by Subsection (c)(2), (c)(4), or (e)", two
previous felony convictions in sequence: life, or 25 to 99 years. A § 12.35(a)
state jail felony "may not be used", and (f) does not extend to (d), so a
juvenile adjudication is not used either. **A choice:** (d) gives way whenever
the conditions of (c)(2) are met, even where (c)(3) or (e) then displaces
(c)(2)'s own punishment (`c3_facts_are_c2_facts`); it gives way to (c)(4) only
where (c)(4) itself governs, that is, where (c)(3) does not displace it. -/
def d (f : Facts) : Bool :=
  !(c2 f || c4 f || e f) && reach f
    && sequenced (f.priors.filter fun p => p.isOther && !p.juvenile)

end S42

namespace S425

/-- § 12.425(a): on trial of a § 12.35(a) state jail felony, "two state jail
felonies punishable under Section 12.35(a)": third degree.
**A choice:** § 12.425 does not say whether a juvenile adjudication counts and
§ 12.42(f) names only its own subsections; Family Code § 51.13(d) says it
counts for "Section 12.425", and that is followed throughout this section. -/
def a (f : Facts) : Bool := S35.a f && 2 ≤ f.priors.countP (fun p => !p.isOther)

/-- § 12.425(b): on trial of a § 12.35(a) state jail felony, "two felonies
other than a state jail felony punishable under Section 12.35(a)" in sequence:
second degree. -/
def b (f : Facts) : Bool := S35.a f && sequenced (f.priors.filter (·.isOther))

/-- § 12.425(c): on trial of "a state jail felony for which punishment may be
enhanced under Section 12.35(c)", one previous felony other than a § 12.35(a)
state jail felony: second degree. -/
def c (f : Facts) : Bool := S35.c f && f.priors.any (·.isOther)

end S425

/-- The punishment before §§ 12.42 and 12.425: § 12.35(c) for a state jail
felony within it, otherwise the range of the offense's own grade (§§ 12.31–12.35(a)). -/
def base (f : Facts) : Punishment :=
  if S35.c f then .forGrade .third else .forGrade f.grade

/-- Every enhanced punishment the words of §§ 12.42 and 12.425 call for on
these facts, after giving effect to each "notwithstanding" clause: (c)(2), (3)
and (4) displace (c)(1); (3) and (4) displace (2); (e) displaces all of (c).
The "except as provided" clauses are already inside `S42.a`, `b`, `c4`, `d`. -/
def enhancements (f : Facts) : List Punishment :=
  (if S42.e f then [.lifeOrTerm 25] else [])
  ++ (if S42.c3 f && !S42.e f then [.forGrade .capital] else [])
  ++ (if S42.c4 f && !S42.e f then [.lifeWithoutParole] else [])
  ++ (if S42.c2 f && !(S42.c3 f || S42.c4 f || S42.e f) then [.life] else [])
  ++ (if S42.c1 f && !(S42.c2 f || S42.c3 f || S42.c4 f || S42.e f) then [.lifeOrTerm 15] else [])
  ++ (if S42.d f then [.lifeOrTerm 25] else [])
  ++ (if S42.b f then [.forGrade .first] else [])
  ++ (if S42.a f then [.forGrade .second] else [])
  ++ (if S425.b f then [.forGrade .second] else [])
  ++ (if S425.c f then [.forGrade .second] else [])
  ++ (if S425.a f then [.forGrade .third] else [])

/-- One punishment for the facts, following the text's own ordering clauses
where it has them. **A choice** wherever `enhancements` has more than one
entry, since the text then does not say which governs: the heavier is taken.
So (e) over (a), (b) and § 12.425(c) (`e_and_a_both_speak`); (d) over (a), (b),
(c)(1) and § 12.425(c); (c)(2) and (c)(4) over § 12.425(c); (c)(4) over (a),
which excepts only (c)(2); and § 12.425(b) over § 12.425(a).
A capital felony is left to § 12.31, although the words of (d) and (e) reach
it (`d_words_reach_a_capital_felony`). -/
def punishment (f : Facts) : Punishment :=
  if f.grade == .capital then .forGrade .capital
  else if S42.e f then .lifeOrTerm 25
  else if S42.c3 f then .forGrade .capital
  else if S42.c4 f then .lifeWithoutParole
  else if S42.c2 f then .life
  else if S42.d f then .lifeOrTerm 25
  else if S42.c1 f then .lifeOrTerm 15
  else if S42.b f then .forGrade .first
  else if S42.a f then .forGrade .second
  else if S425.b f || S425.c f then .forGrade .second
  else if S425.a f then .forGrade .third
  else base f

/-- The shortest confinement a punishment allows (`minConfinement` for a grade). -/
def minimum : Punishment → Term
  | .forGrade g => minConfinement g
  | .lifeOrTerm n => .years n
  | .life | .lifeWithoutParole => .life

/-- A term in days; `none` for life. A year is counted as 365 days, which only
matters when "180 days" is set against whole years. -/
def termDays : Term → Option Nat
  | .none => some 0
  | .days n => some n
  | .years n => some (365 * n)
  | .life => none

/-- `a` is at least as long as `b`. -/
def noShorter (a b : Term) : Bool :=
  match termDays a, termDays b with
  | none, _ => true
  | some _, none => false
  | some x, some y => y ≤ x

/-- **A choice:** where the offense's own section fixes a higher minimum than
the enhanced range, the higher is reported; only such a sentence satisfies both. -/
def floor (f : Facts) : Term :=
  if noShorter (minimum (punishment f)) (.years f.ownFloorYears) then minimum (punishment f)
  else .years f.ownFloorYears

/-! ## 3. Statements and proofs -/

/-- Two previous felonies, the second committed 500 days after the first
conviction became final. Used in the witnesses below. -/
def twoInSequence : List Prior :=
  [{ offenseDay := 0, daysToFinal := 400 }, { offenseDay := 900, daysToFinal := 300 }]

/-- Previous § 12.35(a) state jail felonies alone, however many, never bring
(a), (b), (c)(1) or (d) into play. -/
theorem state_jail_priors_never_trigger_12_42 (f : Facts)
    (h : ∀ p ∈ f.priors, p.isOther = false) :
    S42.a f = false ∧ S42.b f = false ∧ S42.c1 f = false ∧ S42.d f = false := by
  have h1 : S42.priorFelony f = false := by
    simp only [S42.priorFelony, List.any_eq_false]; intro p hp; simp [h p hp]
  have h2 : (f.priors.filter fun p => p.isOther && !p.juvenile) = [] := by
    simp only [List.filter_eq_nil_iff]; intro p hp; simp [h p hp]
  simp [S42.a, S42.b, S42.c1, S42.d, h1, h2, sequenced]

/-- Whoever meets (d) meets the one-conviction condition too: on the trial of
a third, second or first degree felony (d) never speaks without (a), (b) or
(c)(1) speaking as well. -/
theorem d_implies_repeat (f : Facts) (h : S42.d f = true) :
    (f.grade = .third → S42.a f = true) ∧ (f.grade = .second → S42.b f = true)
      ∧ (f.grade = .first → S42.c1 f = true) := by
  simp only [S42.d, sequenced, Bool.and_eq_true, List.any_eq_true, List.mem_filter,
    Bool.not_eq_true', Bool.or_eq_false_iff] at h
  obtain ⟨⟨⟨⟨hc2, hc4⟩, _⟩, _⟩, p, ⟨hp, hpo, _⟩, _⟩ := h
  have h1 : S42.priorFelony f = true := by
    simp only [S42.priorFelony, List.any_eq_true]
    exact ⟨p, hp, hpo⟩
  simp_all [S42.a, S42.b, S42.c1]

/-- **(a) and (d) both speak, and neither mentions the other.** A third degree
felony with two sequenced previous felonies: second degree (2 to 20 years)
under (a), 25 to 99 years or life under (d). (d) is the narrower provision and
`punishment` follows it. -/
theorem a_and_d_both_speak :
    ∃ f : Facts, S42.a f = true ∧ S42.d f = true
      ∧ enhancements f = [.lifeOrTerm 25, .forGrade .second]
      ∧ punishment f = .lifeOrTerm 25 :=
  ⟨{ grade := .third, priors := twoInSequence }, by decide⟩

/-- **(e) and (a) both speak.** (e) is "notwithstanding Subsection (c) or (d)"
but does not mention (a), (b) or § 12.425; (a) excepts only (c)(2). A third
degree felony, one previous felony, civil commitment shown: 2 to 20 years under
(a), 25 to 99 years or life under (e), with no sentence satisfying both. For a
second degree felony the ranges of (b) (5 to 99 or life) and (e) overlap from 25
years up, so there the two can be read together (Government Code § 311.026(a)).
`punishment` follows (e). -/
theorem e_and_a_both_speak :
    ∃ f : Facts, S42.a f = true ∧ S42.e f = true
      ∧ enhancements f = [.lifeOrTerm 25, .forGrade .second]
      ∧ punishment f = .lifeOrTerm 25 :=
  ⟨{ grade := .third, priors := [{}], civillyCommitted := true }, by decide⟩

/-- When (d) applies and (c)(3) does not, no other provision that speaks to
the same facts sets a higher minimum than (d)'s 25 years. -/
theorem habitual_floor_dominates (f : Facts) (hd : S42.d f = true) (h3 : S42.c3 f = false)
    (p : Punishment) (hp : p ∈ enhancements f) : noShorter (.years 25) (minimum p) = true := by
  have hd' := hd
  simp only [S42.d, Bool.and_eq_true, Bool.not_eq_true', Bool.or_eq_false_iff] at hd'
  obtain ⟨⟨⟨⟨hc2, hc4⟩, he⟩, _⟩, _⟩ := hd'
  have hall : (enhancements f).all (fun p => noShorter (.years 25) (minimum p)) = true := by
    simp only [enhancements, hd, h3, hc2, hc4, he, Bool.false_eq_true,
      Bool.or_self, Bool.not_false, Bool.and_true, ↓reduceIte]
    repeat' split
    all_goals decide
  exact List.all_eq_true.mp hall p hp

/-- (d) names "(c)(2), (c)(4), or (e)" as its exceptions, not (c)(3). But
facts within (c)(3), § 22.021 on trial and a previous § 22.021 conviction, are
always within (c)(2)(A)(i) and (B)(ii) or (v) as well, and (d) does give way to
(c)(2); so only (c)(3) speaks. The second line drops the (c)(2) flags to show
what (d) would add if its exception were read to need (c)(2) itself to govern. -/
theorem c3_facts_are_c2_facts :
    enhancements { grade := .first, c3shown := true, c2A := true, c2B := true,
                   priors := twoInSequence } = [.forGrade .capital]
    ∧ enhancements { grade := .first, c3shown := true, priors := twoInSequence }
        = [.forGrade .capital, .lifeOrTerm 25] := by decide

/-- **(e) is "notwithstanding Subsection (c)", all of it.** On the same listed
offense and previous conviction, showing that the defendant was a civilly
committed sexually violent predator replaces the mandatory life of (c)(2), and
the life without parole of (c)(4), with a range that starts at 25 years. -/
theorem e_replaces_mandatory_life :
    punishment { grade := .first, c2A := true, c2B := true } = .life
    ∧ punishment { grade := .first, c2A := true, c2B := true, civillyCommitted := true }
        = .lifeOrTerm 25
    ∧ punishment { grade := .first, c4shown := true } = .lifeWithoutParole
    ∧ enhancements { grade := .first, c4shown := true, civillyCommitted := true }
        = [.lifeOrTerm 25] := by decide

/-- **The words of (d) reach a capital felony**, "a felony offense other than
a state jail felony punishable under Section 12.35(a)", though the section
heading speaks of first, second and third degree (and Government Code § 311.024
says a heading does not limit the text). `punishment` leaves it to § 12.31. -/
theorem d_words_reach_a_capital_felony :
    ∃ f : Facts, f.grade = .capital ∧ S42.d f = true ∧ punishment f = .forGrade .capital :=
  ⟨{ grade := .capital, priors := twoInSequence }, by decide⟩

/-- **§ 12.425 has no rule for one of each.** One previous § 12.35(a) state
jail felony and one other felony are neither "two state jail felonies" for (a)
nor "two felonies other than a state jail felony" for (b). -/
theorem one_of_each_is_two_of_neither (f : Facts) (p q : Prior)
    (hp : p.isOther = false) (hq : q.isOther = true) (h : f.priors = [p, q]) :
    S425.a f = false ∧ S425.b f = false := by
  have hs : ¬ (q.finalDay < q.offenseDay) := by simp [Prior.finalDay]
  simp [S425.a, S425.b, h, hp, hq, sequenced, hs]

/-- So a worse record can draw the lighter punishment. On trial for a state
jail felony, two previous state jail felonies mean third degree (2 to 10
years); replace one of them with a previous felony of a higher grade (one
outside § 12.35(c)(2)) and the punishment is the unenhanced 180 days to 2 years. -/
theorem worse_record_lighter_punishment :
    punishment { grade := .stateJail, priors := [{ kind := .stateJail }, { kind := .stateJail }] }
        = .forGrade .third
    ∧ punishment { grade := .stateJail, priors := [{ kind := .stateJail }, { kind := .other }] }
        = .forGrade .stateJail := by decide

/-- **One previous conviction can serve twice.** A single previous felony
listed in art. 42A.054(a) makes a state jail felony punishable as third degree
under § 12.35(c)(2), and is also "a felony other than a state jail felony" for
§ 12.425(c): second degree, 2 to 20 years. Neither provision asks for a
different conviction; the model follows the words. -/
theorem one_prior_serves_twice :
    ∃ f : Facts, f.priors.length = 1 ∧ S35.c2 f = true ∧ S425.c f = true
      ∧ base f = .forGrade .third ∧ punishment f = .forGrade .second :=
  ⟨{ grade := .stateJail, priors := [{ aggravated := true }] }, by decide⟩

/-- The same § 12.35(c)(2) takes a state jail felony out of § 12.425(b) and
into § 12.42(d). Two sequenced previous felonies mean second degree under
§ 12.425(b); if one of them is an art. 42A.054(a) felony the offense is no
longer "punishable under Section 12.35(a)", and (d) gives 25 to 99 years or
life, alongside § 12.425(c)'s second degree. -/
theorem aggravated_prior_moves_state_jail_to_d :
    punishment { grade := .stateJail, priors := twoInSequence } = .forGrade .second
    ∧ enhancements { grade := .stateJail, priors :=
        [{ offenseDay := 0, daysToFinal := 400, aggravated := true },
         { offenseDay := 900, daysToFinal := 300 }] }
      = [.lifeOrTerm 25, .forGrade .second] := by decide

/-- A juvenile adjudication is a conviction for (a), (b), (c)(1) and § 12.425
but not for (d). Two sequenced adjudications enhance a first degree felony
only under (c)(1), yet on a state jail felony they satisfy § 12.425(b), that
section's own two-in-sequence rule. -/
theorem juvenile_adjudications_stop_short_of_d :
    let js : List Prior := [{ offenseDay := 0, daysToFinal := 200, juvenile := true },
                            { offenseDay := 700, daysToFinal := 200, juvenile := true }]
    S42.d { grade := .first, priors := js } = false
    ∧ punishment { grade := .first, priors := js } = .lifeOrTerm 15
    ∧ S425.b { grade := .stateJail, priors := js } = true := by decide

/-- A model sanity check, not a statement about the statute: `punishment`
always picks an entry of `enhancements`, or the base punishment when nothing
enhances, so the ordering in `punishment` never invents a range. -/
theorem punishment_is_given (f : Facts) (hg : f.grade ≠ .capital) :
    (enhancements f = [] ∧ punishment f = base f) ∨ punishment f ∈ enhancements f := by
  have hcap : (f.grade == .capital) = false := by simp [hg]
  have key : ∀ p, punishment f = p → (enhancements f = [] ∧ p = base f) ∨ p ∈ enhancements f := by
    intro p hp
    simp only [punishment, hcap, Bool.false_eq_true, ↓reduceIte] at hp
    repeat' split at hp
    all_goals (subst hp; simp_all [enhancements])
  exact key _ rfl

/-- **Outside the overlaps above the text gives one answer.** With no civil
commitment shown and neither two-in-sequence rule met, at most one enhancement
speaks. The last two hypotheses say a listed offense on trial is first or
second degree: so the sections in (c)(2)(A) provide, apart from the state jail
form of § 22.011 (`c2AOffenses`); for (c)(4) it is assumed, not checked here. -/
theorem at_most_one_enhancement (f : Facts)
    (he : S42.e f = false) (hd : S42.d f = false) (hb : S425.b f = false)
    (h2 : f.c2A = true → f.grade = .second ∨ f.grade = .first)
    (h4 : f.c4shown = true → f.grade = .second ∨ f.grade = .first) :
    (enhancements f).length ≤ 1 := by
  simp only [enhancements, he, hd, hb]
  cases h2a : f.c2A <;> cases h3s : f.c3shown <;> cases h4s : f.c4shown <;> cases hgr : f.grade <;>
    simp [S42.a, S42.b, S42.c1, S42.c2, S42.c3, S42.c4, S425.a, S425.c, S35.a, S35.c,
      h2a, h3s, h4s, hgr] at * <;>
    (repeat' split) <;> simp_all

/-- An enhancement never lowers the grade the defendant is punished for. -/
theorem never_lowers_the_grade (f : Facts) (g : Grade) (h : punishment f = .forGrade g) :
    f.grade ≤ g := by
  show f.grade.rank ≤ g.rank
  simp only [punishment, base] at h
  cases hgr : f.grade <;>
    simp [S42.a, S42.b, S42.c1, S42.c3, S425.a, S425.b, S425.c, S35.a, S35.c, hgr] at h <;>
    (repeat' split at h) <;> (try cases h) <;> simp_all [Grade.rank]

/-- Nor the minimum term: the enhanced floor is never below the floor of the
offense's own grade. -/
theorem never_lowers_the_grade_floor (f : Facts) :
    noShorter (minimum (punishment f)) (minConfinement f.grade) = true := by
  simp only [punishment, base]
  cases hgr : f.grade <;>
    simp [S42.a, S42.b, S42.c1, S42.c3, S42.e, S42.d, S42.reach, S425.a, S425.b, S425.c,
      S35.a, S35.c, hgr, Grade.isFelony, Grade.rank] <;>
    (repeat' split) <;> first | decide | simp_all

/-- **But it can sit below a floor the offense's own section fixes.**
Continuous sexual abuse under § 21.02 is first degree with a 25 year minimum
(§ 21.02(h)) and is not listed in (c)(2)(A). With one previous felony that is
not of the kind (c)(4) asks for, (c)(1) says "any term of not more than 99
years or less than 15 years". Both are satisfied only from 25 years up, which
is what `floor` reports. -/
theorem c1_floor_below_the_offense_floor :
    ∃ f : Facts, f.ownFloorYears = 25 ∧ S42.c1 f = true
      ∧ minimum (punishment f) = .years 15 ∧ floor f = .years 25 :=
  ⟨{ grade := .first, ownFloorYears := 25, priors := [{}] }, by decide⟩

/-- The categories that the sections listed in § 12.42(c)(2)(A) give their
offenses: § 20A.02(b), § 21.11(d), § 22.021(e), § 22.011(f), § 20.04(c)–(d),
§ 30.02(d). -/
def c2AOffenses : List (String × List Grade) :=
  [("20A.02(a)(7), (8)", [.first]), ("21.11(a)(1)", [.second]), ("22.021", [.first]),
   ("22.011", [.stateJail, .second, .first]), ("20.04(a)(4)", [.second, .first]),
   ("30.02, punishable under (d)", [.first])]

/-- **(a)'s "Except as provided by Subsection (c)(2)" turns on the reading of
"felony of the third degree".** On the category reading chosen in `S42.a`, the
exception is surplusage: no offense in (c)(2)(A) has the third degree as its
category (the first line, checked against the table `c2AOffenses` transcribed
from those sections). On the other reading it has work: a § 22.011(f)(2) state
jail felony with a previous § 22.011 conviction (listed in art. 42A.054(a)(8))
is "punished for a third degree felony" under § 12.35(c)(2)(A), and the same
facts meet (c)(2)(A)(i) and (B)(ii); (a) read by punishment would speak, and its
exception is what lets (c)(2) govern. This is an argument about which reading
is right, recorded as a choice, not a defect in the law. -/
theorem a_exception_depends_on_reading :
    c2AOffenses.all (fun o => !o.2.contains .third) = true
    ∧ ∃ f : Facts, f.grade = .stateJail ∧ S35.c2 f = true ∧ S42.c2 f = true
        ∧ ((f.grade == .third || S35.c f) && S42.priorFelony f) = true
        ∧ S42.a f = false ∧ punishment f = .life :=
  ⟨by decide, { grade := .stateJail, c2A := true, c2B := true,
                priors := [{ aggravated := true }] }, by decide⟩

/-- **(c)(2) reaches a state jail felony.** § 22.011(f)(2) makes one form of
sexual assault a state jail felony, and (c)(2)(A)(i) lists "22.011" without
regard to grade: 180 days to 2 years under § 12.35(a), life under (c)(2) once
a listed previous conviction is shown. The witness's previous conviction is one
in (c)(2)(B) but outside § 12.35(c)(2), such as a § 25.02 felony (listed in
(B)(ii), not in art. 42A.054(a)), so the offense stays within § 12.35(a).
`punishment` follows (c)(2), the special provision; §§ 12.35 and 12.425 do not
mention it. -/
theorem c2_reaches_a_state_jail_felony :
    c2AOffenses.any (fun o => o.2.contains .stateJail) = true
    ∧ ∃ f : Facts, S35.a f = true ∧ base f = .forGrade .stateJail ∧ punishment f = .life :=
  ⟨by decide, { grade := .stateJail, c2A := true, c2B := true, priors := [{}] }, by decide⟩

/-- **A reference to a section that is not there.** § 12.42(f) counts an
adjudication followed by commitment "to a post-adjudication secure correctional
facility under Section 54.04011, Family Code". The Family Code as published
has no § 54.04011 (chapter 54 runs 54.0401, 54.04012, 54.04013). A 2013
§ 54.04011 was redesignated § 54.04012 in 2015, but that section is the
trafficked persons program, not the secure facility (f) describes. -/
theorem f_cites_a_missing_section :
    Dangling.absent corpus ⟨7, 13, .FA, 0x35342E3034303131⟩ = true := by decide +kernel

#guard keyOf "54.04011" == 0x35342E3034303131
#guard !citesExist [(.FA, "54.04011")]

-- Worked case: two previous felonies, the second committed before the first was final: not (d).
example : punishment { grade := .second, priors :=
    [{ offenseDay := 0, daysToFinal := 400 }, { offenseDay := 100, daysToFinal := 500 }] }
    = .forGrade .first := by decide

/-- Every section read for this file. -/
def cites : List (Code × String) :=
  [(.PE, "12.35"), (.PE, "12.42"), (.PE, "12.425"), (.PE, "1.07"), (.PE, "12.04"),
   (.PE, "12.31"), (.PE, "12.32"), (.PE, "12.33"), (.PE, "12.34"), (.PE, "12.41"),
   (.PE, "12.46"), (.PE, "20.04"), (.PE, "20A.02"), (.PE, "20A.03"), (.PE, "21.02"),
   (.PE, "21.03"), (.PE, "21.11"), (.PE, "22.011"), (.PE, "22.021"), (.PE, "30.02"),
   (.PE, "43.25"), (.CR, "42.015"), (.CR, "42A.054"), (.CR, "42A.105"), (.CR, "62.001"),
   (.FA, "51.13"), (.FA, "54.03"), (.FA, "54.04"), (.FA, "54.05"),
   (.GV, "311.024"), (.GV, "311.026")]

#guard citesExist cites

namespace CaseLaw

/-- `sequenced`, and through it `S42.d` and `S425.b`. -/
def subsequentSameDay : OpenQuestion where
  sections := [(.PE, "12.42"), (.PE, "12.425")]
  question := "Under § 12.42(d) and § 12.425(b), is a second offense committed on the same \
    day the first conviction became final one that \"occurred subsequent to\" it becoming final?"
  assumed := "No: time is counted in whole days and \"subsequent\" means a strictly later day (`sequenced`)."

/-- `S42.a`, `punishment`, `a_exception_depends_on_reading`. -/
def thirdDegreeByCategory : OpenQuestion where
  sections := [(.PE, "12.42"), (.PE, "12.35"), (.PE, "12.425")]
  question := "Is a state jail felony \"punished for a third degree felony\" under § 12.35(c) \
    on \"trial of a felony of the third degree\" within § 12.42(a), so that (a) and its \
    \"(c)(2)\" exception apply to it?"
  assumed := "No: (a) is read by the offense's own category; § 12.425(c) alone governs that \
    case (`S42.a`)."

/-- `S42.d`, `enhancements`, `punishment`, `c3_facts_are_c2_facts`. -/
def dYieldsToC2 : OpenQuestion where
  sections := [(.PE, "12.42")]
  question := "Does § 12.42(d)'s \"Except as provided by Subsection (c)(2), (c)(4), or (e)\" \
    exclude (d) whenever the conditions of (c)(2) are met, even where (c)(3) or (e) displaces \
    (c)(2)'s punishment; and does it exclude (d) where (c)(4)'s conditions are met but (c)(3) \
    displaces (c)(4)?"
  assumed := "(d) gives way whenever (c)(2)'s conditions are met, but to (c)(4) only where \
    (c)(4) itself governs (`S42.d`)."

/-- `punishment` (its ordering where `enhancements` has more than one entry),
`a_and_d_both_speak`, `e_and_a_both_speak`. -/
def overlappingEnhancements : OpenQuestion where
  sections := [(.PE, "12.42"), (.PE, "12.425")]
  question := "Where more than one of § 12.42(a), (b), (c), (d), (e) and § 12.425(a), (b), (c) \
    applies to the same facts and the text has no ordering clause between them (e.g. (e) and \
    (a), (d) and (b), (c)(4) and (a), § 12.425(b) and (a)), which punishment governs?"
  assumed := "The heavier one (`punishment`): (e) over (a), (b) and § 12.425(c); (d) over (a), \
    (b), (c)(1) and § 12.425(c); (c)(2) and (c)(4) over § 12.425(c); (c)(4) over (a); \
    § 12.425(b) over § 12.425(a)."

/-- `punishment`, `c2_reaches_a_state_jail_felony`. -/
def c2OverStateJail : OpenQuestion where
  sections := [(.PE, "12.42"), (.PE, "12.35"), (.PE, "22.011")]
  question := "Does § 12.42(c)(2)'s mandatory life sentence apply to a § 22.011 offense that is a \
    state jail felony punishable under § 12.35(a), which § 12.35 and § 12.425 do not except?"
  assumed := "Yes: (c)(2), as the special provision, is followed over § 12.35(a) (`punishment`)."

/-- `punishment` (its first line), `d_words_reach_a_capital_felony`. -/
def capitalFelonyOnTrial : OpenQuestion where
  sections := [(.PE, "12.42"), (.PE, "12.31")]
  question := "§ 12.42(d) and (e) reach \"a felony offense other than a state jail felony \
    punishable under Section 12.35(a)\", which in words includes a capital felony. Do they \
    displace § 12.31 for a capital felony on trial?"
  assumed := "No: a capital felony on trial is punished under § 12.31 (`punishment`)."

/-- `floor`. -/
def ownMinimumSurvives : OpenQuestion where
  sections := [(.PE, "12.42"), (.PE, "12.425")]
  question := "Where the offense's own section fixes a minimum term higher than the minimum of \
    the enhanced range under § 12.42 or § 12.425, does that higher minimum still apply?"
  assumed := "Yes: the higher of the two minimums is the floor (`floor`)."

theorem subsequentSameDay_settled : Settled subsequentSameDay := sorry
theorem thirdDegreeByCategory_settled : Settled thirdDegreeByCategory := sorry
theorem dYieldsToC2_settled : Settled dYieldsToC2 := sorry
theorem overlappingEnhancements_settled : Settled overlappingEnhancements := sorry
theorem c2OverStateJail_settled : Settled c2OverStateJail := sorry
theorem capitalFelonyOnTrial_settled : Settled capitalFelonyOnTrial := sorry
theorem ownMinimumSurvives_settled : Settled ownMinimumSurvives := sorry

end CaseLaw

end TxLaw.Rules.PE.RepeatFelonyOffenders
