import TxLaw.Rules.Core
import TxLaw.Rules.CR.ChargingLanguageAndAppealJudgments
import TxLaw.Rules.CN.RightsOfTheAccused
import TxLaw.Rules.CN.CourtsAndJuries

/-!
# Code of Criminal Procedure arts. 1.09, 21.011, 21.04, 21.08, 21.20, 35.29, 49.25: pleadings, juror information, medical examiners

Written from the official text as downloaded (current through the 89th
Legislature, 2025), with arts. 1.141, 11.071, 21.02, 21.21, 21.23, 49.01, 49.02,
49.04 and 49.24, Gov't Code §§ 51.801, 51.803, 51.804, 51.806, 311.002, 311.005,
311.014 and 311.024, Occupations Code § 155.101, Penal Code § 12.22 and Const. art. I § 13 and art. V
§ 12 read where a rule turns on them. The dates of the amending acts and their
transition sections are from the session laws.

**Modelled.**
* art. 1.09: the three things forbidden;
* art. 21.011(a)–(e): electronic filing of a charging instrument, when a judge
  or clerk may receive it (with the approved system of Gov't Code § 51.803(b)),
  completion (§ 51.804), endorsement and oath, amendment;
* art. 21.04: the certainty required, on a pretrial exception; art. 21.23 takes
  it to an information;
* art. 21.08: in whom ownership may be alleged;
* art. 21.20: what an "information" is, with art. 1.141 for which offenses may
  be prosecuted by one;
* art. 35.29(a)–(c): confidentiality of juror information and its exceptions;
* art. 49.25 §§ 1–3, 5–14: the office and district, appointment, inquests and
  reports, removal, autopsy, cremation and burial, records, fees and penalty.

**Versions.** Art. 21.011 was added effective June 17, 2005. Art. 35.29(c)
(2013) applies to an art. 11.071 application pending on or filed on or after
September 1, 2013. **Art. 49.25 is repealed effective April 1, 2027** (H.B.
1610, 89th Leg.), and recodified without intended substantive change in ch. 49A,
which is not modelled: from that day the functions of art. 49.25 that take a
date answer `none` (the version selector `s6a3` apart), and those that take none
state the article only as it stood before. Within art. 49.25 the dated parts are: the population of
§ 1 (2 million from September 1, 2019; 2.5 million from September 1, 2023);
§ 6(a)(3) (investigations commencing on or after September 1, 2023; art.
49.01(b)'s meaning of "unidentified", from the same act, is used wherever a
body is unidentified); § 7(d) (investigations commencing on or after
September 1, 2021); § 11(b) and (d) (requests received on or after September 1,
2013 and June 20, 2025); § 11(c) (from June 15, 2021); § 13A (services on or
after June 17, 2011). Everything else is read as it stands now.

**Not modelled.**
* art. 1.09: what is "excessive", "cruel" or "unusual" (findings). A sentence
  within the statutory range is `CN.BillOfRightsAndProperty`; the rules for
  setting bail are art. 17.15 (`CR.BailArrestAndSearchWarrants`);
* art. 21.011(f) (it only preserves fee statutes); ch. 28 amendment procedure;
  the rest of Gov't Code ch. 51, subch. I;
* art. 21.04: which later prosecution is for "the same offense"; art. 21.11's
  notice requirement and art. 1.14(b) forfeiture are in other blocks;
* art. 21.08: art. 21.09 (description of property) and variance between the
  allegation and the proof; art. 21.22 (the complaint an information rests on);
* art. 35.29: remedies and sanctions for disclosure; what "good cause" is
  beyond the one point a court has decided;
* art. 49.25: § 4 (salaries) and the parts of §§ 2, 5 and 9 that only state a
  preference or a facility (§ 2(b)–(c), the use of hospital facilities); the
  Family Code ch. 264 report, Health and Safety Code §§ 181.001, 193.004 and
  193.005 (findings); Gov't Code ch. 552 exceptions; art. 49.24 beyond its two
  deadlines; whether an offense under § 14 committed before April 1, 2027 may
  still be prosecuted after it;
* the justice of the peace's inquest (arts. 49.04–49.22), except where § 12
  hands it to the medical examiner.

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CR.PleadingsJurorInformationAndInquests

open DiscoveryAndChargingInstruments (Indictment Requisite)

def cites : List (Code × String) :=
  [(.CR, "1.09"), (.CR, "21.011"), (.CR, "21.04"), (.CR, "21.08"), (.CR, "21.20"),
   (.CR, "35.29"), (.CR, "49.25"), (.CR, "1.141"), (.CR, "11.071"), (.CR, "21.02"),
   (.CR, "21.21"), (.CR, "21.23"), (.CR, "49.01"), (.CR, "49.02"), (.CR, "49.04"),
   (.CR, "49.24"), (.GV, "51.801"), (.GV, "51.803"), (.GV, "51.804"), (.GV, "51.806"),
   (.GV, "311.002"), (.GV, "311.005"), (.GV, "311.014"), (.GV, "311.024"), (.OC, "155.101"), (.PE, "12.22"), (.CN, "1.13"), (.CN, "5.12")]

#guard citesExist cites

/-! ## 1. Art. 1.09: cruelty forbidden -/

/-- What the State does to a person, with the finding art. 1.09 turns on. -/
inductive Imposition where
  /-- bail "required" -/
  | bail (excessive : Bool)
  /-- a fine "imposed" -/
  | fine (excessive : Bool)
  /-- punishment "inflicted" -/
  | punishment (cruel unusual : Bool)
  deriving DecidableEq, Repr

/-- Art. 1.09: "Excessive bail shall not be required, nor excessive fines
imposed, nor cruel or unusual punishment inflicted." These are the words of
Const. art. I § 13's first sentence. "Cruel or unusual": either is enough. -/
def a109_forbids : Imposition → Bool
  | .bail excessive => excessive
  | .fine excessive => excessive
  | .punishment cruel unusual => cruel || unusual

#guard a109_forbids (.bail true) && a109_forbids (.fine true) && !a109_forbids (.bail false)
#guard a109_forbids (.punishment true false) && a109_forbids (.punishment false true)
#guard !a109_forbids (.punishment false false)

/-! ## 2. Art. 21.011: electronic filing -/

/-- The day art. 21.011 took effect. -/
def a21011From : Day := date 2005 6 17

/-- Art. 21.011(a): "An indictment, information, complaint, or other charging
instrument or a related document in a criminal case". -/
inductive Document where
  | indictment | information | complaint | otherChargingInstrument | relatedDocument
  /-- a paper that is none of these -/
  | other
  deriving DecidableEq, Repr

def a21011a_document : Document → Bool
  | .other => false
  | _ => true

/-- The facts art. 21.011(b)(1)–(4) asks of one document and the court. -/
structure Reception where
  received : Day
  document : Document
  /-- (1): "the document complies with the requirements that would apply if the
  document were filed in hard-copy form" -/
  meetsHardCopyRequirements : Bool := true
  /-- (2): "the clerk of the court has the means to electronically store the
  document for the statutory period of record retention" -/
  clerkCanStore : Bool := true
  /-- (3): "the judge or clerk of the court is able to reproduce the document in
  hard-copy form on demand" -/
  judgeCanReproduce : Bool := true
  clerkCanReproduce : Bool := true
  /-- (4): "the clerk of the court is able to display or otherwise make the
  document available in electronic form to the public" -/
  clerkCanDisplay : Bool := true
  /-- (4): "at no charge" -/
  publicCharge : Cents := 0
  /-- "in accordance with Subchapter I, Chapter 51, Government Code", where an
  instrument may only be filed if the court "has established a system for
  receiving electronically transmitted information" and "the system has been
  approved by the supreme court" (§ 51.803(b)) -/
  approvedSystem : Bool := true
  deriving DecidableEq, Repr

/-- Art. 21.011(a)–(b): may the judge or clerk receive the document for filing
in electronic form? It is received "in accordance with" subch. I, so the
approved system of § 51.803(b), "if" all four conditions are met; (2) and (4) are
the clerk's even when the judge receives it. -/
def a21011b_mayReceive (r : Reception) : Bool :=
  decide (a21011From ≤ r.received) && a21011a_document r.document && r.approvedSystem &&
    r.meetsHardCopyRequirements && r.clerkCanStore &&
    (r.judgeCanReproduce || r.clerkCanReproduce) && r.clerkCanDisplay && r.publicCharge == 0

private def filing : Reception := { received := date 2026 3 2, document := .indictment }
#guard a21011b_mayReceive filing
#guard a21011b_mayReceive { filing with clerkCanReproduce := false }
#guard !a21011b_mayReceive { filing with clerkCanReproduce := false, judgeCanReproduce := false }
#guard !a21011b_mayReceive { filing with meetsHardCopyRequirements := false }
#guard !a21011b_mayReceive { filing with clerkCanStore := false }
#guard !a21011b_mayReceive { filing with clerkCanDisplay := false }
#guard !a21011b_mayReceive { filing with publicCharge := 1 }
#guard !a21011b_mayReceive { filing with approvedSystem := false }
#guard !a21011b_mayReceive { filing with document := .other }
#guard !a21011b_mayReceive { filing with received := date 2005 6 16 }

/-- Art. 21.011(c) sends completion to Gov't Code § 51.804: its four steps. -/
structure Transmission where
  /-- (1): the filer "must transmit the instrument electronically" -/
  sent : Bool := true
  /-- (2): "the receiving station must transmit acknowledgment" -/
  acknowledged : Bool := true
  /-- (3): "the sending station must encode validation of the encoded receipt" -/
  validated : Bool := true
  /-- (4): the receiving station records "that validation has occurred and that
  the electronic transmission has been completed" -/
  completionRecorded : Bool := true
  deriving DecidableEq, Repr

/-- Art. 21.011(c): "must complete the electronic filing as provided by Section
51.804". -/
def a21011c_completed (t : Transmission) : Bool :=
  t.sent && t.acknowledged && t.validated && t.completionRecorded

#guard a21011c_completed {} && !a21011c_completed { validated := false }

/-- Art. 21.011(d): an electronically transmitted instrument "is exempt from a
requirement under this code that the pleading be endorsed by a natural person".
Of the requisites of art. 21.02, is this one excused?
A choice: the foreman's official signature, art. 21.02(9), is such a
requirement (`CaseLaw.signatureIsEndorsement`). -/
def a21011d_excused (transmittedElectronically : Bool) (r : Requisite) : Bool :=
  transmittedElectronically && r == .signature

/-- The requisites of art. 21.02 an indictment still lacks, given how it was
transmitted. -/
def a21011d_missing (transmittedElectronically : Bool) (x : Indictment)
    (holiday : Holidays := noHolidays) : List Requisite :=
  (DiscoveryAndChargingInstruments.missing x holiday).filter
    fun r => !a21011d_excused transmittedElectronically r

#guard a21011d_excused true .signature && !a21011d_excused false .signature
#guard !a21011d_excused true .commencement && !a21011d_excused true .conclusion

/-- What an electronic form says about an oath. -/
structure Oath where
  /-- (d)(1): "all or part of the document was sworn to" -/
  allOrPartSworn : Bool := true
  /-- (d)(2): the form "states which parts of the document were sworn to" -/
  statesWhichParts : Bool := true
  /-- (d)(2): "and the name of the officer administering the oath" -/
  namesOfficer : Bool := true
  deriving DecidableEq, Repr

/-- Art. 21.011(d): "The requirement of an oath under this code is satisfied
if" both (1) and (2). False means this subsection does not satisfy it. -/
def a21011d_oathSatisfied (o : Oath) : Bool :=
  o.allOrPartSworn && o.statesWhichParts && o.namesOfficer

#guard a21011d_oathSatisfied {}
#guard !a21011d_oathSatisfied { allOrPartSworn := false }
#guard !a21011d_oathSatisfied { statesWhichParts := false }
#guard !a21011d_oathSatisfied { namesOfficer := false }

/-- Art. 21.011(e): the document "may be amended or modified in compliance with
Chapter 28 or other applicable law. The amended or modified document must
reflect that the original document has been superseded." -/
def a21011e_amendmentProper (compliesWithApplicableLaw reflectsSuperseded : Bool) : Bool :=
  compliesWithApplicableLaw && reflectsSuperseded

#guard a21011e_amendmentProper true true && !a21011e_amendmentProper true false

/-! ## 3. Art. 21.04: the certainty required -/

/-- Which instruments art. 21.04 reaches: it says "indictment", and art. 21.23
applies "the certainty required" to an information. -/
def a2104_reaches (i : ChargingLanguageAndAppealJudgments.Instrument) : Bool :=
  ChargingLanguageAndAppealJudgments.a2123_rulesApply i

#guard a2104_reaches .indictment && a2104_reaches .information && !a2104_reaches .complaint

/-- What would let the accused plead the judgment in bar. -/
structure BarFacts where
  /-- the pleading's own averments would let him "plead the judgment that may be
  given upon it in bar of any prosecution for the same offense" -/
  faceEnables : Bool
  /-- facts outside the pleading, which he could later allege and prove, would
  show the identity of the offense -/
  outsideProofIdentifies : Bool := false
  deriving DecidableEq, Repr

/-- Art. 21.04: "The certainty required in an indictment is such as will enable
the accused to plead the judgment that may be given upon it in bar of any
prosecution for the same offense." On an exception made before trial, the face
of the pleading must do it (`CaseLaw.certaintyFromFace_ruling`). -/
def a2104_certain (f : BarFacts) : Bool := f.faceEnables

#guard a2104_certain { faceEnables := true }
#guard !a2104_certain { faceEnables := false, outsideProofIdentifies := true }

/-! ## 4. Art. 21.08: allegation of ownership -/

/-- A person's name. -/
abbrev Person := String

/-- How the property is owned. -/
inductive Title where
  /-- one person owns it; `possessor` is another person who has possession -/
  | one (owner : Person) (possessor : Option Person)
  /-- "owned in common, or jointly, by two or more persons" -/
  | joint (owners : List Person)
  /-- "belongs to the estate of a deceased person" -/
  | estate (executor administrator : Option Person) (heirs : List Person)
  deriving DecidableEq, Repr

/-- What the charge says about ownership. -/
inductive OwnershipAllegation where
  /-- it names these persons as owner -/
  | inNames (persons : List Person)
  /-- it alleges that ownership is unknown to the grand jury -/
  | unknown
  deriving DecidableEq, Repr

/-- The same persons, whatever the order. -/
def samePersons (a b : List Person) : Bool := a.all b.contains && b.all a.contains

/-- Does art. 21.08 let ownership be alleged this way? "Where one person owns
the property, and another person has the possession of the same, the ownership
thereof may be alleged to be in either." "Where property is owned in common, or
jointly, by two or more persons, the ownership may be alleged to be in all or
either of them." For an estate, "in the executor, administrator or heirs of such
deceased person, or in any one of such heirs." "Where the ownership of the
property is unknown to the grand jury, it shall be sufficient to allege that
fact." False means the article does not authorize the form, not that the charge
is bad.
Two choices: "all or either" is all the owners or any one of them, not some of
them (`CaseLaw.ownershipSomeOfMany`); "unknown to the grand jury" asks what the
grand jury knew, not what diligence would have found
(`CaseLaw.ownershipUnknownDiligence`). -/
def a2108_authorized (t : Title) (knownToGrandJury : Bool) : OwnershipAllegation → Bool
  | .unknown => !knownToGrandJury
  | .inNames ps =>
    match t with
    | .one owner possessor => ps == [owner] || possessor.any (fun p => ps == [p])
    | .joint owners =>
      samePersons ps owners || (ps.length == 1 && ps.all owners.contains)
    | .estate executor administrator heirs =>
      executor.any (fun p => ps == [p]) || administrator.any (fun p => ps == [p]) ||
        (!heirs.isEmpty && samePersons ps heirs) || (ps.length == 1 && ps.all heirs.contains)

private def bailment : Title := .one "Ada" (some "Ben")
private def partners : Title := .joint ["Ada", "Ben", "Cal"]
private def decedent : Title := .estate (some "Eve") none ["Ada", "Ben", "Cal"]

#guard a2108_authorized bailment true (.inNames ["Ada"])
#guard a2108_authorized bailment true (.inNames ["Ben"])
#guard !a2108_authorized bailment true (.inNames ["Cal"])
#guard !a2108_authorized bailment true (.inNames ["Ada", "Ben"])
#guard a2108_authorized partners true (.inNames ["Cal", "Ada", "Ben"])
#guard a2108_authorized partners true (.inNames ["Ben"])
#guard !a2108_authorized partners true (.inNames ["Ada", "Ben"])
#guard !a2108_authorized partners true (.inNames [])
#guard a2108_authorized decedent true (.inNames ["Eve"])
#guard a2108_authorized decedent true (.inNames ["Ada", "Ben", "Cal"])
#guard a2108_authorized decedent true (.inNames ["Cal"])
#guard !a2108_authorized decedent true (.inNames ["Ada", "Ben"])
#guard a2108_authorized bailment false .unknown && !a2108_authorized bailment true .unknown

/-! ## 5. Art. 21.20: "information" -/

/-- Who files and presents the paper. -/
inductive Filer where
  | districtAttorney
  | countyAttorney
  | criminalDistrictAttorney
  | otherStateAttorney
  | privatePerson
  deriving DecidableEq, Repr

/-- "by the district or county attorney". A choice: a criminal district attorney
is a district attorney here (`CaseLaw.criminalDistrictAttorney`). -/
def a2120_filer : Filer → Bool
  | .districtAttorney | .countyAttorney | .criminalDistrictAttorney => true
  | .otherStateAttorney | .privatePerson => false

/-- "an offense which may by law be so prosecuted": a misdemeanor, or a
noncapital felony after a waiver of indictment under art. 1.141 ("On waiver as
provided in this article, the accused shall be charged by information"). -/
def a2120_mayBeByInformation (g : Grade)
    (waiver : Option CN.RightsOfTheAccused.IndictmentWaiver) : Bool :=
  g.isMisdemeanor || waiver.any (CN.RightsOfTheAccused.art1141ValidWaiver · g)

structure Paper where
  /-- "a written statement" -/
  written : Bool := true
  filed : Bool := true
  presented : Bool := true
  /-- "in behalf of the State" -/
  inBehalfOfState : Bool := true
  filer : Filer
  /-- "charging the defendant with an offense" -/
  chargesDefendant : Bool := true
  grade : Grade
  waiver : Option CN.RightsOfTheAccused.IndictmentWaiver := none
  deriving DecidableEq, Repr

/-- Art. 21.20: "An \"Information\" is a written statement filed and presented in
behalf of the State by the district or county attorney, charging the defendant
with an offense which may by law be so prosecuted." -/
def a2120_isInformation (p : Paper) : Bool :=
  p.written && p.filed && p.presented && p.inBehalfOfState && a2120_filer p.filer &&
    p.chargesDefendant && a2120_mayBeByInformation p.grade p.waiver

private def misdemeanorPaper : Paper := { filer := .countyAttorney, grade := .classA }
private def waived : CN.RightsOfTheAccused.IndictmentWaiver := { made := date 2026 6 1 }

#guard a2120_isInformation misdemeanorPaper
#guard !a2120_isInformation { misdemeanorPaper with filed := false }
#guard !a2120_isInformation { misdemeanorPaper with presented := false }
#guard !a2120_isInformation { misdemeanorPaper with filer := .privatePerson }
#guard !a2120_isInformation { misdemeanorPaper with grade := .third }
#guard a2120_isInformation { misdemeanorPaper with grade := .third, waiver := some waived }
#guard !a2120_isInformation { misdemeanorPaper with grade := .capital, waiver := some waived }

/-- The paper as Const. art. V § 12(b) sees it (`CN.CourtsAndJuries`). -/
def asConstitutionalInstrument (p : Paper) : CN.CourtsAndJuries.Instrument :=
  { written := p.written, presentedToCourt := p.presented, presenter := .attorneyForState,
    chargesPerson := p.chargesDefendant }

/-! ## 6. Art. 35.29: personal information about jurors -/

inductive Collector where
  | court | prosecutingAttorney
  /-- anyone else, the defense included -/
  | other
  deriving DecidableEq, Repr

/-- One piece of information. -/
structure JurorInformation where
  collectedBy : Collector
  /-- "during the jury selection process" -/
  duringSelection : Bool := true
  /-- "about a person who serves as a juror" -/
  personServes : Bool := true
  /-- it is "personal information", such as a home address or telephone, social
  security or driver's license number. The chosen reading of (a) does not ask. -/
  personal : Bool := true
  deriving DecidableEq, Repr

/-- Art. 35.29(a): "information collected by the court or by a prosecuting
attorney during the jury selection process about a person who serves as a juror,
including the juror's home address, home telephone number, social security
number, driver's license number, and other personal information, is
confidential".
**A choice:** the list follows "including", a term "of enlargement and not of
limitation" (Gov't Code § 311.005(13)), and the heading "does not limit" the
meaning (§ 311.024), so information that is not personal is confidential too
(`CaseLaw.confidentialBeyondPersonal`). -/
def a3529a_confidential (i : JurorInformation) : Bool :=
  (i.collectedBy == .court || i.collectedBy == .prosecutingAttorney) && i.duringSelection &&
    i.personServes

#guard a3529a_confidential { collectedBy := .court }
#guard a3529a_confidential { collectedBy := .prosecutingAttorney }
#guard !a3529a_confidential { collectedBy := .other }
#guard !a3529a_confidential { collectedBy := .court, personServes := false }
#guard !a3529a_confidential { collectedBy := .court, duringSelection := false }
#guard a3529a_confidential { collectedBy := .court, personal := false }

inductive Discloser where
  | court | prosecutingAttorney | defenseCounsel | courtPersonnel
  /-- anyone the subsection does not name, such as a juror or a reporter -/
  | other
  deriving DecidableEq, Repr

/-- Art. 35.29(a): "may not be disclosed by the court, the prosecuting attorney,
the defense counsel, or any court personnel". -/
def a3529a_bound : Discloser → Bool
  | .other => false
  | _ => true

inductive Applicant where
  | partyInTrial
  /-- "a bona fide member of the news media", and whether "acting in such
  capacity" -/
  | newsMedia (bonaFide actingAsSuch : Bool)
  | other
  deriving DecidableEq, Repr

def a3529b_applicant : Applicant → Bool
  | .partyInTrial => true
  | .newsMedia bonaFide acting => bonaFide && acting
  | .other => false

structure Application where
  applicant : Applicant
  /-- the court's finding on "a showing of good cause" -/
  goodCauseFound : Bool
  /-- the reason given is possible jury misconduct -/
  restsOnMisconduct : Bool := false
  /-- that reason has a firm foundation, more than a mere possibility -/
  firmFoundation : Bool := false
  deriving DecidableEq, Repr

/-- Art. 35.29(b) "good cause". Where the reason is possible jury misconduct, it
must be more than a mere possibility (`CaseLaw.goodCause_ruling`). -/
def a3529b_goodCause (a : Application) : Bool :=
  a.goodCauseFound && (!a.restsOnMisconduct || a.firmFoundation)

/-- Art. 35.29(b): "the court shall, on a showing of good cause, permit
disclosure of the information sought." -/
def a3529b_shallPermit (a : Application) : Bool :=
  a3529b_applicant a.applicant && a3529b_goodCause a

#guard a3529b_shallPermit { applicant := .partyInTrial, goodCauseFound := true }
#guard a3529b_shallPermit { applicant := .newsMedia true true, goodCauseFound := true }
#guard !a3529b_shallPermit { applicant := .newsMedia true false, goodCauseFound := true }
#guard !a3529b_shallPermit { applicant := .newsMedia false true, goodCauseFound := true }
#guard !a3529b_shallPermit { applicant := .other, goodCauseFound := true }
#guard !a3529b_shallPermit { applicant := .partyInTrial, goodCauseFound := false }
#guard !a3529b_shallPermit
  { applicant := .partyInTrial, goodCauseFound := true, restsOnMisconduct := true }

/-- The day Subsection (c) took effect. -/
def a3529cFrom : Day := date 2013 9 1

structure SuccessorDisclosure where
  /-- to "successor counsel representing the same defendant" -/
  toSuccessorForSameDefendant : Bool
  /-- "in a proceeding under Article 11.071" -/
  under11071 : Bool
  /-- the day the art. 11.071 application was or is filed -/
  filed : Day
  /-- it was pending on September 1, 2013 (S.B. 270 § 2) -/
  pendingOnEffectiveDate : Bool := false
  deriving DecidableEq, Repr

/-- Art. 35.29(c): "The defense counsel may disclose information described by
Subsection (a) to successor counsel representing the same defendant in a
proceeding under Article 11.071 without application to the court or a showing of
good cause." -/
def a3529c_without (by_ : Discloser) (d : SuccessorDisclosure) : Bool :=
  by_ == .defenseCounsel && d.toSuccessorForSameDefendant && d.under11071 &&
    (d.pendingOnEffectiveDate || decide (a3529cFrom ≤ d.filed))

/-- Does art. 35.29 let this person disclose the information? Yes if it is not
confidential or he is not one the article binds; otherwise, "Except as provided
by Subsections (b) and (c)": with the court's permission under (b), or by
defense counsel to successor counsel under (c). -/
def a3529_mayDisclose (by_ : Discloser) (i : JurorInformation) (order : Option Application)
    (successor : Option SuccessorDisclosure) : Bool :=
  !a3529a_confidential i || !a3529a_bound by_ || order.any a3529b_shallPermit ||
    successor.any (a3529c_without by_)

private def address : JurorInformation := { collectedBy := .court }
private def habeas : SuccessorDisclosure :=
  { toSuccessorForSameDefendant := true, under11071 := true, filed := date 2026 1 5 }

#guard !a3529_mayDisclose .defenseCounsel address none none
#guard a3529_mayDisclose .defenseCounsel address none (some habeas)
#guard !a3529_mayDisclose .prosecutingAttorney address none (some habeas)
#guard a3529_mayDisclose .court address
  (some { applicant := .partyInTrial, goodCauseFound := true }) none
#guard !a3529c_without .defenseCounsel { habeas with filed := date 2013 8 31 }
#guard a3529c_without .defenseCounsel
  { habeas with filed := date 2012 8 31, pendingOnEffectiveDate := true }
#guard a3529c_without .defenseCounsel { habeas with filed := date 2013 9 1 }
#guard !a3529c_without .defenseCounsel { habeas with under11071 := false }

/-! ## 7. Art. 49.25: medical examiners

§§ 1 to 2: the office. -/

/-- The day the repeal of art. 49.25 takes effect (H.B. 1610 § 4.03). -/
def a4925RepealedFrom : Day := date 2027 4 1

def a4925_inForce (d : Day) : Bool := decide (d < a4925RepealedFrom)

#guard a4925_inForce (date 2027 3 31) && !a4925_inForce (date 2027 4 1)

/-- § 1: the population a county must exceed to be required to have the office,
by the day asked about. Earlier figures are not modelled; `none` also from the
repeal on. -/
def s1_threshold (d : Day) : Option Nat :=
  if !a4925_inForce d then none
  else if date 2023 9 1 ≤ d then some 2_500_000
  else if date 2019 9 1 ≤ d then some 2_000_000
  else none

/-- § 1: "the commissioners court of any county having a population of more than
2.5 million shall establish and maintain the office". `population` is "according
to the last preceding federal census". -/
def s1_mustEstablish (d : Day) (population : Nat) : Option Bool :=
  (s1_threshold d).map fun t => decide (t < population)

/-- § 1: "the commissioners court of any county may establish" the office. -/
def s1_mayEstablish (_population : Nat) : Bool := true

#guard s1_mustEstablish (date 2026 1 1) 2_500_000 == some false
#guard s1_mustEstablish (date 2026 1 1) 2_500_001 == some true
#guard s1_mustEstablish (date 2023 8 31) 2_400_000 == some true
#guard s1_mustEstablish (date 2023 9 1) 2_400_000 == some false
#guard s1_mustEstablish (date 2019 8 31) 9_000_000 == none
#guard s1_mustEstablish (date 2027 3 31) 3_000_000 == some true
#guard s1_mustEstablish (date 2027 4 1) 3_000_000 == none

structure District where
  counties : List String
  /-- the commissioners courts "enter into an agreement" -/
  agreement : Bool := true
  /-- "The district must include the entire area of all counties involved." -/
  entireAreas : Bool := true
  /-- the counties "must, when taken together, form a continuous area" -/
  continuous : Bool := true
  /-- medical examiners serving the district -/
  examiners : Nat := 1
  deriving DecidableEq, Repr

/-- § 1-a(a)–(b): a district of two or more counties. "There may be only one
medical examiner in a medical examiners district". -/
def s1a_proper (d : District) : Bool :=
  decide (2 ≤ d.counties.length) && d.agreement && d.entireAreas && d.continuous &&
    decide (d.examiners ≤ 1)

/-- § 1-a(b): joining a district "is the same within the county as if the office
of medical examiner had been established in that county alone". -/
def s1a_countyHasOffice (ownOffice inDistrict : Bool) : Bool := ownOffice || inDistrict

/-- § 1-a(c): may a county leave the district on day `on`? "twelve months' notice
of withdrawal must be given to the commissioners courts of all other counties".
`notices` holds, for each other county, the day notice was given, if it was.
`none`: `on` is the repeal or later. -/
def s1a_mayWithdraw (notices : List (Option Day)) (on : Day) : Option Bool :=
  if a4925_inForce on then
    some (notices.all fun n => n.any fun given => decide (plusMonths given 12 ≤ on))
  else none

#guard s1a_proper { counties := ["Bell", "Coryell"] } && !s1a_proper { counties := ["Bell"] }
#guard !s1a_proper { counties := ["Bell", "Travis"], continuous := false }
#guard !s1a_proper { counties := ["Bell", "Coryell"], examiners := 2 }
#guard s1a_mayWithdraw [some (date 2026 1 15), some (date 2026 2 1)] (date 2027 2 1) == some true
#guard s1a_mayWithdraw [some (date 2026 1 15), some (date 2026 2 1)] (date 2027 1 31) == some false
#guard s1a_mayWithdraw [some (date 2026 1 15), none] (date 2027 3 31) == some false
#guard s1a_mayWithdraw [some (date 2026 1 15)] (date 2027 4 1) == none

structure Appointee where
  /-- (a)(1): "a physician licensed by the Texas Medical Board" -/
  texasLicense : Bool := false
  /-- (a)(2)(A): "licensed and in good standing as a physician in another state" -/
  otherStateGoodStanding : Bool := false
  /-- (a)(2)(B): "has applied to the Texas Medical Board for a license" -/
  appliedInTexas : Bool := false
  /-- (a)(2)(C): the day he was "granted a provisional license under Section
  155.101, Occupations Code", if he was -/
  provisionalGranted : Option Day := none
  deriving DecidableEq, Repr

/-- § 2(a): who may be appointed. The commissioners court appoints, and the
medical examiner serves at its pleasure.
A choice: "has been granted" is met once the license was granted, though
Occupations Code § 155.101(f) lets it expire
(`CaseLaw.expiredProvisionalLicense`). -/
def s2a_qualified (a : Appointee) : Bool :=
  a.texasLicense ||
    (a.otherStateGoodStanding && a.appliedInTexas && a.provisionalGranted.isSome)

#guard s2a_qualified { texasLicense := true }
#guard s2a_qualified
  { otherStateGoodStanding := true, appliedInTexas := true,
    provisionalGranted := some (date 2026 1 1) }
#guard !s2a_qualified { otherStateGoodStanding := true, appliedInTexas := true }
#guard !s2a_qualified { appliedInTexas := true, provisionalGranted := some (date 2026 1 1) }

/-- § 3: the medical examiner may, "subject to the approval of the commissioners
court", employ staff "as may be necessary". -/
def s3_mayEmploy (necessary approved : Bool) : Bool := necessary && approved

/-- § 5: the commissioners court must provide office space; it must provide or
arrange laboratory facilities "if so requested by the medical examiner". -/
def s5_mustProvideLaboratory (requested : Bool) : Bool := requested

#guard s3_mayEmploy true true && !s3_mayEmploy true false && s5_mustProvideLaboratory true

/-! ### § 6: when an inquest must be held -/

/-- A body or body part that "is found". -/
structure Remains where
  /-- art. 49.01(b)(1): "the deceased person's legal name is unknown" -/
  legalNameUnknown : Bool
  /-- art. 49.01(b)(2): there is a known person with the duty to inter -/
  knownPersonToInter : Bool
  /-- "the cause or circumstances of death are unknown" -/
  causeUnknown : Bool
  deriving DecidableEq, Repr

/-- Art. 49.01(b): unidentified if the legal name is unknown "and" no known
person has the duty to inter. -/
def unidentified (r : Remains) : Bool := r.legalNameUnknown && !r.knownPersonToInter

/-- What § 6(a) asks about a death. -/
structure Death where
  /-- minutes from admission to a hospital or institution until death -/
  minutesAfterAdmission : Option Nat := none
  inPrisonOrJail : Bool := false
  /-- the person "is killed" -/
  killed : Bool := false
  /-- he "from any cause dies an unnatural death" -/
  unnatural : Bool := false
  underSentenceOfLaw : Bool := false
  /-- he "dies in the absence of one or more good witnesses" -/
  noGoodWitness : Bool := false
  found : Option Remains := none
  suspicionOfUnlawfulMeans : Bool := false
  suicide : Bool := false
  suspicionOfSuicide : Bool := false
  attendedByPhysician : Bool := true
  /-- the local health officer or registrar knows the cause of death -/
  registrarKnowsCause : Bool := true
  /-- age in completed years -/
  age : Nat := 40
  /-- "the death is reported under Chapter 264, Family Code" -/
  reportedUnderChapter264 : Bool := false
  /-- attended by a physician "immediately preceding his death" -/
  attendedImmediatelyBefore : Bool := false
  attendingCertain : Bool := true
  attendingCanCertify : Bool := true
  deriving DecidableEq, Repr

/-- The day from which an unidentified body needs no unknown cause (H.B. 3161
§ 5: investigations that commence on or after it). -/
def s6a3From : Day := date 2023 9 1

/-- § 6(a)(1): "within twenty-four hours after admission to a hospital or
institution or in prison or in jail".
A choice: the twenty-four hours limits only admission; a death in prison or jail
counts whenever it happens (`CaseLaw.custodyWithin24Hours`). -/
def s6a1 (d : Death) : Bool :=
  d.minutesAfterAdmission.any (fun m => decide (m ≤ 24 * 60)) || d.inPrisonOrJail

/-- § 6(a)(2): "When any person is killed; or from any cause dies an unnatural
death, except under sentence of the law; or dies in the absence of one or more
good witnesses".
A choice: "except under sentence of the law" limits only the unnatural death
limb (`CaseLaw.executionException`). -/
def s6a2 (d : Death) : Bool :=
  d.killed || (d.unnatural && !d.underSentenceOfLaw) || d.noGoodWitness

/-- § 6(a)(3): the body or a part is found and either (A) the person is
identified but cause or circumstances are unknown, or (B) is unidentified,
"regardless of whether" they are known. In an investigation commenced before
September 1, 2023, the former text asked for an unknown cause in both cases.
This only picks the version; `s6a_cases` answers for the repeal. -/
def s6a3 (commenced : Day) (d : Death) : Bool :=
  d.found.any fun r => r.causeUnknown || (decide (s6a3From ≤ commenced) && unidentified r)

/-- § 6(a)(4): circumstances leading "to suspicion that he came to his death by
unlawful means". -/
def s6a4 (d : Death) : Bool := d.suspicionOfUnlawfulMeans

/-- § 6(a)(5): suicide, or circumstances leading to suspicion of it. -/
def s6a5 (d : Death) : Bool := d.suicide || d.suspicionOfSuicide

/-- § 6(a)(6): no attending physician, "and" the health officer or registrar
"does not know the cause of death". -/
def s6a6 (d : Death) : Bool := !d.attendedByPhysician && !d.registrarKnowsCause

/-- § 6(a)(7): "a child who is younger than six years of age and the death is
reported under Chapter 264, Family Code". -/
def s6a7 (d : Death) : Bool := decide (d.age < 6) && d.reportedUnderChapter264

/-- § 6(a)(8): attended immediately before death, and the physicians "are not
certain as to the cause of death and are unable to certify" it. -/
def s6a8 (d : Death) : Bool :=
  d.attendedImmediatelyBefore && !d.attendingCertain && !d.attendingCanCertify

/-- § 6(a): the subdivisions a death falls under. Any one makes it the medical
examiner's "duty, to hold inquests with or without a jury". `none`: the
investigation commences on or after the repeal. -/
def s6a_cases (commenced : Day) (d : Death) : Option (List Nat) :=
  if a4925_inForce commenced then
    some <| [(1, s6a1 d), (2, s6a2 d), (3, s6a3 commenced d), (4, s6a4 d), (5, s6a5 d),
      (6, s6a6 d), (7, s6a7 d), (8, s6a8 d)].filterMap fun (n, met) =>
        if met then some n else none
  else none

def s6a_inquestRequired (commenced : Day) (d : Death) : Option Bool :=
  (s6a_cases commenced d).map fun cases => !cases.isEmpty

private def today : Day := date 2026 6 1
private def stranger : Remains :=
  { legalNameUnknown := true, knownPersonToInter := false, causeUnknown := false }

#guard s6a_cases today {} == some []
#guard s6a_cases today { minutesAfterAdmission := some 1440 } == some [1]
#guard s6a_cases today { minutesAfterAdmission := some 1441 } == some []
#guard s6a_cases today { inPrisonOrJail := true } == some [1]
#guard s6a_cases today { noGoodWitness := true } == some [2]
#guard s6a_cases today { unnatural := true, underSentenceOfLaw := true } == some []
#guard s6a_cases today { found := some stranger } == some [3]
#guard s6a_cases (date 2023 8 31) { found := some stranger } == some []
#guard s6a_cases (date 2023 9 1) { found := some stranger } == some [3]
#guard s6a_cases today { found := some { stranger with legalNameUnknown := false } } == some []
#guard s6a_cases today { suspicionOfSuicide := true } == some [5]
#guard s6a_cases today { attendedByPhysician := false } == some []
#guard s6a_cases today { attendedByPhysician := false, registrarKnowsCause := false } == some [6]
#guard s6a_cases today { age := 5, reportedUnderChapter264 := true } == some [7]
#guard s6a_cases today { age := 6, reportedUnderChapter264 := true } == some []
#guard s6a_cases today
  { attendedImmediatelyBefore := true, attendingCertain := false,
    attendingCanCertify := false } == some [8]
#guard s6a_cases today { attendedImmediatelyBefore := true, attendingCertain := false } == some []

#guard s6a_cases (date 2027 4 1) { killed := true } == none
-- An execution in prison is within (1) under the choice of `CaseLaw.custodyWithin24Hours`.
#guard s6a_cases today { unnatural := true, underSentenceOfLaw := true, inPrisonOrJail := true }
  == some [1]

/-- Who holds inquests. -/
inductive Officer where
  | medicalExaminer | justiceOfThePeace
  deriving DecidableEq, Repr

/-- §§ 6(b) and 12 with art. 49.02: in a county with the office, its medical
examiner holds the inquest for a death that "occurred" there, and the justices'
death-investigation powers "vest in the office". -/
def s12_officer (countyOfDeathHasOffice : Bool) : Officer :=
  if countyOfDeathHasOffice then .medicalExaminer else .justiceOfThePeace

/-- § 12: a later general law on the justices' death investigations applies to
the medical examiner "to the extent not inconsistent with this Article". -/
def s12_laterLawApplies (inconsistent : Bool) : Bool := !inconsistent

#guard s12_officer true == .medicalExaminer && s12_officer false == .justiceOfThePeace
#guard s12_laterLawApplies false && !s12_laterLawApplies true

/-- § 6(c): "In the absence of next of kin or legal representatives of the
deceased", the examiner or deputy "shall take charge of the body and all
property found with it": absent both. -/
def s6c_mustTakeCharge (nextOfKinPresent legalRepresentativePresent : Bool) : Bool :=
  !nextOfKinPresent && !legalRepresentativePresent

#guard s6c_mustTakeCharge false false && !s6c_mustTakeCharge true false &&
  !s6c_mustTakeCharge false true

/-- § 6a(a): the head of the transplanting facility notifies the examiner when a
designated prospective donor dies "under circumstances requiring" an inquest. -/
def s6a_donorMustNotify (commenced : Day) (designatedDonor : Bool) (d : Death) : Option Bool :=
  (s6a_inquestRequired commenced d).map fun required => designatedDonor && required

/-- § 6a(b): "When notified pursuant to Subsection (a)", an inquest "shall" be
performed. -/
def s6a_donorInquest (notifiedUnderA : Bool) : Bool := notifiedUnderA

#guard s6a_donorMustNotify today true { killed := true } == some true
#guard s6a_donorMustNotify today true {} == some false
#guard s6a_donorMustNotify today false { killed := true } == some false

/-! ### § 7: reports of death -/

/-- § 7(a): the persons named. -/
inductive Reporter where
  | policeOfficer | institutionHead | physician | privateCitizen
  deriving DecidableEq, Repr

inductive ReportTo where
  /-- "the office of the medical examiner" -/
  | examinerOffice
  /-- "the city or county police departments" -/
  | policeDepartment
  | other
  deriving DecidableEq, Repr

/-- § 7(a): any of these persons, aware of a death under § 6(a), "shall
immediately report" it. -/
def s7a_mustReport (aware : Bool) (commenced : Day) (d : Death) : Option Bool :=
  (s6a_inquestRequired commenced d).map fun required => aware && required

/-- § 7(a): where the report may go. -/
def s7a_goodRecipient : ReportTo → Bool
  | .examinerOffice | .policeDepartment => true
  | .other => false

/-- § 7(a): a police department "shall" immediately transmit it to the office. -/
def s7a_mustForward (r : ReportTo) : Bool := r == .policeDepartment

#guard s7a_mustReport true today { killed := true } == some true
#guard s7a_mustReport false today { killed := true } == some false
#guard s7a_goodRecipient .policeDepartment && !s7a_goodRecipient .other
#guard s7a_mustForward .policeDepartment && !s7a_mustForward .examinerOffice

/-- § 7(b): an unidentified person's death goes to the DPS clearinghouse and the
national crime information center "not later than the 10th working day after the
date the investigation began". A working day is Core's business day. `none`: the
investigation commences on or after the repeal. -/
def s7b_due (holiday : Holidays) (began : Day) : Option Day :=
  if a4925_inForce began then some (plusBusinessDays holiday began 10) else none

#guard s7b_due noHolidays (date 2026 6 1) == some (date 2026 6 15)
#guard s7b_due noHolidays (date 2027 4 1) == none

/-- The day § 7(d) first reaches: investigations commencing on or after it. -/
def s7dFrom : Day := date 2021 9 1

/-- § 7(d): identifying features are entered in NamUs "not later than the 10th
working day after the date that one or more identifying features of the
unidentified body are determined or the 60th day after the date the
investigation began, whichever is earlier". `none`: the subsection does not
reach the investigation, or it commences on or after the repeal.
A choice: a 60th day on a weekend or legal holiday carries to the next working
day (Gov't Code § 311.014(b), which § 311.002(2) applies to this amendment)
before the two are compared (`CaseLaw.sixtiethDayRolls`). -/
def s7d_due (holiday : Holidays) (began : Day) (featureDetermined : Option Day) : Option Day :=
  if began < s7dFrom || !a4925_inForce began then none
  else
    let sixtieth := (began.plus 60).rollPast fun x => isWeekend x || holiday x
    some <| match featureDetermined with
      | none => sixtieth
      | some f => (plusBusinessDays holiday f 10).earlier sixtieth

#guard s7d_due noHolidays (date 2026 6 1) (some (date 2026 6 2)) == some (date 2026 6 16)
#guard s7d_due noHolidays (date 2026 6 1) none == some (date 2026 7 31)
-- the 60th day is Saturday 1 August 2026
#guard s7d_due noHolidays (date 2026 6 2) none == some (date 2026 8 3)
#guard s7d_due noHolidays (date 2026 6 1) (some (date 2026 7 30)) == some (date 2026 7 31)
#guard s7d_due noHolidays (date 2021 8 31) none == none
#guard s7d_due noHolidays (date 2027 4 1) none == none

/-- § 7(c) with art. 49.24(a) and (g): what an institution's superintendent who
reports a death owes the attorney general, for "an individual under the care,
custody, or control of or residing in the institution". Times are minutes after
the death. Art. 49.24 does not count a hospital as an "institution". -/
def s7c_agDutiesMet (inItsCare hospital : Bool) (noticeAfter reportAfter : Option Nat) : Bool :=
  !inItsCare || hospital ||
    (noticeAfter.any (fun m => decide (m ≤ 24 * 60)) &&
      reportAfter.any (fun m => decide (m ≤ 72 * 60)))

#guard s7c_agDutiesMet true false (some 1440) (some 4320)
#guard !s7c_agDutiesMet true false (some 1441) (some 4320)
#guard !s7c_agDutiesMet true false (some 1440) (some 4321)
#guard !s7c_agDutiesMet true false (some 60) none && s7c_agDutiesMet true true none none
#guard s7c_agDutiesMet false false none none

/-! ### § 8: removal of bodies -/

inductive Purpose where
  /-- "preserving such body from loss or destruction" -/
  | preserveBody
  /-- "maintaining the flow of traffic on a highway, railroad or airport" -/
  | keepTrafficMoving
  | other
  deriving DecidableEq, Repr

/-- § 8: may the body be disturbed or removed? After a death within § 6, only
with authorization from the examiner or deputy, or for one of two purposes. -/
def s8_mayMove (commenced : Day) (d : Death) (authorized : Bool) (p : Purpose) : Option Bool :=
  (s6a_inquestRequired commenced d).map fun required =>
    !required || authorized || p == .preserveBody || p == .keepTrafficMoving

#guard s8_mayMove today { killed := true } false .other == some false
#guard s8_mayMove today { killed := true } true .other == some true
#guard s8_mayMove today { killed := true } false .keepTrafficMoving == some true
#guard s8_mayMove today {} false .other == some true

/-! ### § 9: autopsy -/

/-- The cause of death, as far as §§ 9, 10 and 10a ask. -/
inductive Disease where
  | asiaticCholera | bubonicPlague | typhusFever | smallpox
  | otherCommunicable
  | notCommunicable
  deriving DecidableEq, Repr

/-- "the pestilential diseases of Asiatic cholera, bubonic plague, typhus fever,
or smallpox". -/
def pestilential : Disease → Bool
  | .asiaticCholera | .bubonicPlague | .typhusFever | .smallpox => true
  | _ => false

def communicable : Disease → Bool
  | .notCommunicable => false
  | _ => true

inductive Requester where
  | districtAttorney | criminalDistrictAttorney | countyAttorney | other
  deriving DecidableEq, Repr

/-- § 9(a): whose request binds. A county attorney's does "where there is no
district attorney or criminal district attorney". -/
def s9a_requestBinds (countyHasDA : Bool) : Requester → Bool
  | .districtAttorney | .criminalDistrictAttorney => true
  | .countyAttorney => !countyHasDA
  | .other => false

structure AutopsyFacts where
  /-- "in the opinion of the medical examiner an autopsy is necessary" -/
  examinerThinksNecessary : Bool := false
  requests : List Requester := []
  /-- the county has a district attorney or criminal district attorney -/
  countyHasDA : Bool := true
  cause : Disease := .notCommunicable
  publicHealthDisaster : Bool := false
  deriving Repr

/-- § 10, last sentence: no autopsy is required where death "was caused by a
communicable disease during a public health disaster". -/
def s10_disasterExcuse (cause : Disease) (publicHealthDisaster : Bool) : Bool :=
  publicHealthDisaster && communicable cause

/-- § 9(a): must an autopsy "be immediately performed"? If the examiner thinks
it necessary or a binding request is made.
A choice: § 10's public-health-disaster sentence, general in its words, excuses
this duty too, a prosecutor's request included
(`CaseLaw.disasterExcusesRequest`). -/
def s9a_mustAutopsy (a : AutopsyFacts) : Bool :=
  (a.examinerThinksNecessary || a.requests.any (s9a_requestBinds a.countyHasDA)) &&
    !s10_disasterExcuse a.cause a.publicHealthDisaster

#guard s9a_mustAutopsy { examinerThinksNecessary := true }
#guard s9a_mustAutopsy { requests := [.criminalDistrictAttorney] }
#guard !s9a_mustAutopsy { requests := [.countyAttorney] }
#guard s9a_mustAutopsy { requests := [.countyAttorney], countyHasDA := false }
#guard !s9a_mustAutopsy {}
#guard !s9a_mustAutopsy
  { requests := [.districtAttorney], cause := .otherCommunicable, publicHealthDisaster := true }

/-- § 9(a): where reports are filed, with the prosecutor "of the county in which the death
occurred". -/
def s9a_recipient (countyHasDA : Bool) : Requester :=
  if countyHasDA then .districtAttorney else .countyAttorney

/-- § 9(a): a report of the cause is filed if it is "determined beyond a
reasonable doubt as a result of the investigation". -/
def s9a_causeReportDue (determinedBeyondReasonableDoubt : Bool) : Bool :=
  determinedBeyondReasonableDoubt

/-- § 9(a): a detailed report of findings is filed "Upon completion of the
autopsy". -/
def s9a_findingsReportDue (autopsyCompleted : Bool) : Bool := autopsyCompleted

/-- § 9(a): where "a complete autopsy is deemed unnecessary", a limited one
"may" be performed. -/
def s9a_mayLimit (completeDeemedUnnecessary : Bool) : Bool := completeDeemedUnnecessary

/-- § 9(a): for a body "whose identity is unknown", tests to determine identity
and cause may be authorized. -/
def s9a_mayAuthorizeTests (identityUnknown : Bool) : Bool := identityUnknown

#guard s9a_recipient true == .districtAttorney && s9a_recipient false == .countyAttorney

inductive ExamItem where
  | fingerprintsAndPalmprints | dentalChartsAndRadiographs | facialPhotographs
  | marksAndEffects | antemortemConditions | timeOfDeathObservations | burialLocation
  | fullBodyRadiographs | hairWithRoots
  deriving DecidableEq, Repr

/-- § 9(b)(1)–(7): what an examination of an unidentified person "shall
include". -/
def s9b_required : List ExamItem :=
  [.fingerprintsAndPalmprints, .dentalChartsAndRadiographs, .facialPhotographs,
   .marksAndEffects, .antemortemConditions, .timeOfDeathObservations, .burialLocation]

/-- § 9(c)(1)–(2): what it "may include". -/
def s9c_optional : List ExamItem := [.fullBodyRadiographs, .hairWithRoots]

def s9b_missing (included : List ExamItem) : List ExamItem :=
  s9b_required.filter fun i => !included.contains i

#guard s9b_required.length == 7 && s9b_missing s9b_required == []
#guard s9b_missing (s9b_required.drop 1 ++ s9c_optional) == [.fingerprintsAndPalmprints]

/-! ### §§ 10, 10a, 10b: disinterment, cremation, burial -/

/-- § 10: a body "upon which an inquest ought to have been held" and which "has
been interred" may be disinterred for it. -/
def s10_mayDisinter (inquestOughtToHaveBeenHeld interred : Bool) : Bool :=
  inquestOughtToHaveBeenHeld && interred

#guard s10_mayDisinter true true && !s10_mayDisinter false true

/-- What a crematory certificate shows. -/
inductive Shows where
  | autopsyPerformed | noAutopsyNecessary | neither
  deriving DecidableEq, Repr

/-- Who waived the 48 hours in writing. -/
inductive Waiver where
  | medicalExaminer | justiceOfThePeace | other
  deriving DecidableEq, Repr

structure Cremation where
  countyHasExaminer : Bool := true
  /-- the body is one "upon which an inquest is authorized" -/
  inquestAuthorized : Bool := false
  autopsyPerformed : Bool := false
  /-- what the certificate demanded and furnished shows, if there is one -/
  certificate : Option Shows := none
  /-- it is signed by the examiner "of the county in which the death occurred" -/
  signedByCountyExaminer : Bool := true
  /-- minutes since "the time of death as indicated on the regular death
  certificate" -/
  minutesSinceDeath : Nat
  cause : Disease := .notCommunicable
  writtenWaiver : Option Waiver := none
  publicHealthDisaster : Bool := false
  /-- the commissioner has designated this disease for the disaster -/
  designatedDisease : Bool := false
  unidentified : Bool := false
  deriving DecidableEq, Repr

/-- § 10: "Before any dead body can be lawfully cremated" the crematory must have
the examiner's certificate that an autopsy was performed or none was necessary;
and for a body on which an inquest is authorized, an autopsy or a certificate
that none was necessary.
A choice: the certificate is asked only where the county has a medical examiner
to sign it (`CaseLaw.certificateWithoutExaminer`). -/
def s10_certified (c : Cremation) : Bool :=
  !c.countyHasExaminer ||
    ((c.certificate == some .autopsyPerformed || c.certificate == some .noAutopsyNecessary) &&
      c.signedByCountyExaminer &&
      (!c.inquestAuthorized || c.autopsyPerformed || c.certificate == some .noAutopsyNecessary))

/-- § 10a: may the body be cremated at this hour? Not "within 48 hours after the
time of death" (the 48th hour is still within), unless the death certificate
shows a pestilential disease, the time is waived in writing by the county
medical examiner (a justice of the peace where there is none), or the disease is
one designated in a public health disaster. -/
def s10a_waited (c : Cremation) : Bool :=
  decide (48 * 60 < c.minutesSinceDeath) || pestilential c.cause ||
    (c.writtenWaiver == some .medicalExaminer && c.countyHasExaminer) ||
    (c.writtenWaiver == some .justiceOfThePeace && !c.countyHasExaminer) ||
    (c.publicHealthDisaster && c.designatedDisease)

/-- §§ 10, 10a and 10b together. § 10b: "If the body of a deceased person is
unidentified, a person may not cremate" it. Other laws on cremation are not
here. -/
def s10_mayCremate (c : Cremation) : Bool :=
  s10_certified c && s10a_waited c && !c.unidentified

private def pyre : Cremation :=
  { certificate := some .noAutopsyNecessary, minutesSinceDeath := 72 * 60 }

#guard s10_mayCremate pyre
#guard !s10_mayCremate { pyre with minutesSinceDeath := 2880 }
#guard s10_mayCremate { pyre with minutesSinceDeath := 2881 }
#guard !s10_mayCremate { pyre with certificate := none }
#guard !s10_mayCremate { pyre with signedByCountyExaminer := false }
#guard !s10_mayCremate { pyre with unidentified := true }
#guard s10_mayCremate { pyre with minutesSinceDeath := 60, cause := .smallpox }
#guard s10_mayCremate { pyre with minutesSinceDeath := 60, writtenWaiver := some .medicalExaminer }
#guard !s10_mayCremate
  { pyre with minutesSinceDeath := 60, writtenWaiver := some .justiceOfThePeace }
#guard s10_mayCremate
  { pyre with
    countyHasExaminer := false, certificate := none, minutesSinceDeath := 60,
    writtenWaiver := some .justiceOfThePeace }
#guard !s10_mayCremate
  { pyre with inquestAuthorized := true, certificate := some .autopsyPerformed }

/-- § 10: the examiner must determine whether an autopsy is necessary "prior to
issuing a certificate". -/
def s10_mayIssueCertificate (determined : Bool) : Bool := determined

/-- § 10: may the examiner require an autopsy "as a prerequisite to cremation"?
Not for the pestilential diseases. -/
def s10_mayRequireAutopsyFirst (cause : Disease) : Bool := !pestilential cause

/-- § 10: the crematory preserves certificates "for a period of two years from
the date of the cremation". `none`: a cremation on or after the repeal. -/
def s10_certificateKeptUntil (cremated : Day) : Option Day :=
  if a4925_inForce cremated then some (plusYears cremated 2) else none

/-- § 10b: after burial of an unidentified body the investigating agency keeps
the information "for not less than 10 years", counted here from the burial.
`none`: a burial on or after the repeal. -/
def s10b_recordsKeptAtLeastUntil (buried : Day) : Option Day :=
  if a4925_inForce buried then some (plusYears buried 10) else none

#guard s10_certificateKeptUntil (date 2024 2 29) == some (date 2026 2 28)
#guard s10b_recordsKeptAtLeastUntil (date 2026 6 1) == some (date 2036 6 1)
#guard s10_certificateKeptUntil (date 2027 4 1) == none
#guard s10b_recordsKeptAtLeastUntil (date 2027 4 1) == none

/-! ### § 11: records -/

inductive RecordItem where
  | name | placeFound | date | causeAndManner | autopsyReport | deathCertificate
  deriving DecidableEq, Repr

/-- § 11(a): what the records give and the death certificate the examiner "shall
issue". The name only "if known", the autopsy report only if there is one. -/
def s11a_required (nameKnown autopsy : Bool) : List RecordItem :=
  (if nameKnown then [.name] else []) ++ [.placeFound, .date, .causeAndManner] ++
    (if autopsy then [.autopsyReport] else []) ++ [.deathCertificate]

/-- § 11(a): copies go "promptly" to the prosecutor "in any case where further
investigation is advisable". -/
def s11a_mustDeliverCopies (furtherInvestigationAdvisable : Bool) : Bool :=
  furtherInvestigationAdvisable

#guard s11a_required true false == [.name, .placeFound, .date, .causeAndManner, .deathCertificate]
#guard !(s11a_required false true).contains .name

inductive RecordKind where
  /-- "a photograph or x-ray of a body taken during an autopsy" -/
  | autopsyImage
  /-- "information relating to the next of kin of a decedent" -/
  | nextOfKin
  | otherRecord
  deriving DecidableEq, Repr

structure Request where
  received : Day
  kind : RecordKind
  /-- "a discretionary exception under Chapter 552, Government Code" applies -/
  discretionaryException : Bool := false
  /-- "under a subpoena or authority of other law" -/
  subpoenaOrOtherLaw : Bool := false
  /-- the person "died while in the custody of law enforcement" -/
  diedInCustody : Bool := false
  deriving DecidableEq, Repr

/-- The day § 11(d) first reaches: requests received on or after it (H.B. 4490
§ 2). -/
def s11dFrom : Day := date 2025 6 20

/-- § 11(a) and (d): must the record be disclosed? "The records may not be
withheld, subject to a discretionary exception"; an autopsy image is excepted
unless (1) subpoena or other law or (2) death in custody; next-of-kin
information is excepted unless subpoena or other law. `none`: received on or
after the repeal. -/
def s11_mustDisclose (r : Request) : Option Bool :=
  if a4925_inForce r.received then
    some <| match r.kind with
      | .autopsyImage => r.subpoenaOrOtherLaw || r.diedInCustody
      | .nextOfKin =>
        if s11dFrom ≤ r.received then r.subpoenaOrOtherLaw
        else !r.discretionaryException
      | .otherRecord => !r.discretionaryException
  else none

private def photo : Request := { received := date 2026 6 1, kind := .autopsyImage }
#guard s11_mustDisclose photo == some false
#guard s11_mustDisclose { photo with diedInCustody := true } == some true
#guard s11_mustDisclose { photo with subpoenaOrOtherLaw := true } == some true
#guard s11_mustDisclose { photo with kind := .nextOfKin, diedInCustody := true } == some false
#guard s11_mustDisclose { photo with kind := .nextOfKin, received := date 2025 6 19 } == some true
#guard s11_mustDisclose { photo with kind := .nextOfKin, received := date 2025 6 20 } == some false
#guard s11_mustDisclose { photo with kind := .otherRecord } == some true
#guard s11_mustDisclose { photo with kind := .otherRecord, discretionaryException := true }
  == some false
#guard s11_mustDisclose { photo with received := date 2027 4 1 } == none

/-- § 11(b): may the governmental body withhold an image "without requesting a
decision from the attorney general"? Not one that (a)(1) or (2) requires it to
disclose. Requests received on or after September 1, 2013 (S.B. 457 § 2). -/
def s11b_mayWithholdWithoutDecision (r : Request) : Option Bool :=
  (s11_mustDisclose r).map fun must =>
    decide (date 2013 9 1 ≤ r.received) && r.kind == .autopsyImage && !must

#guard s11b_mayWithholdWithoutDecision photo == some true
#guard s11b_mayWithholdWithoutDecision { photo with diedInCustody := true } == some false
#guard s11b_mayWithholdWithoutDecision { photo with received := date 2013 8 31 } == some false

structure Recipient where
  /-- an organ and tissue procurement organization, hospital, or other covered
  entity -/
  coveredEntity : Bool
  /-- it "treated the deceased person before death" -/
  treated : Bool := false
  /-- it "procured any anatomical gift from the body" -/
  procuredGift : Bool := false
  deriving DecidableEq, Repr

/-- § 11(c): the examiner "may release a copy of an autopsy report" to a covered
entity that treated the person or procured a gift. A report so released stays
confidential and outside Chapter 552. From June 15, 2021; `none` from the repeal
on. -/
def s11c_mayRelease (on : Day) (r : Recipient) : Option Bool :=
  if a4925_inForce on then
    some (decide (date 2021 6 15 ≤ on) && r.coveredEntity && (r.treated || r.procuredGift))
  else none

#guard s11c_mayRelease today { coveredEntity := true, procuredGift := true } == some true
#guard s11c_mayRelease today { coveredEntity := true } == some false
#guard s11c_mayRelease today { coveredEntity := false, treated := true } == some false

/-! ### §§ 13, 13A, 14 -/

/-- § 13: on finding an unidentified body or part (§ 6(a)(3)(B)), the examiner
"may request" a forensic anthropologist, who "must hold a doctoral degree in
anthropology with an emphasis in physical anthropology". -/
def s13_mayRequest (r : Remains) (doctorate physicalEmphasis : Bool) : Bool :=
  unidentified r && doctorate && physicalEmphasis

#guard s13_mayRequest stranger true true && !s13_mayRequest stranger true false
#guard !s13_mayRequest { stranger with knownPersonToInter := true } true true

/-- What the anthropologist looks for. -/
inductive Inquiry where
  | humanOrAnimal | childbirthInjuryOrDisease | sex | race | age | stature | physicalAnomalies
  | cause | manner | timeOfDeath
  deriving DecidableEq, Repr

/-- § 13: the anthropologist "shall attempt to establish" these; he "may also
attempt to establish the cause, manner, and time of death". -/
def s13_mustAttempt : Inquiry → Bool
  | .cause | .manner | .timeOfDeath => false
  | _ => true

#guard s13_mustAttempt .humanOrAnimal && s13_mustAttempt .stature && !s13_mustAttempt .cause

inductive Payer where
  /-- "the county's district attorney" -/
  | countyDistrictAttorney
  | countyOffice
  | other
  deriving DecidableEq, Repr

structure Fee where
  /-- the day the service was provided -/
  service : Day
  payer : Payer
  amount : Cents
  /-- the amount the commissioners court approved before assessment, if any -/
  approved : Option Cents
  /-- "the amount necessary to provide the services" -/
  necessary : Cents
  reasonable : Bool := true
  deriving DecidableEq, Repr

/-- § 13A: "reasonable fees", the amount approved beforehand, not more than
necessary, and it "may not be assessed against the county's district attorney or
a county office". Services on or after June 17, 2011 (S.B. 1233); `none` for a
service from the repeal on. -/
def s13A_mayAssess (f : Fee) : Option Bool :=
  if a4925_inForce f.service then
    some (decide (date 2011 6 17 ≤ f.service) && f.reasonable && f.approved == some f.amount &&
      decide (f.amount ≤ f.necessary) && f.payer == .other)
  else none

private def testimony : Fee :=
  { service := date 2026 6 1, payer := .other, amount := 500_00, approved := some 500_00,
    necessary := 500_00 }
#guard s13A_mayAssess testimony == some true
#guard s13A_mayAssess { testimony with approved := none } == some false
#guard s13A_mayAssess { testimony with necessary := 499_99 } == some false
#guard s13A_mayAssess { testimony with payer := .countyOffice } == some false
#guard s13A_mayAssess { testimony with payer := .countyDistrictAttorney } == some false
#guard s13A_mayAssess { testimony with service := date 2011 6 16 } == some false
#guard s13A_mayAssess { testimony with service := date 2027 4 1 } == none

/-- § 14: "A person commits an offense if the person knowingly violates this
article", "a Class B misdemeanor". `on` is the day of the conduct; `none` from
the repeal on, when ch. 49A's offense takes its place. -/
def s14_grade (on : Day) (violates : Bool) (mental : Culpability) : Option Grade :=
  if a4925_inForce on && violates && mental.proves .knowing then some .classB else none

#guard s14_grade today true .knowing == some .classB
#guard s14_grade today true .intentional == some .classB
#guard s14_grade today true .reckless == none && s14_grade today false .knowing == none
#guard s14_grade (date 2027 4 1) true .knowing == none

/-! ## 8. What the text guarantees -/

/-- **Art. 1.09 forbids a cruel punishment whether or not it is unusual**, and an
unusual one whether or not it is cruel. -/
theorem either_suffices (b : Bool) :
    a109_forbids (.punishment true b) = true ∧ a109_forbids (.punishment b true) = true := by
  cases b <;> decide

/-- **The endorsement exemption excuses the signature and no other requisite.** -/
theorem only_signature_excused (x : Indictment) (holiday : Holidays) (r : Requisite)
    (h : r ≠ .signature) :
    r ∈ a21011d_missing true x holiday ↔ r ∈ DiscoveryAndChargingInstruments.missing x holiday := by
  simp [a21011d_missing, a21011d_excused, h]

/-- **An unsigned paper filing gets no help from art. 21.011(d).** -/
theorem paper_filing_unchanged (x : Indictment) (holiday : Holidays) :
    a21011d_missing false x holiday = DiscoveryAndChargingInstruments.missing x holiday := by
  simp [a21011d_missing, a21011d_excused]

/-- **Every art. 21.20 information is one under Const. art. V § 12(b)**, whose
"attorney for the State" is wider than "district or county attorney". -/
theorem information_meets_constitution (p : Paper) (h : a2120_isInformation p = true) :
    CN.CourtsAndJuries.isInformation (asConstitutionalInstrument p) = true := by
  simp only [a2120_isInformation, Bool.and_eq_true] at h
  obtain ⟨⟨⟨⟨⟨⟨hw, _⟩, hp⟩, _⟩, _⟩, hc⟩, _⟩ := h
  simp [CN.CourtsAndJuries.isInformation, asConstitutionalInstrument, hw, hp, hc]

/-- **No capital offense is prosecuted by information.** -/
theorem no_capital_information (p : Paper) (h : p.grade = .capital) :
    a2120_isInformation p = false := by
  have : a2120_mayBeByInformation p.grade p.waiver = false := by
    rw [h]
    cases p.waiver <;>
      simp [a2120_mayBeByInformation, Grade.isMisdemeanor, Grade.rank,
        CN.RightsOfTheAccused.art1141ValidWaiver]
  simp [a2120_isInformation, this]

/-- **A sole owner may always be named.** -/
theorem owner_may_be_named (o : Person) (p : Option Person) (k : Bool) :
    a2108_authorized (.one o p) k (.inNames [o]) = true := by
  simp [a2108_authorized]

/-- **Without good cause no one applying under (b) gets the information.** -/
theorem no_good_cause_no_disclosure (a : Application) (h : a.goodCauseFound = false) :
    a3529b_shallPermit a = false := by
  simp [a3529b_shallPermit, a3529b_goodCause, h]

/-- **A suspected unlawful death or a suicide always calls for an inquest.** -/
theorem unlawful_means_or_suicide (c : Day) (d : Death) (hc : a4925_inForce c = true)
    (h : d.suspicionOfUnlawfulMeans = true ∨ d.suicide = true) :
    s6a_inquestRequired c d = some true := by
  have : ∃ l, s6a_cases c d = some l ∧ (4 ∈ l ∨ 5 ∈ l) := by
    refine ⟨_, by simp only [s6a_cases, hc, ite_true]; rfl, ?_⟩
    rcases h with h | h
    · left; simp [s6a4, h]
    · right; simp [s6a5, h]
  obtain ⟨l, hl, hm⟩ := this
  cases l <;> simp_all [s6a_inquestRequired]

/-- **For a person identified, the 2023 rewording changed nothing.** -/
theorem identified_unchanged (c c' : Day) (d : Death)
    (h : ∀ r, d.found = some r → unidentified r = false) : s6a3 c d = s6a3 c' d := by
  unfold s6a3
  cases hf : d.found with
  | none => rfl
  | some r => simp [h r hf]

/-- **A death within 24 hours after admission calls for an inquest even under
sentence of the law**: "except under sentence of the law" is in subdivision (2)
and takes nothing from (1). -/
theorem admission_death_whatever_the_sentence (c : Day) (d : Death) (m : Nat)
    (hc : a4925_inForce c = true) (hd : d.minutesAfterAdmission = some m) (hm : m ≤ 24 * 60) :
    s6a_inquestRequired c d = some true := by
  have h1 : s6a1 d = true := by
    simp only [s6a1, hd, Option.any_some, Bool.or_eq_true, decide_eq_true_eq]
    exact .inl hm
  simp [s6a_inquestRequired, s6a_cases, hc, h1]

/-- **An unidentified body is not cremated**, whatever certificate or waiver
there is. -/
theorem unidentified_not_cremated (c : Cremation) (h : c.unidentified = true) :
    s10_mayCremate c = false := by
  simp [s10_mayCremate, h]

/-- **A pestilential death still needs the certificate**: the disease removes the
wait and the autopsy prerequisite only. -/
theorem smallpox_still_certified (c : Cremation) (h₁ : c.countyHasExaminer = true)
    (h₂ : c.certificate = none) : s10_mayCremate c = false := by
  simp [s10_mayCremate, s10_certified, h₁, h₂]

/-- **A death in custody opens the autopsy images.** -/
theorem custody_images (r : Request) (h : a4925_inForce r.received = true)
    (h₁ : r.kind = .autopsyImage) (h₂ : r.diedInCustody = true) :
    s11_mustDisclose r = some true := by
  simp [s11_mustDisclose, h, h₁, h₂]

/-! ## 9. Questions the text leaves open -/

namespace CaseLaw

def certaintyFromFace : OpenQuestion where
  sections := [(.CR, "21.04")]
  question := "On an exception before trial, must the pleading itself give the certainty to \
    plead the judgment in bar, or is it enough that the accused could later prove facts showing \
    which offense was tried?"
  assumed := "The face of the pleading must give it (`a2104_certain`)."

def certaintyFromFace_ruling : Ruling certaintyFromFace where
  citation := "Kass v. State, 642 S.W.2d 463, 465 (Tex. Crim. App. 1981) (panel op.; State's \
    motion for rehearing denied in No. 65498 and granted on waiver by plea in No. 65365)"
  opinion := 1798762
  court := .highest
  words := "when a sufficient exception to the allegations is asserted pretrial, the accused is \
    entitled at that point to have the face of the State's pleading aver facts which will \" \
    precisely distinguish the conduct alleged from other conduct by the accused, and thereby \
    insure a bar to a subsequent prosecution for the same offense."
  holding := "The face. That the accused could later prove which offense was tried does not \
    answer a proper pretrial exception."
  changed := false
  currency := "Art. 21.04 has not been amended since 1966, before the opinion."

def goodCause : OpenQuestion where
  sections := [(.CR, "35.29")]
  question := "Art. 35.29(b) does not define good cause. Is a possibility of jury misconduct \
    that a party wishes to investigate good cause?"
  assumed := "No: a reason resting on misconduct needs a firm foundation (`a3529b_goodCause`)."

def goodCause_ruling : Ruling goodCause where
  citation := "Romero v. State, Nos. 14-11-00927-CR & 14-11-00928-CR (Tex. App.—Houston [14th \
    Dist.] Jan. 24, 2013) (published)"
  opinion := 2987863
  court := .appeals
  words := "What constitutes good cause must be based upon more than a mere possibility that \
    jury misconduct might have occurred; it must have a firm foundation."
  holding := "No. Good cause must rest on more than a mere possibility of misconduct; it must \
    have a firm foundation."
  changed := false
  currency := "S.B. 270 (2013) rewrote art. 35.29 into subsections and added (c); the standard \
    of a showing of good cause is the same before and after."

def confidentialBeyondPersonal : OpenQuestion where
  sections := [(.CR, "35.29"), (.GV, "311.005")]
  question := "Art. 35.29(a) names information about a serving juror, 'including' home address, \
    numbers 'and other personal information'. Is collected information that is not personal \
    confidential too?"
  assumed := "Yes: the list enlarges and does not limit (`a3529a_confidential`)."

theorem confidentialBeyondPersonal_settled : Settled confidentialBeyondPersonal := sorry

def ownershipSomeOfMany : OpenQuestion where
  sections := [(.CR, "21.08")]
  question := "For joint property, art. 21.08 allows ownership 'in all or either of them'. May \
    two of three owners be named?"
  assumed := "The article authorizes all or one (`a2108_authorized`)."

theorem ownershipSomeOfMany_settled : Settled ownershipSomeOfMany := sorry

def ownershipUnknownDiligence : OpenQuestion where
  sections := [(.CR, "21.08")]
  question := "Is ownership 'unknown to the grand jury' when the grand jury did not know it but \
    could have learned it with reasonable diligence?"
  assumed := "Yes: only what the grand jury knew counts (`a2108_authorized`)."

theorem ownershipUnknownDiligence_settled : Settled ownershipUnknownDiligence := sorry

def signatureIsEndorsement : OpenQuestion where
  sections := [(.CR, "21.011"), (.CR, "21.02"), (.CR, "21.21")]
  question := "Does the exemption of an electronically transmitted instrument from being \
    'endorsed by a natural person' excuse the foreman's or prosecutor's official signature?"
  assumed := "Yes (`a21011d_excused`)."

theorem signatureIsEndorsement_settled : Settled signatureIsEndorsement := sorry

def criminalDistrictAttorney : OpenQuestion where
  sections := [(.CR, "21.20")]
  question := "Art. 21.20 names the district or county attorney. Is a paper filed by a criminal \
    district attorney an information?"
  assumed := "Yes (`a2120_filer`)."

def criminalDistrictAttorney_statute : StatuteAnswer criminalDistrictAttorney where
  citation := "Tex. Gov't Code § 44.255(a) (McLennan County; see the parallel county sections of ch. 44)"
  code := .GV
  sect := "44.255"
  words := "The criminal district attorney of McLennan County has all the powers, duties, and \
    privileges in McLennan County that are conferred by law on county and district attorneys."
  holding := "Yes. Tex. Const. art. V, § 12(b) speaks of an information presented by \"an attorney for \
    the State\", and the county sections of Gov't Code ch. 44 that provide for a criminal \
    district attorney give that officer the powers and duties, or the representation of the \
    State, that district and county attorneys have (for example § 44.255(a), McLennan County). \
    Filing an information is among them."
  changed := false

def expiredProvisionalLicense : OpenQuestion where
  sections := [(.CR, "49.25"), (.OC, "155.101")]
  question := "Is a physician still qualified as one who 'has been granted a provisional \
    license' after that license has expired without a full license?"
  assumed := "Yes: the words ask only that it was granted (`s2a_qualified`)."

theorem expiredProvisionalLicense_settled : Settled expiredProvisionalLicense := sorry

def custodyWithin24Hours : OpenQuestion where
  sections := [(.CR, "49.25")]
  question := "In § 6(a)(1), does 'within twenty-four hours' also limit a death 'in prison or \
    in jail'?"
  assumed := "No: a death in prison or jail counts whenever it happens (`s6a1`)."

theorem custodyWithin24Hours_settled : Settled custodyWithin24Hours := sorry

def executionException : OpenQuestion where
  sections := [(.CR, "49.25")]
  question := "In § 6(a)(2), does 'except under sentence of the law' also except a person who \
    'is killed' by a lawful execution?"
  assumed := "No: it limits only the unnatural death limb (`s6a2`)."

theorem executionException_settled : Settled executionException := sorry

def sixtiethDayRolls : OpenQuestion where
  sections := [(.CR, "49.25"), (.GV, "311.002"), (.GV, "311.014")]
  question := "Where the 60th day of § 7(d) falls on a weekend or legal holiday, does the \
    period run to the next working day?"
  assumed := "Yes, by Gov't Code § 311.014(b) (`s7d_due`)."

def sixtiethDayRolls_statute : StatuteAnswer sixtiethDayRolls where
  citation := "Tex. Gov't Code § 311.014(b)"
  code := .GV
  sect := "311.014"
  words := "If the last day of any period is a Saturday, Sunday, or legal holiday, the period is \
    extended to include the next day that is not a Saturday, Sunday, or legal holiday."
  holding := "Yes. 'Not later than ... the 60th day after the date the investigation began' is a \
    forward-counted period whose last day is extended. Ch. 311 reaches this later amendment of \
    art. 49.25 through § 311.002(2). The extended 60th day is then compared with the \
    10-working-day date."
  changed := false

def disasterExcusesRequest : OpenQuestion where
  sections := [(.CR, "49.25")]
  question := "Does § 10's public-health-disaster exception excuse an autopsy that § 9(a) \
    requires because a prosecutor asked for it?"
  assumed := "Yes (`s9a_mustAutopsy`)."

theorem disasterExcusesRequest_settled : Settled disasterExcusesRequest := sorry

def certificateWithoutExaminer : OpenQuestion where
  sections := [(.CR, "49.25")]
  question := "§ 10 says 'any dead body' needs the medical examiner's certificate before \
    cremation. Does it reach a county with no medical examiner?"
  assumed := "No (`s10_certified`)."

theorem certificateWithoutExaminer_settled : Settled certificateWithoutExaminer := sorry

end CaseLaw

end TxLaw.Rules.CR.PleadingsJurorInformationAndInquests
