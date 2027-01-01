import TxLaw.Rules.Core

/-!
# Code of Criminal Procedure arts. 11.073 and 46.05: new science and competency to be executed

From the official text, with the earlier words read from the enrolled bills:
SB 344 (2013) and HB 3724 (2015) for art. 11.073; HB 1545 (2007) for art. 46.05.

**Art. 11.073** (habeas relief on new scientific evidence) does not exist for an
application filed before 1 September 2013. HB 3724 rewrote (d), effective
1 September 2015, to name "a testifying expert's scientific knowledge"; it has no
clause about applications already pending.

**Art. 46.05** (competency to be executed). HB 1545 applies "only to a motion
filed … on or after" 1 September 2007. It changed (g), (k) and (l), which decide
what the Court of Criminal Appeals may review, and added (l-1). The standard of
(h) did not change.

**Modelled.** Art. 11.073(a)–(d), with the gate for a subsequent application under
art. 11.07 § 4(a)(1); art. 46.05(a), (e), (f), (h), (l) and (l-1).

**Not modelled.** Whether evidence is "scientific"; the Rules of Evidence; the
gates of arts. 11.071 § 5 and 11.072 § 9 (§ 9 has the shape of 11.07 § 4 without
an actual-innocence route; § 5 differs in reaching any application "filed after
filing an initial application", disposed of or not); the actual-innocence route
of 11.07 § 4(a)(2); art. 46.05(b)–(d), (i), (j), (m), (n); what due process
requires of the hearing (*Ford v. Wainwright*, *Panetti v. Quarterman*), which
no Texas text states. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CR.NewScienceAndCompetency

/-! ## 1. Art. 11.073: types -/

/-- What (d) speaks of as having changed. -/
inductive Change where
  /-- The field of scientific knowledge. -/
  | fieldOfKnowledge
  /-- A testifying expert's own scientific knowledge (named since 2015). -/
  | expertsOwnKnowledge
  /-- A scientific method. -/
  | method
  deriving DecidableEq, Repr

/-- One application for habeas relief on scientific evidence. -/
structure Application where
  /-- The day the application was filed. -/
  filed : Day
  /-- Filed "in the manner provided by Article 11.07, 11.071, or 11.072". -/
  inStatutoryManner : Bool := true
  /-- (a): "relevant scientific evidence". -/
  relevantScientificEvidence : Bool := true
  /-- (a)(1): it "was not available to be offered by a convicted person at the
  convicted person's trial". -/
  notAvailableToOffer : Bool := false
  /-- (a)(2): it "contradicts scientific evidence relied on by the state at trial". -/
  contradictsStateScience : Bool := false
  /-- (b)(1)(A): "relevant scientific evidence is currently available". -/
  currentlyAvailable : Bool := true
  /-- What has changed behind the evidence, and the day of each change. -/
  changes : List (Change × Day) := []
  /-- The evidence could not have been had with reasonable diligence before or
  during trial, for a reason other than a change (d) speaks of. A finding of
  fact. -/
  otherwiseNotAscertainable : Bool := false
  /-- If so, the first day on which reasonable diligence would have turned it up
  all the same; `none` if no such day had come. Read only with
  `otherwiseNotAscertainable`. -/
  otherwiseAscertainableFrom : Option Day := none
  /-- The day of trial. -/
  trial : Day
  /-- (b)(1)(B): admissible under the Rules of Evidence at a trial held on the
  date of the application. -/
  admissibleOnFilingDate : Bool
  /-- (b)(2): the court finds that, "on the preponderance of the evidence the
  person would not have been convicted". The court's finding of fact. -/
  findsWouldNotHaveBeenConvicted : Bool
  /-- The day an earlier application on the same conviction was filed, if one was. -/
  previousFiled : Option Day := none
  /-- When this application was filed there had been no "final disposition of an
  initial application challenging the same conviction" (art. 11.07 § 4(a); art.
  11.072 § 9(a) says "of an initial application under this article"). Art.
  11.071 § 5 asks no such thing, so this stays `false` for a death-penalty
  application. -/
  initialStillPending : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. Art. 11.073: which text -/

inductive Version where
  | v2013 | v2015
  deriving DecidableEq, Repr

/-- The version for an application filed on `filed`; `none` before there was an
art. 11.073. -/
def versionOn (filed : Day) : Option Version :=
  if date 2015 9 1 ≤ filed then some .v2015
  else if date 2013 9 1 ≤ filed then some .v2013
  else none

/-- How (d) of 2013 ("the scientific knowledge or method on which the relevant
scientific evidence is based") is read. -/
inductive Reading where
  /-- One expert's changed knowledge is "scientific knowledge" (*Ex parte
  Robbins*, 2014). -/
  | individual
  /-- Only a change in the science itself counts (the dissents there of Keller,
  P.J., joined by Hervey, J., and of Keasler, J.; Meyers, J., dissented on
  another ground). -/
  | fieldOnly
  deriving DecidableEq, Repr

/-- Does (d) direct the court to this kind of change? Since 2015 all three are
named; under the 2013 words it depends on the reading. -/
def counts (v : Version) (r : Reading) : Change → Bool
  | .fieldOfKnowledge | .method => true
  | .expertsOwnKnowledge => v == .v2015 || r == .individual

/-! ## 3. Art. 11.073: the text -/

/-- (a): the article "applies to relevant scientific evidence that: (1) was not
available … ; or (2) contradicts scientific evidence relied on by the state". -/
def a (p : Application) : Bool :=
  p.relevantScientificEvidence && (p.notAvailableToOffer || p.contradictsStateScience)

/-- (d): has something (d) names "changed since" `since`? -/
def changedSince (v : Version) (r : Reading) (p : Application) (since : Day) : Bool :=
  p.changes.any fun (c, on) => counts v r c && since < on

/-- Not ascertainable through reasonable diligence on or before `d`: a change
(d) names came later, or some other reason still held on `d`. (d) says only that
the court "shall consider" such a change; treating it as enough is what *Robbins*
did. (b)(1)(A) asks this of the trial and (c) of an earlier filing, and the
answers may differ. -/
def notAscertainableBy (v : Version) (r : Reading) (p : Application) (d : Day) : Bool :=
  changedSince v r p d
    || (p.otherwiseNotAscertainable && p.otherwiseAscertainableFrom.all fun from_ => d < from_)

/-- (b)(1)(A): currently available, and not available at trial because not
ascertainable "before the date of or during the convicted person's trial". The
comparison is with the trial, as (b)(1)(A) says, in an original and a subsequent
application alike (see `CaseLaw.measuredFrom`). -/
def b1A (v : Version) (r : Reading) (p : Application) : Bool :=
  p.currentlyAvailable && notAscertainableBy v r p p.trial

/-- (b)(1)(B) -/
def b1B (p : Application) : Bool := p.admissibleOnFilingDate

/-- (b)(2) -/
def b2 (p : Application) : Bool := p.findsWouldNotHaveBeenConvicted

/-- (c): the claim "could not have been presented previously" because the
evidence was not ascertainable on or before the day the earlier application was
filed. -/
def c (v : Version) (r : Reading) (p : Application) (previous : Day) : Bool :=
  notAscertainableBy v r p previous

/-- Art. 11.07 § 4(a)(1) and (b): the *legal* basis was unavailable. The Court of
Criminal Appeals held art. 11.073 itself to be a new legal basis for one whose
earlier application was filed before it took effect. -/
def newLegalBasis (previous : Day) : Bool := previous < date 2013 9 1

/-- May the application be considered? Art. 11.07 § 4(a) bars only one "filed
after final disposition of an initial application"; an original one, or one
filed while the initial application is still pending, is not barred by it. -/
def mayBeConsidered (v : Version) (r : Reading) (p : Application) : Bool :=
  match p.previousFiled with
  | none => true
  | some d => p.initialStillPending || c v r p d || newLegalBasis d

/-- (b) under a given version and reading. -/
def reliefIn (p : Application) (v : Version) (r : Reading) : Bool :=
  a p && p.inStatutoryManner && b1A v r p && b1B p && b2 p && mayBeConsidered v r p

/-- May the court grant relief on this application, under the words for the day
it was filed and the reading given? -/
def reliefUnder (p : Application) (r : Reading) : Bool :=
  match versionOn p.filed with
  | none => false
  | some v => reliefIn p v r

/-- Relief as the Court of Criminal Appeals reads the article. -/
def relief (p : Application) : Bool := reliefUnder p .individual

/-- The other date for a subsequent application: (b)(1)(A) asked of the day the
earlier application was filed, as (d)(2) speaks (Judge Keasler's dissent in
*Ex parte Robbins*, 2014). For an original application it is `reliefIn`. -/
def reliefFromEarlierFiling (p : Application) (v : Version) (r : Reading) : Bool :=
  match p.previousFiled with
  | none => reliefIn p v r
  | some d => reliefIn p v r && notAscertainableBy v r p d

/-! ## 4. Art. 46.05: types -/

/-- What art. 46.05 asks about a person sentenced to death. -/
structure Prisoner where
  /-- The day the art. 46.05 motion was filed. -/
  motionFiled : Day
  /-- The scheduled execution date. -/
  executionDate : Day
  /-- (h)(1): understands "that he or she is to be executed". -/
  understandsToBeExecuted : Bool
  /-- (h)(1): understands "that the execution is imminent". -/
  understandsImminent : Bool := understandsToBeExecuted
  /-- Knows what reason the State gives for the execution. -/
  awareOfStatedReason : Bool
  /-- Has a rational understanding of that reason, not defeated by delusion. A
  finding of fact. -/
  rationalUnderstanding : Bool
  /-- (e): was found competent on an earlier motion under this article. -/
  previouslyFoundCompetent : Bool := false
  /-- (e): a "prima facie showing of a substantial change in circumstances". -/
  substantialChange : Bool := false
  /-- (f): the trial court determined there was "a substantial showing of
  incompetency". -/
  substantialShowing : Bool := false
  deriving DecidableEq, Repr

/-! ## 5. Art. 46.05: the standard -/

/-- What "understand … the reason" asks. -/
inductive Understanding where
  /-- Awareness of the reason the State states. -/
  | awareness
  /-- A rational understanding of it. *Panetti v. Quarterman* (2007): awareness
  of the State's rationale "is not the same as a rational understanding of it",
  and a prisoner who can state the reason is not thereby foreclosed from showing
  incompetency. -/
  | rational
  deriving DecidableEq, Repr

/-- (h)(2): does the person understand "the reason he or she is being executed"? -/
def h2 (p : Prisoner) : Understanding → Bool
  | .awareness => p.awareOfStatedReason
  | .rational => p.awareOfStatedReason && p.rationalUnderstanding

/-- (h)(1): does the person understand "that he or she is to be executed and that
the execution is imminent"? -/
def h1 (p : Prisoner) : Bool := p.understandsToBeExecuted && p.understandsImminent

/-- (h): "does not understand: (1) … and (2) …", read as failing **either**. -/
def incompetentUnder (p : Prisoner) (u : Understanding) : Bool := !h1 p || !h2 p u

/-- The other way to read "does not understand (1) and (2)": understanding
**neither**. -/
def incompetentIfNeither (p : Prisoner) (u : Understanding) : Bool := !h1 p && !h2 p u

/-- Incompetent to be executed: failing either limb, with (h)(2) read to ask for
rational understanding, as the Eighth Amendment does under *Panetti*. -/
def h (p : Prisoner) : Bool := incompetentUnder p .rational

/-- (a): "A person who is incompetent to be executed may not be executed." -/
def mayBeExecuted (p : Prisoner) : Bool := !h p

/-- (f): a substantial showing requires at least two mental health experts; the
number the court must order. -/
def expertsRequired (p : Prisoner) : Nat := if p.substantialShowing then 2 else 0

/-- (e): after an earlier finding of competency there is no hearing without a
prima facie showing of a substantial change. -/
def mayHaveHearing (p : Prisoner) : Bool := !p.previouslyFoundCompetent || p.substantialChange

/-! ## 6. Art. 46.05: review by the Court of Criminal Appeals -/

/-- What the trial court did. -/
inductive Order where
  /-- Denied an art. 46.05 motion for want of a substantial showing. (g) -/
  | noSubstantialShowing
  /-- Found, after experts, that the defendant is not incompetent. (k) -/
  | foundNotIncompetent
  /-- Found by a preponderance that the defendant is incompetent. (k) -/
  | foundIncompetent
  /-- Ruled on some other motion, not one under art. 46.05. -/
  | otherMotion
  deriving DecidableEq, Repr

/-- (l-1): the motion was "filed on or after the 20th day before the defendant's
scheduled execution date". -/
def l1 (motionFiled executionDate : Day) : Bool := executionDate.n ≤ motionFiled.n + 20

/-- (l): may the Court of Criminal Appeals review the order, under the words for
the day the motion was filed? `partyMoved`: a party asked that the record be
sent. Before 1 September 2007 the record went up only on a finding of
incompetency. (l-1) speaks of a "finding of the defendant's competency"; it is
read here to cover a denial under (g) and a finding of incompetency too (see
`lIncompetencyReviewable` and `CaseLaw.lateDenialReview`). -/
def l (motionFiled executionDate : Day) (partyMoved : Bool) (o : Order) : Bool :=
  if motionFiled < date 1999 9 1 then false
  else if motionFiled < date 2007 9 1 then o == .foundIncompetent
  else o != .otherMotion && partyMoved && !l1 motionFiled executionDate

/-- The narrower reading of (l-1): "finding of the defendant's competency" means a
finding that he is competent (or a denial), so a finding of incompetency on a
late motion may still be reviewed. -/
def lIncompetencyReviewable (motionFiled executionDate : Day) (partyMoved : Bool)
    (o : Order) : Bool :=
  l motionFiled executionDate partyMoved o
    || (date 2007 9 1 ≤ motionFiled && o == .foundIncompetent && partyMoved)

/-! ## 7. What follows from the words -/

/-- Contradicting the State's science satisfies (a) but not (b)(1)(A): evidence
that was to be had at trial gets no relief, however flatly it contradicts. -/
theorem contradiction_alone_is_not_enough :
    let p : Application :=
      { filed := date 2016 1 1, contradictsStateScience := true,
        trial := date 2000 1 1, admissibleOnFilingDate := true,
        findsWouldNotHaveBeenConvicted := true }
    a p = true ∧ relief p = false := by decide

/-- Every element of (b) is needed. -/
theorem relief_needs_the_finding (p : Application) (r : Reading)
    (h : p.findsWouldNotHaveBeenConvicted = false) : reliefUnder p r = false := by
  unfold reliefUnder
  split <;> simp [reliefIn, b2, h]

/-- No art. 11.073 relief on an application filed before 1 September 2013. -/
theorem no_article_before_2013 (p : Application) (h : p.filed < date 2013 9 1) :
    relief p = false := by
  have h' : p.filed.n < (date 2013 9 1).n := h
  have h13 : ¬ date 2013 9 1 ≤ p.filed := by
    show ¬ (date 2013 9 1).n ≤ p.filed.n
    omega
  have h15 : ¬ date 2015 9 1 ≤ p.filed := by
    show ¬ (date 2015 9 1).n ≤ p.filed.n
    have : (date 2013 9 1).n < (date 2015 9 1).n := by decide
    omega
  simp [relief, reliefUnder, versionOn, h13, h15]

/-- **The 2015 words end the dispute about an expert's own change of opinion.**
Under them both readings give the same answer. -/
theorem readings_agree_since_2015 (c : Change) :
    counts .v2015 .individual c = counts .v2015 .fieldOnly c := by cases c <;> rfl

/-- **(d)(2) gives a second date.** For a subsequent application (d)(2) asks what
changed since the earlier application was filed. A change after trial but before
that filing is new against the trial and not new against the filing. -/
theorem two_dates_two_answers :
    let p : Application :=
      { filed := date 2013 9 3, contradictsStateScience := true,
        changes := [(.expertsOwnKnowledge, date 2007 5 13)], trial := date 1999 2 22,
        admissibleOnFilingDate := true, findsWouldNotHaveBeenConvicted := true,
        previousFiled := some (date 2007 6 4) }
    changedSince .v2013 .individual p p.trial = true ∧
    changedSince .v2013 .individual p (date 2007 6 4) = false := by decide

/-- (b)(1)(A) and (c) ask about different days. Evidence that could not be had
at the 2000 trial, but could with diligence from 2005, meets (b)(1)(A) and yet
could have been presented in an application filed in 2014, so no relief. -/
example :
    let p : Application :=
      { filed := date 2016 1 1, contradictsStateScience := true,
        otherwiseNotAscertainable := true, otherwiseAscertainableFrom := some (date 2005 1 1),
        trial := date 2000 1 1, admissibleOnFilingDate := true,
        findsWouldNotHaveBeenConvicted := true, previousFiled := some (date 2014 1 1) }
    b1A .v2015 .individual p = true ∧ c .v2015 .individual p (date 2014 1 1) = false ∧
      relief p = false := by decide

/-- The § 4(a) bar waits for final disposition of the initial application. -/
example :
    let p : Application :=
      { filed := date 2016 1 1, contradictsStateScience := true,
        changes := [(.method, date 2010 1 1)], trial := date 2000 1 1,
        admissibleOnFilingDate := true, findsWouldNotHaveBeenConvicted := true,
        previousFiled := some (date 2015 1 1) }
    relief p = false ∧ relief { p with initialStillPending := true } = true := by decide

/-- **"Does not understand (1) … and (2)"** read two ways: one who knows that the
execution is coming but not why is incompetent if either failure suffices, and
competent if both are needed. -/
theorem either_or_neither :
    let p : Prisoner :=
      { motionFiled := date 2010 1 1, executionDate := date 2010 6 1,
        understandsToBeExecuted := true, awareOfStatedReason := false, rationalUnderstanding := false }
    incompetentUnder p .awareness = true ∧ incompetentIfNeither p .awareness = false := by decide

/-- Awareness and rational understanding part for one who can state the reason
but cannot rationally understand it. -/
theorem awareness_is_not_rational_understanding :
    let p : Prisoner :=
      { motionFiled := date 2003 12 10, executionDate := date 2004 2 5,
        understandsToBeExecuted := true, awareOfStatedReason := true, rationalUnderstanding := false }
    incompetentUnder p .awareness = false ∧ incompetentUnder p .rational = true := by decide

/-- **The same denial, reviewable or not by the day the motion was filed.** -/
theorem review_of_denial_dated :
    l (date 2007 8 31) (date 2008 6 1) true .noSubstantialShowing = false ∧
    l (date 2007 9 1) (date 2008 6 1) true .noSubstantialShowing = true := by decide

/-- **(l-1) and a finding of incompetency.** On a late motion the two readings
part. -/
theorem late_incompetency_finding :
    l (date 2014 11 14) (date 2014 12 3) true .foundIncompetent = false ∧
    lIncompetencyReviewable (date 2014 11 14) (date 2014 12 3) true .foundIncompetent = true := by
  decide

/-- (l-1) counts the twentieth day itself. -/
example : l1 (date 2014 11 13) (date 2014 12 3) = true ∧
    l1 (date 2014 11 12) (date 2014 12 3) = false := by decide

def cites : List (Code × String) := [(.CR, "11.073"), (.CR, "11.07"), (.CR, "46.05")]

#guard citesExist cites

/-- `reliefUnder` picks the words of art. 11.073 by the filing date, and `l`
those of art. 46.05 by the motion's. The standard of art. 46.05(h) is unchanged
by the one amendment (2007). Art. 11.07 § 4(a)(1) and (b) are read as they stand. -/
def versioned : List (Code × String) := cites

/-! ### Questions for case law -/

namespace CaseLaw

/-- "Scientific knowledge" in the 2013 words of (d). -/
def expertsOwnChange : OpenQuestion where
  sections := [(.CR, "11.073")]
  question := "For an application under the 2013 words of art. 11.073(d), is one testifying \
    expert's changed opinion a change in \"scientific knowledge\"?"
  assumed := "Yes (`Reading.individual`, the answer of Ex parte Robbins, 2014, by five judges \
    to four); since 2015 the words say so."

/-- HB 3724 says when it takes effect and nothing about pending applications.
When rehearing of *Ex parte Robbins* was denied in 2016, Richardson, J. (joined by
Johnson, J.) would have applied the new words to the application then pending,
and Newell, J., agreed that the court could, though he did not think it needed
to. -/
def pendingIn2015 : OpenQuestion where
  sections := [(.CR, "11.073")]
  question := "Do the 2015 words of art. 11.073(d) govern an application filed before 1 \
    September 2015 and still pending on that day?"
  assumed := "No: the version is that of the filing date (`versionOn`)."

/-- (b)(1)(A) measures from trial; (d)(2) from the earlier filing
(`two_dates_two_answers`). In *Ex parte Robbins* the majority measured from trial
(as did Keller, P.J., in dissent); Keasler, J., in dissent would have required a
change after the earlier filing for relief too (`reliefFromEarlierFiling`). -/
def measuredFrom : OpenQuestion where
  sections := [(.CR, "11.073")]
  question := "In a subsequent application, is the change that shows the evidence was not \
    ascertainable at trial measured from the trial, as (b)(1)(A) speaks, or from the day the \
    earlier application was filed, as (d)(2) speaks?"
  assumed := "For (b)(1)(A), from the trial; (d)(2)'s date is used for (c)."

/-- "Does not understand (1) … and (2)" (`either_or_neither`). -/
def eitherLimb : OpenQuestion where
  sections := [(.CR, "46.05")]
  question := "Under art. 46.05(h), is a defendant incompetent who fails to understand either \
    of (1) and (2), or only one who understands neither?"
  assumed := "Either (`incompetentUnder`)."

/-- The text says "understand"; it does not say "rationally". -/
def rationalUnderstandingRequired : OpenQuestion where
  sections := [(.CR, "46.05")]
  question := "Does \"understand\" in art. 46.05(h)(2) ask for a rational understanding of the \
    reason, or only awareness of the reason the State gives?"
  assumed := "Rational understanding (`h`), following Panetti v. Quarterman, which holds that \
    awareness of the State's stated reason does not end the Eighth Amendment inquiry."

/-- (l-1) bars review of a "finding of the defendant's competency". In an order
not for publication (*Panetti v. State*, No. AP-77,049, Nov. 25, 2014) the Court
of Criminal Appeals said it "is deprived of jurisdiction to review the trial
court’s ruling" if the art. 46.05 motion is filed within the twenty days; no
art. 46.05 motion was before it. -/
def lateDenialReview : OpenQuestion where
  sections := [(.CR, "46.05")]
  question := "Does art. 46.05(l-1) bar review only of a finding under (k) that the defendant is \
    competent, or also of a denial under (g) for want of a substantial showing, and of a finding \
    that he is incompetent?"
  assumed := "All three (`l`); `lIncompetencyReviewable` leaves a finding of incompetency \
    reviewable."

def expertsOwnChange_ruling : Ruling expertsOwnChange where
  citation := "Ex parte Robbins, 478 S.W.3d 678, 690-92 (Tex. Crim. App. 2014), reh'g dism'd as \
    improvidently granted, 560 S.W.3d 130 (Tex. Crim. App. 2016)"
  opinion := 9812321
  court := .highest
  words := "Moore’s opinion labeling cause of death as “undetermined” was not available at the time of \
    trial because her scientific knowledge has changed since the applicable trial date."
  holding := "Yes. A change in one testifying expert's own scientific knowledge is a change in \
    \"scientific knowledge\" under the 2013 words of art. 11.073(d). Five judges to four."
  changed := false
  currency := "H.B. 3724 (2015) added \"a testifying expert's scientific knowledge\" to art. 11.073(d), \
    writing the answer into the text; art. 11.073 has not been amended since."
theorem pendingIn2015_settled : Settled pendingIn2015 := sorry
theorem measuredFrom_settled : Settled measuredFrom := sorry
theorem eitherLimb_settled : Settled eitherLimb := sorry
def rationalUnderstandingRequired_ruling : Ruling rationalUnderstandingRequired where
  citation := "Battaglia v. State, 537 S.W.3d 57 (Tex. Crim. App. 2017)"
  opinion := 5288473
  court := .highest
  words := "we hold that a prisoner is competent to be executed under Article 46.05 if he knows he is to \
    be executed by the State, he knows the reason he is to be executed, he knows that the \
    execution is imminent, and, despite any delusional beliefs or other mental illness he may \
    have, and despite the fact that he may deny having committed the’ capital offense, he \
    comprehends that there is a “causal link” between his capital offense and his imminent \
    execution, beyond merely identifying the State’s articulated rationale for the execution."
  holding := "A rational understanding: the prisoner must comprehend the causal link between the offense \
    and the execution, beyond being able to identify the State's stated reason."
  changed := false
  currency := "Art. 46.05 was last amended in 2007 (H.B. 1545), before the opinion."
theorem lateDenialReview_settled : Settled lateDenialReview := sorry

end CaseLaw

end TxLaw.Rules.CR.NewScienceAndCompetency
