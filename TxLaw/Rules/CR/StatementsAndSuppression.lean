import TxLaw.Rules.Core

/-!
# Code of Criminal Procedure arts. 38.22, 38.23 and 38.14: statements, suppression, accomplices

From the official text (current through 2025).

**What it computes.**

* Art. 38.22: whether a statement of an accused is admissible against him, and
  why not (`admissibleOn made x`, `barsOn made x`), from who asked, where the
  accused was, what he was told, what was recorded and what he signed; the jury
  instructions of §§ 6 and 7; when a recording may be destroyed (§ 3(b)).
  Three layers courts apply with it are computed beside it, because a statement
  that passes art. 38.22 may still be out: voluntariness (art. 38.21 and due
  process), the *Miranda* warnings, and questioning after the accused invoked
  silence or counsel. `statutoryBars` is art. 38.22 alone.
* Art. 38.23: whether evidence is excluded (`excludedOn obtained e`): whether
  the getter broke a law in getting it, standing, the good-faith exception of
  (b), attenuation and independent source; and the jury instruction of (a).
* Art. 38.14: who is an accomplice, what corroborates, and whether a conviction
  can rest on the testimony (`maySustainConviction`).

**Dates.** The day is the day the statement was made, or the evidence obtained.

* Before 29 August 1977, former art. 38.22 reached any oral or written
  confession made in custody, asked for or not. Its words are known here only
  as far as later opinions quote them: the written-confession clause and
  the facts-found-true clause (former § 1(e)). The res gestae exception of that
  period is taken from case law.
* 29 August 1977 to 31 August 1981, § 3(a) let a recorded oral statement in
  "for the purpose of impeachment only" (quoted whole in *Prescott v. State*).
* From 1 September 1981 the current § 3(a) is applied. **Its 1981–1989 words
  were not available.** § 3(a)(5) (the copy given 20 days before) and § 3(e)
  date from 1 September 1989 as applied here.
* § 1 (written statement) as before 1 September 2013, from the struck words of
  H.B. 2090; § 3(d) from 15 May 1979; § 8 from 1 September 2001; § 9 for
  interrogations from 1 March 2018 (S.B. 1253).
* Art. 38.23(b) from 1 September 1987. The exclusion itself (first art. 727a)
  from 7 June 1925, by the day of the search or of the trial.
* From 1 January 1966 to 27 August 1967 a written confession needed both the
  magistrate's warning and the taker's (the 1965 words, quoted in *Charles v.
  State*, 424 S.W.2d 909).
* Art. 38.14: who is an accomplice follows the Penal Code on the day of the
  offense (`accompliceStatusOn`); before 1 January 1974 it took in accessories
  after the fact.
* Case law that art. 38.23 reaches as "the Constitution or laws", or that stands
  beside art. 38.22, is dated where a later decision changed it: *Miranda* and
  invocation (1966, 1981, 1994), the reach of a find in a car's cabin to its
  trunk (1982), evidence from unwarned questioning (1997).

**Choices.** Warning (a)(1) or (a)(2) satisfies both. Custody, attenuation and
corroboration are totality-of-the-circumstances judgments for courts; they are
computed here from the circumstances courts treat as deciding, and each
definition says which.

**Not modelled.** § 38.22 § 4 (a presumption in perjury prosecutions); the form
and filing of § 6 findings; what "good cause" is beyond the listed kinds; harm
analysis and preservation of error; art. 38.075 (jailhouse informants);
whether an affidavit showed probable cause beyond the features of `Warrant`;
the reasonableness of a detention's length or scope; the weighing in *Brown v.
Illinois* beyond an intervening event and flagrancy; fruits of a statement that
violated only art. 38.22; the public-safety exception to *Miranda*; juveniles
(Family Code § 51.095); corroboration by the cumulative weight of circumstances
beyond the listed items; former art. 727 before 1966. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CR.StatementsAndSuppression

def cites : List (Code × String) :=
  [(.CR, "38.21"), (.CR, "38.22"), (.CR, "38.23"), (.CR, "38.14"), (.CR, "2B.0201"),
   (.CR, "2B.0202"), (.CR, "15.03"), (.CR, "45A.105"), (.CR, "18.16"), (.PE, "7.02")]

#guard citesExist cites

/-- The day the current text is applied for. -/
def currentDay : Day := date 2026 9 1

/-! ## 1. Facts about a statement -/

/-- Where the accused was and what was done to him when he spoke. -/
structure Custody where
  /-- Under arrest, or held in jail, for the matter asked about. Serving time on
  another charge is not this by itself (*Herrera v. State*). -/
  formallyArrested : Bool := false
  /-- Handcuffed, locked in, or otherwise physically held. -/
  physicallyRestrained : Bool := false
  /-- An officer told him he could not leave. -/
  toldNotFreeToLeave : Bool := false
  /-- Officers drew weapons or surrounded him. -/
  gunsDrawnOrSurrounded : Bool := false
  /-- Probable cause to arrest him was put to him, or he made an admission that
  supplied it, before the statement. -/
  probableCauseManifested : Bool := false
  /-- At a police station. By itself this decides nothing (*Davis v. State*
  (Tex. Crim. App. 2007)). -/
  atPoliceStation : Bool := false
  /-- Circumstances besides the manifested probable cause that would lead a
  reasonable person to think himself restrained as on arrest, at a station or
  not: an armed officer alone with him in a patrol car, long questioning,
  officers controlling where he goes. -/
  otherRestraintSigns : Bool := false
  /-- He was told he was free to leave, or that he was not under arrest. -/
  toldFreeToLeave : Bool := false
  /-- A routine roadside stop: not custody though he may not drive off. -/
  routineTrafficStop : Bool := false
  deriving DecidableEq, Repr

/-- The four situations of *Dowthitt v. State*, 931 S.W.2d 244, 255: deprived
of freedom in a significant way; told he cannot leave; a situation that would
make a reasonable person believe his freedom is significantly restricted; and
probable cause made known to him with nothing said about leaving. The fourth
"does not automatically establish custody": it takes other circumstances too
(`otherRestraintSigns`). A traffic stop alone is not custody (*Berkemer*). -/
def inCustody (c : Custody) : Bool :=
  c.formallyArrested || c.physicallyRestrained || c.gunsDrawnOrSurrounded ||
  (c.toldNotFreeToLeave && !c.routineTrafficStop) ||
  (c.probableCauseManifested && c.otherRestraintSigns && !c.toldFreeToLeave)

/-- To whom he spoke. -/
inductive Listener where
  | peaceOfficer
  /-- Someone acting for the police: an informant sent to question him, a
  caseworker questioning for the officers. -/
  | policeAgent
  | privatePerson
  | nobody
  deriving DecidableEq, Repr

/-- What drew the statement out. -/
inductive Prompt where
  /-- He volunteered it. -/
  | volunteered
  | expressQuestion
  /-- Words or acts other than a question that officers should know are likely
  to draw an incriminating answer: confronting him with evidence or an
  accomplice's account. -/
  | confrontation
  /-- Name, address, birth date and the like asked to book him. -/
  | bookingQuestion
  /-- Words or acts "normally attendant to arrest and custody" (*Rhode Island v.
  Innis*): directions, sobriety tests, whether he understands them (*Jones v.
  State*, 795 S.W.2d 171), a request for a breath or blood specimen
  (*McCambridge v. State*, 712 S.W.2d 499). Not interrogation. -/
  | attendantToArrest
  deriving DecidableEq, Repr

/-- The warnings of § 2(a), as given before the statement. -/
structure Warnings where
  /-- (a)(1) "he has the right to remain silent and not make any statement at all" -/
  silent : Bool := false
  /-- (a)(1) "any statement he makes may be used against him at his trial" -/
  usedAtTrial : Bool := false
  /-- (a)(2) "any statement he makes may be used as evidence against him in court" -/
  usedInCourt : Bool := false
  /-- (a)(3) "the right to have a lawyer present to advise him prior to and during any questioning" -/
  lawyerPresent : Bool := false
  /-- (a)(4) "the right to have a lawyer appointed" if unable to employ one -/
  appointedLawyer : Bool := false
  /-- (a)(5) "the right to terminate the interview at any time" -/
  terminate : Bool := false
  /-- "received from a magistrate the warning provided in Article 15.17" -/
  fromMagistrate : Bool := false
  deriving DecidableEq, Repr

/-- All five, from the officer. -/
def Warnings.full : Warnings :=
  { silent := true, usedAtTrial := true, usedInCourt := true, lawyerPresent := true,
    appointedLawyer := true, terminate := true }

/-- An electronic recording of the statement. § 3(a), § 9 -/
structure Recording where
  /-- The warnings were given "prior to the statement but during the recording". § 3(a)(2) -/
  warningsOnRecording : Bool := true
  deviceCapable : Bool := true
  operatorCompetent : Bool := true
  accurate : Bool := true
  unaltered : Bool := true
  /-- Every voice is identified. § 3(a)(4) -/
  allVoicesIdentified : Bool := true
  /-- A voice left unidentified said something that matters. § 3(e)(1) -/
  unidentifiedVoiceMaterial : Bool := false
  /-- How many days before the proceeding the defense got a copy of the
  recording (a transcript is not a copy, *Tigner v. State*); `none` if never. § 3(a)(5) -/
  copyDaysBefore : Option Nat := some 20
  /-- "the accused is told that a recording is being made". 1977–1981 only. -/
  toldBeingRecorded : Bool := true
  /-- Persons witnessing the statement. 1977–1981 only. -/
  witnesses : Nat := 2
  /-- "authentic". Art. 2B.0201(1), for § 9. -/
  authentic : Bool := true
  /-- "an audiovisual electronic recording". Art. 2B.0201(1), for § 9. -/
  audiovisual : Bool := true
  /-- "an audiovisual electronic recording is unavailable", so that an audio
  recording serves. Art. 2B.0201(1), for § 9. -/
  audiovisualUnavailable : Bool := false
  /-- It began "at or before the time the individual being interrogated enters
  the area of the place of detention in which the custodial interrogation will
  take place or receives a warning ..., whichever is earlier".
  Art. 2B.0202(b)(1), for § 9. -/
  beganByEntryOrWarning : Bool := true
  /-- It "continues until the time the interrogation ends".
  Art. 2B.0202(b)(2), for § 9. -/
  ranToEnd : Bool := true
  deriving DecidableEq, Repr

/-- How the statement was made. -/
inductive Medium where
  | written | oral | signLanguage
  deriving DecidableEq, Repr

/-- The paper of a written statement. § 1, § 2 -/
structure Writing where
  ownHandwriting : Bool := false
  signed : Bool := true
  /-- "a language the accused can read or understand" -/
  languageUnderstood : Bool := true
  /-- He cannot write and made his mark. -/
  markedBecauseUnableToWrite : Bool := false
  /-- The mark was "witnessed by a person other than a peace officer". -/
  markWitnessedByNonOfficer : Bool := false
  /-- The warnings appear "on the face of the statement". -/
  showsWarnings : Bool := true
  /-- The face of the statement shows he waived the rights. § 2(b) -/
  showsWaiver : Bool := true
  deriving DecidableEq, Repr

/-- A promise made to get the statement. -/
inductive Promise where
  | none
  /-- A particular result: no charge, a charge dropped, probation, release, a
  named lighter sentence. Of a kind likely to make a person speak untruthfully. -/
  | specificLeniency
  /-- That it will go better for him, that the district attorney will be told
  he cooperated, that he will get help. -/
  | generalHelp
  /-- Food, a cigarette, a telephone call. -/
  | comfort
  deriving DecidableEq, Repr

/-- What the accused said about his rights before the statement. -/
inductive Invocation where
  | none
  /-- "I want a lawyer." -/
  | lawyerClear
  /-- "Maybe I should get a lawyer." -/
  | lawyerEquivocal
  /-- "I don't want to talk." -/
  | silenceClear
  /-- "I don't know if I should say anything." -/
  | silenceEquivocal
  deriving DecidableEq, Repr

/-- What the statement is offered for. -/
inductive Use where
  | caseInChief
  /-- To attack the accused's credibility as a witness. -/
  | impeachment
  deriving DecidableEq, Repr

/-- Which officers took it, for § 8. -/
inductive TakenBy where
  | texas
  /-- "obtained in another state", in compliance with its law: assumed to ask no
  more than the Constitution does. -/
  | otherState
  | federalOfficer
  deriving DecidableEq, Repr

/-- Why an interrogation at a place of detention was not recorded. Art. 2B.0202(c) -/
inductive GoodCause where
  /-- (c)(1) He refused to cooperate with a recorded interrogation, and the
  refusal was recorded or documented. -/
  | refusedDocumented
  /-- (c)(3) Good-faith attempt; the equipment failed or was inadvertently misused. -/
  | equipmentFailure
  /-- (c)(4) "exigent public safety concerns" -/
  | exigentSafety
  /-- (c)(5) The officer reasonably believed the interrogation was not about a
  listed offense. -/
  | notBelievedListed
  deriving DecidableEq, Repr

/-- One statement of an accused, as it was made and offered. -/
structure Statement where
  medium : Medium := .oral
  listener : Listener := .peaceOfficer
  prompt : Prompt := .expressQuestion
  custody : Custody := {}
  warnings : Warnings := {}
  /-- He understood the warnings (language, age, sobriety, mind). -/
  understood : Bool := true
  /-- He said, or signed, that he gave up the rights. -/
  expresslyWaived : Bool := false
  /-- After the warnings and understanding them he went on to answer: waiver may
  be inferred (*Joseph v. State*, 309 S.W.3d 20). -/
  answeredAfterWarnings : Bool := false
  recording : Option Recording := Option.none
  writing : Writing := {}
  offeredFor : Use := .caseInChief
  takenBy : TakenBy := .texas
  /-- Made "in open court at his trial, before a grand jury, or at an examining trial". § 5 -/
  inCourtOrGrandJury : Bool := false
  /-- Blurted at the offense or the arrest while still under its excitement: "res
  gestae of the arrest or of the offense". § 5 -/
  spontaneousAtOffenseOrArrest : Bool := false
  /-- Force or a threat was used to get it. -/
  forceOrThreat : Bool := false
  promise : Promise := Promise.none
  /-- The promise was "made or sanctioned by a person in authority". -/
  promiseByAuthority : Bool := true
  /-- Drink, drugs, illness or injury left him not knowing what he was saying. -/
  didNotKnowWhatHeSaid : Bool := false
  /-- Officers misstated the evidence to him. -/
  officerMisstatedEvidence : Bool := false
  invocation : Invocation := Invocation.none
  /-- Questioning went on, or began again, after the invocation. -/
  questionedAfterInvocation : Bool := false
  /-- The accused himself reopened the conversation. -/
  accusedReinitiated : Bool := false
  /-- A significant break, then fresh warnings (enough after silence, not after
  a request for counsel). -/
  freshWarningsAfterBreak : Bool := false
  /-- It asserts a fact about the offense (the weapon, the property, the body). § 3(c) -/
  assertsFactAboutOffense : Bool := false
  /-- That fact was later "found to be true". § 3(c) -/
  factFoundTrue : Bool := false
  /-- The fact is one of those "which conduce to establish the guilt of the
  accused", not one that is neutral or points away from him. § 3(c) -/
  factTendsToShowGuilt : Bool := true
  /-- The police already knew it when he said it. -/
  factAlreadyKnown : Bool := false
  deafAccused : Bool := false
  /-- The warning was interpreted by an interpreter qualified and sworn under art. 38.31. § 3(d) -/
  qualifiedInterpreter : Bool := false
  /-- The Penal Code section he is accused under, such as "19.02". § 9 -/
  offenseSection : String := ""
  /-- Questioned in a police station or other place of detention (art. 2B.0201(3)). § 9 -/
  inPlaceOfDetention : Bool := false
  goodCause : Option GoodCause := Option.none
  /-- The day the trial began, where it matters: *Miranda* reaches trials begun
  after 13 June 1966 though the statement came earlier. -/
  trialBegan : Option Day := Option.none
  deriving DecidableEq, Repr

/-! ## 2. Art. 38.22, section by section -/

/-- A statement "made as a result of custodial interrogation" begins with
interrogation by an officer or his agent: a question, or its equivalent. -/
def interrogated (x : Statement) : Bool :=
  (x.listener == .peaceOfficer || x.listener == .policeAgent) &&
  (x.prompt == .expressQuestion || x.prompt == .confrontation)

/-- "custodial interrogation" -/
def custodialInterrogation (x : Statement) : Bool := inCustody x.custody && interrogated x

/-- § 1. "a written statement of an accused means: (1) a statement made by the
accused in his own handwriting; or (2) a statement made in a language the
accused can read or understand that: (A) is signed by the accused; or (B) bears
the mark of the accused, if the accused is unable to write and the mark is
witnessed by a person other than a peace officer." -/
def s3822_1 (w : Writing) : Bool :=
  w.ownHandwriting ||
  (w.languageUnderstood &&
    (w.signed || (w.markedBecauseUnableToWrite && w.markWitnessedByNonOfficer)))

/-- § 1 on the day of the statement. Before 1 September 2013: "a statement
signed by the accused or a statement made by the accused in his own handwriting
or, if the accused is unable to write, a statement bearing his mark, when the
mark has been witnessed by a person other than a peace officer." -/
def s3822_1On (made : Day) (w : Writing) : Bool :=
  if made < date 2013 9 1 then
    w.signed || w.ownHandwriting || (w.markedBecauseUnableToWrite && w.markWitnessedByNonOfficer)
  else s3822_1 w

/-- § 2(a): the five warnings, from a magistrate (art. 15.17) or the person to
whom the statement is made. Either "used against" warning is taken for both
(see `CaseLaw.usedAgainstEquivalent`). -/
def s3822_2a (w : Warnings) : Bool :=
  w.fromMagistrate ||
  (w.silent && (w.usedAtTrial || w.usedInCourt) && w.lawyerPresent &&
    w.appointedLawyer && w.terminate)

/-- § 2(b): "knowingly, intelligently, and voluntarily waived the rights". For a
written statement the face of it must show the waiver. -/
def s3822_2b (x : Statement) : Bool := x.understood && x.writing.showsWaiver

/-- § 2: a written statement is shown on its face to carry the warnings and waiver. -/
def s3822_2 (made : Day) (x : Statement) : Bool :=
  s3822_1On made x.writing && x.writing.showsWarnings && s3822_2a x.warnings && s3822_2b x

/-- § 3(a)(2): warned "prior to the statement but during the recording", or the
"fully effective equivalent" (§ 3(e)(2)), and "knowingly, intelligently, and
voluntarily waives". The waiver may be inferred from going on to answer. -/
def s3822_3a2 (x : Statement) (r : Recording) : Bool :=
  r.warningsOnRecording && s3822_2a x.warnings && x.understood &&
  (x.expresslyWaived || x.answeredAfterWarnings)

/-- § 3(a)(3): "capable of making an accurate recording, the operator was
competent, and the recording is accurate and has not been altered". -/
def s3822_3a3 (r : Recording) : Bool :=
  r.deviceCapable && r.operatorCompetent && r.accurate && r.unaltered

/-- § 3(a)(4) with § 3(e)(1): "all voices on the recording are identified",
except that from 1 September 1989 only material ones need be. -/
def s3822_3a4 (made : Day) (r : Recording) : Bool :=
  r.allVoicesIdentified || (decide (date 1989 9 1 ≤ made) && !r.unidentifiedVoiceMaterial)

/-- § 3(a)(5): a copy "not later than the 20th day before the date of the proceeding". -/
def s3822_3a5 (made : Day) (r : Recording) : Bool :=
  decide (made < date 1989 9 1) || r.copyDaysBefore.any (20 ≤ ·)

/-- § 3(a)(1)–(5) on a recorded statement. -/
def s3822_3a (made : Day) (x : Statement) : Bool :=
  x.recording.any fun r =>
    s3822_3a2 x r && s3822_3a3 r && s3822_3a4 made r && s3822_3a5 made r

/-- § 3(a) as amended in 1977 and 1979, the six requirements for use "for the
purpose of impeachment only": recording; told a recording is being made; warned
and waived; accurate; "witnessed by at least two persons"; all voices identified. -/
def s3822_3a_1977 (x : Statement) : Bool :=
  x.recording.any fun r =>
    r.toldBeingRecorded && s3822_3a2 x r && s3822_3a3 r && 2 ≤ r.witnesses &&
    r.allVoicesIdentified

/-- § 3(c): § 3(a) does not apply to a statement with "assertions of facts or
circumstances that are found to be true and which conduce to establish the
guilt of the accused". Courts require that the fact was not already known to the
police (*Romero v. State*, 800 S.W.2d 539, 544–45). -/
def s3822_3c (x : Statement) : Bool :=
  x.assertsFactAboutOffense && x.factFoundTrue && x.factTendsToShowGuilt &&
  !x.factAlreadyKnown

/-- § 3(d), from 15 May 1979: a deaf accused's warning must be interpreted by a
qualified, sworn interpreter. -/
def s3822_3d (made : Day) (x : Statement) : Bool :=
  decide (made < date 1979 5 15) || !x.deafAccused || x.qualifiedInterpreter

/-- § 3(b): a recording of a custodial statement "must be preserved until such
time as the defendant's conviction ... is final, all direct appeals therefrom
are exhausted, or the prosecution of such offenses is barred by law." -/
def s3822_3b_mayDestroy (convictionFinal appealsExhausted prosecutionBarred : Bool) : Bool :=
  (convictionFinal && appealsExhausted) || prosecutionBarred

/-- § 5, the statements the article does not preclude, apart from credibility:
in open court, before a grand jury or at an examining trial; res gestae of the
arrest or offense; or not stemming from custodial interrogation. -/
def s3822_5 (x : Statement) : Bool :=
  x.inCourtOrGrandJury || x.spontaneousAtOffenseOrArrest || !custodialInterrogation x

/-- § 8 (from 1 September 2001): admissible notwithstanding the article if
obtained in another state in compliance with its law or this state's, or by a
federal officer in compliance with federal law. What that compliance asks is
left to the voluntariness and *Miranda* bars. -/
def s3822_8 (made : Day) (x : Statement) : Bool :=
  decide (date 2001 9 1 ≤ made) && (x.takenBy == .otherState || x.takenBy == .federalOfficer)

/-- Art. 2B.0202(a), the Penal Code offenses whose interrogations must be recorded. -/
def listedOffenses : List String :=
  ["19.02", "19.03", "20.03", "20.04", "20A.02", "20A.03", "21.02", "21.11", "21.12",
   "22.011", "22.021", "43.25"]

/-- Art. 2B.0202(b): "an electronic recording of a custodial interrogation is
complete only if the recording" began in time and "continues until the time the
interrogation ends". -/
def s2B_0202b (r : Recording) : Bool := r.beganByEntryOrWarning && r.ranToEnd

/-- § 9(1): "an electronic recording was made of the statement, as required by
Article 2B.0202(a)". That article requires a "complete and contemporaneous
electronic recording", and an "electronic recording" is "an audiovisual
electronic recording, or an audio recording if an audiovisual electronic
recording is unavailable, that is authentic, accurate, and unaltered"
(art. 2B.0201(1)). -/
def s3822_9_1 (r : Recording) : Bool :=
  (r.audiovisual || r.audiovisualUnavailable) &&
  r.authentic && r.accurate && r.unaltered && s2B_0202b r

/-- § 9 bars the statement: accused of a listed offense, custodial
interrogation in a place of detention on or after 1 March 2018, no recording
that meets § 9(1) and no good cause (§ 9(2)). "Notwithstanding any other
provision of this article", so for written statements too. -/
def s3822_9bars (made : Day) (x : Statement) : Bool :=
  decide (date 2018 3 1 ≤ made) && listedOffenses.contains x.offenseSection &&
  custodialInterrogation x && x.inPlaceOfDetention && x.takenBy == .texas &&
  !x.recording.any s3822_9_1 && x.goodCause.isNone

/-! ## 3. Voluntariness, *Miranda* and invocation -/

/-- A promise that makes a confession involuntary: "positive", "made or
sanctioned by a person in authority" and of a character likely to influence the
speaker to speak untruthfully (*Fisher v. State*, restated in *Creager v.
State*, 952 S.W.2d 852). -/
def inducingPromise (x : Statement) : Bool :=
  x.promise == .specificLeniency && x.promiseByAuthority

/-- Police overreaching: what due process (and art. 38.23) reaches. -/
def coerced (x : Statement) : Bool := x.forceOrThreat || inducingPromise x

/-- Art. 38.21: not "freely and voluntarily made without compulsion or
persuasion". State law also reaches a mind that could not choose, with no
police fault (*Oursbourn v. State*, 259 S.W.3d 159). Misstating the evidence
alone does not. -/
def involuntary (x : Statement) : Bool := coerced x || x.didNotKnowWhatHeSaid

/-- *Miranda* governs: the statement was made on or after 13 June 1966, or its
trial began after that day (*Johnson v. New Jersey*, 384 U.S. 719). -/
def mirandaApplies (made : Day) (x : Statement) : Bool :=
  decide (date 1966 6 13 ≤ made) || x.trialBegan.any (fun t => decide (date 1966 6 13 < t))

/-- *Miranda*: custodial interrogation without the four warnings, or without a
waiver. It does not ask for the right to terminate. -/
def mirandaViolated (made : Day) (x : Statement) : Bool :=
  mirandaApplies made x && custodialInterrogation x &&
  !((x.warnings.fromMagistrate ||
      (x.warnings.silent && (x.warnings.usedAtTrial || x.warnings.usedInCourt) &&
        x.warnings.lawyerPresent && x.warnings.appointedLawyer)) &&
    x.understood &&
    (x.expresslyWaived || x.answeredAfterWarnings ||
      (x.medium == .written && x.writing.showsWaiver)))

/-- Further interrogation in custody after an invocation. A volunteered remark
is not barred (*Miranda*, 384 U.S. at 478; art. 38.22 § 5). After a request for
counsel only the accused may reopen (*Edwards v. Arizona*, 18 May 1981); before
that day a later express, understanding waiver was accepted (*Elliott v. State*,
444 S.W.2d 914). After silence, a break and fresh warnings suffice (*Michigan v.
Mosley*). An equivocal request for counsel invokes nothing from *Davis v. United
States* (24 June 1994); before it "indicates in any manner" was read literally
(*Ochoa v. State*, 573 S.W.2d 796). The day is that of the statement. -/
def invocationViolatedOn (made : Day) (x : Statement) : Bool :=
  let waivedBeforeEdwards :=
    decide (made < date 1981 5 18) && x.expresslyWaived && x.understood
  mirandaApplies made x && inCustody x.custody && interrogated x &&
  x.questionedAfterInvocation && !x.accusedReinitiated &&
  (((x.invocation == .lawyerClear ||
      (x.invocation == .lawyerEquivocal && decide (made < date 1994 6 24))) &&
      !waivedBeforeEdwards) ||
    (x.invocation == .silenceClear && !x.freshWarningsAfterBreak))

/-- The same under the current rule. -/
def invocationViolated (x : Statement) : Bool := invocationViolatedOn (date 2026 9 1) x

/-! ## 4. Is the statement admissible? -/

/-- Why a statement is kept out. -/
inductive Bar where
  | involuntary
  /-- *Miranda* warnings or waiver missing. -/
  | miranda
  /-- Questioned after invoking silence or counsel. -/
  | invocation
  /-- Former art. 38.22: made in custody and within no exception. -/
  | custodialConfession1965
  /-- § 2: written statement without the form, warnings or waiver. -/
  | writtenRequirements
  /-- § 3(a)(1): oral or sign language statement not recorded. -/
  | notRecorded
  /-- § 3(a)(2)–(5): the recording or warnings fall short. -/
  | recordingRequirements
  /-- § 3(a), 1977–1981: usable to impeach only. -/
  | impeachmentOnly
  /-- § 3(d) -/
  | noInterpreter
  /-- § 9 -/
  | listedOffenseUnrecorded
  deriving DecidableEq, Repr

/-- The warnings former art. 38.22 asked a written confession to show. From 1
January 1966 to 27 August 1967 both: that he "received the warning provided in
Article 15.17", and it "must further show that the person to whom the confession
is made warned the accused". Otherwise either is taken to do. -/
def s3822_formerWarnings (made : Day) (w : Warnings) : Bool :=
  let byTaker := w.silent && (w.usedAtTrial || w.usedInCourt)
  if date 1966 1 1 ≤ made ∧ made < date 1967 8 28 then w.fromMagistrate && byTaker
  else w.fromMagistrate || byTaker

/-- The bars art. 38.22 itself raises, on the day the statement was made. Before
29 August 1977 the trigger is custody, asked or not, and the bar holds against
impeachment too. From 1977 to 1981 an oral statement offered to impeach comes
in under § 3(a), so § 3(d) reaches it from 15 May 1979. **A choice:** § 5 says
"Nothing in this article precludes the admission of ... a voluntary statement
... that has a bearing upon the credibility of the accused as a witness" (the
current words), which could let a deaf accused's voluntary statement in to
impeach him with no interpreter. § 3(d) names a statement "under Section 2 or
Section 3(a)" and is applied here as a condition on that use, as § 3(a)'s own
conditions are (`CaseLaw.deafImpeachmentBefore1981`). -/
def statutoryBars (made : Day) (x : Statement) : List Bar :=
  if made < date 1977 8 29 then
    if !inCustody x.custody || x.inCourtOrGrandJury || x.spontaneousAtOffenseOrArrest then []
    else if x.medium == .written then
      if x.writing.signed && x.writing.showsWarnings && s3822_formerWarnings made x.warnings
      then [] else [.custodialConfession1965]
    else if s3822_3c x then [] else [.custodialConfession1965]
  else
    (if s3822_9bars made x then [.listedOffenseUnrecorded] else []) ++
    if s3822_5 x || s3822_8 made x then []
    else if x.medium == .written then
      if x.offeredFor == .impeachment then []
      else (if s3822_2 made x then [] else [.writtenRequirements]) ++
           (if s3822_3d made x then [] else [.noInterpreter])
    else if s3822_3c x then []
    else if made < date 1981 9 1 then
      (if x.offeredFor == .caseInChief then [.impeachmentOnly]
       else if s3822_3a_1977 x then [] else
         [if x.recording.isNone then .notRecorded else .recordingRequirements]) ++
      (if s3822_3d made x then [] else [.noInterpreter])
    else if x.offeredFor == .impeachment then []
    else
      (if x.recording.isNone then [.notRecorded]
       else if s3822_3a made x then [] else [.recordingRequirements]) ++
      (if s3822_3d made x then [] else [.noInterpreter])

/-- Every reason the statement is kept out. Impeachment survives a *Miranda* or
invocation violation (*Harris v. New York*, *Oregon v. Hass*; art. 38.22 § 5),
never involuntariness. -/
def barsOn (made : Day) (x : Statement) : List Bar :=
  (if involuntary x then [.involuntary] else []) ++
  (if mirandaViolated made x && x.offeredFor == .caseInChief then [.miranda] else []) ++
  (if invocationViolatedOn made x && x.offeredFor == .caseInChief then [.invocation] else []) ++
  statutoryBars made x

/-- Is the statement admissible against the accused, on the text in force when
it was made? -/
def admissibleOn (made : Day) (x : Statement) : Bool := (barsOn made x).isEmpty

/-- The same under the current text. -/
def admissible (x : Statement) : Bool := admissibleOn currentDay x

/-- The reasons under the current text. -/
def bars (x : Statement) : List Bar := barsOn currentDay x

/-! ## 5. §§ 6 and 7: the court's finding and the jury -/

/-- What was raised at trial about a statement. -/
structure JuryIssue where
  statementBeforeJury : Bool := true
  /-- A question of voluntariness was raised (motion or objection). § 6 -/
  voluntarinessQuestioned : Bool := false
  /-- Evidence before the jury from which it could find the statement
  involuntary, for any reason. § 6 -/
  voluntarinessRaisedByEvidence : Bool := false
  /-- That evidence is of police force, threat or promise. -/
  coercionRaisedByEvidence : Bool := false
  /-- Evidence before the jury disputes a fact about the warnings, waiver or
  recording. § 7 -/
  warningFactDisputed : Bool := false
  deriving DecidableEq, Repr

/-- § 6: "the court must make an independent finding in the absence of the
jury", with written findings of fact. -/
def s3822_6_findingsRequired (i : JuryIssue) : Bool := i.voluntarinessQuestioned

/-- § 6: the jury is told not to consider the statement unless it believes
beyond a reasonable doubt that it was voluntary. -/
def s3822_6_instruction (i : JuryIssue) : Bool :=
  i.statementBeforeJury && (i.voluntarinessRaisedByEvidence || i.coercionRaisedByEvidence)

/-- § 7: "When the issue is raised by the evidence, the trial judge shall
appropriately instruct the jury". -/
def s3822_7_instruction (i : JuryIssue) : Bool :=
  i.statementBeforeJury && i.warningFactDisputed

/-- A voluntariness instruction under art. 38.23 needs police overreaching
(*Oursbourn v. State*). -/
def voluntariness3823_instruction (i : JuryIssue) : Bool :=
  i.statementBeforeJury && i.coercionRaisedByEvidence

/-! ## 6. Art. 38.23: evidence not to be used -/

/-- Who got the evidence. "by an officer or other person" -/
inductive Getter where
  | peaceOfficer
  /-- A private person not acting for the police. -/
  | privatePerson
  deriving DecidableEq, Repr

/-- What was done to get it. -/
inductive Act where
  /-- A traffic or investigative stop. -/
  | stop
  | arrest
  | homeSearch
  | vehicleSearch
  | personSearch
  | phoneSearch
  | bloodDraw
  /-- Questioning that produced the evidence or led to it. -/
  | questioning
  /-- Anything else: copying a file, recording a call, handling an exhibit. -/
  | other
  deriving DecidableEq, Repr

/-- A warrant and its affidavit, by their visible features. -/
structure Warrant where
  neutralMagistrate : Bool := true
  affidavitSworn : Bool := true
  /-- The affidavit states facts, not only the officer's conclusions. -/
  statesFacts : Bool := true
  /-- Those facts tie the offense to the person or place searched, and are not stale. -/
  linksToTarget : Bool := true
  /-- A defect of form that voids the warrant though the affidavit was good. A
  mere typographical error, which courts excuse, is not one. -/
  formalDefect : Bool := false
  /-- The affidavit used what an earlier step found, when that step's lawfulness
  was unsettled (*McClintock v. State*, 541 S.W.3d 63). -/
  restsOnUnsettledPriorStep : Bool := false
  /-- The officer knew the warrant or affidavit was defective. -/
  officerKnewDefect : Bool := false
  /-- The officer knowingly or recklessly put a falsehood in the affidavit. -/
  magistrateMisled : Bool := false
  /-- The officer stayed within what the warrant allowed. -/
  executedWithinScope : Bool := true
  /-- An arrest warrant a magistrate issued on an offense committed within his
  view, which needs no complaint (arts. 15.03(a)(1), 45A.105; former art.
  45.103). -/
  onMagistratesView : Bool := false
  /-- Without what an unlawful earlier step found, the affidavit shows no
  probable cause. -/
  restsOnUnlawfulPriorStep : Bool := false
  deriving DecidableEq, Repr

/-- One item of evidence and how it was got. -/
structure Evidence where
  getter : Getter := .peaceOfficer
  act : Act := .other
  warrant : Option Warrant := Option.none
  /-- Voluntary consent by one with authority to give it. -/
  consent : Bool := false
  consentAfterThreat : Bool := false
  sawTrafficViolation : Bool := false
  /-- An offense committed "in his presence or within his view" (art. 14.01). -/
  offenseInView : Bool := false
  /-- The officer can name specific facts pointing to a crime by this person. -/
  specificFacts : Bool := false
  /-- A warrantless-arrest situation of arts. 14.03–14.04: found in a
  suspicious place, family violence, a felon about to escape. -/
  suspiciousPlaceOrEscaping : Bool := false
  /-- Danger to life, hot pursuit, or evidence about to be destroyed. -/
  emergency : Bool := false
  /-- A search made with, and limited to the reach of, a lawful arrest. -/
  incidentToLawfulArrest : Bool := false
  /-- Contraband or evidence seen or smelled in the vehicle or on the person. A
  find in the passenger compartment is entered here; `lockedTrunk` says the
  search went to the trunk. -/
  sawOrSmelledContraband : Bool := false
  /-- Inventory of a lawfully impounded vehicle under department procedure. -/
  inventory : Bool := false
  /-- Seen from a place the officer had a right to be, and "immediately
  apparent" as evidence or contraband (*Brown v. State*, quoted in *Gonzales v.
  State* (1983)). -/
  plainView : Bool := false
  abandoned : Bool := false
  /-- Getting it was itself an offense or broke a statute that governs how such
  evidence is got: trespass, theft, tampering, illegal recording. -/
  brokeStatute : Bool := false
  /-- Of `questioning`: force, threat or an inducing promise was used. -/
  coercedStatement : Bool := false
  /-- Of `questioning`: the only fault was missing *Miranda* warnings. -/
  onlyUnwarned : Bool := false
  /-- The accused's own person, home, vehicle, belongings or communication, or
  a place he was an overnight guest. -/
  accusedOwnInterest : Bool := true
  /-- A new event between the illegality and the evidence that did not come from
  it: a valid arrest warrant found, a new offense by the accused. -/
  interveningEvent : Bool := false
  /-- The officer knew he had no lawful basis, or was fishing. -/
  flagrantMisconduct : Bool := false
  /-- Also got, later, by lawful means owing nothing to the illegality. -/
  independentSource : Bool := false
  /-- It would have been found anyway. -/
  wouldHaveBeenFound : Bool := false
  /-- A pat-down for weapons going no further than a search for weapons needs;
  `specificFacts` then means facts that he is armed and dangerous (*Terry v.
  Ohio*). -/
  weaponsFrisk : Bool := false
  /-- Probable cause, from something other than what was seen or smelled there,
  that the part of the vehicle searched held contraband or evidence (*Carroll v.
  United States*). -/
  probableCause : Bool := false
  /-- The part of the vehicle searched was its trunk. -/
  lockedTrunk : Bool := false
  /-- What was searched was a closed container found in the vehicle. -/
  closedContainer : Bool := false
  /-- Art. 18.16: "reasonable ground to believe the property is stolen, and the
  seizure ... openly made and the proceedings had without delay". -/
  seizedAsStolen : Bool := false
  /-- He had a lawful right to reach what he saw: already lawfully inside, or it
  lay where anyone may go (*Keehn v. State*, 279 S.W.3d 330). -/
  rightOfAccess : Bool := false
  /-- A witness's identification of the accused at trial, from his own view of
  the offense. -/
  inCourtIdentification : Bool := false
  /-- The violation played no part in getting it. -/
  noCausalConnection : Bool := false
  /-- It grew out of an admission lawfully obtained before the illegality
  (*Dowthitt v. State*, 931 S.W.2d 244). -/
  followsLawfulAdmission : Bool := false
  /-- The day the trial began, for a search before the exclusion statute. -/
  trialBegan : Option Day := Option.none
  deriving DecidableEq, Repr

/-- A warrant good on its features. -/
def validWarrant (w : Warrant) : Bool :=
  w.neutralMagistrate &&
  (w.onMagistratesView || (w.affidavitSworn && w.statesFacts && w.linksToTarget)) &&
  !w.formalDefect && !w.restsOnUnsettledPriorStep && !w.restsOnUnlawfulPriorStep &&
  !w.magistrateMisled && w.executedWithinScope

/-- A lawful ground, on the day, for what the officer did. A mandatory-draw
statute is no ground for blood (*State v. Villarreal*, 475 S.W.3d 784); arrest
is no ground for searching a telephone (*Riley v. California*). Plain view does
not open a home without a right of access (*State v. Betts*, 397 S.W.3d 198). An
inventory does not open a closed container (*Autran v. State*, 887 S.W.2d 31,
a plurality on this ground; `CaseLaw.inventoryContainers`). Before 1 June 1982
a small find in the passenger compartment did not alone reach the trunk (*Gill
v. State*, 625 S.W.2d 307). -/
def justifiedOn (obtained : Day) (e : Evidence) : Bool :=
  let warrant := e.warrant.any validWarrant
  let consent := e.consent && !e.consentAfterThreat
  let seen := e.sawOrSmelledContraband && !(e.lockedTrunk && decide (obtained < date 1982 6 1))
  e.abandoned ||
  match e.act with
  | .stop => warrant || consent || e.sawTrafficViolation || e.offenseInView || e.specificFacts
  | .arrest => warrant || e.offenseInView || e.sawTrafficViolation || e.suspiciousPlaceOrEscaping
  | .homeSearch =>
      warrant || consent || e.emergency || (e.plainView && e.rightOfAccess) ||
      e.incidentToLawfulArrest
  | .vehicleSearch =>
      warrant || consent || seen || e.probableCause || e.incidentToLawfulArrest ||
      (e.inventory && !e.closedContainer) || e.plainView || e.seizedAsStolen
  | .personSearch =>
      warrant || consent || e.incidentToLawfulArrest || e.sawOrSmelledContraband || e.plainView ||
      (e.weaponsFrisk && e.specificFacts)
  | .phoneSearch => warrant || consent || e.emergency
  | .bloodDraw => warrant || consent || e.emergency
  | .questioning => true
  | .other => true

/-- The same under the current rules. -/
def justified (e : Evidence) : Bool := justifiedOn (date 2026 9 1) e

/-- (a) "obtained by an officer or other person in violation of any provisions
of the Constitution or laws", on the day. A private person is bound by statutes,
not by the search clauses (*State v. Johnson*, 939 S.W.2d 586). A *Miranda*
failure alone is not "illegally obtained" for art. 38.23 (*Baker v. State*, 956
S.W.2d 19; *Contreras v. State*, 312 S.W.3d 566, 582). Before 1997 such
evidence was kept out (*Ancira v. State*, 516 S.W.2d 924;
`CaseLaw.unwarnedBeforeBaker`). -/
def violationOn (obtained : Day) (e : Evidence) : Bool :=
  if e.act == .questioning && e.onlyUnwarned && !e.coercedStatement && !e.brokeStatute then
    e.getter == .peaceOfficer &&
    decide (date 1966 6 13 ≤ obtained) && decide (obtained < date 1997 1 1)
  else match e.getter with
    | .peaceOfficer => !justifiedOn obtained e || e.brokeStatute || e.coercedStatement
    | .privatePerson => e.brokeStatute

/-- The same under the current rules. -/
def violation (e : Evidence) : Bool := violationOn (date 2026 9 1) e

/-- "obtained ... in violation": there is no exclusion without a causal
connection between the violation and getting the evidence (*Gonzales v. State*,
67 S.W.3d 910). A witness's in-court identification is not got by an unlawful
arrest alone (*Lujan v. State*, 428 S.W.2d 336). -/
def obtainedByViolation (e : Evidence) : Bool :=
  !e.noCausalConnection && !(e.inCourtIdentification && e.act == .arrest)

/-- The accused may complain only of a violation of his own rights
(*Fuller v. State*, 829 S.W.2d 191). -/
def standing (e : Evidence) : Bool := e.accusedOwnInterest

/-- (b) "obtained by a law enforcement officer acting in objective good faith
reliance upon a warrant issued by a neutral magistrate based on probable cause".
No good faith on an unsworn affidavit (*Wheeler v. State*, Tex. Crim. App. 2021), one
with no facts, a known defect or a misled magistrate. -/
def s3823b (e : Evidence) : Bool :=
  e.getter == .peaceOfficer && !e.brokeStatute && !e.coercedStatement &&
  e.warrant.any fun w =>
    w.neutralMagistrate &&
    (w.onMagistratesView || (w.affidavitSworn && w.statesFacts && w.linksToTarget)) &&
    !w.restsOnUnlawfulPriorStep &&
    !w.officerKnewDefect && !w.magistrateMisled && w.executedWithinScope

/-- The taint is broken: an intervening event, or evidence grown out of an
earlier lawful admission, and no flagrant misconduct (*State v. Mazuca*, 375
S.W.3d 294; *Dowthitt v. State*, 931 S.W.2d 244), or an independent lawful
source (*Wehrenberg v. State*, 416 S.W.3d 458). Inevitable discovery is no
answer (*State v. Daugherty*, 931 S.W.2d 268). -/
def taintBroken (e : Evidence) : Bool :=
  ((e.interveningEvent || e.followsLawfulAdmission) && !e.flagrantMisconduct) ||
  e.independentSource

/-- Art. 38.23 keeps the evidence out, as the text stood when it was obtained.
Its source, art. 727a, took effect 7 June 1925 and governed trials from then
(*Odenthal v. State*, 106 Tex. Crim. 1); before, *Welchek v. State* let such
evidence in. -/
def excludedOn (obtained : Day) (e : Evidence) : Bool :=
  (decide (date 1925 6 7 ≤ obtained) ||
    e.trialBegan.any (fun t => decide (date 1925 6 7 ≤ t))) &&
  violationOn obtained e && obtainedByViolation e && standing e && !taintBroken e &&
  !(decide (date 1987 9 1 ≤ obtained) && s3823b e)

/-- The same under the current text. -/
def excluded (e : Evidence) : Bool := excludedOn currentDay e

/-- (a) second paragraph: the jury is instructed where the evidence before it
raises a fact dispute, affirmatively contested (not by questions alone), that is
material: the answer changes with which version is true (*Madden v. State*, 242
S.W.3d 504). -/
def instruction3823On (obtained : Day) (stateVersion otherVersion : Evidence)
    (contestedByEvidence : Bool) : Bool :=
  contestedByEvidence && excludedOn obtained stateVersion != excludedOn obtained otherVersion

/-! ## 7. Art. 38.14: testimony of an accomplice -/

/-- A witness who may be an accomplice. -/
structure Witness where
  /-- Testifies at trial; an out-of-court statement is not "testimony of an
  accomplice" (*Bingham v. State*, 913 S.W.2d 208). -/
  testifiesAtTrial : Bool := true
  /-- Testifies only to other offenses at the punishment stage (*Jones v.
  State*, 982 S.W.2d 386). -/
  onlyExtraneousAtPunishment : Bool := false
  /-- Charged with the same offense or a lesser included one, even if the charge
  was later dropped for the testimony. -/
  chargedSameOrLesser : Bool := false
  /-- Did something before or during the offense that promoted it. -/
  affirmativeAct : Bool := false
  /-- Meant the offense to happen, or had its culpable mental state. -/
  sharedIntent : Bool := false
  /-- The evidence about that act or intent conflicts. -/
  participationDisputed : Bool := false
  /-- Was there, knew, failed to report, or helped conceal only afterwards. -/
  onlyPresentKnewOrHelpedAfter : Bool := false
  /-- Liable under Penal Code § 7.02(b): agreed to commit one felony, and this
  one was committed in furtherance of it and should have been anticipated,
  "though having no intent to commit it". -/
  liableAsConspirator : Bool := false
  /-- Knowing of the offense, did something unlawful about it afterwards: hid
  the offender, dealt in the goods. It counts only for offenses before 1 January
  1974. -/
  unlawfulPartAfter : Bool := false
  /-- The State called him and relies on his testimony. -/
  calledByState : Bool := true
  deriving DecidableEq, Repr

inductive AccompliceStatus where
  | asMatterOfLaw
  /-- For the jury to decide. -/
  | questionOfFact
  | notAccomplice
  deriving DecidableEq, Repr

/-- An accomplice is one who could be charged with the offense or a lesser
included one, as a direct party or as a conspirator (§ 7.02(b); *Zamora v.
State*, 411 S.W.3d 504). Presence, knowledge and help only afterwards do not
make one. Before 1 January 1974 the Penal Code also had accessories after the
fact, and an accomplice witness was anyone connected with the crime as
principal, accomplice or accessory by an unlawful act or omission before,
during or after it (stated in *Paulus v. State*, 633 S.W.2d 827). Juveniles are
included (*Blake v. State*, 971 S.W.2d 451). The day is the day of the
offense. -/
def accompliceStatusOn (offense : Day) (w : Witness) : AccompliceStatus :=
  if w.chargedSameOrLesser then .asMatterOfLaw
  else if (w.affirmativeAct && w.sharedIntent) || w.liableAsConspirator ||
      (decide (offense < date 1974 1 1) && w.unlawfulPartAfter) then
    if w.participationDisputed then .questionOfFact else .asMatterOfLaw
  else .notAccomplice

/-- The same for an offense under the present Penal Code. -/
def accompliceStatus (w : Witness) : AccompliceStatus := accompliceStatusOn (date 2026 9 1) w

/-- A piece of evidence other than the accomplice's testimony. -/
inductive Item where
  /-- A witness, not an accomplice, puts him in the commission of the offense. -/
  | eyewitness
  /-- Fingerprint, DNA, ballistics or the like tying him to it. -/
  | physicalTrace
  /-- The stolen property or the weapon found with him. -/
  | fruitsOrWeapon
  /-- His own confession or incriminating admission. -/
  | ownAdmission
  /-- His own call, writing or payment, proved by others, that concerns the
  arranging of the offense or the victim's movements. -/
  | tiedToPreparation
  /-- With the accomplice at or near the time and place of the offense. -/
  | withAccompliceNearOffense
  | presentNearScene
  /-- Flight, hiding things, a false account. -/
  | suspiciousConduct
  | motiveOrOpportunity
  /-- Association with the accomplice, not tied to the time of the offense. -/
  | associationOnly
  /-- Shows only that the offense was committed. -/
  | offenseOccurred
  /-- Another accomplice's testimony or statement. -/
  | anotherAccomplice
  deriving DecidableEq, Repr

/-- Connects by itself. -/
def Item.connects : Item → Bool
  | .eyewitness | .physicalTrace | .fruitsOrWeapon | .ownAdmission | .tiedToPreparation => true
  | _ => false

def Item.proximity : Item → Bool
  | .withAccompliceNearOffense | .presentNearScene => true
  | _ => false

/-- "other evidence tending to connect the defendant with the offense
committed": a direct link (including the accused's own acts in arranging it, so
that one who never came near the scene can be connected: *Paulus v. State*, 633
S.W.2d 827), or presence near the offense with suspicious
circumstances (*Smith v. State*, 332 S.W.3d 425; *Malone v. State*, 253 S.W.3d
253). Presence, motive or association alone do not; the other evidence need
not prove guilt. "the corroboration is not sufficient if it merely shows the
commission of the offense"; accomplices do not corroborate one another. -/
def tendsToConnect (items : List Item) : Bool :=
  items.any Item.connects ||
  (items.any Item.proximity && items.contains .suspiciousConduct)

/-- Does art. 38.14 ask for corroboration of this witness, for an offense on
that day? A conviction is had "upon the testimony" the State relies on: a
witness the State did not call needs none (*Selman v. State*, 807 S.W.2d 310). -/
def corroborationRequiredOn (offense : Day) (w : Witness) : Bool :=
  w.testifiesAtTrial && !w.onlyExtraneousAtPunishment && w.calledByState &&
  accompliceStatusOn offense w == .asMatterOfLaw

/-- The same for an offense under the present Penal Code. -/
def corroborationRequired (w : Witness) : Bool := corroborationRequiredOn (date 2026 9 1) w

/-- "A conviction cannot be had upon the testimony of an accomplice unless
corroborated". Where status is for the jury it may find him no accomplice, so
the evidence is not insufficient as a matter of law. -/
def maySustainConvictionOn (offense : Day) (w : Witness) (items : List Item) : Bool :=
  !corroborationRequiredOn offense w || tendsToConnect items

/-- The same for an offense under the present Penal Code. -/
def maySustainConviction (w : Witness) (items : List Item) : Bool :=
  maySustainConvictionOn (date 2026 9 1) w items

/-- What the jury is told about the witness. -/
inductive AccompliceCharge where
  | instructAccomplice | submitStatusToJury | none
  deriving DecidableEq, Repr

def accompliceChargeOn (offense : Day) (w : Witness) : AccompliceCharge :=
  if !w.testifiesAtTrial || w.onlyExtraneousAtPunishment || !w.calledByState then .none
  else match accompliceStatusOn offense w with
    | .asMatterOfLaw => .instructAccomplice
    | .questionOfFact => .submitStatusToJury
    | .notAccomplice => .none

/-- The same for an offense under the present Penal Code. -/
def accompliceCharge (w : Witness) : AccompliceCharge := accompliceChargeOn (date 2026 9 1) w

/-! ## 8. Dated sections -/

/-- Art. 38.22: §§ 1–3, 8 and 9 are dated as the module doc says. Art. 38.23:
(b) from 1987, the exclusion from 1925. Art. 38.14 is unchanged since 1965;
who is an accomplice is dated by offense. Art. 38.21: voluntariness is
applied alike at all dates, as due process and case law require. Arts. 2B.0201
and 2B.0202 restate former art. 2.32 without substantive change (H.B. 4504). -/
def versioned : List (Code × String) :=
  [(.CR, "38.21"), (.CR, "38.22"), (.CR, "38.23"), (.CR, "38.14"), (.CR, "2B.0201"),
   (.CR, "2B.0202")]

/-! ## 9. What follows -/

/-- An involuntary statement is out for every purpose, at every date. -/
theorem involuntary_never_admissible (made : Day) (x : Statement) (h : involuntary x = true) :
    admissibleOn made x = false := by
  simp [admissibleOn, barsOn, h]

/-- Misstating the evidence changes nothing by itself. -/
theorem misstatement_irrelevant (made : Day) (x : Statement) (b : Bool) :
    barsOn made { x with officerMisstatedEvidence := b } = barsOn made x := rfl

/-- Inevitable discovery is no exception. -/
theorem inevitable_discovery_irrelevant (d : Day) (e : Evidence) (b : Bool) :
    excludedOn d { e with wouldHaveBeenFound := b } = excludedOn d e := rfl

/-- A private person has no good-faith exception. -/
theorem private_person_no_good_faith (e : Evidence) (h : e.getter = .privatePerson) :
    s3823b e = false := by
  simp [s3823b, h]

/-- Another accomplice and proof of the crime itself never corroborate. -/
theorem accomplices_and_corpus_never_corroborate (items : List Item)
    (h : ∀ i ∈ items, i = .anotherAccomplice ∨ i = .offenseOccurred) :
    tendsToConnect items = false := by
  have h1 : items.any Item.connects = false := by
    rw [List.any_eq_false]
    intro i hi
    rcases h i hi with rfl | rfl <;> simp [Item.connects]
  have h2 : items.any Item.proximity = false := by
    rw [List.any_eq_false]
    intro i hi
    rcases h i hi with rfl | rfl <;> simp [Item.proximity]
  simp [tendsToConnect, h1, h2]

/-- A volunteered statement to an officer, in handcuffs, unwarned and unrecorded. -/
example : admissible
    { prompt := .volunteered, custody := { formallyArrested := true } } = true := by decide

/-- The same asked for: barred by *Miranda* and by § 3(a). -/
example : bars { custody := { formallyArrested := true } } = [.miranda, .notRecorded] := by decide

/-- A recorded, warned, waived station-house statement in a murder case. -/
def recordedConfession : Statement :=
  { custody := { formallyArrested := true, atPoliceStation := true },
    warnings := Warnings.full, answeredAfterWarnings := true,
    recording := some {}, offenseSection := "19.02", inPlaceOfDetention := true }

example : admissible recordedConfession = true := by decide

/-- Leaving out the right to terminate passes *Miranda* and fails art. 38.22. -/
example : bars { recordedConfession with
    warnings := { Warnings.full with terminate := false } } = [.recordingRequirements] := by decide

/-- A clear request for a lawyer, then more questions. -/
example : bars { recordedConfession with
    invocation := .lawyerClear, questionedAfterInvocation := true } = [.invocation] := by decide

/-- "Maybe I should get a lawyer" invokes nothing, since 1994. -/
example : admissible { recordedConfession with
    invocation := .lawyerEquivocal, questionedAfterInvocation := true } = true := by decide

example : invocationViolatedOn (date 1976 7 12) { recordedConfession with
    invocation := .lawyerEquivocal, questionedAfterInvocation := true } = true := by decide

/-- Probable cause made known at the station is not custody by itself. -/
example : inCustody { probableCauseManifested := true, atPoliceStation := true } = false := by
  decide

/-- An unrecorded statement that led police to a weapon they did not know of is
saved from § 3(a) by § 3(c), and barred by § 9 in a murder case since 2018. -/
def ledToWeapon : Statement :=
  { recordedConfession with
    recording := Option.none, assertsFactAboutOffense := true, factFoundTrue := true }

example : admissibleOn (date 2015 1 1) ledToWeapon = true := by decide
example : barsOn (date 2019 1 1) ledToWeapon = [.listedOffenseUnrecorded] := by decide

/-- § 3(c) takes a true fact that tends to show his guilt. A cap found where he
says another man dropped it does not lift § 3(a). -/
def ledToOthersCap : Statement :=
  { ledToWeapon with offenseSection := "29.03", factTendsToShowGuilt := false }

example : bars ledToOthersCap = [.notRecorded] := by decide
example : admissible { ledToOthersCap with factTendsToShowGuilt := true } = true := by decide

/-- § 9(1): an altered recording, or one begun late or stopped early, is not the
recording art. 2B.0202(a) requires, for a written statement too. -/
example : bars { recordedConfession with
    medium := .written, recording := some { accurate := false, unaltered := false } } =
    [.listedOffenseUnrecorded] := by decide
example : bars { recordedConfession with
    recording := some { unaltered := false },
    assertsFactAboutOffense := true, factFoundTrue := true } =
    [.listedOffenseUnrecorded] := by decide
example : bars { recordedConfession with recording := some { authentic := false } } =
    [.listedOffenseUnrecorded] := by decide
example : bars { recordedConfession with recording := some { beganByEntryOrWarning := false } } =
    [.listedOffenseUnrecorded] := by decide
example : bars { recordedConfession with medium := .written, recording := some { ranToEnd := false } } =
    [.listedOffenseUnrecorded] := by decide
/-- Art. 2B.0201(1): audio alone serves only where video is unavailable. -/
example : bars { recordedConfession with recording := some { audiovisual := false } } =
    [.listedOffenseUnrecorded] := by decide
example : admissible { recordedConfession with
    recording := some { audiovisual := false, audiovisualUnavailable := true } } = true := by decide
/-- § 9(2): good cause excuses it, as where the equipment stopped unnoticed. -/
example : admissible { recordedConfession with
    medium := .written, recording := some { ranToEnd := false },
    goodCause := some .equipmentFailure } = true := by decide

/-- In 1979 even a perfect recording came in only to impeach. -/
example : barsOn (date 1979 6 1) recordedConfession = [.impeachmentOnly] := by decide
example : admissibleOn (date 1979 6 1)
    { recordedConfession with offeredFor := .impeachment } = true := by decide

/-- § 3(d) reaches that impeachment use from 15 May 1979. -/
example : barsOn (date 1980 6 1)
    { recordedConfession with offeredFor := .impeachment, deafAccused := true } =
    [.noInterpreter] := by decide
example : barsOn (date 1980 6 1) { recordedConfession with deafAccused := true } =
    [.impeachmentOnly, .noInterpreter] := by decide
example : admissibleOn (date 1980 6 1)
    { recordedConfession with
      offeredFor := .impeachment, deafAccused := true, qualifiedInterpreter := true } = true := by
  decide
example : admissibleOn (date 1979 5 14)
    { recordedConfession with offeredFor := .impeachment, deafAccused := true } = true := by decide

/-- A signed statement in a language the accused cannot read: within § 1 until
2013, outside it since. -/
example : s3822_1On (date 2012 1 1) { languageUnderstood := false } = true := by decide
example : s3822_1On (date 2014 1 1) { languageUnderstood := false } = false := by decide

/-- A traffic stop on a violation nobody saw. -/
example : excluded { act := .stop } = true := by decide
example : excluded { act := .stop, sawTrafficViolation := true } = false := by decide

/-- Whether the officer saw it is disputed: instruction. -/
example : instruction3823On currentDay { act := .stop, sawTrafficViolation := true }
    { act := .stop } true = true := by decide

/-- A sworn, factual affidavit behind a warrant void in form: excused from 1987,
not before. -/
def defectiveWarrant : Evidence :=
  { act := .homeSearch, warrant := some { formalDefect := true } }

example : excludedOn (date 1990 1 1) defectiveWarrant = false := by decide
example : excludedOn (date 1985 1 1) defectiveWarrant = true := by decide

/-- An unsworn affidavit is not excused. -/
example : excluded { act := .bloodDraw, warrant := some { affidavitSworn := false } } = true := by
  decide

/-- A burglar's find is excluded; a lawful private search is not. -/
example : excluded { getter := .privatePerson, brokeStatute := true } = true := by decide
example : excluded { getter := .privatePerson, act := .homeSearch } = false := by decide

/-- A warrant on the justice's own view needs no oath; one on a complaint does. -/
example : validWarrant { affidavitSworn := false, onMagistratesView := true } = true := by decide
example : validWarrant { affidavitSworn := false } = false := by decide

/-- A frisk on facts that he is armed; opening a matchbox is not a frisk. -/
example : excluded { act := .personSearch, weaponsFrisk := true, specificFacts := true } = false := by
  decide
example : excluded { act := .personSearch, specificFacts := true } = true := by decide

/-- Contraband seen from the street does not open the yard. -/
example : excluded { act := .homeSearch, plainView := true } = true := by decide

/-- A codefendant and the body do not convict; presence plus flight may. -/
example : maySustainConviction { chargedSameOrLesser := true }
    [.anotherAccomplice, .offenseOccurred, .motiveOrOpportunity] = false := by decide
example : maySustainConviction { chargedSameOrLesser := true }
    [.withAccompliceNearOffense, .suspiciousConduct] = true := by decide
example : maySustainConviction { onlyPresentKnewOrHelpedAfter := true } [] = true := by decide

/-- A dealer in the stolen goods needed corroboration before 1974. -/
example : maySustainConvictionOn (date 1967 1 11) { unlawfulPartAfter := true } [] = false := by
  decide
example : maySustainConvictionOn (date 1975 1 11) { unlawfulPartAfter := true } [] = true := by
  decide

namespace CaseLaw

/-- `s3822_2a`, `mirandaViolated`. -/
def usedAgainstEquivalent : OpenQuestion where
  sections := [(.CR, "38.22")]
  question := "When only one of the warnings of § 2(a)(1) (\"used against him at his trial\") \
    and (a)(2) (\"used as evidence against him in court\") is given, is the other satisfied, \
    for a written statement as for an oral one (§ 3(e)(2))?"
  assumed := "Yes: either one serves for both (`s3822_2a`)."

theorem usedAgainstEquivalent_settled : Settled usedAgainstEquivalent := sorry

/-- `statutoryBars`. -/
def deafImpeachmentBefore1981 : OpenQuestion where
  sections := [(.CR, "38.22")]
  question := "From 15 May 1979 to 31 August 1981, did § 3(d) keep out a deaf accused's recorded \
    oral statement, warned without a qualified interpreter, when offered only to impeach him, \
    although § 5 says nothing in the article precludes a voluntary statement bearing on his \
    credibility?"
  assumed := "Yes: impeachment was then a use under § 3(a), and § 3(d) reaches a statement \
    \"under ... Section 3(a)\" (`statutoryBars`)."

theorem deafImpeachmentBefore1981_settled : Settled deafImpeachmentBefore1981 := sorry

/-- `s3822_9bars`, `statutoryBars`. -/
def section9Impeachment : OpenQuestion where
  sections := [(.CR, "38.22")]
  question := "Does § 9 keep an unrecorded but voluntary statement out even when offered only \
    on the accused's credibility, which § 5 otherwise permits?"
  assumed := "Yes: § 9 applies \"notwithstanding any other provision of this article\"."

theorem section9Impeachment_settled : Settled section9Impeachment := sorry

/-- `invocationViolatedOn`. -/
def equivocalBeforeDavis : OpenQuestion where
  sections := [(.CR, "38.22")]
  question := "Before Davis v. United States (1994), did an equivocal mention of counsel stop all \
    questioning in Texas, or allow questions to clarify it?"
  assumed := "It stopped questioning, as in Ochoa v. State (1978)."

theorem equivocalBeforeDavis_settled : Settled equivocalBeforeDavis := sorry

/-- `violationOn`. -/
def unwarnedBeforeBaker : OpenQuestion where
  sections := [(.CR, "38.23")]
  question := "From what day does a failure of Miranda warnings alone stop excluding, under art. \
    38.23, what was got by the questioning?"
  assumed := "From 1997, the year of Baker v. State (its day is not used; 1 January stands for it); \
    before, such evidence is excluded, as in Ancira v. State (1974)."

theorem unwarnedBeforeBaker_settled : Settled unwarnedBeforeBaker := sorry

/-- `justifiedOn`. -/
def trunkAfterRoss : OpenQuestion where
  sections := [(.CR, "38.23")]
  question := "Since United States v. Ross (1 June 1982), does contraband seen or smelled in the \
    passenger compartment alone justify searching the trunk?"
  assumed := "Yes; before that day, no (Gill v. State)."

theorem trunkAfterRoss_settled : Settled trunkAfterRoss := sorry

/-- `justifiedOn`. -/
def inventoryContainers : OpenQuestion where
  sections := [(.CR, "38.23")]
  question := "May an inventory open a closed container where department policy provides for it? \
    Florida v. Wells allows it under the Fourth Amendment; the plurality in Autran v. State does not \
    under art. I, § 9."
  assumed := "No: an inventory never justifies opening a closed container."

theorem inventoryContainers_settled : Settled inventoryContainers := sorry

/-- `justifiedOn`. -/
def stolenPropertySearch : OpenQuestion where
  sections := [(.CR, "38.23"), (.CR, "18.16")]
  question := "Art. 18.16 speaks of seizing stolen property. Does it also let an officer open a \
    vehicle he has reasonable ground to believe stolen?"
  assumed := "Yes, as in Taylor v. State (1967)."

theorem stolenPropertySearch_settled : Settled stolenPropertySearch := sorry

end CaseLaw

end TxLaw.Rules.CR.StatementsAndSuppression
