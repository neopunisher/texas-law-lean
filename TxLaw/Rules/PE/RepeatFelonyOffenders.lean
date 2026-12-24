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
adjudication as a conviction, with S.B. 511's date for counting one under
§ 12.425 (`S425.counts`).

One previous conviction is used once (`oneUse`). The words of §§ 12.35, 12.42
and 12.425 do not say whether a conviction that is an element of the offense, or
that makes a state jail felony third degree under § 12.35(c)(2), may be used
again to enhance, and § 12.46 speaks only of a "subsequent use". Read
cumulatively, § 12.35(c)(2) would hardly ever yield the third degree it names,
since the same conviction would at once satisfy § 12.425(c)
(`cumulative_reading_empties_c2`; Government Code § 311.021(2), which Penal Code
§ 1.05(b) applies, presumes "the entire statute is intended to be effective").
The Court of Criminal Appeals bars the second use (the `Ruling`
`oneConvictionTwoUses_ruling`), and that is followed.

Where two provisions speak to one set of facts and neither mentions the other,
that is a theorem with a witness (`a_and_d_both_speak`, `e_and_a_both_speak`,
`c2_reaches_a_state_jail_felony` …), and `punishment`
names its choice. Most are
settled by ordinary construction (Government Code § 311.026, the special
provision prevails); they are recorded as choices, not announced as errors.

§ 4 dates all of this: it reads every act that amended §§ 12.35, 12.42 and
12.425 from 1 September 1994 (`punishmentOn`).

Not modelled: fines (§§ 12.35(b), 12.42(c)(1)); whether a conviction is
"final" and whether "previously" means before the offense or before the trial;
pleading and proof of enhancement allegations; whether the conviction that makes
`c2B` or `c4shown` true is one already used; the construction of former Penal
Code § 31.03 that keeps a felony theft from enhancing a theft already raised by
prior theft convictions (*Rawlings*, *Ex parte Firo*); the offense lists of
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
  /-- Read for a `juvenile` prior only: the day the first element of the
  delinquent conduct occurred, which S.B. 511 (83R) § 12 asks before § 12.425
  counts the adjudication (`S425.counts`). The default is 1 December 2013, the
  first day S.B. 511 reaches. -/
  conductDay : Day := date 2013 12 1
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
  /-- The State uses this conviction to prove an element of the offense on trial
  (possession of a firearm by a felon, escape from a felony sentence), so it
  cannot also enhance (`oneConvictionTwoUses_ruling`). -/
  element : Bool := false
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
  /-- Only for the dated rules of § 4: the day the offense on trial and the
  previous conviction that make `c4shown` true joined § 12.42(c)(4) (added
  1 September 2007). The default `⟨0⟩` is for § 21.02; `date 2011 9 1` for
  §§ 22.021 and 20A.03; `date 2013 9 1` for any other "sexually violent offense"
  ((h), committed on or after the defendant's 18th birthday). -/
  c4ListedSince : Day := ⟨0⟩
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

/-! ### One conviction, one use -/

/-- Do the previous convictions still free for enhancement pass `test`? One used
as an element of the offense is not free. When `spend` (§ 12.35(c)(2) is what
makes the offense third degree), one conviction that satisfies it (`spendable`)
is used up as well; the State chooses which to allege there, so `test` need
only hold for some choice. -/
def oneUse (spend : Bool) (spendable : Prior → Bool) (ps : List Prior)
    (test : List Prior → Bool) : Bool :=
  let free := ps.filter (fun p => !p.element)
  if spend then free.any (fun p => spendable p && test (free.erase p)) else test free

namespace S35

/-- § 12.35(c)(1): "a deadly weapon … was used or exhibited" -/
def c1 (f : Facts) : Bool := f.deadlyWeapon

/-- § 12.35(c)(2): "previously been finally convicted of any felony" of the
kinds in (A) or (B). A juvenile adjudication does not count: Family Code
§ 51.13(d) makes it a conviction "only for the purposes of" §§ 12.42(a), (b),
(c)(1) and 12.425. Nor does a conviction used as an element of the offense. -/
def c2 (f : Facts) : Bool := f.priors.any fun p => p.aggravated && !p.juvenile && !p.element

/-- § 12.35(c): a state jail felony that "shall be punished for a third degree felony". -/
def c (f : Facts) : Bool := f.grade == .stateJail && (c1 f || c2 f)

/-- § 12.35(a): "Except as provided by Subsection (c)", state jail for 180 days
to two years. This is the "state jail felony punishable under Section 12.35(a)". -/
def a (f : Facts) : Bool := f.grade == .stateJail && !(c1 f || c2 f)

end S35

/-- `oneUse` on today's text: a conviction is spent under § 12.35(c)(2) only when
the offense is third degree and no deadly weapon in this offense (§ 12.35(c)(1))
already makes it so. -/
def once (f : Facts) (test : List Prior → Bool) : Bool :=
  oneUse (S35.c f && !S35.c1 f) (fun p => p.aggravated && !p.juvenile) f.priors test

namespace S42

/-- The condition (a), (b) and (c)(1) share: "previously been finally convicted
of a felony other than a state jail felony punishable under Section 12.35(a)".
By (f) a juvenile adjudication counts here. The conviction must be one not
already used (`once`). -/
def priorFelony (f : Facts) : Bool := once f (·.any (·.isOther))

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
    && once f (fun ps => sequenced (ps.filter fun p => p.isOther && !p.juvenile))

end S42

namespace S425

/-- May § 12.425 use this previous conviction, so far as it is a juvenile
adjudication? Family Code § 51.13(d) makes one "a final felony conviction only
for the purposes of Sections 12.42(a), (b), and (c)(1) or Section 12.425". S.B.
511 (83R) § 1 added "or Section 12.425", and its § 12 applies the Act "only to
conduct that occurs on or after" 1 December 2013, "and the former law is
continued in effect" for earlier conduct; conduct is earlier "if any element of
the conduct occurred before that date". The former § 51.13(d) did not name
§ 12.425.
**A choice:** "conduct" is the juvenile's delinquent conduct, not the offense on
trial: S.B. 511 is a juvenile act, its § 12 says "conduct" and not "offense", and
H.B. 327's like clause on "conduct" (1996) is written into §§ 12.42(f) and
51.13(d) as the day of the juvenile's conduct. § 51.13(d) as it now reads sets the December 2013
date only beside commitments under § 54.04011 (S.B. 1149, 84R), not beside those
to the Juvenile Justice Department. -/
def counts (p : Prior) : Bool := !p.juvenile || decide (date 2013 12 1 ≤ p.conductDay)

/-- § 12.425(a): on trial of a § 12.35(a) state jail felony, "two state jail
felonies punishable under Section 12.35(a)": third degree.
**A choice:** § 12.425 does not say whether a juvenile adjudication counts and
§ 12.42(f) names only its own subsections; Family Code § 51.13(d) says it
counts for "Section 12.425", and that is followed throughout this section, for
conduct S.B. 511 reaches (`counts`). -/
def a (f : Facts) : Bool :=
  S35.a f && once f (fun ps => decide (2 ≤ ps.countP (fun p => !p.isOther && counts p)))

/-- § 12.425(b): on trial of a § 12.35(a) state jail felony, "two felonies
other than a state jail felony punishable under Section 12.35(a)" in sequence:
second degree. -/
def b (f : Facts) : Bool :=
  S35.a f && once f (fun ps => sequenced (ps.filter fun p => p.isOther && counts p))

/-- § 12.425(c): on trial of "a state jail felony for which punishment may be
enhanced under Section 12.35(c)", one previous felony other than a § 12.35(a)
state jail felony: second degree. An adjudication counts here as in (a) and
(b) (`counts`), not through § 12.42(f) as `S42.priorFelony` does. -/
def c (f : Facts) : Bool := S35.c f && once f (·.any fun p => p.isOther && counts p)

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

/-- Whatever passes `oneUse` passes the test on some of the previous convictions,
none of them taken twice. -/
theorem oneUse_some {spend : Bool} {sp : Prior → Bool} {ps : List Prior}
    {test : List Prior → Bool} (h : oneUse spend sp ps test = true) :
    ∃ l : List Prior, l.Sublist ps ∧ test l = true := by
  simp only [oneUse] at h
  split at h
  · simp only [List.any_eq_true, Bool.and_eq_true] at h
    obtain ⟨p, _, _, ht⟩ := h
    exact ⟨_, List.erase_sublist.trans List.filter_sublist, ht⟩
  · exact ⟨_, List.filter_sublist, h⟩

theorem oneUse_mono {spend : Bool} {sp : Prior → Bool} {ps : List Prior}
    {t₁ t₂ : List Prior → Bool} (ht : ∀ l, t₁ l = true → t₂ l = true)
    (h : oneUse spend sp ps t₁ = true) : oneUse spend sp ps t₂ = true := by
  simp only [oneUse] at h ⊢
  split
  · rename_i hs
    simp only [hs, ↓reduceIte, List.any_eq_true, Bool.and_eq_true] at h ⊢
    obtain ⟨p, hp, hsp, h1⟩ := h
    exact ⟨p, hp, hsp, ht _ h1⟩
  · rename_i hs
    simp only [hs] at h
    exact ht _ h

theorem oneUse_congr {spend : Bool} {sp sp' : Prior → Bool} {ps : List Prior}
    {test : List Prior → Bool} (h : ∀ p ∈ ps, sp p = sp' p) :
    oneUse spend sp ps test = oneUse spend sp' ps test := by
  simp only [oneUse]
  split
  · have key : ∀ (l : List Prior), (∀ p ∈ l, p ∈ ps) →
        l.any (fun p => sp p && test ((ps.filter fun p => !p.element).erase p))
          = l.any (fun p => sp' p && test ((ps.filter fun p => !p.element).erase p)) := by
      intro l
      induction l with
      | nil => intro _; rfl
      | cons a t ih =>
        intro hl
        simp only [List.any_cons]
        rw [h a (hl a (List.mem_cons_self ..)), ih (fun p hp => hl p (List.mem_cons_of_mem _ hp))]
    exact key _ fun p hp => (List.mem_filter.mp hp).1
  · rfl

/-- Previous § 12.35(a) state jail felonies alone, however many, never bring
(a), (b), (c)(1) or (d) into play. -/
theorem state_jail_priors_never_trigger_12_42 (f : Facts)
    (h : ∀ p ∈ f.priors, p.isOther = false) :
    S42.a f = false ∧ S42.b f = false ∧ S42.c1 f = false ∧ S42.d f = false := by
  have h1 : S42.priorFelony f = false := by
    rw [Bool.eq_false_iff]; intro hc
    unfold S42.priorFelony once at hc
    obtain ⟨l, hl, ht⟩ := oneUse_some hc
    obtain ⟨p, hp, hpo⟩ := List.any_eq_true.mp ht
    simp [h p (hl.subset hp)] at hpo
  have h2 : once f (fun ps => sequenced (ps.filter fun p => p.isOther && !p.juvenile)) = false := by
    rw [Bool.eq_false_iff]; intro hc
    unfold once at hc
    obtain ⟨l, hl, ht⟩ := oneUse_some hc
    have he : (l.filter fun p => p.isOther && !p.juvenile) = [] := by
      simp only [List.filter_eq_nil_iff]; intro p hp; simp [h p (hl.subset hp)]
    simp [he, sequenced] at ht
  simp [S42.a, S42.b, S42.c1, S42.d, h1, h2]

/-- Whoever meets (d) meets the one-conviction condition too: on the trial of
a third, second or first degree felony (d) never speaks without (a), (b) or
(c)(1) speaking as well. -/
theorem d_implies_repeat (f : Facts) (h : S42.d f = true) :
    (f.grade = .third → S42.a f = true) ∧ (f.grade = .second → S42.b f = true)
      ∧ (f.grade = .first → S42.c1 f = true) := by
  simp only [S42.d, Bool.and_eq_true, Bool.not_eq_true', Bool.or_eq_false_iff] at h
  obtain ⟨⟨⟨⟨hc2, hc4⟩, _⟩, _⟩, hs⟩ := h
  have h1 : S42.priorFelony f = true := by
    unfold once at hs
    unfold S42.priorFelony once
    refine oneUse_mono (fun l hl => ?_) hs
    simp only [sequenced, List.any_eq_true, List.mem_filter, Bool.and_eq_true] at hl
    obtain ⟨p, ⟨hp, hpo, _⟩, _⟩ := hl
    exact List.any_eq_true.mpr ⟨p, hp, hpo⟩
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
  have ha : once f (fun ps => decide (2 ≤ ps.countP (fun p => !p.isOther && S425.counts p)))
      = false := by
    rw [Bool.eq_false_iff]; intro hc
    unfold once at hc
    obtain ⟨l, hl, ht⟩ := oneUse_some hc
    have hle := hl.countP_le (p := fun p => !p.isOther && S425.counts p)
    have h1 : f.priors.countP (fun p => !p.isOther && S425.counts p) ≤ 1 := by
      simp only [h, List.countP_cons, List.countP_nil, hq, Bool.not_true, Bool.false_and,
        Bool.false_eq_true, ↓reduceIte]
      split <;> omega
    have h2 := of_decide_eq_true ht
    omega
  have hb : once f (fun ps => sequenced (ps.filter fun p => p.isOther && S425.counts p))
      = false := by
    rw [Bool.eq_false_iff]; intro hc
    unfold once at hc
    obtain ⟨l, hl, ht⟩ := oneUse_some hc
    have hs : (l.filter fun p => p.isOther && S425.counts p).Sublist [q] := by
      have h1 := hl.filter fun p => p.isOther && S425.counts p
      refine h1.trans ?_
      simp only [h, List.filter_cons, List.filter_nil, hp, Bool.false_and, Bool.false_eq_true,
        ↓reduceIte]
      split <;> simp
    have hq' : ¬ (q.finalDay < q.offenseDay) := by simp [Prior.finalDay]
    simp only [sequenced, List.any_eq_true] at ht
    obtain ⟨a, ha, b, hb, hlt⟩ := ht
    have ha' := List.mem_singleton.mp (hs.subset ha)
    have hb' := List.mem_singleton.mp (hs.subset hb)
    subst ha'; subst hb'
    exact hq' (of_decide_eq_true hlt)
  simp [S425.a, S425.b, ha, hb]

/-- So a worse record can draw the lighter punishment. On trial for a state
jail felony, two previous state jail felonies mean third degree (2 to 10
years); replace one of them with a previous felony of a higher grade (one
outside § 12.35(c)(2)) and the punishment is the unenhanced 180 days to 2 years. -/
theorem worse_record_lighter_punishment :
    punishment { grade := .stateJail, priors := [{ kind := .stateJail }, { kind := .stateJail }] }
        = .forGrade .third
    ∧ punishment { grade := .stateJail, priors := [{ kind := .stateJail }, { kind := .other }] }
        = .forGrade .stateJail := by decide

/-- **One previous conviction is used once.** A single previous felony listed in
art. 42A.054(a) makes a state jail felony third degree under § 12.35(c)(2), and
is then spent: it does not also raise the offense to second degree under
§ 12.425(c). -/
theorem one_prior_serves_once :
    ∃ f : Facts, f.priors.length = 1 ∧ S35.c2 f = true ∧ S425.c f = false
      ∧ punishment f = .forGrade .third :=
  ⟨{ grade := .stateJail, priors := [{ aggravated := true }] }, by decide⟩

/-- **Why: used twice, § 12.35(c)(2) would not yield the third degree it names.**
Any previous felony that satisfies it and is not itself a § 12.35(a) state jail
felony is also "a felony other than a state jail felony" under § 12.425(c),
which would make every such case second degree. -/
theorem cumulative_reading_empties_c2 (f : Facts)
    (h : f.priors.any (fun p => p.aggravated && !p.juvenile && p.isOther) = true) :
    f.priors.any (·.isOther) = true := by
  obtain ⟨p, hp, hq⟩ := List.any_eq_true.mp h
  simp only [Bool.and_eq_true] at hq
  exact List.any_eq_true.mpr ⟨p, hp, hq.2⟩

/-- A second conviction, not spent under § 12.35(c)(2), does enhance. With a
deadly weapon in the offense on trial (§ 12.35(c)(1)) nothing is spent, and one
conviction is enough. -/
theorem an_unused_conviction_enhances :
    punishment { grade := .stateJail, priors := [{ aggravated := true }, {}] } = .forGrade .second
    ∧ punishment { grade := .stateJail, deadlyWeapon := true, priors := [{ aggravated := true }] }
        = .forGrade .second := by decide

/-- A conviction that is an element of the offense on trial does not enhance. -/
theorem element_conviction_does_not_enhance :
    punishment { grade := .third, priors := [{ element := true }] } = .forGrade .third
    ∧ punishment { grade := .third, priors := [{ element := true }, {}] } = .forGrade .second := by
  decide

/-- § 12.35(c)(2) can also take a state jail felony out of § 12.425(b) and into
§ 12.42(d), but only with a third conviction: two sequenced previous felonies,
one of them spent under (c)(2), leave one, which is § 12.425(c). -/
theorem aggravated_prior_moves_state_jail_to_d :
    punishment { grade := .stateJail, priors := twoInSequence } = .forGrade .second
    ∧ enhancements { grade := .stateJail, priors :=
        [{ offenseDay := 0, daysToFinal := 400, aggravated := true },
         { offenseDay := 900, daysToFinal := 300 }] }
      = [.forGrade .second]
    ∧ enhancements { grade := .stateJail, priors := { aggravated := true } :: twoInSequence }
      = [.lifeOrTerm 25, .forGrade .second] := by decide

/-- A juvenile adjudication is a conviction for (a), (b), (c)(1) and § 12.425
(for § 12.425, only if its conduct was on or after 1 December 2013) but not for
(d). Two sequenced adjudications enhance a first degree felony only under
(c)(1), yet on a state jail felony they satisfy § 12.425(b), that section's own
two-in-sequence rule. -/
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
facts meet (c)(2)(A)(i) and (B)(ii); with a second previous felony left to
enhance, (a) read by punishment would speak, and its exception is what lets
(c)(2) govern. This is an argument about which reading
is right, recorded as a choice, not a defect in the law. -/
theorem a_exception_depends_on_reading :
    c2AOffenses.all (fun o => !o.2.contains .third) = true
    ∧ ∃ f : Facts, f.grade = .stateJail ∧ S35.c2 f = true ∧ S42.c2 f = true
        ∧ ((f.grade == .third || S35.c f) && S42.priorFelony f) = true
        ∧ S42.a f = false ∧ punishment f = .life :=
  ⟨by decide, { grade := .stateJail, c2A := true, c2B := true,
                priors := [{ aggravated := true }, {}] }, by decide⟩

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

/-- **A reference to a section that has expired.** § 12.42(f) counts an
adjudication followed by commitment "to a post-adjudication secure correctional
facility under Section 54.04011, Family Code". The Family Code as published
has no § 54.04011 (chapter 54 runs 54.0401, 54.04012, 54.04013). The section
(f) means did exist: S.B. 511 (83R) § 3 enacted it, "COMMITMENT TO
POST-ADJUDICATION SECURE CORRECTIONAL FACILITY", in the act whose § 11 added
the reference, and its own subsection (f) said "This section expires on
December 31, 2018." The words of (f) still describe a commitment made while it
was in force. A second 2013 § 54.04011, the trafficked persons program, was
redesignated § 54.04012 in 2015; it is not the one (f) describes. -/
theorem f_cites_a_missing_section :
    Dangling.absent corpus ⟨7, 13, .FA, 0x35342E3034303131⟩ = true := by decide +kernel

#guard keyOf "54.04011" == 0x35342E3034303131
#guard !citesExist [(.FA, "54.04011")]

-- Worked case: two previous felonies, the second committed before the first was final: not (d).
example : punishment { grade := .second, priors :=
    [{ offenseDay := 0, daysToFinal := 400 }, { offenseDay := 100, daysToFinal := 500 }] }
    = .forGrade .first := by decide

/-! ## 4. Earlier texts

Apart from the juvenile provisions, an act below that changed what this file
reads applies only to an offense committed on or after its effective date; an
earlier offense "is covered by the law in effect when the offense was committed,
and the former law is continued in effect for that purpose" (an offense is
committed before the date "if any element of the offense occurs before" it). So
the version is chosen by the day of the offense on trial. The juvenile
provisions have their own clauses. H.B. 327's, on "conduct", became the date in
§ 12.42(f), taken as given in `Prior.juvenile`. S.B. 511 § 12 applies "only to
conduct that occurs on or after the effective date of this Act", read as the
juvenile's conduct (`S425.counts`). H.B. 2319 § 62(e) applies its § 12.42 "to all
cases". Read from the enrolled bills (`data/raw/session-laws`), each of which
marks the text it adds and strikes:

| Version | In force from | Act | What changed in what is modelled |
|---|---|---|---|
| `v1994` | 1994-09-01 | S.B. 1067 (73R, ch. 900) art. 1 | The new Penal Code: § 12.35 (state jail felonies; (c)(2) by the art. 42.12 § 3g lists). § 12.42: (a) a state jail felony under § 12.35(c), or a third degree felony, with one previous felony: second degree; (b), (c) as now, "once before convicted"; (d) "the trial of a felony offense", 25 to 99 or life; (e) a previous state jail felony is used "only if the defendant was punished for the offense under Section 12.35(c)" |
| `v1995` | 1995-09-01 | S.B. 45 (74R) § 1 | (d)(2): life for §§ 22.021, 20.04(a)(4), 30.02(d) with "two felony offenses, at least one of which is" listed (no sequence) |
| `v1996` | 1996-01-01 | S.B. 15 (74R, ch. 318) § 1; H.B. 327 (74R) § 78 | (a)(1) two state jail felonies: third degree; (a)(2) two felonies in sequence: second degree; (a)(3) the old (a); (d) "other than a state jail felony punishable under Section 12.35(a)"; (e) a state jail felony "punished under Section 12.35(a)" not used under (b), (c), (d). (f): a juvenile adjudication with commitment is a final felony conviction for (a)–(c) and (e) |
| `v1997` | 1997-09-01 | S.B. 46 (75R) §§ 1–2; S.B. 381 (75R) § 4 | (d)(2) moved to (c)(2), now with one listed previous conviction (adding § 22.011 to (A) and other states to (B)); (c)(1) "Except as provided by Subdivision (2)"; (g): deferred adjudication counts for (c)(2) |
| — | 1999-09-01, 2003-09-01, 2003-09-01 | S.B. 1368 (76R) § 15.01; H.B. 236 (78R) § 2; H.B. 2319 (78R) § 53 | (g)'s reference; § 43.23(h) added to (c)(2)(B) (a listing date, `c2BListedSince`); (f) narrowed to (a), (b), (c)(1) and (e), which matters only for (c)(2), whose previous conviction is a flag |
| `v2007` | 2007-09-01 | H.B. 8 (80R) §§ 1.14–1.16, 3.48; S.B. 75 (80R) §§ 1–4 | (a)(3), (b), (d) "Except as provided by Subsection (c)(2)"; (c)(2) "Notwithstanding Subdivision (1)", adding § 21.11(a)(1) to (A) and § 21.02 to (B); (c)(3) capital felony; (c)(4) life without parole for § 21.02; § 21.02 in § 12.35(c)(2)(A) |
| — | 2009-09-01 | S.B. 1969 (81R) § 25.150 | "institutional division" struck from (d): no change modelled |
| `v2011` | 2011-09-01 | H.B. 3384 (82R) §§ 2–6; H.B. 3 (82R) §§ 3–4; H.B. 3000 (82R) §§ 13–14; S.B. 24 (82R) § 6.02 | (a)(1)–(2) moved to the new § 12.425(a)–(b), with § 12.425(c) for a state jail felony under § 12.35(c); (a), (b), (c)(1) "previously been finally convicted of a felony other than a state jail felony punishable under Section 12.35(a)"; (c)(5); (d)'s last sentence; old (e) repealed; (b), (d) also except (c)(4); § 22.021 and § 20A.03 in (c)(4), § 20A.03 in § 12.35(c)(2)(A), § 20A.02(a)(7)–(8) in (c)(2) |
| `v2013a` | 2013-09-01 | H.B. 1302 (83R) §§ 7–9; S.B. 1093 (83R) §§ 16.001–16.003 | (c)(4) "except as provided by Subdivision (3)", and a "sexually violent offense" ((h)) in place of §§ 21.02 and 22.021 |
| `v2013b` | 2013-12-01 | S.B. 511 (83R) §§ 1, 11 | Family Code § 51.13(d) counts a juvenile adjudication for § 12.425, for juvenile conduct on or after 1 December 2013 |
| — | 2017-01-01, 2023-09-01 | H.B. 2299 (84R) §§ 2.81–2.82; H.B. 4595 (88R) § 17.001 | art. 42.12 § 3g renumbered art. 42A.054; § 20A.03 struck from § 12.35(c)(2)(A) as already in art. 42A.054(a): no change modelled |
| `v2025` | 2025-09-01 | S.B. 1610 (89R) § 1; H.B. 1422 (89R) §§ 13–14 | (e): civilly committed sexually violent predator, 25 to 99 or life; (d) "or (e)"; § 21.03 in § 12.35(c)(2)(A) and (c)(2)(B) |

The text before 1994 is the one S.B. 1067 strikes ((a) to (d) without state
jail felonies; *State v. Allen*'s 1991 range); the acts that wrote it are not
read, so `versionOn` gives `none` before 1 September 1994.

Three readings of the courts are followed, each answering a question below with a
`Ruling`. *McWilliams v. State*, 782 S.W.2d 871 (1990), with *Hernandez v.
State* (1996): a conviction is used once in a prosecution (`oneUse`), in every
version. *State v. Mancuso*, 919 S.W.2d 86 (1996): the 1994 (d), though it says
"a felony offense", did not reach a state jail felony punished under § 12.35(a)
(`reachIn`). *Campbell v. State*, 49 S.W.3d 874 (2001): in former (a), "felony"
and "state jail felony" are "mutually exclusive", so a previous state jail felony
is counted only under (a)(1) (`formerFelony`, `formerStateJail`).

Additions to the lists of offenses are dated by the fields `aggravatedListedSince`,
`c2AListedSince`, `c2BListedSince`, `c4ListedSince` (`listedBy`): a listed
offense counts only in a version that lists it. The latest version is the text
§§ 2–3 read whenever every listing date is on or before the offense
(`punishmentIn_current`).

Not modelled: whether a prior was "final" (the 1994–2011 "once before convicted"
in (a)–(c), against "previously been finally convicted" in (d)); H.B. 2319's (f),
which by its § 62(e) applies "to all cases without regard to whether the conduct
or proceedings occur before, on, or after" 1 September 2003; whether a juvenile
adjudication counted under (c)(2) from 1997 to 2003. -/

/-- The versions of §§ 12.35, 12.42, 12.425 modelled, oldest first. -/
inductive Version where
  | v1994 | v1995 | v1996 | v1997 | v2007 | v2011 | v2013a | v2013b | v2025
  deriving DecidableEq, Repr

def Version.rank : Version → Nat
  | .v1994 => 0 | .v1995 => 1 | .v1996 => 2 | .v1997 => 3 | .v2007 => 4
  | .v2011 => 5 | .v2013a => 6 | .v2013b => 7 | .v2025 => 8

/-- The day each version took effect. -/
def Version.since : Version → Day
  | .v1994 => date 1994 9 1 | .v1995 => date 1995 9 1 | .v1996 => date 1996 1 1
  | .v1997 => date 1997 9 1 | .v2007 => date 2007 9 1 | .v2011 => date 2011 9 1
  | .v2013a => date 2013 9 1 | .v2013b => date 2013 12 1 | .v2025 => date 2025 9 1

def Version.all : List Version := [.v1994, .v1995, .v1996, .v1997, .v2007, .v2011, .v2013a, .v2013b, .v2025]

/-- The version in force on day `d`: the latest that took effect on or before it. -/
def versionOn (d : Day) : Option Version := inForceOn Version.since Version.all d

/-- **Boundaries.** Each version is the one in force on the day it took effect, and
not on the day before; before the first, no version is modelled. Checked against
real cases in `cases/` (each dated case names its version; *Thomas v. State* and
*Ex parte Davis* fall on 1 September 2011, the day `v2011` took effect). -/
theorem versionOn_boundaries :
    ([.v1994, .v1995, .v1996, .v1997, .v2007, .v2011, .v2013a, .v2013b, .v2025] : List Version).all (fun v =>
        versionOn v.since == some v && versionOn ⟨v.since.n - 1⟩ != some v) = true ∧
      versionOn ⟨Version.v1994.since.n - 1⟩ = none := by
  decide

/-- Is version `v` at least as late as `w`? -/
def Version.atLeast (v w : Version) : Bool := w.rank ≤ v.rank

namespace Dated

/-- Was something listed on day `d`, having been listed from `since`? -/
def listed (d since : Day) : Bool := decide (since ≤ d)

/-- Every listing date of the facts is on or before `d`. -/
def listedBy (d : Day) (f : Facts) : Bool :=
  listed d f.c2AListedSince && listed d f.c2BListedSince && listed d f.c4ListedSince
    && f.priors.all (fun p => listed d p.aggravatedListedSince)

/-- § 12.35(c)(2) on day `d`: the previous offense was listed then. -/
def s35c2 (d : Day) (f : Facts) : Bool :=
  f.priors.any fun p =>
    p.aggravated && !p.juvenile && !p.element && listed d p.aggravatedListedSince

/-- § 12.35(c) on day `d`. Unchanged in what is modelled since 1994. -/
def s35c (d : Day) (f : Facts) : Bool := f.grade == .stateJail && (S35.c1 f || s35c2 d f)

/-- § 12.35(a) on day `d`. -/
def s35a (d : Day) (f : Facts) : Bool := f.grade == .stateJail && !(S35.c1 f || s35c2 d f)

/-- `once` on day `d`: § 12.35(c)(2) spends a conviction listed then. -/
def onceOn (d : Day) (f : Facts) (test : List Prior → Bool) : Bool :=
  oneUse (s35c d f && !S35.c1 f)
    (fun p => p.aggravated && !p.juvenile && listed d p.aggravatedListedSince) f.priors test

/-- "a felony" in former (a)(2) and (a)(3) (1996–2011), read with *Campbell*:
neither a § 12.35(a) state jail felony (even one whose punishment was enhanced)
nor one punished under § 12.35(c). -/
def formerFelony (p : Prior) : Bool := p.isOther && !p.stateJailUnder35c

/-- "state jail felonies" in former (a)(1) (1996–2011): of either kind (*Campbell*). -/
def formerStateJail (p : Prior) : Bool := !p.isOther || p.stateJailUnder35c

/-- A previous conviction (a) may use. 1994–1995: (e) lets a state jail felony be
used "only if" punished under § 12.35(c), and nothing makes a juvenile
adjudication a conviction. 1996–2011: (a)(3)'s "a felony" (`formerFelony`), and
(f) counts a juvenile adjudication. From 2011: "a felony other than a state jail
felony punishable under Section 12.35(a)", juvenile adjudications counted. -/
def priorForA (v : Version) (p : Prior) : Bool :=
  if v.atLeast .v2011 then p.isOther
  else if v.atLeast .v1996 then formerFelony p
  else p.isOther && !p.juvenile

/-- A previous conviction (b) and (c)(1) may use. 1996–2011: former (e) bars only a
state jail felony "punished under Section 12.35(a)", so one whose punishment was
enhanced is used (`Prior.enhanced`), and so is an adjudication for state jail
felony conduct, which ended in a commitment and which (f) makes "a final felony
conviction".
**A choice:** (f) named (e) as well, which may mean (e)'s bar was to reach such
an adjudication; the words "punished under" are followed. -/
def priorForBC (v : Version) (p : Prior) : Bool :=
  if v.atLeast .v2011 then p.isOther
  else if v.atLeast .v1996 then p.isOther || p.enhanced || p.juvenile
  else p.isOther && !p.juvenile

/-- A previous conviction (d) may use: as for (b), and never a juvenile
adjudication ((f) has never named (d)). -/
def priorForD (v : Version) (p : Prior) : Bool :=
  (if v.atLeast .v2011 then p.isOther
   else if v.atLeast .v1996 then p.isOther || p.enhanced
   else p.isOther) && !p.juvenile

/-- (d) and (e): "the trial of a felony offense other than a state jail felony
punishable under Section 12.35(a)", words S.B. 15 added in 1996. Before that the
text said "a felony offense"; *Mancuso* held that it did not reach a § 12.35(a)
state jail felony, so the reach is the same in every version. -/
def reachIn (d : Day) (f : Facts) : Bool := f.grade.isFelony && !s35a d f

/-- (c)(2), from 1997 (S.B. 46). -/
def c2In (v : Version) (d : Day) (f : Facts) : Bool :=
  v.atLeast .v1997 && f.c2A && f.c2B && listed d f.c2AListedSince && listed d f.c2BListedSince

/-- Former (d)(2), 1995–1997 (S.B. 45): a listed offense, and "two felony
offenses, at least one of which is" listed. No sequence is asked. -/
def d2In (v : Version) (d : Day) (f : Facts) : Bool :=
  (v == .v1995 || v == .v1996) && f.c2A && f.c2B
    && listed d f.c2AListedSince && listed d f.c2BListedSince
    && onceOn d f (fun ps => decide (2 ≤ ps.countP (priorForD v)))

/-- (c)(3), from 2007 (H.B. 8). -/
def c3In (v : Version) (f : Facts) : Bool := v.atLeast .v2007 && S42.c3 f

/-- (c)(4), from 2007 (H.B. 8); "except as provided by Subdivision (3)" from
H.B. 1302 (2013). -/
def c4In (v : Version) (d : Day) (f : Facts) : Bool :=
  v.atLeast .v2007 && f.c4shown && listed d f.c4ListedSince
    && (!v.atLeast .v2013a || !S42.c3 f)

/-- (e), civil commitment: from S.B. 1610 (2025). (Former (e), 1994–2011, is in
`priorForA`, `priorForBC`, `priorForD`.) -/
def eIn (v : Version) (d : Day) (f : Facts) : Bool :=
  v.atLeast .v2025 && reachIn d f && f.civillyCommitted

/-- (a), and former (a)(3): before 2011 also "the trial of a state jail felony
punishable under Section 12.35(c)"; "Except as provided by Subsection (c)(2)"
from 2007. -/
def aIn (v : Version) (d : Day) (f : Facts) : Bool :=
  !(v.atLeast .v2007 && c2In v d f)
    && (if v.atLeast .v2011 then f.grade == .third else f.grade == .third || s35c d f)
    && onceOn d f (·.any (priorForA v))

/-- (b): except (c)(2) from 2007, and (c)(4) from 2011. -/
def bIn (v : Version) (d : Day) (f : Facts) : Bool :=
  !(v.atLeast .v2007 && (c2In v d f || (v.atLeast .v2011 && c4In v d f)))
    && f.grade == .second && onceOn d f (·.any (priorForBC v))

/-- (c)(1). -/
def c1In (v : Version) (d : Day) (f : Facts) : Bool :=
  f.grade == .first && onceOn d f (·.any (priorForBC v))

/-- (d): except (c)(2) from 2007, (c)(4) from 2011, (e) from 2025. -/
def dIn (v : Version) (d : Day) (f : Facts) : Bool :=
  !(v.atLeast .v2007 && (c2In v d f || (v.atLeast .v2011 && c4In v d f) || eIn v d f))
    && reachIn d f && onceOn d f (fun ps => sequenced (ps.filter (priorForD v)))

/-- Former (a)(1), 1996–2011: two state jail felonies, third degree. -/
def a1In (v : Version) (d : Day) (f : Facts) : Bool :=
  v.atLeast .v1996 && !v.atLeast .v2011 && s35a d f
    && onceOn d f (fun ps => decide (2 ≤ ps.countP formerStateJail))

/-- Former (a)(2), 1996–2011: two felonies in sequence, second degree. -/
def a2In (v : Version) (d : Day) (f : Facts) : Bool :=
  v.atLeast .v1996 && !v.atLeast .v2011 && s35a d f
    && onceOn d f (fun ps => sequenced (ps.filter formerFelony))

/-- Does § 12.425 count a juvenile adjudication? From S.B. 511 (1 December 2013),
which put § 12.425 in Family Code § 51.13(d), and then only for conduct the act
reaches (`S425.counts`); § 12.42(f) never named it. -/
def juvenile425 (v : Version) (p : Prior) : Bool :=
  !p.juvenile || (v.atLeast .v2013b && S425.counts p)

/-- § 12.425(a), from 2011. -/
def s425aIn (v : Version) (d : Day) (f : Facts) : Bool :=
  v.atLeast .v2011 && s35a d f
    && onceOn d f (fun ps => decide (2 ≤ ps.countP (fun p => !p.isOther && juvenile425 v p)))

/-- § 12.425(b), from 2011. -/
def s425bIn (v : Version) (d : Day) (f : Facts) : Bool :=
  v.atLeast .v2011 && s35a d f
    && onceOn d f (fun ps => sequenced (ps.filter fun p => p.isOther && juvenile425 v p))

/-- § 12.425(c), from 2011. -/
def s425cIn (v : Version) (d : Day) (f : Facts) : Bool :=
  v.atLeast .v2011 && s35c d f && onceOn d f (·.any fun p => p.isOther && juvenile425 v p)

end Dated

open Dated in
/-- The punishment in version `v`, for an offense committed on `d`, in the order
`punishment` uses; former (d)(2) goes with (c)(2), former (a)(2) and (a)(1) with
§ 12.425(b) and (a), which replaced them. -/
def punishmentIn (v : Version) (d : Day) (f : Facts) : Punishment :=
  if f.grade == .capital then .forGrade .capital
  else if eIn v d f then .lifeOrTerm 25
  else if c3In v f then .forGrade .capital
  else if c4In v d f then .lifeWithoutParole
  else if c2In v d f || d2In v d f then .life
  else if dIn v d f then .lifeOrTerm 25
  else if c1In v d f then .lifeOrTerm 15
  else if bIn v d f then .forGrade .first
  else if aIn v d f then .forGrade .second
  else if a2In v d f || s425bIn v d f || s425cIn v d f then .forGrade .second
  else if a1In v d f || s425aIn v d f then .forGrade .third
  else if s35c d f then .forGrade .third
  else .forGrade f.grade

/-- The punishment for an offense committed on `committed`; `none` before
1 September 1994, when no version is modelled. -/
def punishmentOn (committed : Day) (f : Facts) : Option Punishment :=
  (versionOn committed).map (punishmentIn · committed f)

/-- `floor` on the day of the offense. -/
def floorOn (committed : Day) (f : Facts) : Option Term :=
  (punishmentOn committed f).map fun p =>
    if noShorter (minimum p) (.years f.ownFloorYears) then minimum p else .years f.ownFloorYears

theorem any_congr' {α : Type} {l : List α} {f g : α → Bool} (h : ∀ x ∈ l, f x = g x) :
    l.any f = l.any g := by
  induction l with
  | nil => rfl
  | cons a t ih => simp_all

/-- The latest version is the text §§ 2–3 read, for every offense whose listing
dates have all arrived. -/
theorem punishmentIn_current (d : Day) (f : Facts) (h : Dated.listedBy d f = true) :
    punishmentIn .v2025 d f = punishment f := by
  simp only [Dated.listedBy, Bool.and_eq_true, List.all_eq_true] at h
  obtain ⟨⟨⟨hA, hB⟩, hC⟩, hP⟩ := h
  have h35 : Dated.s35c2 d f = S35.c2 f := by
    unfold Dated.s35c2 S35.c2
    apply any_congr'
    intro p hp
    simp [hP p hp]
  have hOnce : ∀ t, Dated.onceOn d f t = once f t := by
    intro t
    have hc : Dated.s35c d f = S35.c f := by simp [Dated.s35c, S35.c, h35]
    unfold Dated.onceOn once
    rw [hc]
    exact oneUse_congr fun p hp => by simp [hP p hp]
  have hFA : Dated.priorForA .v2025 = (·.isOther) := by
    funext p; simp [Dated.priorForA, Version.atLeast, Version.rank]
  have hBC : Dated.priorForBC .v2025 = (·.isOther) := by
    funext p; simp [Dated.priorForBC, Version.atLeast, Version.rank]
  have hD : Dated.priorForD .v2025 = fun p => p.isOther && !p.juvenile := by
    funext p; simp [Dated.priorForD, Version.atLeast, Version.rank]
  have hJ : Dated.juvenile425 .v2025 = S425.counts := by
    funext p; simp [Dated.juvenile425, S425.counts, Version.atLeast, Version.rank]
  simp [punishmentIn, punishment, base, Dated.eIn, Dated.c3In, Dated.c4In, Dated.c2In,
    Dated.d2In, Dated.dIn, Dated.c1In, Dated.bIn, Dated.aIn, Dated.a2In, Dated.a1In,
    Dated.s425aIn, Dated.s425bIn, Dated.s425cIn, Dated.s35c, Dated.s35a, Dated.reachIn,
    hJ,
    Version.atLeast, Version.rank, h35, hOnce, hA, hB, hC, hD, hFA, hBC,
    S42.e, S42.c3, S42.c4, S42.c2, S42.d, S42.c1, S42.b, S42.a, S42.reach, S42.priorFelony,
    S425.a, S425.b, S425.c, S35.c, S35.a]

/-! ### What each act changed -/

/-- **The 1994 (d) did not reach an unaggravated state jail felony** (*Mancuso*):
a § 12.35(a) state jail felony with two previous felonies in sequence stays a state
jail felony, as it does under every later text. -/
theorem mancuso_1994 :
    let f : Facts := { grade := .stateJail, priors := twoInSequence }
    punishmentOn (date 1995 6 1) f = some (.forGrade .stateJail) := by
  decide

/-- **S.B. 15 (1996) added (a)(1) and (a)(2).** Two previous state jail
felonies: a state jail felony on 31 December 1995, third degree the next day. Two
previous felonies in sequence: second degree from 1 January 1996. -/
theorem sb15_adds_a1_a2 :
    let sj : Facts := { grade := .stateJail, priors := [{ kind := .stateJail }, { kind := .stateJail }] }
    let fel : Facts := { grade := .stateJail, priors := twoInSequence }
    punishmentOn (date 1995 12 31) sj = some (.forGrade .stateJail) ∧
      punishmentOn (date 1996 1 1) sj = some (.forGrade .third) ∧
      punishmentOn (date 1995 12 31) fel = some (.forGrade .stateJail) ∧
      punishmentOn (date 1996 1 1) fel = some (.forGrade .second) := by
  decide

/-- ***Campbell*: two state jail felonies in sequence are not "two felonies".**
Under former (a)(2) the offense is third degree under (a)(1), not second. -/
theorem campbell_two_state_jail_in_sequence :
    let f : Facts :=
      { grade := .stateJail, priors :=
          [{ kind := .stateJail, offenseDay := 0, daysToFinal := 400 },
           { kind := .stateJail, offenseDay := 900, daysToFinal := 300 }] }
    punishmentOn (date 2000 1 1) f = some (.forGrade .third) := by
  decide

/-- **S.B. 45 (1995): life for an aggravated sexual assault with two previous
felonies, one of them listed.** First degree with two previous felonies not in
sequence: (c), 15 to 99 years or life, on 31 August 1995; life the next day. -/
theorem sb45_adds_d2 :
    let f : Facts :=
      { grade := .first, c2A := true, c2B := true,
        priors := [{ offenseDay := 0, daysToFinal := 400 }, { offenseDay := 100, daysToFinal := 500 }] }
    punishmentOn (date 1995 8 31) f = some (.lifeOrTerm 15) ∧
      punishmentOn (date 1995 9 1) f = some .life := by
  decide

/-- **S.B. 46 (1997): one listed previous conviction is enough, and § 22.011 is
listed.** A sexual assault (second degree) by a defendant once before convicted
of aggravated sexual assault: first degree under (b) on 31 August 1997; life the
next day. -/
theorem sb46_one_prior_and_22_011 :
    let f : Facts :=
      { grade := .second, c2A := true, c2AListedSince := date 1997 9 1,
        c2B := true, priors := [{ aggravated := true }] }
    punishmentOn (date 1997 8 31) f = some (.forGrade .first) ∧
      punishmentOn (date 1997 9 1) f = some .life := by
  decide

/-- **H.B. 8 (2007) listed indecency by contact (§ 21.11(a)(1)) in (c)(2)(A).**
The same facts as *Ex parte Hill*'s 2007 indecency: first degree under (b) on
31 August 2007; life the next day. -/
theorem hb8_lists_indecency :
    let f : Facts :=
      { grade := .second, c2A := true, c2AListedSince := date 2007 9 1,
        c2B := true, priors := [{ aggravated := true }] }
    punishmentOn (date 2007 8 31) f = some (.forGrade .first) ∧
      punishmentOn (date 2007 9 1) f = some .life := by
  decide

/-- **H.B. 3384 (2011): a state jail felony whose punishment was enhanced no
longer raises a second degree felony.** Former (e) barred only one "punished
under Section 12.35(a)"; (b) now bars one "punishable under" it. -/
theorem hb3384_enhanced_state_jail :
    let f : Facts := { grade := .second, priors := [{ kind := .stateJail, enhanced := true }] }
    punishmentOn (date 2011 8 31) f = some (.forGrade .first) ∧
      punishmentOn (date 2011 9 1) f = some (.forGrade .second) := by
  decide

/-- **S.B. 511 (2013): § 12.425 counts juvenile adjudications, for conduct from
1 December 2013.** A state jail felony with two juvenile adjudications for state
jail felonies. Before 2011 former (a)(1) counted them through (f). From 2011
they did not count. S.B. 511 made them count from 1 December 2013, but not one
for earlier conduct, however late the offense on trial. -/
theorem sb511_juveniles_under_12_425 :
    let js (conduct : Day) : Facts :=
      { grade := .stateJail, priors :=
          [{ kind := .stateJail, juvenile := true, conductDay := conduct },
           { kind := .stateJail, juvenile := true, conductDay := conduct }] }
    punishmentOn (date 2011 8 31) (js (date 2005 6 1)) = some (.forGrade .third) ∧
      punishmentOn (date 2011 9 1) (js (date 2005 6 1)) = some (.forGrade .stateJail) ∧
      punishmentOn (date 2014 6 1) (js (date 2005 6 1)) = some (.forGrade .stateJail) ∧
      punishment (js (date 2005 6 1)) = .forGrade .stateJail ∧
      punishmentOn (date 2016 6 1) (js (date 2013 11 30)) = some (.forGrade .stateJail) ∧
      punishmentOn (date 2016 6 1) (js (date 2013 12 1)) = some (.forGrade .third) ∧
      punishment (js (date 2013 12 1)) = .forGrade .third := by
  decide

/-- **Former (e) did not bar a juvenile adjudication for state jail felony
conduct** from (b) or (c)(1): it was never "punished under Section 12.35(a)".
The chosen reading of the words (`Dated.priorForBC`). -/
theorem juvenile_state_jail_under_former_e :
    let f (g : Grade) : Facts := { grade := g, priors := [{ kind := .stateJail, juvenile := true }] }
    punishmentOn (date 1995 12 31) (f .second) = some (.forGrade .second) ∧
      punishmentOn (date 2000 1 1) (f .second) = some (.forGrade .first) ∧
      punishmentOn (date 2000 1 1) (f .first) = some (.lifeOrTerm 15) ∧
      punishmentOn (date 2011 9 1) (f .second) = some (.forGrade .second) := by
  decide

/-- **S.B. 1610 (2025) added (e).** A third degree felony by a civilly committed
sexually violent predator with no previous conviction: third degree on 31 August
2025; 25 to 99 years or life the next day. -/
theorem sb1610_adds_e :
    let f : Facts := { grade := .third, civillyCommitted := true }
    punishmentOn (date 2025 8 31) f = some (.forGrade .third) ∧
      punishmentOn (date 2025 9 1) f = some (.lifeOrTerm 25) := by
  decide

/-- Sections whose amendments the dated rules account for: §§ 12.35, 12.42,
12.425, every act from 1994 read (the table above). Family Code § 51.13(d) and
the other sections cited are not: they are read as they stand. -/
def versioned : List (Code × String) :=
  [(.PE, "12.35"), (.PE, "12.42"), (.PE, "12.425")]

/-- Every section read for this file. -/
def cites : List (Code × String) :=
  [(.PE, "12.35"), (.PE, "12.42"), (.PE, "12.425"), (.PE, "1.07"), (.PE, "12.04"),
   (.PE, "12.31"), (.PE, "12.32"), (.PE, "12.33"), (.PE, "12.34"), (.PE, "12.41"),
   (.PE, "12.46"), (.PE, "20.04"), (.PE, "20A.02"), (.PE, "20A.03"), (.PE, "21.02"),
   (.PE, "21.03"), (.PE, "21.11"), (.PE, "22.011"), (.PE, "22.021"), (.PE, "30.02"),
   (.PE, "43.25"), (.CR, "42.015"), (.CR, "42A.054"), (.CR, "42A.105"), (.CR, "62.001"),
   (.FA, "51.13"), (.FA, "54.03"), (.FA, "54.04"), (.FA, "54.05"),
   (.GV, "311.021"), (.GV, "311.024"), (.GV, "311.026")]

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

/-- `Dated.reachIn` for `v1994` and `v1995`; `mancuso_1994`. -/
def dReach1994 : OpenQuestion where
  sections := [(.PE, "12.42"), (.PE, "12.35")]
  question := "Before S.B. 15 (1 January 1996), § 12.42(d) applied on \"the trial of a felony \
    offense\". Did it reach a state jail felony punishable under § 12.35(a)?"
  assumed := "No (`Dated.reachIn`): the same reach as the 1996 text, which says so."

def dReach1994_ruling : Ruling dReach1994 where
  citation := "State v. Mancuso, 919 S.W.2d 86, 89-90 (Tex. Crim. App. 1996)"
  opinion := 2459719
  court := .highest
  words := "Therefore, we hold the Court of Appeals correctly held that the instant state jail \
    felonies could not be enhanced under § 12.42(d)."
  holding := "Under the 1994 text a state jail felony could be enhanced under § 12.42 only when \
    § 12.35(c) made it a third degree felony; an unaggravated state jail felony with two \
    previous felonies was not within (d)."
  changed := false
  currency := "S.B. 15 (eff. 1 January 1996) wrote \"other than a state jail felony punishable \
    under Section 12.35(a)\" into (d). The ruling decides only offenses committed from \
    1 September 1994 to 31 December 1995 (`v1994`, `v1995`)."

/-- `Dated.formerFelony`, `Dated.formerStateJail`, `Dated.a1In`, `Dated.a2In`,
`Dated.priorForA`; `campbell_two_state_jail_in_sequence`. -/
def felonyInFormerA : OpenQuestion where
  sections := [(.PE, "12.42"), (.PE, "12.04")]
  question := "In former § 12.42(a) (1996–2011), does \"felony\" in (a)(2) and (a)(3) include \
    a state jail felony, which § 12.04 classifies as a felony and former (e) did not bar from (a)?"
  assumed := "No: in (a), \"felony\" and \"state jail felony\" exclude each other, so a previous \
    state jail felony counts only under (a)(1) (`Dated.formerFelony`)."

def felonyInFormerA_ruling : Ruling felonyInFormerA where
  citation := "Campbell v. State, 49 S.W.3d 874, 878 (Tex. Crim. App. 2001)"
  opinion := 1463831
  court := .highest
  words := "We thus hold that, as used in subsection 12.42(a), the terms \"felony\" and \
    \"state jail felony\" are mutually exclusive; a defendant charged under subsection 12.35(a) \
    who has previously acquired only state-jail felony convictions, whether sequential or \
    non-sequential, must be punished for a third-degree felony under subsection 12.42(a)(1), \
    rather than a second-degree felony under subsection 12.42(a)(2)."
  holding := "In former § 12.42(a) a previous state jail felony is not \"a felony\": two \
    state jail felonies, in sequence or not, make a § 12.35(a) state jail felony third degree \
    under (a)(1), never second degree under (a)(2)."
  changed := false
  currency := "H.B. 3384 (eff. 1 September 2011) moved (a)(1)–(2) to § 12.425(a)–(b), which \
    say \"felonies other than a state jail felony punishable under Section 12.35(a)\". The \
    ruling decides offenses committed from 1 January 1996 to 31 August 2011 (`v1996`–`v2007`)."

/-- `Dated.priorForBC`, `Dated.priorForD`; `hb3384_enhanced_state_jail`. -/
def enhancedStateJailUnderFormerE : OpenQuestion where
  sections := [(.PE, "12.42")]
  question := "Former § 12.42(e) (1996–2011) barred from (b), (c) and (d) \"a previous conviction \
    for a state jail felony punished under Section 12.35(a)\". Could a state jail felony whose \
    punishment had been enhanced under former (a)(1) or (a)(2), and so was not punished under \
    § 12.35(a), be used under (b), (c) or (d)?"
  assumed := "Yes, by the words \"punished under\" (`Dated.priorForBC`). *Campbell* and \
    *Ex parte Dotson* say such a conviction stays a state jail felony, but they read (a), not (e)."

/-- `S425.counts`, `Dated.juvenile425`; `sb511_juveniles_under_12_425`. -/
def juvenileConductUnder425 : OpenQuestion where
  sections := [(.FA, "51.13"), (.PE, "12.425")]
  question := "S.B. 511 (83R) added \"or Section 12.425\" to Family Code § 51.13(d) and, by its \
    § 12, applies \"only to conduct that occurs on or after\" 1 December 2013. Is that the \
    juvenile's delinquent conduct, so that an adjudication for earlier conduct never counts under \
    § 12.425, or the conduct on trial? § 51.13(d) as it now reads puts the December 2013 date \
    only beside commitments under § 54.04011."
  assumed := "The juvenile's conduct, whichever the commitment (`S425.counts`): an adjudication \
    for earlier conduct does not count under § 12.425, however late the offense on trial."

/-- `Dated.priorForBC`; `juvenile_state_jail_under_former_e`. -/
def juvenileStateJailUnderFormerE : OpenQuestion where
  sections := [(.PE, "12.42")]
  question := "Former § 12.42(f) made a juvenile adjudication with commitment a final felony \
    conviction for (a), (b), (c) (from 2003 only (c)(1)) and (e), and former (e) (1996–2011) \
    barred from (b), (c) and (d) \"a previous conviction for a state jail felony punished under \
    Section 12.35(a)\". Did the bar take in an adjudication for state jail felony conduct, which \
    was never punished under § 12.35(a)?"
  assumed := "No, by the words \"punished under\" (`Dated.priorForBC`): it counts under (b) and \
    (c)(1)."

/-- `oneUse`, and through it `S42.priorFelony`, `S42.d`, `S425` and the dated rules. -/
def oneConvictionTwoUses : OpenQuestion where
  sections := [(.PE, "12.42"), (.PE, "12.425"), (.PE, "12.35"), (.PE, "12.46")]
  question := "May one previous conviction serve twice in the same prosecution: as an element of \
    the offense, or to make a state jail felony third degree under § 12.35(c)(2), and again to \
    enhance the punishment under § 12.42 or § 12.425?"
  assumed := "No: it is used once (`oneUse`). Where § 12.35(c)(2) could use any of several, the \
    State's best choice is taken."

def oneConvictionTwoUses_ruling : Ruling oneConvictionTwoUses where
  citation := "McWilliams v. State, 782 S.W.2d 871, 874-875 (Tex. Crim. App. 1990)"
  opinion := 1736363
  court := .highest
  words := "The use of a prior conviction to prove an essential element of an offense bars the \
    subsequent use of that prior conviction in the same indictment for enhancement purposes."
  holding := "No. McWilliams and Ramirez v. State, 527 S.W.2d 542 (1975), decide it for a \
    conviction that is an element of the offense. Hernandez v. State (Tex. Crim. App. Sept. 18, \
    1996) (per curiam, CourtListener cluster 5263998, whose text is not among the candidate \
    opinions) applies it to § 12.35(c)(2): 'The State is not permitted to use the same prior \
    conviction more than once in the same prosecution.'"
  changed := true
  currency := "§§ 12.35 and 12.42 have been amended and § 12.425 added (2011) since; none of the \
    words read here speaks of a second use in the same prosecution. § 12.46 (1979, amended 1993) \
    speaks of a 'subsequent use'; neither opinion discusses it."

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
theorem enhancedStateJailUnderFormerE_settled : Settled enhancedStateJailUnderFormerE := sorry
theorem juvenileConductUnder425_settled : Settled juvenileConductUnder425 := sorry
theorem juvenileStateJailUnderFormerE_settled : Settled juvenileStateJailUnderFormerE := sorry

end CaseLaw

end TxLaw.Rules.PE.RepeatFelonyOffenders
