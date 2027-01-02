import TxLaw.Rules.Core

/-!
# Government Code §§ 22.220, 22.221, ch. 73: the courts of appeals

Which court of appeals has a civil appeal, which writs it may issue, and how a
case moves from one court of appeals to another. Written from the official text
as downloaded (current through the 89th Legislature, 2nd Called Session,
2025), with the transition sections of the enrolled bills in
`data/raw/session-laws/`.

**Modelled.**

* § 22.220(a)–(e): civil appellate jurisdiction and its amount floor, action
  taken for a court that cannot act, fact finding on affidavit, the Fifteenth
  Court's exclusive matters and the bar on noticing other appeals to it;
* § 22.221(a)–(d): mandamus, other writs, habeas corpus and bail, and the limit
  on the Fifteenth Court's writs, with § 22.002(c)'s bar on compelling a state
  executive officer;
* §§ 73.001–73.003: transfer, the transferee's jurisdiction, and where oral
  argument is heard (with § 22.302's teleconferencing);
* § 22.202(i): the First and Fourteenth Courts' clerks evening their dockets,
  and the transferee's jurisdiction;
* CP § 51.012, as the companion of § 22.220(a).

## Which day a rule reads

| change | applies by |
| --- | --- |
| § 22.220(a), CP § 51.012: $250 for $100 (S.B. 408, § 14) | day the action was filed, from Sept. 1, 2009 |
| § 22.221(b): statutory county and probate judges (S.B. 1233, § 2(a)) | day the mandamus proceeding was filed, from Sept. 1, 2017 |
| § 22.221(b)(3), now (c)(2): associate judges (S.B. 1233, § 2(b); H.B. 1480, § 2) | day the Family Code suit was filed, from Sept. 1, 2017 |
| §§ 22.220(d), 22.221(c-1): the Fifteenth Court (S.B. 1045, § 1.15) | appeals perfected from Sept. 1, 2024; pending appeals filed from Sept. 1, 2023 moved that day |
| § 22.220(e) (H.B. 16, § 9.14(b)) | day the notice of appeal was filed, from Dec. 4, 2025 |
| § 22.302(a): the court itself joins from a state facility (S.B. 293, §§ 1, 37) | day of the argument, from Sept. 1, 2025 |

## Not modelled

* Interlocutory appeals (CP § 51.014 is in `CP.AppellateJurisdiction`), and
  statutes that make a lower court's judgment final or that grant an appeal
  whatever the amount (GV § 26.042(c) among them). `hasAppellateJurisdiction`
  answers only under § 22.220.
* Criminal appeals and the criminal side of the writ power.
* The county lists of § 22.201(b)–(o): whether a case is "within its district"
  is a finding. The Fifteenth's district is every county (§ 22.201(p)).
* The standards for mandamus ("agreeable to the principles of law" is a
  finding) and writ power that other law grants, such as Election Code § 273.061
  (election and convention duties, whoever owes them) and Gov't Code
  § 25A.007(a) (appeals and original proceedings from the business court, which
  are the Fifteenth's).
* Statutes that take a writ away notwithstanding § 22.221, such as Gov't Code
  § 3002.109 (from Dec. 4, 2025): the writ functions do not apply them.
* The supreme court's rules: for urgent action (§ 22.220(b)) and for transfers
  to and from the Fifteenth (§ 73.001(c); Tex. R. App. P. 27a). Which
  precedent a transferee court follows is a rule of procedure, not these
  sections.
* What an "institution of higher education" is (Education Code § 61.003, which
  counts public junior colleges) is a finding.

This is a reading aid, not legal advice.

**The Fifteenth Court's general jurisdiction.** *Kelley v. Homminga*, 706 S.W.3d
829 (Tex. 2025) (per curiam), holds that the court has jurisdiction over civil
cases from every county, but may hear only appeals and writs within its
exclusive jurisdiction and appeals the supreme court transfers in to equalize
dockets; any other appeal noticed to it is "inappropriately filed" and must be
transferred, and § 22.220(d) says which cases are "properly filed". So
`hasAppellateJurisdiction` answers the first question and `fifteenthMayHear`
the second (`CaseLaw.fifteenthGeneralJurisdiction_ruling`).
-/

namespace TxLaw.Rules.GV.AppellateWritsAndTransfers

/-! ## 1. Types -/

/-- A court of appeals, by the number of its district, 1 to 15. § 22.201(a):
"The state is organized into 15 courts of appeals districts". -/
abbrev AppealsCourt := Nat

/-- "the Court of Appeals for the Fifteenth Court of Appeals District" -/
def fifteenth : AppealsCourt := 15

/-- § 22.201(p): "The Fifteenth Court of Appeals District is composed of all
counties in this state." So every county is within it; for another court it is
the finding `found`. -/
def withinDistrict (c : AppealsCourt) (found : Bool) : Bool := c == fifteenth || found

#guard withinDistrict 15 false && !withinDistrict 3 false && withinDistrict 3 true

/-- Who a matter is brought "by or against". § 22.220(d)(1). -/
inductive Party where
  /-- "the state" -/
  | state
  /-- "a board, commission, department, office, or other agency in the
  executive branch of the state government" -/
  | executiveAgency
  /-- "a university system or institution of higher education as defined by
  Section 61.003, Education Code" -/
  | universityOrInstitution
  /-- "an officer or employee of the state or [such] a board ... or other
  agency", with whether the matter arises "out of that officer's or employee's
  official conduct". -/
  | officerOrEmployee (officialConduct : Bool)
  /-- Anyone else: a person, a business, a city or county. -/
  | other
  deriving DecidableEq, Repr

/-- § 22.220(d)(1): is this party one the paragraph names? -/
def Party.stateSide : Party → Bool
  | .state | .executiveAgency | .universityOrInstitution => true
  | .officerOrEmployee official => official
  | .other => false

#guard Party.stateSide .executiveAgency && Party.stateSide (.officerOrEmployee true)
#guard !Party.stateSide (.officerOrEmployee false) && !Party.stateSide .other

/-- The proceedings § 22.220(d)(1)(A)–(O) takes out of paragraph (1). -/
inductive Excluded where
  /-- (A) "brought under the Family Code and any related motion or proceeding" -/
  | familyCode
  /-- (B) "under Chapter 7B or Article 17.292, Code of Criminal Procedure" -/
  | ccp7BOr17292
  /-- (C) "brought against a district attorney, a criminal district attorney,
  or a county attorney with criminal jurisdiction" -/
  | againstProsecutor
  /-- (D) "relating to a mental health commitment" -/
  | mentalHealthCommitment
  /-- (E) "relating to civil asset forfeiture" -/
  | civilAssetForfeiture
  /-- (F) "a condemnation proceeding for the acquisition of land or a
  proceeding related to eminent domain" -/
  | condemnationOrEminentDomain
  /-- (G) "under Chapter 101, Civil Practice and Remedies Code" -/
  | cprcChapter101
  /-- (H) "a claim of personal injury or wrongful death" -/
  | personalInjuryOrDeath
  /-- (I) "under Chapter 125, Civil Practice and Remedies Code, to enjoin a
  common nuisance" -/
  | commonNuisance
  /-- (J) "under Chapter 55A, Code of Criminal Procedure" -/
  | ccpChapter55A
  /-- (K) "under Chapter 22A, Government Code" -/
  | govChapter22A
  /-- (L) "under Subchapter E-1, Chapter 411, Government Code" -/
  | govChapter411E1
  /-- (M) "under Chapter 21, Labor Code" -/
  | laborChapter21
  /-- (N) "a removal action under Chapter 87, Local Government Code" -/
  | removalChapter87
  /-- (O) "under Chapter 841, Health and Safety Code" -/
  | hscChapter841
  deriving DecidableEq, Repr

/-- One matter in a case, as § 22.220(d) asks about it. -/
structure Matter where
  /-- "arising out of or related to a civil case" -/
  civilCaseRelated : Bool := true
  /-- Those "by or against" whom it is brought. -/
  parties : List Party := []
  /-- Which of (d)(1)(A)–(O) it is; none for the ordinary case. -/
  kinds : List Excluded := []
  /-- "a party to the proceeding files a petition, motion, or other pleading
  challenging the constitutionality or validity of a state statute or rule" -/
  constitutionalChallenge : Bool := false
  /-- "and the attorney general is a party to the case" -/
  attorneyGeneralParty : Bool := false
  /-- (d)(3): "any other matter as provided by law" -/
  otherLaw : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. § 22.220(d): the Fifteenth Court's exclusive matters -/

/-- (d)(1): a matter "brought by or against" the state side, "other than" the
proceedings of (A)–(O). -/
def d1 (m : Matter) : Bool := m.parties.any Party.stateSide && m.kinds.isEmpty

/-- (d)(2): a pleading challenges a state statute or rule "and the attorney
general is a party to the case". The "other than" list of (1) is not part of
this paragraph. -/
def d2 (m : Matter) : Bool := m.constitutionalChallenge && m.attorneyGeneralParty

/-- (d)(3): "any other matter as provided by law". -/
def d3 (m : Matter) : Bool := m.otherLaw

/-- (d): "matters arising out of or related to a civil case" in (1), (2) or (3). -/
def exclusiveMatter (m : Matter) : Bool := m.civilCaseRelated && (d1 m || d2 m || d3 m)

/-- A suit against a state agency. -/
def agencySuit : Matter := { parties := [.other, .executiveAgency] }
/-- The same suit, for personal injury under the Tort Claims Act. -/
def agencyInjurySuit : Matter :=
  { agencySuit with kinds := [.cprcChapter101, .personalInjuryOrDeath] }

#guard exclusiveMatter agencySuit && !exclusiveMatter agencyInjurySuit
#guard !exclusiveMatter {} && !exclusiveMatter { parties := [.officerOrEmployee false] }
#guard exclusiveMatter { constitutionalChallenge := true, attorneyGeneralParty := true }
#guard !exclusiveMatter { constitutionalChallenge := true }
#guard exclusiveMatter { otherLaw := true } && !exclusiveMatter { otherLaw := true, civilCaseRelated := false }

/-- **A choice:** an appeal is within (d) when any of its matters is, and then
the whole appeal is. (e) lets a notice request the Fifteenth when it "includes
a matter ... within the court's exclusive intermediate appellate
jurisdiction"; (d) does not say what happens to the rest of the appeal
(`CaseLaw.mixedAppeal`). -/
def exclusiveAppeal (matters : List Matter) : Bool := matters.any exclusiveMatter

#guard exclusiveAppeal [agencyInjurySuit, agencySuit] && !exclusiveAppeal [agencyInjurySuit]

/-- The Fifteenth Court "is created September 1, 2024" (S.B. 1045, § 1.14(a)),
and the Act's changes "apply to appeals perfected on or after" that day
(§ 1.15(a)). -/
def fifteenthCreated : Day := date 2024 9 1

/-- S.B. 1045, § 1.15(b): on September 1, 2024, "cases pending in other courts
of appeal that were filed on or after September 1, 2023, and of which the
[Fifteenth] has exclusive intermediate appellate jurisdiction are transferred"
to it. -/
def transferredAtCreation (filed : Day) (pendingThatDay : Bool) (matters : List Matter) : Bool :=
  pendingThatDay && decide (date 2023 9 1 ≤ filed) && exclusiveAppeal matters

#guard transferredAtCreation (date 2023 9 1) true [agencySuit]
#guard !transferredAtCreation (date 2023 8 31) true [agencySuit]
#guard !transferredAtCreation (date 2024 1 5) false [agencySuit]

/-! ## 3. § 22.220(a): civil appellate jurisdiction -/

/-- What was "originally sued for", which is what the amount in controversy
measures (*Tune v. DPS*, 2000; `CaseLaw.nonMoneyValue_ruling`). -/
inductive SuedFor where
  /-- A sum of money, exclusive of interest and costs. -/
  | money (amount : Cents)
  /-- A thing or a privilege, such as a license, at a value asserted in good
  faith. -/
  | thing (value : Cents)
  deriving DecidableEq, Repr

/-- "the sum of money or the value of the thing originally sued for" -/
def SuedFor.inControversy : SuedFor → Cents
  | .money c => c
  | .thing v => v

/-- One civil appeal. -/
structure Appeal where
  /-- "civil cases" -/
  civil : Bool := true
  /-- "of which the district courts or county courts have jurisdiction" -/
  trialCourtHasJurisdiction : Bool := true
  /-- "within its district", for a regional court. -/
  inDistrict : Bool := true
  suedFor : SuedFor
  /-- "the judgment rendered", exclusive of interest and costs. -/
  judgment : Cents := 0
  /-- The day the action was filed in the trial court. -/
  actionFiled : Day
  /-- The day the appeal was perfected. -/
  perfected : Day
  matters : List Matter := []
  deriving DecidableEq, Repr

/-- The floor: $100, and $250 for actions filed from September 1, 2009
(S.B. 408, §§ 3, 14). -/
def floor (actionFiled : Day) : Cents :=
  if actionFiled < date 2009 9 1 then 100_00 else 250_00

#guard floor (date 2009 8 31) == 100_00 && floor (date 2009 9 1) == 250_00

/-- (a): "when the amount in controversy or the judgment rendered exceeds $250,
exclusive of interest and costs". "Exceeds": exactly $250 is not enough. Either
figure is enough. -/
def overFloor (a : Appeal) : Bool :=
  decide (floor a.actionFiled < a.suedFor.inControversy) || decide (floor a.actionFiled < a.judgment)

/-- (a), without its "Except as provided by Subsection (d)": "all civil cases
within its district of which the district courts or county courts have
jurisdiction" and over the floor. -/
def subsectionA (c : AppealsCourt) (a : Appeal) : Bool :=
  a.civil && withinDistrict c a.inDistrict && a.trialCourtHasJurisdiction && overFloor a

/-- (d) governs this appeal: perfected on or after September 1, 2024, with a
matter the paragraph names. -/
def subsectionD (a : Appeal) : Bool :=
  decide (fifteenthCreated ≤ a.perfected) && exclusiveAppeal a.matters

/-- Does court `c` have appellate jurisdiction of this appeal under § 22.220,
before any transfer?

An appeal within (d) is the Fifteenth's alone. (d) names no amount, and the
floor is in (a), so none is applied to it (**a choice**,
`CaseLaw.fifteenthFloor`). Any other appeal falls under (a): the regional court
whose district holds it, and the Fifteenth once it exists, since its district is
every county. *Kelley v. Homminga* agrees that this is jurisdiction, and holds
that it is not leave to take such an appeal there: see `fifteenthMayHear` and
`rulesMustMoveOut`. -/
def hasAppellateJurisdiction (c : AppealsCourt) (a : Appeal) : Bool :=
  if subsectionD a then c == fifteenth
  else if c == fifteenth then decide (fifteenthCreated ≤ a.perfected) && subsectionA c a
  else subsectionA c a

/-- A $1,000 judgment in the Third district, appealed in 2026. -/
def ordinaryAppeal : Appeal :=
  { suedFor := .money 1_000_00, judgment := 1_000_00
    actionFiled := date 2025 1 10, perfected := date 2026 2 2 }

#guard hasAppellateJurisdiction 3 ordinaryAppeal && hasAppellateJurisdiction 15 ordinaryAppeal
#guard !hasAppellateJurisdiction 3 { ordinaryAppeal with inDistrict := false }
#guard hasAppellateJurisdiction 15 { ordinaryAppeal with matters := [agencySuit] }
#guard !hasAppellateJurisdiction 3 { ordinaryAppeal with matters := [agencySuit] }
#guard hasAppellateJurisdiction 3
  { ordinaryAppeal with matters := [agencySuit], perfected := date 2024 8 31 }
#guard !hasAppellateJurisdiction 15 { ordinaryAppeal with perfected := date 2024 8 31 }
-- exactly $250 is not "exceeds $250"; one cent more is
#guard !hasAppellateJurisdiction 3
  { ordinaryAppeal with suedFor := .money 250_00, judgment := 250_00 }
#guard hasAppellateJurisdiction 3 { ordinaryAppeal with suedFor := .money 250_01, judgment := 0 }
#guard hasAppellateJurisdiction 3 { ordinaryAppeal with suedFor := .money 0, judgment := 250_01 }
-- *Tune*: a license worth its $140 fee met the $100 floor of 1998, not today's
#guard hasAppellateJurisdiction 3
  { suedFor := .thing 140_00, actionFiled := date 1997 5 1, perfected := date 1997 11 3 }
#guard !hasAppellateJurisdiction 3
  { suedFor := .thing 140_00, actionFiled := date 2025 5 1, perfected := date 2025 11 3 }

/-- CP § 51.012: "a person may take an appeal or writ of error to the court of
appeals from a final judgment of the district or county court" when the
"judgment or amount in controversy exceeds $250, exclusive of interest and
costs". -/
def cp51012 (finalJudgmentOfDistrictOrCountyCourt : Bool) (a : Appeal) : Bool :=
  a.civil && finalJudgmentOfDistrictOrCountyCourt && overFloor a

#guard cp51012 true ordinaryAppeal && !cp51012 false ordinaryAppeal

/-- (e): "A party may not file a notice of appeal in a civil case requesting
assignment of the appeal to the [Fifteenth] unless the notice includes a
matter arising out of or related to the case that is within the court's
exclusive intermediate appellate jurisdiction." For a notice filed on or after
December 4, 2025; earlier notices are "governed by the law in effect" before.
Under that law *Kelley v. Homminga* (March 2025) holds the same appeal
inappropriately filed in the Fifteenth, to be transferred out
(`rulesMustMoveOut`, which asks for no date). -/
def noticeBarred (noticeFiled : Day) (matters : List Matter) : Bool :=
  decide (date 2025 12 4 ≤ noticeFiled) && !exclusiveAppeal matters

#guard noticeBarred (date 2025 12 4) [] && !noticeBarred (date 2025 12 3) []
#guard !noticeBarred (date 2026 3 2) [agencySuit] && noticeBarred (date 2026 3 2) [agencyInjurySuit]

/-! ## 4. § 22.220(b)–(c) -/

/-- Why members of the court are not there. (b) -/
inductive Absence where
  | illness | absence | unavailability | otherCause
  deriving DecidableEq, Repr

/-- The facts (b) asks about. -/
structure Urgency where
  /-- "a court of appeals having jurisdiction in a case, matter, or
  controversy" -/
  courtHasJurisdiction : Bool
  /-- "that requires immediate action" -/
  requiresImmediateAction : Bool
  /-- That court "is unable to take immediate action". -/
  unableToAct : Bool
  /-- Members of that court present. -/
  justicesPresent : Nat
  cause : Absence
  /-- The other court is "the nearest available court of appeals". -/
  nearestAvailable : Bool
  /-- "under rules prescribed by the supreme court" -/
  underSupremeCourtRules : Bool := true
  deriving DecidableEq, Repr

/-- (b): the nearest available court "may take the action required" when the
court with jurisdiction "is unable to take immediate action because the illness,
absence, or unavailability of the justices causes fewer than three members of
the court to be present". -/
def mayActForAnother (u : Urgency) : Bool :=
  u.courtHasJurisdiction && u.requiresImmediateAction && u.unableToAct
    && decide (u.justicesPresent < 3) && u.cause != .otherCause && u.nearestAvailable
    && u.underSupremeCourtRules

def twoPresent : Urgency :=
  { courtHasJurisdiction := true, requiresImmediateAction := true, unableToAct := true
    justicesPresent := 2, cause := .illness, nearestAvailable := true }

#guard mayActForAnother twoPresent && !mayActForAnother { twoPresent with justicesPresent := 3 }
#guard !mayActForAnother { twoPresent with requiresImmediateAction := false }
-- two justices present who can still act
#guard !mayActForAnother { twoPresent with unableToAct := false }

/-- (c): a court "may, on affidavit or otherwise, as the court may determine,
ascertain the matters of fact that are necessary to the proper exercise of its
jurisdiction". -/
def mayAscertainFact (necessaryToExerciseJurisdiction : Bool) : Bool :=
  necessaryToExerciseJurisdiction

#guard mayAscertainFact true && !mayAscertainFact false

/-! ## 5. § 22.221(a)–(c-1): mandamus and other writs -/

/-- Against whom a writ of mandamus is sought. -/
inductive Respondent where
  /-- "a judge of a district ... court" -/
  | districtJudge
  /-- "a judge of a ... statutory county ... court" -/
  | statutoryCountyJudge
  /-- "a judge of a ... statutory probate county ... court" -/
  | statutoryProbateJudge
  /-- "a judge of a ... county court": the constitutional county court
  (§ 21.009(1)). -/
  | countyJudge
  /-- (c)(1): "a judge of a district court who is acting as a magistrate at a
  court of inquiry under Chapter 52, Code of Criminal Procedure" -/
  | courtOfInquiryMagistrate
  /-- (c)(2): "an associate judge of a district or county court appointed by a
  judge under Chapter 201, Family Code, ... for the judge who appointed the
  associate judge" -/
  | associateJudge201
  /-- An officer "of the executive departments of the government of this
  state", whom "only the supreme court" may mandamus (§ 22.002(c)). -/
  | stateExecutiveOfficer
  /-- Anyone not listed: a justice of the peace, a municipal judge, a district
  clerk, a district attorney, a business court judge (but see § 25A.007(a)), a
  private person. -/
  | unlisted
  deriving DecidableEq, Repr

structure Mandamus where
  respondent : Respondent
  /-- The judge's court is "in the court of appeals district". -/
  inDistrict : Bool := true
  /-- The writ is "necessary to enforce the jurisdiction of the court". -/
  necessaryToEnforce : Bool := false
  /-- "agreeable to the principles of law regulating those writs" -/
  agreeableToPrinciples : Bool := true
  /-- Asked of one justice and not of the court. -/
  oneJustice : Bool := false
  /-- What the proceeding arises out of, for (c-1). -/
  matter : Matter := {}
  /-- The day the mandamus proceeding was filed. -/
  filed : Day
  /-- For an associate judge: the day the underlying Family Code suit was filed. -/
  suitFiled : Day := date 2020 1 1
  deriving DecidableEq, Repr

/-- (c-1): the Fifteenth's "original jurisdiction ... to issue writs is limited
to writs arising out of matters over which the court has exclusive intermediate
appellate jurisdiction under Section 22.220(d)". No other court is limited. -/
def c1Allows (c : AppealsCourt) (m : Matter) : Bool := c != fifteenth || exclusiveMatter m

#guard c1Allows 3 {} && !c1Allows 15 {} && c1Allows 15 agencySuit

/-- Was there a court `c` on that day? The Fifteenth "is created September 1,
2024" (S.B. 1045, § 1.14(a)); the others are older than these facts. -/
def courtExists (c : AppealsCourt) (day : Day) : Bool :=
  c != fifteenth || decide (fifteenthCreated ≤ day)

#guard courtExists 3 (date 2010 1 1) && !courtExists 15 (date 2024 8 31) && courtExists 15 (date 2024 9 1)

/-- (a), mandamus: "a writ of mandamus and all other writs necessary to enforce
the jurisdiction of the court", by the court or one justice. **A choice:** the
necessity qualifies the mandamus too (`CaseLaw.mandamusUnderANeedsNecessity`).
§ 22.002(c) keeps state executive officers for the supreme court alone. -/
def mandamusUnderA (r : Mandamus) : Bool :=
  r.necessaryToEnforce && r.respondent != .stateExecutiveOfficer

/-- (b): is the respondent "a judge of a district, statutory county, statutory
probate county, or county court"? The two statutory kinds are listed for
proceedings filed from September 1, 2017; **a choice** leaves them out before
(`CaseLaw.statutoryCountyCourtBefore2017`).

**A choice:** a district judge acting as a magistrate at a court of inquiry is
reached through (c)(1) and not through (b), though still "a judge of a district
... court". Otherwise (c)'s "other than" the Fifteenth would do nothing for
(c)(1) (`CaseLaw.inquiryMagistrateInFifteenth`). -/
def listedInB (filed : Day) : Respondent → Bool
  | .districtJudge | .countyJudge => true
  | .statutoryCountyJudge | .statutoryProbateJudge => decide (date 2017 9 1 ≤ filed)
  | .courtOfInquiryMagistrate | .associateJudge201 | .stateExecutiveOfficer | .unlisted => false

/-- (b): "each court of appeals ... may issue all writs of mandamus" against
the listed judges "in the court of appeals district". The court, not one
justice. -/
def mandamusUnderB (c : AppealsCourt) (r : Mandamus) : Bool :=
  !r.oneJustice && listedInB r.filed r.respondent && withinDistrict c r.inDistrict
    && r.agreeableToPrinciples

/-- (c): each court "other than" the Fifteenth may also reach (1) a court of
inquiry magistrate and (2) a Chapter 201 associate judge, the latter in suits
filed from September 1, 2017. -/
def mandamusUnderC (c : AppealsCourt) (r : Mandamus) : Bool :=
  c != fifteenth && !r.oneJustice && r.inDistrict && r.agreeableToPrinciples &&
    (r.respondent == .courtOfInquiryMagistrate ||
      (r.respondent == .associateJudge201 && decide (date 2017 9 1 ≤ r.suitFiled)))

/-- § 22.221(a)–(c-1): may court `c` issue this writ of mandamus? -/
def mayMandamus (c : AppealsCourt) (r : Mandamus) : Bool :=
  c1Allows c r.matter && courtExists c r.filed
    && (mandamusUnderA r || mandamusUnderB c r || mandamusUnderC c r)

def againstDistrictJudge : Mandamus := { respondent := .districtJudge, filed := date 2026 4 1 }

#guard mayMandamus 3 againstDistrictJudge && !mayMandamus 15 againstDistrictJudge
#guard mayMandamus 15 { againstDistrictJudge with matter := agencySuit }
-- no Fifteenth Court to ask before September 1, 2024
#guard !mayMandamus 15 { againstDistrictJudge with matter := agencySuit, filed := date 2010 1 1 }
-- a court of inquiry magistrate: (c)(1), which leaves the Fifteenth out
#guard mayMandamus 3 { againstDistrictJudge with respondent := .courtOfInquiryMagistrate }
#guard !mayMandamus 15
  { againstDistrictJudge with respondent := .courtOfInquiryMagistrate, matter := agencySuit }
#guard !mayMandamus 3 { againstDistrictJudge with inDistrict := false }
#guard !mayMandamus 3 { againstDistrictJudge with oneJustice := true }
-- a justice of the peace or district attorney: only in aid of jurisdiction
#guard !mayMandamus 6 { respondent := .unlisted, filed := date 2016 1 4 }
#guard mayMandamus 6 { respondent := .unlisted, necessaryToEnforce := true, filed := date 2016 1 4 }
-- a county court at law judge: listed from September 1, 2017
#guard !mayMandamus 6 { respondent := .statutoryCountyJudge, filed := date 2017 8 31 }
#guard mayMandamus 6 { respondent := .statutoryCountyJudge, filed := date 2017 9 1 }
#guard mayMandamus 3
  { respondent := .associateJudge201, filed := date 2026 4 1, suitFiled := date 2017 9 1 }
#guard !mayMandamus 3
  { respondent := .associateJudge201, filed := date 2026 4 1, suitFiled := date 2017 8 31 }
#guard !mayMandamus 3
  { respondent := .stateExecutiveOfficer, necessaryToEnforce := true, filed := date 2026 4 1 }

/-- § 22.002(c): "Only the supreme court has the authority to issue a writ of
mandamus or injunction, or any other mandatory or compulsory writ or process,
against any of the officers of the executive departments ... to order or compel
the performance of a judicial, ministerial, or discretionary act or duty that,
by state law, the officer or officers are authorized to perform." A writ that
only forbids orders no performance and is outside these words. -/
def reservedToSupremeCourt (r : Respondent) (compelsPerformance : Bool) : Bool :=
  r == .stateExecutiveOfficer && compelsPerformance

#guard reservedToSupremeCourt .stateExecutiveOfficer true
#guard !reservedToSupremeCourt .stateExecutiveOfficer false && !reservedToSupremeCourt .districtJudge true

/-- A writ other than mandamus: an injunction or prohibition, say. -/
structure OtherWrit where
  /-- The writ is "necessary to enforce the jurisdiction of the court". -/
  necessaryToEnforce : Bool
  /-- Against whom it runs. -/
  respondent : Respondent := .unlisted
  /-- It would "order or compel the performance of" an act or duty that state
  law authorizes the respondent to perform. -/
  compelsPerformance : Bool := false
  /-- What the proceeding arises out of, for (c-1). -/
  matter : Matter := {}
  /-- The day the proceeding was filed. -/
  filed : Day
  deriving DecidableEq, Repr

/-- (a), "all other writs necessary to enforce the jurisdiction of the court",
within (c-1) and short of § 22.002(c). -/
def mayIssueOtherWrit (c : AppealsCourt) (w : OtherWrit) : Bool :=
  c1Allows c w.matter && courtExists c w.filed && w.necessaryToEnforce
    && !reservedToSupremeCourt w.respondent w.compelsPerformance

def inAid : OtherWrit := { necessaryToEnforce := true, filed := date 2026 4 1 }

#guard mayIssueOtherWrit 10 inAid && !mayIssueOtherWrit 10 { inAid with necessaryToEnforce := false }
#guard !mayIssueOtherWrit 15 inAid && mayIssueOtherWrit 15 { inAid with matter := agencySuit }
#guard !mayIssueOtherWrit 15 { inAid with matter := agencySuit, filed := date 2024 8 31 }
-- a mandatory injunction against a state officer is the supreme court's alone
#guard !mayIssueOtherWrit 3
  { inAid with respondent := .stateExecutiveOfficer, compelsPerformance := true }
#guard mayIssueOtherWrit 3 { inAid with respondent := .stateExecutiveOfficer }

/-! ## 6. § 22.221(d): habeas corpus for civil contempt -/

structure Habeas where
  /-- The person "is restrained in his liberty". -/
  restrained : Bool
  /-- Restrained in this court's district. -/
  inDistrict : Bool := true
  /-- "by virtue of an order, process, or commitment issued by a court or
  judge" -/
  byOrderOfCourtOrJudge : Bool
  /-- "because of the violation of an order, judgment, or decree previously
  made, rendered, or entered by the court or judge" -/
  violatedItsEarlierOrder : Bool
  /-- "in a civil case" -/
  civilCase : Bool
  matter : Matter := {}
  /-- An application for the writ is pending. -/
  applicationPending : Bool := true
  /-- The day the application was filed. -/
  filed : Day
  deriving DecidableEq, Repr

/-- (d): the court "or a justice of the court of appeals, may issue a writ of
habeas corpus", "concurrently with the supreme court" (§ 22.002(e)). (c-1)
limits the Fifteenth here too. -/
def mayIssueHabeas (c : AppealsCourt) (h : Habeas) : Bool :=
  h.restrained && withinDistrict c h.inDistrict && h.byOrderOfCourtOrJudge
    && h.violatedItsEarlierOrder && h.civilCase && courtExists c h.filed && c1Allows c h.matter

/-- (d): "Pending the hearing of an application for a writ of habeas corpus,
the court of appeals or a justice ... may admit to bail a person to whom the
writ of habeas corpus may be granted." -/
def mayAdmitToBail (c : AppealsCourt) (h : Habeas) : Bool :=
  h.applicationPending && mayIssueHabeas c h

/-- Jail for disobeying a child support order. -/
def supportContemnor : Habeas :=
  { restrained := true, byOrderOfCourtOrJudge := true, violatedItsEarlierOrder := true
    civilCase := true, matter := { kinds := [.familyCode] }, filed := date 2026 4 1 }

#guard mayIssueHabeas 3 supportContemnor && !mayIssueHabeas 15 supportContemnor
-- direct contempt: no earlier order was violated
#guard !mayIssueHabeas 3 { supportContemnor with violatedItsEarlierOrder := false }
#guard !mayIssueHabeas 3 { supportContemnor with civilCase := false }
#guard mayAdmitToBail 3 supportContemnor && !mayAdmitToBail 3 { supportContemnor with applicationPending := false }

/-! ## 7. §§ 73.001, 73.002 and 22.202(i): transfer -/

structure Transfer where
  source : AppealsCourt
  dest : AppealsCourt
  /-- "in the opinion of the supreme court, there is good cause" -/
  goodCause : Bool
  /-- The matters in the case, which decide whether it is "properly filed" in
  the Fifteenth (`properlyFiled`). -/
  matters : List Matter := []
  /-- (b): "for the purpose of equalizing the dockets" -/
  toEqualizeDockets : Bool := false
  deriving DecidableEq, Repr

/-- § 73.001(b): is a case with these matters "properly filed" in the Fifteenth?
The section does not say; *Kelley v. Homminga* holds that § 22.220(d) does. -/
def properlyFiled (matters : List Matter) : Bool := exclusiveAppeal matters

#guard properlyFiled [agencySuit] && !properlyFiled [agencyInjurySuit] && !properlyFiled []

/-- § 73.001(a)–(b): the supreme court "may order cases transferred from one
court of appeals to another" for good cause, but may not move a case "properly
filed" in the Fifteenth out of it "for the purpose of equalizing the
dockets". -/
def maySupremeCourtTransfer (t : Transfer) : Bool :=
  t.source != t.dest && t.goodCause
    && !(t.source == fifteenth && properlyFiled t.matters && t.toEqualizeDockets)

def docketOrder : Transfer := { source := 2, dest := 8, goodCause := true, toEqualizeDockets := true }

#guard maySupremeCourtTransfer docketOrder
#guard !maySupremeCourtTransfer { docketOrder with source := 15, matters := [agencySuit] }
-- not "properly filed", so equalization may move it
#guard maySupremeCourtTransfer { docketOrder with source := 15 }
#guard maySupremeCourtTransfer { docketOrder with dest := 15 }
#guard !maySupremeCourtTransfer { docketOrder with goodCause := false }

/-- § 73.001(c)(1): the rules must cover "transferring an appeal
inappropriately filed in the Fifteenth Court of Appeals to a court of appeals
with jurisdiction over the appeal". *Kelley v. Homminga*: "inappropriately
filed" is the converse of "properly filed", so an appeal noticed to the
Fifteenth with no matter within § 22.220(d) is one, and must be transferred. An
appeal the supreme court moved there was not filed there. -/
def rulesMustMoveOut (filedIn : AppealsCourt) (matters : List Matter) : Bool :=
  filedIn == fifteenth && !properlyFiled matters

/-- *Kelley v. Homminga*: the Fifteenth may hear "(1) appeals and writs within
the court's exclusive intermediate appellate jurisdiction, and (2) appeals we
transfer into the court to equalize the courts of appeals' dockets."

**A choice:** the list is read as complete, so a transfer into the court for
another good cause does not put an appeal within it, though § 73.002(a) gives
jurisdiction (`CaseLaw.otherTransferIntoFifteenth`). -/
def fifteenthMayHear (matters : List Matter) (transferredInToEqualize : Bool) : Bool :=
  exclusiveAppeal matters || transferredInToEqualize

#guard fifteenthMayHear [agencySuit] false && fifteenthMayHear [] true && !fifteenthMayHear [] false

/-- § 73.001(c)(2): and "transferring to the Fifteenth Court of Appeals from
another court of appeals the appeals over which [it] has exclusive
intermediate appellate jurisdiction". -/
def rulesMustMoveIn (filedIn : AppealsCourt) (matters : List Matter) : Bool :=
  filedIn != fifteenth && exclusiveAppeal matters

#guard rulesMustMoveOut 15 [] && !rulesMustMoveOut 15 [agencySuit] && !rulesMustMoveOut 3 []
#guard rulesMustMoveIn 3 [agencySuit] && !rulesMustMoveIn 15 [agencySuit] && !rulesMustMoveIn 3 []

/-- § 22.202(i): "Subject to Subchapter A, Chapter 73, the clerks of the First
and the Fourteenth Courts of Appeals Districts may from time to time equalize
the dockets of the two courts by transferring cases from one court to the
other." -/
def mayClerksEqualize (source dest : AppealsCourt) : Bool :=
  (source == 1 && dest == 14) || (source == 14 && dest == 1)

#guard mayClerksEqualize 1 14 && mayClerksEqualize 14 1 && !mayClerksEqualize 1 3

/-- § 22.202(i), second sentence: "The court to which the case is transferred
has jurisdiction over the matter." For a clerks' transfer from `source` to
`dest`; no order or good cause from the supreme court is asked. -/
def hasClerkTransferJurisdiction (c source dest : AppealsCourt) : Bool :=
  mayClerksEqualize source dest && c == dest

#guard hasClerkTransferJurisdiction 14 1 14 && !hasClerkTransferJurisdiction 1 1 14
#guard !hasClerkTransferJurisdiction 3 1 3

/-- § 73.002(a): "The court of appeals to which a case is transferred has
jurisdiction of the case without regard to the district" of trial. Under
§ 73.001 this is `t.dest`, even for a matter § 22.220(d) calls exclusive
(**a choice**, `CaseLaw.transferOfExclusiveMatter`). -/
def hasTransferJurisdiction (c : AppealsCourt) (t : Transfer) : Bool :=
  maySupremeCourtTransfer t && c == t.dest

#guard hasTransferJurisdiction 8 docketOrder && !hasTransferJurisdiction 2 docketOrder

/-- § 73.002(b): the transferee delivers, enters and renders its opinions,
orders and decisions "at the place where the court to which the case is
transferred regularly sits". -/
def placeOfDecision (t : Transfer) : AppealsCourt := t.dest

#guard placeOfDecision docketOrder == 8

/-! ## 8. § 73.003: oral argument in a transferred case -/

/-- Where argument is heard. -/
inductive HearingPlace where
  /-- "the place from which the case is originally transferred" -/
  | originSeat
  /-- "the regular place of the court to which the case is transferred" -/
  | transfereeSeat
  /-- "through the use of teleconferencing technology" -/
  | teleconference
  deriving DecidableEq, Repr

structure Argument where
  /-- "after due notice to the parties or their attorneys" -/
  dueNotice : Bool := true
  /-- (b): "requested by all parties or their attorneys" -/
  allPartiesRequest : Bool := false
  /-- (c): miles between the two courts' seats, as the comptroller determines
  them under Chapter 660. -/
  miles : Nat
  /-- (c): the chief justice chooses the court's own seat. -/
  chiefChoosesOwnSeat : Bool := false
  /-- (c): "after notice to the parties or their counsel" of that choice. -/
  noticeOfOwnSeat : Bool := true
  /-- (e): "At the discretion of its chief justice", teleconferencing. -/
  chiefOrdersTeleconference : Bool := false
  deriving DecidableEq, Repr

/-- (c): a court sitting "not more than 35 miles" away "may hear oral arguments
at the place it regularly sits", at its chief justice's discretion, after
notice. -/
def nearbySeatAllowed (a : Argument) : Bool :=
  decide (a.miles ≤ 35) && a.chiefChoosesOwnSeat && a.noticeOfOwnSeat

#guard nearbySeatAllowed { miles := 35, chiefChoosesOwnSeat := true }
#guard !nearbySeatAllowed { miles := 36, chiefChoosesOwnSeat := true }

/-- § 73.003(a), (b), (c), (e): may argument be heard there? -/
def mayHearAt (p : HearingPlace) (a : Argument) : Bool :=
  match p with
  | .originSeat => a.dueNotice
  | .transfereeSeat => a.allPartiesRequest || nearbySeatAllowed a
  | .teleconference => a.chiefOrdersTeleconference

/-- (a) on its words: the justices "shall hear oral argument" at the origin
"except as provided by Subsections (b) and (e)". (c) is not in the list. -/
def aRequiresOrigin (a : Argument) : Bool :=
  !(a.allPartiesRequest || a.chiefOrdersTeleconference)

/-- Must argument be at the origin? **A choice:** (c) is a further exception,
though (a) does not list it: it is the special provision for nearby courts
(§ 311.026(b); `CaseLaw.nearbyCourtArgument`). -/
def mustHearAtOrigin (a : Argument) : Bool := aRequiresOrigin a && !nearbySeatAllowed a

#guard mustHearAtOrigin { miles := 200 } && !mustHearAtOrigin { miles := 200, allPartiesRequest := true }
#guard !mayHearAt .transfereeSeat { miles := 200, chiefChoosesOwnSeat := true }
#guard mayHearAt .teleconference { miles := 200, chiefOrdersTeleconference := true }
#guard !mustHearAtOrigin { miles := 0, chiefChoosesOwnSeat := true }

/-- (d), (e): the state pays the justices' "traveling and living expenses" at
the origin and the court's expenses of teleconferencing. The section says
nothing about argument at the transferee's own seat. -/
def stateExpenseProvided : HearingPlace → Bool
  | .originSeat | .teleconference => true
  | .transfereeSeat => false

#guard stateExpenseProvided .originSeat && !stateExpenseProvided .transfereeSeat

/-- § 22.302(b): "a conference of individuals in different locations, connected
by electronic means, through both audio and video". -/
def isTeleconferencing (connectedElectronically audio video : Bool) : Bool :=
  connectedElectronically && audio && video

#guard isTeleconferencing true true true && !isTeleconferencing true true false

/-- § 22.302(a): "Unless exigent circumstances require otherwise, the court
shall participate ... from a courtroom or other facility provided to the court
by this state." The parties may join from anywhere. S.B. 293 added the duty,
and struck "the court and" from the any-location sentence, from September 1,
2025; before, the court too could join from any location. -/
def courtParticipationProper (argued : Day) (fromStateFacility exigent : Bool) : Bool :=
  decide (argued < date 2025 9 1) || fromStateFacility || exigent

#guard !courtParticipationProper (date 2025 9 1) false false
#guard courtParticipationProper (date 2025 9 1) false true
#guard courtParticipationProper (date 2025 8 31) false false

/-! ## 9. Statements and proofs -/

def cites : List (Code × String) :=
  [(.GV, "22.220"), (.GV, "22.221"), (.GV, "22.002"), (.GV, "22.201"), (.GV, "22.202"),
   (.GV, "22.302"), (.GV, "73.001"), (.GV, "73.002"), (.GV, "73.003"), (.GV, "21.009"),
   (.GV, "311.026"), (.GV, "25A.007"), (.GV, "3002.109"), (.CP, "51.012"), (.ED, "61.003"),
   (.EL, "273.061")]

#guard citesExist cites

/-- **Either figure carries the appeal**: a take-nothing judgment on a claim
over the floor, or a judgment over the floor on a smaller claim. -/
theorem either_figure_suffices (a : Appeal)
    (h : floor a.actionFiled < a.suedFor.inControversy ∨ floor a.actionFiled < a.judgment) :
    overFloor a = true := by
  rcases h with h | h <;> simp [overFloor, h]

/-- **Exactly at the floor is not over it.** -/
theorem at_floor_not_enough (a : Appeal) (h₁ : a.suedFor.inControversy = floor a.actionFiled)
    (h₂ : a.judgment = floor a.actionFiled) : overFloor a = false := by
  simp only [overFloor, h₁, h₂, Bool.or_self, decide_eq_false_iff_not]
  exact Nat.lt_irrefl _

/-- **An appeal within (d) has exactly one court**: the Fifteenth, whatever
county it came from and whatever its amount. -/
theorem exclusive_one_court (c : AppealsCourt) (a : Appeal) (h : subsectionD a = true) :
    hasAppellateJurisdiction c a = true ↔ c = fifteenth := by
  simp [hasAppellateJurisdiction, h]

/-- **Outside (d), a regional court has exactly what (a) gives**: the exception
takes nothing else from it. -/
theorem regional_outside_d (c : AppealsCourt) (a : Appeal) (hc : c ≠ fifteenth)
    (h : subsectionD a = false) : hasAppellateJurisdiction c a = subsectionA c a := by
  simp [hasAppellateJurisdiction, h, hc]

/-- **No gap against CP § 51.012**: an appeal that section allows, in its
district and from a court with jurisdiction, is within § 22.220(a). -/
theorem cp51012_has_a_court (c : AppealsCourt) (final : Bool) (a : Appeal) (h : cp51012 final a = true)
    (hd : a.inDistrict = true) (ht : a.trialCourtHasJurisdiction = true) :
    subsectionA c a = true := by
  simp only [cp51012, Bool.and_eq_true] at h
  simp [subsectionA, withinDistrict, h.1.1, h.2, hd, ht]

/-- **The (1) exceptions do not reach paragraph (2)**: a Family Code or injury
case with a challenge to a statute, the attorney general a party, is still
exclusive. -/
theorem exclusions_only_limit_d1 (m : Matter) (hc : m.civilCaseRelated = true)
    (h₁ : m.constitutionalChallenge = true) (h₂ : m.attorneyGeneralParty = true) :
    exclusiveMatter m = true := by
  simp [exclusiveMatter, d2, hc, h₁, h₂]

/-- **(e) never bars an appeal with an exclusive matter.** -/
theorem exclusive_never_barred (filed : Day) (ms : List Matter) (h : exclusiveAppeal ms = true) :
    noticeBarred filed ms = false := by
  simp [noticeBarred, h]

/-- **Jurisdiction, but not to keep** (*Kelley v. Homminga*): the Fifteenth has
§ 22.220(a) jurisdiction over `ordinaryAppeal`, may not hear it as noticed, and
must send it on, even for a notice filed before (e) took effect. -/
theorem jurisdiction_without_authority :
    hasAppellateJurisdiction 15 ordinaryAppeal = true ∧
      noticeBarred (date 2025 12 3) ordinaryAppeal.matters = false ∧
      fifteenthMayHear ordinaryAppeal.matters false = false ∧
      rulesMustMoveOut 15 ordinaryAppeal.matters = true := by decide

/-- **(e) bars nothing the court could have kept**: a barred notice is one whose
appeal, filed there, the rules must move out. -/
theorem barred_would_move_out (filed : Day) (ms : List Matter) (h : noticeBarred filed ms = true) :
    rulesMustMoveOut fifteenth ms = true := by
  simp only [noticeBarred, Bool.and_eq_true] at h
  simp [rulesMustMoveOut, properlyFiled, h.2]

/-- **Every appeal noticed to the Fifteenth is sorted**: it may be heard there or
it must be moved out, never both. -/
theorem noticed_stays_or_moves (ms : List Matter) :
    rulesMustMoveOut fifteenth ms = !fifteenthMayHear ms false := by
  simp [rulesMustMoveOut, properlyFiled, fifteenthMayHear]

/-- **Two answers on another transfer into the Fifteenth**: § 73.002(a) gives it
jurisdiction, and *Kelley*'s list does not reach the appeal
(`CaseLaw.otherTransferIntoFifteenth`). -/
theorem other_transfer_into_fifteenth :
    hasTransferJurisdiction 15 { source := 3, dest := 15, goodCause := true } = true ∧
      fifteenthMayHear [] false = false := by decide

/-- **The Fifteenth issues no writ outside its exclusive matters**, mandamus. -/
theorem fifteenth_mandamus_limited (r : Mandamus) (h : mayMandamus fifteenth r = true) :
    exclusiveMatter r.matter = true := by
  simp only [mayMandamus, c1Allows, Bool.and_eq_true] at h
  simpa using h.1.1

/-- **Nor habeas.** -/
theorem fifteenth_habeas_limited (x : Habeas) (h : mayIssueHabeas fifteenth x = true) :
    exclusiveMatter x.matter = true := by
  simp only [mayIssueHabeas, c1Allows, Bool.and_eq_true] at h
  simpa using h.2

/-- **Under §§ 22.220 and 22.221 an unlisted respondent needs necessity**:
without it, these sections let no court of appeals reach one. Other law does
reach some: Election Code § 273.061(a) for election and convention duties, and
Gov't Code § 25A.007(a) for the business court (neither is modelled). -/
theorem unlisted_needs_necessity (c : AppealsCourt) (r : Mandamus) (h₁ : r.respondent = .unlisted)
    (h₂ : r.necessaryToEnforce = false) : mayMandamus c r = false := by
  simp [mayMandamus, mandamusUnderA, mandamusUnderB, mandamusUnderC, listedInB, h₁, h₂]

/-- **No court of appeals mandamuses a state executive officer** under these
sections. -/
theorem never_state_officer (c : AppealsCourt) (r : Mandamus)
    (h : r.respondent = .stateExecutiveOfficer) : mayMandamus c r = false := by
  simp [mayMandamus, mandamusUnderA, mandamusUnderB, mandamusUnderC, listedInB, h]

/-- **Nor may one compel such an officer by any other writ.** -/
theorem no_compulsory_writ_on_state_officer (c : AppealsCourt) (w : OtherWrit)
    (h₁ : w.respondent = .stateExecutiveOfficer) (h₂ : w.compelsPerformance = true) :
    mayIssueOtherWrit c w = false := by
  simp [mayIssueOtherWrit, reservedToSupremeCourt, h₁, h₂]

/-- **One justice alone acts only under (a)** in mandamus. -/
theorem one_justice_only_a (c : AppealsCourt) (r : Mandamus) (h : r.oneJustice = true) :
    mayMandamus c r = (c1Allows c r.matter && courtExists c r.filed && mandamusUnderA r) := by
  simp [mayMandamus, mandamusUnderB, mandamusUnderC, h]

/-- **Appeal in one court, mandamus in another.** In a matter (d) gives the
Fifteenth exclusively on appeal, a regional court has no appellate jurisdiction
and yet § 22.221(b), which only (c-1) limits, lets both courts mandamus the
trial judge (`CaseLaw.regionalWritInExclusiveMatter`). -/
theorem two_writ_courts :
    hasAppellateJurisdiction 3 { ordinaryAppeal with matters := [agencySuit] } = false ∧
      mayMandamus 3 { againstDistrictJudge with matter := agencySuit } = true ∧
      mayMandamus 15 { againstDistrictJudge with matter := agencySuit } = true := by decide

/-- **A transferred appeal the Fifteenth cannot protect by writ.** It may
receive an ordinary appeal by transfer, but (c-1) leaves it no writ, even one
"necessary to enforce" that jurisdiction
(`CaseLaw.writInAidOfTransferredAppeal`). -/
theorem no_writ_in_aid_of_transfer :
    hasTransferJurisdiction 15 { docketOrder with dest := 15 } = true ∧
      mayIssueOtherWrit 15 inAid = false := by decide

/-- **Docket equalization never empties the Fifteenth** of a case properly
filed there. -/
theorem fifteenth_keeps_its_cases (t : Transfer) (h₁ : t.source = fifteenth)
    (h₂ : properlyFiled t.matters = true) (h₃ : t.toEqualizeDockets = true) :
    maySupremeCourtTransfer t = false := by
  simp [maySupremeCourtTransfer, h₁, h₂, h₃]

/-- **Two answers on an exclusive matter moved for another reason.** § 73.001(b)
bars only docket equalization, and § 73.002(a) gives the transferee
jurisdiction; § 22.220(d) says the jurisdiction is the Fifteenth's alone. -/
theorem transfer_of_exclusive_matter :
    hasTransferJurisdiction 3
        { source := 15, dest := 3, goodCause := true, matters := [agencySuit] } = true ∧
      hasAppellateJurisdiction 3 { ordinaryAppeal with matters := [agencySuit] } = false := by decide

/-- **Some place is always open**: after due notice, argument may be heard at
the origin, whatever else is allowed. -/
theorem origin_always_open (a : Argument) (h : a.dueNotice = true) : mayHearAt .originSeat a = true :=
  h

/-- **(a) and (c) give two answers** for a nearby court whose chief justice
chooses its own seat: (a) requires the origin, (c) permits the seat. -/
theorem argument_two_answers (a : Argument) (h : nearbySeatAllowed a = true)
    (h₁ : a.allPartiesRequest = false) (h₂ : a.chiefOrdersTeleconference = false) :
    aRequiresOrigin a = true ∧ mayHearAt .transfereeSeat a = true := by
  simp [aRequiresOrigin, mayHearAt, h, h₁, h₂]

/-- **Between the First and Fourteenth**, both in Houston, the transferee may
always hear argument at its own seat if its chief justice chooses. -/
theorem houston_own_seat :
    mayHearAt .transfereeSeat { miles := 0, chiefChoosesOwnSeat := true } = true := by decide

/-! ## 10. Questions for the courts -/

namespace CaseLaw

/-- `mandamusUnderA`. A footnote of *In re Meyer*, 482 S.W.3d 706 (Tex.
App.—Texarkana 2016, orig. proceeding), says so of "other parties", and says in
the next sentence that the decision is limited to § 22.221(b): no `Ruling` is
recorded from it. -/
def mandamusUnderANeedsNecessity : OpenQuestion where
  sections := [(.GV, "22.221")]
  question := "§ 22.221(a) allows \"a writ of mandamus and all other writs necessary to \
    enforce the jurisdiction of the court\". Must the mandamus too be necessary to enforce \
    jurisdiction?"
  assumed := "Yes: against anyone (b) and (c) do not list, mandamus issues only where \
    necessary to enforce the court's jurisdiction."

def mandamusUnderANeedsNecessity_ruling : Ruling mandamusUnderANeedsNecessity where
  citation := "In re Potts, 357 S.W.3d 766, 768 (Tex. App.—Houston [14th Dist.] 2011, orig. proceeding)"
  opinion := 2548033
  court := .appeals
  words := "We do not have jurisdiction to compel the district clerk to file relator’s mandamus \
    petition. See Tex. Gov’t Code Ann. § 22.221. (limiting the courts of appeals’ mandamus \
    jurisdiction to (1) writs against a district court judge or county court judge in the \
    court of appeals’ district, and (2) all writs necessary to enforce the court of appeals’ \
    jurisdiction"
  holding := "Against a person the statute does not list (here a district clerk), a court of appeals may \
    issue mandamus only when it is necessary to enforce the court's jurisdiction."
  changed := false
  currency := "§ 22.221 was amended in 2017 (adding statutory county court judges to (b)) and in 2023 \
    (S.B. 1045). The (a) language limiting other writs to those necessary to enforce \
    jurisdiction is unchanged."

/-- `SuedFor.inControversy`. -/
def nonMoneyValue : OpenQuestion where
  sections := [(.GV, "22.220")]
  question := "Does § 22.220(a) reach a case in which no money is sought, such as one over \
    a license? What is its \"amount in controversy\"?"
  assumed := "The value of the thing or privilege sued for, asserted in good faith, is the \
    amount in controversy."

def nonMoneyValue_ruling : Ruling nonMoneyValue where
  citation := "Tune v. Tex. Dep't of Pub. Safety, 23 S.W.3d 358, 361–62 (Tex. 2000)"
  opinion := 1992017
  court := .highest
  words := "The subjective value of a privilege, if asserted in good faith, establishes \
    jurisdiction if that value meets the requisite amount in controversy."
  holding := "The amount in controversy is the sum of money or the value of the thing \
    originally sued for; a concealed-handgun license was worth at least its $140 fee."
  changed := false
  currency := "Decided when the floor was $100. S.B. 408 (2009) raised it to $250 for actions \
    filed from September 1, 2009, and did not change what is measured; the $140 fee would not \
    meet the new floor."

/-- `hasAppellateJurisdiction`, `fifteenthMayHear`, `properlyFiled`,
`rulesMustMoveOut`. -/
def fifteenthGeneralJurisdiction : OpenQuestion where
  sections := [(.GV, "22.220"), (.GV, "22.201"), (.GV, "73.001")]
  question := "The Fifteenth district is every county. May its court hear a civil appeal with \
    no matter within § 22.220(d) that a party notices to it?"
  assumed := "No. The court has jurisdiction over civil cases from every county, but such an \
    appeal is inappropriately filed there and must be transferred; apart from its exclusive \
    matters it hears appeals transferred in to equalize dockets."

def fifteenthGeneralJurisdiction_ruling : Ruling fifteenthGeneralJurisdiction where
  citation := "Kelley v. Homminga, 706 S.W.3d 829 (Tex. 2025) (per curiam)"
  opinion := 10829048
  court := .highest
  words := "We hold that the relevant statutes authorize the Fifteenth Court to hear (1) appeals \
    and writs within the court’s exclusive intermediate appellate jurisdiction, and (2) appeals \
    we transfer into the court to equalize the courts of appeals’ dockets ... We agree the \
    Fifteenth Court has jurisdiction over civil cases appealed from every county ... When \
    appeals regarding matters falling outside this jurisdiction are noticed to the Fifteenth \
    Court, they are “inappropriately filed” and must be transferred."
  holding := "The Fifteenth Court has jurisdiction of civil cases from every county but may hear \
    only its exclusive matters and appeals the supreme court transfers in to equalize dockets. \
    Any other appeal noticed to it is inappropriately filed and must be transferred; \
    \"properly filed\" in § 73.001(b) means within § 22.220(d)."
  changed := true
  currency := "Decided March 14, 2025. A 2025 conforming act amended § 22.220(d), and H.B. 16 \
    added § 22.220(e) for notices filed from December 4, 2025, which bars a notice asking for \
    the Fifteenth without an exclusive matter, in line with the holding. §§ 22.221(c-1) and \
    73.001 have not been amended since."

/-- `hasAppellateJurisdiction`, the floor under (d). -/
def fifteenthFloor : OpenQuestion where
  sections := [(.GV, "22.220"), (.CP, "51.012")]
  question := "Must an appeal within § 22.220(d) also exceed the $250 of (a)?"
  assumed := "Not under § 22.220: (d) names no amount (CP § 51.012 has its own)."

theorem fifteenthFloor_settled : Settled fifteenthFloor := sorry

/-- `exclusiveAppeal`. -/
def mixedAppeal : OpenQuestion where
  sections := [(.GV, "22.220")]
  question := "An appeal has one matter within § 22.220(d) and one taken out by (d)(1)(A)-(O) \
    or never in it. Does the Fifteenth's exclusive jurisdiction reach the whole appeal?"
  assumed := "Yes: any matter within (d) puts the whole appeal there."

theorem mixedAppeal_settled : Settled mixedAppeal := sorry

/-- `two_writ_courts`. -/
def regionalWritInExclusiveMatter : OpenQuestion where
  sections := [(.GV, "22.221"), (.GV, "22.220")]
  question := "May a regional court of appeals mandamus a trial judge in its district in a \
    matter over which the Fifteenth has exclusive intermediate appellate jurisdiction?"
  assumed := "Yes: § 22.221(b) is limited only by (c-1), which speaks of the Fifteenth."

theorem regionalWritInExclusiveMatter_settled : Settled regionalWritInExclusiveMatter := sorry

/-- `no_writ_in_aid_of_transfer`. *Kelley v. Homminga* lists writs only within
the exclusive jurisdiction, but had no writ before it. -/
def writInAidOfTransferredAppeal : OpenQuestion where
  sections := [(.GV, "22.221"), (.GV, "73.002")]
  question := "May the Fifteenth issue a writ necessary to enforce its jurisdiction over an \
    appeal transferred to it that has no matter within § 22.220(d)?"
  assumed := "No: (c-1) limits its original jurisdiction to writs arising out of exclusive \
    matters."

theorem writInAidOfTransferredAppeal_settled : Settled writInAidOfTransferredAppeal := sorry

/-- `hasTransferJurisdiction`. *Kelley v. Homminga* says that "properly filed"
cases "cannot be transferred out", speaking of § 73.001(b), whose bar is on
docket equalization; no other reason for a transfer was before it. -/
def transferOfExclusiveMatter : OpenQuestion where
  sections := [(.GV, "73.001"), (.GV, "73.002"), (.GV, "22.220")]
  question := "May the supreme court, for a reason other than docket equalization, transfer \
    a matter within § 22.220(d) out of the Fifteenth, and does the transferee then have \
    jurisdiction?"
  assumed := "Yes: § 73.001(b) bars only equalization, and § 73.002(a) gives the transferee \
    jurisdiction."

theorem transferOfExclusiveMatter_settled : Settled transferOfExclusiveMatter := sorry

/-- `fifteenthMayHear`, `other_transfer_into_fifteenth`. -/
def otherTransferIntoFifteenth : OpenQuestion where
  sections := [(.GV, "73.001"), (.GV, "73.002"), (.GV, "22.220")]
  question := "May the Fifteenth hear an appeal with no matter within § 22.220(d) that the \
    supreme court transfers to it for good cause other than docket equalization?"
  assumed := "No: Kelley v. Homminga names only appeals transferred in to equalize dockets."

theorem otherTransferIntoFifteenth_settled : Settled otherTransferIntoFifteenth := sorry

/-- `listedInB`, the court of inquiry. -/
def inquiryMagistrateInFifteenth : OpenQuestion where
  sections := [(.GV, "22.221")]
  question := "§ 22.221(c)(1) gives mandamus against a district judge acting as a magistrate at \
    a court of inquiry to courts other than the Fifteenth. May the Fifteenth issue it under (b), \
    as against a judge of a district court?"
  assumed := "No: (c)(1) governs that judge, or its exclusion of the Fifteenth would do \
    nothing."

theorem inquiryMagistrateInFifteenth_settled : Settled inquiryMagistrateInFifteenth := sorry

/-- `mustHearAtOrigin`. -/
def nearbyCourtArgument : OpenQuestion where
  sections := [(.GV, "73.003"), (.GV, "311.026")]
  question := "§ 73.003(a) excepts only (b) and (e) from hearing argument at the origin. May \
    a court within 35 miles still use its own seat under (c) without all parties' request?"
  assumed := "Yes: (c) is a further exception."

def nearbyCourtArgument_statute : StatuteAnswer nearbyCourtArgument where
  citation := "Tex. Gov't Code § 73.003(c)"
  code := .GV
  sect := "73.003"
  words := "the court, at the discretion of its chief justice and after notice to the parties or their \
    counsel, may hear oral arguments at the place it regularly sits."
  holding := "Yes. Subsection (c) itself gives a court within 35 miles permission to use its own seat, \
    on the chief justice's discretion and notice, and asks for no request by the parties. \
    Requiring all parties' request would make (c) do nothing, because (b) already allows that \
    at any distance. So (c) operates although the 'except' clause of (a) does not list it \
    (Gov't Code §§ 311.021(2), 311.026)."
  changed := false

/-- `listedInB`, before September 1, 2017. -/
def statutoryCountyCourtBefore2017 : OpenQuestion where
  sections := [(.GV, "22.221"), (.GV, "21.009")]
  question := "For a proceeding filed before September 1, 2017, did \"a judge of a district \
    or county court\" in § 22.221(b) include a county court at law judge? (The courts of \
    appeals split; In re Meyer said no.)"
  assumed := "No: § 21.009(1) defines \"county court\" as the constitutional court."

def statutoryCountyCourtBefore2017_ruling : Ruling statutoryCountyCourtBefore2017 where
  citation := "Powell v. Hocker, 516 S.W.3d 488, 494 (Tex. Crim. App. 2017)"
  opinion := 5286895
  court := .highest
  words := "when Section 22.221(b) confers mandamus authority in the courts of appeals “against a ... \
    judge of a ... county court in the court of appeals district[,]” it plainly means only the \
    county courts created by the Texas Constitution, not those “statutory county courts,” such \
    as county courts at law, created by the Legislature."
  holding := "Before the 2017 amendment, 'county court' in § 22.221(b) did not include a county court at \
    law, so a court of appeals had no (b) mandamus jurisdiction over its judge."
  changed := false
  currency := "S.B. 1233 and H.B. 1480 (2017) added statutory county court judges effective September 1, \
    2017. The question is limited to proceedings filed earlier, so the holding governs them."

end CaseLaw

end TxLaw.Rules.GV.AppellateWritsAndTransfers
