import TxLaw.Rules.Core

/-!
# Code of Criminal Procedure art. 37.071: the jury's answers at a capital sentencing

From the official text, with the earlier words read from the enrolled bills: SB
133 (2001), which added § 2(a)(2), and SB 60 (2005), which made the alternative
to death life without parole.

**Two dates matter, and they are different ones.** § 2(a)(2), on race or
ethnicity, "applies to any sentencing proceeding commencing on or after"
1 September 2001, "regardless of when the offense … occurred" (SB 133 § 4). Life
without parole applies to offenses committed on or after 1 September 2005
(SB 60 § 17).

**Modelled.** § 2(a)(2); the issues of (b)(1), (b)(2) and (e)(1); the votes each
answer needs ((d)(2), (f)(2)); what (g) does with the answers, including none.
**Not modelled.** § 1 and the choice to seek death (see `PE.CapitalMurder`); the
evidence rules of § 2(a)(1); the same race or ethnicity rule that SB 133 added
for other sentencings (art. 37.07 § 3(a)(2)) and for art. 37.0711; the standard
of proof of (c), which is the jurors' business before they vote; art. 37.0711
(offenses before 1 September 1991); what
the Constitution adds (for example *Atkins v. Virginia* on intellectual
disability, which no Texas article states). This is a reading aid, not legal
advice.
-/

namespace TxLaw.Rules.CR.CapitalSentencing

/-! ## 1. The jury's votes -/

/-- How twelve jurors stand on each issue: how many would answer "yes" and how
many "no". The two need not add to twelve; a juror may be undecided. -/
structure Votes where
  /-- (b)(1): "a probability that the defendant would commit criminal acts of
  violence that would constitute a continuing threat to society". -/
  threatYes : Nat
  threatNo : Nat := 12 - threatYes
  /-- (b)(2) is submitted only where the charge let the jury convict the
  defendant "as a party under Sections 7.01 and 7.02". -/
  partyIssue : Bool := false
  partyYes : Nat := 12
  partyNo : Nat := 12 - partyYes
  /-- (e)(1): is there "a sufficient mitigating circumstance or circumstances"? -/
  mitigationYes : Nat := 0
  mitigationNo : Nat := 12 - mitigationYes
  deriving DecidableEq, Repr

/-- (b) issues, § 2(d)(2): "it may not answer any issue … \"yes\" unless it agrees
unanimously and it may not answer any issue \"no\" unless 10 or more jurors
agree". `none` is no answer. -/
def answerB (yes no : Nat) : Option Bool :=
  if yes = 12 then some true else if 10 ≤ no then some false else none

/-- The mitigation issue, § 2(f)(2): the jury "may not answer the issue \"no\"
unless it agrees unanimously and may not answer the issue \"yes\" unless 10 or
more jurors agree". -/
def answerE (yes no : Nat) : Option Bool :=
  if no = 12 then some false else if 10 ≤ yes then some true else none

/-! ## 2. The sentence -/

inductive Sentence where
  | death | life | lifeWithoutParole
  deriving DecidableEq, Repr

/-- § 2(g): "If the jury returns an affirmative finding on each issue submitted
under Subsection (b) and a negative finding on an issue submitted under
Subsection (e)(1), the court shall sentence the defendant to death." -/
def deathRequired (v : Votes) : Bool :=
  answerB v.threatYes v.threatNo == some true
    && (!v.partyIssue || answerB v.partyYes v.partyNo == some true)
    && answerE v.mitigationYes v.mitigationNo == some false

/-- The sentence under today's words: death, or else (a negative answer on (b),
an affirmative one on (e), or no answer) "life imprisonment without parole". -/
def g (v : Votes) : Sentence :=
  if deathRequired v then .death else .lifeWithoutParole

/-- The sentence for an offense committed on `committed` (1 September 1991 or
later, § 2(i)): before 1 September 2005 the other sentence was "life". -/
def sentenceOn (committed : Day) (v : Votes) : Sentence :=
  if deathRequired v then .death
  else if committed < date 2005 9 1 then .life
  else .lifeWithoutParole

/-! ## 3. Race and ethnicity, § 2(a)(2) -/

/-- Who put the evidence before the jury. -/
inductive Offeror where
  /-- The State, as its own evidence. -/
  | state
  /-- The State, by its questions to a witness the defense called. -/
  | stateOnCross
  | defense
  deriving DecidableEq, Repr

structure RaceEvidence where
  offeredBy : Offeror
  /-- Offered "to establish that the race or ethnicity of the defendant makes it
  likely that the defendant will engage in future criminal conduct". -/
  toShowFutureConduct : Bool
  /-- The day the sentencing proceeding commenced. -/
  proceedingCommenced : Day
  deriving DecidableEq, Repr

/-- (a)(2): "evidence may not be offered by the state to establish …". Questions
on cross-examination are counted as the State offering (assumed; see `CaseLaw`). -/
def a2 (e : RaceEvidence) : Bool :=
  date 2001 9 1 ≤ e.proceedingCommenced && e.toShowFutureConduct && e.offeredBy != .defense

/-- The narrower reading: only the State's own evidence. -/
def a2OwnEvidenceOnly (e : RaceEvidence) : Bool :=
  date 2001 9 1 ≤ e.proceedingCommenced && e.toShowFutureConduct && e.offeredBy == .state

/-! ## 4. What follows from the words -/

/-- **One juror can prevent a death sentence on the threat issue.** With eleven
or fewer "yes" votes the jury cannot answer "yes", so death is not imposed,
whatever it does with mitigation. -/
theorem one_holdout_prevents_death (v : Votes) (h : v.threatYes < 12) : g v ≠ .death := by
  have hb : answerB v.threatYes v.threatNo ≠ some true := by
    unfold answerB
    rw [ite_eq_right (by omega)]
    split <;> simp
  simp [g, deathRequired, hb]

/-- Ten votes for mitigation carry it; two do not defeat it by themselves, but
one vote for it blocks the "no" that death needs. -/
theorem one_vote_for_mitigation_prevents_death :
    g { threatYes := 12, mitigationYes := 1 } = .lifeWithoutParole := by decide

theorem death_needs_both_unanimous :
    g { threatYes := 12, mitigationYes := 0 } = .death ∧
    g { threatYes := 11, threatNo := 1, mitigationYes := 0 } = .lifeWithoutParole := by decide

/-- **The same votes, two sentences, a day apart.** -/
theorem alternative_is_dated :
    sentenceOn (date 2005 8 31) { threatYes := 0 } = .life ∧
    sentenceOn (date 2005 9 1) { threatYes := 0 } = .lifeWithoutParole := by decide

/-- Nothing in (a)(2) reaches what the defense offers. -/
theorem a2_never_bars_defense (e : RaceEvidence) (h : e.offeredBy = .defense) : a2 e = false := by
  simp [a2, h]

/-- The two readings of "offered by the state" part on a question put on
cross-examination. -/
theorem cross_readings_differ :
    let e : RaceEvidence := { offeredBy := .stateOnCross, toShowFutureConduct := true,
                              proceedingCommenced := date 2002 1 1 }
    a2 e = true ∧ a2OwnEvidenceOnly e = false := by decide

def cites : List (Code × String) := [(.CR, "37.071"), (.PE, "12.31")]

#guard citesExist cites

/-- `sentenceOn` follows the one change of penalty (2005), and `a2` carries its
own date (2001). The 2013 act on juveniles is in `PE.CapitalMurder`. -/
def versioned : List (Code × String) := cites

/-! ### Questions for case law -/

namespace CaseLaw

/-- (a)(2) names only the State (`cross_readings_differ`). -/
def crossExaminationIsOffering : OpenQuestion where
  sections := [(.CR, "37.071")]
  question := "Under art. 37.071 § 2(a)(2), is race or ethnicity evidence \"offered by the \
    state\" when the State draws it out on cross-examination of a witness the defense called?"
  assumed := "Yes (`a2`); the narrower reading is `a2OwnEvidenceOnly`."

theorem crossExaminationIsOffering_settled : Settled crossExaminationIsOffering := sorry

end CaseLaw

end TxLaw.Rules.CR.CapitalSentencing
