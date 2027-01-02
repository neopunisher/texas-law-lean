import TxLaw.Rules.Core

/-!
# Code of Criminal Procedure arts. 36.01, 36.13, 38.03, 38.04, 38.05, 38.08: trial and proof

From the official text as downloaded (current through the 89th Legislature,
2025). This is a reading aid, not legal advice.

**Modelled.**
* art. 36.01(a)(1)–(8) and (b): the order of proceeding before a jury, which
  prior convictions are read at the start, and the early defense opening; with
  art. 36.02 (testimony at any time before argument is concluded);
* art. 36.13: the jury judges the facts, unless the Code provides otherwise,
  and takes the law from the court;
* art. 38.04: the jury judges facts and weight, except where the law makes one
  fact proof of another or fixes the weight of a kind of evidence;
* art. 38.03 (in the same words as Penal Code § 2.01): each element proved
  beyond a reasonable doubt, and no inference of guilt from arrest or charge;
* art. 38.05: what the judge may not say, and until when;
* art. 38.08: the defendant may testify; his not testifying is neither evidence
  against him nor a subject for counsel.

**Not modelled.** What proof beyond a reasonable doubt means (the articles do
not define it); what is an element of a particular offense; defenses and
affirmative defenses (Penal Code §§ 2.03, 2.04), which art. 38.03 does not
speak to; what a presumption does once it applies (Penal Code § 2.05);
corroboration rules such as art. 38.14, which appear here only as a kind of
direction about weight; the order of argument (art. 36.07); the jury charge
(art. 36.14, see `TxLaw.Rules.CR.JuryChargeAndPunishment`); the punishment
hearing itself (art. 37.07, same file); the evidence art. 1.15 requires on a
felony plea with the jury waived (see `TxLaw.Rules.CR.PleasAndWaivers`); what
becomes at punishment of jurisdictional priors kept from the jury by a
stipulation; whether an error under any of these
articles was cured or harmed anyone; Texas Constitution art. I, § 8, which lets
a libel jury "determine the law and the facts, under the direction of the
Court"; trials without a jury under art. 36.01, which speaks only of "A jury
being impaneled".

**Older text.** Art. 36.01 was last amended by Acts 1987, ch. 519 (effective
September 1, 1987) and art. 38.03 by Acts 1981, ch. 539 (effective June 12,
1981). The earlier texts and those acts' transition clauses were not read, so
no dated version is given. The other four articles carry only their 1965 source.

**Case law relied on** (summary, not a checked quotation): *Warren v. State*,
693 S.W.2d 414 (Tex. Crim. App. 1985), that reading the indictment is
mandatory, as cited in the opinions on disk.
-/

namespace TxLaw.Rules.CR.TrialConductAndProof

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CR, "36.01"), (.CR, "36.02"), (.CR, "36.07"), (.CR, "36.13"), (.CR, "38.03"),
   (.CR, "38.04"), (.CR, "38.05"), (.CR, "38.08"), (.CR, "37.07"), (.CR, "38.14"),
   (.CR, "1.15"), (.CR, "1.14"), (.CR, "42.013"), (.PE, "1.07"), (.PE, "2.01"), (.PE, "2.05"), (.PE, "49.09"), (.CN, "1.8")]

#guard citesExist cites

/-! ## 1. Art. 36.01: the order of proceeding -/

/-- A prior conviction alleged in the indictment or information. -/
inductive PriorUse where
  /-- One of the number the offense needs to be what is charged, such as the two
  that make driving while intoxicated a felony (Penal Code § 49.09(b)(2)). -/
  | jurisdictional
  /-- Alleged toward the same jurisdictional element, beyond the number needed. -/
  | beyondJurisdiction
  /-- "alleged for purposes of enhancement only and ... not jurisdictional". -/
  | enhancementOnly
  deriving DecidableEq, Repr

/-- art. 36.01(a)(1): "The indictment or information shall be read to the jury by
the attorney prosecuting. When prior convictions are alleged for purposes of
enhancement only and are not jurisdictional, that portion of the indictment or
information reciting such convictions shall not be read until the hearing on
punishment". Is this prior read at the start? For convictions beyond the
jurisdictional number, a defendant who offers to stipulate to the jurisdictional
ones keeps them out (*Tamez v. State*, `CaseLaw.priorsUnderStipulation_ruling`).
**A choice:** *Tamez* decided this for felony driving while intoxicated; it is
applied here to any jurisdictional priors (`CaseLaw.stipulationOutsideDwi`).
**A choice:** without that offer they are read with the rest
(`CaseLaw.surplusPriorsWithoutStipulation`). -/
def s3601_a1_readAtStart (u : PriorUse) (offersToStipulate : Bool) : Bool :=
  match u with
  | .jurisdictional => true
  | .beyondJurisdiction => !offersToStipulate
  | .enhancementOnly => false

/-- art. 36.01(a)(1): "shall not be read until the hearing on punishment is held
as provided in Article 37.07". This is the article's own holding back, which
speaks only of priors "alleged for purposes of enhancement only". `false` for a
jurisdictional prior kept out at the start by a stipulation
(`.beyondJurisdiction`) does not say it is never read: what becomes of it at
punishment is not modelled. -/
def s3601_a1_heldForPunishment (u : PriorUse) : Bool := u == .enhancementOnly

-- Felony DWI: the two jurisdictional priors are read even if stipulated.
#guard s3601_a1_readAtStart .jurisdictional true
-- Priors three through six stay out if the defendant stipulates to two.
#guard !s3601_a1_readAtStart .beyondJurisdiction true
#guard s3601_a1_readAtStart .beyondJurisdiction false
#guard !s3601_a1_readAtStart .enhancementOnly false
#guard s3601_a1_heldForPunishment .enhancementOnly && !s3601_a1_heldForPunishment .jurisdictional

/-- The steps of art. 36.01(a), numbered as there. -/
inductive Step where
  | readCharge        -- 1
  | specialPleas      -- 2
  | stateOpening      -- 3
  | stateTestimony    -- 4
  | defenseStatement  -- 5
  | defenseTestimony  -- 6
  | rebuttal          -- 7
  | punishment        -- 8
  deriving DecidableEq, Repr

structure Trial where
  /-- "A jury being impaneled in any criminal action". -/
  juryImpaneled : Bool := true
  /-- "The special pleas, if any". -/
  specialPleas : Bool := false
  /-- "the plea of not guilty is also relied upon". -/
  pleadsNotGuilty : Bool := true
  /-- The State's attorney made an opening statement. -/
  stateMakesOpening : Bool := true
  /-- The defendant's counsel stated "The nature of the defenses relied upon and
  the facts expected to be proved in their support". -/
  statesDefense : Bool := true
  /-- The defense offered testimony; `false` when it rests without any. -/
  offersTestimony : Bool := true
  /-- The defendant's counsel chose to open under Subsection (b). -/
  defenseChoosesEarly : Bool := false
  /-- "a finding of guilty". -/
  foundGuilty : Bool := false
  deriving DecidableEq, Repr

/-- art. 36.01(a)(2): "The special pleas, if any, shall be read by the
defendant's counsel, and if the plea of not guilty is also relied upon, it shall
also be stated." Is there anything to state? **A choice:** the plea of not
guilty is stated at this step even when there is no special plea
(`CaseLaw.notGuiltyWithoutSpecialPlea`). -/
def s3601_a2_stated (t : Trial) : Bool := t.specialPleas || t.pleadsNotGuilty

#guard s3601_a2_stated {} && !s3601_a2_stated { pleadsNotGuilty := false }

/-- art. 36.01(a)(3): "The State's attorney shall state to the jury the nature of
the accusation and the facts which are expected to be proved". **A choice:**
despite "shall state", the step is listed only when the statement was made, and a
trial without it is treated as one the article allows
(`CaseLaw.stateOpeningOptional`). -/
def s3601_a3 (t : Trial) : List Step := if t.stateMakesOpening then [.stateOpening] else []

#guard s3601_a3 {} == [.stateOpening] && s3601_a3 { stateMakesOpening := false } == []

/-- art. 36.01(b): "The defendant's counsel may make the opening statement for
the defendant immediately after the attorney representing the State makes the
opening statement for the State." **A choice:** with no State opening there is
nothing to follow, and the defense statement comes at (a)(5)
(`CaseLaw.earlyOpeningWithoutStateOpening`). -/
def s3601_b_early (t : Trial) : Bool :=
  t.defenseChoosesEarly && t.stateMakesOpening && t.statesDefense

#guard s3601_b_early { defenseChoosesEarly := true }
#guard !s3601_b_early { defenseChoosesEarly := true, stateMakesOpening := false }
#guard !s3601_b_early {}
#guard !s3601_b_early { defenseChoosesEarly := true, statesDefense := false }

/-- art. 36.01(a)(5): "The nature of the defenses relied upon and the facts
expected to be proved in their support shall be stated by defendant's counsel."
**A choice:** despite "shall be stated", the step is listed only when counsel made
the statement (`CaseLaw.defenseStepsOptional`). -/
def s3601_a5 (t : Trial) : List Step := if t.statesDefense then [.defenseStatement] else []

#guard s3601_a5 {} == [.defenseStatement] && s3601_a5 { statesDefense := false } == []

/-- art. 36.01(a)(6): "The testimony on the part of the defendant shall be
offered." **A choice:** these words place the testimony in the order and do not
make the defense offer any; the step is listed only when it did
(`CaseLaw.defenseStepsOptional`). -/
def s3601_a6 (t : Trial) : List Step := if t.offersTestimony then [.defenseTestimony] else []

#guard s3601_a6 {} == [.defenseTestimony] && s3601_a6 { offersTestimony := false } == []

/-- art. 36.01(a)(4)–(6), as (b) rearranges them: "At the conclusion of the
presentation of the State's testimony, the defendant's testimony shall be
offered". A defense that opened early does not state its case again. The
statement and the testimony are separate facts about what the defense did;
whether a defense that offers no testimony was entitled to make a statement is
not modelled. -/
def s3601_a4_6 (t : Trial) : List Step :=
  if s3601_b_early t then s3601_a5 t ++ [.stateTestimony] ++ s3601_a6 t
  else [.stateTestimony] ++ s3601_a5 t ++ s3601_a6 t

#guard s3601_a4_6 {} == [.stateTestimony, .defenseStatement, .defenseTestimony]
#guard s3601_a4_6 { defenseChoosesEarly := true } ==
  [.defenseStatement, .stateTestimony, .defenseTestimony]
#guard s3601_a4_6 { statesDefense := false, offersTestimony := false } == [.stateTestimony]

/-- art. 36.01(a)(8): "In the event of a finding of guilty, the trial shall then
proceed as set forth in Article 37.07." -/
def s3601_a8 (t : Trial) : List Step := if t.foundGuilty then [.punishment] else []

#guard s3601_a8 { foundGuilty := true } == [.punishment] && s3601_a8 {} == []

/-- art. 36.01 as a whole; `none` when no jury is impaneled. Item 7, "Rebutting
testimony may be offered on the part of each party", is an opportunity and is
always listed. -/
def s3601_order (t : Trial) : Option (List Step) :=
  if !t.juryImpaneled then none
  else some (
    [.readCharge] ++ (if s3601_a2_stated t then [.specialPleas] else []) ++ s3601_a3 t ++
    s3601_a4_6 t ++ [.rebuttal] ++ s3601_a8 t)

#guard s3601_order {} == some [.readCharge, .specialPleas, .stateOpening, .stateTestimony,
  .defenseStatement, .defenseTestimony, .rebuttal]
#guard s3601_order { defenseChoosesEarly := true, foundGuilty := true } ==
  some [.readCharge, .specialPleas, .stateOpening, .defenseStatement, .stateTestimony,
    .defenseTestimony, .rebuttal, .punishment]
#guard s3601_order { juryImpaneled := false } == none
-- The defense rests on the State's case, with no statement and no witness.
#guard s3601_order { statesDefense := false, offersTestimony := false } ==
  some [.readCharge, .specialPleas, .stateOpening, .stateTestimony, .rebuttal]

/-- art. 36.02: "The court shall allow testimony to be introduced at any time
before the argument of a cause is concluded, if it appears that it is necessary
to a due administration of justice." It is how testimony comes in out of the
order above. -/
def s3602_mustAllow (argumentConcluded appearsNecessary : Bool) : Bool :=
  !argumentConcluded && appearsNecessary

#guard s3602_mustAllow false true && !s3602_mustAllow true true && !s3602_mustAllow false false

/-! ### What art. 36.01 guarantees -/

/-- Every jury trial reads the charge first. -/
theorem order_starts_with_charge (t : Trial) (l : List Step) (h : s3601_order t = some l) :
    l.head? = some .readCharge := by
  simp only [s3601_order] at h
  split at h
  · contradiction
  · simp only [Option.some.injEq] at h
    subst h
    rfl

/-- Under either order a defense that states its case does so exactly once, and
the State's testimony comes before any of the defendant's. -/
theorem order_statement_once_state_first (t : Trial) :
    (s3601_a4_6 t).count .defenseStatement = (if t.statesDefense then 1 else 0) ∧
      (s3601_a4_6 t).filter (fun s => s != .defenseStatement) =
        .stateTestimony :: s3601_a6 t := by
  obtain ⟨j, s, n, o, d, w, e, g⟩ := t
  cases o <;> cases d <;> cases w <;> cases e <;> exact ⟨rfl, rfl⟩

/-- Punishment is reached exactly on a finding of guilty. -/
theorem punishment_iff_guilty (t : Trial) (l : List Step) (h : s3601_order t = some l) :
    .punishment ∈ l ↔ t.foundGuilty = true := by
  have h2 : Step.punishment ∉ (if s3601_a2_stated t then [Step.specialPleas] else []) := by
    split <;> simp
  have h3 : Step.punishment ∉ s3601_a3 t := by
    unfold s3601_a3
    split <;> simp
  have h46 : Step.punishment ∉ s3601_a4_6 t := by
    unfold s3601_a4_6 s3601_a5 s3601_a6
    repeat' split
    all_goals simp
  simp only [s3601_order] at h
  split at h
  · contradiction
  · simp only [Option.some.injEq] at h
    subst h
    simp only [List.mem_append, h2, h3, h46, s3601_a8]
    cases t.foundGuilty <;> simp

/-- An enhancement-only prior is never read at the start and is always held. -/
theorem enhancement_held (stip : Bool) :
    s3601_a1_readAtStart .enhancementOnly stip = false ∧
      s3601_a1_heldForPunishment .enhancementOnly = true := by
  cases stip <;> decide

/-! ## 2. Arts. 36.13 and 38.04: who judges what -/

inductive Matter where
  | fact | law
  deriving DecidableEq, Repr

inductive Decider where
  | jury | court
  /-- The Code provides otherwise; art. 36.13 does not say who then decides. -/
  | asCodeProvides
  deriving DecidableEq, Repr

/-- art. 36.13: "Unless otherwise provided in this Code, the jury is the
exclusive judge of the facts, but it is bound to receive the law from the court
and be governed thereby." **A choice:** the opening proviso is read to reach the
facts clause only (`CaseLaw.provisoAndTheLaw`). -/
def s3613 (m : Matter) (codeProvidesOtherwise : Bool) : Decider :=
  match m with
  | .law => .court
  | .fact => if codeProvidesOtherwise then .asCodeProvides else .jury

#guard s3613 .fact false == .jury && s3613 .fact true == .asCodeProvides && s3613 .law false == .court

/-- The exceptions of art. 38.04. -/
inductive Directs where
  /-- No rule of law about this fact or this evidence. -/
  | nothing
  /-- "proof of any particular fact is to be taken as ... conclusive ... proof
  of the existence of another fact". -/
  | conclusiveProof
  /-- "... or presumptive proof". What a penal-law presumption then does is Penal
  Code § 2.05: against the defendant, the jury "may find" the element "but it is
  not bound to so find". -/
  | presumptiveProof
  /-- "the law directs that a certain degree of weight is to be attached to a
  certain species of evidence", as art. 38.14 does for an accomplice. -/
  | weight
  deriving DecidableEq, Repr

/-- art. 38.04: "The jury, in all cases, is the exclusive judge of the facts
proved, and of the weight to be given to the testimony, except where it is
provided by law that ..." -/
def s3804_exclusive (d : Directs) : Bool := d == .nothing

#guard s3804_exclusive .nothing
#guard !s3804_exclusive .conclusiveProof && !s3804_exclusive .presumptiveProof
#guard !s3804_exclusive .weight

/-- What the law says about a fact or a kind of evidence, and where it says it. -/
structure Direction where
  directs : Directs := .nothing
  /-- The rule in `directs` is in the Code of Criminal Procedure. -/
  inThisCode : Bool := false
  /-- A provision of this Code gives the fact to someone other than the jury, as
  art. 42.013 has "the court" determine and find that an offense involved family
  violence. -/
  codeAssignsElsewhere : Bool := false
  deriving DecidableEq, Repr

/-- What art. 36.13's "Unless otherwise provided in this Code" sees in `d`: a
rule of this Code on proof or weight, or a provision of this Code that puts the
fact elsewhere. -/
def Direction.codeProvides (d : Direction) : Bool :=
  (d.directs != .nothing && d.inThisCode) || d.codeAssignsElsewhere

#guard ({ codeAssignsElsewhere := true } : Direction).codeProvides
#guard !({ directs := .weight } : Direction).codeProvides

/-- Is the fact the jury's alone? **Two choices:** art. 38.04, which excepts
what is "provided by law" anywhere, governs over art. 36.13, which excepts only
what is "provided in this Code" (`CaseLaw.lawOutsideTheCode`); and a provision of
this Code that gives the fact to another takes it from the jury under art. 36.13,
although art. 38.04 says "in all cases" and names no such exception
(`CaseLaw.factGivenToAnother`). -/
def juryAloneJudges (d : Direction) : Bool :=
  s3804_exclusive d.directs && !d.codeAssignsElsewhere

#guard juryAloneJudges {}
#guard !juryAloneJudges { directs := .weight, inThisCode := true }
#guard !juryAloneJudges { directs := .presumptiveProof }
#guard !juryAloneJudges { codeAssignsElsewhere := true }

/-- The jury never judges the law under art. 36.13, whatever the Code provides.
This holds on the recorded choice that the proviso does not reach the law clause
(`CaseLaw.provisoAndTheLaw`). -/
theorem law_from_court (b : Bool) : s3613 .law b = .court := rfl

/-- **Two answers.** On their words the articles disagree whether the jury is
the exclusive judge in two cases: a law outside this Code directs what proves
what, or how much evidence weighs (art. 36.13 still says the jury, art. 38.04
excepts the case); or this Code gives the fact to another with no such direction
about proof or weight (art. 36.13 excepts the case, art. 38.04 still says the
jury). -/
theorem facts_two_answers (d : Direction) :
    (s3613 .fact d.codeProvides == .jury) ≠ s3804_exclusive d.directs ↔
      (d.directs ≠ .nothing ∧ d.inThisCode = false ∧ d.codeAssignsElsewhere = false) ∨
        (d.directs = .nothing ∧ d.codeAssignsElsewhere = true) := by
  obtain ⟨k, c, a⟩ := d
  cases k <;> cases c <;> cases a <;> decide

/-! ## 3. Art. 38.03: presumption of innocence -/

/-- What an element is. Penal Code § 1.07(a)(22)(A)–(D). -/
inductive ElementKind where
  | conduct | culpability | result | negationOfException
  deriving DecidableEq, Repr

structure Element where
  kind : ElementKind
  /-- The factfinder's finding; the article does not define the standard. -/
  provedBeyondReasonableDoubt : Bool
  deriving DecidableEq, Repr

/-- art. 38.03: "unless each element of the offense is proved beyond a reasonable
doubt". -/
def s3803_someElementUnproved (es : List Element) : Bool :=
  es.any fun e => !e.provedBeyondReasonableDoubt

#guard s3803_someElementUnproved [⟨.conduct, true⟩, ⟨.culpability, false⟩]
#guard !s3803_someElementUnproved [⟨.conduct, true⟩, ⟨.culpability, true⟩]

/-- art. 38.03: "All persons are presumed to be innocent and no person may be
convicted of an offense unless each element of the offense is proved beyond a
reasonable doubt." Is a conviction barred? **A choice:** the standard is applied
only to a trial on a plea of not guilty (`CaseLaw.reasonableDoubtOnGuiltyPlea`).
`false` on a plea of guilty or nolo contendere does not say that no evidence is
needed: on a felony plea with the jury waived, art. 1.15 has the State introduce
evidence "showing the guilt of the defendant". -/
def s3803_convictionBarred (pleadsNotGuilty : Bool) (es : List Element) : Bool :=
  pleadsNotGuilty && s3803_someElementUnproved es

#guard s3803_convictionBarred true [⟨.negationOfException, false⟩]
#guard !s3803_convictionBarred true [⟨.result, true⟩]
#guard !s3803_convictionBarred false [⟨.result, false⟩]

/-- Something a juror might count against the defendant. -/
inductive Circumstance where
  /-- Anything not named below; whether it is admissible is for other law. -/
  | other
  /-- "arrested", "confined", "indicted for, or otherwise charged with, the
  offense". -/
  | arrested | confined | indicted | otherwiseCharged
  /-- He did not testify (art. 38.08). -/
  | didNotTestify
  deriving DecidableEq, Repr

/-- art. 38.03: "The fact that he has been arrested, confined, or indicted for,
or otherwise charged with, the offense gives rise to no inference of guilt at
his trial." -/
def s3803_noInference : Circumstance → Bool
  | .arrested | .confined | .indicted | .otherwiseCharged => true
  | .other | .didNotTestify => false

#guard s3803_noInference .indicted && s3803_noInference .confined && !s3803_noInference .other

/-- art. 38.08: "the failure of any defendant to so testify shall not be taken
as a circumstance against him". -/
def s3808_notACircumstance (c : Circumstance) : Bool := c == .didNotTestify

#guard s3808_notACircumstance .didNotTestify && !s3808_notACircumstance .arrested

/-- Arts. 38.03 and 38.08 together: may it count toward guilt? -/
def mayCountAgainst (c : Circumstance) : Bool :=
  !s3803_noInference c && !s3808_notACircumstance c

#guard mayCountAgainst .other && !mayCountAgainst .arrested && !mayCountAgainst .didNotTestify

/-- Of the things listed here, only what the articles do not name may count. -/
theorem only_other_counts (c : Circumstance) : mayCountAgainst c = true ↔ c = .other := by
  cases c <;> decide

/-- One unproved element bars conviction on a plea of not guilty, however many
others are proved. -/
theorem unproved_element_bars (es : List Element) (e : Element) (he : e ∈ es)
    (h : e.provedBeyondReasonableDoubt = false) : s3803_convictionBarred true es = true := by
  simp only [s3803_convictionBarred, s3803_someElementUnproved, Bool.true_and, List.any_eq_true]
  exact ⟨e, he, by simp [h]⟩

/-! ## 4. Art. 38.05: the judge -/

/-- Where in the trial a remark is made. -/
inductive Stage where
  | voirDire
  | guiltStage
  /-- After a verdict of guilty, while a verdict on punishment is still to come. -/
  | punishmentStage
  /-- The last verdict has been returned. -/
  | afterLastVerdict
  deriving DecidableEq, Repr

/-- "previous to the return of the verdict". **A choice:** in a trial with two
stages the bar lasts until the last verdict
(`CaseLaw.verdictThatEndsTheBar`). -/
def beforeVerdict : Stage → Bool
  | .voirDire | .guiltStage | .punishmentStage => true
  | .afterLastVerdict => false

structure Remark where
  /-- Made "In ruling upon the admissibility of evidence". -/
  inRulingOnAdmissibility : Bool := false
  /-- It discusses or comments "upon the weight of the same or its bearing in the
  case". -/
  onWeightOrBearing : Bool := false
  /-- "calculated to convey to the jury his opinion of the case". -/
  calculatedToConveyOpinion : Bool := false
  stage : Stage := .guiltStage
  deriving DecidableEq, Repr

/-- art. 38.05, first clause: "In ruling upon the admissibility of evidence, the
judge shall not discuss or comment upon the weight of the same or its bearing in
the case, but shall simply decide whether or not it is admissible". -/
def s3805_ruling (r : Remark) : Bool := r.inRulingOnAdmissibility && r.onWeightOrBearing

#guard s3805_ruling { inRulingOnAdmissibility := true, onWeightOrBearing := true }
#guard !s3805_ruling { inRulingOnAdmissibility := true }

/-- art. 38.05, second clause: "nor shall he, at any stage of the proceeding
previous to the return of the verdict, make any remark calculated to convey to
the jury his opinion of the case." -/
def s3805_remark (r : Remark) : Bool := beforeVerdict r.stage && r.calculatedToConveyOpinion

#guard s3805_remark { calculatedToConveyOpinion := true, stage := .voirDire }
#guard s3805_remark { calculatedToConveyOpinion := true, stage := .punishmentStage }
#guard !s3805_remark { calculatedToConveyOpinion := true, stage := .afterLastVerdict }

def s3805_forbidden (r : Remark) : Bool := s3805_ruling r || s3805_remark r

#guard s3805_forbidden { calculatedToConveyOpinion := true }
#guard !s3805_forbidden { onWeightOrBearing := true }

/-- May the defendant complain of the remark on appeal, objected to or not? The
article says nothing of objections; none is needed (*Riley v. State*, following
*Proenza v. State*; `CaseLaw.remarkWithoutObjection_ruling`). **A choice:** a
complaint he expressly waived is lost, as art. 1.14(a) lets a defendant "waive
any rights secured him by law" (`CaseLaw.expressWaiverOfRemark`). -/
def s3805_mayRaiseOnAppeal (r : Remark) (_objected waivedExpressly : Bool) : Bool :=
  s3805_forbidden r && !waivedExpressly

#guard s3805_mayRaiseOnAppeal { calculatedToConveyOpinion := true } false false
#guard !s3805_mayRaiseOnAppeal { calculatedToConveyOpinion := true } false true
#guard !s3805_mayRaiseOnAppeal {} true false

/-- The ruling clause is not limited by the words "previous to the return of the
verdict": those belong to the second clause. -/
theorem ruling_clause_any_stage (r : Remark) (s : Stage) :
    s3805_ruling { r with stage := s } = s3805_ruling r := rfl

/-- After the last verdict only the ruling clause can be broken. -/
theorem after_verdict_only_ruling (r : Remark) (h : r.stage = .afterLastVerdict) :
    s3805_forbidden r = s3805_ruling r := by
  simp [s3805_forbidden, s3805_remark, beforeVerdict, h]

/-! ## 5. Art. 38.08: the defendant as a witness -/

inductive Role where
  | defendant | otherPerson
  deriving DecidableEq, Repr

/-- art. 38.08: "Any defendant in a criminal action shall be permitted to testify
in his own behalf therein". The article gives the permission only; what he may
say is for the rules of evidence. `false` means this article gives none. -/
def s3808_mayTestify (r : Role) : Bool := r == .defendant

#guard s3808_mayTestify .defendant && !s3808_mayTestify .otherPerson

inductive Speaker where
  | stateCounsel | defendantsCounsel | codefendantsCounsel | judge | witness
  deriving DecidableEq, Repr

/-- "counsel in the cause". The judge is not counsel (art. 38.05 covers him).
**A choice:** the words reach the defendant's own counsel too
(`CaseLaw.ownCounselMention`). -/
def Speaker.isCounsel : Speaker → Bool
  | .stateCounsel | .defendantsCounsel | .codefendantsCounsel => true
  | .judge | .witness => false

#guard Speaker.isCounsel .codefendantsCounsel && !Speaker.isCounsel .judge

/-- A remark said to point at the defendant's silence, seen "from the jury's
standpoint". -/
structure Reference where
  /-- "manifestly intended" as a comment on the failure to testify. -/
  manifestlyIntended : Bool := false
  /-- "of such a character that the jury would necessarily and naturally take it
  as a comment". -/
  juryWouldNecessarilyTakeIt : Bool := false
  /-- It calls attention to the absence of evidence that only the defendant's
  testimony could supply. -/
  pointsToEvidenceOnlyDefendantHas : Bool := false
  /-- It "might be construed as an implied or indirect allusion". -/
  mightBeReadAsAllusion : Bool := false
  deriving DecidableEq, Repr

/-- art. 38.08: "alluded to or commented on", as *Madden v. State* reads it
(`CaseLaw.indirectAllusion_ruling`): an allusion that a jury merely might hear
is not enough. -/
def s3808_alludes (x : Reference) : Bool :=
  x.manifestlyIntended || x.juryWouldNecessarilyTakeIt || x.pointsToEvidenceOnlyDefendantHas

#guard s3808_alludes { manifestlyIntended := true }
#guard s3808_alludes { pointsToEvidenceOnlyDefendantHas := true }
#guard !s3808_alludes { mightBeReadAsAllusion := true }

/-- art. 38.08: "nor shall the same be alluded to or commented on by counsel in
the cause". `testified` is whether the defendant testified in the stage of the
trial the remark speaks to. **A choice:** the failure is measured stage by
stage, so testifying only on punishment does not open his silence on guilt
(`CaseLaw.failureByStage`). -/
def s3808_remarkBarred (who : Speaker) (testified : Bool) (x : Reference) : Bool :=
  who.isCounsel && !testified && s3808_alludes x

#guard s3808_remarkBarred .stateCounsel false { manifestlyIntended := true }
#guard s3808_remarkBarred .defendantsCounsel false { manifestlyIntended := true }
#guard !s3808_remarkBarred .stateCounsel true { manifestlyIntended := true }
#guard !s3808_remarkBarred .judge false { manifestlyIntended := true }

/-- If he testified there is no failure to allude to. -/
theorem testified_nothing_barred (who : Speaker) (x : Reference) :
    s3808_remarkBarred who true x = false := by
  simp [s3808_remarkBarred]

/-- An indirect allusion alone is never barred. -/
theorem indirect_alone_not_barred (who : Speaker) (b : Bool) :
    s3808_remarkBarred who b { mightBeReadAsAllusion := true } = false := by
  simp [s3808_remarkBarred, s3808_alludes]

/-! ## 6. Questions for case law -/

namespace CaseLaw

def priorsUnderStipulation : OpenQuestion where
  sections := [(.CR, "36.01"), (.PE, "49.09")]
  question := "Art. 36.01(a)(1) withholds only priors alleged for enhancement alone. When the \
    defendant offers to stipulate to the jurisdictional priors, which priors are still read to \
    the jury at the start?"
  assumed := "The jurisdictional number of them, and none beyond it (`s3601_a1_readAtStart`)."

def priorsUnderStipulation_ruling : Ruling priorsUnderStipulation where
  citation := "Tamez v. State, 11 S.W.3d 198, 202-03 (Tex. Crim. App. 2000)"
  opinion := 1960475
  court := .highest
  words := "In cases where the defendant agrees to stipulate to the two previous DWI \
    convictions, we find that the proper balance is struck when the State reads the indictment \
    at the beginning of trial, mentioning only the two jurisdictional prior convictions, but is \
    foreclosed from presenting evidence of the convictions during its case-in-chief."
  holding := "In a felony DWI trial, a defendant who stipulates to the two jurisdictional \
    convictions still has those two read at the start; convictions beyond the two are neither \
    read nor proved in the State's case-in-chief, and no evidence of the two is offered there."
  changed := true
  currency := "Art. 36.01 has not been amended since September 1, 1987, before the opinion. \
    Penal Code § 49.09(b) has been amended since, adding a one-conviction route; the \
    two-conviction route Tamez dealt with remains in (b)(2)."

def surplusPriorsWithoutStipulation : OpenQuestion where
  sections := [(.CR, "36.01")]
  question := "With no offer to stipulate, may the State read prior convictions alleged beyond \
    the number jurisdiction needs?"
  assumed := "Yes (`s3601_a1_readAtStart`): they are not alleged for enhancement only."
theorem surplusPriorsWithoutStipulation_settled : Settled surplusPriorsWithoutStipulation := sorry

def stipulationOutsideDwi : OpenQuestion where
  sections := [(.CR, "36.01")]
  question := "Does a stipulation to the jurisdictional priors keep further priors from being \
    read for offenses other than driving while intoxicated?"
  assumed := "Yes (`s3601_a1_readAtStart` takes no account of the offense)."
theorem stipulationOutsideDwi_settled : Settled stipulationOutsideDwi := sorry

def notGuiltyWithoutSpecialPlea : OpenQuestion where
  sections := [(.CR, "36.01")]
  question := "Item 2 of art. 36.01(a) speaks of the plea of not guilty as 'also' relied upon \
    beside special pleas. Is it stated at that point when there is no special plea?"
  assumed := "Yes (`s3601_a2_stated`)."
theorem notGuiltyWithoutSpecialPlea_settled : Settled notGuiltyWithoutSpecialPlea := sorry

def provisoAndTheLaw : OpenQuestion where
  sections := [(.CR, "36.13")]
  question := "Does 'Unless otherwise provided in this Code' also qualify the jury's duty to \
    receive the law from the court?"
  assumed := "No (`s3613`): the proviso reaches the facts clause only."
theorem provisoAndTheLaw_settled : Settled provisoAndTheLaw := sorry

def stateOpeningOptional : OpenQuestion where
  sections := [(.CR, "36.01")]
  question := "Art. 36.01(a)(3) says the State's attorney 'shall state' the accusation and the \
    expected facts to the jury. May a trial go on without the State's opening statement?"
  assumed := "Yes (`s3601_a3`): the step is listed only when the statement was made."
theorem stateOpeningOptional_settled : Settled stateOpeningOptional := sorry

def defenseStepsOptional : OpenQuestion where
  sections := [(.CR, "36.01")]
  question := "Art. 36.01(a)(5) and (6) say the defenses 'shall be stated' by counsel and the \
    defendant's testimony 'shall be offered'. May the defense go without a statement or without \
    testimony?"
  assumed := "Yes (`s3601_a5`, `s3601_a6`): each step is listed only when the defense took it."
theorem defenseStepsOptional_settled : Settled defenseStepsOptional := sorry

def earlyOpeningWithoutStateOpening : OpenQuestion where
  sections := [(.CR, "36.01")]
  question := "When the State makes no opening statement, may the defendant's counsel still \
    open before the State's testimony under art. 36.01(b)?"
  assumed := "No (`s3601_b_early`): (b) places the statement immediately after the State's."

def earlyOpeningWithoutStateOpening_ruling : Ruling earlyOpeningWithoutStateOpening where
  citation := "Moore v. State, 868 S.W.2d 787, 790-91 (Tex. Crim. App. 1993)"
  opinion := 1728609
  court := .highest
  words := "We therefore conclude art. 36.01(b) of the Texas Code of Criminal Procedure is \
    inapplicable in cases in which the State waives opening ... statement. In such cases, the \
    defendant may make an opening statement upon the close of the State's case in chief \
    pursuant to art. 36.01(a)."
  holding := "When the State makes no opening statement, art. 36.01(b) gives the defense no right to \
    open before the State's testimony; it may open after the State rests under art. 36.01(a). \
    Moore does not say whether a court may allow an early opening in its discretion."
  changed := false
  currency := "Art. 36.01 was last amended in 1987, adding subsection (b), the text Moore construed."

def lawOutsideTheCode : OpenQuestion where
  sections := [(.CR, "36.13"), (.CR, "38.04")]
  question := "Art. 36.13 excepts only what is provided in the Code of Criminal Procedure; art. \
    38.04 excepts what is provided by law. Does a law outside the Code that directs proof or \
    weight limit the jury?"
  assumed := "Yes (`juryAloneJudges` follows art. 38.04)."

def lawOutsideTheCode_statute : StatuteAnswer lawOutsideTheCode where
  citation := "Tex. Code Crim. Proc. art. 38.04"
  code := .CR
  sect := "38.04"
  words := "except where it is provided by law that proof of any particular fact is to be taken as \
    either conclusive or presumptive proof of the existence of another fact, or where the law \
    directs that a certain degree of weight is to be attached to a certain species of \
    evidence."
  holding := "Yes. Art. 38.04 excepts what is provided 'by law', not only by this Code. Art. 38.04 is \
    itself a provision of this Code, so art. 36.13's 'unless otherwise provided in this Code' \
    admits its exception. A law outside the Code that directs proof or weight therefore \
    qualifies the jury's role, to the extent that law provides and the constitutions allow."
  changed := false

def factGivenToAnother : OpenQuestion where
  sections := [(.CR, "36.13"), (.CR, "38.04"), (.CR, "42.013")]
  question := "Art. 38.04 calls the jury the exclusive judge of the facts 'in all cases', with \
    exceptions for directions about proof and weight; art. 36.13 excepts whatever the Code \
    otherwise provides. Does a provision of the Code that gives a fact to the court, such as \
    art. 42.013, take that fact from the jury?"
  assumed := "Yes (`juryAloneJudges` follows art. 36.13's proviso)."

def factGivenToAnother_statute : StatuteAnswer factGivenToAnother where
  citation := "Tex. Code Crim. Proc. art. 36.13"
  code := .CR
  sect := "36.13"
  words := "Unless otherwise provided in this Code, the jury is the exclusive judge of the facts"
  holding := "Yes. Art. 36.13 makes the jury the exclusive judge of the facts \"unless otherwise \
    provided in this Code\", and art. 42.013, added in 1993, provides otherwise by giving the \
    family violence finding to the court. That later, specific provision also prevails over \
    the general \"in all cases\" of art. 38.04 (Gov't Code §§ 311.025-.026). This is a \
    statutory answer only; constitutional jury-right limits on facts that raise punishment are \
    a separate matter."
  changed := false

def reasonableDoubtOnGuiltyPlea : OpenQuestion where
  sections := [(.CR, "38.03"), (.CR, "1.15")]
  question := "Does art. 38.03's requirement of proof of each element beyond a reasonable doubt \
    govern a conviction on a plea of guilty or nolo contendere?"
  assumed := "No (`s3803_convictionBarred`): the standard is applied only on a plea of not \
    guilty. (Art. 1.15 separately requires evidence of guilt on a felony plea with the jury \
    waived.)"
theorem reasonableDoubtOnGuiltyPlea_settled : Settled reasonableDoubtOnGuiltyPlea := sorry

def verdictThatEndsTheBar : OpenQuestion where
  sections := [(.CR, "38.05"), (.CR, "37.07")]
  question := "In a trial with a punishment stage, does 'previous to the return of the verdict' \
    end with the verdict of guilt or with the last verdict?"
  assumed := "With the last verdict (`beforeVerdict`)."
theorem verdictThatEndsTheBar_settled : Settled verdictThatEndsTheBar := sorry

def remarkWithoutObjection : OpenQuestion where
  sections := [(.CR, "38.05")]
  question := "Must the defendant have objected at trial to complain on appeal of a remark art. \
    38.05 forbids?"
  assumed := "No (`s3805_mayRaiseOnAppeal`)."

def remarkWithoutObjection_ruling : Ruling remarkWithoutObjection where
  citation := "Riley v. State, No. 13-23-00359-CR (Tex. App.—Corpus Christi-Edinburg Mar. 16, \
    2026) (published), citing Proenza v. State, 541 S.W.3d 786, 798-99 (Tex. Crim. App. 2017)"
  opinion := 11279827
  court := .appeals
  words := "Violations of Article 38.05 may be raised for the first time on appeal."
  holding := "A complaint that the judge broke art. 38.05 is not lost by failing to object. The \
    court stated this as the governing standard, citing Proenza, and then found no violation."
  changed := false
  currency := "Art. 38.05 carries only its 1965 source, so it has not been amended since the \
    opinion or since Proenza. Later review of Riley was not checked."

def expressWaiverOfRemark : OpenQuestion where
  sections := [(.CR, "38.05"), (.CR, "1.14")]
  question := "May a defendant who expressly waived the complaint still raise on appeal a remark \
    art. 38.05 forbids?"
  assumed := "No (`s3805_mayRaiseOnAppeal`): art. 1.14(a) lets him waive the right."
theorem expressWaiverOfRemark_settled : Settled expressWaiverOfRemark := sorry

def indirectAllusion : OpenQuestion where
  sections := [(.CR, "38.08")]
  question := "Is every allusion to the defendant's failure to testify barred, including one \
    that is only implied or indirect?"
  assumed := "No (`s3808_alludes`): the remark must be manifestly intended, or necessarily and \
    naturally taken, as a comment on the failure, or point to evidence only he could give."

def indirectAllusion_ruling : Ruling indirectAllusion where
  citation := "Madden v. State, 799 S.W.2d 683, 699-700 (Tex. Crim. App. 1990)"
  opinion := 2381074
  court := .highest
  words := "the offensive language, when viewed from the jury’s standpoint, must be manifestly \
    intended or be of such a character that the jury would necessarily and naturally take it as \
    a comment on the accused’s failure to testify. It is not sufficient that the language might \
    be construed as an implied or indirect allusion to the defendant’s failure to testify."
  holding := "Art. 38.08 is not broken by language that only might be heard as an implied or \
    indirect allusion (the court quoting and applying Montoya v. State). A remark that calls \
    attention to the absence of evidence only the defendant's testimony could supply does \
    break it."
  changed := true
  currency := "Art. 38.08 carries only its 1965 source, so it has not been amended since the \
    opinion."

def ownCounselMention : OpenQuestion where
  sections := [(.CR, "38.08")]
  question := "Does art. 38.08 forbid the defendant's own counsel to mention that he did not \
    testify?"
  assumed := "Yes (`Speaker.isCounsel`): the words are 'by counsel in the cause'."
theorem ownCounselMention_settled : Settled ownCounselMention := sorry

def failureByStage : OpenQuestion where
  sections := [(.CR, "38.08"), (.CR, "37.07")]
  question := "If the defendant testifies only at the punishment stage, may counsel then \
    comment on his not testifying on guilt?"
  assumed := "No (`s3808_remarkBarred`): the failure is measured stage by stage."
theorem failureByStage_settled : Settled failureByStage := sorry

end CaseLaw

end TxLaw.Rules.CR.TrialConductAndProof
