import TxLaw.Authority
import TxLaw.Rules.CP.TcpaMotionTimeline

/-!
# Civil Practice and Remedies Code § 27.001: what the TCPA protects

The definitions `TcpaMotionTimeline` takes as findings: "communication"
(§ 27.001(1)), the exercise of association, free speech and petition
(§ 27.001(2)-(4)) and "matter of public concern" (§ 27.001(7)), feeding the
`Showing` that § 27.005(b) asks of the movant. § 27.006(a) says what the court
looks at to decide it.

Whether a statement "regards" a public figure or a matter of interest, or is
"reasonably likely" to encourage review, is a finding (a `Bool`). Not modelled:
§ 27.001(5), (6), (8), (9); the act described by § 27.010(b); the exemptions.
Reading aid, not legal advice.
-/

namespace TxLaw.Rules.CP.TcpaProtectedActivity

open TxLaw.Rules TxLaw.Authority
open TxLaw.Rules.CP

/-- One statement or act the suit may be about. -/
structure Communication where
  /-- § 27.001(1): "the making or submitting of a statement or document in any
  form or medium". -/
  statementOrDocument : Bool := true
  /-- § 27.001(1): a communication that is not one of those. "Communication"
  only "includes" them, and "includes" and "including" "are terms of enlargement
  and not of limitation or exclusive enumeration" (Gov't Code § 311.005(13),
  which § 1.002 of this code applies). -/
  otherCommunication : Bool := false
  /-- § 27.005(b)(1): the exercise is "the party's", the moving party's own: the
  movant made the communication, or is one of those who joined together. -/
  byMovant : Bool := true
  /-- It was made publicly. No clause of § 27.001 asks. -/
  madePublicly : Bool := false
  /-- The speaker meant only to harm. No clause of § 27.001 asks. -/
  meantOnlyToHarm : Bool := false
  /-- § 27.001(7)(A): regards "a public official, public figure, or other person
  who has drawn substantial public attention due to the person's official acts,
  fame, notoriety, or celebrity". -/
  regardsPublicPerson : Bool := false
  /-- § 27.001(7)(B): regards "a matter of political, social, or other interest
  to the community". -/
  regardsCommunityInterest : Bool := false
  /-- § 27.001(7)(C): regards "a subject of concern to the public". -/
  regardsPublicSubject : Bool := false
  /-- § 27.001(4)(A)(i)-(ix): "in or pertaining to" a listed proceeding or
  public meeting. -/
  inListedProceeding : Bool := false
  /-- § 27.001(4)(B): "in connection with an issue under consideration or review
  by a legislative, executive, judicial, or other governmental body or in another
  governmental or official proceeding". -/
  onIssueUnderReview : Bool := false
  /-- § 27.001(4)(C): "reasonably likely to encourage consideration or review of
  an issue by a legislative, executive, judicial, or other governmental body or
  in another governmental or official proceeding". -/
  likelyToEncourageReview : Bool := false
  /-- § 27.001(4)(D): "reasonably likely to enlist public participation in an
  effort to effect consideration of an issue by a legislative, executive,
  judicial, or other governmental body or in another governmental or official
  proceeding". -/
  likelyToEnlistPublic : Bool := false
  /-- § 27.001(4)(E): other communication within the constitutional right to
  petition. -/
  otherPetitionRight : Bool := false
  /-- § 27.001(2): people "join together to collectively express, promote,
  pursue, or defend common interests". -/
  joinedTogether : Bool := false
  /-- § 27.001(2): those interests relate "to a governmental proceeding". -/
  relatesToGovernmentalProceeding : Bool := false
  deriving DecidableEq, Repr

/-- § 27.001(1): "'Communication' includes the making or submitting of a
statement or document". -/
def s001_1 (c : Communication) : Bool := c.statementOrDocument || c.otherCommunication

/-- § 27.001(7): matter of public concern. -/
def s001_7 (c : Communication) : Bool :=
  c.regardsPublicPerson || c.regardsCommunityInterest || c.regardsPublicSubject

/-- § 27.001(2): exercise of the right of association. -/
def s001_2 (c : Communication) : Bool :=
  c.joinedTogether && (c.relatesToGovernmentalProceeding || s001_7 c)

/-- § 27.001(3): "a communication made in connection with a matter of public
concern". -/
def s001_3 (c : Communication) : Bool := s001_1 c && s001_7 c

/-- § 27.001(4)(A)-(E): exercise of the right to petition. -/
def s001_4 (c : Communication) : Bool :=
  s001_1 c && (c.inListedProceeding || c.onIssueUnderReview
    || c.likelyToEncourageReview || c.likelyToEnlistPublic || c.otherPetitionRight)

/-- The movant's showing under § 27.005(b)(1) on one communication: the action
is "based on or is in response to" it (`basedOnIt`), the exercise is "the
party's" (`byMovant`), and it is protected. The nonmovant's prima facie case
and any defense are left for the caller. -/
def showing (c : Communication) (basedOnIt : Bool) : TcpaMotionTimeline.Showing :=
  { freeSpeech := basedOnIt && c.byMovant && s001_3 c
    petition := basedOnIt && c.byMovant && s001_4 c
    association := basedOnIt && c.byMovant && s001_2 c }

/-- **Neither form nor motive is asked.** Changing whether a communication was
public, or was meant only to harm, changes neither prong. -/
theorem form_and_motive_irrelevant (c : Communication) (pub harm : Bool) :
    s001_3 { c with madePublicly := pub, meantOnlyToHarm := harm } = s001_3 c ∧
    s001_4 { c with madePublicly := pub, meantOnlyToHarm := harm } = s001_4 c :=
  ⟨rfl, rfl⟩

/-- **The petition prong does not need a matter of public concern.** -/
theorem petition_without_public_concern :
    ∃ c : Communication, s001_4 c = true ∧ s001_7 c = false :=
  ⟨{ likelyToEncourageReview := true }, by decide⟩

/-- **Protected speech the suit is not about gets no dismissal.** -/
theorem not_based_no_dismissal (c : Communication) :
    TcpaMotionTimeline.dismiss (showing c false) = false := by
  simp [TcpaMotionTimeline.dismiss, TcpaMotionTimeline.s005b, showing]

/-- **Another's exercise gets the movant no dismissal**, though the suit is in
response to it. -/
theorem anothers_exercise_no_dismissal (c : Communication) (based : Bool)
    (h : c.byMovant = false) :
    TcpaMotionTimeline.dismiss (showing c based) = false := by
  simp [TcpaMotionTimeline.dismiss, TcpaMotionTimeline.s005b, showing, h]

/-- **One prong is enough.** A suit based on the movant's petitioning is
dismissed absent a prima facie case, whether or not the speech was of public
concern. -/
theorem petition_alone_reaches_step_two (c : Communication) (h : s001_4 c = true)
    (hm : c.byMovant = true) :
    TcpaMotionTimeline.dismiss (showing c true) = true := by
  simp [TcpaMotionTimeline.dismiss, TcpaMotionTimeline.s003a, TcpaMotionTimeline.s010a,
    TcpaMotionTimeline.s005b, TcpaMotionTimeline.s005c, showing, h, hm]

/-- A communication that is no statement or document is still speech and
petition; what is no communication at all is neither. -/
example :
    s001_3 { statementOrDocument := false, otherCommunication := true,
             regardsCommunityInterest := true } = true ∧
    s001_4 { statementOrDocument := false, otherCommunication := true,
             likelyToEncourageReview := true } = true ∧
    s001_3 { statementOrDocument := false, regardsCommunityInterest := true } = false ∧
    s001_4 { statementOrDocument := false, likelyToEncourageReview := true } = false := by
  decide

/-- A reporter's article the movant had no part in: the suit answering it is
not dismissed, but the movant's own would be. -/
example : TcpaMotionTimeline.dismiss
      (showing { regardsCommunityInterest := true, byMovant := false } true) = false ∧
    TcpaMotionTimeline.dismiss (showing { regardsCommunityInterest := true } true) = true := by
  decide

def cites : List (Code × String) :=
  [(.CP, "27.001"), (.CP, "27.005"), (.CP, "27.006"), (.CP, "27.009"), (.CP, "1.002"),
   (.GV, "311.005")]

#guard citesExist cites

def node27001 : Node :=
  { key := "CP-27.001", kind := .statute
    cite := "Tex. Civ. Prac. & Rem. Code § 27.001"
    supplies := "Defines communication, the exercise of free speech, petition and association, and matter of public concern."
    source := "data/derived/text/CP.jsonl"
    words := "\"Exercise of the right of free speech\" means a communication made in connection with a matter of public concern." }

def node27005 : Node :=
  { key := "CP-27.005", kind := .statute
    cite := "Tex. Civ. Prac. & Rem. Code § 27.005(b)-(d)"
    supplies := "A suit based on protected activity is dismissed unless the claimant establishes a prima facie case by clear and specific evidence, and even then on a defense established as a matter of law."
    source := "data/derived/text/CP.jsonl"
    words := "The court may not dismiss a legal action under this section if the party bringing the legal action establishes by clear and specific evidence a prima facie case for each essential element of the claim in question." }

def node27006 : Node :=
  { key := "CP-27.006", kind := .statute
    cite := "Tex. Civ. Prac. & Rem. Code § 27.006(a)"
    supplies := "In deciding applicability and dismissal the court considers the pleadings, Rule 166a evidence and affidavits."
    source := "data/derived/text/CP.jsonl"
    words := "the court shall consider the pleadings, evidence a court could consider under Rule 166a, Texas Rules of Civil Procedure, and supporting and opposing affidavits" }

def node27009 : Node :=
  { key := "CP-27.009", kind := .statute
    cite := "Tex. Civ. Prac. & Rem. Code § 27.009(a)"
    supplies := "On dismissal the court shall award the movant costs and reasonable attorney's fees and may award sanctions, except on a compulsory counterclaim (§ 27.009(c))."
    source := "data/derived/text/CP.jsonl"
    words := "may award to the moving party sanctions against the party who brought the legal action as the court determines sufficient to deter" }

end TxLaw.Rules.CP.TcpaProtectedActivity
