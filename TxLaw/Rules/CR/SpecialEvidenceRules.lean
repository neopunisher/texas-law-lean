import TxLaw.Rules.Core
import TxLaw.Rules.CR.StatementsAndSuppression

/-!
# Code of Criminal Procedure arts. 38.30, 38.36 and 38.141: interpreters, murder evidence, covert agents

From the official text as downloaded (current through the 89th Legislature,
2025). This is a reading aid, not legal advice.

**Modelled.**
* art. 38.30(a): when an interpreter must be appointed and sworn, and when the
  person may be permitted to nominate an intermediary; with Gov't Code
  § 57.002(b-1)–(e) and § 157.101(d), which say who may be appointed
  ("as provided by Section 57.002, Government Code");
* art. 38.30(a-1): the telephone interpreter, dated by forum (before
  1 September 2005 the article had no such subsection; until 1 September 2015
  it reached only a Class C misdemeanor trial or a proceeding before a
  magistrate);
* art. 38.30(b)–(c): the daily fee, travel, and a county's own schedule;
* art. 38.36(a): what either side may offer in a murder prosecution, and
  exclusion under Rules of Evidence 404(b) and 403 (*Smith v. State*);
* art. 38.36(b): family violence evidence and expert testimony when the defendant
  raises Penal Code § 9.31, 9.32 or 9.33, with "family violence" as Family Code
  § 71.004 defines it (and § 71.0021(a) for dating violence);
* art. 38.141(a)–(c): corroboration of a covert witness in a Health and Safety
  Code chapter 481 prosecution. What "tending to connect" takes is the test of
  art. 38.14 (*Malone v. State*), so `tendsToConnect` is the one in
  `TxLaw.Rules.CR.StatementsAndSuppression`. A choice: an accomplice's testimony
  is "other evidence" than the covert witness's and counts for what it shows
  (`CaseLaw.accompliceCorroboratesCovertAgent`);
* Civil Practice and Remedies Code § 21.021: the four tests for a county to which
  Gov't Code § 57.002(d-1) applies.

**Not modelled.**
* art. 38.30(a), second sentence (any person may be subpoenaed, attached or
  recognized to act as interpreter, "under the same rules and penalties as are
  provided for witnesses"): compulsory process, whose rules are elsewhere;
* interpreters for deaf persons (art. 38.31), which is another article; how
  competent an interpreter is, and what "considered to possess adequate
  interpreting skills" takes (a finding);
* the words S.B. 1537 (2025, effective May 30, 2025) added to art. 38.30(a),
  "as provided by Section 57.002, Government Code" and "Subject to Section
  57.002": the earlier text ("an interpreter must be sworn to interpret") states
  the same conditions, so no dated version is given. Text before
  1 September 2005 was not read, and art. 38.30(b)–(c) are computed without a
  date, although the article was also amended in 1979 and 1991;
* Gov't Code § 57.002(f)–(i) (lists, civil costs, reports), and earlier texts of
  § 57.002 and § 157.101;
* earlier texts of Family Code §§ 71.004, 71.0021 and 261.001: art. 38.36(b) is
  read with today's definitions whatever the date. Section 71.004 was amended by
  Acts 2001, ch. 91 (effective September 1, 2001; the act that added § 71.0021,
  to which § 71.004(3) refers), by Acts 2015, ch. 117, and by Acts 2017, chs. 319
  and 1136; § 71.0021 by Acts 2011, ch. 872, and Acts 2015, ch. 117; § 261.001
  many times, most recently in 2025. Their transition clauses were not read.
  The definitions of "family" and "household" they use (§§ 71.003 and 71.005)
  date in that form from Acts 1997, ch. 34 (effective May 5, 1997), and
  § 71.003 was amended by Acts 2001, ch. 821; the earlier law was not read;
* relevance, expert qualification (Tex. R. Evid. 702), what it takes to "raise"
  a justification, and the justifications themselves (see
  `TxLaw.Rules.PE.SelfDefense`);
* before September 1, 1994 art. 38.36 did not exist (its forerunner was Penal
  Code § 19.06, whose text is not modelled);
* art. 38.141 was added by Acts 2001, ch. 1102, effective September 1, 2001.
  That act's transition clause is not on disk and was not read, so nothing is
  said about offenses before that date. H.B. 4504 (2023, effective
  January 1, 2025) changed only the two article numbers in (c);
* art. 38.14 itself: where the covert witness is also an accomplice, or an
  accomplice's testimony corroborates him, what art. 38.14 asks before a
  conviction may rest on the accomplice's testimony is a separate question, not
  computed here;
* art. 38.17 (the instruction to acquit), and whether any error was harmless.
-/

namespace TxLaw.Rules.CR.SpecialEvidenceRules

open TxLaw.Rules.CR.StatementsAndSuppression (Item tendsToConnect)

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CR, "38.30"), (.CR, "38.31"), (.CR, "38.36"), (.CR, "38.141"), (.CR, "38.14"),
   (.CR, "2A.001"), (.CR, "2A.002"), (.GV, "57.001"), (.GV, "57.002"), (.GV, "157.001"),
   (.GV, "157.101"), (.CP, "21.021"), (.PE, "9.31"), (.PE, "9.32"), (.PE, "9.33"),
   (.PE, "19.02"), (.PE, "19.03"), (.FA, "71.0021"), (.FA, "71.003"), (.FA, "71.004"),
   (.FA, "71.005"), (.FA, "261.001")]

#guard citesExist cites

/-! ## 1. Art. 38.30(a): when an interpreter must be appointed -/

/-- "a person charged or a witness". -/
inductive Role where
  | charged | witness | other
  deriving DecidableEq, Repr

/-- The person said to need an interpreter, as "the court determines". -/
structure Person where
  role : Role := .charged
  /-- "understand ... the English language" -/
  understandsEnglish : Bool := true
  /-- "... speak the English language" -/
  speaksEnglish : Bool := true
  deriving DecidableEq, Repr

/-- Who asked for the interpreter. -/
structure Asked where
  /-- "a motion for appointment of an interpreter is filed by any party" -/
  motionByParty : Bool := false
  /-- "or on motion of the court" -/
  courtsOwnMotion : Bool := false
  /-- A witness asks, with no motion. Art. 38.30 does not name this; Gov't Code
  § 57.002(a) does ("or requested by a witness"). -/
  requestedByWitness : Bool := false
  deriving DecidableEq, Repr

/-- "does not understand and speak the English language". **A choice:** lacking
either is enough (`CaseLaw.understandAndSpeak`). -/
def doesNotUnderstandAndSpeak (p : Person) : Bool :=
  !(p.understandsEnglish && p.speaksEnglish)

/-- art. 38.30(a): "when a motion for appointment of an interpreter is filed by
any party or on motion of the court and if the court determines that a person
charged or a witness does not understand and speak the English language, an
interpreter must be appointed ... and sworn to interpret for the person charged
or the witness." -/
def s3830a_mustAppoint (a : Asked) (p : Person) : Bool :=
  (a.motionByParty || a.courtsOwnMotion) &&
  (p.role == .charged || p.role == .witness) &&
  doesNotUnderstandAndSpeak p

/-- Gov't Code § 57.002(a): a court "shall appoint" when "a motion for the
appointment of an interpreter or provider is filed by a party or requested by a
witness". Only who asked; not whether the person needs one. -/
def gv57002a_asked (a : Asked) : Bool := a.motionByParty || a.requestedByWitness

#guard s3830a_mustAppoint { motionByParty := true } { speaksEnglish := false }
#guard s3830a_mustAppoint { courtsOwnMotion := true }
  { role := .witness, understandsEnglish := false, speaksEnglish := false }
-- No motion by anyone: the article's command is not triggered.
#guard !s3830a_mustAppoint {} { speaksEnglish := false }
-- The person understands and speaks English.
#guard !s3830a_mustAppoint { motionByParty := true } {}
#guard !s3830a_mustAppoint { motionByParty := true } { role := .other, speaksEnglish := false }

/-- **Two triggers.** A witness's own request triggers Gov't Code § 57.002(a)'s
"shall appoint" but not art. 38.30(a), which asks for a motion of a party or of
the court. -/
theorem witness_request_alone (p : Person) :
    s3830a_mustAppoint { requestedByWitness := true } p = false ∧
    gv57002a_asked { requestedByWitness := true } = true := by
  exact ⟨rfl, rfl⟩

/-- Only "a person charged or a witness". -/
theorem interpreter_only_for_charged_or_witness (a : Asked) (p : Person) (h : p.role = .other) :
    s3830a_mustAppoint a p = false := by
  simp [s3830a_mustAppoint, h]

/-! ## 2. "as provided by Section 57.002, Government Code": who may be appointed -/

/-- Gov't Code § 157.101(d): the designation a license carries. -/
inductive Designation where
  /-- (d)(1): "basic designation". -/
  | basic
  /-- (d)(2): "master designation". -/
  | master
  deriving DecidableEq, Repr

/-- The court in which the proceeding is. -/
inductive CourtSitting where
  /-- "justice courts and municipal courts that are not municipal courts of
  record", the judge not acting as a magistrate. -/
  | justiceOrMunicipalNotOfRecord
  /-- Such a court, "in which the judge is acting as a magistrate". -/
  | actingAsMagistrate
  | otherCourt
  deriving DecidableEq, Repr

/-- § 157.101(d)(1)–(2): what each designation permits. -/
def s157101d_permits (d : Designation) (c : CourtSitting) : Bool :=
  match d with
  | .basic => c == .justiceOrMunicipalNotOfRecord
  | .master => true

/-- The county of the proceeding, with what Civil Practice and Remedies Code
§ 21.021 asks of it. -/
structure County where
  population : Nat := 100000
  /-- (1): how many judicial districts the county "is part of". -/
  judicialDistricts : Nat := 1
  /-- (1): how many "district courts with regular terms" it has. -/
  districtCourtsWithRegularTerms : Nat := 1
  /-- (1): it "is part of a district in which a county borders on the
  international boundary of the United States and the Republic of Mexico". -/
  inDistrictWithBorderCounty : Bool := false
  /-- (2), (3): it "borders on the international boundary". -/
  bordersMexico : Bool := false
  /-- (2): it "is in a judicial district composed of four counties". -/
  inFourCountyDistrict : Bool := false
  /-- (4): how many "district courts or judicial districts" it has. -/
  courtsOrDistricts : Nat := 1
  /-- (3), (4): how many of those are "wholly within the county". -/
  courtsOrDistrictsWhollyWithin : Nat := 0
  /-- (4): it "borders on the Gulf of Mexico". -/
  bordersGulf : Bool := false
  deriving DecidableEq, Repr

/-- § 21.021(1): "is part of two or more judicial districts, that has two or more
district courts with regular terms, and that is part of a district in which a
county borders on the international boundary". A county that itself borders is
such a county of its own district. -/
def cp21021_1 (co : County) : Bool :=
  decide (2 ≤ co.judicialDistricts) && decide (2 ≤ co.districtCourtsWithRegularTerms) &&
  (co.bordersMexico || co.inDistrictWithBorderCounty)

/-- § 21.021(2): "borders on the international boundary ... and that is in a
judicial district composed of four counties". -/
def cp21021_2 (co : County) : Bool := co.bordersMexico && co.inFourCountyDistrict

/-- § 21.021(3): "borders on the international boundary ... and that has three or
more district courts or judicial districts wholly within the county". -/
def cp21021_3 (co : County) : Bool :=
  co.bordersMexico && decide (3 ≤ co.courtsOrDistrictsWhollyWithin)

/-- § 21.021(4): "borders on the Gulf of Mexico and that has four or more district
courts or judicial districts of which two or more courts or districts are wholly
within the county". -/
def cp21021_4 (co : County) : Bool :=
  co.bordersGulf && decide (4 ≤ co.courtsOrDistricts) &&
  decide (2 ≤ co.courtsOrDistrictsWhollyWithin)

/-- § 21.021: "a county that: (1) ...; (2) ...; (3) ...; or (4) ...". -/
def cp21021Applies (co : County) : Bool :=
  cp21021_1 co || cp21021_2 co || cp21021_3 co || cp21021_4 co

#guard cp21021_1
  { judicialDistricts := 2, districtCourtsWithRegularTerms := 2, inDistrictWithBorderCounty := true }
#guard !cp21021_1
  { judicialDistricts := 2, districtCourtsWithRegularTerms := 1, inDistrictWithBorderCounty := true }
#guard !cp21021_1
  { judicialDistricts := 1, districtCourtsWithRegularTerms := 2, inDistrictWithBorderCounty := true }
#guard cp21021_2 { bordersMexico := true, inFourCountyDistrict := true }
#guard !cp21021_2 { inFourCountyDistrict := true }
#guard cp21021_3 { bordersMexico := true, courtsOrDistrictsWhollyWithin := 3 }
#guard !cp21021_3 { bordersMexico := true, courtsOrDistrictsWhollyWithin := 2 }
#guard cp21021Applies
  { bordersGulf := true, courtsOrDistricts := 4, courtsOrDistrictsWhollyWithin := 2 }
#guard !cp21021Applies
  { bordersGulf := true, courtsOrDistricts := 4, courtsOrDistrictsWhollyWithin := 1 }
#guard !cp21021Applies
  { bordersGulf := true, courtsOrDistricts := 3, courtsOrDistrictsWhollyWithin := 2 }
#guard !cp21021Applies {}

/-- A county that neither borders Mexico or the Gulf nor shares a district with a
border county is never within § 21.021. -/
theorem cp21021_needs_border_or_gulf (co : County) (hm : co.bordersMexico = false)
    (hd : co.inDistrictWithBorderCounty = false) (hg : co.bordersGulf = false) :
    cp21021Applies co = false := by
  simp [cp21021Applies, cp21021_1, cp21021_2, cp21021_3, cp21021_4, hm, hd, hg]

/-- What the proceeding needs. -/
structure Need where
  /-- "the language necessary in the proceeding" is Spanish. -/
  spanish : Bool := true
  /-- (d)(2): the court finds "that there is no licensed court interpreter
  within 75 miles who can interpret in the language". -/
  noLicensedWithin75Miles : Bool := false
  court : CourtSitting := .otherCourt
  deriving DecidableEq, Repr

/-- A spoken language interpreter proposed for appointment. -/
structure Interpreter where
  /-- The designation of his court interpreter license (§ 157.001(2)), if he
  holds one. -/
  license : Option Designation := some .master
  /-- A "certified court interpreter" (§ 57.001(1): for a hearing-impaired
  individual). Only (d) asks. -/
  certified : Bool := false
  /-- (e)(1): "qualified by the court as an expert under the Texas Rules of
  Evidence". -/
  qualifiedAsExpert : Bool := false
  /-- Completed years. -/
  age : Nat := 30
  /-- (e)(3): "a party to the proceeding". -/
  isParty : Bool := false
  deriving DecidableEq, Repr

/-- § 57.002(c): "in a county with a population of less than 50,000". -/
def s57002c (co : County) : Bool := decide (co.population < 50000)

/-- § 57.002(d): "in a county with a population of 50,000 or more", one "who is
not a certified or licensed court interpreter if: (1) the language ... is ...
other than Spanish; and (2) the court makes a finding that there is no licensed
court interpreter within 75 miles". -/
def s57002d (co : County) (n : Need) (i : Interpreter) : Bool :=
  decide (50000 ≤ co.population) && !n.spanish && n.noLicensedWithin75Miles && !i.certified

/-- § 57.002(d-1): a county to which Civil Practice and Remedies Code § 21.021
applies. -/
def s57002d1 (co : County) : Bool := cp21021Applies co

/-- § 57.002(e): "(1) must be qualified by the court as an expert ...; (2) must
be at least 18 years of age; and (3) may not be a party". (e) names (c) and (d);
(d-1) reaches it by its own "Subject to Subsection (e)". -/
def s57002e (i : Interpreter) : Bool := i.qualifiedAsExpert && decide (18 ≤ i.age) && !i.isParty

/-- May this person be appointed? A licensed interpreter under (a) or (b) "must
hold a license that includes the appropriate designation" (b-1); one without a
license only under (c), (d) or (d-1). **A choice:** a licensee whose designation
does not reach the court is still "a licensed court interpreter", so (c), (d)
and (d-1), which speak of one who is not, do not take him
(`CaseLaw.basicLicenseeAsUnlicensed`). -/
def s57002_mayAppoint (co : County) (n : Need) (i : Interpreter) : Bool :=
  match i.license with
  | some d => s157101d_permits d n.court
  | none => (s57002c co || s57002d co n i || s57002d1 co) && s57002e i

#guard s57002_mayAppoint {} {} {}
#guard !s57002_mayAppoint {} {} { license := some .basic }
#guard s57002_mayAppoint {} { court := .justiceOrMunicipalNotOfRecord } { license := some .basic }
#guard !s57002_mayAppoint {} { court := .actingAsMagistrate } { license := some .basic }
-- 49,999 people is "less than 50,000"; 50,000 is not.
#guard s57002_mayAppoint { population := 49999 } {} { license := none, qualifiedAsExpert := true }
#guard !s57002_mayAppoint { population := 50000 } {} { license := none, qualifiedAsExpert := true }
-- In the large county: another language and nobody licensed within 75 miles.
#guard s57002_mayAppoint {} { spanish := false, noLicensedWithin75Miles := true }
  { license := none, qualifiedAsExpert := true }
#guard !s57002_mayAppoint {} { noLicensedWithin75Miles := true }
  { license := none, qualifiedAsExpert := true }
-- A border county under § 21.021, even for Spanish; but not a 17-year-old or a party.
#guard s57002_mayAppoint { bordersMexico := true, inFourCountyDistrict := true } {}
  { license := none, qualifiedAsExpert := true }
#guard s57002_mayAppoint { bordersMexico := true, inFourCountyDistrict := true } {}
  { license := none, qualifiedAsExpert := true, age := 18 }
#guard !s57002_mayAppoint { bordersMexico := true, inFourCountyDistrict := true } {}
  { license := none, qualifiedAsExpert := true, age := 17 }
#guard !s57002_mayAppoint { bordersMexico := true, inFourCountyDistrict := true } {}
  { license := none, qualifiedAsExpert := true, isParty := true }

/-- **A gap on the words.** In a small county's district court a qualified adult
with no license may be appointed, and a holder of only a basic license may
not. -/
theorem basic_license_worse_than_none :
    s57002_mayAppoint { population := 10000 } {} { license := none, qualifiedAsExpert := true }
      = true ∧
    s57002_mayAppoint { population := 10000 } {} { license := some .basic, qualifiedAsExpert := true }
      = false := by
  decide

/-! ## 3. Art. 38.30(a), third sentence, and (a-1): intermediary and telephone -/

/-- What is said about the interpreter at hand. -/
structure Adequacy where
  /-- "the only available interpreter" -/
  onlyAvailable : Bool := true
  /-- "considered to possess adequate interpreting skills for the particular
  situation" -/
  adequateSkills : Bool := true
  /-- "familiar with use of slang" -/
  familiarWithSlang : Bool := true
  deriving DecidableEq, Repr

/-- "the only available interpreter is not considered to possess adequate
interpreting skills ... or the interpreter is not familiar with use of slang".
**A choice:** "the interpreter" is the only available one, so both limbs need
that (`CaseLaw.slangNeedsOnlyAvailable`); (a-1) says so for its own case. -/
def onlyInterpreterFallsShort (a : Adequacy) : Bool :=
  a.onlyAvailable && (!a.adequateSkills || !a.familiarWithSlang)

/-- art. 38.30(a): "the person charged or witness may be permitted by the court
to nominate another person to act as intermediary between the person charged or
witness and the appointed interpreter". `true`: the court may permit it (it need
not). -/
def s3830a_mayPermitIntermediary (a : Adequacy) : Bool := onlyInterpreterFallsShort a

#guard !s3830a_mayPermitIntermediary {}
#guard s3830a_mayPermitIntermediary { adequateSkills := false }
#guard s3830a_mayPermitIntermediary { familiarWithSlang := false }
#guard !s3830a_mayPermitIntermediary { onlyAvailable := false, familiarWithSlang := false }

/-- The proceeding, as (a-1) has sorted it over time. -/
inductive Forum where
  /-- "the trial of a Class C misdemeanor" (2005 text). -/
  | classCTrial
  /-- "a proceeding before a magistrate". -/
  | magistrate
  /-- Any other criminal proceeding before a judge. -/
  | otherBeforeJudge
  /-- Not before a judge or magistrate. -/
  | notBeforeJudgeOrMagistrate
  deriving DecidableEq, Repr

/-- What the telephone service employs. -/
structure TelephoneService where
  /-- (1): "licensed court interpreters as defined by Section 157.001,
  Government Code". -/
  licensedCourtInterpreters : Bool := true
  /-- (2): "federally certified court interpreters". -/
  federallyCertifiedInterpreters : Bool := false
  deriving DecidableEq, Repr

/-- art. 38.30(a-1): "'qualified telephone interpreter' means a telephone service
that employs: (1) ...; or (2) ...". -/
def s3830a1_qualifiedTelephoneInterpreter (s : TelephoneService) : Bool :=
  s.licensedCourtInterpreters || s.federallyCertifiedInterpreters

/-- "if an interpreter is not available to appear in person at the proceeding or
if the only available interpreter is not considered to possess adequate
interpreting skills for the particular situation or is unfamiliar with the use
of slang." -/
def s3830a1_occasion (availableInPerson : Bool) (a : Adequacy) : Bool :=
  !availableInPerson || onlyInterpreterFallsShort a

/-- The forums of (a-1) on the day of the proceeding. From 1 September 2015:
"any criminal proceeding before a judge or magistrate". From 1 September 2005
until then: "the trial of a Class C misdemeanor or a proceeding before a
magistrate". Earlier the article had no (a-1). **A choice:** neither act has a
transition clause, so the day of the proceeding decides
(`CaseLaw.telephoneByProceedingDay`). -/
def s3830a1_forum (proceeding : Day) (f : Forum) : Bool :=
  if proceeding < date 2005 9 1 then false
  else if proceeding < date 2015 9 1 then f == .classCTrial || f == .magistrate
  else f != .notBeforeJudgeOrMagistrate

/-- art. 38.30(a-1): "A qualified telephone interpreter may be sworn to interpret
for the person". `true`: permitted, not required. -/
def s3830a1_maySwear (proceeding : Day) (f : Forum) (s : TelephoneService)
    (availableInPerson : Bool) (a : Adequacy) : Bool :=
  s3830a1_forum proceeding f && s3830a1_qualifiedTelephoneInterpreter s &&
  s3830a1_occasion availableInPerson a

#guard s3830a1_maySwear (date 2026 9 1) .otherBeforeJudge {} false {}
#guard !s3830a1_maySwear (date 2026 9 1) .otherBeforeJudge {} true {}
#guard s3830a1_maySwear (date 2026 9 1) .magistrate {} true { familiarWithSlang := false }
#guard !s3830a1_maySwear (date 2026 9 1) .magistrate
  { licensedCourtInterpreters := false } false {}
#guard !s3830a1_maySwear (date 2015 8 31) .otherBeforeJudge {} false {}
#guard s3830a1_maySwear (date 2015 9 1) .otherBeforeJudge {} false {}
#guard s3830a1_maySwear (date 2005 9 1) .classCTrial {} false {}
#guard !s3830a1_maySwear (date 2005 8 31) .classCTrial {} false {}
-- The occasion without the forum: before 2015 a judge's other proceedings had no telephone.
#guard !s3830a1_maySwear (date 2014 1 1) .otherBeforeJudge {} true { familiarWithSlang := false }

/-- Where the only interpreter in person falls short, the court may permit an
intermediary, and (a-1)'s occasion for a telephone interpreter is met too. That
is the occasion only: whether one may be sworn also turns on the day, the forum
and the service (`s3830a1_maySwear`). -/
theorem shortfall_opens_both (a : Adequacy) (h : onlyInterpreterFallsShort a = true) (p : Bool) :
    s3830a_mayPermitIntermediary a = true ∧ s3830a1_occasion p a = true := by
  simp [s3830a_mayPermitIntermediary, s3830a1_occasion, h]

/-! ## 4. Art. 38.30(b)–(c): what an appointed interpreter is paid -/

/-- (b): "not less than $15 ... a day". -/
def minimumDailyFee : Cents := 15_00

/-- (b): "nor more than $100 a day". -/
def maximumDailyFee : Cents := 100_00

/-- art. 38.30(b)–(c): may this daily fee be paid? (b): "not less than $15 nor
more than $100 a day at the discretion of the judge presiding". (c): "A county
commissioners court may set a payment schedule and expend funds for the services
of interpreters in excess of the daily amount". `schedule` is the most the
county's schedule, if any, pays a day. **A choice:** a schedule only raises the
ceiling; it neither goes under $15 nor caps the judge below $100
(`CaseLaw.scheduleBelowTheRange`). -/
def s3830bc_dailyFeeAllowed (schedule : Option Cents) (fee : Cents) : Bool :=
  decide (minimumDailyFee ≤ fee) && decide (fee ≤ max maximumDailyFee (schedule.getD maximumDailyFee))

/-- art. 38.30(b): the total from the county's general fund: the daily fee for
each day, and "when travel of the interpreter is involved all the actual expenses
of travel, lodging, and meals ... at the same rate applicable to state
employees" (`travelAtStateRate`, a finding). **A choice:** travel is on top of
the $100, which is "for their services" (`CaseLaw.travelOutsideDailyCap`). -/
def s3830b_total (dailyFee : Cents) (days : Nat) (travelInvolved : Bool)
    (travelAtStateRate : Cents) : Cents :=
  dailyFee * days + if travelInvolved then travelAtStateRate else 0

#guard s3830bc_dailyFeeAllowed none 15_00 && s3830bc_dailyFeeAllowed none 100_00
#guard !s3830bc_dailyFeeAllowed none 14_99 && !s3830bc_dailyFeeAllowed none 100_01
#guard s3830bc_dailyFeeAllowed (some 350_00) 350_00 && !s3830bc_dailyFeeAllowed (some 350_00) 350_01
#guard s3830bc_dailyFeeAllowed (some 60_00) 100_00 && !s3830bc_dailyFeeAllowed (some 60_00) 10_00
#guard s3830b_total 100_00 3 true 250_00 == 550_00
#guard s3830b_total 100_00 3 false 250_00 == 300_00

/-- Without a county schedule the fee is from $15 to $100, both included. -/
theorem fee_range_without_schedule (fee : Cents) :
    s3830bc_dailyFeeAllowed none fee = true ↔ 15_00 ≤ fee ∧ fee ≤ 100_00 := by
  simp only [s3830bc_dailyFeeAllowed, minimumDailyFee, maximumDailyFee, Option.getD_none,
    Nat.max_self, Bool.and_eq_true]
  exact and_congr decide_eq_true_iff decide_eq_true_iff

/-- A county schedule never forbids a fee that (b) allows. -/
theorem schedule_only_raises (schedule : Option Cents) (fee : Cents)
    (h : s3830bc_dailyFeeAllowed none fee = true) : s3830bc_dailyFeeAllowed schedule fee = true := by
  simp only [s3830bc_dailyFeeAllowed, Option.getD_none, Nat.max_self, Bool.and_eq_true,
    decide_eq_true_eq] at h ⊢
  exact ⟨h.1, Nat.le_trans h.2 (Nat.le_max_left _ _)⟩

/-! ## 5. Art. 38.36(a): evidence in prosecutions for murder -/

inductive Charge where
  /-- Penal Code § 19.02. -/
  | murder
  /-- Penal Code § 19.03. -/
  | capitalMurder
  | otherOffense
  deriving DecidableEq, Repr

/-- "In all prosecutions for murder". **A choice:** capital murder, which is
"murder as defined under Section 19.02(b)(1)" with more (§ 19.03(a)), is a
prosecution for murder (`CaseLaw.capitalMurderIsMurder`). -/
def isMurderProsecution (c : Charge) : Bool := c == .murder || c == .capitalMurder

/-- What the offered testimony is about. -/
inductive Matter where
  /-- "facts and circumstances surrounding the killing" -/
  | surroundingKilling
  /-- "the previous relationship existing between the accused and the deceased" -/
  | previousRelationship
  /-- "the condition of the mind of the accused at the time of the offense" -/
  | mindAtOffense
  | somethingElse
  deriving DecidableEq, Repr

/-- art. 38.36(a): "the state or the defendant shall be permitted to offer
testimony as to all relevant facts and circumstances surrounding the killing and
the previous relationship ..., together with all relevant facts and
circumstances going to show the condition of the mind of the accused at the time
of the offense." The same for either side. `false` does not mean the testimony is
inadmissible, only that this article does not let it in: for other offenses,
relevant evidence of mental state may be admitted under the Rules of Evidence
(*Ruffin v. State*, Tex. Crim. App., CourtListener opinion 1589753). -/
def s3836a_permits (c : Charge) (m : Matter) (relevant : Bool) : Bool :=
  isMurderProsecution c && m != .somethingElse && relevant

/-- Objections under Rules of Evidence 404(b) and 403. -/
structure Objections where
  timely404b : Bool := false
  /-- Offered "for the sole purpose of showing the accused acted in conformity
  with his past bad character" (*Smith v. State*). -/
  onlyCharacterConformity : Bool := false
  timely403 : Bool := false
  /-- Rule 403: probative value substantially outweighed by unfair prejudice,
  confusion, and the like. -/
  substantiallyOutweighed : Bool := false
  deriving DecidableEq, Repr

/-- Admissibility as far as art. 38.36(a) and Rules 404(b) and 403 go:
"evidence admissible under Article 38.36(a) may be nevertheless excluded under
Rule 404(b) or Rule 403" (`CaseLaw.rulesOfEvidenceStillApply_ruling`). -/
def s3836a_admissible (c : Charge) (m : Matter) (relevant : Bool) (o : Objections) : Bool :=
  s3836a_permits c m relevant &&
  !(o.timely404b && o.onlyCharacterConformity) &&
  !(o.timely403 && o.substantiallyOutweighed)

#guard s3836a_permits .murder .previousRelationship true
#guard s3836a_permits .capitalMurder .mindAtOffense true
#guard !s3836a_permits .otherOffense .mindAtOffense true
#guard !s3836a_permits .murder .surroundingKilling false
#guard !s3836a_permits .murder .somethingElse true
#guard s3836a_admissible .murder .previousRelationship true {}
#guard !s3836a_admissible .murder .previousRelationship true
  { timely404b := true, onlyCharacterConformity := true }
-- With no objection, character-conformity evidence is not excluded by this test.
#guard s3836a_admissible .murder .previousRelationship true { onlyCharacterConformity := true }
#guard !s3836a_admissible .murder .previousRelationship true
  { timely403 := true, substantiallyOutweighed := true }

/-! ## 6. Art. 38.36(b): the defendant who claims justification -/

/-- The justification the defendant "raises as a defense". -/
inductive Justification where
  /-- Penal Code § 9.31, self-defense. -/
  | s9_31
  /-- § 9.32, deadly force in defense of person. -/
  | s9_32
  /-- § 9.33, defense of third person. -/
  | s9_33
  /-- Any other, such as necessity or defense of property. -/
  | other
  deriving DecidableEq, Repr

/-- "a justification provided by Section 9.31, 9.32, or 9.33, Penal Code" -/
def Justification.listed (j : Justification) : Bool := j != .other

/-- art. 38.36(b), opening words: "In a prosecution for murder, if a defendant
raises as a defense a justification provided by Section 9.31, 9.32, or 9.33". -/
def s3836b_applies (c : Charge) (raised : List Justification) : Bool :=
  isMurderProsecution c && raised.any Justification.listed

/-- The subdivisions of Family Code § 261.001(1), the kinds of "abuse". -/
inductive AbuseKind where
  | a | b | c | d | e | f | g | h | i | j | k | l | m
  deriving DecidableEq, Repr

/-- § 71.004(2): "abuse, as that term is defined by Sections 261.001(1)(C), (E),
(G), (H), (I), (J), (K), and (M)". -/
def s71004_2_listedAbuse : AbuseKind → Bool
  | .c | .e | .g | .h | .i | .j | .k | .m => true
  | _ => false

#guard [AbuseKind.a, .b, .d, .f, .l].all (!s71004_2_listedAbuse ·)

/-- An act offered as family violence, with what §§ 71.004 and 71.0021 ask. The
definitions below are today's text only, with no earlier version (see the module
comment): an act or proceeding before September 1, 2001, for one, is still tested
for dating violence here. -/
structure Act where
  /-- "committed by the deceased" -/
  byDeceased : Bool := true
  /-- "the defendant had been the victim" -/
  defendantWasVictim : Bool := true
  /-- Actor and victim are "family" (§ 71.003). -/
  family : Bool := false
  /-- Of the same "household" (§ 71.005). -/
  household : Bool := false
  /-- The actor "has or has had a dating relationship" with the victim
  (§ 71.0021(a)(1)(A), (b)). -/
  dating : Bool := false
  /-- § 71.0021(a)(1)(B): done "because of the victim's ... marriage to or dating
  relationship with an individual with whom the actor is or has been in a dating
  relationship or marriage". -/
  becauseOfVictimsPartner : Bool := false
  /-- "intended to result in physical harm, bodily injury, assault, or sexual
  assault" -/
  intendedToHarm : Bool := false
  /-- "a threat that reasonably places" the victim "in fear of imminent" such
  harm. -/
  threatCausingFear : Bool := false
  /-- "defensive measures to protect oneself" -/
  defensive : Bool := false
  /-- The victim was then "a child of the family or household". -/
  victimWasChildOfHome : Bool := false
  /-- The kind of abuse, if the act was one. -/
  abuse : Option AbuseKind := none
  deriving DecidableEq, Repr

/-- § 71.004(1): an act by a member of a family or household against another
that is intended to harm or is such a threat, "but does not include defensive
measures to protect oneself". -/
def s71004_1 (x : Act) : Bool :=
  (x.family || x.household) && (x.intendedToHarm || x.threatCausingFear) && !x.defensive

/-- § 71.004(2): listed abuse "by a member of a family or household toward a
child of the family or household". -/
def s71004_2 (x : Act) : Bool :=
  x.abuse.any s71004_2_listedAbuse && (x.family || x.household) && x.victimWasChildOfHome

/-- § 71.004(3): "dating violence, as that term is defined by Section 71.0021". -/
def s71004_3 (x : Act) : Bool :=
  !x.defensive && (x.dating || x.becauseOfVictimsPartner) &&
  (x.intendedToHarm || x.threatCausingFear)

/-- "family violence is defined by Section 71.004, Family Code" -/
def isFamilyViolence (x : Act) : Bool := s71004_1 x || s71004_2 x || s71004_3 x

/-- art. 38.36(b)(1): "relevant evidence that the defendant had been the victim
of acts of family violence committed by the deceased". `forBelief`: offered "in
order to establish the defendant's reasonable belief that use of force or deadly
force was immediately necessary". -/
def s3836b1_permits (c : Charge) (raised : List Justification) (forBelief relevant : Bool)
    (x : Act) : Bool :=
  s3836b_applies c raised && forBelief && relevant &&
  x.byDeceased && x.defendantWasVictim && isFamilyViolence x

/-- art. 38.36(b)(2): "relevant expert testimony regarding the condition of the
mind of the defendant at the time of the offense". **A choice:** it needs no
family violence by the deceased; (2) names none, and says only "including" facts
relating to family violence (`CaseLaw.expertNeedsFamilyViolence`). -/
def s3836b2_permits (c : Charge) (raised : List Justification) (forBelief relevant : Bool) : Bool :=
  s3836b_applies c raised && forBelief && relevant

/-- art. 38.36(b)(2), last words: "including those relevant facts and
circumstances relating to family violence that are the basis of the expert's
opinion". -/
def s3836b2_permitsBasis (c : Charge) (raised : List Justification) (forBelief relevant : Bool)
    (relevantFact relatesToFamilyViolence basisOfOpinion : Bool) : Bool :=
  s3836b2_permits c raised forBelief relevant &&
  relevantFact && relatesToFamilyViolence && basisOfOpinion

#guard s3836b1_permits .murder [.s9_32] true true { household := true, intendedToHarm := true }
#guard s3836b1_permits .murder [.s9_33] true true { dating := true, threatCausingFear := true }
-- Necessity alone is not one of the three justifications.
#guard !s3836b1_permits .murder [.other] true true { household := true, intendedToHarm := true }
#guard !s3836b1_permits .otherOffense [.s9_31] true true { household := true, intendedToHarm := true }
-- Violence toward someone else, or by someone else, is not (b)(1).
#guard !s3836b1_permits .murder [.s9_31] true true
  { household := true, intendedToHarm := true, defendantWasVictim := false }
#guard !s3836b1_permits .murder [.s9_31] true true
  { household := true, intendedToHarm := true, byDeceased := false }
-- A defensive measure by the deceased is not family violence.
#guard !isFamilyViolence { family := true, intendedToHarm := true, defensive := true }
-- Neighbors with no family, household or dating tie.
#guard !isFamilyViolence { intendedToHarm := true }
#guard isFamilyViolence { family := true, victimWasChildOfHome := true, abuse := some .c }
#guard !isFamilyViolence { family := true, victimWasChildOfHome := true, abuse := some .d }
#guard !isFamilyViolence { family := true, abuse := some .c }
#guard s3836b2_permits .murder [.s9_31] true true
#guard !s3836b2_permits .murder [.s9_31] false true
#guard s3836b2_permitsBasis .murder [.s9_31] true true true true true
#guard !s3836b2_permitsBasis .murder [.s9_31] true true true true false

/-- What (b)(1) lets the defendant offer, (a) already lets either side offer as
part of the previous relationship. -/
theorem b1_within_a (c : Charge) (raised : List Justification) (forBelief relevant : Bool)
    (x : Act) (h : s3836b1_permits c raised forBelief relevant x = true) :
    s3836a_permits c .previousRelationship relevant = true := by
  simp only [s3836b1_permits, s3836b_applies, Bool.and_eq_true] at h
  obtain ⟨⟨⟨⟨⟨⟨hm, _⟩, _⟩, hr⟩, _⟩, _⟩, _⟩ := h
  simp [s3836a_permits, hm, hr]

/-- Without one of the three justifications (b) gives nothing; (a) still applies. -/
theorem no_listed_justification (c : Charge) (forBelief relevant : Bool) (x : Act) :
    s3836b1_permits c [.other] forBelief relevant x = false ∧
    s3836b2_permits c [.other] forBelief relevant = false := by
  simp [s3836b1_permits, s3836b2_permits, s3836b_applies, Justification.listed]

/-! ## 7. Art. 38.141: the covert witness in a drug prosecution -/

/-- The witness, as art. 38.141(a) and (c) sort him. -/
structure Agent where
  /-- He testifies: (a) speaks of conviction "on the testimony of a person". -/
  testifies : Bool := true
  /-- (c): "a person listed in Article 2A.001". -/
  listed2A001 : Bool := false
  /-- He holds a peace officer license. -/
  licensed : Bool := false
  /-- (c): "a person listed in Article 2A.002". -/
  listed2A002 : Bool := false
  /-- "acting covertly" -/
  actsCovertly : Bool := true
  /-- "on behalf of a law enforcement agency" -/
  onBehalfOfAgency : Bool := true
  /-- "under the color of law enforcement" -/
  underColor : Bool := false
  deriving DecidableEq, Repr

/-- "a licensed peace officer", with (c)'s "peace officer". **A choice:** one
listed in art. 2A.001 but unlicensed is not "a licensed peace officer"
(`CaseLaw.unlicensedListedOfficer`). -/
def s38141_licensedPeaceOfficer (w : Agent) : Bool := w.listed2A001 && w.licensed

/-- (c): "'special investigator' means a person listed in Article 2A.002". -/
def s38141c_specialInvestigator (w : Agent) : Bool := w.listed2A002

/-- art. 38.141(a): "a person who is not a licensed peace officer or a special
investigator but who is acting covertly on behalf of a law enforcement agency or
under the color of law enforcement". **A choice:** "covertly" governs both limbs
(`CaseLaw.covertlyGovernsColorOfLaw`). -/
def s38141a_covered (w : Agent) : Bool :=
  !s38141_licensedPeaceOfficer w && !s38141c_specialInvestigator w &&
  w.actsCovertly && (w.onBehalfOfAgency || w.underColor)

/-- Does the article ask for corroboration? `chapter481`: the offense is one
"under Chapter 481, Health and Safety Code". -/
def s38141a_corroborationRequired (chapter481 : Bool) (w : Agent) : Bool :=
  chapter481 && w.testifies && s38141a_covered w

/-- A piece of evidence: what it shows, and whose testimony it is. -/
structure Proof where
  /-- What the evidence shows. The words "not an accomplice" in `Item.eyewitness`
  belong to art. 38.14; here an accomplice's testimony is entered by what it
  shows. `Item.anotherAccomplice`, art. 38.14's entry for another accomplice's
  testimony, says nothing of what it shows and so has no weight here either. -/
  item : Item
  /-- It is a covert agent's testimony. -/
  fromCovertAgent : Bool := false
  /-- It is the testimony of an accomplice. -/
  fromAccomplice : Bool := false
  deriving DecidableEq, Repr

/-- "other evidence": the covert agent's testimony is taken out before the rest
is examined (*Malone*, `CaseLaw.corroborationStandard_ruling`). **A choice:** so
is every other covert agent's (`CaseLaw.covertAgentsCorroborateEachOther`). **A
second choice:** an accomplice's testimony stays in, being "other evidence",
although under art. 38.14 one accomplice does not corroborate another
(`CaseLaw.accompliceCorroboratesCovertAgent`). -/
def s38141a_otherEvidence (ps : List Proof) : List Item :=
  (ps.filter (!·.fromCovertAgent)).map (·.item)

/-- art. 38.141(a)–(b): "corroborated by other evidence tending to connect the
defendant with the offense committed"; not sufficient "if the corroboration only
shows the commission of the offense". The test is art. 38.14's
(`tendsToConnect`). -/
def s38141_corroborated (ps : List Proof) : Bool := tendsToConnect (s38141a_otherEvidence ps)

/-- art. 38.141(a): "A defendant may not be convicted ... unless the testimony is
corroborated". `true`: this article does not stand in the way of a conviction. -/
def s38141_maySustain (chapter481 : Bool) (w : Agent) (ps : List Proof) : Bool :=
  !s38141a_corroborationRequired chapter481 w || s38141_corroborated ps

#guard s38141a_corroborationRequired true {}
#guard !s38141a_corroborationRequired false {}
#guard !s38141a_corroborationRequired true { listed2A001 := true, licensed := true }
#guard !s38141a_corroborationRequired true { listed2A002 := true }
#guard s38141a_corroborationRequired true { listed2A001 := true }
#guard !s38141a_corroborationRequired true { actsCovertly := false }
#guard s38141a_corroborationRequired true { onBehalfOfAgency := false, underColor := true }
#guard !s38141a_corroborationRequired true { onBehalfOfAgency := false }
#guard !s38141_maySustain true {} [{ item := .eyewitness, fromCovertAgent := true }]
#guard !s38141_maySustain true {} [{ item := .offenseOccurred }]
#guard !s38141_maySustain true {} [{ item := .presentNearScene }]
-- *Malone*: at the house, and his own words on the tape.
#guard s38141_maySustain true {} [{ item := .presentNearScene }, { item := .ownAdmission }]
#guard s38141_maySustain true {} [{ item := .eyewitness }]
-- An accomplice who saw the defendant make the sale, and one who only says a sale occurred.
#guard s38141_maySustain true {} [{ item := .eyewitness, fromAccomplice := true }]
#guard !s38141_maySustain true {} [{ item := .offenseOccurred, fromAccomplice := true }]
#guard s38141_maySustain false {} []

/-- A licensed officer's or a special investigator's testimony needs no
corroboration under this article. -/
theorem officer_needs_none (c : Bool) (w : Agent) (ps : List Proof)
    (h : s38141_licensedPeaceOfficer w = true ∨ s38141c_specialInvestigator w = true) :
    s38141_maySustain c w ps = true := by
  rcases h with h | h <;>
    simp [s38141_maySustain, s38141a_corroborationRequired, s38141a_covered, h]

/-- The article reaches only chapter 481 offenses. -/
theorem only_chapter_481 (w : Agent) (ps : List Proof) : s38141_maySustain false w ps = true := by
  simp [s38141_maySustain, s38141a_corroborationRequired]

/-- A covert agent's testimony never corroborates. -/
theorem covert_testimony_never_counts (i : Item) (ps : List Proof) :
    s38141_corroborated ({ item := i, fromCovertAgent := true } :: ps) = s38141_corroborated ps := by
  simp [s38141_corroborated, s38141a_otherEvidence]

/-- That a piece of evidence is an accomplice's testimony changes nothing here
(the choice in `s38141a_otherEvidence`). -/
theorem accomplice_testimony_counts_as_any_other (i : Item) (ps : List Proof) :
    s38141_corroborated ({ item := i, fromAccomplice := true } :: ps) =
      s38141_corroborated ({ item := i } :: ps) := rfl

/-- (b): proof that only shows the offense was committed is never enough. -/
theorem offense_alone_never_corroborates (ps : List Proof)
    (h : ∀ p ∈ ps, p.item = .offenseOccurred) : s38141_corroborated ps = false := by
  refine StatementsAndSuppression.accomplices_and_corpus_never_corroborate _ ?_
  intro i hi
  simp only [s38141a_otherEvidence, List.mem_map, List.mem_filter] at hi
  obtain ⟨p, ⟨hp, _⟩, rfl⟩ := hi
  exact .inr (h p hp)

/-! ## 8. Questions the text leaves open -/

namespace CaseLaw

/-- `doesNotUnderstandAndSpeak`. -/
def understandAndSpeak : OpenQuestion where
  sections := [(.CR, "38.30")]
  question := "Does a person who understands English but cannot speak it (or the reverse) \"not \
    understand and speak the English language\"?"
  assumed := "Yes: lacking either one is enough."

def understandAndSpeak_statute : StatuteAnswer understandAndSpeak where
  citation := "Tex. Code Crim. Proc. art. 38.30(a)"
  code := .CR
  sect := "38.30"
  words := "does not understand and speak the English language, an interpreter must be appointed"
  holding := "Yes. A person who lacks either ability does not 'understand and speak' English, so the \
    condition for appointing an interpreter is met."
  changed := false

/-- `s57002_mayAppoint`. -/
def basicLicenseeAsUnlicensed : OpenQuestion where
  sections := [(.CR, "38.30"), (.GV, "57.002"), (.GV, "157.101")]
  question := "Where an unlicensed interpreter could be appointed under Gov't Code \
    § 57.002(c), (d) or (d-1), may a licensee whose basic designation does not reach the court be \
    appointed on the same terms?"
  assumed := "No: he is a licensed court interpreter, and those subsections speak of one who is not."

theorem basicLicenseeAsUnlicensed_settled : Settled basicLicenseeAsUnlicensed := sorry

/-- `onlyInterpreterFallsShort`. -/
def slangNeedsOnlyAvailable : OpenQuestion where
  sections := [(.CR, "38.30")]
  question := "May an intermediary be nominated because the interpreter does not know the slang \
    when another interpreter is available?"
  assumed := "No: \"the interpreter\" is \"the only available interpreter\"."

theorem slangNeedsOnlyAvailable_settled : Settled slangNeedsOnlyAvailable := sorry

/-- `s3830a1_forum`. -/
def telephoneByProceedingDay : OpenQuestion where
  sections := [(.CR, "38.30")]
  question := "Does the text of art. 38.30(a-1) in force on the day of the proceeding govern, \
    whatever the day of the offense?"
  assumed := "Yes: the acts of 2005 and 2015 have no transition clause for the subsection."

theorem telephoneByProceedingDay_settled : Settled telephoneByProceedingDay := sorry

/-- `s3830b_total`. -/
def travelOutsideDailyCap : OpenQuestion where
  sections := [(.CR, "38.30")]
  question := "Are travel, lodging and meals paid on top of the $100 a day of art. 38.30(b)?"
  assumed := "Yes: the $100 is \"for their services\"."

theorem travelOutsideDailyCap_settled : Settled travelOutsideDailyCap := sorry

/-- `s3830bc_dailyFeeAllowed`. -/
def scheduleBelowTheRange : OpenQuestion where
  sections := [(.CR, "38.30")]
  question := "May a county schedule under art. 38.30(c) pay less than $15 a day, or hold the \
    judge below $100?"
  assumed := "No: (c) speaks of spending \"in excess of\" the daily amount."

theorem scheduleBelowTheRange_settled : Settled scheduleBelowTheRange := sorry

/-- `isMurderProsecution`. -/
def capitalMurderIsMurder : OpenQuestion where
  sections := [(.CR, "38.36"), (.PE, "19.03")]
  question := "Is a prosecution for capital murder a \"prosecution for murder\" under art. 38.36?"
  assumed := "Yes."

def capitalMurderIsMurder_statute : StatuteAnswer capitalMurderIsMurder where
  citation := "Tex. Penal Code § 19.03(a); Tex. Code Crim. Proc. art. 38.36"
  code := .PE
  sect := "19.03"
  words := "A person commits an offense if the person commits murder as defined under Section \
    19.02(b)(1) and:"
  holding := "Yes. Capital murder is by definition murder under § 19.02(b)(1) with an added \
    circumstance, so a prosecution for it is a prosecution for murder within art. 38.36's 'all \
    prosecutions for murder'."
  changed := false

/-- `s3836a_admissible`. -/
def rulesOfEvidenceStillApply : OpenQuestion where
  sections := [(.CR, "38.36")]
  question := "May evidence that art. 38.36(a) says a party \"shall be permitted to offer\" still \
    be excluded under Rules of Evidence 404(b) and 403?"
  assumed := "Yes."

def rulesOfEvidenceStillApply_ruling : Ruling rulesOfEvidenceStillApply where
  citation := "Smith v. State, 5 S.W.3d 673, 679 (Tex. Crim. App. 1999)"
  opinion := 2192762
  court := .highest
  words := "Because Article 38.36(a) and Rules 404(b) and 403 can be congruously applied as \
    mandated by Rule 101(c), and because grafting an exception into Article 38.36(a) contravenes \
    its plain language, this Court holds evidence admissible under Article 38.36(a) may be \
    nevertheless excluded under Rule 404(b) or Rule 403."
  holding := "Art. 38.36(a) does not displace the Rules of Evidence. On a timely 404(b) or 403 \
    objection the court must find a purpose other than character conformity that is relevant to a \
    material issue, and then weigh the evidence under Rule 403."
  changed := false
  currency := "Art. 38.36(a) reads as it did when added by Acts 1993, ch. 900 (effective \
    September 1, 1994); the 2003 amendment touched only (b). Smith applied the Rules of Criminal \
    Evidence, merged in 1998 into the Texas Rules of Evidence, which keep Rules 404(b) and 403; \
    later amendments to those rules were not compared word for word."

/-- `s3836b2_permits`. -/
def expertNeedsFamilyViolence : OpenQuestion where
  sections := [(.CR, "38.36")]
  question := "Does art. 38.36(b)(2) let in expert testimony on the defendant's state of mind only \
    where the deceased committed family violence against him?"
  assumed := "No: (2) is not so limited."

theorem expertNeedsFamilyViolence_settled : Settled expertNeedsFamilyViolence := sorry

/-- `s38141_corroborated`. -/
def corroborationStandard : OpenQuestion where
  sections := [(.CR, "38.141"), (.CR, "38.14")]
  question := "Is evidence \"tending to connect\" under art. 38.141(a) judged as it is for an \
    accomplice under art. 38.14, with the covert agent's testimony set aside?"
  assumed := "Yes."

def corroborationStandard_ruling : Ruling corroborationStandard where
  citation := "Malone v. State, 253 S.W.3d 253 (Tex. Crim. App. 2008)"
  opinion := 2940618
  court := .highest
  words := "we hold that the standard for evaluating sufficiency of the evidence for \
    corroboration under the accomplice-witness rule applies when evaluating sufficiency of the \
    evidence for corroboration under the covert-agent rule. Accordingly, when weighing the \
    sufficiency of corroborating evidence under Article 38.141(a), a reviewing court must exclude \
    the testimony of the covert agent from consideration and examine the remaining evidence"
  holding := "The accomplice-witness standard applies: set the covert agent's testimony aside and \
    ask whether the rest tends to connect the defendant with the offense. It need not prove guilt; \
    presence alone is not enough."
  changed := false
  currency := "Art. 38.141(a) and (b) read as Malone quotes them. The one later amendment, \
    H.B. 4504 (2023, effective January 1, 2025), changed only the article numbers in (c). \
    Art. 38.14 is as enacted in 1965."

/-- `s38141a_otherEvidence`. -/
def covertAgentsCorroborateEachOther : OpenQuestion where
  sections := [(.CR, "38.141")]
  question := "May one covert agent's testimony corroborate another's?"
  assumed := "No: accomplices do not corroborate one another, and the standard is the same."

theorem covertAgentsCorroborateEachOther_settled :
    Settled covertAgentsCorroborateEachOther := sorry

/-- `s38141a_otherEvidence`. -/
def accompliceCorroboratesCovertAgent : OpenQuestion where
  sections := [(.CR, "38.141"), (.CR, "38.14")]
  question := "May an accomplice's testimony be the \"other evidence\" that corroborates a covert \
    agent's under art. 38.141(a)?"
  assumed := "Yes: it is evidence other than the covert agent's, and Malone sets aside only the \
    covert agent's testimony."

theorem accompliceCorroboratesCovertAgent_settled :
    Settled accompliceCorroboratesCovertAgent := sorry

/-- `s38141_licensedPeaceOfficer`. -/
def unlicensedListedOfficer : OpenQuestion where
  sections := [(.CR, "38.141"), (.CR, "2A.001")]
  question := "Is a person listed in art. 2A.001 who holds no peace officer license \"a licensed \
    peace officer\" whose covert testimony needs no corroboration?"
  assumed := "No: (a) says \"licensed\", though (c) defines \"peace officer\" by the list alone."

theorem unlicensedListedOfficer_settled : Settled unlicensedListedOfficer := sorry

/-- `s38141a_covered`. -/
def covertlyGovernsColorOfLaw : OpenQuestion where
  sections := [(.CR, "38.141")]
  question := "Is a person acting openly \"under the color of law enforcement\", but not covertly, \
    within art. 38.141(a)?"
  assumed := "No: \"acting covertly\" governs both phrases."

theorem covertlyGovernsColorOfLaw_settled : Settled covertlyGovernsColorOfLaw := sorry

end CaseLaw

end TxLaw.Rules.CR.SpecialEvidenceRules
