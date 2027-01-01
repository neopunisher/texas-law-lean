import TxLaw.Rules.Core

/-!
# DNA in criminal cases: CCP ch. 64 and art. 38.43, Government Code ch. 411 subch. G

* **Code of Criminal Procedure ch. 64**: a convicted person's motion for
  forensic DNA testing: counsel, what evidence may be tested, what the court
  must find and what the person must show, the comparison of unknown profiles,
  the finding afterwards and the appeal.
* **Art. 38.43**: keeping biological evidence, destroying it on notice, and the
  testing required before a death penalty trial.
* **Government Code §§ 411.141–411.154**: who must give a sample for the state
  DNA database, what the database may be used for, expunction, and the offense
  of disclosing a DNA record.

**Dated.** Art. 64.01(b) and art. 64.03(a) changed. The 2007, 2011 and 2015
acts say they apply to a motion *filed* on or after the effective date, so the
version is picked by the filing day (`versionOn`), read from the enrolled bills
in `data/raw/session-laws/`. HB 3872 (2017) has no such clause; keying it on the
filing day too is an assumption (`CaseLaw.pendingMotions2017`):

| Version | Motions filed from | Act | What it says |
|---|---|---|---|
| `v2003` | 1 September 2003 | (text struck by SB 122 and HB 1573) | evidence "containing biological material"; untested evidence only if no test was available or capable, or through no fault of the person |
| `v2011` | 1 September 2011 | SB 122, HB 1573 | any untested evidence |
| `v2015` | 1 September 2015 | SB 487 | adds "reasonable likelihood" that it holds biological material |
| `v2017` | 15 June 2017 | HB 3872 | adds evidence tested by a laboratory in a faulty-testing period, art. 64.03(b-1) |

Motions filed before 1 September 2003 are not modelled. The dated rules cover
arts. 64.01(b) and 64.03(a) and (b-1); the other definitions read the current
text. In particular art. 64.03(b)'s "confession or similar admission" words date
from 1 September 2007 (HB 681), so before then only a plea was named.

**From the Court of Criminal Appeals**, followed by the definitions:

* identity is an issue when exculpatory results would prove innocence, although
  the victim knew and identified the person or he pleaded guilty (*Blacklock v.
  State*, 235 S.W.3d 231 (2007));
* before 1 September 2015 the material had to be proved to exist, not shown to
  be probable (*State v. Swearingen*, 424 S.W.3d 32 (2014));
* testing is not authorized to affect only the punishment (*Ex parte Gutierrez*,
  337 S.W.3d 883 (2011)).

These are recorded in words here rather than as `Ruling`s, because the opinions
are not among the files `tools/check_rulings.py` reads.

**Where the text gives two answers or none** (each a theorem):

* art. 64.03(a) allows testing "only if" the person shows (a)(2), while (b-1)
  says the court "shall order" it for faulty-laboratory evidence "regardless" of
  (a)(2) (`faulty_lab_two_answers`);
* art. 38.43(c)(1) keeps evidence "for not less than 40 years, or until any
  applicable statute of limitations has expired" without saying which ends
  first governs; (c-1) says "whichever period is longer";
* art. 38.43(d)'s notice procedure does not say that the retention periods of
  (c) must have run (a silence more than a contradiction: (d) says "may destroy
  ... but only if");
* art. 38.43(c) sets no period when there is no unapprehended actor and no
  conviction or adjudication (an acquittal, a pending case);
* Gov't Code § 411.1471(e) has an arrestee's record expunged after acquittal,
  dismissal or actual-innocence relief, and says nothing of an arrest that is
  never charged.

**Weekends and holidays.** Gov't Code § 311.014(b), which carries the last day of
"any period" past a weekend or legal holiday, reaches these later acts (§ 311.002(2)).
`counselDeadlineOn`, `stateResponseDeadlineOn` and `forwardResultsByOn` apply it;
`counselDeadline`, `stateResponseDeadline` and `forwardResultsBy` are the day the
article names. Art. 38.43(d)'s time to object is extended too
(`lastDayToObject`; see `CaseLaw.objectionPeriodOnAWeekend`).

**Not modelled.** Whether testing is feasible; Rule 702; the writ remedy of art.
11.0731; accreditation under art. 38.01; laboratory regulation under § 411.144
and the DNA fee of § 411.145; art. 11.071. This is a reading aid, not legal
advice.
-/

namespace TxLaw.Rules.CR.DnaTesting

def cites : List (Code × String) :=
  [(.CR, "64.01"), (.CR, "64.011"), (.CR, "64.02"), (.CR, "64.03"), (.CR, "64.035"),
   (.CR, "64.04"), (.CR, "64.05"), (.CR, "38.43"),
   (.GV, "411.141"), (.GV, "411.142"), (.GV, "411.143"), (.GV, "411.1431"),
   (.GV, "411.146"), (.GV, "411.147"), (.GV, "411.1471"), (.GV, "411.1473"),
   (.GV, "411.148"), (.GV, "411.149"), (.GV, "411.151"), (.GV, "411.153"),
   (.GV, "311.002"), (.GV, "311.014")]

#guard citesExist cites

/-! ## 1. Ch. 64: which text -/

inductive Version where
  | v2003 | v2011 | v2015 | v2017
  deriving DecidableEq, Repr

/-- The day each version took effect. -/
def Version.since : Version → Day
  | .v2003 => date 2003 9 1
  | .v2011 => date 2011 9 1
  | .v2015 => date 2015 9 1
  | .v2017 => date 2017 6 15

def Version.all : List Version := [.v2003, .v2011, .v2015, .v2017]

/-- The version for a motion filed on `filed`; `none` before 1 September 2003. -/
def versionOn (filed : Day) : Option Version := inForceOn Version.since Version.all filed

example : versionOn (date 2017 6 15) = some .v2017 := by decide
example : versionOn (date 2015 8 31) = some .v2011 := by decide
example : versionOn (date 2003 8 31) = none := by decide

/-! ## 2. Art. 64.01: the evidence and the motion -/

/-- One item the person asks to have tested. -/
structure Item where
  /-- "secured in relation to the offense that is the basis of the challenged
  conviction". 64.01(b) -/
  securedForThisOffense : Bool := true
  /-- "was in the possession of the state during the trial of the offense". 64.01(b) -/
  inStatePossessionAtTrial : Bool := true
  /-- "was not previously subjected to DNA testing" is this `false`. -/
  previouslyTested : Bool := false
  /-- Before 2011: testing was not available at trial. -/
  testingUnavailableThen : Bool := false
  /-- Before 2011: testing was available but "not technologically capable of
  providing probative results". -/
  testingIncapableThen : Bool := false
  /-- Before 2011: not tested "through no fault of the convicted person, for
  reasons that are of a nature such that the interests of justice require DNA
  testing". The court's finding. -/
  noFaultInterestOfJustice : Bool := false
  /-- Newer techniques give "a reasonable likelihood of results that are more
  accurate and probative". 64.01(b)(2)(A) -/
  newerTechniqueMoreProbative : Bool := false
  /-- Tested at a laboratory that stopped DNA testing after a Forensic Science
  Commission audit found faulty practices, "during the period identified in the
  audit". 64.01(b)(2)(B) -/
  testedInFaultyPeriod : Bool := false
  /-- Proved to contain biological material. Before 2015 the motion reached only
  "evidence containing biological material"; since 2011 fingernail scrapings and
  the other things listed in art. 64.01(a) are biological material by
  definition. -/
  provedBiologicalMaterial : Bool := true
  deriving DecidableEq, Repr

/-- May the motion ask for this item (art. 64.01(b)) under version `v`? -/
def eligibleIn (v : Version) (i : Item) : Bool :=
  i.securedForThisOffense && i.inStatePossessionAtTrial &&
    (match v with
      | .v2003 | .v2011 => i.provedBiologicalMaterial
      | .v2015 | .v2017 => true) &&
    ((!i.previouslyTested &&
        match v with
        | .v2003 => i.testingUnavailableThen || i.testingIncapableThen || i.noFaultInterestOfJustice
        | _ => true)
      || (i.previouslyTested &&
        (i.newerTechniqueMoreProbative || (v == .v2017 && i.testedInFaultyPeriod))))

/-- A reason offered for finding that identity "was or is" not an issue. -/
inductive IdentityReason where
  | pleaOfGuiltyOrNolo
  | confessionOrAdmission
  /-- Something else in the case: a defense at trial that admitted the act, or
  proof that the person was a party whoever's material it is. -/
  | other
  deriving DecidableEq, Repr

/-- Is identity an issue? Art. 64.03(b): the court may not find that it is not
"solely on the basis of" a plea, confession or admission. And the person "can
make identity an issue by showing that exculpatory DNA tests would prove his
innocence" (*Blacklock v. State*). -/
def identityIssue (reasonsAgainst : List IdentityReason) (wouldProveInnocence : Bool) : Bool :=
  wouldProveInnocence || !reasonsAgainst.any (· == .other)

/-- A plea and a confession together still do not remove the issue. -/
theorem plea_and_confession_leave_identity (b : Bool) :
    identityIssue [.pleaOfGuiltyOrNolo, .confessionOrAdmission] b = true := by
  cases b <;> rfl

/-- One motion under ch. 64 and what the court finds on it. -/
structure Motion where
  /-- The day it was filed. -/
  filed : Day
  item : Item
  /-- Accompanied by the convicted person's sworn affidavit. 64.01(a-1) -/
  swornAffidavit : Bool := true
  /-- The evidence "still exists and is in a condition making DNA testing possible". 64.03(a)(1)(A)(i) -/
  existsAndTestable : Bool
  /-- A chain of custody showing it has not been substituted, tampered with,
  replaced or materially altered. (a)(1)(A)(ii) -/
  chainOfCustody : Bool
  /-- "a reasonable likelihood that the evidence contains biological material
  suitable for DNA testing". (a)(1)(B), asked since 2015 -/
  likelyHasBiologicalMaterial : Bool
  /-- The reasons, if any, for finding identity not an issue. (a)(1)(C), (b) -/
  againstIdentity : List IdentityReason := []
  /-- Results excluding the person as the donor would prove innocence, as where
  the material is a lone attacker's. -/
  exclusionWouldProveInnocence : Bool := false
  /-- How likely the person has shown it to be, in percent, that he "would not
  have been convicted if exculpatory results had been obtained". The court's
  finding; (a)(2)(A) asks a preponderance, more than 50. -/
  percentNotConvicted : Nat
  /-- The request is "made to unreasonably delay the execution of sentence or
  administration of justice". (a)(2)(B) -/
  madeToDelay : Bool := false
  deriving DecidableEq, Repr

/-! ## 3. Art. 64.03: may and must the court order testing? -/

/-- (a)(1) in version `v`. -/
def findingsA1 (v : Version) (m : Motion) : Bool :=
  m.existsAndTestable && m.chainOfCustody &&
    identityIssue m.againstIdentity m.exclusionWouldProveInnocence &&
    match v with
    | .v2003 | .v2011 => true
    | .v2015 | .v2017 => m.likelyHasBiologicalMaterial

/-- (a)(2): both, by a preponderance of the evidence. -/
def showingA2 (m : Motion) : Bool := decide (50 < m.percentNotConvicted) && !m.madeToDelay

/-- An even chance is not a preponderance. -/
theorem even_chance_fails (m : Motion) (h : m.percentNotConvicted = 50) : showingA2 m = false := by
  simp [showingA2, h]

/-- Art. 64.03(a): the court "may order forensic DNA testing under this chapter
only if" (a)(1) and (a)(2); the item must also be one 64.01(b) allows, on a
motion with an affidavit. -/
def mayOrderA (v : Version) (m : Motion) : Bool :=
  m.swornAffidavit && eligibleIn v m.item && findingsA1 v m && showingA2 m

/-- Art. 64.03(b-1): "shall order" for faulty-laboratory evidence on (a)(1)
alone, "regardless of whether" (a)(2) is met. -/
def mustOrderB1 (v : Version) (m : Motion) : Bool :=
  v == .v2017 && m.swornAffidavit && eligibleIn v m.item && m.item.previouslyTested &&
    m.item.testedInFaultyPeriod && findingsA1 v m

/-- Must testing be ordered: under (c), or under (b-1), taken to control (see
`CaseLaw.faultyLabControls`). -/
def mustOrderIn (v : Version) (m : Motion) : Bool := mayOrderA v m || mustOrderB1 v m

/-- `mustOrderIn` the version for the motion's filing day. -/
def mustOrder (m : Motion) : Option Bool := (versionOn m.filed).map (mustOrderIn · m)

/-- Without a preponderance, and apart from the faulty-laboratory route, no
testing is ordered. -/
theorem no_preponderance_no_testing (v : Version) (m : Motion)
    (h : m.percentNotConvicted ≤ 50) (hb : m.item.testedInFaultyPeriod = false) :
    mustOrderIn v m = false := by
  have h2 : showingA2 m = false := by
    simp [showingA2, Nat.not_lt.mpr h]
  simp [mustOrderIn, mayOrderA, mustOrderB1, h2, hb]

/-- A motion that meets (a)(1), on faulty-laboratory evidence, made to delay. -/
def faultyLabDelay : Motion :=
  { filed := date 2018 1 1,
    item := { previouslyTested := true, testedInFaultyPeriod := true },
    existsAndTestable := true, chainOfCustody := true, likelyHasBiologicalMaterial := true,
    percentNotConvicted := 0, madeToDelay := true }

/-- **Two answers**: (a) forbids the order, (b-1) commands it. -/
theorem faulty_lab_two_answers :
    mayOrderA .v2017 faultyLabDelay = false ∧ mustOrderB1 .v2017 faultyLabDelay = true := by decide

/-! ## 4. The rest of ch. 64 -/

/-- Art. 64.01(c): appoint counsel when the person says he wishes to move, there
are reasonable grounds and he is indigent. A guardian is entitled likewise
(64.011). -/
def mustAppointCounsel (wishesToMove reasonableGrounds indigent : Bool) : Bool :=
  wishesToMove && reasonableGrounds && indigent

/-- Gov't Code § 311.014(b): a last day that is a Saturday, Sunday or legal
holiday is carried to "the next day that is not" one. `holiday` marks the legal
holidays. -/
def extended (holiday : Holidays) (d : Day) : Day :=
  d.rollPast fun x => isWeekend x || holiday x

/-- "not later than the 45th day after" the later of the two findings; the day the
article names (`counselDeadlineOn` for the last day an appointment is timely). -/
def counselDeadline (groundsFound indigencyFound : Day) : Day :=
  ⟨max groundsFound.n indigencyFound.n + 45⟩

/-- `counselDeadline` with § 311.014(b). -/
def counselDeadlineOn (holiday : Holidays) (groundsFound indigencyFound : Day) : Day :=
  extended holiday (counselDeadline groundsFound indigencyFound)

-- Day 45 after 7 January 2026 is Saturday 21 February: Monday the 23rd is in time.
#guard counselDeadline (date 2026 1 7) (date 2026 1 7) == date 2026 2 21
#guard counselDeadlineOn noHolidays (date 2026 1 7) (date 2026 1 7) == date 2026 2 23
#guard counselDeadlineOn (· == date 2026 2 23) (date 2026 1 7) (date 2026 1 7) == date 2026 2 24

/-- Art. 64.02(a)(2): the State delivers the evidence or explains in writing by
"the 60th day after the date the motion is served". The court may then proceed
whether or not it answered (b). -/
def stateResponseDeadline (served : Day) : Day := ⟨served.n + 60⟩

/-- `stateResponseDeadline` with § 311.014(b): the last day of the "response period",
after which the court may proceed under art. 64.03 (64.02(b)). -/
def stateResponseDeadlineOn (holiday : Holidays) (served : Day) : Day :=
  extended holiday (stateResponseDeadline served)

-- Day 60 after 7 January 2026 is Sunday 8 March: the period is open through Monday.
#guard stateResponseDeadline (date 2026 1 7) == date 2026 3 8
#guard stateResponseDeadlineOn noHolidays (date 2026 1 7) == date 2026 3 9

/-- Art. 64.03(e): the court forwards the results to DPS "not later than the
30th day after the conclusion of a proceeding". -/
def forwardResultsBy (concluded : Day) : Day := ⟨concluded.n + 30⟩

/-- `forwardResultsBy` with § 311.014(b). -/
def forwardResultsByOn (holiday : Holidays) (concluded : Day) : Day :=
  extended holiday (forwardResultsBy concluded)

-- Day 30 after 2 January 2026 is Sunday 1 February.
#guard forwardResultsBy (date 2026 1 2) == date 2026 2 1
#guard forwardResultsByOn noHolidays (date 2026 1 2) == date 2026 2 2

/-- Laboratories the court may use. 64.03(c) -/
inductive Laboratory where
  | dps | underDpsContract | accredited | unaccredited
  deriving DecidableEq, Repr

/-- (c): DPS, its contractor, or "on the request of the convicted person,
another laboratory" that is accredited. -/
def mayUseLab (personRequests : Bool) : Laboratory → Bool
  | .dps | .underDpsContract => true
  | .accredited => personRequests
  | .unaccredited => false

/-- (d): is the State liable for the cost of testing at another laboratory? Only
if "good cause" is shown; "A political subdivision of the state is not liable
... regardless". `none` for DPS and its contract laboratories, about whose cost
(d) says nothing. -/
def stateLiableForCost (l : Laboratory) (goodCause : Bool) : Option Bool :=
  match l with
  | .dps | .underDpsContract => Option.none
  | .accredited | .unaccredited => some goodCause

/-- Art. 64.035: compare an unidentified profile with CODIS and the DPS database
if the sample meets the submission policies. -/
def mustCompareProfile (tested unidentified meetsSubmissionPolicies : Bool) : Bool :=
  tested && unidentified && meetsSubmissionPolicies

/-- Art. 64.04: the finding after testing is favorable when "it is reasonably
probable that the person would not have been convicted", had the results been
available at trial. The percentage is the court's; "reasonably probable" is read
as more than 50, as in 64.03(a)(2)(A). -/
def favorableFinding (percentNotConvicted : Nat) : Bool := decide (50 < percentNotConvicted)

inductive AppellateCourt where
  | courtOfAppeals | courtOfCriminalAppeals
  deriving DecidableEq, Repr

/-- Art. 64.05: to a court of appeals, except a death-sentenced capital case,
which goes directly to the Court of Criminal Appeals. -/
def appealGoesTo (capitalCase sentencedToDeath : Bool) : AppellateCourt :=
  if capitalCase && sentencedToDeath then .courtOfCriminalAppeals else .courtOfAppeals

/-! ## 5. Art. 38.43: keeping the evidence -/

/-- An item, for art. 38.43(a). -/
structure Specimen where
  /-- "the contents of a sexual assault examination kit". (a)(1) -/
  sexualAssaultKit : Bool := false
  /-- Contains blood, semen, hair, saliva, skin tissue, fingernail scrapings,
  bone, bodily fluids or other identifiable biological material. (a)(2) -/
  containsBiologicalMaterial : Bool := false
  /-- "collected as part of an investigation of an alleged felony". (a)(2) -/
  felonyInvestigation : Bool := false
  /-- It "might reasonably be used" to identify the offender or exclude someone. (a)(2)(A)–(B) -/
  mightIdentifyOrExclude : Bool := false
  deriving DecidableEq, Repr

/-- § 38.43(a): "biological evidence". -/
def biologicalEvidence (s : Specimen) : Bool :=
  s.sexualAssaultKit ||
    (s.containsBiologicalMaterial && s.felonyInvestigation && s.mightIdentifyOrExclude)

/-- What became of the defendant. -/
inductive Disposition where
  /-- No conviction, deferred adjudication or adjudication: not yet tried,
  acquitted, or dismissed. -/
  | none
  | capitalFelonyConviction
  | tdcjConfinement
  | communitySupervision
  | juvenileCommitment
  | juvenileProbation
  deriving DecidableEq, Repr

/-- The state of the case on a given day. -/
structure CaseStatus where
  unapprehendedActor : Bool
  disposition : Disposition := .none
  yearsRetained : Nat := 0
  /-- "any applicable statute of limitations has expired". -/
  limitationsExpired : Bool := false
  executed : Bool := false
  died : Bool := false
  releasedOnParole : Bool := false
  releasedOnMandatorySupervision : Bool := false
  releasedOnJuvenileProbation : Bool := false
  sentenceCompleted : Bool := false
  termCompleted : Bool := false
  deriving DecidableEq, Repr

/-- § 38.43(c)(2): has the event that ends retention happened? `none` when (c)(2)
names no event, because there is no conviction or adjudication. -/
def retentionEnded (s : CaseStatus) : Option Bool :=
  match s.disposition with
  | .none => Option.none
  | .capitalFelonyConviction => some (s.executed || s.died || s.releasedOnParole)
  | .tdcjConfinement => some (s.died || s.sentenceCompleted || s.releasedOnParole ||
      s.releasedOnMandatorySupervision)
  | .communitySupervision => some s.termCompleted
  | .juvenileCommitment => some (s.died || s.sentenceCompleted || s.releasedOnParole ||
      s.releasedOnMandatorySupervision || s.releasedOnJuvenileProbation)
  | .juvenileProbation => some s.termCompleted

/-- § 38.43(c): must the item (not a sexual assault kit) still be kept? For
(c)(1), this reads the two periods as "whichever period is longer", as (c-1)
says for kits (see `CaseLaw.fortyYearsOrLimitations`). `none` when the text sets no period. -/
def mustRetain (s : CaseStatus) : Option Bool :=
  if s.unapprehendedActor then some (decide (s.yearsRetained < 40) || !s.limitationsExpired)
  else (retentionEnded s).map (!·)

/-- The other reading of (c)(1): either period's end is enough. -/
def mustRetainEitherEnds (s : CaseStatus) : Option Bool :=
  if s.unapprehendedActor then some (decide (s.yearsRetained < 40) && !s.limitationsExpired)
  else (retentionEnded s).map (!·)

/-- The two readings of (c)(1) differ once limitations has run inside 40 years. -/
theorem retention_readings_differ :
    ∃ s : CaseStatus, mustRetain s = some true ∧ mustRetainEitherEnds s = some false :=
  ⟨{ unapprehendedActor := true, yearsRetained := 10, limitationsExpired := true }, rfl, rfl⟩

/-- § 38.43(c-1): a sexual assault kit, "not less than 40 years, or until any
applicable statute of limitations has expired, whichever period is longer",
whether or not anyone has been apprehended or charged. -/
def mustRetainKit (yearsRetained : Nat) (limitationsExpired : Bool) : Bool :=
  decide (yearsRetained < 40) || !limitationsExpired

theorem kit_kept_forty_years (y : Nat) (h : y < 40) (l : Bool) : mustRetainKit y l = true := by
  simp [mustRetainKit, h]

/-- **A gap**: (c) sets no period for a case with no unapprehended actor and no
conviction or adjudication. -/
theorem no_period_without_conviction (s : CaseStatus) (h : s.unapprehendedActor = false)
    (d : s.disposition = .none) : mustRetain s = none := by
  simp [mustRetain, retentionEnded, h, d]

/-- The notices of § 38.43(d). Days are those the statute counts from. -/
structure DestructionNotice where
  /-- Mailed to the defendant, his last attorney of record and the convicting court. -/
  mailedToAll : Bool
  /-- The day the officer receives proof that the defendant received notice. (d)(1) -/
  defendantReceiptProved : Option Day
  /-- The day notice was mailed to the last attorney of record. (d)(2) -/
  mailedToAttorney : Day
  /-- The day a written objection was received, if one was. -/
  objectionReceived : Option Day := none
  /-- The legal holidays around the end of the time to object (Gov't Code
  § 311.014(b)). Weekends need not be listed. -/
  legalHolidays : List Day := []
  deriving Repr

/-- The 91st day after the later of the two dates; `none` without proof of the
defendant's receipt. -/
def day91 (n : DestructionNotice) : Option Day :=
  n.defendantReceiptProved.map fun r => ⟨max r.n n.mailedToAttorney.n + 91⟩

/-- The last day a written objection stops the destruction: (d) asks that none be
received "before the 91st day", so the 90th, carried past a weekend or holiday
(§ 311.014(b)). A choice: the time to object is a "period" within § 311.014(b);
see `CaseLaw.objectionPeriodOnAWeekend`. -/
def lastDayToObject (n : DestructionNotice) : Option Day :=
  (day91 n).map fun d => extended n.legalHolidays.contains (d.minus 1)

/-- Are the conditions of (d) met on day `d`? No written objection received by the
last day to object, and that day has passed. -/
def destructionNoticeSatisfied (n : DestructionNotice) (d : Day) : Bool :=
  n.mailedToAll &&
    match lastDayToObject n with
    | some last => decide (last < d) &&
        match n.objectionReceived with
        | some o => !decide (o ≤ last)
        | none => true
    | none => false

/-- Notice received and mailed 2 March 2026: day 90 is Sunday 31 May. -/
def sundayNotice : DestructionNotice :=
  { mailedToAll := true, defendantReceiptProved := some (date 2026 3 2),
    mailedToAttorney := date 2026 3 2 }

-- An objection on Monday 1 June is in time, so the evidence stays.
#guard !destructionNoticeSatisfied
  { sundayNotice with objectionReceived := some (date 2026 6 1) } (date 2026 6 2)
-- With no objection, the evidence may go on 2 June and not while 1 June is running.
#guard !destructionNoticeSatisfied sundayNotice (date 2026 6 1)
#guard destructionNoticeSatisfied sundayNotice (date 2026 6 2)
-- Were Monday a legal holiday, Tuesday's objection would be in time.
#guard !destructionNoticeSatisfied
  { sundayNotice with objectionReceived := some (date 2026 6 2),
                      legalHolidays := [date 2026 6 1] } (date 2026 6 3)

/-- May evidence other than a sexual assault kit be destroyed on `d`? Both (c)
and (d): see `CaseLaw.noticeDoesNotShortenRetention`. Where (c) sets no period,
(d) alone. -/
def mayDestroy (s : CaseStatus) (n : DestructionNotice) (d : Day) : Bool :=
  destructionNoticeSatisfied n d && mustRetain s != some true

/-- The same for the contents of a sexual assault kit, kept under (c-1). -/
def mayDestroyKit (s : CaseStatus) (n : DestructionNotice) (d : Day) : Bool :=
  destructionNoticeSatisfied n d && !mustRetainKit s.yearsRetained s.limitationsExpired

/-- (d)'s conditions can all be met for evidence (c) says to keep, since (d) does
not mention (c). (d) states a condition ("but only if"), so this is a silence
the block has to fill more than two contrary answers. -/
theorem notice_two_answers :
    ∃ (s : CaseStatus) (n : DestructionNotice) (d : Day),
      mustRetain s = some true ∧ destructionNoticeSatisfied n d = true :=
  ⟨{ unapprehendedActor := false, disposition := .tdcjConfinement },
   { mailedToAll := true, defendantReceiptProved := some (date 2020 1 1),
     mailedToAttorney := date 2020 1 1 }, date 2021 1 1, rfl, by decide⟩

/-- § 38.43(i): in a capital case where the State seeks death, biological
evidence collected in the investigation and in the State's possession must be
DNA tested before trial. -/
def pretrialTestingRequired (capitalOffense seekingDeath : Bool) (s : Specimen)
    (inStatePossession : Bool) : Bool :=
  capitalOffense && seekingDeath && biologicalEvidence s && inStatePossession

/-! ## 6. Government Code ch. 411: the DNA database -/

/-- What §§ 411.1471, 411.1473 and 411.148 ask about a person. -/
structure Person where
  /-- "arrested for any offense punishable as a felony". 411.1471(a)(1) -/
  arrestedForFelony : Bool := false
  /-- Convicted of a Penal Code Title 5 offense punishable as a Class A
  misdemeanor. 411.1471(a)(2)(A) -/
  convictedTitle5ClassA : Bool := false
  /-- That offense is under Penal Code § 22.05, which is excepted. -/
  offenseIs22_05 : Bool := false
  /-- Convicted of a Class A or B misdemeanor under Penal Code § 21.08, 25.04 or
  43.24. 411.1471(a)(2)(B) -/
  convictedListedMisdemeanor : Bool := false
  /-- Required to register under CCP ch. 62 or 65. 411.1473(a) -/
  mustRegister : Bool := false
  /-- A juvenile. -/
  juvenile : Bool := false
  /-- "ordered by a magistrate or court to provide a DNA sample". 411.148(a)(1)(A) -/
  orderedByCourt : Bool := false
  /-- Confined in a penal institution run by or under contract with TDCJ. (a)(1)(B) -/
  confinedTdcj : Bool := false
  /-- A juvenile adjudicated for felony conduct and confined by TJJD. (a)(2)(A) -/
  juvenileConfinedTjjd : Bool := false
  /-- A juvenile on probation for a felony in Family Code § 54.0409. (a)(2)(B) -/
  juvenileProbationListedFelony : Bool := false
  deriving DecidableEq, Repr

/-- § 411.1471(a): a specimen at booking or after conviction. -/
def specimenUnder1471 (p : Person) : Bool :=
  p.arrestedForFelony || (p.convictedTitle5ClassA && !p.offenseIs22_05) ||
    p.convictedListedMisdemeanor

/-- § 411.148(a): a mandatory DNA sample. -/
def sampleUnder148 (p : Person) : Bool :=
  (!p.juvenile && (p.orderedByCourt || p.confinedTdcj)) ||
    p.juvenileConfinedTjjd || p.juvenileProbationListedFelony

/-- Must this person give a sample under any of the three? (One already given
can satisfy the others: §§ 411.1471(f), 411.1473(d), 411.148(l). A prisoner who
refuses may be disciplined but "may not be held past" the release date,
§ 411.148(f).) -/
def mustGiveSample (p : Person) : Bool :=
  specimenUnder1471 p || p.mustRegister || sampleUnder148 p

/-- What has happened to the person whose record is held. -/
structure RecordEvents where
  /-- An expunction order under CCP ch. 55A. 411.151(a)(1)(A) -/
  expunctionOrder : Bool := false
  /-- The person is "a defendant described by Subsection (a)(1)", one arrested
  for a felony. 411.1471(e) -/
  felonyArrestee : Bool := true
  /-- Acquitted. 411.1471(e) -/
  acquitted : Bool := false
  /-- "dismissal of the case against the defendant". 411.1471(e) -/
  caseDismissed : Bool := false
  /-- Habeas relief on a finding of actual innocence. 411.1471(e) -/
  actualInnocenceRelief : Bool := false
  /-- A certified order sealing the juvenile record of the adjudication. 411.151(a)(2) -/
  sealingOrder : Bool := false
  /-- "the individual is otherwise required to submit a DNA sample". 411.151(c) -/
  otherwiseRequired : Bool := false
  deriving DecidableEq, Repr

/-- §§ 411.151(a), (c) and 411.1471(e): must the record be expunged? The court
sends the request after a felony arrestee's acquittal or dismissal, or after
actual-innocence relief. An arrest never charged is none of these, so nothing
here removes its record without an expunction order. -/
def mustExpunge (e : RecordEvents) : Bool :=
  (e.expunctionOrder || e.sealingOrder ||
    (e.felonyArrestee && (e.acquitted || e.caseDismissed)) || e.actualInnocenceRelief) &&
    !e.otherwiseRequired

/-- § 411.143(a)–(c): what the database is for. -/
inductive Use where
  | investigationExclusionOrProsecutionOrDefense
  | identifyRemainsOrMissingPersons
  /-- Population statistics, identification research or validation, with
  personal identifiers removed. (c)(3) -/
  | research (identifiersRemoved : Bool)
  | qualityControl
  /-- "to obtain information about human physical traits or predisposition for
  disease", for its own sake. (d) -/
  | traitsOrDisease
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- § 411.143. -/
def permittedUse : Use → Bool
  | .investigationExclusionOrProsecutionOrDefense
  | .identifyRemainsOrMissingPersons | .qualityControl => true
  | .research removed => removed
  | .traitsOrDisease | .other => false

/-- §§ 411.142(g)–(h) and 411.1431: the database "may contain" records of (g)'s
categories, but "only DNA records of DNA analyses performed according to the
standards adopted by the director" (h), and no record created from an elimination
sample (411.1431). -/
def mayStoreRecord (eliminationSample inAListedCategory meetsDirectorStandards : Bool) : Bool :=
  !eliminationSample && inAListedCategory && meetsDirectorStandards

#guard mayStoreRecord false true true
#guard !mayStoreRecord false true false
#guard !mayStoreRecord true true true

/-- Who asks for a sample, analysis or record. § 411.147(c) -/
inductive Requester where
  /-- "to a criminal justice agency for criminal justice or law enforcement
  identification purposes". (c)(1) -/
  | criminalJusticeAgency (forThosePurposes : Bool)
  | judicialProceeding (admissible : Bool)
  /-- A defendant, for defense, "if related to the case in which the defendant
  is charged or released from custody under Article 17.47, Code of Criminal
  Procedure, or other court order". (c)(3) -/
  | defendant (relatedToOwnCase : Bool)
  /-- A purpose of § 411.143, or one federal funding requires. (c)(4) -/
  | otherPurpose (listedOrFederallyRequired : Bool)
  | member
  deriving DecidableEq, Repr

/-- § 411.147(c): may the director release it? -/
def mayRelease : Requester → Bool
  | .criminalJusticeAgency p => p
  | .judicialProceeding a => a
  | .defendant r => r
  | .otherPurpose l => l
  | .member => false

/-- § 411.153(b)–(c): knowingly disclosing DNA record information to an
unauthorized recipient is a state jail felony. -/
def disclosureGrade (knowingly authorizedRecipient : Bool) : Option Grade :=
  if knowingly && !authorizedRecipient then some .stateJail else none

/-! ## 7. Open questions -/

namespace CaseLaw

def pendingMotions2017 : OpenQuestion where
  sections := [(.CR, "64.01"), (.CR, "64.03")]
  question := "HB 3872 (2017) has no clause saying which motions it applies to. Do its \
    faulty-laboratory rules reach a motion filed before 15 June 2017 and still pending?"
  assumed := "No: like the earlier acts, by the day of filing (`versionOn`)."

theorem pendingMotions2017_settled : Settled pendingMotions2017 := sorry

def faultyLabControls : OpenQuestion where
  sections := [(.CR, "64.03")]
  question := "Does art. 64.03(b-1) require testing of faulty-laboratory evidence although (a) \
    allows testing \"only if\" the (a)(2) showing is made?"
  assumed := "Yes: (b-1) is the later and more specific rule (`mustOrderIn`)."

theorem faultyLabControls_settled : Settled faultyLabControls := sorry

/-- The Court of Criminal Appeals has answered: "The statute does not authorize
testing when exculpatory testing results might affect only the punishment or
sentence that he received." (*Ex parte Gutierrez*, 337 S.W.3d 883, 901 (Tex.
Crim. App. 2011), CourtListener cluster 2273093.) The stub stays only because
the opinion is not among the files `tools/check_rulings.py` reads. A federal
challenge to that limit (*Gutierrez v. Saenz*) was held to be one Gutierrez has
standing to bring (U.S. 2025); no final decision on its merits was found on
2026-12-11. -/
def testingForPunishment : OpenQuestion where
  sections := [(.CR, "64.03")]
  question := "Does \"would not have been convicted\" let testing be ordered to show only that \
    the person would have received a lesser sentence?"
  assumed := "No: `percentNotConvicted` is the chance of no conviction, not of a lesser sentence."

def testingForPunishment_ruling : Ruling testingForPunishment where
  citation := "Ex parte Gutierrez, 337 S.W.3d 883 (Tex. Crim. App. 2011)"
  opinion := 2273093
  court := .highest
  words := "Chapter 64 deals only with testing evidence that could establish, by a preponderance of the \
    evidence, that the person \"would not have been convicted if exculpatory results\" were \
    obtained ... The statute does not authorize testing when exculpatory testing results might \
    affect only the punishment or sentence that he received."
  holding := "No. Testing may not be ordered to show only that the person would have received a lesser \
    punishment."
  changed := false
  currency := "Art. 64.03(a)(2)(A) still reads that the person would not have been convicted if exculpatory \
    results had been obtained; the 2015 and 2017 amendments to the article changed other parts."

def fortyYearsOrLimitations : OpenQuestion where
  sections := [(.CR, "38.43")]
  question := "Under art. 38.43(c)(1), is evidence kept for the longer of 40 years and the \
    limitations period, or may it go when either has ended?"
  assumed := "The longer, as (c-1) says for sexual assault kits (`mustRetain`)."

theorem fortyYearsOrLimitations_settled : Settled fortyYearsOrLimitations := sorry

def noticeDoesNotShortenRetention : OpenQuestion where
  sections := [(.CR, "38.43")]
  question := "May evidence be destroyed on notice under art. 38.43(d) before the retention \
    period of (c) has ended, if nobody objects?"
  assumed := "No: (d) adds a condition and lifts none (`mayDestroy`)."

theorem noticeDoesNotShortenRetention_settled : Settled noticeDoesNotShortenRetention := sorry

def objectionPeriodOnAWeekend : OpenQuestion where
  sections := [(.CR, "38.43"), (.GV, "311.014")]
  question := "When the 90th day after the later date of art. 38.43(d) is a weekend or legal \
    holiday, does Gov't Code § 311.014(b) let an objection received on the next business day \
    stop the destruction?"
  assumed := "Yes: the time to object is a period of days (`lastDayToObject`). The case law \
    has not been searched for this."

def objectionPeriodOnAWeekend_statute : StatuteAnswer objectionPeriodOnAWeekend where
  citation := "Tex. Gov't Code § 311.014(b)"
  code := .GV
  sect := "311.014"
  words := "If the last day of any period is a Saturday, Sunday, or legal holiday, the period is \
    extended to include the next day that is not a Saturday, Sunday, or legal holiday."
  holding := "Yes. An objection must be received before the 91st day after the later date, so the 90th \
    day is the last day of a forward-counted period for objecting. Ch. 311 reaches art. 38.43, \
    added to the code in 2001, through § 311.002(2)."
  changed := false

end CaseLaw

end TxLaw.Rules.CR.DnaTesting
