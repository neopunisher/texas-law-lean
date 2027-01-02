import TxLaw.Rules.Core

/-!
# Code of Criminal Procedure arts. 15.05, 17.292, 18.04, 52.01 and 102.030

The complaint for an arrest warrant, the magistrate's order for emergency
protection, what a search warrant contains, courts of inquiry and the time
payment reimbursement fee. The words are the current official text, current
through the 89th Legislature, 2nd Called Session (2025). Read with them: arts.
15.04 and 15.052, art. 17.49(b)-(d), art. 38.23(b), Penal Code § 1.07(a)(36),
Family Code § 71.004 and Gov't Code §§ 312.011(1) and 311.014(b).

Art. 102.030 is **not repealed**. It was Local Government Code § 133.103 until
S.B. 346 (2019) § 2.54 moved it here from January 1, 2020.

**Modelled.**
* art. 15.05(1)-(4), with art. 15.04's definition of a complaint and art.
  15.052 (information for an emergency order);
* art. 17.292(a)-(n); of (m)'s definitions only "Business day" is computed;
* art. 18.04(1)-(5);
* art. 52.01(a)-(e);
* art. 102.030(a)-(b).

**Dated**, each from the act's own application section: the term of an
emergency order (S.B. 2196, 2025: orders issued from September 1, 2025; S.B.
1275, 2005 § 4: the separate term for a (b)(2) order is for orders rendered from
June 17, 2005, before which every order had the term of 31 to 61 days); the
conditions of (c-1) (H.B. 1506, 2009 § 3: offenses committed from September 1,
2009; art. 17.49(b)(4), H.B. 2715, 2023: by a choice, offenses committed from
September 1, 2023); modification by the court with the offense, (n) (H.B. 16, 2025, § 9.04: orders
entered from December 4, 2025); the information duties of (d-3) and art. 15.052
(S.B. 1896, 2025: persons arrested from September 1, 2025); the standard form
(S.B. 48, 2023 § 12: orders issued from June 1, 2024); the tracking prohibition
(c)(5) (H.B. 2715, 2023 § 8(b): orders entered from September 1, 2023); art.
18.04(5) (H.B. 644, 2015 § 4(a): warrants issued from September 1, 2015); the
$15 fee (S.B. 346 § 5.01: offenses committed from January 1, 2020, before which
the former $25 fee of Local Government Code § 133.103 applies).

**Not modelled.**
* art. 15.05: probable cause, which the constitutions require of a warrant and
  the article does not mention; complaints in justice and municipal courts
  (art. 45A.101); how a defect is objected to;
* art. 17.292: older forms of (a) and (g) (S.B. 194, 2019) and of the
  deadlines of (h) and (k) (S.B. 737, 2015); amendments of (j) made before S.B.
  1275 (2005) (the term before June 17, 2005 is the text that act amended); what the standardized form and
  Gov't Code § 411.042(b)(6) contain; the fees, indigency rules and other duties
  of art. 17.49; the offense of violating the order (Penal Code § 25.07);
* art. 18.04: arts. 18.06 and 18.07 (execution and return); the special
  warrant of art. 18.021 to photograph a child; suppression beyond the one point
  in *Arellano*;
* art. 52.01: arts. 52.02-52.09 (evidence, subpoenas, witnesses' rights and
  immunity, contempt, the record, warrants and costs);
* art. 102.030: one assessment of a fee in a single criminal action (art.
  102.073, see `CR.CourtCostsAndRestitution`); waiver; offenses committed before
  January 1, 2004, when § 133.103 took effect.

Family violence, family, household, serious bodily injury, deadly weapon, good
cause, probable cause and what is "as definitely as can be done" are findings.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CR.WarrantsProtectionOrdersAndCosts

/-- The Penal Code offenses art. 17.292(a) names. -/
inductive ArrestOffense where
  | s20A_02 | s20A_03 | s22_011 | s22_012 | s22_021 | s42_072 | other
  deriving DecidableEq, Repr

/-- "an offense involving family violence or an offense under Section 20A.02,
20A.03, 22.011, 22.012, 22.021, or 42.072, Penal Code". -/
def describedByA (familyViolence : Bool) (o : ArrestOffense) : Bool :=
  familyViolence || o != .other

#guard describedByA true .other && describedByA false .s22_012 && !describedByA false .other

/-! ## 1. Articles 15.04, 15.05 and 15.052: the complaint -/

/-- Before whom art. 15.04's affidavit is made. -/
inductive ComplaintOfficial where
  | magistrate | districtAttorney | countyAttorney | other
  deriving DecidableEq, Repr

/-- 2: how the complaint shows the offense. -/
inductive Showing where
  /-- "either directly" -/
  | directly
  /-- "or that the affiant has good reason to believe, and does believe". -/
  | onBelief (goodReason believes : Bool)
  | notShown
  deriving DecidableEq, Repr

/-- 4: "by writing his name or affixing his mark". -/
inductive Signature where
  | name | mark | none
  deriving DecidableEq, Repr

structure Complaint where
  /-- It is an "Affidavit": "a statement in writing of a fact or facts signed by
  the party making it, sworn to before an officer authorized to administer oaths,
  and officially certified to by the officer under his seal of office" (Gov't
  Code § 312.011(1)). All four are part of this finding; art. 15.05(4) asks for
  the signature again (`signature`). -/
  affidavit : Bool := true
  madeBefore : ComplaintOfficial := .magistrate
  /-- "if it charges the commission of an offense" (art. 15.04). -/
  chargesOffense : Bool := true
  /-- The name of the accused is known. -/
  nameKnown : Bool := true
  statesName : Bool := true
  /-- "some reasonably definite description of him" -/
  definiteDescription : Bool := false
  showing : Showing := .directly
  statesTime : Bool := true
  statesPlace : Bool := true
  /-- Time and place are stated "as definitely as can be done by the affiant". -/
  asDefinitelyAsAffiantCan : Bool := true
  signature : Signature := .name
  /-- Art. 15.052(a): it includes the information needed for an order for
  emergency protection. -/
  orderInformation : Bool := true
  deriving DecidableEq, Repr

/-- Art. 15.04: "The affidavit made before the magistrate or district or county
attorney is called a 'complaint' if it charges the commission of an offense." -/
def s1504 (c : Complaint) : Bool := c.affidavit && c.madeBefore != .other && c.chargesOffense

/-- 1: "It must state the name of the accused, if known, and if not known, must
give some reasonably definite description of him." -/
def s1505_1 (c : Complaint) : Bool := if c.nameKnown then c.statesName else c.definiteDescription

/-- 2: "It must show that the accused has committed some offense against the
laws of the State, either directly or that the affiant has good reason to
believe, and does believe, that the accused has committed such offense." -/
def s1505_2 (c : Complaint) : Bool :=
  match c.showing with
  | .directly => true
  | .onBelief goodReason believes => goodReason && believes
  | .notShown => false

/-- 3: "It must state the time and place of the commission of the offense, as
definitely as can be done by the affiant." The measure is the affiant's
knowledge, not an indictment's particularity
(`CaseLaw.timeAndPlaceParticularity_ruling`). -/
def s1505_3 (c : Complaint) : Bool := c.statesTime && c.statesPlace && c.asDefinitelyAsAffiantCan

/-- 4: "It must be signed by the affiant by writing his name or affixing his
mark." -/
def s1505_4 (c : Complaint) : Bool := c.signature != .none

/-- Art. 15.05: "The complaint shall be sufficient, without regard to form, if
it have these substantial requisites". -/
def s1505 (c : Complaint) : Bool := s1505_1 c && s1505_2 c && s1505_3 c && s1505_4 c

/-- A complaint under art. 15.04 that is sufficient under art. 15.05. -/
def sufficientComplaint (c : Complaint) : Bool := s1504 c && s1505 c

/-- The day art. 15.052 and art. 17.292(d-3) began to apply, by the date of
arrest (S.B. 1896 § 5). -/
def orderInformationFrom : Day := date 2025 9 1

/-- Art. 15.052(a): "A person making a complaint alleging the commission of an
offense described by Article 17.292(a) shall include the information necessary
for the issuance of a magistrate's order for emergency protection". `true`: the
duty is met or does not arise. -/
def s15052a (arrested : Day) (familyViolence : Bool) (o : ArrestOffense) (c : Complaint) : Bool :=
  !(decide (orderInformationFrom ≤ arrested) && describedByA familyViolence o) || c.orderInformation

#guard sufficientComplaint {}
#guard !sufficientComplaint { affidavit := false }
#guard !sufficientComplaint { madeBefore := .other }
#guard sufficientComplaint { madeBefore := .countyAttorney }
#guard !s1505 { statesName := false, definiteDescription := true }
#guard s1505 { nameKnown := false, statesName := false, definiteDescription := true }
#guard !s1505 { nameKnown := false, statesName := false }
#guard s1505 { showing := .onBelief true true }
#guard !s1505 { showing := .onBelief true false } && !s1505 { showing := .onBelief false true }
#guard !s1505 { statesPlace := false } && !s1505 { statesTime := false }
#guard s1505 { signature := .mark } && !s1505 { signature := .none }
#guard !s15052a (date 2025 9 1) true .other { orderInformation := false }
#guard s15052a (date 2025 8 31) true .other { orderInformation := false }
#guard s15052a (date 2026 1 1) false .other { orderInformation := false }

/-! ## 2. Article 17.292: the magistrate's order for emergency protection -/

/-! ### (a), (b): may and shall -/

structure Appearance where
  /-- "At a defendant's appearance before a magistrate after arrest". -/
  appearsAfterArrest : Bool := true
  /-- The offense involves family violence (Fam. Code § 71.004, by (m)(1)). -/
  familyViolence : Bool
  offense : ArrestOffense := .other
  /-- (b)(1): "serious bodily injury to the victim". -/
  seriousBodilyInjury : Bool := false
  /-- (b)(2): "the use or exhibition of a deadly weapon during the commission of
  an assault". -/
  deadlyWeaponInAssault : Bool := false
  /-- (d) -/
  victimPresent : Bool := true
  /-- (d-3): the magistrate was given the information. -/
  informationProvided : Bool := true
  deriving DecidableEq, Repr

/-- (a)(1)-(4): on whose initiative. -/
inductive Requester where
  | ownMotion | victim | guardian | peaceOfficer | stateAttorney | other
  deriving DecidableEq, Repr

/-- (a): "the magistrate may issue an order for emergency protection on the
magistrate's own motion or on the request of" the four. -/
def s17292a (a : Appearance) (r : Requester) : Bool :=
  a.appearsAfterArrest && describedByA a.familyViolence a.offense && r != .other

/-- (b): the magistrate "shall issue" if the arrest is for an offense involving
family violence that "also involves" serious bodily injury to the victim or a
deadly weapon in an assault. No request is asked for. -/
def s17292b (a : Appearance) : Bool :=
  a.appearsAfterArrest && a.familyViolence && (a.seriousBodilyInjury || a.deadlyWeaponInAssault)

inductive Power where
  | shall | may | none
  deriving DecidableEq, Repr

def power (a : Appearance) (r : Requester) : Power :=
  if s17292b a then .shall else if s17292a a r then .may else .none

#guard power { familyViolence := true } .ownMotion == .may
#guard power { familyViolence := true } .other == .none
#guard power { familyViolence := true, seriousBodilyInjury := true } .other == .shall
#guard power { familyViolence := true, deadlyWeaponInAssault := true } .victim == .shall
#guard power { familyViolence := false, offense := .s22_021, seriousBodilyInjury := true } .victim
  == .may
#guard power { familyViolence := false, seriousBodilyInjury := true } .victim == .none
#guard power { familyViolence := true, appearsAfterArrest := false } .victim == .none

/-! ### (c): what the order may prohibit -/

inductive Prohibition where
  /-- (1)(A): "family violence or an assault on the person protected". -/
  | familyViolenceOrAssault
  /-- (1)(B): "an act in furtherance of an offense under Section 20A.02 or 42.072". -/
  | furtherance20A02or42072
  /-- (2)(A): directly, "in a threatening or harassing manner". -/
  | threateningCommunication
  /-- (2)(B): "a threat through any person". -/
  | threatThroughAnother
  /-- (2)(C): "in any manner". -/
  | anyCommunication
  /-- (3)(A): "the residence, place of employment, or business". -/
  | nearHomeWorkOrBusiness
  /-- (3)(B): "the residence, child care facility, or school where a child
  protected under the order resides or attends". -/
  | nearChildPlaces
  /-- (4) -/
  | firearm
  /-- (5): "tracking or monitoring personal property or a motor vehicle". -/
  | tracking
  deriving DecidableEq, Repr

inductive Employer where
  | stateAgency | politicalSubdivision | other
  deriving DecidableEq, Repr

/-- What (c)(4)'s exception asks about the arrested party. -/
structure Employment where
  /-- "a peace officer, as defined by Section 1.07, Penal Code" -/
  peaceOfficer : Bool := false
  activelyEngaged : Bool := false
  sworn : Bool := false
  fullTime : Bool := false
  paid : Bool := false
  employer : Employer := .other
  deriving DecidableEq, Repr

/-- (c)(4): "unless the person is a peace officer ... actively engaged in
employment as a sworn, full-time paid employee of a state agency or political
subdivision". -/
def exemptOfficer (e : Employment) : Bool :=
  e.peaceOfficer && e.activelyEngaged && e.sworn && e.fullTime && e.paid && e.employer != .other

/-- (c)(5) was added for orders entered from this day. -/
def trackingFrom : Day := date 2023 9 1

/-- (c): "The magistrate in the order for emergency protection may prohibit the
arrested party from" each of these, (2)(C) only "if the magistrate finds good
cause". -/
def mayProhibit (entered : Day) (goodCause : Bool) (e : Employment) : Prohibition → Bool
  | .anyCommunication => goodCause
  | .firearm => !exemptOfficer e
  | .tracking => decide (trackingFrom ≤ entered)
  | _ => true

/-- (c)(2)(C): a no-contact prohibition has an exception for contact "through the
party's attorney or a person appointed by the court". -/
def contactReached (throughAttorney throughCourtAppointee : Bool) : Bool :=
  !(throughAttorney || throughCourtAppointee)

/-- (c)(5): tracking is reached only "without the protected person's effective
consent". -/
def trackingReached (effectiveConsent : Bool) : Bool := !effectiveConsent

def cityOfficer : Employment :=
  { peaceOfficer := true, activelyEngaged := true, sworn := true, fullTime := true, paid := true,
    employer := .politicalSubdivision }

#guard !mayProhibit (date 2026 1 1) false cityOfficer .firearm
#guard mayProhibit (date 2026 1 1) false { cityOfficer with fullTime := false } .firearm
#guard mayProhibit (date 2026 1 1) false { cityOfficer with employer := .other } .firearm
#guard !mayProhibit (date 2026 1 1) false {} .anyCommunication
#guard mayProhibit (date 2026 1 1) true {} .anyCommunication
#guard !mayProhibit (date 2023 8 31) true {} .tracking && mayProhibit (date 2023 9 1) true {} .tracking
#guard contactReached false false && !contactReached true false && !contactReached false true
#guard trackingReached false && !trackingReached true

/-! ### (c-1): conditions described by art. 17.49(b) -/

inductive BondCondition where
  | stayAway          -- 17.49(b)(1)
  | gpsDevice         -- 17.49(b)(2)
  | victimReceptor    -- 17.49(b)(3)
  | noTracking        -- 17.49(b)(4)
  deriving DecidableEq, Repr

structure VictimSteps where
  /-- 17.49(c): "an opportunity to provide the magistrate with a list of areas". -/
  offeredList : Bool := false
  /-- 17.49(d): given the information. -/
  informed : Bool := false
  /-- 17.49(b)(3): consents. -/
  consents : Bool := false
  deriving DecidableEq, Repr

/-- (c-1) applies to an order issued "in connection with an offense committed
on or after" this day (H.B. 1506 § 3); an offense was committed before it "if any
element of the offense occurred before that date". -/
def conditionsFrom : Day := date 2009 9 1

/-- (c-1): the magistrate "may impose a condition described by Article 17.49(b)
in the manner provided by that article". `committed` is the day of the offense's
first element. **A choice:** the manner includes art. 17.49(b)'s limit to "a
defendant charged with an offense involving family violence"
(`CaseLaw.conditionsWithoutFamilyViolence`). **A choice:** art. 17.49(b)(4),
added by H.B. 2715, is borrowed only for an offense committed from `trackingFrom`,
following that act's § 8(c) for art. 17.49 and not its § 8(b), which dates
art. 17.292 by the entry of the order (`CaseLaw.borrowedTrackingCondition`). -/
def s17292c1 (committed : Day) (familyViolence : Bool) (v : VictimSteps) (c : BondCondition) :
    Bool :=
  decide (conditionsFrom ≤ committed) && familyViolence &&
    match c with
    | .stayAway => v.offeredList
    | .gpsDevice => true
    | .victimReceptor => v.informed && v.consents
    | .noTracking => decide (trackingFrom ≤ committed)

#guard s17292c1 (date 2026 1 1) true {} .gpsDevice && !s17292c1 (date 2026 1 1) false {} .gpsDevice
#guard !s17292c1 (date 2026 1 1) true {} .stayAway
#guard s17292c1 (date 2026 1 1) true { offeredList := true } .stayAway
#guard !s17292c1 (date 2026 1 1) true { consents := true } .victimReceptor
#guard s17292c1 (date 2026 1 1) true { informed := true, consents := true } .victimReceptor
#guard !s17292c1 (date 2009 8 31) true {} .gpsDevice && s17292c1 (date 2009 9 1) true {} .gpsDevice
#guard !s17292c1 (date 2023 8 31) true {} .noTracking && s17292c1 (date 2023 9 1) true {} .noTracking

/-! ### (d)-(e): the form, the information, the locations -/

/-- (d-1) applies to orders issued from this day (S.B. 48 § 12). -/
def standardFormFrom : Day := date 2024 6 1

/-- (d-1): "The magistrate shall use the standardized order for emergency
protection form". `true`: the duty is met or does not arise. -/
def s17292d1 (issued : Day) (usedForm : Bool) : Bool := !decide (standardFormFrom ≤ issued) || usedForm

/-- (d-2): failure to use the form "does not affect the validity or
enforceability of the order". -/
def s17292d2 (validOtherwise _usedForm : Bool) : Bool := validOtherwise

/-- What (d-3)'s three duties ask of the person arresting or having custody. -/
structure Information where
  /-- "any information regarding the defendant that will aid the magistrate" was
  provided -/
  aboutDefendantProvided : Bool := true
  /-- "[t]o the extent the information is available", about the victim -/
  aboutVictimAvailable : Bool := true
  aboutVictimProvided : Bool := true
  /-- "at a minimum, provide any information described by Section 411.042(b)(6),
  Government Code, available to the person": is any available, and was all that
  is available provided? -/
  minimumAvailable : Bool := true
  minimumProvided : Bool := true
  deriving DecidableEq, Repr

/-- (d-3): the person arresting or having custody "shall provide" each. For a
person arrested from `orderInformationFrom`. `true`: nothing is left undone. (A
failure "does not negate the magistrate's authority or duty":
`presence_and_information_irrelevant`.) -/
def s17292d3 (arrested : Day) (i : Information) : Bool :=
  !decide (orderInformationFrom ≤ arrested) ||
    (i.aboutDefendantProvided && (!i.aboutVictimAvailable || i.aboutVictimProvided) &&
      (!i.minimumAvailable || i.minimumProvided))

/-- (e): the order "shall specifically describe the prohibited locations and the
minimum distances, if any, that the party must maintain, unless the magistrate
determines for the safety of the person or persons protected by the order that
specific descriptions of the locations should be omitted."
**A choice:** what the determination omits is what it names, the "specific
descriptions of the locations"; minimum distances the party must maintain are
still described (`CaseLaw.safetyOmitsDistances`). -/
def s17292e (omitForSafety locationsDescribed anyDistances distancesDescribed : Bool) : Bool :=
  (omitForSafety || locationsDescribed) && (!anyDistances || distancesDescribed)

#guard s17292d1 (date 2024 5 31) false && !s17292d1 (date 2024 6 1) false
#guard s17292d2 true false && s17292d2 true true
#guard !s17292d3 (date 2025 9 1) { aboutVictimProvided := false }
#guard s17292d3 (date 2025 9 1) { aboutVictimAvailable := false, aboutVictimProvided := false }
#guard !s17292d3 (date 2025 9 1) { aboutDefendantProvided := false }
#guard s17292d3 (date 2025 8 31) { aboutDefendantProvided := false }
#guard !s17292d3 (date 2026 1 1) { minimumProvided := false }
#guard s17292d3 (date 2026 1 1) { minimumAvailable := false, minimumProvided := false }
#guard s17292e false true false false && !s17292e false true true false
#guard s17292e true false false false && s17292e true false true true
#guard !s17292e true false true false

/-! ### (f)-(f-2): conflicts with other orders -/

/-- The other order, as (f), (f-1) and (f-2) sort it. -/
inductive OtherOrder where
  /-- (f): an "existing court order", and whether it grants possession of or
  access to a child. -/
  | existing (grantsPossessionOrAccess : Bool)
  /-- (f-1): "subsequently issued under Chapter 85, Subtitle B, Title 4, Family
  Code, or under Title 1 or Title 5, Family Code". -/
  | laterChapter85OrTitle1Or5
  /-- (f-2): subsequently issued under Chapter 83, with whether that court was
  "informed of the existence of the order" and found that it "is superseding" it. -/
  | laterChapter83 (informed supersedingFinding : Bool)
  /-- Any other later order. -/
  | laterOther
  deriving DecidableEq, Repr

inductive Prevails where
  | emergencyOrder
  | otherOrder
  /-- The article states no rule. -/
  | notStated
  deriving DecidableEq, Repr

/-- "To the extent that a condition ... conflicts": which condition prevails. -/
def conflict : OtherOrder → Prevails
  | .existing true => .emergencyOrder
  | .existing false => .notStated
  | .laterChapter85OrTitle1Or5 => .otherOrder
  | .laterChapter83 informed finding => if informed && finding then .otherOrder else .emergencyOrder
  | .laterOther => .notStated

#guard conflict (.existing true) == .emergencyOrder
#guard conflict .laterChapter85OrTitle1Or5 == .otherOrder
#guard conflict (.laterChapter83 true false) == .emergencyOrder
#guard conflict (.laterChapter83 false true) == .emergencyOrder
#guard conflict (.laterChapter83 true true) == .otherOrder

/-! ### (g): the warnings -/

/-- (g): the order "must contain" two statements, "printed in bold-face type or
in capital letters". The first begins "A VIOLATION OF THIS ORDER BY COMMISSION
OF AN ACT PROHIBITED BY THE ORDER"; the second begins "NO PERSON, INCLUDING A
PERSON WHO IS PROTECTED BY THIS ORDER, MAY GIVE PERMISSION". -/
def s17292g (violationStatement permissionStatement boldFaceOrCapitals : Bool) : Bool :=
  violationStatement && permissionStatement && boldFaceOrCapitals

#guard s17292g true true true && !s17292g true false true && !s17292g true true false

/-! ### (h)-(i-1): who is told -/

inductive Residence where
  | inMunicipality | outsideMunicipality
  deriving DecidableEq, Repr

inductive Agency where
  | chiefOfPolice | sheriff
  deriving DecidableEq, Repr

/-- (h): to "the chief of police in the municipality where" the protected person
resides, "or to the sheriff of the county where the person resides, if the
person does not reside in a municipality". -/
def s17292hRecipient : Residence → Agency
  | .inMunicipality => .chiefOfPolice
  | .outsideMunicipality => .sheriff

/-- (h): "not later than the next business day after the date" of issuance. By
(m)(3) a business day is "a day other than a Saturday, Sunday, or state or
national holiday". -/
def sendBy (holiday : Holidays) (issued : Day) : Day := plusBusinessDays holiday issued 1

/-- (h), (h-1): a copy, to the police or sheriff (by the magistrate) or to the
victim (by the clerk), is in time if sent by `sendBy`; it may be delayed "only
if the magistrate or clerk lacks information necessary to ensure service and
enforcement". "As soon as possible" is left to the facts. -/
def s17292hTimely (holiday : Holidays) (issued sent : Day) (lacksInformation : Bool) : Bool :=
  decide (sent ≤ sendBy holiday issued) || lacksInformation

/-- (h): if the victim "is not present when the order is issued", the magistrate
"shall order an appropriate peace officer to make a good faith effort to
notify, within 24 hours". -/
def s17292hMustOrderNotice (a : Appearance) : Bool := !a.victimPresent

/-- The effort, "by calling the victim's residence and place of employment".
**A choice:** the 24 hours run from issuance
(`CaseLaw.twentyFourHoursFrom`). -/
def s17292hEffort (hoursAfterIssuance : Nat) (calledResidence calledEmployment goodFaith : Bool) :
    Bool :=
  decide (hoursAfterIssuance ≤ 24) && calledResidence && calledEmployment && goodFaith

/-- (i): an order that prohibits going to or near a child care facility or school
is sent to it. (i-1) lets the copy under (h) or (i) go electronically. `true`:
the duty is met or does not arise. -/
def s17292i (prohibitsFacilityOrSchool sentToIt : Bool) : Bool := !prohibitsFacilityOrSchool || sentToIt

-- Issued Friday 11 December 2026: the next business day is Monday the 14th.
#guard sendBy noHolidays (date 2026 12 11) == date 2026 12 14
#guard s17292hTimely noHolidays (date 2026 12 11) (date 2026 12 14) false
#guard !s17292hTimely noHolidays (date 2026 12 11) (date 2026 12 15) false
#guard s17292hTimely noHolidays (date 2026 12 11) (date 2026 12 15) true
#guard sendBy (fun d => d == date 2026 12 14) (date 2026 12 11) == date 2026 12 15
#guard s17292hRecipient .outsideMunicipality == .sheriff
#guard s17292hEffort 24 true true true && !s17292hEffort 25 true true true
#guard !s17292hEffort 2 true false true
#guard s17292i false false && !s17292i true false

/-! ### (j): service and how long the order lasts -/

/-- (j): "effective on issuance, and the defendant shall be served a copy of the
order by the magistrate or the magistrate's designee in person or
electronically. The magistrate shall make a separate record of the service". -/
def s17292jService (byMagistrateOrDesignee inPersonOrElectronic separateRecord : Bool) : Bool :=
  byMagistrateOrDesignee && inPersonOrElectronic && separateRecord

/-- Which of (j)'s two terms an order takes. -/
inductive TermGround where
  /-- "issued under Subsection (a) or (b)(1)" -/
  | general
  /-- "issued under Subsection (b)(2)" -/
  | deadlyWeapon
  deriving DecidableEq, Repr

/-- The ground of an order. **A choice:** an arrest that meets (b)(2) takes the
(b)(2) term, although it may meet (a) or (b)(1) too (`CaseLaw.bothGroundsTerm`,
`both_grounds_two_ranges`). -/
def termGround (a : Appearance) : TermGround :=
  if a.familyViolence && a.deadlyWeaponInAssault then .deadlyWeapon else .general

/-- S.B. 2196's longer terms are for orders issued from this day. -/
def longerTermsFrom : Day := date 2025 9 1

/-- S.B. 1275 gave a (b)(2) order its own term, for an order "rendered on or
after" this day. Before it, an order "issued under this article" ran "up to the
61st day but not less than 31 days", whatever the ground. -/
def splitTermsFrom : Day := date 2005 6 17

/-- The fewest and most days after issuance that the order's last day may be:
"up to the 91st day but not less than 61 days", and for (b)(2) "up to the 121st
day but not less than 91 days". Before `longerTermsFrom`: 61st and 31, 91st and
61. Before `splitTermsFrom`: 61st and 31 for every order. -/
def termRange (issued : Day) (g : TermGround) : Nat × Nat :=
  if longerTermsFrom ≤ issued then
    match g with
    | .general => (61, 91)
    | .deadlyWeapon => (91, 121)
  else if splitTermsFrom ≤ issued then
    match g with
    | .general => (31, 61)
    | .deadlyWeapon => (61, 91)
  else (31, 61)

/-- May the order run through `last`? The magistrate chooses within the range;
no weekend rule is applied to the day chosen. -/
def lastDayAllowed (issued : Day) (g : TermGround) (last : Day) : Bool :=
  decide (issued.plus (termRange issued g).1 ≤ last) &&
    decide (last ≤ issued.plus (termRange issued g).2)

/-- (j): "effective on issuance", through its last day. -/
def inEffect (issued last d : Day) : Bool := decide (issued ≤ d) && decide (d ≤ last)

#guard termRange (date 2025 9 1) .general == (61, 91) && termRange (date 2025 8 31) .general == (31, 61)
#guard termRange (date 2026 1 1) .deadlyWeapon == (91, 121)
#guard termRange (date 2005 6 17) .deadlyWeapon == (61, 91)
#guard termRange (date 2005 6 16) .deadlyWeapon == (31, 61)
#guard !lastDayAllowed (date 2005 2 8) .deadlyWeapon (date 2005 5 9)   -- day 90
#guard lastDayAllowed (date 2026 1 1) .general (date 2026 3 3)   -- day 61
#guard !lastDayAllowed (date 2026 1 1) .general (date 2026 3 2)  -- day 60
#guard lastDayAllowed (date 2026 1 1) .general (date 2026 4 2)   -- day 91
#guard !lastDayAllowed (date 2026 1 1) .general (date 2026 4 3)
-- The 61-day order of Villarreal v. State (issued 8 February 2005).
#guard lastDayAllowed (date 2005 2 8) .general (date 2005 4 10)
#guard termGround { familyViolence := true, seriousBodilyInjury := true } == .general
#guard termGround { familyViolence := true, deadlyWeaponInAssault := true } == .deadlyWeapon
#guard inEffect (date 2026 1 1) (date 2026 3 3) (date 2026 1 1)
#guard !inEffect (date 2026 1 1) (date 2026 3 3) (date 2026 3 4)

/-! ### (j), (n): modification -/

/-- (j)(1)-(3): the three findings, all needed. -/
structure Findings where
  /-- (1) "the order as originally issued is unworkable" -/
  unworkable : Bool := true
  /-- (2) the modification "will not place the victim of the offense at greater
  risk" -/
  noGreaterRisk : Bool := true
  /-- (3) it "will not in any way endanger a person protected under the order" -/
  noEndangerment : Bool := true
  deriving DecidableEq, Repr

def Findings.all (f : Findings) : Bool := f.unworkable && f.noGreaterRisk && f.noEndangerment

/-- (j): "After notice to each affected party and a hearing, the issuing court
may modify all or part of an order". -/
def s17292jModify (issuingCourt noticeToEachParty hearing : Bool) (f : Findings) : Bool :=
  issuingCourt && noticeToEachParty && hearing && f.all

structure Reassigned where
  /-- The court "that assumed jurisdiction over the offense". -/
  courtWithOffense : Bool := true
  /-- "On request" (current text). -/
  request : Bool := false
  /-- The former text's "motion, notice, and hearing" for a transfer. -/
  transferMotion : Bool := false
  /-- The former text's "agreement of the parties" to a transfer. -/
  transferAgreed : Bool := false
  /-- Notice to each affected party and a hearing on the modification. -/
  noticeAndHearing : Bool := false
  findings : Findings := {}
  deriving DecidableEq, Repr

/-- H.B. 16's (n) is for orders entered from this day. -/
def requestModificationFrom : Day := date 2025 12 4

/-- (n): "On request, all or part of an order ... may be modified by the court
that assumed jurisdiction over the offense ... The standards under Subsection
(j) are applicable". **A choice:** the "standards" are (j)'s three findings, not
also its notice and hearing (`CaseLaw.requestNeedsNoticeAndHearing`).

Before `requestModificationFrom` the order was first transferred "[o]n motion,
notice, and hearing, or on agreement of the parties", and the criminal court
modified it "in the same manner and under the same standards as the issuing
court". -/
def s17292n (entered : Day) (x : Reassigned) : Bool :=
  x.courtWithOffense && x.findings.all &&
    (if requestModificationFrom ≤ entered then x.request
     else (x.transferMotion || x.transferAgreed) && x.noticeAndHearing)

#guard s17292jModify true true true {} && !s17292jModify true true false {}
#guard !s17292jModify true true true { noGreaterRisk := false }
#guard s17292n (date 2025 12 4) { request := true }
#guard !s17292n (date 2025 12 3) { request := true }
#guard s17292n (date 2025 12 3) { transferAgreed := true, noticeAndHearing := true }
#guard !s17292n (date 2025 12 3) { transferAgreed := true }
#guard !s17292n (date 2026 1 1) { request := true, courtWithOffense := false }

/-! ### (k)-(l): the database and the handgun license -/

/-- (k): "not later than the third business day after the date of receipt of the
copy". -/
def enterBy (holiday : Holidays) (received : Day) : Day := plusBusinessDays holiday received 3

/-- (k), (k-1): the agency may delay "only if the agency lacks information
necessary to ensure service and enforcement". -/
def s17292kTimely (holiday : Holidays) (received entered : Day) (lacksInformation : Bool) : Bool :=
  decide (entered ≤ enterBy holiday received) || lacksInformation

/-- (l): the magistrate "shall suspend a license to carry a handgun ... that is
held by the defendant". `true`: the order must suspend one. -/
def s17292l (defendantHoldsLicense : Bool) : Bool := defendantHoldsLicense

#guard enterBy noHolidays (date 2026 12 11) == date 2026 12 16
#guard s17292kTimely noHolidays (date 2026 12 11) (date 2026 12 16) false
#guard !s17292kTimely noHolidays (date 2026 12 11) (date 2026 12 17) false
#guard s17292l true && !s17292l false

/-! ## 3. Article 18.04: what a search warrant contains -/

/-- (5): how the magistrate's name appears. A signature that is itself clearly
legible is a name "in clearly legible handwriting". -/
inductive NameForm where
  | clearlyLegibleHandwriting | typewritten | neither
  deriving DecidableEq, Repr

/-- What the warrant itself says of "the person, place, or thing to be
searched". -/
inductive OwnDescription where
  /-- it names or describes it "as near as may be" -/
  | asNearAsMayBe
  /-- it says something, but not that much -/
  | lessThanThat
  /-- it names and describes nothing -/
  | blank
  deriving DecidableEq, Repr

structure Warrant where
  issued : Day := date 2026 1 1
  /-- (1): "run in the name of 'The State of Texas'". -/
  runsInNameOfState : Bool := true
  /-- (2): "identify, as near as may be, that which is to be seized". -/
  identifiesWhatIsSeized : Bool := true
  /-- (2): what the warrant itself says. -/
  warrantDescribes : OwnDescription := .asNearAsMayBe
  /-- Whether the affidavit of probable cause on which the warrant issued names
  or describes it "as near as may be"; `none` if it describes nothing to be
  searched. -/
  affidavitDescribesSearched : Option Bool := none
  /-- The affidavit is attached to the warrant or incorporated in it. -/
  affidavitPartOfWarrant : Bool := false
  /-- (3): it commands "any peace officer of the proper county". -/
  commandsPeaceOfficers : Bool := true
  /-- (3): to search "forthwith". -/
  forthwith : Bool := true
  /-- (4) -/
  dated : Bool := true
  /-- (4) -/
  signed : Bool := true
  /-- (5) -/
  magistrateName : NameForm := .typewritten
  deriving DecidableEq, Repr

inductive Requisite where
  | stateName1 | descriptions2 | command3 | datedSigned4 | legibleName5
  deriving DecidableEq, Repr

/-- The description that counts for (2). The description in the probable cause
affidavit "controls the description in the search warrant"
(`CaseLaw.affidavitSuppliesDescription_ruling`). (2) asks that "it", the
warrant, name or describe. **A choice:** a warrant that itself names and
describes nothing gets the affidavit's description only where the affidavit is
attached to or incorporated in it (`CaseLaw.blankWarrantAffidavit`). -/
def searchedDescribed (w : Warrant) : Bool :=
  match w.affidavitDescribesSearched with
  | none => w.warrantDescribes == .asNearAsMayBe
  | some adequate =>
    (w.warrantDescribes != .blank || w.affidavitPartOfWarrant) && adequate

def has (w : Warrant) : Requisite → Bool
  | .stateName1 => w.runsInNameOfState
  | .descriptions2 => w.identifiesWhatIsSeized && searchedDescribed w
  | .command3 => w.commandsPeaceOfficers && w.forthwith
  | .datedSigned4 => w.dated && w.signed
  | .legibleName5 => w.signed && w.magistrateName != .neither

/-- (5) was added for warrants issued from this day. -/
def legibleNameFrom : Day := date 2015 9 1

def requisites (issued : Day) : List Requisite :=
  [.stateName1, .descriptions2, .command3, .datedSigned4] ++
    (if legibleNameFrom ≤ issued then [.legibleName5] else [])

def missing (w : Warrant) : List Requisite := (requisites w.issued).filter fun r => !has w r

/-- "A search warrant issued under this chapter, Chapter 18A, or Chapter 18B
shall be sufficient if it contains the following requisites". A warrant without
the name (5) asks for is defective
(`CaseLaw.lackingLegibleNameDefective_ruling`). -/
def s1804 (w : Warrant) : Bool := (missing w).isEmpty

/-- Does the defect, by itself, shut out the good-faith exception of art.
38.23(b)? No where only (5) is missing (*Arellano*). `none`: not decided by the
text of art. 18.04 or that opinion. -/
def defectAloneBarsGoodFaith (missing : List Requisite) : Option Bool :=
  if missing == [.legibleName5] then some false else none

#guard s1804 {}
#guard missing { runsInNameOfState := false } == [.stateName1]
#guard missing { identifiesWhatIsSeized := false } == [.descriptions2]
#guard missing { forthwith := false } == [.command3]
#guard missing { dated := false } == [.datedSigned4]
#guard missing { magistrateName := .neither } == [.legibleName5]
#guard s1804 { magistrateName := .neither, issued := date 2015 8 31 }
#guard !s1804 { magistrateName := .neither, issued := date 2015 9 1 }
#guard s1804 { warrantDescribes := .lessThanThat, affidavitDescribesSearched := some true }
#guard !s1804 { warrantDescribes := .asNearAsMayBe, affidavitDescribesSearched := some false }
#guard !s1804 { warrantDescribes := .lessThanThat }
#guard !s1804 { warrantDescribes := .blank, affidavitDescribesSearched := some true }
#guard s1804
  { warrantDescribes := .blank, affidavitDescribesSearched := some true,
    affidavitPartOfWarrant := true }
#guard defectAloneBarsGoodFaith (missing { magistrateName := .neither }) == some false
#guard defectAloneBarsGoodFaith [.datedSigned4] == none

/-! ## 4. Article 52.01: courts of inquiry -/

structure Request where
  /-- (a): "a judge of any district court of this state, acting in his capacity
  as magistrate". -/
  districtJudgeAsMagistrate : Bool := true
  /-- (a): "probable cause to believe that an offense has been committed against
  the laws of this state". -/
  probableCause : Bool := true
  /-- (b)(1): "a sworn affidavit". -/
  affidavitSworn : Bool := false
  /-- (b)(1): "stating the substantial facts establishing probable cause that a
  specific offense has been committed". -/
  statesFactsOfSpecificOffense : Bool := false
  enteredInMinutes : Bool := false
  /-- (b)(2): "a copy filed with the district clerk". -/
  copyFiledWithClerk : Bool := false
  deriving DecidableEq, Repr

/-- (a): such a judge "may request" the presiding judge of the administrative
judicial district to appoint a district judge. -/
def s5201a (r : Request) : Bool := r.districtJudgeAsMagistrate && r.probableCause

/-- (b)(1): "Before requesting ... a judge must enter into the minutes of his
court a sworn affidavit". -/
def s5201b1 (r : Request) : Bool :=
  r.affidavitSworn && r.statesFactsOfSpecificOffense && r.enteredInMinutes

inductive RequestDuty where
  /-- He may not yet request, or not at all. -/
  | mayNot
  | must
  deriving DecidableEq, Repr

/-- (b)(2): "After the affidavit has been entered into the minutes of his court
and a copy filed with the district clerk, the judge shall request". **A
choice:** once those steps are done the request is mandatory, although (a) says
"may" (`CaseLaw.mayOrShallRequest`). -/
def requestDuty (r : Request) : RequestDuty :=
  if s5201a r && s5201b1 r && r.copyFiledWithClerk then .must else .mayNot

/-- (b)(2): "The presiding judge shall not name the judge who requests the Court
of Inquiry to preside". Judges are told apart by a number; the one appointed is
"a district judge" (a). -/
def s5201b2Appointee (requester appointee : Nat) (appointeeIsDistrictJudge : Bool) : Bool :=
  appointeeIsDistrictJudge && appointee != requester

/-- (b)(2): the judge appointed "shall issue a written order commencing the Court
of Inquiry and stating its scope". -/
def s5201b2Order (written commences statesScope : Bool) : Bool := written && commences && statesScope

structure Prosecutor where
  /-- (d): the inquiry "pertains to the activities of the district or county
  attorney or to the attorney's office, deputies, or employees". -/
  inquiryIntoOwnOffice : Bool := false
  /-- (d): "or if the attorney is otherwise disqualified". -/
  otherwiseDisqualified : Bool := false
  deriving DecidableEq, Repr

/-- (d): must the judge appoint an attorney pro tem? -/
def proTemRequired (p : Prosecutor) : Bool := p.inquiryIntoOwnOffice || p.otherwiseDisqualified

/-- (d): then "shall appoint one attorney pro tem"; "[i]n any other
circumstance, the judge may appoint" one. -/
def s5201d (p : Prosecutor) (proTemAppointed : Nat) : Bool :=
  !proTemRequired p || proTemAppointed == 1

/-- (c): "The district or county attorney ... shall assist the district judge".
**A choice:** a disqualified attorney does not; the pro tem of (d) assists in his
place (`CaseLaw.disqualifiedAttorneyStillAssists`). -/
def s5201cProsecutorAssists (p : Prosecutor) : Bool := !proTemRequired p

structure Multiple where
  /-- Courts of inquiry commenced that pertain to the activities of the same
  state governmental entity or a public servant of it. -/
  commenced : Nat
  /-- "upon motion of the state governmental entity or public servant" -/
  motionByEntityOrServant : Bool := false
  /-- "made to the presiding judge or judges of the administrative judicial
  region or regions where the Courts of Inquiry have been commenced" -/
  madeToPresidingJudges : Bool := false
  deriving DecidableEq, Repr

/-- (e): must they be transferred "to the presiding administrative judge of
Travis County", who consolidates them and assigns a district judge? -/
def s5201e (m : Multiple) : Bool :=
  decide (1 < m.commenced) && m.motionByEntityOrServant && m.madeToPresidingJudges

def filedRequest : Request :=
  { affidavitSworn := true, statesFactsOfSpecificOffense := true, enteredInMinutes := true,
    copyFiledWithClerk := true }

#guard requestDuty filedRequest == .must
#guard requestDuty { filedRequest with copyFiledWithClerk := false } == .mayNot
#guard requestDuty { filedRequest with enteredInMinutes := false } == .mayNot
#guard requestDuty { filedRequest with probableCause := false } == .mayNot
#guard !s5201b2Appointee 7 7 true && s5201b2Appointee 7 8 true && !s5201b2Appointee 7 8 false
#guard s5201b2Order true true true && !s5201b2Order true true false
#guard s5201d {} 0 && !s5201d { inquiryIntoOwnOffice := true } 0
#guard s5201d { otherwiseDisqualified := true } 1 && !s5201d { otherwiseDisqualified := true } 2
#guard s5201cProsecutorAssists {} && !s5201cProsecutorAssists { inquiryIntoOwnOffice := true }
#guard s5201e ⟨2, true, true⟩ && !s5201e ⟨1, true, true⟩ && !s5201e ⟨2, false, true⟩

/-! ## 5. Article 102.030: the time payment reimbursement fee -/

inductive Appeal where
  | none
  /-- An appeal is pending: no mandate yet. -/
  | pending
  | mandate (issued : Day)
  deriving DecidableEq, Repr

structure TimePayment where
  /-- The day of the offense's first element: an offense "was committed before"
  January 1, 2020 "if any element of the offense occurred before that date". -/
  firstElement : Day
  /-- The conviction, felony or misdemeanor; `none` if there is none (as under
  deferred adjudication). -/
  convicted : Option Grade
  /-- The judgment "assessing the fine, court costs, restitution, or other
  reimbursement fee". -/
  judgment : Day
  appeal : Appeal := .none
  /-- Days on which any part of a fine, court costs or restitution was paid. -/
  payments : List Day := []
  /-- Days on which any part of "another reimbursement fee" was paid. -/
  otherFeePayments : List Day := []
  deriving DecidableEq, Repr

/-- The day the count starts. A pending appeal "stops the clock", and it runs
again from the mandate (`CaseLaw.appealStopsClock_ruling`). -/
def clockStart (t : TimePayment) : Option Day :=
  match t.appeal with
  | .none => some t.judgment
  | .pending => .none
  | .mandate m => some m

/-- "on or after the 31st day after the date" the count starts from. **A
choice:** the day is not moved when the 30th day is a Saturday, Sunday or
holiday, since the article names a day and not a period
(`CaseLaw.lateDayOnWeekend`). -/
def paysLate (t : TimePayment) (days : List Day) : Bool :=
  match clockStart t with
  | some s => days.any fun p => decide (s.plus 31 ≤ p)
  | .none => false

/-- The other reading: Gov't Code § 311.014(b) extends a 30-day grace period that
ends on a closed day. -/
def lateDayRolled (holiday : Holidays) (start : Day) : Day :=
  ((start.plus 30).rollPast fun d => isWeekend d || holiday d).plus 1

/-- § 133.103 of the Local Government Code took effect. -/
def formerFeeFrom : Day := date 2004 1 1

/-- Art. 102.030 governs offenses committed from this day. -/
def article102030From : Day := date 2020 1 1

/-- (a): "A person convicted of an offense shall pay a reimbursement fee of $15
if the person: (1) has been convicted of a felony or misdemeanor; and (2) pays
any part of a fine, court costs, or restitution, or another reimbursement fee,
on or after the 31st day". For an earlier offense, the former fee of $25, which
did not count payment of "another reimbursement fee". `none`: the offense is
older than this file reads.

**A choice:** one fee for the judgment, however many late payments
(`CaseLaw.oneFeePerJudgment`). -/
def fee (t : TimePayment) : Option Cents :=
  if t.firstElement < formerFeeFrom then .none
  else if article102030From ≤ t.firstElement then
    some (if t.convicted.isSome && paysLate t (t.payments ++ t.otherFeePayments) then 15_00 else 0)
  else
    some (if t.convicted.isSome && paysLate t t.payments then 25_00 else 0)

inductive Purpose where
  /-- "improving the collection of outstanding court costs, fines, reimbursement
  fees, or restitution" -/
  | improvingCollection
  /-- "or improving the efficiency of the administration of justice in the county
  or municipality" -/
  | administrationOfJustice
  | other
  deriving DecidableEq, Repr

/-- (b): the treasurer deposits the fees "in a separate account in the general
fund of the county or municipality". -/
def s102030bDeposit (separateAccount generalFund : Bool) : Bool := separateAccount && generalFund

/-- (b): what the account is "to be used for". The county or municipality "shall
prioritize the needs of the judicial officer who collected the fees". -/
def s102030bUse (p : Purpose) (prioritizedCollectingOfficer : Bool) : Bool :=
  p != .other && prioritizedCollectingOfficer

def paid31st : TimePayment :=
  { firstElement := date 2026 1 1, convicted := some .classB, judgment := date 2026 3 1,
    payments := [date 2026 4 1] }

#guard fee paid31st == some 15_00
#guard fee { paid31st with payments := [date 2026 3 31] } == some 0        -- the 30th day
#guard fee { paid31st with payments := [] } == some 0
#guard fee { paid31st with convicted := .none } == some 0
#guard fee { paid31st with payments := [], otherFeePayments := [date 2026 4 1] } == some 15_00
#guard fee { paid31st with firstElement := date 2019 12 31 } == some 25_00
#guard fee { paid31st with
  firstElement := date 2019 12 31, payments := [], otherFeePayments := [date 2026 4 1] } == some 0
#guard fee { paid31st with firstElement := date 2003 12 31 } == .none
#guard fee { paid31st with appeal := .pending } == some 0
#guard fee { paid31st with appeal := .mandate (date 2026 3 15) } == some 0
#guard fee { paid31st with
  appeal := .mandate (date 2026 3 15), payments := [date 2026 4 15] } == some 15_00
#guard s102030bDeposit true true && !s102030bDeposit false true
#guard s102030bUse .improvingCollection true && !s102030bUse .other true

/-! ## 6. Citations, statements and proofs -/

def cites : List (Code × String) :=
  [(.CR, "15.04"), (.CR, "15.05"), (.CR, "15.052"), (.CR, "17.292"), (.CR, "17.49"),
   (.CR, "18.04"), (.CR, "38.23"), (.CR, "52.01"), (.CR, "102.030"), (.PE, "1.07"),
   (.FA, "71.004"), (.GV, "312.011"), (.GV, "311.014")]

#guard citesExist cites

/-- **A description does not stand in for a known name.** -/
theorem known_name_must_be_stated (c : Complaint) (h₁ : c.nameKnown = true)
    (h₂ : c.statesName = false) : s1505 c = false := by
  simp [s1505, s1505_1, h₁, h₂]

/-- **Art. 15.052(b): the missing information does not affect the sufficiency of
the complaint.** -/
theorem order_information_irrelevant (c : Complaint) (b : Bool) :
    sufficientComplaint { c with orderInformation := b } = sufficientComplaint c := rfl

/-- **Where an order is mandatory, the arrest is one (a) describes.** -/
theorem shall_within_may (a : Appearance) (h : s17292b a = true) :
    s17292a a .ownMotion = true := by
  simp only [s17292b, Bool.and_eq_true] at h
  simp [s17292a, describedByA, h.1.1, h.1.2]

/-- **The victim need not be present, and missing information does not take
away the magistrate's authority or duty** ((d), (d-3)). -/
theorem presence_and_information_irrelevant (a : Appearance) (r : Requester) (p i : Bool) :
    power { a with victimPresent := p, informationProvided := i } r = power a r := rfl

/-- **Where both the injury and the weapon grounds are met, (j) gives two
ranges**, which share one day: the 91st. -/
theorem both_grounds_two_ranges (issued last : Day) (hd : longerTermsFrom ≤ issued)
    (h₁ : lastDayAllowed issued .general last = true)
    (h₂ : lastDayAllowed issued .deadlyWeapon last = true) : last = issued.plus 91 := by
  have g : termRange issued .general = (61, 91) := by simp [termRange, hd]
  have w : termRange issued .deadlyWeapon = (91, 121) := by simp [termRange, hd]
  simp only [lastDayAllowed, g, w, Bool.and_eq_true, decide_eq_true_eq, Day.le_def,
    Day.plus] at h₁ h₂
  obtain ⟨n⟩ := last
  simp only [Day.plus, LawCore.Day.mk.injEq] at *
  omega

/-- **Before June 17, 2005 the ground made no difference to the term.** -/
theorem one_term_before_split (issued : Day) (h : issued < splitTermsFrom)
    (g : TermGround) : termRange issued g = (31, 61) := by
  have h₁ : ¬ splitTermsFrom ≤ issued := by
    simp only [Day.le_def, Day.lt_def] at *; omega
  have h₂ : ¬ longerTermsFrom ≤ issued := by
    have : splitTermsFrom.n ≤ longerTermsFrom.n := by decide
    simp only [Day.le_def, Day.lt_def] at *; omega
  simp [termRange, h₁, h₂]

/-- **An earlier order that grants no possession or access is not ranked** by
(f), (f-1) or (f-2). -/
theorem earlier_order_unranked : conflict (.existing false) = .notStated := rfl

/-- **A name with no signature does not satisfy (5).** -/
theorem name_needs_signature (w : Warrant) (h : w.signed = false) : has w .legibleName5 = false := by
  simp [has, h]

/-- **The requesting judge is never named to preside.** -/
theorem requester_never_presides (j : Nat) (d : Bool) : s5201b2Appointee j j d = false := by
  simp [s5201b2Appointee]

/-- **One court of inquiry is never consolidated under (e).** -/
theorem single_inquiry_stays (a b : Bool) : s5201e ⟨1, a, b⟩ = false := by simp [s5201e]

/-- **No payment, no fee**: the article charges one who "pays" late, not one who
has not paid. -/
theorem no_payment_no_fee (t : TimePayment) (h₁ : t.payments = []) (h₂ : t.otherFeePayments = [])
    (h₃ : formerFeeFrom ≤ t.firstElement) : fee t = some 0 := by
  have : ¬ t.firstElement < formerFeeFrom := by
    simp only [Day.le_def, Day.lt_def] at *; omega
  have p : paysLate t [] = false := by
    unfold paysLate; split <;> rfl
  simp [fee, this, h₁, h₂, p]

/-- **A pending appeal leaves no fee to assess.** -/
theorem pending_appeal_no_fee (t : TimePayment) (h : t.appeal = .pending)
    (h' : formerFeeFrom ≤ t.firstElement) : fee t = some 0 := by
  have : ¬ t.firstElement < formerFeeFrom := by
    simp only [Day.le_def, Day.lt_def] at *; omega
  have p : ∀ l, paysLate t l = false := by
    intro l; simp [paysLate, clockStart, h]
  simp [fee, this, p]

/-- **The two readings of the 31st day part on a weekend.** Judgment 2 April
2026: the 30th day is Saturday 2 May. A payment on Monday 4 May is late as the
article counts, and in time if § 311.014(b) carries the period to Monday. -/
theorem roll_over_readings_differ :
    fee { paid31st with judgment := date 2026 4 2, payments := [date 2026 5 4] } = some 15_00 ∧
    date 2026 5 4 < lateDayRolled noHolidays (date 2026 4 2) := by decide

/-! ## 7. Questions only case law can settle -/

namespace CaseLaw

/-- `s1505_3`. -/
def timeAndPlaceParticularity : OpenQuestion where
  sections := [(.CR, "15.05")]
  question := "Must a complaint for an arrest warrant state the time and place of the offense \
    with the particularity an indictment needs?"
  assumed := "No: as definitely as the affiant can (`s1505_3`)."

def timeAndPlaceParticularity_ruling : Ruling timeAndPlaceParticularity where
  citation := "Janecka v. State, 739 S.W.2d 813, 822 (Tex. Crim. App. 1987)"
  opinion := 2467162
  court := .highest
  words := "an affidavit or complaint in support of an arrest warrant need not contain the same \
    particularity required of an indictment."
  holding := "A complaint supporting an arrest warrant states time and place as definitely as \
    the affiant can (art. 15.05(3)) and need not be as particular as an indictment."
  changed := false
  currency := "Art. 15.05 has not been amended since its enactment in 1965."

/-- `searchedDescribed`. -/
def affidavitSuppliesDescription : OpenQuestion where
  sections := [(.CR, "18.04")]
  question := "For art. 18.04(2), does the description of the place to be searched in the \
    probable cause affidavit count, over that in the warrant?"
  assumed := "Yes: where the warrant has a description of its own, or the affidavit is part \
    of the warrant, the affidavit's description controls (`searchedDescribed`)."

def affidavitSuppliesDescription_ruling : Ruling affidavitSuppliesDescription where
  citation := "Madrid v. State, 595 S.W.2d 106, 107 (Tex. Crim. App. [Panel Op.] 1979)"
  opinion := 1511564
  court := .highest
  words := "Concerning the description of the place to be searched, we first note that the \
    description in the probable cause affidavit controls the description in the search warrant."
  holding := "The affidavit's description of the place controls the warrant's; an address \
    listed in the affidavit met art. 18.04(2). The passage does not say on what conditions (such \
    as attachment) the affidavit is read with the warrant."
  changed := false
  currency := "Art. 18.04(2) reads as it did: Acts 2015 (H.B. 644) added (5) and Acts 2017 \
    (H.B. 2931) added chapters 18A and 18B to the opening words."

/-- `s1804`, `defectAloneBarsGoodFaith`. -/
def lackingLegibleNameDefective : OpenQuestion where
  sections := [(.CR, "18.04"), (.CR, "38.23")]
  question := "Art. 18.04 says a warrant \"shall be sufficient if\" it has the requisites. Is a \
    warrant without the legible or typed name of (5) defective, and does that alone shut out \
    the good-faith exception of art. 38.23(b)?"
  assumed := "It is defective; the defect alone does not shut out the exception."

def lackingLegibleNameDefective_ruling : Ruling lackingLegibleNameDefective where
  citation := "State v. Arellano, No. PD-0287-19 (Tex. Crim. App. May 6, 2020)"
  opinion := 4532298
  court := .highest
  words := "While we agree with the court of appeals that pursuant to Code of Criminal Procedure \
    Article 18.04(5), a search warrant lacking a legible magistrate's signature is defective, we \
    further conclude that even with such a defect, a warrant is still a warrant for purposes of \
    Article 38.23(b)."
  holding := "A warrant without a legible magistrate's signature or typed name is defective \
    under art. 18.04(5), but the good-faith exception of art. 38.23(b) may still apply when the \
    officer acted in objective good-faith reliance on a neutral magistrate's finding of probable \
    cause. The court did not decide the effect of lacking requisites (1)-(4)."
  changed := false
  currency := "Art. 18.04(5) has not been amended since the opinion."

/-- `termGround`, `both_grounds_two_ranges`. -/
def bothGroundsTerm : OpenQuestion where
  sections := [(.CR, "17.292")]
  question := "An arrest meets (b)(2) (a deadly weapon in an assault) and also (a) or (b)(1). \
    For an order rendered from June 17, 2005, art. 17.292(j) gives orders under (a) or (b)(1) one range of days and orders under (b)(2) \
    another. Which governs?"
  assumed := "The (b)(2) range (`termGround`)."

theorem bothGroundsTerm_settled : Settled bothGroundsTerm := sorry

/-- `s17292c1`. -/
def conditionsWithoutFamilyViolence : OpenQuestion where
  sections := [(.CR, "17.292"), (.CR, "17.49")]
  question := "May an order under art. 17.292 for an offense that does not involve family \
    violence impose the conditions of art. 17.49(b), which that article allows against a \
    defendant charged with an offense involving family violence?"
  assumed := "No (`s17292c1`)."

theorem conditionsWithoutFamilyViolence_settled : Settled conditionsWithoutFamilyViolence := sorry

/-- `s17292c1`. -/
def borrowedTrackingCondition : OpenQuestion where
  sections := [(.CR, "17.292"), (.CR, "17.49")]
  question := "H.B. 2715 (2023) applies amended art. 17.292 to orders entered from September 1, \
    2023 (§ 8(b)) and amended art. 17.49 to bond in connection with offenses committed from that \
    day (§ 8(c)). May an order entered after it, for an earlier offense, impose art. \
    17.49(b)(4) through (c-1)?"
  assumed := "No: the offense's day governs the borrowed condition (`s17292c1`). The order may \
    still prohibit tracking under (c)(5) (`mayProhibit`)."

theorem borrowedTrackingCondition_settled : Settled borrowedTrackingCondition := sorry

/-- `s17292e`. -/
def safetyOmitsDistances : OpenQuestion where
  sections := [(.CR, "17.292")]
  question := "When the magistrate determines for safety that specific descriptions of the \
    locations should be omitted, may the order also omit the minimum distances?"
  assumed := "No: only the descriptions of the locations are omitted (`s17292e`)."

theorem safetyOmitsDistances_settled : Settled safetyOmitsDistances := sorry

/-- `searchedDescribed`. -/
def blankWarrantAffidavit : OpenQuestion where
  sections := [(.CR, "18.04")]
  question := "Is art. 18.04(2) met where the warrant itself names and describes nothing to be \
    searched and only the probable cause affidavit does? Must the affidavit then be attached to \
    or incorporated in the warrant?"
  assumed := "Only where the affidavit is attached or incorporated (`searchedDescribed`)."

theorem blankWarrantAffidavit_settled : Settled blankWarrantAffidavit := sorry

/-- `s17292hEffort`. -/
def twentyFourHoursFrom : OpenQuestion where
  sections := [(.CR, "17.292")]
  question := "From what moment do the 24 hours of art. 17.292(h) for the effort to notify an \
    absent victim run?"
  assumed := "From issuance of the order (`s17292hEffort`)."

theorem twentyFourHoursFrom_settled : Settled twentyFourHoursFrom := sorry

/-- `s17292n`. -/
def requestNeedsNoticeAndHearing : OpenQuestion where
  sections := [(.CR, "17.292")]
  question := "Art. 17.292(n) applies the \"standards under Subsection (j)\" to the court with \
    the offense. Must it give notice and a hearing before modifying on request?"
  assumed := "Not by (n)'s words: only the three findings are standards (`s17292n`)."

theorem requestNeedsNoticeAndHearing_settled : Settled requestNeedsNoticeAndHearing := sorry

/-- `requestDuty`. -/
def mayOrShallRequest : OpenQuestion where
  sections := [(.CR, "52.01")]
  question := "Art. 52.01(a) says the judge \"may request\" a court of inquiry, (b)(2) that \
    after the affidavit is entered and filed he \"shall request\". May he still decline then?"
  assumed := "No: then he shall (`requestDuty`)."

def mayOrShallRequest_statute : StatuteAnswer mayOrShallRequest where
  citation := "Tex. Code Crim. Proc. art. 52.01(a), (b)(2)"
  code := .CR
  sect := "52.01"
  words := "After the affidavit has been entered into the minutes of his court and a copy filed with \
    the district clerk, the judge shall request the presiding judge"
  holding := "No. Once the affidavit has been entered in the minutes and a copy filed with the district \
    clerk, (b)(2) says the judge 'shall request', and 'shall' imposes a duty (Gov't Code § \
    311.016(2)). The 'may' of (a) still has effect in the judge's choice whether to start the \
    process by entering and filing the affidavit."
  changed := false

/-- `s5201cProsecutorAssists`. -/
def disqualifiedAttorneyStillAssists : OpenQuestion where
  sections := [(.CR, "52.01")]
  question := "Art. 52.01(c) says the district or county attorney \"shall assist\". Does that \
    duty remain when (d) requires an attorney pro tem because he is disqualified?"
  assumed := "No (`s5201cProsecutorAssists`)."

theorem disqualifiedAttorneyStillAssists_settled : Settled disqualifiedAttorneyStillAssists := sorry

/-- `clockStart`. -/
def appealStopsClock : OpenQuestion where
  sections := [(.CR, "102.030")]
  question := "Do the days of art. 102.030(a) run from the judgment while the conviction is on \
    appeal?"
  assumed := "No: an appeal stops the clock until the mandate (`clockStart`)."

def appealStopsClock_ruling : Ruling appealStopsClock where
  citation := "Johnson v. State, Nos. 02-25-00142-CR, 02-25-00144-CR (Tex. App.—Fort Worth \
    Dec. 11, 2025)"
  opinion := 11224760
  court := .appeals
  words := "the pendency of an appeal \"stops the clock\" for purposes of the time-payment fee. \
    Id. Accordingly, if a trial-court clerk assesses a time-payment fee before the issuance of \
    the appellate mandate, such assessment is premature."
  holding := "Following Dulin v. State, 620 S.W.3d 129, 133 (Tex. Crim. App. 2021): a pending \
    appeal suspends the duty to pay, so a fee assessed before the mandate is premature, without \
    prejudice to assessing it if payment is late counted from the mandate."
  changed := false
  currency := "Art. 102.030 was last amended in 2021, before the opinion. Later history of the \
    opinion was not checked."

/-- `paysLate`, `roll_over_readings_differ`. -/
def lateDayOnWeekend : OpenQuestion where
  sections := [(.CR, "102.030"), (.GV, "311.014")]
  question := "When the 30th day after the judgment is a Saturday, Sunday or legal holiday, is a \
    payment on the next business day \"on or after the 31st day\" for the fee, or does Gov't \
    Code § 311.014(b) extend the time?"
  assumed := "The article's day is not moved (`paysLate`)."

theorem lateDayOnWeekend_settled : Settled lateDayOnWeekend := sorry

/-- `fee`. -/
def oneFeePerJudgment : OpenQuestion where
  sections := [(.CR, "102.030")]
  question := "Is the fee of art. 102.030(a) owed once for a judgment, or again for each later \
    payment made on or after the 31st day?"
  assumed := "Once (`fee`)."

theorem oneFeePerJudgment_settled : Settled oneFeePerJudgment := sorry

end CaseLaw

end TxLaw.Rules.CR.WarrantsProtectionOrdersAndCosts
