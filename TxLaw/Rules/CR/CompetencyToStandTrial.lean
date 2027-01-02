import TxLaw.Rules.Core

/-!
# Code of Criminal Procedure ch. 46B: competency to stand trial

Arts. 46B.002–46B.005 and their neighbours, from the official text as downloaded
(current through the 89th Legislature, 2nd Called Session, 2025). The transition
clauses are read from the enrolled bills: SB 679 (2005) and HB 2725 (2011).

**Modelled.** Which charges the chapter reaches (46B.002); the test of
incompetency, the presumption and the preponderance standard (46B.003), with the
reversed presumption of art. 46B.0755(d); who may suggest the issue, the court's
duty to suggest it, the informal inquiry, the stay and dismissal (46B.004); the
examination, when a trial is required, and an issue raised after trial begins
(46B.005); counsel (46B.006), the bar on the defendant's statements (46B.007),
the Rules of Evidence (46B.008), appeals (46B.011) and noncompliance (46B.012);
appointment of experts (46B.021(a)–(c), (f)) and the factors of 46B.024; the
competency trial (46B.051–46B.055); agreement or a hearing after a report of
restoration, and the jury at that hearing (46B.0755(c)–(d)).

**Transition.** HB 2725 added art. 46B.004(c-1), which "applies only to a motion
suggesting a defendant's incompetency to stand trial made on or after" 1
September 2011. For a suggestion not made by motion the block follows the Act's
general clause, which turns on when a proceeding under the chapter "is conducted"
(`c1InForce`, a choice). SB 679 added art. 46B.004(e), and the words of (d)
that refer to it, only for "an offense committed on or after" 1 September 2005,
an offense being earlier "if any element of the offense was committed before that
date" (`eInForce`). SB 679 also amended art. 46B.011 for those offenses only, and
arts. 46B.005 and 46B.007 generally; the block gives the current words of all
three, not the earlier ones. HB 2725 also added art. 46B.0755 and amended art.
46B.024, under the same general clause; the block gives their current words and
asks for no date.

**Not modelled.** The definitions of art. 46B.001 (mental illness and
intellectual disability are findings here); facility designation (46B.0021); time
credits (46B.009, in `CR.JudgmentCreditAndCumulation`); the limits on
restoration and dismissal of misdemeanors (46B.0095, 46B.010); video appearance
(46B.013); the rest of Subchapter B (information and local experts under
46B.021(d)–(e), qualifications, custody, reports, deadlines and pay); Subchapters
D–G, including the hearing on a defendant's return under art. 46B.084, where the
text names no presumption; former art. 46.02; what due process asks apart from
the chapter, such as a competency determination made after the fact. Whether a
defendant can consult or understand, whether there is "some evidence" and which
side the weight of the evidence favours are findings. This is a reading aid, not
legal advice.
-/

namespace TxLaw.Rules.CR.CompetencyToStandTrial

/-! ## 1. Art. 46B.002: applicability -/

/-- The charge, as art. 46B.002 sorts it. -/
inductive Charge where
  | felony
  | misdemeanor (punishableByConfinement : Bool)
  deriving DecidableEq, Repr

/-- art. 46B.002: "a defendant charged with a felony or with a misdemeanor
punishable by confinement". -/
def art002 : Charge → Bool
  | .felony => true
  | .misdemeanor confinement => confinement

#guard art002 .felony && art002 (.misdemeanor true) && !art002 (.misdemeanor false)

/-! ## 2. Art. 46B.003: the test, the presumption and the standard of proof -/

/-- What art. 46B.003(a) asks of the person. Each is a finding. -/
structure Abilities where
  /-- "sufficient present ability to consult with the person's lawyer with a
  reasonable degree of rational understanding" -/
  canConsult : Bool
  /-- "a rational ... understanding of the proceedings against the person" -/
  rationalUnderstanding : Bool
  /-- "a ... factual understanding of the proceedings against the person" -/
  factualUnderstanding : Bool
  deriving DecidableEq, Repr

/-- (a)(1): has the ability to consult. -/
def a003_1 (x : Abilities) : Bool := x.canConsult

/-- (a)(2): "a rational as well as factual understanding", so both. -/
def a003_2 (x : Abilities) : Bool := x.rationalUnderstanding && x.factualUnderstanding

/-- (a): "A person is incompetent to stand trial if the person does not have:
(1) ... ; or (2) ...". **A choice:** lacking either is enough
(`CaseLaw.eitherAbility`). -/
def incompetent (x : Abilities) : Bool := !a003_1 x || !a003_2 x

/-- The other way to read "does not have: (1) ... ; or (2)": having neither. -/
def incompetentIfNeither (x : Abilities) : Bool := !a003_1 x && !a003_2 x

#guard !incompetent ⟨true, true, true⟩
#guard incompetent ⟨false, true, true⟩ && incompetent ⟨true, false, true⟩ &&
  incompetent ⟨true, true, false⟩
#guard a003_1 ⟨true, false, false⟩ && !a003_2 ⟨true, true, false⟩

/-- Which side the greater weight of the evidence favours: a finding. -/
inductive Weight where
  | incompetency
  | evenlyBalanced
  | competency
  deriving DecidableEq, Repr

/-- The two proceedings for which the chapter states a presumption. -/
inductive Proceeding where
  /-- The determination of art. 46B.003(b). -/
  | incompetencyTrial
  /-- The hearing of art. 46B.0755(d), on whether a defendant found incompetent
  has been restored before being transported. -/
  | restorationHearing
  deriving DecidableEq, Repr

/-- (b): "A defendant is presumed competent to stand trial". Art. 46B.0755(d):
"For purposes of the hearing, incompetency is presumed". -/
def presumedCompetent : Proceeding → Bool
  | .incompetencyTrial => true
  | .restorationHearing => false

/-- (b) and art. 46B.0755(d): the presumption stands unless the other thing is
"proved ... by a preponderance of the evidence". Is the defendant found
competent? -/
def b003_foundCompetent : Proceeding → Weight → Bool
  | .incompetencyTrial, w => w != .incompetency
  | .restorationHearing, w => w == .competency

#guard presumedCompetent .incompetencyTrial && !presumedCompetent .restorationHearing
#guard b003_foundCompetent .incompetencyTrial .evenlyBalanced &&
  !b003_foundCompetent .incompetencyTrial .incompetency
#guard b003_foundCompetent .restorationHearing .competency &&
  !b003_foundCompetent .restorationHearing .evenlyBalanced

inductive Side where
  | state
  | defense
  deriving DecidableEq, Repr

/-- Who has to prove it. (b) names no one; *Morris v. State* puts it on the
defendant (`CaseLaw.defendantsBurden_ruling`). For art. 46B.0755(d) the text
names no one either, and nothing here supplies a side. -/
def b003_burden : Proceeding → Option Side
  | .incompetencyTrial => some .defense
  | .restorationHearing => none

#guard b003_burden .incompetencyTrial == some .defense &&
  b003_burden .restorationHearing == none

/-! ## 3. Art. 46B.004(a)–(c-1): raising the issue and the informal inquiry -/

/-- Who tells the court that the defendant may be incompetent. -/
inductive Source where
  | defense
  | state
  | court
  /-- Anyone else: family, jail staff, a treating professional. -/
  | other
  deriving DecidableEq, Repr

structure Representation where
  source : Source
  /-- A party's "motion". A court that suggests does so "on its own motion". -/
  byMotion : Bool := false
  /-- (c-1): "from any credible source". A finding. -/
  credibleSource : Bool := false
  /-- (a): "may be supported by affidavits". -/
  affidavits : Bool := false
  /-- The day it was made. -/
  made : Day
  /-- The day a proceeding under ch. 46B on it "is conducted"; the day it was made
  unless said otherwise. -/
  conducted : Day := made
  deriving Repr

/-- (a): "Either party may suggest by motion, or the trial court may suggest on
its own motion". -/
def a004 (r : Representation) : Bool :=
  match r.source with
  | .defense | .state => r.byMotion
  | .court => true
  | .other => false

/-- HB 2725, SECTION 21: (c-1) "applies only to a motion suggesting a defendant's
incompetency to stand trial made on or after" 1 September 2011 (b); otherwise the
Act "applies only to a defendant with respect to whom any proceeding under Chapter
46B ... is conducted on or after" that day (a). A motion is what (a) of the
article calls one, a party's or the court's own (`a004`), and is dated by when it
was made. **A choice:** any other representation is not a "motion", so the general
clause dates it, by when the proceeding is conducted (`CaseLaw.c1NonMotion`). -/
def c1InForce (r : Representation) : Bool :=
  date 2011 9 1 ≤ (if a004 r then r.made else r.conducted)

/-- (c-1): a suggestion "may consist solely of a representation from any credible
source that the defendant may be incompetent". -/
def c1Suggestion (r : Representation) : Bool := c1InForce r && r.credibleSource

/-- A "suggestion" under (a) or (c-1). -/
def isSuggestion (r : Representation) : Bool := a004 r || c1Suggestion r

#guard a004 { source := .state, byMotion := true, made := date 2020 1 6 }
#guard a004 { source := .court, made := date 2020 1 6 }
#guard !a004 { source := .other, byMotion := true, made := date 2020 1 6 }
#guard isSuggestion { source := .other, credibleSource := true, made := date 2011 9 1 }
#guard !isSuggestion { source := .other, credibleSource := true, made := date 2011 8 31 }
#guard !isSuggestion { source := .other, made := date 2020 1 6 }
#guard c1InForce { source := .defense, byMotion := true, made := date 2011 9 1 }
-- A motion is dated by when it was made, however late it is taken up.
#guard !c1InForce
  { source := .defense, byMotion := true, made := date 2011 8 31, conducted := date 2011 9 15 }
#guard !c1InForce { source := .court, made := date 2011 8 31, conducted := date 2011 9 15 }
-- A report that is no motion is dated by the proceeding.
#guard isSuggestion
  { source := .other, credibleSource := true, made := date 2011 8 30, conducted := date 2011 9 15 }
#guard c1Suggestion { source := .defense, credibleSource := true, made := date 2020 1 6 }

/-- The factors of art. 46B.024, to which (c-1) refers. -/
inductive Factor where
  /-- (1)(A): to rationally understand the charges and potential consequences. -/
  | understandCharges
  /-- (1)(B): to disclose to counsel pertinent facts, events and states of mind. -/
  | discloseToCounsel
  /-- (1)(C): to engage in a reasoned choice of legal strategies and options. -/
  | chooseStrategy
  /-- (1)(D): to understand the adversarial nature of criminal proceedings. -/
  | adversarialNature
  /-- (1)(E): to exhibit appropriate courtroom behavior. -/
  | courtroomBehavior
  /-- (1)(F): to testify. -/
  | testify
  /-- (2)(A) -/
  | mentalIllness
  /-- (2)(B) -/
  | intellectualDisability
  /-- (3): lasted or expected to last continuously for at least one year. -/
  | duration
  /-- (4): degree of impairment and its impact on engaging with counsel. -/
  | degreeOfImpairment
  /-- (5)(A): whether medication is necessary to maintain competency. -/
  | medicationNecessary
  /-- (5)(B): the medication's effect on appearance, demeanor or participation. -/
  | medicationEffect
  deriving DecidableEq, Repr

/-- What an observation can be made about. (c-1): "Evidence suggesting the need
for an informal inquiry may be based on observations made in relation to one or
more of the factors described by Article 46B.024 or on any other indication that
the defendant is incompetent within the meaning of Article 46B.003." -/
inductive Indication where
  | factor (f : Factor)
  | otherIndication
  deriving DecidableEq, Repr

/-- Evidence that "comes to the attention of the court". -/
structure Noticed where
  /-- What it is based on. (c-1) says what such evidence "may be based on", not
  that an observation on a factor is by itself such evidence. -/
  basedOn : List Indication := []
  /-- (b): it is "evidence suggesting the defendant may be incompetent to stand
  trial". A finding. -/
  suggestsIncompetency : Bool
  deriving Repr

/-- (b): "If evidence suggesting the defendant may be incompetent to stand trial
comes to the attention of the court, the court on its own motion shall suggest
that the defendant may be incompetent to stand trial." Must the court suggest? -/
def b004_courtMustSuggest (e : Noticed) : Bool := e.suggestsIncompetency

#guard b004_courtMustSuggest { basedOn := [.factor .testify], suggestsIncompetency := true }
#guard b004_courtMustSuggest { basedOn := [.otherIndication], suggestsIncompetency := true }
#guard !b004_courtMustSuggest { basedOn := [.factor .mentalIllness], suggestsIncompetency := false }
#guard !b004_courtMustSuggest
  { basedOn := [.factor .medicationNecessary], suggestsIncompetency := false }

/-- (c): "On suggestion ..., the court shall determine by informal inquiry". (c-1):
"A further evidentiary showing is not required to initiate the inquiry, and the
court is not required to have a bona fide doubt". Must the court inquire?
`formerShowingMet` is read only where (c-1) does not reach (`c1InForce`), as for a
motion made before 1 September 2011, which "is covered by the law in effect when
the motion was made": whether whatever that law asked beyond the suggestion was
shown, which the text does not say. For a case in which the charges have not been
dismissed under art. 46B.004(e), which ends the proceedings under the chapter. -/
def c004_inquiryRequired (r : Representation) (formerShowingMet : Bool) : Bool :=
  isSuggestion r && (c1InForce r || formerShowingMet)

#guard c004_inquiryRequired { source := .other, credibleSource := true, made := date 2025 3 3 } false
#guard c004_inquiryRequired { source := .defense, byMotion := true, made := date 2011 9 1 } false
#guard !c004_inquiryRequired { source := .defense, byMotion := true, made := date 2011 8 31 } false
#guard c004_inquiryRequired { source := .defense, byMotion := true, made := date 2011 8 31 } true
#guard c004_inquiryRequired
  { source := .other, credibleSource := true, made := date 2011 8 30, conducted := date 2011 9 15 }
  false

/-! ## 4. Arts. 46B.004(d)–(e), 46B.005 and 46B.021: after the inquiry -/

/-- Where the case stands. -/
inductive Moment where
  | beforeTrial
  /-- The trial on the merits has begun and no verdict is in. -/
  | duringTrial
  | afterGuiltyVerdict
  | afterNotGuiltyVerdict
  /-- The sentence has been pronounced. -/
  | afterSentence
  deriving DecidableEq, Repr

def Moment.trialBegun : Moment → Bool
  | .beforeTrial => false
  | _ => true

/-- (d): "If the court determines there is evidence to support a finding of
incompetency, the court, except as provided by Subsection (e) and Article
46B.005(d), shall stay all other proceedings in the case." `someEvidence` is the
result of the informal inquiry: (c) asks for "some evidence from any source that
would support a finding that the defendant may be incompetent". **A choice:** it
is the same test as (d)'s (`CaseLaw.sameThreshold`). **A choice:** an issue first
raised after the trial on the merits begins calls for no stay, since art.
46B.005(d) lets the determination wait (`CaseLaw.midTrialStay`). `dismissed`: the
charges were dismissed under (e). -/
def d004_stayRequired (someEvidence : Bool) (raised : Moment) (dismissed : Bool) : Bool :=
  someEvidence && !dismissed && !raised.trialBegun

#guard d004_stayRequired true .beforeTrial false
#guard !d004_stayRequired false .beforeTrial false && !d004_stayRequired true .duringTrial false &&
  !d004_stayRequired true .beforeTrial true

/-- SB 679: (e) reaches an offense no element of which was committed before 1
September 2005. The argument is the day of the first element. -/
def eInForce (firstElement : Day) : Bool := date 2005 9 1 ≤ firstElement

/-- (e): "At any time during the proceedings under this chapter after the issue
... is first raised, the court on the motion of the attorney representing the
state may dismiss all charges pending against the defendant, regardless of
whether there is any evidence to support a finding". -/
def e004_mayDismiss (firstElement : Day) (issueRaised stateMoves : Bool) : Bool :=
  eInForce firstElement && issueRaised && stateMoves

#guard e004_mayDismiss (date 2005 9 1) true true
#guard !e004_mayDismiss (date 2005 8 31) true true && !e004_mayDismiss (date 2020 1 1) false true &&
  !e004_mayDismiss (date 2020 1 1) true false

inductive AfterDismissal where
  /-- Civil commitment with the charges dismissed. -/
  | subchapterF
  | discharge
  deriving DecidableEq, Repr

/-- (e): after dismissal the court "may not continue the proceedings under this
chapter, except that, if there is evidence to support a finding ... the court may
proceed under Subchapter F. If the court does not elect to proceed under
Subchapter F, the court shall discharge the defendant." -/
def e004_afterDismissal (someEvidence electsF : Bool) : AfterDismissal :=
  if someEvidence && electsF then .subchapterF else .discharge

#guard e004_afterDismissal true true == .subchapterF && e004_afterDismissal true false == .discharge
#guard e004_afterDismissal false true == .discharge

/-- Art. 46B.005(a): on evidence supporting a finding of incompetency the court
"shall order an examination under Subchapter B". `dismissed`: the charges were
dismissed under art. 46B.004(e), after which "the court may not continue the
proceedings under this chapter" (except under Subchapter F). -/
def a005_examinationRequired (someEvidence dismissed : Bool) : Bool := someEvidence && !dismissed

#guard a005_examinationRequired true false && !a005_examinationRequired false false &&
  !a005_examinationRequired true true

inductive Appointment where
  | none
  | may
  | must
  deriving DecidableEq, Repr

/-- Art. 46B.021(a): on a suggestion "the court may appoint one or more
disinterested experts". (b): on a determination that evidence exists "the court
shall appoint one or more experts". `dismissed`: the charges were dismissed under
art. 46B.004(e), so the court "may not continue the proceedings under this
chapter", and neither appointment is open. -/
def b021_appointment (suggested someEvidence dismissed : Bool) : Appointment :=
  if dismissed then .none
  else if someEvidence then .must else if suggested then .may else .none

/-- (c): "An expert involved in the treatment of the defendant may not be
appointed". -/
def c021_mayBeAppointed (involvedInTreatment : Bool) : Bool := !involvedInTreatment

/-- (f): "If a defendant wishes to be examined by an expert of the defendant's own
choice, the court on timely request shall provide the expert with reasonable
opportunity to examine". -/
def f021_mustAllowOwnExpert (wishes timelyRequest : Bool) : Bool := wishes && timelyRequest

#guard b021_appointment true false false == .may && b021_appointment true true false == .must &&
  b021_appointment false false false == .none && b021_appointment true true true == .none
#guard c021_mayBeAppointed false && !c021_mayBeAppointed true
#guard f021_mustAllowOwnExpert true true && !f021_mustAllowOwnExpert true false

/-- What a party's counsel says about a finding of incompetency. -/
inductive Position where
  | agrees
  | opposes
  /-- Neither agrees nor opposes. -/
  | silent
  deriving DecidableEq, Repr

structure Stand where
  /-- "requests a trial on the issue of incompetency" -/
  requestsTrial : Bool := false
  position : Position := .silent
  deriving DecidableEq, Repr

structure Contest where
  defense : Stand := {}
  state : Stand := {}
  /-- (c)(3): the court, "on its own motion", determines "that a trial is necessary
  to determine incompetency". -/
  courtFindsTrialNecessary : Bool := false
  /-- Art. 46B.054: the court agrees the defendant is incompetent. -/
  courtAgreesIncompetent : Bool := false
  deriving DecidableEq, Repr

/-- (c): "A trial under this chapter is not required if: (1) neither party's
counsel requests a trial ... ; (2) neither party's counsel opposes a finding of
incompetency; and (3) the court does not ... determine that a trial is
necessary". All three. -/
def c005_trialNotRequired (x : Contest) : Bool :=
  (!x.defense.requestsTrial && !x.state.requestsTrial) &&
    (x.defense.position != .opposes && x.state.position != .opposes) &&
    !x.courtFindsTrialNecessary

/-- Art. 46B.054: "the court finds that evidence exists ... and the court and the
counsel for each party agree that the defendant is incompetent". -/
def art054_uncontested (someEvidence : Bool) (x : Contest) : Bool :=
  someEvidence && x.courtAgreesIncompetent && x.defense.position == .agrees &&
    x.state.position == .agrees

inductive Route where
  /-- (b): "the court shall hold a trial under Subchapter C before determining". -/
  | trial
  /-- Art. 46B.054: proceed "as if a jury had been impaneled and had found the
  defendant incompetent". -/
  | asIfJuryFoundIncompetent
  /-- No trial is required and art. 46B.054 does not apply. **A choice:** the
  court may then determine the issue itself, under art. 46B.003(b)
  (`CaseLaw.noTrialNoAgreement`). -/
  | courtWithoutTrial
  deriving DecidableEq, Repr

/-- (b): "Except as provided by Subsection (c), the court shall hold a trial". For
a case in which the inquiry found evidence supporting a finding of incompetency,
so that an examination was ordered under (a), and the charges have not been
dismissed under art. 46B.004(e). **A choice:** where (c) does not excuse a trial
(a counsel asked for one, say) and yet the court and both counsel agree that the
defendant is incompetent, art. 46B.054 speaks too; the trial of (b) is computed
(`CaseLaw.trialOrUncontested`). -/
def b005_route (x : Contest) : Route :=
  if !c005_trialNotRequired x then .trial
  else if art054_uncontested true x then .asIfJuryFoundIncompetent
  else .courtWithoutTrial

#guard c005_trialNotRequired {} && !c005_trialNotRequired { state := { requestsTrial := true } }
#guard !c005_trialNotRequired { defense := { position := .opposes } } &&
  !c005_trialNotRequired { courtFindsTrialNecessary := true }
#guard b005_route
  { defense := { position := .agrees }, state := { position := .agrees },
    courtAgreesIncompetent := true } == .asIfJuryFoundIncompetent
#guard b005_route { state := { position := .opposes } } == .trial
#guard b005_route {} == .courtWithoutTrial
#guard b005_route
  { defense := { requestsTrial := true, position := .agrees }, state := { position := .agrees },
    courtAgreesIncompetent := true } == .trial

/-- (d), for an issue "raised after the trial on the merits begins": "the court
may determine the issue at any time before the sentence is pronounced ... If a
verdict of not guilty is returned, the court may not determine the issue". -/
def d005_mayDetermine (now : Moment) : Bool :=
  now != .afterSentence && now != .afterNotGuiltyVerdict

/-- (d): "If the determination is delayed until after the return of a verdict, the
court shall make the determination as soon as reasonably possible after the
return." -/
def d005_dueAsSoonAsReasonablyPossible (now : Moment) : Bool := now == .afterGuiltyVerdict

#guard d005_mayDetermine .duringTrial && d005_mayDetermine .afterGuiltyVerdict
#guard !d005_mayDetermine .afterNotGuiltyVerdict && !d005_mayDetermine .afterSentence
#guard d005_dueAsSoonAsReasonablyPossible .afterGuiltyVerdict &&
  !d005_dueAsSoonAsReasonablyPossible .duringTrial

/-! ## 5. Arts. 46B.006–46B.012: rules for the whole proceeding -/

/-- Art. 46B.006(a): counsel "before any court-ordered competency evaluation and
during any proceeding at which it is suggested that the defendant may be
incompetent". -/
def a006_entitledToCounsel (beforeCourtOrderedEvaluation atProceedingWithSuggestion : Bool) : Bool :=
  beforeCourtOrderedEvaluation || atProceedingWithSuggestion

/-- (b): "If the defendant is indigent and the court has not appointed counsel ...,
the court shall appoint counsel as necessary to comply with Subsection (a)."
`otherCounsel`: already represented without an appointment, so none is
necessary. -/
def b006_mustAppoint (entitled indigent appointed otherCounsel : Bool) : Bool :=
  entitled && indigent && !appointed && !otherCounsel

#guard a006_entitledToCounsel true false && a006_entitledToCounsel false true &&
  !a006_entitledToCounsel false false
#guard b006_mustAppoint true true false false && !b006_mustAppoint true false false false &&
  !b006_mustAppoint true true true false && !b006_mustAppoint true true false true

/-- When the defendant made the statement behind the evidence. -/
inductive Occasion where
  | competencyExamination
  | incompetencyTrial
  | elsewhere
  deriving DecidableEq, Repr

/-- The three things art. 46B.007 names. -/
inductive Evidence where
  | statement
  | expertTestimonyOnStatement
  | obtainedAsResult
  deriving DecidableEq, Repr

/-- Where it is offered. -/
inductive Forum where
  | trialOnIncompetency
  | otherCriminalProceeding
  | notCriminal
  deriving DecidableEq, Repr

structure Offer where
  evidence : Evidence
  statementMade : Occasion
  forum : Forum
  againstDefendant : Bool := true
  /-- (2): at this proceeding "the defendant first introduces into evidence a
  statement, testimony, or evidence described by this article". -/
  defendantIntroducedFirst : Bool := false
  deriving DecidableEq, Repr

/-- Art. 46B.007: a statement made "during an examination or trial on the
defendant's incompetency", expert testimony based on it and evidence obtained
from it "may not be admitted in evidence against the defendant in any criminal
proceeding, other than at: (1) a trial on the defendant's incompetency; or (2) any
proceeding at which the defendant first introduces" such a thing. All three kinds
of evidence are treated alike. Does the article bar it? -/
def art007_barred (o : Offer) : Bool :=
  o.statementMade != .elsewhere && o.againstDefendant && o.forum == .otherCriminalProceeding &&
    !o.defendantIntroducedFirst

#guard art007_barred ⟨.statement, .competencyExamination, .otherCriminalProceeding, true, false⟩
#guard art007_barred ⟨.obtainedAsResult, .incompetencyTrial, .otherCriminalProceeding, true, false⟩
#guard !art007_barred ⟨.statement, .competencyExamination, .trialOnIncompetency, true, false⟩
#guard !art007_barred ⟨.statement, .competencyExamination, .otherCriminalProceeding, true, true⟩
#guard !art007_barred ⟨.statement, .elsewhere, .otherCriminalProceeding, true, false⟩
#guard !art007_barred ⟨.statement, .competencyExamination, .notCriminal, true, false⟩

/-- Art. 46B.008: the Texas Rules of Evidence apply to "a trial under Subchapter C
or other proceeding under this chapter whether ... before a jury or before the
court". -/
def art008_rulesOfEvidenceApply (underChapter46B : Bool) : Bool := underChapter46B

/-- Art. 46B.011: "Neither the state nor the defendant is entitled to make an
interlocutory appeal relating to a determination or ruling under Article
46B.005." Is an interlocutory appeal barred, whoever brings it? -/
def art011_appealBarred (_party : Side) (relatesTo005 : Bool) : Bool := relatesTo005

/-- Art. 46B.012: "The failure of a person to comply with this chapter does not
provide a defendant with a right to dismissal of charges." -/
def art012_rightToDismissal (_failedToComply : Bool) : Bool := false

#guard art008_rulesOfEvidenceApply true
#guard art011_appealBarred .state true && art011_appealBarred .defense true &&
  !art011_appealBarred .defense false
#guard !art012_rightToDismissal true

/-! ## 6. Arts. 46B.051–46B.055: the competency trial -/

inductive FactFinder where
  | judge
  | jury
  deriving DecidableEq, Repr

/-- Art. 46B.051(a)–(b): "on the request of either party or the motion of the
court, a jury shall make the determination"; otherwise the court. -/
def a051_factFinder (partyRequests courtMoves : Bool) : FactFinder :=
  if partyRequests || courtMoves then .jury else .judge

/-- (c): the jury must be one "that has not been selected to determine the guilt
or innocence of the defendant". -/
def c051_juryEligible (selectedForGuilt : Bool) : Bool := !selectedForGuilt

/-- Art. 46B.052(b): "The verdict must be concurred in by each juror." -/
def b052_verdictStands (jurors concurring : Nat) : Bool := concurring == jurors

inductive Next where
  | continueTrial
  /-- "with another jury selected for that purpose" -/
  | continueWithAnotherJury
  /-- Art. 46B.055. -/
  | subchapterD
  deriving DecidableEq, Repr

/-- Arts. 46B.053 and 46B.055. -/
def art053_next (foundIncompetent : Bool) (finder : FactFinder) (meritsBeforeJury : Bool) : Next :=
  if foundIncompetent then .subchapterD
  else if finder == .jury && meritsBeforeJury then .continueWithAnotherJury
  else .continueTrial

#guard a051_factFinder true false == .jury && a051_factFinder false true == .jury &&
  a051_factFinder false false == .judge
#guard c051_juryEligible false && !c051_juryEligible true
#guard b052_verdictStands 12 12 && !b052_verdictStands 12 11
#guard art053_next false .jury true == .continueWithAnotherJury &&
  art053_next false .judge true == .continueTrial && art053_next true .jury true == .subchapterD

/-- Art. 46B.0755(c): after a report that the defendant has been restored, the
court "shall find the defendant competent" if "both parties agree" and "the court
concurs"; otherwise (d) requires a hearing. Is a hearing required? -/
def d0755_hearingRequired (defenseAgrees stateAgrees courtConcurs : Bool) : Bool :=
  !(defenseAgrees && stateAgrees && courtConcurs)

#guard !d0755_hearingRequired true true true && d0755_hearingRequired true true false &&
  d0755_hearingRequired false true true

/-- Art. 46B.0755(d): "If a court holds a hearing under this subsection, on the
request of the counsel for either party or the motion of the court, a jury shall
make the competency determination." Otherwise the court, as at a trial under art.
46B.051. -/
def d0755_factFinder (counselRequests courtMoves : Bool) : FactFinder :=
  if counselRequests || courtMoves then .jury else .judge

#guard d0755_factFinder true false == .jury && d0755_factFinder false true == .jury &&
  d0755_factFinder false false == .judge

/-! ## 7. What follows from the words -/

/-- At a competency trial a defendant is found incompetent only when the weight of
the evidence favours it: a tie is competency. -/
theorem competent_unless_proved (w : Weight) :
    b003_foundCompetent .incompetencyTrial w = false ↔ w = .incompetency := by
  cases w <;> decide

/-- **The same evenly balanced evidence, opposite answers** at a competency trial
and at an art. 46B.0755(d) hearing, where "incompetency is presumed". -/
theorem a_tie_follows_the_presumption (p : Proceeding) :
    b003_foundCompetent p .evenlyBalanced = presumedCompetent p := by
  cases p <;> rfl

/-- The two readings of art. 46B.003(a) part for a person with a factual but no
rational understanding who can consult. -/
theorem either_or_neither :
    incompetent ⟨true, false, true⟩ = true ∧ incompetentIfNeither ⟨true, false, true⟩ = false := by
  decide

/-- Where (c-1) reaches (`c1InForce`), a credible source suffices, whoever it is:
no further showing and no bona fide doubt. -/
theorem credible_source_suffices (r : Representation) (former : Bool)
    (hd : c1InForce r = true) (hc : r.credibleSource = true) :
    c004_inquiryRequired r former = true := by
  simp [c004_inquiryRequired, isSuggestion, c1Suggestion, hd, hc]

/-- Affidavits are optional under (a) and change nothing. -/
theorem affidavits_not_required (r : Representation) (x : Bool) :
    isSuggestion { r with affidavits := x } = isSuggestion r := rfl

/-- A dismissal under (e) needs no evidence of incompetency, and without such
evidence it can end only in discharge. -/
theorem dismissal_without_evidence (electsF : Bool) :
    e004_mayDismiss (date 2020 1 1) true true = true ∧
    e004_afterDismissal false electsF = .discharge := by
  cases electsF <;> decide

/-- What the evidence is based on, a factor of art. 46B.024 included, compels
nothing under (b) unless the evidence suggests incompetency. -/
theorem basis_alone_compels_nothing (l : List Indication) :
    b004_courtMustSuggest { basedOn := l, suggestsIncompetency := false } = false := rfl

/-- After a dismissal under (e) no stay, examination or appointment of experts is
left, whatever the evidence. -/
theorem dismissal_ends_these_steps (suggested someEvidence : Bool) (raised : Moment) :
    d004_stayRequired someEvidence raised true = false ∧
    a005_examinationRequired someEvidence true = false ∧
    b021_appointment suggested someEvidence true = .none := by
  simp [d004_stayRequired, a005_examinationRequired, b021_appointment]

/-- The (c) exception is lost as soon as either counsel asks for a trial, either
opposes the finding, or the court thinks a trial necessary. -/
theorem any_one_requires_a_trial (x : Contest)
    (h : x.defense.requestsTrial = true ∨ x.state.requestsTrial = true ∨
      x.defense.position = .opposes ∨ x.state.position = .opposes ∨
      x.courtFindsTrialNecessary = true) : c005_trialNotRequired x = false := by
  rcases h with h | h | h | h | h <;> simp [c005_trialNotRequired, h]

/-- **Arts. 46B.005(b) and 46B.054 can both speak.** A counsel asked for a trial, so
(c) does not excuse one; the court and both counsel agree that the defendant is
incompetent, so art. 46B.054 says to proceed as if a jury had already found it.
The block computes the trial (`CaseLaw.trialOrUncontested`). -/
theorem requested_trial_but_all_agree :
    let x : Contest :=
      { defense := { requestsTrial := true, position := .agrees },
        state := { position := .agrees }, courtAgreesIncompetent := true }
    c005_trialNotRequired x = false ∧ art054_uncontested true x = true := by decide

/-- **Arts. 46B.005(c) and 46B.054 leave a case between them.** Both counsel agree
and no one asks for a trial, but the court does not itself agree: no trial is
required, and the uncontested procedure does not apply. -/
theorem unopposed_but_not_agreed :
    let x : Contest := { defense := { position := .agrees }, state := { position := .agrees } }
    c005_trialNotRequired x = true ∧ art054_uncontested true x = false := by decide

/-- An acquittal ends the question raised during trial. -/
theorem no_determination_after_acquittal :
    d005_mayDetermine .afterNotGuiltyVerdict = false := rfl

def cites : List (Code × String) :=
  [(.CR, "46B.002"), (.CR, "46B.003"), (.CR, "46B.004"), (.CR, "46B.005"), (.CR, "46B.006"),
   (.CR, "46B.007"), (.CR, "46B.008"), (.CR, "46B.011"), (.CR, "46B.012"), (.CR, "46B.021"),
   (.CR, "46B.024"), (.CR, "46B.051"), (.CR, "46B.052"), (.CR, "46B.053"), (.CR, "46B.054"),
   (.CR, "46B.055"), (.CR, "46B.0755")]

#guard citesExist cites

/-! ### Questions for case law -/

namespace CaseLaw

/-- Courts restate (a) as two separate ways of being incompetent (*Reinke v.
State*, Tex. App.—Austin, in a footnote that decides nothing), but no opinion
searched was found to decide between the readings (`either_or_neither`). -/
def eitherAbility : OpenQuestion where
  sections := [(.CR, "46B.003")]
  question := "Under art. 46B.003(a), is a person incompetent who lacks either the ability of \
    (1) or the understanding of (2), or only one who lacks both?"
  assumed := "Either (`incompetent`)."

def defendantsBurden : OpenQuestion where
  sections := [(.CR, "46B.003")]
  question := "Art. 46B.003(b) says the defendant is found competent \"unless proved \
    incompetent\" and names no one. Is the burden of proof the defendant's?"
  assumed := "Yes, at a competency trial (`b003_burden`)."

def defendantsBurden_ruling : Ruling defendantsBurden where
  citation := "Morris v. State, 301 S.W.3d 281, 285 (Tex. Crim. App. 2009)"
  opinion := 1637756
  court := .highest
  words := "That jury's task was to decide if appellant, who is presumed to be competent, \
    proved his incompetency by a preponderance of the evidence."
  holding := "At a competency trial the defendant is presumed competent and has to prove \
    incompetency by a preponderance of the evidence. The claim there was the defendant's own; \
    the passage does not speak to an issue that only the State or the court raised."
  changed := false
  currency := "Art. 46B.003 carries only its 2003 source, so it has not been amended since the \
    opinion."

def sameThreshold : OpenQuestion where
  sections := [(.CR, "46B.004"), (.CR, "46B.005")]
  question := "Art. 46B.004(c) asks for some evidence supporting a finding that the defendant \
    \"may be incompetent\"; art. 46B.004(d) and art. 46B.005(a) speak of evidence supporting \
    \"a finding of incompetency\". Is it one test, so that a yes under (c) stays the case and \
    orders an examination?"
  assumed := "One test (`someEvidence` in `d004_stayRequired` and `a005_examinationRequired`)."

def midTrialStay : OpenQuestion where
  sections := [(.CR, "46B.004"), (.CR, "46B.005")]
  question := "When the issue is first raised after the trial on the merits begins and there is \
    some evidence, must the court stay the trial, or does art. 46B.005(d), which lets the \
    determination wait until sentence, excuse the stay?"
  assumed := "No stay is required (`d004_stayRequired`)."

/-- `unopposed_but_not_agreed`. -/
def noTrialNoAgreement : OpenQuestion where
  sections := [(.CR, "46B.005"), (.CR, "46B.054")]
  question := "Where art. 46B.005(c) requires no trial but the court and both counsel do not all \
    agree that the defendant is incompetent, so that art. 46B.054 does not apply, how is the \
    issue determined?"
  assumed := "By the court without a trial, under art. 46B.003(b) (`Route.courtWithoutTrial`)."

/-- `c1InForce`. -/
def c1NonMotion : OpenQuestion where
  sections := [(.CR, "46B.004")]
  question := "HB 2725 says art. 46B.004(c-1) \"applies only to a motion\" suggesting \
    incompetency made on or after 1 September 2011. Does (c-1) reach a credible source's \
    representation that is not a motion, and if so from what date?"
  assumed := "Yes, under the Act's general clause: where the proceeding on it is conducted on or \
    after 1 September 2011 (`c1InForce`)."

/-- `requested_trial_but_all_agree`. -/
def trialOrUncontested : OpenQuestion where
  sections := [(.CR, "46B.005"), (.CR, "46B.054")]
  question := "A trial is not excused under art. 46B.005(c) (a counsel requested one, say), but \
    the court and the counsel for each party agree that the defendant is incompetent. Must the \
    court hold the trial under art. 46B.005(b), or proceed under art. 46B.054 as if a jury had \
    found the defendant incompetent?"
  assumed := "It holds the trial (`b005_route`)."

theorem c1NonMotion_settled : Settled c1NonMotion := sorry
theorem trialOrUncontested_settled : Settled trialOrUncontested := sorry

def eitherAbility_statute : StatuteAnswer eitherAbility where
  citation := "Tex. Code Crim. Proc. art. 46B.003(a)"
  code := .CR
  sect := "46B.003"
  words := "A person is incompetent to stand trial if the person does not have: (1) sufficient present \
    ability to consult with the person's lawyer with a reasonable degree of rational \
    understanding; or (2) a rational as well as factual understanding of the proceedings \
    against the person."
  holding := "Either is enough. The statute sets out two abilities after 'does not have', each in its \
    own subdivision, and due process requires both before a person may be tried (Dusky v. \
    United States, 362 U.S. 402 (1960)). Requiring that both be lacking would permit an \
    unconstitutional trial, which Gov't Code § 311.021(1) presumes the legislature did not \
    intend."
  changed := false

def sameThreshold_ruling : Ruling sameThreshold where
  citation := "Boyett v. State, 545 S.W.3d 556, 563 (Tex. Crim. App. 2018)"
  opinion := 6108509
  court := .highest
  words := "At the informal inquiry, there must be \"some evidence from any source that would support \
    a finding that the defendant may be incompetent to stand trial.\" Id. art. 46B.004(c). If \
    that requirement is met, then the trial court must order a psychiatric or psychological \
    competency examination"
  holding := "It is one test for the examination and competency trial: some evidence under art. \
    46B.004(c) requires them under art. 46B.005. Boyett does not discuss the stay of art. \
    46B.004(d), which is worded the same as art. 46B.005(a)."
  changed := false
  currency := "Art. 46B.004 was last amended in 2011 and art. 46B.005 in 2005, both before the opinion."

def midTrialStay_statute : StatuteAnswer midTrialStay where
  citation := "Tex. Code Crim. Proc. art. 46B.004(d)"
  code := .CR
  sect := "46B.004"
  words := "the court, except as provided by Subsection (e) and Article 46B.005(d), shall stay all \
    other proceedings in the case."
  holding := "Art. 46B.004(d) does not require a stay when the issue is first raised after the trial on \
    the merits begins: the duty yields to art. 46B.005(d), which lets the court determine the \
    issue at any time before sentence. This is a reading of the statute only and does not \
    decide when due process requires the trial to be suspended."
  changed := false

theorem noTrialNoAgreement_settled : Settled noTrialNoAgreement := sorry

end CaseLaw

end TxLaw.Rules.CR.CompetencyToStandTrial
