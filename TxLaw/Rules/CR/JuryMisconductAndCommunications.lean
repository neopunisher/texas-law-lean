import TxLaw.Rules.Core

/-!
# Code of Criminal Procedure arts. 35.261, 36.16, 36.22, 36.27, 36.28: race-based strikes, the final charge, contact with the jury

Written from the official text as downloaded (current through the 89th
Legislature, 2025).

**Modelled.**
* art. 35.261(a)–(b): when the defendant may ask for a new array, the three
  findings on which the motion is granted, the shift of the burden, and (b)'s
  command to call a new array;
* art. 36.16: objections to changes in the main charge, the final reading,
  preservation of earlier objections, further charges after the argument begins,
  and review of a failure to give time to examine;
* art. 36.22: who may be with a deliberating jury and who may converse with a
  juror, with the contempt punishment of art. 36.23;
* art. 36.27: how the jury communicates with the court, how the court answers,
  the reading in open court and the record in felony cases;
* art. 36.28: when testimony is read back or the witness recalled, and what may
  be repeated.

**A choice on race** (open, `CaseLaw.defendantRaceBars`): (a)'s command to grant
the motion asks that the defendant be "a member of an identifiable racial group";
the new array computed here follows (b), which asks nothing about the defendant.

**Case law followed** (see `namespace CaseLaw`): an erroneous charge may be
corrected after the argument begins, before verdict (*Smith*); injury is
presumed, and may be rebutted, when a juror converses with an unauthorized person (*Alba*); a
complaint under art. 36.22 is forfeited without a timely objection (*Trinidad*);
a bare request for testimony shows no disagreement (*DeGraff*).

**Not modelled.** The state and federal constitutional rules on strikes
(*Batson*, its extension to the defendant's strikes and to sex and ethnicity):
art. 35.261 speaks only of race and of "the attorney representing the state".
Strikes before 31 August 1987, when art. 35.261 took effect (Acts 1987, ch.
751). How a court judges a prima facie case, neutrality or pretext: they are
findings here. Remedies other than a new array (agreed reinstatement of a
struck juror). Art. 36.15's manner of objecting, which
`TxLaw.Rules.CR.JuryChargeAndPunishment.preserves` reads, and art. 36.19's harm
rule for art. 36.16 (`s3619` there). Harm on appeal from a violation of arts.
36.27 or 36.28. Replacing jurors with alternates (arts. 33.011(b), 36.29).
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CR.JuryMisconductAndCommunications

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CR, "33.011"), (.CR, "35.26"), (.CR, "35.261"), (.CR, "36.15"), (.CR, "36.16"),
   (.CR, "36.19"), (.CR, "36.22"), (.CR, "36.23"), (.CR, "36.27"), (.CR, "36.28")]

#guard citesExist cites

/-! ## 1. Art. 35.261: peremptory challenges based on race -/

/-- The defendant's request, placed in the order of events of jury selection.
The three numbers are positions in that order, not dates: a smaller one happened
first. -/
structure Request where
  /-- The parties "delivered their lists to the clerk under Article 35.26". -/
  listsDelivered : Nat
  /-- The defendant asked the court "to dismiss the array and call a new array";
  `none`: never. -/
  requested : Option Nat
  /-- The court "impanelled the jury"; `none`: not yet. -/
  impanelled : Option Nat
  deriving DecidableEq, Repr

/-- art. 35.261(a): "After the parties have delivered their lists to the clerk
... and before the court has impanelled the jury, the defendant may request".
Both ends are strict. A choice: "impanelled" is the swearing of the jury, and
the request need not also come before the venire is discharged
(`CaseLaw.impanelmentAndDischarge`). -/
def s35261_a_timely (r : Request) : Bool :=
  r.requested.any fun q => r.listsDelivered < q && r.impanelled.all (q < ·)

#guard s35261_a_timely { listsDelivered := 1, requested := some 2, impanelled := some 3 }
#guard s35261_a_timely { listsDelivered := 1, requested := some 2, impanelled := none }
-- Before the lists are in, or after the jury is impanelled, it is not this request.
#guard !s35261_a_timely { listsDelivered := 2, requested := some 1, impanelled := none }
#guard !s35261_a_timely { listsDelivered := 1, requested := some 3, impanelled := some 2 }
#guard !s35261_a_timely { listsDelivered := 1, requested := none, impanelled := none }

/-- What the court determines. -/
structure Determination where
  /-- "the defendant is a member of an identifiable racial group". The words name
  no particular group. Only (a)'s grant asks this; see `newArray`. -/
  defendantInRacialGroup : Bool
  /-- "the attorney representing the state exercised peremptory challenges for
  the purpose of excluding persons from the jury on the basis of their race";
  read as (b)'s "challenged prospective jurors on the basis of race". -/
  stateStruckOnRace : Bool
  /-- "the defendant has offered evidence of relevant facts that tend to show
  that challenges ... were made for reasons based on race". -/
  evidenceTendsToShowRace : Bool
  deriving DecidableEq, Repr

/-- art. 35.261(a), second sentence: "The court shall grant the motion of a
defendant for dismissal of the array if the court determines that" all three
hold. The words as written, including the defendant's membership in a group. -/
def s35261_a_grant (r : Request) (d : Determination) : Bool :=
  s35261_a_timely r && d.defendantInRacialGroup && d.stateStruckOnRace &&
    d.evidenceTendsToShowRace

/-- Where the burden stands. -/
inductive Step where
  /-- No prima facie case: the State need not explain. -/
  | noPrimaFacieCase
  /-- "the burden then shifts to the attorney representing the state to give a
  racially neutral explanation". -/
  | stateMustExplain
  /-- The explanation is given: the court decides whether the defendant has
  established purposeful discrimination. -/
  | courtDecides
  deriving DecidableEq, Repr

/-- art. 35.261(a), third sentence: "If the defendant establishes a prima facie
case, the burden then shifts ..." -/
def s35261_a_burden (primaFacie explanationGiven : Bool) : Step :=
  if !primaFacie then .noPrimaFacieCase
  else if !explanationGiven then .stateMustExplain
  else .courtDecides

/-- art. 35.261(a), last sentence: "The burden of persuasion remains with the
defendant to establish purposeful discrimination." `persuaded`: the court is
persuaded that the discrimination was purposeful. The shift in the burden does
not move this one: a court left in doubt finds no discrimination. -/
def s35261_a_established (primaFacie persuaded : Bool) : Bool := primaFacie && persuaded

#guard s35261_a_burden false false == .noPrimaFacieCase
#guard s35261_a_burden true false == .stateMustExplain
#guard s35261_a_burden true true == .courtDecides
#guard s35261_a_established true true && !s35261_a_established true false

/-- art. 35.261(b): "If the court determines that the attorney representing the
state challenged prospective jurors on the basis of race, the court shall call a
new array in the case." -/
def s35261_b_callsNewArray (d : Determination) : Bool := d.stateStruckOnRace

/-- Whether a new array is called. (a) asks for three findings and (b) for one.
A choice: (b) operates on the request (a) describes, so the request must be
timely (`CaseLaw.newArrayWithoutRequest`). A second choice: once the court finds
the strikes were racial, no finding about the defendant's own group is asked,
though (a)'s grant asks one, because (b) names the one finding only
(`CaseLaw.defendantRaceBars`). -/
def newArray (r : Request) (d : Determination) : Bool :=
  s35261_a_timely r && s35261_b_callsNewArray d

#guard s35261_a_grant ⟨1, some 2, some 3⟩ ⟨true, true, true⟩
#guard !s35261_a_grant ⟨1, some 2, some 3⟩ ⟨false, true, true⟩
#guard s35261_b_callsNewArray ⟨false, true, false⟩
#guard newArray ⟨1, some 2, some 3⟩ ⟨false, true, false⟩
#guard !newArray ⟨1, some 2, some 3⟩ ⟨true, false, true⟩

/-- Every motion (a) requires the court to grant calls a new array. -/
theorem newArray_of_grant (r : Request) (d : Determination)
    (h : s35261_a_grant r d = true) : newArray r d = true := by
  simp only [s35261_a_grant, Bool.and_eq_true] at h
  simp [newArray, s35261_b_callsNewArray, h.1.1.1, h.1.2]

/-- **(a) and (b) give two answers** where the court finds the State struck on
race but not that the defendant is in an identifiable racial group: (a) does not
require the motion granted, (b) requires a new array. -/
theorem s35261_a_and_b_differ :
    ∃ r d, s35261_a_timely r = true ∧ s35261_a_grant r d = false ∧
      s35261_b_callsNewArray d = true :=
  ⟨⟨1, some 2, some 3⟩, ⟨false, true, true⟩, by decide⟩

/-- Once the jury is impanelled the request comes too late for a new array. -/
theorem no_newArray_after_impanelled (r : Request) (d : Determination) (q i : Nat)
    (hq : r.requested = some q) (hi : r.impanelled = some i) (h : i ≤ q) :
    newArray r d = false := by
  have : ¬ q < i := Nat.not_lt.mpr h
  simp [newArray, s35261_a_timely, hq, hi, this]

/-! ## 2. Art. 36.16: the final charge -/

/-- art. 36.16, first sentence: after objections and special charges the judge
"may make such changes in his main charge as he may deem proper, and the
defendant or his counsel shall have the opportunity to present their objections
thereto and in the same manner as is provided in Article 36.15". Whether that
was honoured. -/
def s3616_changesProper (chargeChanged opportunityToObject : Bool) : Bool :=
  !chargeChanged || opportunityToObject

#guard s3616_changesProper false false && s3616_changesProper true true
#guard !s3616_changesProper true false

/-- art. 36.16: "thereupon the judge shall read his charge to the jury as finally
written, together with any special charges given". -/
def s3616_readingProper (readAsFinallyWritten specialChargesGiven specialChargesRead : Bool) :
    Bool :=
  readAsFinallyWritten && (!specialChargesGiven || specialChargesRead)

#guard s3616_readingProper true false false && s3616_readingProper true true true
#guard !s3616_readingProper true true false && !s3616_readingProper false false false

/-- art. 36.16: "no further exception or objection shall be required of the
defendant in order to preserve any objections or exceptions theretofore made."
What was preserved before the final reading stays preserved, repeated or not;
this adds nothing to what was never made. -/
def s3616_stillPreserved (madeBefore _repeatedAfterReading : Bool) : Bool := madeBefore

#guard s3616_stillPreserved true false
#guard !s3616_stillPreserved false true

/-- Why a further charge is given once the argument has begun. -/
inductive FurtherGround where
  /-- "required by the improper argument of counsel". -/
  | improperArgument
  /-- "or the request of the jury". -/
  | juryRequest
  /-- "unless the judge shall, in his discretion, permit the introduction of
  other testimony". -/
  | otherTestimony
  /-- The judge is convinced the charge given is erroneous and corrects it. Not
  in the statute's words (*Smith*). -/
  | correctError
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- art. 36.16, second sentence, the three grounds its words give. -/
def s3616_textGround : FurtherGround → Bool
  | .improperArgument | .juryRequest | .otherTestimony => true
  | .correctError | .other => false

/-- art. 36.16: "After the argument begins no further charge shall be given to
the jury unless ...", as the Court of Criminal Appeals reads it: the court may
also, before verdict, correct an erroneous charge (`CaseLaw.correctionAfterArgument`).
Before the argument begins this sentence forbids nothing. -/
def s3616_furtherChargeAllowed (argumentBegun verdictReturned : Bool) (g : FurtherGround) :
    Bool :=
  !argumentBegun || s3616_textGround g || (g == .correctError && !verdictReturned)

#guard s3616_furtherChargeAllowed false false .other
#guard s3616_furtherChargeAllowed true false .juryRequest
#guard s3616_furtherChargeAllowed true false .correctError
#guard !s3616_furtherChargeAllowed true true .correctError
#guard !s3616_furtherChargeAllowed true false .other

/-- art. 36.16: "in the event of such further charge, the defendant or his
counsel shall have the right to present objections in the same manner as is
prescribed in Article 36.15." -/
def s3616_rightToObject (furtherChargeAfterArgument : Bool) : Bool := furtherChargeAfterArgument

#guard s3616_rightToObject true && !s3616_rightToObject false

/-- The two places art. 36.16 names for review. -/
inductive Forum where
  | trialCourt | appellateCourt
  deriving DecidableEq, Repr

/-- art. 36.16, last sentence: "The failure of the court to give the defendant or
his counsel a reasonable time to examine the charge and specify the ground of
objection shall be subject to review either in the trial court or in the
appellate court." -/
def s3616_reviewable (reasonableTimeGiven : Bool) (_ : Forum) : Bool := !reasonableTimeGiven

#guard s3616_reviewable false .trialCourt && s3616_reviewable false .appellateCourt
#guard !s3616_reviewable true .appellateCourt

/-- After the argument begins, a further charge rests on one of the three grounds
the words give, or on the correction of an error before verdict. -/
theorem further_after_argument (v : Bool) (g : FurtherGround)
    (h : s3616_furtherChargeAllowed true v g = true) :
    g = .improperArgument ∨ g = .juryRequest ∨ g = .otherTestimony ∨
      (g = .correctError ∧ v = false) := by
  cases g <;> cases v <;> simp_all [s3616_furtherChargeAllowed, s3616_textGround]

/-! ## 3. Arts. 36.22 and 36.23: conversing with the jury -/

/-- Who is with, or talking to, a juror. -/
inductive Person where
  /-- A member of the jury. -/
  | juror
  /-- An alternate who has not replaced a juror. -/
  | alternate
  /-- Anyone else, the judge, bailiff, counsel and witnesses included. -/
  | other
  deriving DecidableEq, Repr

/-- art. 36.22, first sentence: "No person shall be permitted to be with a jury
while it is deliberating." True: a violation. No court permission excuses it;
the exception in the next sentence is for conversing only. A choice: the jurors
are the jury, not persons with it, and an alternate who has not replaced one is
a person with it (`CaseLaw.alternateWithJury`). -/
def s3622_presenceForbidden (deliberating : Bool) (who : Person) : Bool :=
  deliberating && who != .juror

#guard s3622_presenceForbidden true .other && s3622_presenceForbidden true .alternate
#guard !s3622_presenceForbidden true .juror && !s3622_presenceForbidden false .other

/-- A conversation with a juror. -/
structure Conversation where
  /-- Who converses with the juror. -/
  withWhom : Person
  /-- "about the case on trial". -/
  aboutCase : Bool
  /-- "in the presence ... of the court". -/
  courtPresent : Bool
  /-- "by the permission of the court". -/
  courtPermitted : Bool
  deriving DecidableEq, Repr

/-- art. 36.22, second sentence: "No person shall be permitted to converse with a
juror about the case on trial except in the presence and by the permission of the
court." Both presence and permission are needed. It is not limited to the time of
deliberation. A choice: fellow jurors are not the "person" meant
(`CaseLaw.fellowJurors`). A second choice: an alternate who has not replaced a
juror is such a person, as in the first sentence, so his talk with a juror about
the case is treated unlike talk between two jurors, although art. 33.011(b) gives
alternates "the same functions, powers, facilities, security, and privileges as
regular jurors" (`CaseLaw.alternateConverses`). -/
def s3622_converseForbidden (c : Conversation) : Bool :=
  c.withWhom != .juror && c.aboutCase && !(c.courtPresent && c.courtPermitted)

#guard s3622_converseForbidden ⟨.other, true, false, true⟩
#guard s3622_converseForbidden ⟨.other, true, true, false⟩
#guard !s3622_converseForbidden ⟨.other, true, true, true⟩
#guard !s3622_converseForbidden ⟨.other, false, false, false⟩
#guard !s3622_converseForbidden ⟨.juror, true, false, false⟩
#guard s3622_converseForbidden ⟨.alternate, true, false, false⟩

/-- Permission alone, or presence alone, does not allow talk about the case. -/
theorem converse_needs_both (c : Conversation) (hw : c.withWhom ≠ .juror)
    (ha : c.aboutCase = true) :
    s3622_converseForbidden c = false ↔ c.courtPresent = true ∧ c.courtPermitted = true := by
  simp [s3622_converseForbidden, hw, ha]

/-- A talk the second sentence allows may still break the first: the court can
permit a conversation, not presence with a deliberating jury. -/
theorem permission_does_not_cure_presence :
    ∃ c : Conversation, s3622_converseForbidden c = false ∧
      s3622_presenceForbidden true c.withWhom = true :=
  ⟨⟨.other, true, true, true⟩, by decide⟩

/-- Whether injury is presumed to stand after an unauthorized conversation about
the case (*Alba*, `CaseLaw.unauthorizedConversationHarm`). The presumption is
rebutted if it is shown that the case was not discussed, or that nothing
prejudicial to the accused was said. -/
def s3622_injuryPresumed (shownCaseNotDiscussed shownNothingPrejudicial : Bool) : Bool :=
  !(shownCaseNotDiscussed || shownNothingPrejudicial)

#guard s3622_injuryPresumed false false
#guard !s3622_injuryPresumed true false && !s3622_injuryPresumed false true

/-- Whether the defendant has forfeited a complaint under art. 36.22
(*Trinidad*, `CaseLaw.violationForfeited`): the breach came to his attention in
time to object on the record, and he did not. -/
def s3622_forfeited (awareInTimeToObject objected : Bool) : Bool :=
  awareInTimeToObject && !objected

#guard s3622_forfeited true false
#guard !s3622_forfeited true true && !s3622_forfeited false false

/-- art. 36.23: "Any juror or other person violating the preceding Article shall
be punished for contempt of court by confinement in jail not to exceed three days
or by fine not to exceed one hundred dollars, or by both". Whether a punishment
is within it; "not to exceed" includes the limit. -/
def s3623_withinLimits (jailDays : Nat) (fine : Cents) : Bool :=
  jailDays ≤ 3 && fine ≤ 100_00

#guard s3623_withinLimits 3 100_00 && s3623_withinLimits 0 50_00
#guard !s3623_withinLimits 4 0 && !s3623_withinLimits 0 100_01

/-! ## 4. Art. 36.27: the jury may communicate with the court -/

/-- art. 36.27, first sentence: "When the jury wishes to communicate with the
court, it shall so notify the sheriff, who shall inform the court thereof." -/
def s3627_noticeProper (sheriffNotified courtInformed : Bool) : Bool :=
  sheriffNotified && courtInformed

#guard s3627_noticeProper true true && !s3627_noticeProper true false

/-- A communication from the jury. -/
structure Communication where
  /-- "relative to the cause". -/
  relativeToCause : Bool
  written : Bool
  preparedByForeman : Bool
  /-- "submitted to the court through the bailiff". -/
  throughBailiff : Bool
  deriving DecidableEq, Repr

/-- art. 36.27: "Any communication relative to the cause must be written,
prepared by the foreman and shall be submitted to the court through the
bailiff." Nothing is asked of a communication about something else. -/
def s3627_communicationProper (c : Communication) : Bool :=
  !c.relativeToCause || (c.written && c.preparedByForeman && c.throughBailiff)

#guard s3627_communicationProper ⟨true, true, true, true⟩
#guard !s3627_communicationProper ⟨true, false, true, true⟩
#guard !s3627_communicationProper ⟨true, true, false, true⟩
#guard s3627_communicationProper ⟨false, false, false, false⟩

/-- What the court did before giving its answer to the jury. -/
structure Answer where
  inWriting : Bool
  /-- "shall use reasonable diligence to secure the presence of the defendant and
  his counsel". -/
  reasonableDiligence : Bool
  defendantSecured : Bool
  counselSecured : Bool
  /-- "shall first submit the question". -/
  questionSubmitted : Bool
  /-- "and also submit his answer to the same to the defendant or his counsel". -/
  answerSubmitted : Bool
  /-- "or objections and exceptions, in the same manner as any other written
  instructions are submitted". -/
  chanceToObject : Bool
  deriving DecidableEq, Repr

/-- art. 36.27: "but if he is unable to secure the presence of the defendant and
his counsel, then he shall proceed to answer the same as he deems proper."
Being unable presupposes the diligence the sentence requires. A choice: the
court is "unable" only if it can secure neither; if either is there, the answer
goes to that one first, since the text submits it "to the defendant or his
counsel" (`CaseLaw.oneOfDefendantOrCounsel`). -/
def s3627_unableToSecure (a : Answer) : Bool :=
  a.reasonableDiligence && !a.defendantSecured && !a.counselSecured

/-- art. 36.27: "shall use reasonable diligence to secure the presence of the
defendant and his counsel". Diligence is the means to their presence, so none is
asked about once the court has both; with either one missing it is. -/
def s3627_diligenceMet (a : Answer) : Bool :=
  a.reasonableDiligence || (a.defendantSecured && a.counselSecured)

#guard s3627_diligenceMet ⟨true, false, true, true, true, true, true⟩
#guard !s3627_diligenceMet ⟨true, false, true, false, true, true, true⟩

/-- art. 36.27, third sentence: "The court shall answer any such communication in
writing, and before giving such answer to the jury shall ..." For a
communication "relative to the cause". A choice: "as he deems proper" does not
excuse the writing (`CaseLaw.writingWhenAbsent`). -/
def s3627_answerProper (a : Answer) : Bool :=
  a.inWriting && s3627_diligenceMet a &&
    (s3627_unableToSecure a || (a.questionSubmitted && a.answerSubmitted && a.chanceToObject))

#guard s3627_answerProper ⟨true, true, true, true, true, true, true⟩
#guard s3627_answerProper ⟨true, true, false, false, false, false, false⟩
#guard !s3627_answerProper ⟨true, false, false, false, false, false, false⟩
#guard !s3627_answerProper ⟨true, true, false, true, false, false, false⟩
#guard !s3627_answerProper ⟨false, true, true, true, true, true, true⟩
#guard !s3627_answerProper ⟨true, true, true, true, true, true, false⟩
-- Both already there: no search was needed. One missing: the diligence is owed.
#guard s3627_answerProper ⟨true, false, true, true, true, true, true⟩
#guard !s3627_answerProper ⟨true, false, true, false, true, true, true⟩
#guard !s3627_answerProper ⟨true, false, false, true, true, true, true⟩

/-- art. 36.27: "The written instruction or answer to the communication shall be
read in open court unless expressly waived by the defendant." Only an express
waiver by the defendant excuses the reading, and nothing about the defendant's
absence does. -/
def s3627_readingProper (readInOpenCourt defendantExpresslyWaived : Bool) : Bool :=
  readInOpenCourt || defendantExpresslyWaived

#guard s3627_readingProper true false && s3627_readingProper false true
#guard !s3627_readingProper false false

/-- art. 36.27, last paragraph: "All such proceedings in felony cases shall be a
part of the record and recorded by the court reporter." -/
def s3627_mustBeRecorded (grade : Grade) : Bool := grade.isFelony

#guard s3627_mustBeRecorded .stateJail && s3627_mustBeRecorded .capital
#guard !s3627_mustBeRecorded .classA

/-- However the court came to answer, even with neither the defendant nor counsel
secured, a proper answer is written and the diligence requirement is met. -/
theorem written_even_when_absent (a : Answer) (h : s3627_answerProper a = true) :
    a.inWriting = true ∧ s3627_diligenceMet a = true := by
  simp only [s3627_answerProper, Bool.and_eq_true] at h
  exact h.1

/-- With the defendant or counsel secured, a proper answer was first shown to
them with a chance to object. -/
theorem submitted_when_either_present (a : Answer) (h : s3627_answerProper a = true)
    (hp : a.defendantSecured = true ∨ a.counselSecured = true) :
    a.questionSubmitted = true ∧ a.answerSubmitted = true ∧ a.chanceToObject = true := by
  have hu : s3627_unableToSecure a = false := by
    rcases hp with hp | hp <;> simp [s3627_unableToSecure, hp]
  simp only [s3627_answerProper, hu, Bool.false_or, Bool.and_eq_true] at h
  exact ⟨h.2.1.1, h.2.1.2, h.2.2⟩

/-! ## 5. Art. 36.28: re-examining a witness or reading testimony -/

/-- What the jury's application shows about disagreement. -/
inductive JuryNote where
  /-- Asks for testimony and no more. -/
  | bareRequest
  /-- Does not say the jurors disagree, but the court may reasonably infer it. -/
  | impliesDisagreement
  | statesDisagreement
  deriving DecidableEq, Repr

/-- art. 36.28: "if the jury disagree as to the statement of any witness". A bare
request does not show it (*DeGraff*, `CaseLaw.bareRequestShowsDisagreement`). -/
def s3628_disagreementShown (n : JuryNote) : Bool := n != .bareRequest

#guard !s3628_disagreementShown .bareRequest
#guard s3628_disagreementShown .impliesDisagreement && s3628_disagreementShown .statesDisagreement

/-- The trial and the application. -/
structure Application where
  /-- "In the trial of a criminal case in a court of record". -/
  courtOfRecord : Bool
  /-- "upon applying to the court"; `none`: the jury did not apply. -/
  note : Option JuryNote
  /-- There is a court reporter. -/
  hasReporter : Bool
  /-- The reporter's notes "can" be read to the jury. -/
  notesReadable : Bool
  deriving DecidableEq, Repr

/-- What the article opens to the jury. -/
inductive Means where
  | nothing
  /-- The jury "may ... have read to them from the court reporter's notes". -/
  | readNotes
  /-- "the court may cause such witness to be again brought upon the stand":
  the court's discretion. -/
  | courtMayRecall
  deriving DecidableEq, Repr

/-- art. 36.28. The witness is recalled only "if there be no such reporter, or if
his notes cannot be read to the jury". -/
def s3628_means (a : Application) : Means :=
  if a.courtOfRecord && a.note.any s3628_disagreementShown then
    if a.hasReporter && a.notesReadable then .readNotes else .courtMayRecall
  else .nothing

#guard s3628_means ⟨true, some .statesDisagreement, true, true⟩ == .readNotes
#guard s3628_means ⟨true, some .statesDisagreement, false, false⟩ == .courtMayRecall
#guard s3628_means ⟨true, some .impliesDisagreement, true, false⟩ == .courtMayRecall
#guard s3628_means ⟨true, some .bareRequest, true, true⟩ == .nothing
#guard s3628_means ⟨true, none, true, true⟩ == .nothing
#guard s3628_means ⟨false, some .statesDisagreement, true, true⟩ == .nothing

/-- A passage of testimony given back to the jury. -/
structure Passage where
  /-- It is the testimony of the witness whose statement is disputed. -/
  ofDisputedWitness : Bool
  /-- It is on "the particular point in dispute". -/
  onPointInDispute : Bool
  deriving DecidableEq, Repr

/-- art. 36.28: "that part of such witness testimony or the particular point in
dispute, and no other". -/
def s3628_readingConfined (read : List Passage) : Bool :=
  read.all fun p => p.ofDisputedWitness && p.onPointInDispute

#guard s3628_readingConfined [⟨true, true⟩, ⟨true, true⟩]
#guard !s3628_readingConfined [⟨true, true⟩, ⟨true, false⟩]
#guard !s3628_readingConfined [⟨false, true⟩]

/-- A recalled witness. -/
structure Recall where
  /-- "the judge shall direct him to repeat his testimony". -/
  directedToRepeat : Bool
  /-- "as to the point in dispute, and no other". -/
  onlyPointInDispute : Bool
  /-- "as nearly as he can in the language used on the trial": so directed. -/
  directedToUseSameLanguage : Bool
  deriving DecidableEq, Repr

/-- art. 36.28, the judge's direction to the recalled witness. -/
def s3628_recallProper (r : Recall) : Bool :=
  r.directedToRepeat && r.onlyPointInDispute && r.directedToUseSameLanguage

#guard s3628_recallProper ⟨true, true, true⟩
#guard !s3628_recallProper ⟨true, false, true⟩ && !s3628_recallProper ⟨true, true, false⟩

/-- Nothing is read or repeated unless the jury applied and disagreement is
shown, in a court of record. -/
theorem s3628_needs_disagreement (a : Application) (h : s3628_means a ≠ .nothing) :
    a.courtOfRecord = true ∧ ∃ n, a.note = some n ∧ n ≠ .bareRequest := by
  unfold s3628_means at h
  split at h
  next hc =>
    rw [Bool.and_eq_true] at hc
    refine ⟨hc.1, ?_⟩
    cases hn : a.note with
    | none => simp [hn] at hc
    | some n => exact ⟨n, rfl, by simpa [hn, s3628_disagreementShown] using hc.2⟩
  next => exact absurd rfl h

/-- With a reporter whose notes can be read, the witness is never recalled. -/
theorem no_recall_when_notes_readable (a : Application) (hr : a.hasReporter = true)
    (hn : a.notesReadable = true) : s3628_means a ≠ .courtMayRecall := by
  unfold s3628_means
  split <;> simp [hr, hn]

/-! ## Questions for case law -/

namespace CaseLaw

/-- `s35261_a_timely` depends on this. *Hill v. State*, 827 S.W.2d 860, 863–64
(Tex. Crim. App. 1992), reads it as assumed; not recorded as a `Ruling` because
several judges there concurred only in the result. -/
def impanelmentAndDischarge : OpenQuestion where
  sections := [(.CR, "35.261")]
  question := "A request under art. 35.261(a) comes \"before the court has impanelled the \
    jury\". Must it also come before the venire is discharged?"
  assumed := "No. The jury is impanelled when sworn, and that is the only end of the period \
    (`s35261_a_timely`)."

theorem impanelmentAndDischarge_settled : Settled impanelmentAndDischarge := sorry

/-- `newArray` depends on this. -/
def newArrayWithoutRequest : OpenQuestion where
  sections := [(.CR, "35.261")]
  question := "Art. 35.261(b) orders a new array whenever the court determines that the State \
    struck on the basis of race, without mentioning a request. Is a timely request by the \
    defendant, as (a) describes it, still needed?"
  assumed := "Yes (`newArray`)."

theorem newArrayWithoutRequest_settled : Settled newArrayWithoutRequest := sorry

/-- `newArray` depends on this. Left open here. *State v. Oliver*, 808 S.W.2d
492, 495–96 (Tex. Crim. App. 1991), let a defendant of a racial group different
from the struck jurors' invoke the article and ordered a hearing; not recorded as
a `Ruling` because five judges there concurred only in the result. *Cook v.
State*, 858 S.W.2d 467, 472 (Tex. Crim. App. 1993), answering the State's
argument from (a) that the defendant was not a member of a cognizable racial
group, calls the defendant's race irrelevant to a *Batson* challenge and says
that art. 35.261(a) does not require the venire-member to be of a particular
racial group. It does not say that (a)'s finding about the defendant's own group
may be dispensed with, and it overruled the *Batson* points before it. -/
def defendantRaceBars : OpenQuestion where
  sections := [(.CR, "35.261")]
  question := "Art. 35.261(a) speaks of a defendant who is \"a member of an identifiable \
    racial group\". Does the defendant's race, or its difference from the struck jurors' \
    race, bar relief?"
  assumed := "No: the defendant need not share the struck jurors' race, and `newArray` follows \
    (b), asking nothing about the defendant's group (`s35261_a_grant` keeps (a)'s words)."

theorem defendantRaceBars_settled : Settled defendantRaceBars := sorry

/-- `s3616_furtherChargeAllowed` depends on this. -/
def correctionAfterArgument : OpenQuestion where
  sections := [(.CR, "36.16")]
  question := "Art. 36.16 allows a further charge after the argument begins only for improper \
    argument, the jury's request or further testimony. May the court also correct an \
    erroneous charge?"
  assumed := "Yes, before verdict (`s3616_furtherChargeAllowed` with `correctError`)."

def correctionAfterArgument_ruling : Ruling correctionAfterArgument where
  citation := "Smith v. State, 898 S.W.2d 838, 854-55 (Tex. Crim. App. 1995)"
  opinion := 2432542
  court := .highest
  words := "Article 36.16 of the Texas Code of Criminal Procedure has been interpreted to \
    permit a trial court to withdraw and correct its charge if convinced an erroneous charge \
    has been given."
  holding := "Correcting an erroneous charge after deliberations began but before verdict \
    was no error; the court declined to overrule its earlier decisions to that effect."
  changed := true
  currency := "Art. 36.16 has not been amended since the 1965 Code."

/-- `s3622_presenceForbidden` depends on this. *Trinidad v. State*, 312 S.W.3d
23 (Tex. Crim. App. 2010), left it undecided. -/
def alternateWithJury : OpenQuestion where
  sections := [(.CR, "36.22"), (.CR, "33.011")]
  question := "Is an alternate juror who has not replaced a juror a \"person\" who may not be \
    with the jury while it deliberates?"
  assumed := "Yes (`s3622_presenceForbidden`)."

theorem alternateWithJury_settled : Settled alternateWithJury := sorry

/-- `s3622_converseForbidden` depends on this. -/
def fellowJurors : OpenQuestion where
  sections := [(.CR, "36.22")]
  question := "Art. 36.22 says no person shall converse with a juror about the case except \
    in the court's presence and by its permission. Is another juror such a person, as when \
    jurors talk about the case before deliberations begin?"
  assumed := "No (`s3622_converseForbidden`)."

theorem fellowJurors_settled : Settled fellowJurors := sorry

/-- `s3622_converseForbidden` depends on this. -/
def alternateConverses : OpenQuestion where
  sections := [(.CR, "36.22"), (.CR, "33.011")]
  question := "Is an alternate juror who has not replaced a juror a \"person\" who may not \
    converse with a juror about the case except in the court's presence and by its permission, \
    or is their talk like that between two jurors?"
  assumed := "He is such a person (`s3622_converseForbidden`)."

theorem alternateConverses_settled : Settled alternateConverses := sorry

/-- `s3622_injuryPresumed` depends on this. -/
def unauthorizedConversationHarm : OpenQuestion where
  sections := [(.CR, "36.22")]
  question := "Art. 36.22 forbids the conversation but says nothing of its effect on the \
    verdict. What follows when a juror converses with an unauthorized person about the case?"
  assumed := "Injury is presumed; the presumption is rebutted by showing that the case was not \
    discussed or nothing prejudicial to the accused was said (`s3622_injuryPresumed`)."

def unauthorizedConversationHarm_ruling : Ruling unauthorizedConversationHarm where
  citation := "Alba v. State, 905 S.W.2d 581, 587 (Tex. Crim. App. 1995)"
  opinion := 1516801
  court := .highest
  words := "However, the presumption is rebuttable if it is shown that the case was not \
    discussed or that nothing prejudicial to the accused was said, then appellant has not \
    been injured and the verdict will be upheld."
  holding := "Injury is presumed when a juror converses with an unauthorized person; showing \
    that the case was not discussed, or that nothing prejudicial was said, rebuts it."
  changed := false
  currency := "Art. 36.22 has not been amended since the 1965 Code."

/-- `s3622_forfeited` depends on this. -/
def violationForfeited : OpenQuestion where
  sections := [(.CR, "36.22")]
  question := "Art. 36.22 is mandatory in its words. Is a violation forfeited if the defendant \
    does not object when he learns of it during trial?"
  assumed := "Yes, if it comes to his attention in time to object (`s3622_forfeited`)."

def violationForfeited_ruling : Ruling violationForfeited where
  citation := "Trinidad v. State, 312 S.W.3d 23, 29 (Tex. Crim. App. 2010)"
  opinion := 1464391
  court := .highest
  words := "We perceive no reason that a defendant should not be deemed to have forfeited the \
    protections of Article 36.22 in the event that he becomes aware of its breach during the \
    course of the trial but fails to call the transgression to the trial court's attention so \
    that the error may be rectified or, barring that, so that the defendant can make a timely \
    record for appeal."
  holding := "A violation of art. 36.22 is subject to the contemporaneous-objection rule, at \
    least where the defendant learns of it in time to object on the record."
  changed := false
  currency := "Art. 36.22 has not been amended since the 1965 Code."

/-- `s3627_unableToSecure` depends on this. -/
def oneOfDefendantOrCounsel : OpenQuestion where
  sections := [(.CR, "36.27")]
  question := "If the court can secure the defendant or counsel but not both, is it \"unable \
    to secure the presence of the defendant and his counsel\", free to answer as it deems \
    proper?"
  assumed := "No: it must first submit the question and answer to the one it can secure \
    (`s3627_unableToSecure`)."

theorem oneOfDefendantOrCounsel_settled : Settled oneOfDefendantOrCounsel := sorry

/-- `s3627_answerProper` depends on this. -/
def writingWhenAbsent : OpenQuestion where
  sections := [(.CR, "36.27")]
  question := "When the court cannot secure the defendant and counsel and answers \"as he \
    deems proper\", must the answer still be in writing?"
  assumed := "Yes (`s3627_answerProper`)."

def writingWhenAbsent_statute : StatuteAnswer writingWhenAbsent where
  citation := "Tex. Code Crim. Proc. art. 36.27"
  code := .CR
  sect := "36.27"
  words := "The court shall answer any such communication in writing"
  holding := "Yes. The writing requirement covers any communication relative to the cause. 'As he deems \
    proper' excuses only the submission to the defendant and counsel when they cannot be \
    secured, and the next sentence still speaks of the written instruction or answer being \
    read in open court."
  changed := false

/-- `s3628_disagreementShown` depends on this. -/
def bareRequestShowsDisagreement : OpenQuestion where
  sections := [(.CR, "36.28")]
  question := "Does a jury's request for testimony, without more, show that the jury \
    \"disagree as to the statement of any witness\"?"
  assumed := "No; disagreement must be stated or reasonably inferred \
    (`s3628_disagreementShown`)."

def bareRequestShowsDisagreement_ruling : Ruling bareRequestShowsDisagreement where
  citation := "DeGraff v. State, 962 S.W.2d 596, 598 (Tex. Crim. App. 1998)"
  opinion := 1774321
  court := .highest
  words := "Under Article 36.28, the jurors must disagree as to the testimony of a witness \
    before the testimony may be read back to them. However, a simple request for testimony \
    does not by itself reflect disagreement, implicit or explicit, and is not a proper \
    request under Article 36.28."
  holding := "Reading testimony back on a bare request, with no disagreement shown, was an \
    abuse of discretion."
  changed := false
  currency := "Art. 36.28 has not been amended since the 1965 Code."

end CaseLaw

end TxLaw.Rules.CR.JuryMisconductAndCommunications
