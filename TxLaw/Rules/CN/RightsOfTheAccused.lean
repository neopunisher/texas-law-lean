import TxLaw.Rules.Core

/-!
# Texas Constitution art. I §§ 9, 10, 19 and Code of Criminal Procedure art. 1.05

Searches and seizures, warrants, the rights of the accused, indictment and due
course of law. From the official text as downloaded. The history notes read:
§ 9 and § 19 "(Feb. 15, 1876.)"; § 10 "(Feb. 15, 1876. Amended Nov. 5, 1918.)";
art. 1.05 "Acts 1965"; art. 1.141 "eff. May 19, 1971". Only the current words
are modelled; § 10 as it read before the 1918 amendment is not.

The official text of § 10 prints "shall hav† a speedy public trial" and
"penetentiary†"; the comments below quote it that way.

**Modelled.**
* § 9: the protection from "unreasonable seizures or searches", and the three
  things a warrant needs (a description, probable cause, an oath or
  affirmation);
* § 10 with art. 1.05: trial, the accusation and a copy of it, compelled
  evidence against oneself, being heard, confrontation, compulsory process, the
  antitrust deposition exception, and who may be held to answer without an
  indictment, with its three kinds of exception;
* art. 1.141: waiver of indictment for a noncapital felony;
* § 19: due course of the law of the land.

Arts. 1.04 and 1.06 restate §§ 19 and 9; the same definitions serve for them.
Art. I § 29 makes a law contrary to the Bill of Rights void.

**Left as findings.** Whether a search or seizure is unreasonable; whether a
description is as near as may be; probable cause; whether a trial is speedy and
public and the jury impartial; whether one was compelled; whether an
alternative to face-to-face testimony was necessary; whether the process was
"due course".

**Not modelled.** Exclusion of evidence (art. 38.23) and statements (art.
38.22), which are in `CR.StatementsAndSuppression`; the statutes on arrest and
search warrants (`CR.BailArrestAndSearchWarrants`) and on appointed counsel
(art. 1.051, `CR.AppointedCounsel`); how a jury or another right is waived
(arts. 1.13, 1.14, `CR.PleasAndWaivers`); hearsay declarants who do not
testify; the four factors courts weigh on a speedy trial; the tests courts
apply under § 19 to statutes; defects in an indictment; federal constitutional
rights, which may give more. Art. I §§ 13 and 15 are in
`CN.BillOfRightsAndProperty`. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.CN.RightsOfTheAccused

def cites : List (Code × String) :=
  [(.CN, "1.9"), (.CN, "1.10"), (.CN, "1.19"), (.CN, "1.29"), (.CR, "1.04"), (.CR, "1.05"),
   (.CR, "1.06"), (.CR, "1.051"), (.CR, "1.13"), (.CR, "1.14"), (.CR, "1.141"), (.PE, "12.31")]

#guard citesExist cites

/-! ## 1. Art. I § 9: unreasonable seizures and searches -/

/-- "in their persons, houses, papers and possessions". `other` is a thing or
place that is none of the four. -/
inductive Protected where
  | person | house | paper | possession | other
  deriving DecidableEq, Repr

/-- The three things a warrant may be for: "to search any place, or to seize any
person or thing". -/
inductive WarrantFor where
  | searchPlace | seizePerson | seizeThing
  deriving DecidableEq, Repr

/-- What supports the probable cause. "supported by oath or affirmation" -/
inductive Support where
  | oath | affirmation | unsworn
  deriving DecidableEq, Repr

structure Warrant where
  kind : WarrantFor := .searchPlace
  /-- "describing them as near as may be": a finding. -/
  describedAsNearAsMay : Bool := true
  /-- "probable cause": a finding. -/
  probableCause : Bool := true
  support : Support := .oath
  deriving DecidableEq, Repr

/-- A search or a seizure, as one person complains of it. -/
structure Intrusion where
  target : Protected := .house
  /-- The complainant's own interest: a legitimate expectation of privacy in the
  place invaded, or that the person or thing seized is his. Ownership is not
  needed (`CaseLaw.personalRight_ruling`). -/
  personalInterest : Bool := true
  /-- Done by the government or for it. -/
  byGovernment : Bool := true
  /-- "unreasonable": a finding, on all the circumstances. -/
  unreasonable : Bool := false
  /-- The warrant it was made under, if any. -/
  warrant : Option Warrant := none
  deriving DecidableEq, Repr

/-- "The people shall be secure in their persons, houses, papers and
possessions, from all unreasonable seizures or searches". No warrant is asked
for (`CaseLaw.warrantRequired_ruling`). **A choice:** the clause restrains the
government and those acting for it, not a private person on his own
(`CaseLaw.privateSearch`). -/
def s9SearchClauseViolated (i : Intrusion) : Bool :=
  i.byGovernment && i.personalInterest && i.target != .other && i.unreasonable

/-- "no warrant to search any place, or to seize any person or thing, shall
issue without describing them as near as may be" -/
def s9Described (w : Warrant) : Bool := w.describedAsNearAsMay

/-- "nor without probable cause, supported by oath or affirmation." -/
def s9CauseSworn (w : Warrant) : Bool := w.probableCause && w.support != .unsworn

/-- The warrant clause is cast in the negative: a warrant that fails either
condition shall not issue. It does not say when one must issue. -/
def s9WarrantMayIssue (w : Warrant) : Bool := s9Described w && s9CauseSworn w

#guard s9SearchClauseViolated { unreasonable := true }
#guard !s9SearchClauseViolated { unreasonable := false }
#guard !s9SearchClauseViolated { target := .other, unreasonable := true }
#guard !s9SearchClauseViolated { personalInterest := false, unreasonable := true }
#guard !s9SearchClauseViolated { byGovernment := false, unreasonable := true }
#guard s9WarrantMayIssue {} && s9WarrantMayIssue { support := .affirmation, kind := .seizePerson }
#guard !s9WarrantMayIssue { support := .unsworn }
#guard !s9WarrantMayIssue { probableCause := false }
#guard !s9WarrantMayIssue { describedAsNearAsMay := false, kind := .seizeThing }

/-- **A warrant needs all three**: description, probable cause, and an oath or
affirmation. -/
theorem warrant_needs_all (w : Warrant) :
    s9WarrantMayIssue w = true ↔
      w.describedAsNearAsMay = true ∧ w.probableCause = true ∧ w.support ≠ .unsworn := by
  simp [s9WarrantMayIssue, s9Described, s9CauseSworn]

/-- **The conditions are the same** for a search warrant and for one to seize a
person or a thing. -/
theorem same_for_each_kind (w : Warrant) (k : WarrantFor) :
    s9WarrantMayIssue { w with kind := k } = s9WarrantMayIssue w := rfl

/-- **Neither having nor lacking a warrant decides the search clause.** So a
good warrant does not save an unreasonable search, and the want of one does not
condemn a reasonable one. -/
theorem warrant_not_asked (i : Intrusion) (w : Option Warrant) :
    s9SearchClauseViolated { i with warrant := w } = s9SearchClauseViolated i := rfl

/-! ## 2. Art. I § 10 and art. 1.05: the trial and the accusation -/

structure Trial where
  /-- "In all criminal prosecutions" -/
  criminalProsecution : Bool := true
  speedy : Bool := true
  «public» : Bool := true
  /-- Tried by a jury that is impartial. -/
  impartialJury : Bool := true
  /-- The jury was validly waived (arts. 1.13 and 1.14(a)). -/
  juryWaived : Bool := false
  deriving DecidableEq, Repr

/-- "the accused shall hav† a speedy public trial by an impartial jury." Art.
1.05 has the same words. Only the jury is treated as waived here; art. 1.14(a)
lets a defendant waive "any rights secured him by law", and what waives the
others is not modelled. -/
def s10TrialRightKept (t : Trial) : Bool :=
  !t.criminalProsecution || (t.speedy && t.«public» && (t.impartialJury || t.juryWaived))

#guard s10TrialRightKept {}
#guard !s10TrialRightKept { speedy := false }
#guard !s10TrialRightKept { «public» := false, juryWaived := true }
#guard !s10TrialRightKept { impartialJury := false }
#guard s10TrialRightKept { impartialJury := false, juryWaived := true }

/-- **Waiving the jury waives neither speed nor publicity.** -/
theorem jury_waiver_only (t : Trial) (h : t.criminalProsecution = true)
    (hs : t.speedy = false ∨ t.«public» = false) :
    s10TrialRightKept { t with juryWaived := true } = false := by
  rcases hs with hs | hs <;> simp [s10TrialRightKept, h, hs]

structure Accusation where
  demanded : Bool := true
  informedOfNature : Bool := true
  informedOfCause : Bool := true
  copyGiven : Bool := true
  deriving DecidableEq, Repr

/-- "He shall have the right to demand the nature and cause of the accusation
against him, and to have a copy thereof." **A choice:** the right, the copy
included, is one to be claimed, so nothing is denied before a demand
(`CaseLaw.copyWithoutDemand`). -/
def s10AccusationRightKept (a : Accusation) : Bool :=
  !a.demanded || (a.informedOfNature && a.informedOfCause && a.copyGiven)

#guard s10AccusationRightKept {}
#guard !s10AccusationRightKept { copyGiven := false }
#guard !s10AccusationRightKept { informedOfCause := false }
#guard s10AccusationRightKept { demanded := false, copyGiven := false }

/-! ## 3. Compelled evidence against oneself -/

/-- What the accused is made to give. -/
inductive SelfEvidence where
  /-- Testimony, or another communication of what he knows. -/
  | testimony
  /-- A physical characteristic: the body, the voice, a handwriting exemplar. -/
  | physicalCharacteristic
  deriving DecidableEq, Repr

structure Demand where
  /-- "compelled": a finding. -/
  compelled : Bool
  /-- "against himself" -/
  againstHimself : Bool := true
  kind : SelfEvidence := .testimony
  /-- Made in a criminal prosecution of him. Where it was made does not change
  the answer below (`CaseLaw.privilegeOutsideProsecutions`). -/
  inCriminalProsecution : Bool := true
  deriving DecidableEq, Repr

/-- "He shall not be compelled to give evidence against himself" (art. 1.05 has
the same words). "Evidence" does not take in the body, voice or handwriting
(*Collection Consultants*, `CaseLaw.testimonialOnly_ruling`). **A choice:** the
privilege may be claimed by a party or witness outside a criminal prosecution,
although the sentence stands under "In all criminal prosecutions"
(`CaseLaw.privilegeOutsideProsecutions`). -/
def s10CompelledSelfIncrimination (d : Demand) : Bool :=
  d.compelled && d.againstHimself && d.kind == .testimony

#guard s10CompelledSelfIncrimination { compelled := true }
#guard !s10CompelledSelfIncrimination { compelled := false }
#guard !s10CompelledSelfIncrimination { compelled := true, againstHimself := false }
#guard !s10CompelledSelfIncrimination { compelled := true, kind := .physicalCharacteristic }
#guard s10CompelledSelfIncrimination { compelled := true, inCriminalProsecution := false }

/-- **Nothing volunteered is a breach.** -/
theorem volunteered (d : Demand) (h : d.compelled = false) :
    s10CompelledSelfIncrimination d = false := by
  simp [s10CompelledSelfIncrimination, h]

/-! ## 4. Being heard -/

/-- "heard by himself or counsel, or both". `bothAtOnce` is hybrid
representation: the accused and his lawyer conducting the defense together. -/
inductive Manner where
  | himself | counsel | bothAtOnce
  deriving DecidableEq, Repr

/-- "and shall have the right of being heard by himself or counsel, or both".
"Or both" gives no constitutional right to hybrid representation (*Turner v.
State*, `CaseLaw.hybridRepresentation_ruling`). -/
def s10RightToBeHeard : Manner → Bool
  | .himself | .counsel => true
  | .bothAtOnce => false

/-- The accused asked to be heard in this manner and was refused. -/
def s10HearingDenied (asked : Manner) (allowed : Bool) : Bool :=
  s10RightToBeHeard asked && !allowed

#guard s10HearingDenied .himself false && s10HearingDenied .counsel false
#guard !s10HearingDenied .bothAtOnce false && !s10HearingDenied .counsel true

/-! ## 5. Confrontation, compulsory process and the deposition exception -/

/-- A witness against the accused who testifies for the trial. -/
structure Witness where
  opportunityToCrossExamine : Bool := true
  faceToFace : Bool := true
  /-- A finding that testifying otherwise than face to face was needed, as to
  protect a child witness. -/
  alternativeNecessary : Bool := false
  underOath : Bool := true
  /-- The judge, jury and accused could watch the witness testify. -/
  demeanorObserved : Bool := true
  deriving DecidableEq, Repr

/-- "shall be confronted by the witnesses against him". Face to face is not
required in every case (`CaseLaw.faceToFace_ruling`); cross-examination is.
Art. 1.05: "shall be confronted with the witnesses against him". -/
def s10Confronted (w : Witness) : Bool :=
  w.opportunityToCrossExamine &&
  (w.faceToFace || (w.alternativeNecessary && w.underOath && w.demeanorObserved))

#guard s10Confronted {}
#guard !s10Confronted { opportunityToCrossExamine := false }
#guard !s10Confronted { faceToFace := false }
#guard s10Confronted { faceToFace := false, alternativeNecessary := true }
#guard !s10Confronted { faceToFace := false, alternativeNecessary := true, underOath := false }

/-- A witness the accused wants. -/
structure Subpoena where
  /-- "in his favor" -/
  inHisFavor : Bool := true
  requested : Bool := true
  issued : Bool
  deriving DecidableEq, Repr

/-- "and shall have compulsory process for obtaining witnesses in his favor" -/
def s10CompulsoryProcessDenied (s : Subpoena) : Bool :=
  s.inHisFavor && s.requested && !s.issued

#guard s10CompulsoryProcessDenied { issued := false }
#guard !s10CompulsoryProcessDenied { issued := true }
#guard !s10CompulsoryProcessDenied { inHisFavor := false, issued := false }

structure Deposition where
  /-- "when the witness resides out of the State" -/
  witnessResidesOutOfState : Bool
  /-- "the offense charged is a violation of any of the anti-trust laws of this
  State" -/
  antitrustCharge : Bool
  /-- Taken "under such rules and laws as the Legislature may hereafter
  provide". -/
  underLegislativeRules : Bool := true
  deriving DecidableEq, Repr

/-- "except that when the witness resides out of the State and the offense
charged is a violation of any of the anti-trust laws of this State, the
defendant and the State shall have the right to produce and have the evidence
admitted by deposition, under such rules and laws as the Legislature may
hereafter provide". It runs to both sides. **A choice:** there is nothing to
admit a deposition under until the Legislature has provided it
(`CaseLaw.depositionWithoutLegislation`). -/
def s10DepositionException (d : Deposition) : Bool :=
  d.witnessResidesOutOfState && d.antitrustCharge && d.underLegislativeRules

/-- § 10: a witness's evidence may come in against the accused if he is
confronted, or under the exception. -/
def s10EvidenceAllowed (w : Witness) (d : Deposition) : Bool :=
  s10Confronted w || s10DepositionException d

/-- Art. 1.05 states confrontation and names no exception. -/
def art105EvidenceAllowed (w : Witness) : Bool := s10Confronted w

/-- A witness outside the State, deposed, whom the accused never faced. -/
def absentWitness : Witness := { faceToFace := false, opportunityToCrossExamine := false }

#guard s10DepositionException { witnessResidesOutOfState := true, antitrustCharge := true }
#guard !s10DepositionException { witnessResidesOutOfState := false, antitrustCharge := true }
#guard !s10DepositionException { witnessResidesOutOfState := true, antitrustCharge := false }
#guard !s10DepositionException
  { witnessResidesOutOfState := true, antitrustCharge := true, underLegislativeRules := false }

/-- **Both conditions are needed**: an out-of-state witness alone, or an
antitrust charge alone, leaves confrontation as it was. -/
theorem outside_exception (w : Witness) (d : Deposition)
    (h : d.witnessResidesOutOfState = false ∨ d.antitrustCharge = false) :
    s10EvidenceAllowed w d = art105EvidenceAllowed w := by
  rcases h with h | h <;>
    simp [s10EvidenceAllowed, s10DepositionException, art105EvidenceAllowed, h]

/-- **Two texts, two answers**: within the exception the Constitution lets the
deposition in and art. 1.05's words do not (`CaseLaw.depositionAgainstStatute`). -/
theorem deposition_two_answers :
    s10EvidenceAllowed absentWitness { witnessResidesOutOfState := true, antitrustCharge := true } = true
    ∧ art105EvidenceAllowed absentWitness = false := by decide

/-! ## 6. Who may be held to answer without an indictment -/

/-- The kind of case. § 10 excepts "cases of impeachment, and in cases arising in
the army or navy, or in the militia, when in actual service in time of war or
public danger". -/
inductive CaseKind where
  | ordinary
  | impeachment
  | armyOrNavy
  | militia (inActualService timeOfWarOrPublicDanger : Bool)
  deriving DecidableEq, Repr

structure Charge where
  grade : Grade
  kind : CaseKind := .ordinary
  deriving DecidableEq, Repr

/-- "except in cases in which the punishment is by fine or imprisonment,
otherwise than in the penetentiary†". A fine or jail is outside the
penitentiary; a first, second or third degree felony carries the penitentiary; a
capital felony is punished by death or by imprisonment in the penitentiary
(Penal Code § 12.31(a)), never by fine or jail alone. **A choice:** a state jail
is not "the penetentiary" (`CaseLaw.stateJailPenitentiary`). -/
def s10PunishmentExcepted : Grade → Bool
  | .classC | .classB | .classA | .stateJail => true
  | .third | .second | .first | .capital => false

/-- "in cases of impeachment, and in cases arising in the army or navy, or in the
militia, when in actual service in time of war or public danger." **A choice:**
the "when" clause limits the militia only (`CaseLaw.militiaQualifier`). -/
def s10KindExcepted : CaseKind → Bool
  | .ordinary => false
  | .impeachment => true
  | .armyOrNavy => true
  | .militia service war => service && war

/-- § 10: "no person shall be held to answer for a criminal offense.† unless on
an indictment of a grand jury", apart from the exceptions. -/
def s10IndictmentRequired (c : Charge) : Bool :=
  !(s10PunishmentExcepted c.grade || s10KindExcepted c.kind)

/-- Art. 1.05: "No person shall be held to answer for a felony unless on
indictment of a grand jury." -/
def art105IndictmentRequired (g : Grade) : Bool := g.isFelony

/-- Both texts together: what either requires. **A choice:** art. 1.05 names no
exception, but it is not read to reach impeachment or military cases, which this
Code does not prosecute (`CaseLaw.felonyInExceptedCases`). -/
def indictmentRequired (c : Charge) : Bool :=
  s10IndictmentRequired c || (c.kind == .ordinary && art105IndictmentRequired c.grade)

/-- The day art. 1.141 took effect. -/
def art1141From : Day := date 1971 5 19

structure IndictmentWaiver where
  made : Day
  /-- "A person represented by legal counsel" -/
  representedByCounsel : Bool := true
  inOpenCourt : Bool := true
  byWrittenInstrument : Bool := false
  voluntary : Bool := true
  deriving DecidableEq, Repr

/-- Art. 1.141: "A person represented by legal counsel may in open court or by
written instrument voluntarily waive the right to be accused by indictment of
any offense other than a capital felony." -/
def art1141ValidWaiver (w : IndictmentWaiver) (g : Grade) : Bool :=
  decide (art1141From ≤ w.made) && w.representedByCounsel &&
  (w.inOpenCourt || w.byWrittenInstrument) && w.voluntary && g != .capital

/-- The paper the accused is charged by. -/
inductive Instrument where
  | indictment | information | complaint
  deriving DecidableEq, Repr

/-- May he be held to answer on this paper? By indictment; or where none is
required; or, after a waiver under art. 1.141, by information ("On waiver as
provided in this article, the accused shall be charged by information").
§ 10's words give no waiver (`CaseLaw.indictmentWaiver`). Which other paper a
misdemeanor needs is not modelled. -/
def mayBeHeldToAnswer (c : Charge) (p : Instrument) (w : Option IndictmentWaiver) : Bool :=
  p == .indictment || !indictmentRequired c ||
  (p == .information && w.any (art1141ValidWaiver · c.grade))

/-- A waiver in open court on 1 June 2026. -/
def waiver2026 : IndictmentWaiver := { made := date 2026 6 1 }

#guard s10IndictmentRequired ⟨.first, .ordinary⟩ && s10IndictmentRequired ⟨.capital, .ordinary⟩
#guard !s10IndictmentRequired ⟨.classA, .ordinary⟩ && !s10IndictmentRequired ⟨.stateJail, .ordinary⟩
#guard !s10IndictmentRequired ⟨.first, .armyOrNavy⟩ && !s10IndictmentRequired ⟨.first, .impeachment⟩
#guard !s10IndictmentRequired ⟨.third, .militia true true⟩
#guard s10IndictmentRequired ⟨.third, .militia true false⟩
#guard s10IndictmentRequired ⟨.third, .militia false true⟩
#guard art105IndictmentRequired .stateJail && !art105IndictmentRequired .classA
#guard indictmentRequired ⟨.stateJail, .ordinary⟩ && !indictmentRequired ⟨.classA, .ordinary⟩
#guard !indictmentRequired ⟨.first, .armyOrNavy⟩
#guard art1141ValidWaiver waiver2026 .first && !art1141ValidWaiver waiver2026 .capital
#guard art1141ValidWaiver { made := date 1971 5 19 } .third
#guard !art1141ValidWaiver { made := date 1971 5 18 } .third
#guard !art1141ValidWaiver { waiver2026 with representedByCounsel := false } .third
#guard art1141ValidWaiver { waiver2026 with inOpenCourt := false, byWrittenInstrument := true } .third
#guard !art1141ValidWaiver { waiver2026 with inOpenCourt := false } .third
#guard !art1141ValidWaiver { waiver2026 with voluntary := false } .third
#guard mayBeHeldToAnswer ⟨.third, .ordinary⟩ .information (some waiver2026)
#guard !mayBeHeldToAnswer ⟨.third, .ordinary⟩ .information none
#guard !mayBeHeldToAnswer ⟨.third, .ordinary⟩ .complaint (some waiver2026)
#guard mayBeHeldToAnswer ⟨.classB, .ordinary⟩ .information none

/-- **Wherever the Constitution asks for a grand jury, the offense is a felony**,
so art. 1.05 asks for one too. -/
theorem s10_required_felony (c : Charge) (h : s10IndictmentRequired c = true) :
    art105IndictmentRequired c.grade = true := by
  obtain ⟨g, k⟩ := c
  cases g <;> simp_all [s10IndictmentRequired, s10PunishmentExcepted, art105IndictmentRequired,
    Grade.isFelony, Grade.rank]

/-- **The texts part on state jail felonies**: § 10's exception covers them as
read here, art. 1.05 does not. -/
theorem state_jail_two_answers :
    s10IndictmentRequired ⟨.stateJail, .ordinary⟩ = false ∧
    art105IndictmentRequired .stateJail = true := by decide

/-- **A capital felony can be brought only by indictment** in an ordinary case,
whatever is waived. -/
theorem capital_needs_indictment (p : Instrument) (w : Option IndictmentWaiver)
    (h : mayBeHeldToAnswer ⟨.capital, .ordinary⟩ p w = true) : p = .indictment := by
  have hr : indictmentRequired ⟨.capital, .ordinary⟩ = true := by decide
  have hw : w.any (art1141ValidWaiver · .capital) = false := by
    cases w <;> simp [art1141ValidWaiver]
  cases p <;> simp_all [mayBeHeldToAnswer]

/-! ## 7. Art. I § 19: due course of the law of the land -/

/-- "life, liberty, property, privileges or immunities". -/
inductive Interest where
  | life | liberty | property | privilege | immunity
  deriving DecidableEq, Repr

inductive Loss where
  | deprivedOf (i : Interest)
  /-- "or in any manner disfranchised" -/
  | disfranchised
  /-- Something that is none of these. -/
  | other
  deriving DecidableEq, Repr

def s19Covered : Loss → Bool
  | .deprivedOf _ | .disfranchised => true
  | .other => false

structure Deprivation where
  /-- "citizen of this State" -/
  citizenOfTexas : Bool := true
  loss : Loss
  /-- Done by or for the government. -/
  byGovernment : Bool := true
  /-- By "the due course of the law of the land": a finding. -/
  dueCourse : Bool
  deriving DecidableEq, Repr

/-- "No citizen of this State shall be deprived of life, liberty, property,
privileges or immunities, or in any manner disfranchised, except by the due
course of the law of the land." Art. 1.04 has the same words. **Two choices:**
"citizen of this State" is read as written (`CaseLaw.nonCitizens`), and the
section restrains the government only (`CaseLaw.privateSearch`). -/
def s19Violated (d : Deprivation) : Bool :=
  d.citizenOfTexas && d.byGovernment && s19Covered d.loss && !d.dueCourse

#guard s19Violated { loss := .deprivedOf .property, dueCourse := false }
#guard s19Violated { loss := .disfranchised, dueCourse := false }
#guard !s19Violated { loss := .deprivedOf .life, dueCourse := true }
#guard !s19Violated { loss := .other, dueCourse := false }
#guard !s19Violated { loss := .deprivedOf .liberty, citizenOfTexas := false, dueCourse := false }

/-- **Due course answers every complaint**: the section forbids no deprivation
as such. -/
theorem due_course_suffices (d : Deprivation) (h : d.dueCourse = true) :
    s19Violated d = false := by
  simp [s19Violated, h]

namespace CaseLaw

def warrantRequired : OpenQuestion where
  sections := [(.CN, "1.9")]
  question := "Does art. I, § 9 require a warrant for a search or seizure to be reasonable?"
  assumed := "No: only reasonableness is asked (`s9SearchClauseViolated`)."

def warrantRequired_ruling : Ruling warrantRequired where
  citation := "Hulit v. State, 982 S.W.2d 431, 436 (Tex. Crim. App. 1998)"
  opinion := 2452885
  court := .highest
  words := "It is our holding that Article I, Section 9 of the Texas Constitution contains no \
    requirement that a seizure or search be authorized by a warrant, and that a seizure or search \
    that is otherwise reasonable will not be found to be in violation of that section because it \
    was not authorized by a warrant."
  holding := "§ 9 has no warrant requirement. Statutes that require warrants still bind."
  changed := false
  currency := "§ 9 has not been amended since 15 February 1876."

def personalRight : OpenQuestion where
  sections := [(.CN, "1.9")]
  question := "§ 9 secures people in \"their\" persons, houses, papers and possessions. Who may \
    complain of a search of a place?"
  assumed := "One with a legitimate expectation of privacy in the place invaded, owner or not."

def personalRight_ruling : Ruling personalRight where
  citation := "State v. Betts, 397 S.W.3d 198, 203 (Tex. Crim. App. 2013)"
  opinion := 2948317
  court := .highest
  words := "The rights secured by the Fourth Amendment and Article I, Section 9, are personal, \
    and accordingly, an accused has standing to challenge the admission of evidence obtained by an \
    \"unlawful\" search or seizure only if he had a legitimate expectation of privacy in the place \
    invaded."
  holding := "The right is personal: it takes a legitimate expectation of privacy in the place \
    searched. The Court went on to hold that ownership is not required."
  changed := false
  currency := "§ 9 has not been amended since 15 February 1876."

def faceToFace : OpenQuestion where
  sections := [(.CN, "1.10"), (.CR, "1.05")]
  question := "Must the accused and a witness against him always be face to face to be \
    \"confronted\"?"
  assumed := "No: where the alternative is needed, testimony under oath, cross-examined and \
    observed, may be enough (`s10Confronted`)."

def faceToFace_ruling : Ruling faceToFace where
  citation := "Gonzales v. State, 818 S.W.2d 756, 762-64 (Tex. Crim. App. 1991)"
  opinion := 2443120
  court := .highest
  words := "the State Constitution has never required that the accused and the witnesses against \
    him come \"face-to-face\" in the trial court in all situations."
  holding := "Closed-circuit testimony of a child, on findings that it was needed, did not violate \
    art. I, § 10. Three judges concurring in the judgment joined this conclusion on § 10."
  changed := false
  currency := "§ 10 has not been amended since 1918; art. 1.05 dates from 1965."

def privateSearch : OpenQuestion where
  sections := [(.CN, "1.9"), (.CN, "1.19")]
  question := "Do §§ 9 and 19, which name no actor, restrain a private person acting on his own?"
  assumed := "No: only the government and those acting for it."

theorem privateSearch_settled : Settled privateSearch := sorry

def testimonialOnly : OpenQuestion where
  sections := [(.CN, "1.10"), (.CR, "1.05")]
  question := "Does \"evidence against himself\" take in physical characteristics, such as the \
    voice, the body or a handwriting exemplar?"
  assumed := "No (`s10CompelledSelfIncrimination`)."

def testimonialOnly_ruling : Ruling testimonialOnly where
  citation := "Collection Consultants, Inc. v. State, 556 S.W.2d 787, 794 (Tex. Crim. App. 1977) \
    (op. on State's motion for reh'g)"
  opinion := 1794069
  court := .highest
  words := "A handwriting exemplar in contrast to the content of what is written, like the voice \
    or body itself, is an identifying physical characteristic outside the protection of the Fifth \
    Amendment to the Constitution of the United States, ... and is outside the protection of \
    Article 1, Section 10 of the Constitution of this state"
  holding := "Requiring a defendant to speak so that a witness could identify her voice did not \
    compel her to give evidence against herself under art. I, § 10. The court adopted the words \
    quoted from Moulton v. State. It ruled on § 10; art. 1.05, which has the same words, is not \
    named in the passage."
  changed := false
  currency := "§ 10 has not been amended since 1918; art. 1.05 dates from 1965."

def privilegeOutsideProsecutions : OpenQuestion where
  sections := [(.CN, "1.10")]
  question := "§ 10 opens \"In all criminal prosecutions the accused shall\". May a party or a \
    witness in a civil suit claim its privilege against self-incrimination?"
  assumed := "Yes, as stated in passing in In re K.L.R., 162 S.W.3d 291 (Tex. App.—Tyler 2005)."

theorem privilegeOutsideProsecutions_settled : Settled privilegeOutsideProsecutions := sorry

def copyWithoutDemand : OpenQuestion where
  sections := [(.CN, "1.10"), (.CR, "1.05")]
  question := "Is the right \"to have a copy\" of the accusation breached when the accused never \
    demanded one?"
  assumed := "No: the right is claimed by demand."

theorem copyWithoutDemand_settled : Settled copyWithoutDemand := sorry

def hybridRepresentation : OpenQuestion where
  sections := [(.CN, "1.10")]
  question := "Does § 10's right to be heard \"by himself or counsel, or both\" let the accused \
    and his lawyer conduct the defense together?"
  assumed := "No (`s10RightToBeHeard`)."

def hybridRepresentation_ruling : Ruling hybridRepresentation where
  citation := "Turner v. State, 805 S.W.2d 423, 425 n.1 (Tex. Crim. App. 1991)"
  opinion := 2363033
  court := .highest
  words := "Appellant has filed a pro se supplemental brief. There is no Texas constitutional \
    right to hybrid representation. ... Appellant's pro se brief presents nothing for review."
  holding := "The Texas Constitution gives no right to hybrid representation, so a pro se brief \
    filed beside counsel's presents nothing for review (citing Landers v. State). The footnote \
    speaks of the Constitution and does not name art. 1.05."
  changed := false
  currency := "§ 10 has not been amended since 1918, before the opinion."

def depositionWithoutLegislation : OpenQuestion where
  sections := [(.CN, "1.10")]
  question := "May a deposition be admitted under the antitrust exception before the Legislature \
    has provided rules and laws for it?"
  assumed := "No."

theorem depositionWithoutLegislation_settled : Settled depositionWithoutLegislation := sorry

def depositionAgainstStatute : OpenQuestion where
  sections := [(.CN, "1.10"), (.CN, "1.29"), (.CR, "1.05")]
  question := "Art. 1.05 states confrontation without § 10's antitrust deposition exception. Does \
    the exception still apply?"
  assumed := "Yes: the Constitution's exception governs (`s10EvidenceAllowed`)."

theorem depositionAgainstStatute_settled : Settled depositionAgainstStatute := sorry

def stateJailPenitentiary : OpenQuestion where
  sections := [(.CN, "1.10")]
  question := "Is confinement in a state jail imprisonment \"in the penetentiary\", so that § 10 \
    itself requires an indictment for a state jail felony?"
  assumed := "No; art. 1.05 requires one all the same."

theorem stateJailPenitentiary_settled : Settled stateJailPenitentiary := sorry

def militiaQualifier : OpenQuestion where
  sections := [(.CN, "1.10")]
  question := "Does \"when in actual service in time of war or public danger\" limit the army and \
    navy exception as well as the militia one?"
  assumed := "No: the militia only."

theorem militiaQualifier_settled : Settled militiaQualifier := sorry

def felonyInExceptedCases : OpenQuestion where
  sections := [(.CN, "1.10"), (.CR, "1.05")]
  question := "Does art. 1.05, which names no exception, require an indictment for a felony in a \
    case § 10 excepts by its kind?"
  assumed := "No."

theorem felonyInExceptedCases_settled : Settled felonyInExceptedCases := sorry

def indictmentWaiver : OpenQuestion where
  sections := [(.CN, "1.10"), (.CR, "1.141")]
  question := "§ 10 gives no waiver of indictment. May art. 1.141 let an accused waive it?"
  assumed := "Yes, for a noncapital felony, as art. 1.141 provides."

def indictmentWaiver_ruling : Ruling indictmentWaiver where
  citation := "King v. State, 473 S.W.2d 43 (Tex. Crim. App. 1971)"
  opinion := 1728504
  court := .highest
  words := "We, therefore, hold that Article 1.141, supra, is not violative of Article I, Sec. 10 of \
    our State Constitution."
  holding := "Art. 1.141 is constitutional: a represented accused in a noncapital felony may waive \
    indictment as the article provides."
  changed := false
  currency := "Art. 1.141 (added 1971) has no amendments in the source note; art. I, sec. 10 was last \
    amended in 1918. Both read as they did when King was decided."

def nonCitizens : OpenQuestion where
  sections := [(.CN, "1.19"), (.CR, "1.04")]
  question := "§ 19 speaks of a \"citizen of this State\". Does it protect anyone else?"
  assumed := "No: the words are read as written."

theorem nonCitizens_settled : Settled nonCitizens := sorry

end CaseLaw

end TxLaw.Rules.CN.RightsOfTheAccused
