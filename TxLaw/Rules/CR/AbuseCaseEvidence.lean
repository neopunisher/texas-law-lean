import TxLaw.Rules.Core
import TxLaw.Rules.PE.AssaultGrading

/-!
# Code of Criminal Procedure arts. 38.07, 38.071, 38.072 and 38.37: evidence in abuse cases

From the official text (current through 2025). Four articles, each in its own
namespace:

* `Corroboration` – art. 38.07: when a conviction for a sexual offense is
  supportable on the victim's uncorroborated testimony.
* `ChildTestimony` – art. 38.071: recorded, televised and deposed testimony of a
  child younger than 13, §§ 1–11 and 13.
* `Outcry` – art. 38.072: the hearsay statement to the first adult.
* `Extraneous` – art. 38.37: other offenses and acts of the defendant.

**Effective dates.** H.B. 1778 (2025) added art. 38.072 § 2(a-1) and art. 38.37
§ 1(c), widened art. 38.072 § 2(a)(1)(B)(ii), changed the meaning of "person
with a disability" (art. 38.072 § 3) and rewrote art. 38.37 § 1. Its § 4.08
applies these to a criminal proceeding that commences on or after 1 September
2025; earlier proceedings keep the former law, which is **not** modelled
(`Extraneous.hb1778Governs`). S.B. 1212 (2025), which rewrote art. 38.37 §
2(a)(1)(A), applies by the date of the offense; its new words name the
subdivisions of § 20A.02(a) that the former cross-reference to § 20A.02(b)(1)
reached, so no date is asked. Art. 38.07 has its own history: the 1993 change
that let testimony alone support more convictions could not be applied to an
offense committed before it (*Carmell v. Texas*, 529 U.S. 513 (2000), as the
Court of Criminal Appeals reports it in *Phillips v. State*, 362 S.W.3d 606
(2011)); no earlier text of art. 38.07 is modelled.

**Constitutional limits are not modelled.** Whether admitting anything here
satisfies the Confrontation Clause is outside the statute. In particular the
Court of Criminal Appeals has held that the written interrogatories of art.
38.071 § 2 are not a substitute for cross-examination (*Coronado v. State*, 351
S.W.3d 315 (2011), as described in *Bays v. State*), so a `true` from
`ChildTestimony.s2Admissible` says only what the article says.

**Not modelled.** Whether testimony is legally sufficient or corroborated
(a finding); art. 38.071 § 3(a)'s recess on application (a "may"),
§ 3(b), § 4(b)'s first sentence and § 5(d) (other conditions the court finds
just), § 12 ("cross-examination" has its ordinary meaning); the Penal Code
elements of any listed offense; Rules 403, 404, 405 and the hearsay rules of the
Texas Rules of Evidence (findings); preservation of error and harm; arts. 38.074
and 38.371. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CR.AbuseCaseEvidence

/-! ## Offenses as the four articles name them -/

/-- A Penal Code provision, as finely as any of the four lists cuts it. -/
inductive Provision where
  /-- § 19.02 -/ | murder
  /-- § 19.03 -/ | capitalMurder
  /-- § 19.04 -/ | manslaughter
  /-- § 20.04 -/ | aggravatedKidnapping
  /-- § 20A.02(a), with the subdivision (1)–(8). -/
  | trafficking (subdivision : Nat)
  /-- § 20A.03, with the subdivisions of § 20A.02(a) that the underlying conduct
  constitutes. -/
  | continuousTrafficking (conduct : List Nat)
  /-- § 21.02 -/ | s2102
  /-- § 21.11 -/ | s2111
  /-- § 21.15 -/ | s2115
  /-- § 21.16 -/ | s2116
  /-- § 21.165 -/ | s21165
  /-- § 21.18 -/ | s2118
  /-- § 21.19 -/ | s2119
  /-- Any other section of chapter 21. -/ | otherChapter21
  /-- § 22.011; `child` is (a)(2), "Sexual Assault of a Child". -/
  | sexualAssault (child : Bool)
  /-- § 22.021; `child` is (a)(1)(B), with (a)(2), which every such offense needs. -/
  | aggravatedSexualAssault (child : Bool)
  /-- § 22.02 -/ | aggravatedAssault
  /-- § 22.04; `serious` is the (a)(1) or (2) results, otherwise (a)(3) bodily
  injury (or the same under (a-1)). -/
  | injury (serious : Bool) (mens : Culpability)
  /-- Any other section of chapter 22. -/ | otherChapter22
  /-- § 25.02 -/ | prohibitedSexualConduct
  /-- § 29.03 -/ | aggravatedRobbery
  /-- § 33.021 -/ | onlineSolicitation
  /-- § 43.05(a), with the subdivision (1)–(3). -/
  | compellingProstitution (subdivision : Nat)
  /-- § 43.25 -/ | sexualPerformance
  /-- § 43.26 -/ | childPornography
  /-- Anything else. -/ | other
  deriving DecidableEq, Repr

/-- The offense itself, a criminal attempt (§ 15.01) or a conspiracy. -/
inductive Form where
  | completed | attempt | conspiracy
  deriving DecidableEq, Repr

structure Charge where
  provision : Provision
  form : Form := .completed
  deriving DecidableEq, Repr

/-- "Chapter 21 (Sexual Offenses)". -/
def chapter21 : Provision → Bool
  | .s2102 | .s2111 | .s2115 | .s2116 | .s21165 | .s2118 | .s2119 | .otherChapter21 => true
  | _ => false

/-- "Chapter 22 (Assaultive Offenses)". -/
def chapter22 : Provision → Bool
  | .sexualAssault _ | .aggravatedSexualAssault _ | .aggravatedAssault | .injury _ _
  | .otherChapter22 => true
  | _ => false

#guard chapter21 .s2111 && chapter22 (.sexualAssault true) && !chapter21 .prohibitedSexualConduct

/-! ## Art. 38.07: corroboration of the victim of a sexual offense -/

namespace Corroboration

/-- One time the victim informed someone "of the alleged offense". -/
structure Told where
  day : Day
  toDefendant : Bool := false
  deriving DecidableEq, Repr

structure Facts where
  charge : Charge
  /-- "the date on which the offense is alleged to have occurred" -/
  offenseDay : Day
  /-- The victim's age in completed years "at the time of the alleged offense". -/
  ageThen : Nat
  /-- At that time, "by reason of age or physical or mental disease, defect, or
  injury was substantially unable to satisfy the person's need for food,
  shelter, medical care, or protection from harm". -/
  unableThen : Bool := false
  told : List Told := []
  deriving Repr

/-- (a): "A conviction under Chapter 21, Section 20A.02(a)(3), (4), (7), or (8),
Section 22.011, or Section 22.021, Penal Code". An attempt is a conviction under
§ 15.01 and is not named. -/
def listed (c : Charge) : Bool :=
  c.form == .completed &&
    (chapter21 c.provision ||
      match c.provision with
      | .trafficking n => n == 3 || n == 4 || n == 7 || n == 8
      | .sexualAssault _ | .aggravatedSexualAssault _ => true
      | _ => false)

/-- The last day to inform someone: "within one year after the date on which the
offense is alleged to have occurred". The first day is excluded and the last
included, and **a choice:** a last day on a weekend or legal holiday runs to the
next business day (Gov't Code § 311.014(a)–(b);
`CaseLaw.outcryYearWeekend`). -/
def deadline (offense : Day) (holiday : Holidays := noHolidays) : Day :=
  (plusYears offense 1).rollPast fun d => isWeekend d || holiday d

/-- The victim "informed any person, other than the defendant" by the day
`last`, and not before the offense. -/
def informedBy (last : Day) (f : Facts) : Bool :=
  f.told.any fun t => !t.toDefendant && decide (f.offenseDay ≤ t.day) && decide (t.day ≤ last)

/-- (a): "if the victim informed any person, other than the defendant, of the
alleged offense within one year". -/
def a (f : Facts) (holiday : Holidays := noHolidays) : Bool :=
  informedBy (deadline f.offenseDay holiday) f

/-- (b)(1): "17 years of age or younger". -/
def b1 (f : Facts) : Bool := f.ageThen ≤ 17

/-- (b)(2): "65 years of age or older". -/
def b2 (f : Facts) : Bool := isElderly f.ageThen

/-- (b)(3): "18 years of age or older who by reason of age or physical or mental
disease, defect, or injury was substantially unable to satisfy ...". -/
def b3 (f : Facts) : Bool := 18 ≤ f.ageThen && f.unableThen

/-- (b): "The requirement that the victim inform another person of an alleged
offense does not apply". -/
def b (f : Facts) : Bool := b1 f || b2 f || b3 f

/-- What the article says about a conviction. -/
inductive Support where
  /-- "supportable on the uncorroborated testimony of the victim" -/
  | uncorroboratedTestimony
  /-- A listed offense, no timely outcry and no exception. -/
  | needsCorroboration
  /-- The offense is not one (a) names: the article says nothing. -/
  | notReached
  deriving DecidableEq, Repr

/-- (a) with (b). For a listed offense with neither a timely outcry nor an
exception the testimony alone does not support the conviction
(`CaseLaw.corroborationWithoutOutcry_ruling`). -/
def support (f : Facts) (holiday : Holidays := noHolidays) : Support :=
  if !listed f.charge then .notReached
  else if b f || a f holiday then .uncorroboratedTestimony
  else .needsCorroboration

/-- Does art. 38.07 stand in the way of a conviction resting on the victim's
testimony, given whether other evidence corroborates it (a finding)? It does not
decide that the evidence is otherwise sufficient. -/
def notBarred (f : Facts) (corroborated : Bool) (holiday : Holidays := noHolidays) : Bool :=
  support f holiday != .needsCorroboration || corroborated

private def adult : Facts :=
  { charge := ⟨.sexualAssault false, .completed⟩, offenseDay := date 2024 5 10, ageThen := 30 }

#guard listed ⟨.s2102, .completed⟩ && listed ⟨.trafficking 7, .completed⟩
#guard !listed ⟨.trafficking 5, .completed⟩ && !listed ⟨.sexualAssault true, .attempt⟩
#guard !listed ⟨.sexualPerformance, .completed⟩ && !listed ⟨.prohibitedSexualConduct, .completed⟩
#guard deadline (date 2024 5 10) = date 2025 5 12            -- 10 May 2025 is a Saturday
#guard deadline (date 2024 5 13) = date 2025 5 13
#guard a { adult with told := [⟨date 2025 5 10, false⟩] }
#guard !a { adult with told := [⟨date 2025 5 13, false⟩] }
#guard !a { adult with told := [⟨date 2024 5 11, true⟩] }
#guard b1 { adult with ageThen := 17 } && !b1 { adult with ageThen := 18 }
#guard b2 { adult with ageThen := 65 } && !b2 { adult with ageThen := 64 }
#guard b3 { adult with ageThen := 18, unableThen := true } && !b3 { adult with ageThen := 18 }
#guard support adult = .needsCorroboration
#guard support { adult with ageThen := 16 } = .uncorroboratedTestimony
#guard support { adult with charge := ⟨.aggravatedAssault, .completed⟩ } = .notReached
#guard notBarred adult true && !notBarred adult false

/-- A child, an elderly victim and one unable to meet their own needs never have
to have told anyone. -/
theorem excepted_need_no_outcry (f : Facts) (h : listed f.charge = true) (hb : b f = true)
    (holiday : Holidays) : support f holiday = .uncorroboratedTestimony := by
  simp [support, h, hb]

/-- Every age of 17 or younger, or 65 or older, is excepted. -/
theorem ages_excepted (f : Facts) (h : f.ageThen ≤ 17 ∨ 65 ≤ f.ageThen) : b f = true := by
  rcases h with h | h <;> simp [b, b1, b2, isElderly, h]

/-- Telling only the defendant is no outcry, however soon. -/
theorem telling_defendant_is_not_enough (f : Facts) (h : ∀ t ∈ f.told, t.toDefendant = true)
    (holiday : Holidays) : a f holiday = false := by
  simp only [a, informedBy, List.any_eq_false]
  intro t ht
  simp [h t ht]

/-- **The weekend rule decides cases.** Offense on 1 March 2025, first report on
Monday 2 March 2026: timely with § 311.014(b), late without it. -/
theorem outcry_weekend_two_answers :
    let f : Facts := { adult with offenseDay := date 2025 3 1, told := [⟨date 2026 3 2, false⟩] }
    a f = true ∧ informedBy (plusYears f.offenseDay 1) f = false := by decide

end Corroboration

/-! ## Art. 38.071: testimony of a child -/

namespace ChildTestimony

/-- § 1(1)–(16). -/
def s1Offense (c : Charge) : Bool :=
  c.form == .completed &&
    match c.provision with
    | .murder | .capitalMurder | .manslaughter | .aggravatedKidnapping => true   -- (1)–(4)
    | .s2111 => true                                                             -- (5)
    | .sexualAssault _ | .aggravatedAssault | .aggravatedSexualAssault _ => true -- (6)–(8)
    | .injury true m => m != .criminalNegligence       -- (9) § 22.04(e)
    | .injury false m => m == .intentional || m == .knowing   -- (10) § 22.04(f)
    | .prohibitedSexualConduct | .aggravatedRobbery | .sexualPerformance => true -- (11)–(13)
    | .s2102 => true                                                             -- (14)
    | .compellingProstitution n => n == 2                                        -- (15)
    | .trafficking n => n == 7 || n == 8                                         -- (16)
    | _ => false

/-- The child and the proceeding, as § 1 asks. -/
structure Proceeding where
  /-- The child's age in completed years. **A choice:** when the court makes its
  determination, not at the offense (`CaseLaw.ageWhenDetermined`). -/
  childAge : Nat
  /-- The court determines the child "would be unavailable to testify in the
  presence of the defendant". -/
  courtFindsUnavailable : Bool := true
  /-- The offense the testimony is "about". -/
  offense : Charge
  /-- The child is the victim of that offense. § 1 does not ask. -/
  childIsVictim : Bool := true
  deriving Repr

/-- § 1: "This article applies only to a hearing or proceeding in which the court
determines that a child younger than 13 years of age would be unavailable to
testify in the presence of the defendant about an offense defined by any of the
following sections". **A choice:** the child need not be the victim; the heading
says "victim", and a heading does not limit a statute (Gov't Code § 311.024;
`CaseLaw.nonVictimChild`). -/
def s1 (p : Proceeding) : Bool :=
  p.childAge < 13 && p.courtFindsUnavailable && s1Offense p.offense

/-- What the article says about a way of taking testimony. -/
inductive Reach where
  /-- § 1 is met, so the article's procedures and conditions apply. -/
  | underArticle
  /-- § 1 is not met. The article supplies no procedure, and does not forbid one
  (`CaseLaw.closedCircuitOutsideArticle_ruling`). -/
  | silent
  deriving DecidableEq, Repr

def reach (p : Proceeding) : Reach := if s1 p then .underArticle else .silent

private def girl : Proceeding := { childAge := 8, offense := ⟨.aggravatedSexualAssault true, .completed⟩ }

#guard s1 girl && !s1 { girl with childAge := 13 } && !s1 { girl with courtFindsUnavailable := false }
#guard s1Offense ⟨.injury true .reckless, .completed⟩ && !s1Offense ⟨.injury false .reckless, .completed⟩
#guard !s1Offense ⟨.injury true .criminalNegligence, .completed⟩ && !s1Offense ⟨.aggravatedAssault, .attempt⟩
#guard s1 { girl with childIsVictim := false }
#guard reach { girl with childAge := 13 } = .silent

/-! ### § 2: the recording made before charge, with a neutral interviewer -/

/-- Who asks the court for something. -/
inductive Mover where
  | court | state | defense
  deriving DecidableEq, Repr

/-- The procedure § 13 makes the State choose between. -/
inductive Election where
  | section2 | section5
  deriving DecidableEq, Repr

/-- § 13: "The attorney representing the state shall determine whether to use the
procedure provided in Section 2 of this article or the procedure provided in
Section 5". -/
def s13 (stateElected used : Election) : Bool := stateElected == used

/-- "made before the indictment is returned or the complaint has been filed" (§
2(a)), "before a complaint has been filed or an indictment returned" (§ 5(a)).
**A choice:** before both, that is before the first charging instrument
(`CaseLaw.beforeWhichCharge`). -/
def beforeCharge (made : Day) (complaint indictment : Option Day) : Bool :=
  complaint.all (fun c => decide (made < c)) && indictment.all (fun i => decide (made < i))

/-- The other reading of the same words: before the one, or before the other. -/
def beforeEitherCharge (made : Day) (complaint indictment : Option Day) : Bool :=
  complaint.all (fun c => decide (made < c)) || indictment.all (fun i => decide (made < i))

/-- What the court determines about how the child was questioned. § 2(a) -/
structure Inquiry where
  /-- "the factual issues of identity or actual occurrence were fully and fairly
  inquired into" -/
  fullyAndFairly : Bool := true
  /-- "in a detached manner" -/
  detached : Bool := true
  /-- "by a neutral individual" -/
  neutral : Bool := true
  /-- "experienced in child abuse cases" -/
  experienced : Bool := true
  /-- "that seeks to find the truth of the matter" -/
  seeksTruth : Bool := true
  deriving DecidableEq, Repr

def Inquiry.determined (i : Inquiry) : Bool :=
  i.fullyAndFairly && i.detached && i.neutral && i.experienced && i.seeksTruth

structure Recording2 where
  madeOn : Day
  complaintFiled : Option Day := none
  indictmentReturned : Option Day := none
  inquiry : Inquiry := {}
  /-- A recording under (b) "was requested prior to the time of the hearing or
  proceeding". -/
  interrogatoryRequested : Bool := false
  /-- The (b) recording is admitted at the same time. -/
  interrogatoryAdmitted : Bool := false
  deriving Repr

/-- § 2(a). -/
def s2a (r : Recording2) : Bool :=
  beforeCharge r.madeOn r.complaintFiled r.indictmentReturned && r.inquiry.determined

/-- § 2(b), who may have interrogatories put: "after an indictment is returned or
a complaint has been filed, by motion of the attorney representing the state or
the attorney representing the defendant and on the approval of the court". -/
def s2bMayPropound (charged : Bool) (movedBy : Mover) (courtApproves : Bool) : Bool :=
  charged && movedBy != .court && courtApproves

/-- § 2(b), how: "by the same neutral individual who made the initial inquiries,
if possible, and recorded under the same or similar circumstances ... with the
time and date of the inquiry clearly indicated". -/
def s2bConducted (sameIndividual possible similarCircumstances timeAndDateShown : Bool) : Bool :=
  (sameIndividual || !possible) && similarCircumstances && timeAndDateShown

/-- § 2(c): the first recording "is not admissible into evidence unless a
recording made under Subsection (b) is admitted at the same time if a recording
under Subsection (b) was requested". **A choice:** "requested" includes a request
the court did not approve (`CaseLaw.deniedRequest`). -/
def s2c (r : Recording2) : Bool := !r.interrogatoryRequested || r.interrogatoryAdmitted

/-- § 2(a) and (c), with §§ 1 and 13. -/
def s2Admissible (p : Proceeding) (elected : Election) (r : Recording2) : Bool :=
  s1 p && s13 elected .section2 && s2a r && s2c r

private def early : Recording2 := { madeOn := date 2025 3 3, complaintFiled := some (date 2025 3 10) }

#guard s13 .section2 .section2 && !s13 .section2 .section5
#guard beforeCharge (date 2025 3 3) (some (date 2025 3 10)) none
#guard !beforeCharge (date 2025 3 10) (some (date 2025 3 10)) none
#guard s2a early && !s2a { early with inquiry := { neutral := false } }
#guard s2bMayPropound true .defense true && !s2bMayPropound true .court true && !s2bMayPropound false .state true
#guard s2bConducted false false true true && !s2bConducted false true true true
#guard s2c early && !s2c { early with interrogatoryRequested := true }
#guard s2Admissible girl .section2 early && !s2Admissible girl .section5 early

/-- A request for interrogatories that yields no second recording (refused by the
court, say) keeps the first one out. -/
theorem unanswered_request_bars (p : Proceeding) (e : Election) (r : Recording2)
    (h₁ : r.interrogatoryRequested = true) (h₂ : r.interrogatoryAdmitted = false) :
    s2Admissible p e r = false := by
  simp [s2Admissible, s2c, h₁, h₂]

/-- A recording made after the complaint but before the indictment: the two
readings of "before" part. -/
theorem before_charge_two_answers :
    beforeCharge (date 2025 3 12) (some (date 2025 3 10)) (some (date 2025 4 1)) = false ∧
    beforeEitherCharge (date 2025 3 12) (some (date 2025 3 10)) (some (date 2025 4 1)) = true := by
  decide

/-! ### §§ 3 and 4: who is in the room -/

inductive Person where
  | judge | courtReporter | defenseAttorney | stateAttorney | equipmentOperator
  /-- "any person whose presence would contribute to the welfare and well-being
  of the child" -/
  | supportPerson
  | defendant | other
  deriving DecidableEq, Repr

/-- § 3(a), and § 4(a) by reference: who "may be present in the room with the
child". -/
def s3MayBePresent : Person → Bool
  | .judge | .courtReporter | .defenseAttorney | .stateAttorney | .equipmentOperator
  | .supportPerson => true
  | .defendant | .other => false

/-- § 3(a), § 5(c): "Only the attorneys and the judge may question the child." -/
def mayQuestion : Person → Bool
  | .judge | .defenseAttorney | .stateAttorney => true
  | _ => false

/-- How the testimony was taken. -/
structure Room where
  present : List Person := []
  questioners : List Person := []
  /-- "To the extent practicable": the limit on who is in the room could be
  observed. -/
  presenceLimitPracticable : Bool := true
  /-- "To the extent practicable", said again: the operators could be confined. -/
  screeningPracticable : Bool := true
  /-- The operators were in an adjacent room or behind a screen or mirror. -/
  operatorsScreened : Bool := true
  /-- The court permitted the defendant "to observe and hear the testimony". -/
  defendantObserves : Bool := true
  /-- "and to communicate contemporaneously with his attorney during periods of
  recess or by audio contact" -/
  defendantConfersAtRecessOrByAudio : Bool := true
  /-- The court attempted "to ensure that the child cannot hear or see the
  defendant". -/
  attemptedToShieldChild : Bool := true
  /-- "adequate opportunity to confer with the defendant during
  cross-examination" -/
  adequateConferDuringCross : Bool := true
  deriving Repr

/-- The two "To the extent practicable" sentences of §§ 3(a) and 5(c): who may be
in the room, and where the operators are. § 4(a) says the words once over both,
borrowing § 3's list and confinement. Each limit is excused only by its own
finding. -/
def roomLimits (mayBePresent : Person → Bool) (r : Room) : Bool :=
  (!r.presenceLimitPracticable || r.present.all mayBePresent) &&
    (!r.screeningPracticable || r.operatorsScreened)

/-- The conditions common to §§ 3(a), 4(a) and 5(c). -/
def defendantSafeguards (r : Room) : Bool :=
  r.defendantObserves && r.defendantConfersAtRecessOrByAudio && r.attemptedToShieldChild

/-- § 3(a): televised from another room by closed circuit. -/
def s3a (r : Room) : Bool :=
  roomLimits s3MayBePresent r &&
    r.questioners.all mayQuestion && defendantSafeguards r && r.adequateConferDuringCross

/-- §§ 3(a), 4(a): the court may order "on its own motion or on the motion of the
attorney representing the state or the attorney representing the defendant";
under § 4(a) only "After an indictment has been returned or a complaint filed",
and § 3 names no such time. -/
def s3aMayOrder (_ : Mover) : Bool := true

def s4aMayOrder (charged : Bool) (_ : Mover) : Bool := charged

/-- § 4(a): recorded outside the courtroom. It borrows § 3's list of persons and
its confinement of operators, and says nothing of who may question. -/
def s4a (r : Room) : Bool := roomLimits s3MayBePresent r && defendantSafeguards r

#guard s3MayBePresent .courtReporter && !s3MayBePresent .defendant
#guard mayQuestion .judge && !mayQuestion .defendant
#guard defendantSafeguards {} && !defendantSafeguards { defendantObserves := false }
#guard s3a { present := [.judge, .supportPerson], questioners := [.stateAttorney] }
#guard !s3a { present := [.other] } &&
  s3a { present := [.other], presenceLimitPracticable := false }
-- Being unable to screen the operators lets nobody else into the room.
#guard s3a { operatorsScreened := false, screeningPracticable := false }
#guard !s3a { present := [.defendant], screeningPracticable := false }
#guard !s4a { present := [.other], screeningPracticable := false }
#guard !s3a { operatorsScreened := false, presenceLimitPracticable := false }
#guard s3aMayOrder .court && s4aMayOrder true .defense && !s4aMayOrder false .state
#guard s4a { questioners := [.other] } && !s3a { questioners := [.other] }

/-! ### § 4(b)–(c): the recording and the deposition -/

/-- Who must have had a chance to view a recording. -/
inductive Viewer where
  | defendant | defenseAttorney | stateAttorney | defenseExperts | stateExperts
  deriving DecidableEq, Repr

def everyViewer : List Viewer :=
  [.defendant, .defenseAttorney, .stateAttorney, .defenseExperts, .stateExperts]

/-- What §§ 4(b), 5(a) and 5(b) ask about a recording. -/
structure Tape where
  visualAndAural : Bool := true
  /-- "on film or videotape or by other electronic means" -/
  onFilmTapeOrElectronic : Bool := true
  equipmentCapable : Bool := true
  operatorCompetent : Bool := true
  /-- Quality "sufficient to allow the court and the finder of fact to assess the
  demeanor" of those the subdivision names. -/
  showsDemeanor : Bool := true
  accurate : Bool := true
  altered : Bool := false
  everyVoiceIdentified : Bool := true
  /-- Those afforded an opportunity to view it, by the time the subdivision sets. -/
  viewed : List Viewer := everyViewer
  /-- The child "was placed under oath or was otherwise admonished in a manner
  appropriate to the child's age and maturity to testify truthfully", beforehand. -/
  swornOrAdmonished : Bool := true
  /-- The court finds from the recording or in camera that the child was competent
  when it was made. -/
  courtFindsCompetent : Bool := true
  recordings : Nat := 1
  pauses : Nat := 0
  /-- The necessity for pauses or multiple recordings is established. -/
  necessityEstablished : Bool := false
  deriving Repr

/-- "both visual and aural and is recorded on film or videotape or by other
electronic means" -/
def medium (t : Tape) : Bool := t.visualAndAural && t.onFilmTapeOrElectronic

/-- Capable equipment, competent operator, quality, accurate, unaltered. -/
def sound (t : Tape) : Bool :=
  t.equipmentCapable && t.operatorCompetent && t.showsDemeanor && t.accurate && !t.altered

/-- "only one continuous recording of the child was made or the necessity for
pauses in the recordings or for multiple recordings is established" -/
def oneContinuous (t : Tape) : Bool := (t.recordings == 1 && t.pauses == 0) || t.necessityEstablished

def viewedBy (t : Tape) (who : List Viewer) : Bool := who.all t.viewed.contains

/-- § 4(b)(1)–(7): "The court shall also ensure that". (4) names "the defendant,
the attorneys for each party, and the expert witnesses for each party". -/
def s4b (t : Tape) : Bool :=
  medium t                          -- (1)
    && sound t                      -- (2)
    && t.everyVoiceIdentified       -- (3)
    && viewedBy t everyViewer       -- (4)
    && t.swornOrAdmonished          -- (5)
    && t.courtFindsCompetent        -- (6)
    && oneContinuous t              -- (7)

/-- § 4(c): after charge, "on the motion of the attorney representing the state,
the court may order" a deposition. -/
def s4cMayOrder (charged : Bool) (movedBy : Mover) : Bool := charged && movedBy == .state

/-- § 4(c), second sentence, with § 1: "A deposition taken under this subsection is
admissible into evidence." It is taken under the subsection when the court ordered
it as the first sentence allows. § 4(b)'s conditions speak of the recording and are
not asked. -/
def s4cAdmissible (p : Proceeding) (charged : Bool) (movedBy : Mover) (ordered : Bool) : Bool :=
  s1 p && s4cMayOrder charged movedBy && ordered

#guard medium {} && !medium { visualAndAural := false }
#guard sound {} && !sound { altered := true }
#guard oneContinuous {} && !oneContinuous { pauses := 1 } && oneContinuous { recordings := 2, necessityEstablished := true }
#guard viewedBy {} everyViewer && !viewedBy { viewed := [.defendant] } everyViewer
#guard s4b {} && !s4b { courtFindsCompetent := false } && !s4b { viewed := [.defendant, .defenseAttorney] }
#guard s4cMayOrder true .state && !s4cMayOrder true .defense
#guard s4cAdmissible girl true .state true && !s4cAdmissible girl true .state false
#guard !s4cAdmissible girl true .defense true
#guard !s4cAdmissible { girl with childAge := 13 } true .state true

/-- Only the State can have a child deposed. -/
theorem deposition_is_the_states (charged : Bool) (m : Mover) (h : s4cMayOrder charged m = true) :
    m = .state := by
  cases m <;> simp [s4cMayOrder] at h ⊢

/-! ### § 5(a): the recording of a statement made before charge -/

structure Statement5 where
  madeOn : Day
  complaintFiled : Option Day := none
  indictmentReturned : Option Day := none
  attorneyPresent : Bool := false
  peaceOfficerPresent : Bool := false
  tape : Tape := { viewed := [.defendant, .defenseAttorney, .defenseExperts] }
  /-- "in response to questioning calculated to lead the child to make a
  particular statement" -/
  leadingQuestioning : Bool := false
  /-- The interviewer "is expert in the handling, treatment, and investigation of
  child abuse cases". -/
  interviewerExpert : Bool := true
  interviewerPresent : Bool := true
  interviewerCalledByState : Bool := true
  interviewerCrossExaminable : Bool := true
  /-- "immediately after" charge the State notified the court, the defendant and
  defense counsel that the recording exists. -/
  notifiedImmediately : Bool := true
  /-- A proceeding to cross-examine "was requested as provided by Subsection (b)". -/
  crossRequested : Bool := false
  /-- The defense was afforded that opportunity "from any time immediately
  following the filing of the complaint or the returning of an indictment ...
  until the date the hearing or proceeding begins". -/
  crossAfforded : Bool := false
  /-- The recording of the cross-examination, "if there is one". -/
  crossTape : Option Tape := none
  /-- The numbers, among (1)–(12), that the court finds "substantially
  satisfied" though not met to the letter. -/
  substantially : List Nat := []
  deriving Repr

/-- § 5(b)(1)–(6): the recording of the cross-examination. No competency finding
is asked, and "satisfied" is not qualified by "substantially". -/
def s5bSatisfied (t : Tape) : Bool :=
  medium t                          -- (1)
    && sound t                      -- (2)
    && t.everyVoiceIdentified       -- (3)
    && viewedBy t everyViewer       -- (4)
    && t.swornOrAdmonished          -- (5)
    && oneContinuous t              -- (6)

/-- § 5(a)(n), to the letter. -/
def s5aLetter (s : Statement5) : Nat → Bool
  | 1 => !s.attorneyPresent && !s.peaceOfficerPresent
  | 2 => medium s.tape
  | 3 => sound s.tape
  | 4 => !s.leadingQuestioning
  | 5 => s.tape.everyVoiceIdentified
  | 6 => s.interviewerExpert && s.interviewerPresent && s.interviewerCalledByState
      && s.interviewerCrossExaminable
  | 7 => s.notifiedImmediately
  | 8 => viewedBy s.tape [.defendant, .defenseAttorney, .defenseExperts]
      && (!s.crossRequested || s.crossAfforded)
  | 9 => s.crossTape.all s5bSatisfied
  | 10 => s.tape.swornOrAdmonished
  | 11 => s.tape.courtFindsCompetent
  | 12 => oneContinuous s.tape
  | _ => false

/-- The court's finding "that the following requirements have been substantially
satisfied". What is substantial is a finding. **A choice:** it may be made for
any one of the twelve, even one not met at all (`CaseLaw.substantialFailure`). -/
def s5aFinding (s : Statement5) : Bool :=
  (List.range' 1 12).all fun n => s5aLetter s n || s.substantially.contains n

/-- § 5(a), with §§ 1 and 13: "On the motion of the attorney representing the
state or the attorney representing the defendant". -/
def s5aAdmissible (p : Proceeding) (elected : Election) (movedBy : Mover) (s : Statement5) : Bool :=
  s1 p && s13 elected .section5 && movedBy != .court
    && beforeCharge s.madeOn s.complaintFiled s.indictmentReturned && s5aFinding s

/-- § 5(b), first sentence: "On the motion of the attorney representing the
defendant, a district court may order" cross-examination recorded "at any time
until a recording made in accordance with Subsection (a) of this section has been
introduced into evidence". -/
def s5bMayOrder (movedBy : Mover) (districtCourt statementIntroduced : Bool) : Bool :=
  movedBy == .defense && districtCourt && !statementIntroduced

/-- § 5(b): the cross-examination recording "shall be viewed by the finder of
fact only after the finder of fact has viewed the recording" under (a). -/
def s5bViewingOrder (statementViewedFirst : Bool) : Bool := statementViewedFirst

/-- § 5(c): the persons in the room during cross-examination. The court reporter,
named in § 3(a), is not named here. -/
def s5cMayBePresent : Person → Bool
  | .judge | .defenseAttorney | .stateAttorney | .equipmentOperator | .supportPerson => true
  | .courtReporter | .defendant | .other => false

def s5c (r : Room) : Bool :=
  roomLimits s5cMayBePresent r &&
    r.questioners.all mayQuestion && defendantSafeguards r

private def interview : Statement5 := { madeOn := date 2025 3 3, complaintFiled := some (date 2025 3 10) }

#guard s5bSatisfied {} && s5bSatisfied { courtFindsCompetent := false } && !s5bSatisfied { altered := true }
#guard s5aLetter interview 1 && !s5aLetter { interview with peaceOfficerPresent := true } 1
#guard !s5aLetter { interview with crossRequested := true } 8
#guard s5aFinding interview && !s5aFinding { interview with leadingQuestioning := true }
#guard s5aFinding { interview with notifiedImmediately := false, substantially := [7] }
#guard !s5aFinding { interview with crossTape := some { altered := true } }
#guard s5aAdmissible girl .section5 .defense interview && !s5aAdmissible girl .section5 .court interview
#guard s5bMayOrder .defense true false && !s5bMayOrder .state true false && !s5bMayOrder .defense true true
#guard s5bViewingOrder true && !s5bViewingOrder false
#guard s5cMayBePresent .supportPerson && !s5cMayBePresent .courtReporter
#guard s5c { present := [.judge] } && !s5c { present := [.courtReporter] }
#guard !s5c { present := [.defendant], screeningPracticable := false }

/-- **The court reporter** may be in the room for televised testimony and is not
among those listed for the recorded cross-examination. -/
theorem reporter_differs : s3MayBePresent .courtReporter = true ∧
    s5cMayBePresent .courtReporter = false := by decide

/-- **§ 13 against § 5(a).** § 5(a) lets the defendant's attorney move to admit
the recording; once the State has chosen § 2, that motion gets nothing. -/
theorem defense_motion_after_state_elects_section2 (p : Proceeding) (m : Mover)
    (s : Statement5) : s5aAdmissible p .section2 m s = false := by
  simp [s5aAdmissible, s13]

/-- One recording cannot come in under both § 2 and § 5. -/
theorem one_procedure (p : Proceeding) (e : Election) (m : Mover) (r : Recording2)
    (s : Statement5) : (s2Admissible p e r && s5aAdmissible p e m s) = false := by
  cases e <;> simp [s2Admissible, s5aAdmissible, s13]

/-! ### §§ 6–11 -/

/-- § 6: once testimony was ordered under § 3 or 4, or found admissible under § 2
or 5 (`taken`), "the child may not be required to testify in court at the
proceeding for which the testimony was taken, unless the court finds there is
good cause". -/
def s6MayBeRequired (taken goodCause : Bool) : Bool := !taken || goodCause

/-- What §§ 7 and 8(a) tell the court to consider. -/
inductive Factor where
  | rightsOfDefendant | interestsOfChild | relationship | characterAndDuration
  | availabilityFinding
  /-- "the age, maturity, and emotional stability of the child" -/
  | ageMaturityStability
  | timeElapsed
  /-- § 8(a)(1)–(2): whether the child is more likely than not to be unavailable
  for one of the two reasons. -/
  | likelihoodOfUnavailability
  deriving DecidableEq, Repr

/-- § 7: "In making any determination of good cause under this article, the court
shall consider" these "and any other relevant factors". -/
def s7Factors : List Factor :=
  [.rightsOfDefendant, .interestsOfChild, .relationship, .characterAndDuration,
   .availabilityFinding, .ageMaturityStability, .timeElapsed]

/-- § 8(a): the factors "In making a determination of unavailability". -/
def s8aFactors : List Factor :=
  [.relationship, .characterAndDuration, .ageMaturityStability, .timeElapsed,
   .likelihoodOfUnavailability]

/-- Every factor the section names was considered. -/
def considered (named taken : List Factor) : Bool := named.all taken.contains

/-- § 8(a)(1)–(2): "more likely than not to be unavailable to testify because:
(1) of emotional or physical causes, including the confrontation with the
defendant; or (2) the child would suffer undue psychological or physical harm".
**A choice:** § 8(a) makes this a thing to consider, not an element, so the
determination `s1` asks about stays the court's finding
(`CaseLaw.unavailabilityStandard`). -/
def s8aGround (likelyFromCauses likelyHarm : Bool) : Bool := likelyFromCauses || likelyHarm

/-- § 8(b): a determination either way "can be made after an earlier
determination" of the other, so the latest stands. Oldest first. -/
def s8b (determinations : List Bool) : Option Bool := determinations.getLast?

/-- § 9: testimony admitted or ordered (`taken`) and identity contested: "the
child additionally must make an in-person identification of the defendant". -/
def s9Required (taken identityContested : Bool) : Bool := taken && identityContested

/-- "either at or before the hearing or proceeding" -/
def s9Timely (identified hearing : Day) : Bool := identified ≤ hearing

/-- § 10: "In ordering a child to testify under this article, the court shall
take all reasonable steps necessary and available to minimize undue
psychological trauma". -/
def s10Met (orderedToTestify reasonableStepsTaken : Bool) : Bool :=
  !orderedToTestify || reasonableStepsTaken

inductive Procedure where
  | section2 | section3 | section4 | section5a | section5b
  deriving DecidableEq, Repr

/-- § 11: "In a proceeding under Section 2, 3, or 4 or Subsection (b) of Section
5", no counsel and the court finds the defendant "not able to obtain counsel":
"the court shall appoint counsel". -/
def s11MustAppoint (p : Procedure) (represented ableToObtain : Bool) : Bool :=
  p != .section5a && !represented && !ableToObtain

#guard s6MayBeRequired false false && !s6MayBeRequired true false && s6MayBeRequired true true
#guard considered s7Factors s7Factors && !considered s7Factors s8aFactors
#guard considered s8aFactors s8aFactors && !considered s8aFactors s7Factors
#guard s8aGround false true && !s8aGround false false
#guard s8b [true, false] = some false && s8b [] = none
#guard s9Required true true && !s9Required true false
#guard s9Timely (date 2025 6 2) (date 2025 6 2) && !s9Timely (date 2025 6 3) (date 2025 6 2)
#guard s10Met false false && !s10Met true false
#guard s11MustAppoint .section5b false false && !s11MustAppoint .section5a false false

/-- § 8(b): whatever was decided before, the newest determination is the one. -/
theorem later_determination_governs (earlier : List Bool) (d : Bool) :
    s8b (earlier ++ [d]) = some d := by
  simp [s8b]

end ChildTestimony

/-! ## Art. 38.072: the outcry statement -/

namespace Outcry

open PE.AssaultGrading (Condition)

/-- A person a statement is about. -/
structure Person where
  /-- Age in completed years at the time of the offense. -/
  age : Nat
  /-- One of the conditions of § 22.04(c)(3)(A). -/
  condition : Option Condition := none
  /-- § 22.04(c)(3)(B): "substantially unable to protect the person's self from
  harm or to provide food, shelter, or medical care". -/
  unableToProtectSelf : Bool := false
  deriving DecidableEq, Repr

/-- § 3: "person with a disability" has the meaning of "disabled individual" in §
22.04, as `PE.AssaultGrading.disabled` states it. -/
def s3 (p : Person) : Bool :=
  PE.AssaultGrading.disabled
    { age := p.age, condition := p.condition, unableToProtectSelf := p.unableToProtectSelf }

/-- "a child younger than 18 years of age or a person with a disability" -/
def protected_ (p : Person) : Bool := p.age < 18 || s3 p

/-- § 1(1)–(6), the offense itself. -/
def s1Offense : Provision → Bool
  | .prohibitedSexualConduct | .sexualPerformance => true                  -- (2), (3)
  | .compellingProstitution n => n == 2 || n == 3                          -- (4)
  | .trafficking n => 5 ≤ n && n ≤ 8                                       -- (5)
  | .continuousTrafficking cs => cs.any fun n => 5 ≤ n && n ≤ 8            -- (6)
  | p => chapter21 p || chapter22 p                                        -- (1)

/-- § 1(1)–(7): (7) adds a criminal attempt at any of them. Conspiracy is not
named. -/
def s1Listed (c : Charge) : Bool := c.form != .conspiracy && s1Offense c.provision

/-- § 1: a listed offense, "if committed against a child younger than 18 years of
age or a person with a disability". -/
def s1 (c : Charge) (victim : Person) : Bool := s1Listed c && protected_ victim

/-- A crime, wrong or act a statement describes. -/
structure Act where
  id : Nat
  charge : Charge
  /-- It is "the alleged offense". -/
  alleged : Bool := true
  /-- The one it was allegedly committed against, by number. -/
  victimId : Nat
  victim : Person
  /-- "allegedly committed by the defendant" -/
  byDefendant : Bool := true
  /-- That person is "the victim of the offense" charged. -/
  againstChargedVictim : Bool := true
  /-- "otherwise admissible as evidence under Article 38.37, Rule 404 or 405,
  Texas Rules of Evidence, or another law or rule of evidence" -/
  otherwiseAdmissible : Bool := false
  deriving Repr

/-- One statement a child or person with a disability made. -/
structure Statement where
  /-- Its place in the order of time. -/
  time : Nat
  speaker : Nat
  listener : Nat
  /-- The listener's age in completed years when it was made. -/
  listenerAge : Nat
  toDefendant : Bool := false
  /-- The act it is about, by number. -/
  about : Nat
  /-- It describes the act in some discernible way, not by a general allusion
  only. **A choice** (`CaseLaw.generalAllusion`). -/
  describes : Bool := true
  deriving DecidableEq, Repr, Inhabited

/-- § 2(a)(1)(A)–(B). -/
def s2a1 (punishmentPhase : Bool) (x : Act) : Bool :=
  x.alleged                                                                -- (A)
    || (punishmentPhase                                                    -- (B)
        && s1Listed x.charge                                               -- (i)
        && x.byDefendant && (x.againstChargedVictim || protected_ x.victim) -- (ii)
        && x.otherwiseAdmissible)                                          -- (iii)

/-- § 2(a)(2): "made by the child or person with a disability against whom the
charged offense or extraneous crime, wrong, or act was allegedly committed". Child
and disability are read from `x.victim`, at the time of the offense. **A choice:**
the statement may be made at whatever age (`CaseLaw.statementAfterEighteen`). -/
def s2a2 (x : Act) (s : Statement) : Bool :=
  protected_ x.victim && s.about == x.id && s.speaker == x.victimId

/-- A statement that can make its listener "the first person": to one 18 or
older, other than the defendant, and about the act. -/
def counts (s : Statement) : Bool := 18 ≤ s.listenerAge && !s.toDefendant && s.describes

/-- Same speaker, same act. -/
def sameMatter (s t : Statement) : Bool := s.speaker == t.speaker && s.about == t.about

/-- § 2(a)(3): "made to the first person, 18 years of age or older, other than the
defendant, to whom the child ... made a statement about the offense or
extraneous crime, wrong, or act". `history` is every statement the speaker made.
**A choice:** "first" is counted act by act, not once for the whole charge
(`CaseLaw.firstPersonByAct`). A later statement to that same person also
passes. -/
def s2a3 (history : List Statement) (s : Statement) : Bool :=
  counts s &&
    history.any fun u => sameMatter u s && counts u && u.listener == s.listener &&
      history.all fun t => !(sameMatter t s && counts t) || u.time ≤ t.time

/-- § 2(a): "This article applies only to statements that:" (1), (2) and (3). -/
def s2a (punishmentPhase : Bool) (x : Act) (history : List Statement) (s : Statement) : Bool :=
  s2a1 punishmentPhase x && s.describes && s2a2 x s && s2a3 history s

/-- § 2(a-1)(1)–(2): the court "shall admit more than one statement" if each
meets (a) and "describes different conduct by the defendant". Each is paired with
its act. **A choice:** though (a-1) says "shall admit" and names only (a),
admission "under this article" still needs (b) for each, which is `s2b`'s to ask
(`CaseLaw.severalStatementsAndB`). -/
def s2a_1 (punishmentPhase : Bool) (history : List Statement) (offered : List (Act × Statement)) :
    Bool :=
  offered.all (fun (x, s) => s2a punishmentPhase x history s) &&
    (offered.map fun (x, _) => x.id).Nodup

/-- How the statement is put before the court. -/
inductive Conveyance where
  /-- The outcry witness testifies to it. -/
  | witnessTestimony
  /-- A recording or other medium. -/
  | recording
  deriving DecidableEq, Repr

/-- The party's offer. -/
structure Offer where
  proceedingBegins : Day
  /-- (b)(1)(A): the day the adverse party was told of the intention. -/
  intentNotice : Option Day := none
  /-- (b)(1)(B): the day it was given the witness's name. -/
  witnessNamed : Option Day := none
  /-- (b)(1)(C): the day it was given a written summary. -/
  summaryGiven : Option Day := none
  hearingOutsideJury : Bool := true
  /-- Reliable "based on the time, content, and circumstances of the statement". -/
  foundReliable : Bool := true
  testifies : Bool := true
  /-- "available to testify at the proceeding in court or in any other manner
  provided by law" -/
  available : Bool := true
  conveyance : Conveyance := .witnessTestimony
  deriving Repr

/-- (b)(1): "on or before the 14th day before the date the proceeding begins".
**A choice:** counted back with no weekend or holiday roll-over, since §
311.014(b) speaks of a period extended forward (`CaseLaw.noticeDayWeekend`). -/
def noticeDeadline (begins : Day) : Day := begins.minus 14

def sentInTime (begins : Day) (sent : Option Day) : Bool :=
  sent.any fun d => decide (d ≤ noticeDeadline begins)

/-- (b)(1)(A)–(C). -/
def s2b1 (o : Offer) : Bool :=
  sentInTime o.proceedingBegins o.intentNotice && sentInTime o.proceedingBegins o.witnessNamed
    && sentInTime o.proceedingBegins o.summaryGiven

/-- (b)(2). -/
def s2b2 (o : Offer) : Bool := o.hearingOutsideJury && o.foundReliable

/-- (b)(3). -/
def s2b3 (o : Offer) : Bool := o.testifies || o.available

/-- § 2(b): the statement "is not inadmissible because of the hearsay rule". Only
through the witness's testimony (`CaseLaw.recordingAsOutcry_ruling`). Nothing
is said of other objections. -/
def s2b (meetsA : Bool) (o : Offer) : Bool :=
  meetsA && s2b1 o && s2b2 o && s2b3 o && o.conveyance == .witnessTestimony

private def kid : Person := { age := 9 }
private def theAct : Act := { id := 1, charge := ⟨.s2111, .completed⟩, victimId := 7, victim := kid }
/-- A friend, then the mother, then an interviewer; and the mother again. -/
private def told : List Statement :=
  [{ time := 1, speaker := 7, listener := 10, listenerAge := 10, about := 1 },
   { time := 2, speaker := 7, listener := 11, listenerAge := 35, about := 1 },
   { time := 3, speaker := 7, listener := 12, listenerAge := 40, about := 1 },
   { time := 4, speaker := 7, listener := 11, listenerAge := 35, about := 1 }]
private def offer : Offer :=
  { proceedingBegins := date 2026 3 16, intentNotice := some (date 2026 3 2),
    witnessNamed := some (date 2026 3 2), summaryGiven := some (date 2026 2 20) }

#guard s3 { age := 40, condition := some .intellectual } && !s3 { age := 40 }
#guard protected_ kid && !protected_ { age := 18 } && protected_ { age := 70, unableToProtectSelf := true }
#guard s1Listed ⟨.sexualAssault true, .attempt⟩ && !s1Listed ⟨.sexualAssault true, .conspiracy⟩
#guard s1Offense (.continuousTrafficking [2, 6]) && !s1Offense (.continuousTrafficking [1]) && !s1Offense .murder
#guard s1 theAct.charge kid && !s1 theAct.charge { age := 30 }
#guard s2a1 false theAct && !s2a1 false { theAct with alleged := false, otherwiseAdmissible := true }
#guard s2a1 true { theAct with alleged := false, otherwiseAdmissible := true }
#guard s2a2 theAct { time := 1, speaker := 7, listener := 11, listenerAge := 35, about := 1 }
#guard !s2a2 { theAct with victim := { age := 30 } }
  { time := 1, speaker := 7, listener := 11, listenerAge := 35, about := 1 }
#guard (told.map (s2a3 told)) = [false, true, false, true]
#guard (told.map (s2a false theAct told)) = [false, true, false, true]
#guard sameMatter told[0]! told[1]! && !counts told[0]!
#guard noticeDeadline (date 2026 3 16) = date 2026 3 2
#guard sentInTime (date 2026 3 16) (some (date 2026 3 2)) && !sentInTime (date 2026 3 16) (some (date 2026 3 3))
#guard s2b1 offer && !s2b1 { offer with summaryGiven := none }
#guard s2b2 offer && !s2b2 { offer with hearingOutsideJury := false }
#guard s2b3 { offer with testifies := false } && !s2b3 { offer with testifies := false, available := false }
#guard s2b true offer && !s2b true { offer with conveyance := .recording }
-- A second act first told to the interviewer makes the interviewer its outcry witness.
private def second : Act := { theAct with id := 2 }
private def toldTwo : List Statement :=
  told ++ [{ time := 5, speaker := 7, listener := 12, listenerAge := 40, about := 2 }]
#guard s2a_1 false toldTwo [(theAct, told[1]!), (second, toldTwo[4]!)]
#guard !s2a_1 false toldTwo [(theAct, told[1]!), (theAct, told[3]!)]

/-- **(a-1) against (b).** Two statements that (a-1) says the court shall admit;
offered with no written summary, the hearsay exception of (b) is not met. -/
theorem several_statements_two_answers :
    s2a_1 false toldTwo [(theAct, told[1]!), (second, toldTwo[4]!)] = true ∧
    s2b true { offer with summaryGiven := none } = false := by decide

/-- The defendant is never an outcry witness, and neither is anyone under 18. -/
theorem never_defendant_or_minor (h : List Statement) (s : Statement) (hs : s2a3 h s = true) :
    18 ≤ s.listenerAge ∧ s.toDefendant = false := by
  simp only [s2a3, counts, Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true'] at hs
  exact ⟨hs.1.1.1, hs.1.1.2⟩

/-- Before punishment, only statements about the alleged offense. -/
theorem guilt_phase_alleged_only (x : Act) (h : s2a1 false x = true) : x.alleged = true := by
  simpa [s2a1] using h

/-- A recording is never made admissible by this article. -/
theorem recording_never (m : Bool) (o : Offer) (h : o.conveyance = .recording) : s2b m o = false := by
  simp [s2b, h]

/-- Notice on the 13th day before is late whatever else is done. -/
theorem late_notice_fails (m : Bool) (o : Offer)
    (h : o.intentNotice = some (o.proceedingBegins.minus 13)) (hd : 14 ≤ o.proceedingBegins.n) :
    s2b m o = false := by
  have : ¬ o.proceedingBegins.minus 13 ≤ noticeDeadline o.proceedingBegins := by
    simp only [noticeDeadline, Day.le_def, Day.minus]; omega
  simp [s2b, s2b1, sentInTime, h, this]

end Outcry

/-! ## Art. 38.37: other offenses and acts -/

namespace Extraneous

/-- H.B. 1778 § 4.08: its changes to chapter 38 "apply to a criminal proceeding
that commences on or after September 1, 2025". For an earlier one this block
does not state art. 38.37 § 1 or art. 38.072. -/
def hb1778Governs (proceedingCommenced : Day) : Bool := date 2025 9 1 ≤ proceedingCommenced

/-- § 1(a)(1)–(13): the offense, "or an attempt or conspiracy" to commit it;
chapters 21 and 22 generally only "if committed against a child younger than 18
years of age". -/
def s1a (c : Charge) (victimAge : Nat) : Bool :=
  (match c.provision with
    | .s2102 | .s2111 | .s2115 | .s2116 | .s21165 | .s2118 | .s2119 => true        -- (1)–(7)
    | .prohibitedSexualConduct | .sexualPerformance => true                        -- (8), (9)
    | .trafficking _ | .continuousTrafficking _ | .compellingProstitution _ => true -- (10)–(12)
    | _ => false)
  || (victimAge < 18 && (chapter21 c.provision || chapter22 c.provision))           -- (13)

/-- The "relevant matters" of § 1(b), which names two and says "including". -/
inductive Matter where
  | stateOfMind
  /-- "the previous and subsequent relationship between the defendant and the
  victim" -/
  | relationship
  | otherRelevant
  deriving DecidableEq, Repr

/-- Another crime, wrong or act offered under § 1. -/
structure Other where
  byDefendant : Bool := true
  /-- "against the victim of the alleged offense" -/
  againstSameVictim : Bool := true
  /-- The relevant matters it bears on (a finding). -/
  bearsOn : List Matter := [.relationship]
  deriving Repr

/-- § 1(b): "Notwithstanding Rules 404 and 405 ... shall be admitted for its
bearing on relevant matters". -/
def s1b (c : Charge) (victimAge : Nat) (x : Other) : Bool :=
  s1a c victimAge && x.byDefendant && x.againstSameVictim && !x.bearsOn.isEmpty

/-- § 1(c): an instruction is due if the court "admits evidence under this
section and on request by either party". **A choice:** "this section" is Section
1 only (`CaseLaw.instructionForSection2`). -/
def s1cDue (admittedUnderSection1 requested : Bool) : Bool := admittedUnderSection1 && requested

/-- § 1(c)(1)–(2): "orally at the time the evidence is admitted; and ... in
writing on conclusion of the presentation of evidence". -/
def s1cMet (due oralAtAdmission writtenAtClose : Bool) : Bool :=
  !due || (oralAtAdmission && writtenAtClose)

/-- § 2(a)(1)(A)–(H) and (2): the offenses for which, and of which, § 2 speaks,
"or an attempt or conspiracy". -/
def s2a (c : Charge) : Bool :=
  match c.provision with
  | .trafficking n => 5 ≤ n && n ≤ 8                                          -- (A)
  | .s2102 | .s2111 => true                                                   -- (B), (C)
  | .sexualAssault child | .aggravatedSexualAssault child => child            -- (D), (E)
  | .onlineSolicitation | .sexualPerformance | .childPornography => true      -- (F)–(H)
  | _ => false

/-- What the trial judge has done. § 2-a -/
structure Gate where
  /-- Determined the evidence likely to be admitted "will be adequate to support a
  finding by the jury that the defendant committed the separate offense beyond a
  reasonable doubt". -/
  adequateForBeyondReasonableDoubt : Bool
  /-- Conducted "a hearing out of the presence of the jury for that purpose". -/
  hearingOutsideJury : Bool
  deriving DecidableEq, Repr

/-- § 2-a(1)–(2), both before the evidence is introduced. -/
def s2_a (g : Gate) : Bool := g.adequateForBeyondReasonableDoubt && g.hearingOutsideJury

/-- § 2(b), "subject to Section 2-a": a separate offense described by (a) "may be
admitted in the trial of an alleged offense described by" (a), "for any bearing
the evidence has", character and conformity included. Permitted, not required;
any victim. -/
def s2bPermits (tried separate : Charge) (g : Gate) : Bool := s2a tried && s2a separate && s2_a g

/-- § 3: notice of "evidence described by Section 1 or 2" that the State means "to
introduce in the case in chief". -/
def s3Required (describedBySection1or2 inCaseInChief : Bool) : Bool :=
  describedBySection1or2 && inCaseInChief

/-- § 3: "not later than the 30th day before the date of the defendant's trial".
**A choice:** no weekend roll-over, as in `Outcry.noticeDeadline`
(`CaseLaw.noticeDayWeekend`). -/
def s3Deadline (trial : Day) : Day := trial.minus 30

def s3Met (required : Bool) (noticeDay : Option Day) (trial : Day) : Bool :=
  !required || noticeDay.any fun d => decide (d ≤ s3Deadline trial)

/-- § 4: "This article does not limit the admissibility of evidence of extraneous
crimes, wrongs, or acts under any other applicable law." So it comes in under
the article or under other law. **A choice:** evidence offered under other law
needs no § 2-a hearing (`CaseLaw.otherLawSkipsHearing`). Notice under § 3 is a
separate duty; what a late one costs is not said (`CaseLaw.lateNotice`). -/
def s4 (underArticle underOtherLaw : Bool) : Bool := underArticle || underOtherLaw

private def indecency : Charge := ⟨.s2111, .completed⟩
private def burglary : Charge := ⟨.other, .completed⟩

#guard hb1778Governs (date 2025 9 1) && !hb1778Governs (date 2025 8 31)
#guard s1a ⟨.s2111, .conspiracy⟩ 30 && s1a ⟨.aggravatedAssault, .completed⟩ 17
#guard !s1a ⟨.aggravatedAssault, .completed⟩ 18 && !s1a burglary 10
#guard s1b indecency 10 {} && !s1b indecency 10 { againstSameVictim := false }
#guard !s1b indecency 10 { bearsOn := [] }
#guard s1cDue true true && !s1cDue true false
#guard s1cMet false false false && !s1cMet true true false
#guard s2a ⟨.sexualAssault true, .attempt⟩ && !s2a ⟨.sexualAssault false, .completed⟩
#guard s2a ⟨.trafficking 5, .completed⟩ && !s2a ⟨.trafficking 3, .completed⟩
#guard s2_a ⟨true, true⟩ && !s2_a ⟨true, false⟩
#guard s2bPermits indecency ⟨.childPornography, .completed⟩ ⟨true, true⟩
#guard !s2bPermits indecency burglary ⟨true, true⟩
#guard s3Required true true && !s3Required true false
#guard s3Deadline (date 2026 4 6) = date 2026 3 7
#guard s3Met true (some (date 2026 3 7)) (date 2026 4 6) && !s3Met true (some (date 2026 3 9)) (date 2026 4 6)
#guard s4 false true && !s4 false false

/-- **§ 2 reaches offenses § 1 does not**: online solicitation and possession of
child pornography are in § 2(a) and in neither list of § 1(a). -/
theorem section2_not_within_section1 :
    s2a ⟨.onlineSolicitation, .completed⟩ = true ∧ s1a ⟨.onlineSolicitation, .completed⟩ 10 = false ∧
    s2a ⟨.childPornography, .completed⟩ = true ∧ s1a ⟨.childPornography, .completed⟩ 10 = false := by
  decide

/-- Continuous trafficking is in § 1 and not in § 2. -/
theorem section1_not_within_section2 :
    s1a ⟨.continuousTrafficking [7], .completed⟩ 10 = true ∧
    s2a ⟨.continuousTrafficking [7], .completed⟩ = false := by decide

/-- Nothing comes in under § 2 without both steps of § 2-a. -/
theorem no_hearing_no_section2 (t s : Charge) (g : Gate) (h : g.hearingOutsideJury = false) :
    s2bPermits t s g = false := by
  simp [s2bPermits, s2_a, h]

/-- § 4: the article never keeps out what other law lets in. -/
theorem other_law_untouched (u : Bool) : s4 u true = true := by simp [s4]

/-- **§ 2-a against § 4.** The same separate offense, with no hearing: § 2 will
not admit it, and other law (Rule 404(b), say) still may. -/
theorem section4_goes_around_the_hearing :
    s2bPermits indecency indecency ⟨true, false⟩ = false ∧
    s4 (s2bPermits indecency indecency ⟨true, false⟩) true = true := by decide

end Extraneous

/-! ## Citations -/

def cites : List (Code × String) :=
  [(.CR, "38.07"), (.CR, "38.071"), (.CR, "38.072"), (.CR, "38.37"),
   (.PE, "15.01"), (.PE, "20A.02"), (.PE, "20A.03"), (.PE, "21.02"), (.PE, "22.011"),
   (.PE, "22.021"), (.PE, "22.04"), (.PE, "43.05"),
   (.GV, "311.002"), (.GV, "311.014"), (.GV, "311.024")]

#guard citesExist cites

/-! ## Across the four lists -/

/-- The four articles do not share a list. An attempted sexual assault of a child
is within arts. 38.072 and 38.37 and outside art. 38.07; murder of which a child
is a witness is within art. 38.071 alone. -/
theorem lists_differ :
    let attempted : Charge := ⟨.sexualAssault true, .attempt⟩
    let murder : Charge := ⟨.murder, .completed⟩
    Corroboration.listed attempted = false ∧ Outcry.s1Listed attempted = true ∧
    Extraneous.s1a attempted 10 = true ∧ ChildTestimony.s1Offense attempted = false ∧
    ChildTestimony.s1Offense murder = true ∧ Corroboration.listed murder = false ∧
    Outcry.s1Listed murder = false ∧ Extraneous.s1a murder 10 = false := by
  decide

/-! ## Questions only case law can settle -/

namespace CaseLaw

def corroborationWithoutOutcry : OpenQuestion where
  sections := [(.CR, "38.07")]
  question := "Art. 38.07(a) says when a conviction is supportable on uncorroborated testimony, \
    not when it is not. For a listed offense with no timely outcry and no exception under (b), \
    does the victim's testimony alone support the conviction?"
  assumed := "No: corroboration is needed (`Corroboration.support`)."

def corroborationWithoutOutcry_ruling : Ruling corroborationWithoutOutcry where
  citation := "Scoggan v. State, 799 S.W.2d 679, 680-83 (Tex. Crim. App. 1990)"
  opinion := 2381195
  court := .highest
  words := "Article 38.07 allows a conviction for a sexual offense to rest on the uncorroborated \
    testimony of the victim only if there is evidence that she made an outcry to ... some person \
    other than the defendant within six months of the offense. ... Since corroboration or outcry \
    requirements were not met in this case, the evidence is insufficient to support appellant’s \
    conviction."
  holding := "With neither outcry in time, an exception, nor corroboration, the evidence is \
    insufficient."
  changed := false
  currency := "Decided under the text with six months and one exception, for a victim under 14. \
    Later amendments lengthened the time to one year, widened the exceptions and added \
    offenses; the condition itself reads the same."

def outcryYearWeekend : OpenQuestion where
  sections := [(.CR, "38.07"), (.GV, "311.014")]
  question := "When the year of art. 38.07(a) ends on a Saturday, Sunday or legal holiday, does \
    Gov't Code § 311.014(b) let the victim inform someone on the next business day?"
  assumed := "Yes (`Corroboration.deadline`, `outcry_weekend_two_answers`)."

theorem outcryYearWeekend_settled : Settled outcryYearWeekend := sorry

def closedCircuitOutsideArticle : OpenQuestion where
  sections := [(.CR, "38.071")]
  question := "When art. 38.071 § 1 is not met (a child of 13, say), does the article forbid \
    taking the child's testimony by closed circuit television?"
  assumed := "No: the article is silent there (`ChildTestimony.reach`)."

def closedCircuitOutsideArticle_ruling : Ruling closedCircuitOutsideArticle where
  citation := "Marx v. State, 987 S.W.2d 577, 582-83 (Tex. Crim. App. 1999)"
  opinion := 1533215
  court := .highest
  words := "the article, read literally, does not apply to the testimony of a witness in \
    circumstances not specified in section one, nor does the article, read literally, prohibit \
    the use of special testimonial procedures in circumstances not specified in section one. ... \
    We hold, therefore, that Article 38.071 did not prohibit the admission of the closed circuit \
    television testimony of B.J. and J.M."
  holding := "Art. 38.071 prescribes one procedure for defined circumstances and does not \
    forbid others outside them; the constitution still governs those."
  changed := false
  currency := "§ 1 was rewritten in 2001 (younger than 13; a hearing or proceeding) and its list \
    added to in 2007, 2011 and 2021. It still begins \"This article applies only to\", the words \
    the holding rests on."

def nonVictimChild : OpenQuestion where
  sections := [(.CR, "38.071"), (.GV, "311.024")]
  question := "Does art. 38.071 reach a child witness who is not the victim? The heading says \
    \"victim\"; § 1 since 2001 does not."
  assumed := "Yes (`ChildTestimony.s1`)."

def nonVictimChild_statute : StatuteAnswer nonVictimChild where
  citation := "Tex. Code Crim. Proc. art. 38.071, § 1"
  code := .CR
  sect := "38.071"
  words := "This article applies only to a hearing or proceeding in which the court determines that a \
    child younger than 13 years of age would be unavailable to testify in the presence of the \
    defendant about an offense defined by any of the following sections of the Penal Code"
  holding := "The article reaches a child witness who is not the victim. § 1 asks only for testimony \
    'about' a listed offense. The former limit to the testimony of the child the offense was \
    committed against (see Marx v. State, 987 S.W.2d 577 (Tex. Crim. App. 1999)) was removed \
    in 2001, and the unchanged heading does not restore it (Gov't Code § 311.024)."
  changed := false

def ageWhenDetermined : OpenQuestion where
  sections := [(.CR, "38.071")]
  question := "Is the child of art. 38.071 § 1 \"younger than 13\" at the determination of \
    unavailability, or is it enough to have been so at the offense?"
  assumed := "At the determination (`ChildTestimony.Proceeding.childAge`)."

def ageWhenDetermined_statute : StatuteAnswer ageWhenDetermined where
  citation := "Tex. Code Crim. Proc. art. 38.071, § 1"
  code := .CR
  sect := "38.071"
  words := "in which the court determines that a child younger than 13 years of age would be \
    unavailable to testify in the presence of the defendant"
  holding := "The child must be younger than 13 when the court determines unavailability. The words \
    describe the person who \"would be unavailable to testify\" as a child younger than 13, \
    and § 1 says nothing about age at the offense."
  changed := false

def beforeWhichCharge : OpenQuestion where
  sections := [(.CR, "38.071")]
  question := "For a recording made after a complaint and before the indictment, was it made \
    \"before the indictment is returned or the complaint has been filed\"?"
  assumed := "No: it must precede both (`ChildTestimony.beforeCharge`, \
    `before_charge_two_answers`)."

theorem beforeWhichCharge_settled : Settled beforeWhichCharge := sorry

def deniedRequest : OpenQuestion where
  sections := [(.CR, "38.071")]
  question := "Does § 2(c) keep out the first recording when interrogatories were requested but \
    the court did not approve them?"
  assumed := "Yes: it was requested (`ChildTestimony.unanswered_request_bars`)."

theorem deniedRequest_settled : Settled deniedRequest := sorry

def substantialFailure : OpenQuestion where
  sections := [(.CR, "38.071")]
  question := "May a requirement of § 5(a) that was not met at all (a peace officer present, \
    say) be found \"substantially satisfied\"?"
  assumed := "The court's finding controls (`ChildTestimony.s5aFinding`)."

theorem substantialFailure_settled : Settled substantialFailure := sorry

def stateElection : OpenQuestion where
  sections := [(.CR, "38.071")]
  question := "§ 5(a) lets the defense move to admit a recording; § 13 has the State choose \
    between §§ 2 and 5. May the defense use § 5 after the State chose § 2?"
  assumed := "No (`ChildTestimony.defense_motion_after_state_elects_section2`)."

theorem stateElection_settled : Settled stateElection := sorry

def unavailabilityStandard : OpenQuestion where
  sections := [(.CR, "38.071")]
  question := "May a child be found unavailable without a finding that unavailability is more \
    likely than not for a cause in § 8(a)(1) or (2)?"
  assumed := "The text only makes it a factor to consider (`ChildTestimony.s8aGround`)."

theorem unavailabilityStandard_settled : Settled unavailabilityStandard := sorry

def recordingAsOutcry : OpenQuestion where
  sections := [(.CR, "38.072")]
  question := "Does art. 38.072 let in a recording of the child's own statement, or only the \
    outcry witness's testimony about it?"
  assumed := "Only the witness's testimony (`Outcry.s2b`, `recording_never`)."

def recordingAsOutcry_ruling : Ruling recordingAsOutcry where
  citation := "Bays v. State, 396 S.W.3d 580, 584 (Tex. Crim. App. 2013)"
  opinion := 9812252
  court := .highest
  words := "We conclude that the statutory hearsay exception for outcry evidence applies only \
    when the child’s statements are conveyed through the testimony of the properly designated \
    outcry witness."
  holding := "A child's videotaped statement is not admissible under art. 38.072."
  changed := false
  currency := "Amended in 2023 and 2025 as to the offenses, ages, disability and several \
    statements; § 2(b)'s offer \"through\" a witness is unchanged."

def generalAllusion : OpenQuestion where
  sections := [(.CR, "38.072")]
  question := "Is a bare allusion (something happened) \"a statement about the offense\", so that \
    its hearer is the first person of § 2(a)(3)?"
  assumed := "No: the statement must describe the act (`Outcry.counts`)."

def generalAllusion_ruling : Ruling generalAllusion where
  citation := "Garcia v. State, 792 S.W.2d 88, 91 (Tex. Crim. App. 1990)"
  opinion := 1618977
  court := .highest
  words := "the outcry witness must be the first person, 18 years old or older, to whom the child \
    makes a statement that in some discernible manner describes the alleged offense. We \
    believe that the statement must be more than words which give a general allusion that \
    something in the area of child abuse was going on"
  holding := "No. A bare allusion is not a statement about the offense. The outcry witness is the first \
    adult to whom the child describes the alleged offense in some discernible manner."
  changed := false
  currency := "Art. 38.072 was amended in 1995, 2009, 2011, 2023 and 2025 (offenses, ages, disability, \
    several statements). The phrase on the first person to whom a statement about the offense \
    was made remains."

def firstPersonByAct : OpenQuestion where
  sections := [(.CR, "38.072")]
  question := "Is \"the first person\" of § 2(a)(3) found once for the charged offense, or \
    separately for each act first described to a different adult?"
  assumed := "Act by act (`Outcry.s2a3`, `Outcry.s2a_1`)."

theorem firstPersonByAct_settled : Settled firstPersonByAct := sorry

def severalStatementsAndB : OpenQuestion where
  sections := [(.CR, "38.072")]
  question := "§ 2(a-1) says the court \"shall admit\" several statements that meet \
    Subsection (a). Must each also satisfy the notice, reliability and availability conditions \
    of § 2(b) to be admitted over a hearsay objection?"
  assumed := "Yes (`Outcry.s2a_1`, `several_statements_two_answers`)."

theorem severalStatementsAndB_settled : Settled severalStatementsAndB := sorry

def statementAfterEighteen : OpenQuestion where
  sections := [(.CR, "38.072")]
  question := "Must the statement be made while the speaker is still a child under 18?"
  assumed := "No: the age that counts is the age at the offense (`Outcry.s2a2`)."

theorem statementAfterEighteen_settled : Settled statementAfterEighteen := sorry

def noticeDayWeekend : OpenQuestion where
  sections := [(.CR, "38.072"), (.CR, "38.37"), (.GV, "311.014")]
  question := "When the 14th day before a proceeding (art. 38.072) or the 30th day before trial \
    (art. 38.37 § 3) is a Saturday, Sunday or legal holiday, does the last day for notice move?"
  assumed := "It does not move (`Outcry.noticeDeadline`, `Extraneous.s3Deadline`)."

theorem noticeDayWeekend_settled : Settled noticeDayWeekend := sorry

def instructionForSection2 : OpenQuestion where
  sections := [(.CR, "38.37")]
  question := "Is the limiting instruction of § 1(c) (\"under this section\") also due for \
    evidence admitted under Section 2?"
  assumed := "No: only under Section 1 (`Extraneous.s1cDue`)."

def instructionForSection2_statute : StatuteAnswer instructionForSection2 where
  citation := "Tex. Code Crim. Proc. art. 38.37, § 1(c)"
  code := .CR
  sect := "38.37"
  words := "If a court admits evidence under this section and on request by either party, the court \
    shall provide to the jury a limiting instruction"
  holding := "No. § 1(c) applies when a court admits evidence \"under this section\", which is Section \
    1; Section 2 is a separate section with no like provision. This does not decide what other \
    law, such as Rule of Evidence 105, requires for evidence admitted under Section 2."
  changed := false

def otherLawSkipsHearing : OpenQuestion where
  sections := [(.CR, "38.37")]
  question := "§ 2-a governs evidence \"described by Section 2\" and § 4 saves other law. Does a \
    separate child sexual offense offered under Rule 404(b) need the § 2-a hearing?"
  assumed := "No (`Extraneous.section4_goes_around_the_hearing`)."

theorem otherLawSkipsHearing_settled : Settled otherLawSkipsHearing := sorry

def lateNotice : OpenQuestion where
  sections := [(.CR, "38.37")]
  question := "§ 3 requires notice and states no consequence. Does late notice make the evidence \
    inadmissible?"
  assumed := "No effect on admissibility is computed: `Extraneous.s3Met` is apart from \
    `s1b`, `s2bPermits` and `s4`."

theorem lateNotice_settled : Settled lateNotice := sorry

end CaseLaw

end TxLaw.Rules.CR.AbuseCaseEvidence
