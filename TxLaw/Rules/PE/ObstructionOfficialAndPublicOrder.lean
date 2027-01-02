import TxLaw.Rules.Core

/-!
# Penal Code §§ 16.02, 38.11, 38.12, 39.03, 42.03: unlawful interception,
prohibited items in a correctional facility, barratry, official oppression,
obstructing a passageway

With the definitions they turn on: Code Crim. Proc. art. 18A.201, Penal Code
§ 38.01 and § 1.07(a)(14), (41), (48).

From the official text as downloaded (current through the 89th Legislature, 2nd
Called Session, 2025).

**Modelled.**
* § 16.02(a)(2)–(3), (b)(1)–(5), (c)(1)–(11), (d)(1)–(2), (e)(1)–(4), (e-1),
  (f) and (g).
* § 38.11(a)–(e), (f)(5)–(6), (g), (g-1), (g-2), (h), (i), (j), (j-1) and (k).
* § 38.12(a)–(i), with § 38.01(8)–(12) ("member of the family",
  "qualified nonprofit organization", "public media", "solicit employment",
  "professional").
* § 39.03(a)–(d), with "public servant" (§ 1.07(a)(41)) and "unlawful"
  (§ 1.07(a)(48)).
* § 42.03(a)–(g).

**Dates and older texts.** Each amending Act below applies only where no element
of the offense occurred before it took effect, so each dated definition takes
`firstElement`, the day of the earliest element.
* § 38.11: H.B. 3464 (89th Leg.) added (g-1) and (g-2) on September 1, 2025;
  before that (g) made every offense under the section a third degree felony.
  S.B. 1179 (88th Leg.), September 1, 2023, added alcoholic beverages to
  (d)(1), added (j-1), and carried (k) to civil commitment facilities.
* § 38.12: H.B. 2733 (89th Leg.), September 1, 2025, added direct messages and
  other electronic communications to (a)(2) and (d)(2). The old (a)(2) said
  "either in person or by telephone".
* § 39.03(d): the felony exception is from S.B. 124 (83rd Leg.), September 1,
  2013.
* § 42.03: H.B. 9 and S.B. 1495 (87th Leg.), September 1, 2021, added the
  grades above Class B and "reckless driving exhibition"; H.B. 1442 (88th
  Leg.), September 1, 2023, added (g).
* § 16.02 was recodified as to its cross-references by H.B. 2931 (85th Leg.);
  no older text is given.

**Not modelled.** The terms § 16.02(a)(1) takes from art. 18A.001 ("intercept",
"interception device", "oral communication", "covert entry" and the rest):
findings. What is an alcoholic beverage, controlled substance, dangerous drug,
deadly weapon, cigarette or tobacco product (§ 38.11(f)(1)–(4)): findings. The
culpable mental state § 6.02 supplies where a subsection states none (§ 38.11,
§ 16.02(d)(2)). § 16.02(h) (repealed). Texts older than those listed above.
Punishment ranges other than § 38.11(g-2) (see `TxLaw.Rules.Core`); the jail
term art. 42A.517 attaches to probation under § 42.03; who bears which burden
on a defense or exception (§§ 2.02–2.04: a defense here is one that applies on
the facts given); suppression of intercepted evidence (Code Crim. Proc. art.
38.23) and civil remedies for interception or barratry.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.PE.ObstructionOfficialAndPublicOrder

/-- An Act that took effect on `effective` reaches an offense only if no element
occurred before that day. -/
def reaches (effective firstElement : Day) : Bool := effective ≤ firstElement

#guard reaches (date 2025 9 1) (date 2025 9 1) && !reaches (date 2025 9 1) (date 2025 8 31)

/-! ## 1. § 16.02: interception of wire, oral, or electronic communications -/

/-! ### (a) Definitions -/

/-- Facts of a situation said to be an "immediate life-threatening situation". -/
structure Situation where
  /-- "a hostage, barricade, or other emergency situation" -/
  emergency : Bool
  /-- "in which a person unlawfully and directly" -/
  unlawfullyAndDirectly : Bool
  /-- (A): "threatens another with death" -/
  threatensDeath : Bool := false
  /-- (B): "exposes another to a substantial risk of serious bodily injury" -/
  substantialRiskOfSeriousInjury : Bool := false
  deriving DecidableEq, Repr

/-- § 16.02(a)(2), Code Crim. Proc. art. 18A.201(1): "a hostage, barricade, or
other emergency situation in which a person unlawfully and directly: (A)
threatens another with death; or (B) exposes another to a substantial risk of
serious bodily injury." -/
def immediateLifeThreatening (s : Situation) : Bool :=
  s.emergency && s.unlawfullyAndDirectly &&
    (s.threatensDeath || s.substantialRiskOfSeriousInjury)

#guard immediateLifeThreatening ⟨true, true, true, false⟩
#guard immediateLifeThreatening ⟨true, true, false, true⟩
#guard !immediateLifeThreatening ⟨true, true, false, false⟩

/-- The head of a law enforcement agency, or the head's designee. -/
inductive AgencyHead where
  /-- "the sheriff of a county with a population of" the number given "or the
  sheriff's designee" -/
  | sheriff (countyPopulation : Nat)
  /-- "the police chief of a police department in a municipality with a
  population of" the number given "or the chief's designee" -/
  | policeChief (cityPopulation : Nat)
  | other
  deriving DecidableEq, Repr

structure UnitMember where
  peaceOfficer : Bool := true
  /-- "as evidenced by the submission of appropriate documentation to the Texas
  Commission on Law Enforcement" -/
  documented : Bool := true
  /-- The least hours of hostage and barricade training received in any year. -/
  hostageHoursEachYear : Nat := 0
  kidnappingHours : Nat := 0
  /-- Is, or is the designee of, which head. -/
  head : AgencyHead := .other
  deriving DecidableEq, Repr

/-- Art. 18A.201(2): a documented peace officer who "(A) receives each year a
minimum of 40 hours of training in hostage and barricade suspect situations; or
(B) has received a minimum of 24 hours of training on kidnapping investigations
and is" the sheriff of a county of 3.3 million or more, the police chief of a
municipality of 500,000 or more, or either one's designee. -/
def speciallyTrained (m : UnitMember) : Bool :=
  m.peaceOfficer && m.documented &&
    (40 ≤ m.hostageHoursEachYear ||
      (24 ≤ m.kidnappingHours &&
        match m.head with
        | .sheriff p => 3_300_000 ≤ p
        | .policeChief p => 500_000 ≤ p
        | .other => false))

#guard speciallyTrained { hostageHoursEachYear := 40 }
#guard !speciallyTrained { hostageHoursEachYear := 39 }
#guard speciallyTrained { kidnappingHours := 24, head := .sheriff 3_300_000 }
#guard !speciallyTrained { kidnappingHours := 24, head := .sheriff 3_299_999 }
#guard speciallyTrained { kidnappingHours := 24, head := .policeChief 500_000 }
#guard !speciallyTrained { hostageHoursEachYear := 40, documented := false }

/-- The frequencies of (a)(3)(E). -/
inductive Allocation where
  /-- "Part 25" of the FCC rules -/
  | part25
  /-- "Subpart D, E, or F of Part 74", and whether the frequency is "exclusively
  allocated to broadcast auxiliary services" -/
  | part74 (exclusivelyBroadcastAuxiliary : Bool)
  /-- "Part 94" -/
  | part94
  | other
  deriving DecidableEq, Repr

structure Radio where
  scrambledOrEncrypted : Bool := false
  /-- Modulation techniques whose essential parameters "have been withheld from
  the public" -/
  parametersWithheld : Bool := false
  /-- "with the intention of preserving the privacy of the communication" -/
  withheldForPrivacy : Bool := false
  onSubcarrier : Bool := false
  overCommonCarrier : Bool := false
  toneOnlyPaging : Bool := false
  allocation : Allocation := .other
  twoWayVoice : Bool := false
  electronicCommunication : Bool := false
  deriving DecidableEq, Repr

/-- (a)(3)(E): on the listed frequencies, "unless, in the case of a
communication transmitted on a frequency allocated under Part 74 that is not
exclusively allocated to broadcast auxiliary services, the communication is a
two-way voice communication by radio". -/
def a3E (r : Radio) : Bool :=
  match r.allocation with
  | .part25 | .part94 => true
  | .part74 exclusive => !(!exclusive && r.twoWayVoice)
  | .other => false

/-- § 16.02(a)(3): "'Readily accessible to the general public' means, with
respect to a radio communication, a communication that is not" any of (A)–(F). -/
def readilyAccessible (r : Radio) : Bool :=
  !(r.scrambledOrEncrypted
    || (r.parametersWithheld && r.withheldForPrivacy)
    || r.onSubcarrier
    || (r.overCommonCarrier && !r.toneOnlyPaging)
    || a3E r
    || r.electronicCommunication)

#guard readilyAccessible {}
#guard !readilyAccessible { scrambledOrEncrypted := true }
#guard !readilyAccessible { overCommonCarrier := true }
#guard readilyAccessible { overCommonCarrier := true, toneOnlyPaging := true }
#guard !readilyAccessible { allocation := .part74 false }
#guard readilyAccessible { allocation := .part74 false, twoWayVoice := true }
#guard !readilyAccessible { allocation := .part74 true, twoWayVoice := true }

/-! ### (b) The offenses -/

/-- "a wire, oral, or electronic communication" -/
inductive Communication where
  | wire | oral | electronic
  deriving DecidableEq, Repr

inductive InterceptAct where
  | intercepts | endeavors | procuresAnother
  deriving DecidableEq, Repr

structure Interception where
  mental : Culpability
  act : InterceptAct
  kind : Communication
  deriving DecidableEq, Repr

/-- (b)(1): "intentionally intercepts, endeavors to intercept, or procures
another person to intercept or endeavor to intercept a wire, oral, or
electronic communication". -/
def b1 (x : Interception) : Bool := x.mental.proves .intentional

#guard b1 ⟨.intentional, .procuresAnother, .oral⟩ && !b1 ⟨.knowing, .intercepts, .oral⟩

/-- A disclosure or use of contents. -/
structure Passing where
  mental : Culpability
  /-- Only tried ("endeavors to"). -/
  endeavoredOnly : Bool := false
  toAnotherPerson : Bool := true
  /-- The information was in fact "obtained through the interception of a wire,
  oral, or electronic communication in violation of this subsection"
  (`CaseLaw.useNeedsViolatingSource`). -/
  obtainedInViolation : Bool := true
  /-- What the person knew of that. -/
  knows : Bool := false
  hasReasonToKnow : Bool := false
  reckless : Bool := false
  deriving DecidableEq, Repr

/-- (b)(2): "intentionally discloses or endeavors to disclose to another person
the contents ... if the person knows or has reason to know the information was
obtained through the interception ... in violation of this subsection".

**A choice:** for (b)(2) and (b)(3) the information must in fact have been so
obtained (`CaseLaw.useNeedsViolatingSource`). -/
def b2 (x : Passing) : Bool :=
  x.mental.proves .intentional && x.toAnotherPerson && x.obtainedInViolation &&
    (x.knows || x.hasReasonToKnow)

/-- (b)(3): "intentionally uses or endeavors to use the contents ... if the
person knows or is reckless about whether the information was obtained through
the interception ... in violation of this subsection". -/
def b3 (x : Passing) : Bool :=
  x.mental.proves .intentional && x.obtainedInViolation && (x.knows || x.reckless)

#guard b2 { mental := .intentional, hasReasonToKnow := true }
#guard !b3 { mental := .intentional, hasReasonToKnow := true }
#guard b3 { mental := .intentional, reckless := true }
#guard !b2 { mental := .intentional, reckless := true }
#guard !b2 { mental := .intentional, knows := true, toAnotherPerson := false }

structure CovertEntry where
  mental : Culpability
  effectsCovertEntry : Bool
  /-- "for the purpose of intercepting wire, oral, or electronic
  communications" -/
  toIntercept : Bool
  courtOrderOrAuthorization : Bool := false
  deriving DecidableEq, Repr

/-- (b)(4): "knowingly or intentionally effects a covert entry for the purpose
of intercepting wire, oral, or electronic communications without court order or
authorization". -/
def b4 (x : CovertEntry) : Bool :=
  x.mental.proves .knowing && x.effectsCovertEntry && x.toIntercept &&
    !x.courtOrderOrAuthorization

#guard b4 { mental := .knowing, effectsCovertEntry := true, toIntercept := true }
#guard !b4 { mental := .knowing, effectsCovertEntry := true, toIntercept := true,
             courtOrderOrAuthorization := true }

structure DeviceUse where
  mental : Culpability
  /-- "uses, endeavors to use, or procures any other person to use or endeavor
  to use" -/
  act : InterceptAct
  interceptionDevice : Bool := true
  toInterceptOral : Bool := true
  /-- (A): "is affixed to, or otherwise transmits a signal through a wire,
  cable, or other connection used in wire communications" -/
  onWireConnection : Bool := false
  /-- (B): "transmits communications by radio" -/
  transmitsByRadio : Bool := false
  /-- (B): "or interferes with the transmission of communications by radio" -/
  interferesWithRadio : Bool := false
  deriving DecidableEq, Repr

/-- (b)(5): intentional use of "any interception device to intercept any oral
communication when the device: (A) is affixed to, or otherwise transmits a
signal through a wire ...; or (B) transmits communications by radio or
interferes with the transmission of communications by radio". -/
def b5 (x : DeviceUse) : Bool :=
  x.mental.proves .intentional && x.interceptionDevice && x.toInterceptOral &&
    (x.onWireConnection || x.transmitsByRadio || x.interferesWithRadio)

#guard b5 { mental := .intentional, act := .intercepts, transmitsByRadio := true }
-- A device with no wire or radio link is not within (b)(5); (b)(1) still reaches the interception.
#guard !b5 { mental := .intentional, act := .intercepts }

/-! ### (c) Affirmative defenses to (b) -/

/-- What the accused did under (b), as far as the defenses of (c) care. -/
inductive Done where
  /-- (b)(1) or (b)(5): intercepting, by device or not. -/
  | interception
  /-- (b)(2) or (b)(3) -/
  | disclosureOrUse
  /-- (b)(4) -/
  | covertEntry
  deriving DecidableEq, Repr

inductive CarrierRole where
  | switchboardOperator
  /-- "an officer, employee, or agent of a communication common carrier" -/
  | carrierPersonnel
  | other
  deriving DecidableEq, Repr

structure CarrierWork where
  role : CarrierRole
  /-- The carrier's "facilities are used in the transmission of" the
  communication. -/
  facilitiesUsed : Bool := true
  kind : Communication := .wire
  normalCourseOfEmployment : Bool := true
  /-- "a necessary incident to the rendition of service or to the protection of
  the rights or property of the carrier" -/
  necessaryIncident : Bool := true
  /-- The interception results from "service observing or random monitoring" -/
  fromObservingOrRandomMonitoring : Bool := false
  /-- used for "mechanical or service quality control checks" -/
  forQualityControl : Bool := false
  deriving DecidableEq, Repr

/-- (c)(1): the switchboard operator or carrier's officer, employee or agent at
work, "unless the interception results from the communication common carrier's
use of service observing or random monitoring for purposes other than
mechanical or service quality control checks".

**A choice:** "whose facilities are used" qualifies the carrier's people, not
the switchboard operator (`CaseLaw.operatorFacilities`). -/
def c1 (w : CarrierWork) : Bool :=
  (w.role == .switchboardOperator || (w.role == .carrierPersonnel && w.facilitiesUsed)) &&
    w.kind != .oral && w.normalCourseOfEmployment && w.necessaryIncident &&
    !(w.fromObservingOrRandomMonitoring && !w.forQualityControl)

#guard c1 { role := .carrierPersonnel }
#guard !c1 { role := .carrierPersonnel, fromObservingOrRandomMonitoring := true }
#guard c1 { role := .carrierPersonnel, fromObservingOrRandomMonitoring := true, forQualityControl := true }
#guard !c1 { role := .carrierPersonnel, kind := .oral }

/-- (c)(2): the carrier's officer, employee or agent "provides information,
facilities, or technical assistance to an investigative or law enforcement
officer who is authorized as provided by this section to intercept". -/
def c2 (carrierPersonnel providesAssistance officerAuthorized : Bool) : Bool :=
  carrierPersonnel && providesAssistance && officerAuthorized

#guard c2 true true true && !c2 true true false

/-- The conditions of (c)(3)(C), on a computer trespasser. -/
structure Trespasser where
  kind : Communication
  /-- Made by a computer trespasser "and transmitted to, through, or from a
  protected computer". -/
  trespasserViaProtectedComputer : Bool
  /-- (i) -/
  acquiredOnlyTrespassers : Bool
  /-- (ii) -/
  ownerConsented : Bool
  /-- (iii): "lawfully engaged in an ongoing criminal investigation" -/
  lawfullyInvestigating : Bool
  /-- (iii): "reasonable suspicion to believe that the contents ... would be
  material to the investigation" -/
  reasonableSuspicionMaterial : Bool
  deriving DecidableEq, Repr

def c3C (t : Trespasser) : Bool :=
  t.kind != .oral && t.trespasserViaProtectedComputer && t.acquiredOnlyTrespassers &&
    t.ownerConsented && t.lawfullyInvestigating && t.reasonableSuspicionMaterial

/-- (c)(3): "a person acting under color of law intercepts" a communication (A)
as a party or with a party's prior consent, (B) under the authority of chapter
18A, or (C) of a computer trespasser on the conditions of (i)–(iii). -/
def c3 (underColorOfLaw actorIsParty priorConsentOfParty underChapter18A : Bool)
    (trespasser : Option Trespasser) : Bool :=
  underColorOfLaw &&
    (actorIsParty || priorConsentOfParty || underChapter18A || trespasser.any c3C)

#guard c3 true false true false none
#guard !c3 false true true true none
#guard c3 true false false false (some ⟨.electronic, true, true, true, true, true⟩)
#guard !c3 true false false false (some ⟨.electronic, true, true, false, true, true⟩)
#guard !c3 true false false false (some ⟨.oral, true, true, true, true, true⟩)

/-- A parent's consent given for a child (*Alameda*,
`CaseLaw.vicariousConsent_ruling`). -/
structure ChildConsent where
  /-- The person consenting is the parent or guardian of a minor who is a party. -/
  guardianOfMinorParty : Bool
  /-- A "good-faith" belief that consenting is in the child's best interest. -/
  goodFaithBelief : Bool
  /-- "objectively reasonable" -/
  objectivelyReasonable : Bool
  deriving DecidableEq, Repr

def ChildConsent.good (c : ChildConsent) : Bool :=
  c.guardianOfMinorParty && c.goodFaithBelief && c.objectivelyReasonable

structure PrivateInterception where
  underColorOfLaw : Bool := false
  /-- (A): "the person is a party to the communication" -/
  isParty : Bool := false
  /-- (B): "one of the parties to the communication has given prior consent" -/
  priorConsentOfParty : Bool := false
  /-- Consent given for a minor party, before the interception. -/
  vicarious : Option ChildConsent := none
  /-- "the communication is intercepted for the purpose of committing an
  unlawful act" -/
  toCommitUnlawfulAct : Bool := false
  deriving DecidableEq, Repr

/-- (c)(4): "a person not acting under color of law intercepts a wire, oral, or
electronic communication, if: (A) the person is a party to the communication;
or (B) one of the parties to the communication has given prior consent to the
interception, unless the communication is intercepted for the purpose of
committing an unlawful act". The "unless" clause is in (B) only. A parent's
vicarious consent for a minor counts, following *Alameda*. -/
def c4 (x : PrivateInterception) : Bool :=
  !x.underColorOfLaw &&
    (x.isParty ||
      ((x.priorConsentOfParty || x.vicarious.any ChildConsent.good) && !x.toCommitUnlawfulAct))

#guard c4 { isParty := true, toCommitUnlawfulAct := true }
#guard c4 { priorConsentOfParty := true }
#guard !c4 { priorConsentOfParty := true, toCommitUnlawfulAct := true }
#guard c4 { vicarious := some ⟨true, true, true⟩ }
#guard !c4 { vicarious := some ⟨true, true, false⟩ }
#guard !c4 {}

/-- The purpose to commit an unlawful act defeats consent, not being a party. -/
theorem party_keeps_defense (x : PrivateInterception)
    (hc : x.underColorOfLaw = false) (hp : x.isParty = true) : c4 x = true := by
  simp [c4, hc, hp]

structure EmergencyIntercept where
  underColorOfLaw : Bool := true
  /-- (A): "oral or written consent for the interception is given by a
  magistrate before the interception" -/
  magistrateConsentBefore : Bool
  /-- (B) -/
  situation : Situation
  /-- (C)(i): member of a unit specially trained to "respond to and deal with
  life-threatening situations" (`speciallyTrained`) -/
  unitMember : Option UnitMember := none
  /-- (C)(ii): member of a unit specially trained to "install interception
  devices" -/
  trainedToInstallDevices : Bool := false
  /-- (D): "the interception ceases immediately on termination of the
  life-threatening situation" -/
  ceasedImmediately : Bool
  deriving DecidableEq, Repr

/-- (c)(5): all of (A), (B), (C) and (D). -/
def c5 (x : EmergencyIntercept) : Bool :=
  x.underColorOfLaw && x.magistrateConsentBefore && immediateLifeThreatening x.situation &&
    (x.unitMember.any speciallyTrained || x.trainedToInstallDevices) && x.ceasedImmediately

#guard c5 { magistrateConsentBefore := true, situation := ⟨true, true, true, false⟩,
            trainedToInstallDevices := true, ceasedImmediately := true }
#guard !c5 { magistrateConsentBefore := false, situation := ⟨true, true, true, false⟩,
             trainedToInstallDevices := true, ceasedImmediately := true }

/-- (c)(6): FCC personnel who "intercepts a communication transmitted by radio
or discloses or uses an intercepted communication in the normal course of
employment and in the discharge of the monitoring responsibilities" of the
Commission. "Transmitted by radio" is said of the interception, not of the
disclosure or use. -/
def c6 (done : Done) (fccPersonnel byRadio normalCourse dischargingMonitoring : Bool) : Bool :=
  fccPersonnel &&
    (match done with
     | .interception => byRadio
     | .disclosureOrUse => true
     | .covertEntry => false) &&
    normalCourse && dischargingMonitoring

#guard c6 .interception true true true true && !c6 .interception true false true true
#guard c6 .disclosureOrUse true false true true

/-- (c)(7): an electronic communication "made through an electronic
communication system that is configured to permit the communication to be
readily accessible to the general public". -/
def c7 (kind : Communication) (systemConfiguredForPublic : Bool) : Bool :=
  kind == .electronic && systemConfiguredForPublic

#guard c7 .electronic true && !c7 .wire true

/-- Who sends the radio communication of (c)(8). -/
inductive RadioSource where
  /-- (A): "by a station for the use of the general public" -/
  | stationForPublic
  /-- (B): "to ships, aircraft, vehicles, or persons in distress" -/
  | toThoseInDistress
  /-- (C): "a governmental, law enforcement, civil defense, private land mobile,
  or public safety communications system"; and whether "transmitted by a law
  enforcement representative to or from a mobile data terminal" -/
  | publicSafetySystem (byLawEnforcementViaMobileDataTerminal : Bool)
  /-- (D): amateur, citizens band, or general mobile radio, on an authorized
  frequency -/
  | amateurCitizensOrGeneralMobile
  /-- (E): "by a marine or aeronautical communications system" -/
  | marineOrAeronautical
  | other
  deriving DecidableEq, Repr

/-- (c)(8): a radio communication from a listed source, "other than a cordless
telephone communication that is transmitted between a cordless telephone
handset and a base unit". In (C) the system must be readily accessible to the
general public (`readilyAccessible`). -/
def c8 (cordlessHandsetToBase : Bool) (source : RadioSource) (r : Radio) : Bool :=
  !cordlessHandsetToBase &&
    match source with
    | .stationForPublic | .toThoseInDistress | .amateurCitizensOrGeneralMobile
    | .marineOrAeronautical => true
    | .publicSafetySystem mdt => readilyAccessible r && !mdt
    | .other => false

#guard c8 false .marineOrAeronautical {}
#guard !c8 true .marineOrAeronautical {}
#guard c8 false (.publicSafetySystem false) {}
#guard !c8 false (.publicSafetySystem true) {}
#guard !c8 false (.publicSafetySystem false) { scrambledOrEncrypted := true }

/-- (c)(9): a wire or electronic communication that "causes harmful
interference to a lawfully operating station or consumer electronic equipment,
to the extent necessary to identify the source of the interference". -/
def c9 (kind : Communication) (causesHarmfulInterference onlyAsNeededToIdentify : Bool) : Bool :=
  kind != .oral && causesHarmfulInterference && onlyAsNeededToIdentify

#guard c9 .wire true true && !c9 .wire true false

/-- (c)(10): "a user of the same frequency intercepts a radio communication made
through a system that uses frequencies monitored by individuals engaged in the
provision or the use of the system, if the communication is not scrambled or
encrypted". -/
def c10 (userOfSameFrequency monitoredSystem : Bool) (r : Radio) : Bool :=
  userOfSameFrequency && monitoredSystem && !r.scrambledOrEncrypted

#guard c10 true true {} && !c10 true true { scrambledOrEncrypted := true }

/-- (c)(11): a provider records the fact that a wire or electronic
communication "was initiated or completed in order to protect" itself, another
provider, or a user "from fraudulent, unlawful, or abusive use of the
service". -/
def c11 (provider recordsOnlyTheFact toProtectAgainstAbuse : Bool) : Bool :=
  provider && recordsOnlyTheFact && toProtectAgainstAbuse

#guard c11 true true true && !c11 true false true

/-- One defense of (c) with the facts it turns on. -/
inductive Defense where
  | carrier (w : CarrierWork)
  | assistance (carrierPersonnel providesAssistance officerAuthorized : Bool)
  | colorOfLaw (underColorOfLaw actorIsParty priorConsent under18A : Bool)
      (trespasser : Option Trespasser)
  | privateParty (x : PrivateInterception)
  | emergency (x : EmergencyIntercept)
  | fcc (personnel byRadio normalCourse monitoring : Bool)
  | publicSystem (kind : Communication) (configuredForPublic : Bool)
  | publicRadio (cordless : Bool) (source : RadioSource) (r : Radio)
  | interference (kind : Communication) (harmful onlyAsNeeded : Bool)
  | sharedFrequency (sameFrequency monitored : Bool) (r : Radio)
  | providerRecord (provider onlyFact protecting : Bool)
  deriving DecidableEq, Repr

/-- Does the defense, on its facts, answer a charge for what was done? (c) is a
defense "to prosecution under Subsection (b)". The text of (c)(3)–(5) and
(c)(7)–(10) speaks of intercepting (and (c)(7) of obtaining access); (c)(1) and
(c)(6) add disclosure and use; (c)(11) is the recording of the fact of a
communication, which may be charged as interception or use. (c)(2), assistance to
an authorized officer, is tied to no act under (b).

**A choice:** (c)(2) therefore answers any charge under (b), a covert entry
included (`CaseLaw.assistanceAndCovertEntry`). -/
def Defense.applies (done : Done) : Defense → Bool
  | .carrier w => done != .covertEntry && c1 w
  | .assistance p a o => c2 p a o
  | .colorOfLaw u p k a t => done == .interception && c3 u p k a t
  | .privateParty x => done == .interception && c4 x
  | .emergency x => done == .interception && c5 x
  | .fcc p r n m => c6 done p r n m
  | .publicSystem k s => done == .interception && c7 k s
  | .publicRadio cl s r => done == .interception && c8 cl s r
  | .interference k h n => done == .interception && c9 k h n
  | .sharedFrequency f m r => done == .interception && c10 f m r
  | .providerRecord p f a => done != .covertEntry && c11 p f a

/-- Liability under (b): the elements of a subdivision are met and no defense
of (c) applies. -/
def liableB (elements : Bool) (done : Done) (defenses : List Defense) : Bool :=
  elements && !defenses.any (Defense.applies done)

#guard liableB (b1 ⟨.intentional, .intercepts, .oral⟩) .interception []
#guard !liableB (b1 ⟨.intentional, .intercepts, .oral⟩) .interception
  [.privateParty { isParty := true }]
-- Being a party answers a charge of interception, not one of covert entry.
#guard liableB true .covertEntry [.privateParty { isParty := true }]

#guard !liableB true .covertEntry [.assistance true true true]

/-- Is this the assistance defense of (c)(2), made out? -/
def Defense.assists : Defense → Bool
  | .assistance p a o => c2 p a o
  | _ => false

/-- Of the defenses of (c), only (c)(2) answers a covert entry under (b)(4), on
the reading of `Defense.applies`. -/
theorem only_assistance_answers_covert_entry (elements : Bool) (ds : List Defense) :
    liableB elements .covertEntry ds = (elements && !ds.any Defense.assists) := by
  have h : Defense.applies .covertEntry = Defense.assists := by
    funext d
    cases d <;> simp [Defense.applies, Defense.assists, c6]
  simp [liableB, h]

/-! ### (d), (e), (e-1): interception devices -/

inductive DeviceAct where
  | manufactures | assembles | possesses | sells
  deriving DecidableEq, Repr

structure DeviceDealing where
  mental : Culpability
  act : DeviceAct
  interceptionDevice : Bool := true
  /-- "knowing or having reason to know that the device is designed primarily
  for nonconsensual interception" -/
  knowsOrShouldKnowDesign : Bool
  /-- and that "the device or a component of the device has been or will be used
  for an unlawful purpose" -/
  knowsOrShouldKnowUnlawfulUse : Bool
  deriving DecidableEq, Repr

/-- (d)(1): "intentionally manufactures, assembles, possesses, or sells an
interception device" with that knowledge of both its design and its unlawful
use. -/
def d1 (x : DeviceDealing) : Bool :=
  x.mental.proves .intentional && x.interceptionDevice && x.knowsOrShouldKnowDesign &&
    x.knowsOrShouldKnowUnlawfulUse

#guard d1 { mental := .intentional, act := .sells, knowsOrShouldKnowDesign := true,
            knowsOrShouldKnowUnlawfulUse := true }
#guard !d1 { mental := .intentional, act := .sells, knowsOrShouldKnowDesign := true,
             knowsOrShouldKnowUnlawfulUse := false }

structure Advertisement where
  /-- Placed "in a newspaper, magazine, handbill, or other publication" -/
  inPublication : Bool := true
  ofInterceptionDevice : Bool := true
  /-- (A) -/
  knowsOrShouldKnowDesign : Bool := false
  /-- (B): "promoting the use of the device for the purpose of nonconsensual
  interception" -/
  promotesNonconsensualUse : Bool := false
  /-- (C): "knowing or having reason to know that the advertisement will promote
  the use of the device" for that purpose -/
  knowsOrShouldKnowWillPromote : Bool := false
  deriving DecidableEq, Repr

/-- (d)(2): "places in a newspaper ... an advertisement of an interception
device" meeting (A), (B) "or" (C).

**A choice:** (B) is applied as written, with no mental state of its own
(`CaseLaw.advertisementMentalState`). -/
def d2 (x : Advertisement) : Bool :=
  x.inPublication && x.ofInterceptionDevice &&
    (x.knowsOrShouldKnowDesign || x.promotesNonconsensualUse || x.knowsOrShouldKnowWillPromote)

#guard d2 { knowsOrShouldKnowDesign := true }
#guard d2 { promotesNonconsensualUse := true }
#guard !d2 {}

/-- Who made, assembled, possessed or sold the device, for (e). -/
inductive DeviceHolder where
  /-- (e)(1): a common carrier or service provider, or its officer, agent,
  employee or contractor, and whether "acting in the normal course of the
  provider's or carrier's business" -/
  | carrierOrProvider (normalCourse : Bool)
  /-- (e)(2): officer, agent or employee of one under contract with, bidding on
  contracts with, or doing business with the United States or Texas, and whether
  "acting in the normal course of the activities of the United States or this
  state" -/
  | governmentContractorStaff (normalCourse : Bool)
  /-- (e)(3): a DPS member, and whether "specifically trained to install" the
  equipment -/
  | dpsMember (trainedToInstall : Bool)
  /-- (e)(4): a member of a local agency, and whether it "has an established
  unit specifically designated to respond to and deal with life-threatening
  situations" -/
  | localAgencyMember (agencyHasUnit : Bool)
  | other
  deriving DecidableEq, Repr

/-- (e): the affirmative defense to (d). It speaks of "manufacture, assembly,
possession, or sale" of a device "designed primarily for the purpose of
nonconsensual interception", not of advertising one. -/
def eDefense (h : DeviceHolder) : Bool :=
  match h with
  | .carrierOrProvider n | .governmentContractorStaff n => n
  | .dpsMember t => t
  | .localAgencyMember u => u
  | .other => false

#guard eDefense (.dpsMember true) && !eDefense (.dpsMember false) && !eDefense .other

/-- Liability under (d)(1). (e-1): "It is a defense to prosecution under
Subsection (d)(1) that the interception device is possessed by a person
authorized to possess the device under Section 500.008, Government Code, or
Section 242.103, Human Resources Code."

**A choice:** (e-1) answers the charge whichever act is alleged, when the
possessor is so authorized (`CaseLaw.authorizedPossessorAnyAct`). -/
def liableD1 (x : DeviceDealing) (h : DeviceHolder) (possessorAuthorized : Bool) : Bool :=
  d1 x && !eDefense h && !possessorAuthorized

/-- Liability under (d)(2): neither (e) nor (e-1) reaches advertising. -/
def liableD2 (x : Advertisement) : Bool := d2 x

#guard !liableD1 { mental := .intentional, act := .possesses, knowsOrShouldKnowDesign := true,
                   knowsOrShouldKnowUnlawfulUse := true } .other true
#guard liableD1 { mental := .intentional, act := .possesses, knowsOrShouldKnowDesign := true,
                  knowsOrShouldKnowUnlawfulUse := true } .other false

/-! ### (g) Obstructing an authorized interception, and (f) the grades -/

inductive Hindrance where
  | obstructs | impedes | prevents | givesNotice | attemptsNotice
  deriving DecidableEq, Repr

/-- (g): "knowing that a government attorney or an investigative or law
enforcement officer has been authorized or has applied for authorization to
intercept ... the person obstructs, impedes, prevents, gives notice to another
of, or attempts to give notice to another of the interception." -/
def s16_02_g (knowsAuthorized knowsApplied : Bool) (act : Option Hindrance) : Bool :=
  (knowsAuthorized || knowsApplied) && act.isSome

#guard s16_02_g false true (some .givesNotice) && !s16_02_g false false (some .obstructs)

inductive Subsection16_02 where
  | b | d | g
  deriving DecidableEq, Repr

/-- (f): "a felony of the second degree, unless the offense is committed under
Subsection (d) or (g), in which event the offense is a state jail felony." -/
def grade16_02 : Subsection16_02 → Grade
  | .b => .second
  | .d | .g => .stateJail

example : grade16_02 .b = .second ∧ grade16_02 .d = .stateJail ∧ grade16_02 .g = .stateJail :=
  ⟨rfl, rfl, rfl⟩

/-! ## 2. § 38.11: prohibited substances and items -/

/-! ### (f) The places and things -/

inductive Facility where
  /-- § 1.07(a)(14)(A): "a municipal or county jail", and whether "regulated by
  the Commission on Jail Standards" -/
  | jail (regulatedByJailStandards : Bool)
  /-- § 1.07(a)(14)(B): run by the Texas Department of Criminal Justice -/
  | tdcj
  /-- § 1.07(a)(14)(C): run under contract with a division of the department -/
  | tdcjContract
  /-- Family Code § 51.02: a secure correctional or secure detention facility -/
  | secureJuvenile
  /-- § 1.07(a)(14)(D): a community corrections facility, which § 38.11(f)(6)
  leaves out -/
  | communityCorrections
  | civilCommitment
  | other
  deriving DecidableEq, Repr

/-- (f)(6): "any place described by Section 1.07(a)(14)(A), (B), or (C); or ...
a secure correctional facility or secure detention facility". -/
def Facility.correctional : Facility → Bool
  | .jail _ | .tdcj | .tdcjContract | .secureJuvenile => true
  | .communityCorrections | .civilCommitment | .other => false

/-- "a correctional facility or civil commitment facility" -/
def Facility.covered (f : Facility) : Bool := f.correctional || f == .civilCommitment

#guard Facility.tdcj.correctional && !Facility.communityCorrections.correctional
#guard Facility.civilCommitment.covered && !Facility.communityCorrections.covered

/-- What is said to be a component of a wireless device. -/
inductive Part where
  /-- "a subscriber identity module card or functionally equivalent portable
  memory chip" -/
  | simOrMemoryChip
  | batteryOrCharger
  /-- minutes purchased or contracted for -/
  | minutes
  /-- anything else, and whether "necessary for the current, ongoing, or future
  operation" of the device -/
  | otherPart (necessaryForOperation : Bool)
  deriving DecidableEq, Repr

/-- (f)(5): "any item necessary for the current, ongoing, or future operation of
a cellular telephone or other wireless communications device, including" a SIM
card or memory chip, a battery or charger, and minutes. -/
def isComponent : Part → Bool
  | .simOrMemoryChip | .batteryOrCharger | .minutes => true
  | .otherPart necessary => necessary

#guard isComponent .minutes && !isComponent (.otherPart false)

inductive Item where
  | alcoholicBeverage
  | controlledSubstance
  | dangerousDrug
  | deadlyWeapon
  | wirelessDevice
  | part (p : Part)
  | money
  | cigarette
  | tobaccoProduct
  | other
  deriving DecidableEq, Repr

/-- "a controlled substance or dangerous drug" -/
def Item.drug : Item → Bool
  | .controlledSubstance | .dangerousDrug => true
  | _ => false

/-- "an alcoholic beverage, controlled substance, or dangerous drug" -/
def Item.alcoholOrDrug (i : Item) : Bool := i == .alcoholicBeverage || i.drug

/-- "a cellular telephone or other wireless communications device or a component
of one of those devices" -/
def Item.phoneOrComponent : Item → Bool
  | .wirelessDevice => true
  | .part p => isComponent p
  | _ => false

/-! ### (a) Providing -/

/-- The person the item is for. The statute uses both "in the custody of" and
"confined in". -/
structure Recipient where
  inCustodyOfCorrectional : Bool := false
  confinedInCorrectional : Bool := false
  residingInCivilCommitment : Bool := false
  /-- The facility that holds the person. -/
  facility : Facility := .other
  deriving DecidableEq, Repr

/-- A sheriff's or jail administrator's rule on cigarettes and tobacco. -/
structure JailRule where
  /-- (A) "prohibits the possession" -/
  prohibitsPossession : Bool := false
  /-- (B)(i) restricts possession -/
  restrictsPossession : Bool := false
  /-- (B)(ii) restricts "the manner in which" it may be provided -/
  restrictsManner : Bool := false
  deriving DecidableEq, Repr

def JailRule.qualifies (r : JailRule) : Bool :=
  r.prohibitsPossession || r.restrictsPossession || r.restrictsManner

structure Providing where
  /-- "provides, or possesses with the intent to provide" -/
  provides : Bool := false
  possessesWithIntent : Bool := false
  item : Item
  recipient : Recipient
  /-- "on the prescription of a practitioner" -/
  onPrescription : Bool := false
  /-- A jail rule that providing this "violates", if any. -/
  ruleViolated : Option JailRule := none
  deriving DecidableEq, Repr

def Providing.act (x : Providing) : Bool := x.provides || x.possessesWithIntent

/-- (a)(1): alcohol or drugs to a person in the custody of a correctional
facility or residing in a civil commitment facility, "except on the
prescription of a practitioner". -/
def a1 (x : Providing) : Bool :=
  x.act && x.item.alcoholOrDrug &&
    (x.recipient.inCustodyOfCorrectional || x.recipient.residingInCivilCommitment) &&
    !x.onPrescription

/-- (a)(2): a deadly weapon to such a person. -/
def a2 (x : Providing) : Bool :=
  x.act && x.item == .deadlyWeapon &&
    (x.recipient.inCustodyOfCorrectional || x.recipient.residingInCivilCommitment)

/-- (a)(3): a wireless device or component "to a person in the custody of a
correctional facility". Civil commitment is not named here. -/
def a3 (x : Providing) : Bool :=
  x.act && x.item.phoneOrComponent && x.recipient.inCustodyOfCorrectional

/-- (a)(4): "money to a person confined in a correctional facility". -/
def a4 (x : Providing) : Bool :=
  x.act && x.item == .money && x.recipient.confinedInCorrectional

/-- (a)(5): a cigarette or tobacco product to a person confined in a
correctional facility, but in a local jail regulated by the Commission on Jail
Standards only if it "violates a rule or regulation" of the kind in (A) or
(B). -/
def a5 (x : Providing) : Bool :=
  x.act && (x.item == .cigarette || x.item == .tobaccoProduct) &&
    x.recipient.confinedInCorrectional &&
    (x.recipient.facility != .jail true || x.ruleViolated.any JailRule.qualifies)

def inmate : Recipient :=
  { inCustodyOfCorrectional := true, confinedInCorrectional := true, facility := .tdcj }

def jailInmate : Recipient := { inmate with facility := .jail true }

def committee : Recipient := { residingInCivilCommitment := true, facility := .civilCommitment }

#guard a1 { provides := true, item := .alcoholicBeverage, recipient := inmate }
#guard !a1 { provides := true, item := .controlledSubstance, recipient := inmate, onPrescription := true }
#guard a2 { possessesWithIntent := true, item := .deadlyWeapon, recipient := committee }
#guard a3 { provides := true, item := .part .batteryOrCharger, recipient := inmate }
#guard !a3 { provides := true, item := .wirelessDevice, recipient := committee }
#guard a4 { possessesWithIntent := true, item := .money, recipient := inmate }
#guard a5 { provides := true, item := .cigarette, recipient := inmate }
#guard !a5 { provides := true, item := .cigarette, recipient := jailInmate }
#guard a5 { provides := true, item := .cigarette, recipient := jailInmate,
            ruleViolated := some { restrictsManner := true } }

/-! ### (b)–(d): taking in and possessing -/

/-- Where the person was. -/
structure Spot where
  facility : Facility
  /-- "in" the facility -/
  inside : Bool := false
  /-- "on property owned, used, or controlled by" the facility -/
  onProperty : Bool := false
  deriving DecidableEq, Repr

/-- (b): "takes an alcoholic beverage, controlled substance, or dangerous drug
into a correctional facility or civil commitment facility". -/
def s38_11_b (takes : Bool) (item : Item) (s : Spot) : Bool :=
  takes && item.alcoholOrDrug && s.facility.covered && s.inside

/-- (c): "takes a controlled substance or dangerous drug on property owned,
used, or controlled by" either kind of facility. Alcohol is not named. -/
def s38_11_c (takes : Bool) (item : Item) (s : Spot) : Bool :=
  takes && item.drug && s.facility.covered && s.onProperty

/-- (d)(1): possesses alcohol or drugs "while in" such a facility "or on
property owned, used, or controlled by" one. Alcoholic beverages are in this
subdivision only from September 1, 2023. -/
def s38_11_d1 (firstElement : Day) (possesses : Bool) (item : Item) (s : Spot) : Bool :=
  possesses && (item.drug || (item == .alcoholicBeverage && reaches (date 2023 9 1) firstElement)) &&
    s.facility.covered && (s.inside || s.onProperty)

/-- (d)(2): "possesses a deadly weapon while in" either kind of facility. The
property outside is not named. -/
def s38_11_d2 (possesses : Bool) (item : Item) (s : Spot) : Bool :=
  possesses && item == .deadlyWeapon && s.facility.covered && s.inside

def inPrison : Spot := { facility := .tdcj, inside := true }

def prisonLot : Spot := { facility := .tdcj, onProperty := true }

#guard s38_11_b true .alcoholicBeverage inPrison
#guard !s38_11_c true .alcoholicBeverage prisonLot
#guard s38_11_c true .dangerousDrug prisonLot
#guard s38_11_d1 (date 2024 1 1) true .alcoholicBeverage prisonLot
#guard !s38_11_d1 (date 2023 8 31) true .alcoholicBeverage prisonLot
#guard s38_11_d1 (date 2023 8 31) true .controlledSubstance prisonLot
#guard s38_11_d2 true .deadlyWeapon inPrison && !s38_11_d2 true .deadlyWeapon prisonLot

/-! ### (e) and (i): affirmative defenses -/

/-- (e), first sentence, a defense to (b), (c) and (d)(1): possession "pursuant
to a prescription issued by a practitioner or while delivering" the thing "to a
warehouse, pharmacy, or practitioner on property owned, used, or controlled
by" the facility. -/
def eDrug (pursuantToPrescription deliveringToWarehousePharmacyOrPractitioner : Bool) : Bool :=
  pursuantToPrescription || deliveringToWarehousePharmacyOrPractitioner

/-- (e), second sentence, a defense to (d)(2): the possessor "is a peace officer
or is an officer or employee of the ... facility who is authorized to possess
the deadly weapon while on duty or traveling to or from the person's place of
assignment". -/
def eWeapon (peaceOfficer officerOrEmployeeOfFacility authorizedOnDutyOrTravel : Bool) : Bool :=
  peaceOfficer || (officerOrEmployeeOfFacility && authorizedOnDutyOrTravel)

#guard eDrug false true && !eDrug false false
#guard eWeapon true false false && !eWeapon false true false && eWeapon false true true

/-- Amounts of alcoholic beverage are in hundredths of an ounce. -/
structure Sacrament where
  /-- (i)(1): clergy whose ordaining authority includes a rite "requiring the
  presence or consumption of an alcoholic beverage" -/
  authorizedClergy : Bool
  facility : Facility
  broughtIn : Nat
  consumedByActor : Nat
  takenOut : Nat
  deriving DecidableEq, Repr

/-- (i), a defense to (b): such a member of the clergy who "takes four ounces or
less of an alcoholic beverage into a correctional facility and personally
consumes all of the alcoholic beverage or departs from the facility with any
portion of the beverage not consumed". A civil commitment facility is not
named.

**A choice:** "any portion of the beverage not consumed" is read as whatever was
not consumed, so that none is left behind (`CaseLaw.portionLeftBehind`). -/
def iDefense (x : Sacrament) : Bool :=
  x.authorizedClergy && x.facility.correctional && x.broughtIn ≤ 400 &&
    x.consumedByActor + x.takenOut == x.broughtIn

#guard iDefense ⟨true, .tdcj, 400, 150, 250⟩
#guard !iDefense ⟨true, .tdcj, 401, 401, 0⟩
#guard !iDefense ⟨true, .tdcj, 200, 100, 0⟩
#guard !iDefense ⟨true, .civilCommitment, 200, 200, 0⟩

/-- The other reading of (i)(2): departing with some of what was not consumed is
enough. -/
def iDefenseSomePortion (x : Sacrament) : Bool :=
  x.authorizedClergy && x.facility.correctional && x.broughtIn ≤ 400 &&
    (x.consumedByActor == x.broughtIn || 0 < x.takenOut)

-- A quarter drunk, a quarter carried out, half left inside.
#guard !iDefense ⟨true, .tdcj, 200, 50, 50⟩ && iDefenseSomePortion ⟨true, .tdcj, 200, 50, 50⟩

/-! ### (j), (j-1), (k) -/

/-- (j): "while confined in a correctional facility, possesses" a wireless
device or component. -/
def s38_11_j (confinedInCorrectional possesses : Bool) (item : Item) : Bool :=
  confinedInCorrectional && possesses && item.phoneOrComponent

/-- (j-1): the same "while residing in a civil commitment facility ... unless
the device or component is authorized by the Texas Civil Commitment Office".
Added September 1, 2023. -/
def s38_11_j1 (firstElement : Day) (residing possesses : Bool) (item : Item)
    (authorized : Bool) : Bool :=
  reaches (date 2023 9 1) firstElement && residing && possesses && item.phoneOrComponent &&
    !authorized

/-- The three acts of (k)(1)–(3). -/
inductive Facilitation where
  /-- (1): "acquires" a device or component "to be delivered" to the person -/
  | acquiresForDelivery
  /-- (2): "provides" one "to another person for delivery" -/
  | providesToIntermediary
  /-- (3): "makes a payment to a communication common carrier ... or to any
  communication service" -/
  | paysCarrier
  deriving DecidableEq, Repr

/-- (k): "with the intent to provide to or make" a device or component
"available for use by a person in the custody of a correctional facility or
residing in a civil commitment facility". Civil commitment from September 1,
2023. -/
def s38_11_k (firstElement : Day) (intentToProvide : Bool) (r : Recipient) (act : Facilitation)
    (item : Item) : Bool :=
  intentToProvide &&
    (r.inCustodyOfCorrectional ||
      (r.residingInCivilCommitment && reaches (date 2023 9 1) firstElement)) &&
    match act with
    | .acquiresForDelivery | .providesToIntermediary => item.phoneOrComponent
    | .paysCarrier => true

#guard s38_11_j true true (.part .simOrMemoryChip)
#guard !s38_11_j1 (date 2024 1 1) true true .wirelessDevice true
#guard s38_11_k (date 2024 1 1) true committee .paysCarrier .other
#guard !s38_11_k (date 2023 8 31) true committee .paysCarrier .other

/-! ### (g), (g-1), (g-2), (h): grades -/

inductive Sub38_11 where
  | a1 | a2 | a3 | a4 | a5 | b | c | d1 | d2 | j | j1 | k
  deriving DecidableEq, Repr

/-- "an offense under Subsection (a)(1), (b), or (c)" -/
def Sub38_11.enhanceable : Sub38_11 → Bool
  | .a1 | .b | .c => true
  | _ => false

structure Circumstances where
  /-- "committed with respect to a correctional facility" -/
  correctional : Bool
  /-- "the actor is employed by the correctional facility" -/
  actorEmployed : Bool := false
  /-- The thing "that is the subject of the offense". -/
  item : Item := .other
  /-- Its ingestion, inhalation, injection or other administration "causes the
  death of a person in the custody of the correctional facility". -/
  causedDeathInCustody : Bool := false
  deriving DecidableEq, Repr

/-- (g-2): (a)(1), (b) or (c) with respect to a correctional facility, by its
employee, where the controlled substance or dangerous drug causes the death of a
person in custody. -/
def g2 (firstElement : Day) (s : Sub38_11) (c : Circumstances) : Bool :=
  reaches (date 2025 9 1) firstElement && s.enhanceable && c.correctional && c.actorEmployed &&
    c.item.drug && c.causedDeathInCustody

/-- (g-1): (a)(1), (b) or (c) with respect to a correctional facility, by its
employee, "Except as otherwise provided by Subsection (g-2)". -/
def g1 (firstElement : Day) (s : Sub38_11) (c : Circumstances) : Bool :=
  reaches (date 2025 9 1) firstElement && s.enhanceable && c.correctional && c.actorEmployed &&
    !g2 firstElement s c

/-- (g), "Except as otherwise provided by Subsections (g-1) and (g-2), an
offense under this section is a felony of the third degree", with those two. -/
def grade38_11 (firstElement : Day) (s : Sub38_11) (c : Circumstances) : Grade :=
  if g2 firstElement s c then .first
  else if g1 firstElement s c then .second
  else .third

/-- The least term and largest fine under (g-2): "for life or for a term of not
more than 99 years or less than 15 years, and a fine not to exceed
$250,000". Both differ from § 12.32 (`minConfinement`, `maxFine`). -/
def g2MinYears : Nat := 15
def g2MaxFine : Cents := 250_000_00

#guard g2MinYears = 15 && g2MaxFine = 25_000_000
#guard minConfinement .first = .years 5 && maxFine .first = 10_000

def deathByDrug : Circumstances :=
  { correctional := true, actorEmployed := true, item := .controlledSubstance,
    causedDeathInCustody := true }

#guard grade38_11 (date 2026 1 1) .b deathByDrug = .first
#guard grade38_11 (date 2026 1 1) .b { deathByDrug with causedDeathInCustody := false } = .second
#guard grade38_11 (date 2026 1 1) .a1 { deathByDrug with item := .alcoholicBeverage } = .second
#guard grade38_11 (date 2026 1 1) .d1 deathByDrug = .third
#guard grade38_11 (date 2025 8 31) .b deathByDrug = .third

/-- Before September 1, 2025, every offense under § 38.11 was third degree. -/
theorem grade_before_2025 (d : Day) (s : Sub38_11) (c : Circumstances)
    (h : reaches (date 2025 9 1) d = false) : grade38_11 d s c = .third := by
  simp [grade38_11, g1, g2, h]

/-- No offense under § 38.11 is below third degree. -/
theorem grade38_11_at_least_third (d : Day) (s : Sub38_11) (c : Circumstances) :
    Grade.third ≤ grade38_11 d s c := by
  unfold grade38_11
  split
  · decide
  · split <;> decide

/-- § 15.01(d)'s "one category lower" for the grades at issue here. -/
def oneCategoryLower : Grade → Grade
  | .first => .second
  | .second => .third
  | .third => .stateJail
  | .stateJail => .classA
  | g => g

/-- (h): "Notwithstanding Section 15.01(d)", criminal attempt to commit an
offense under (a), (b) or (c) "is a felony of the third degree". Attempts at
(d), (j), (j-1) and (k) are left to § 15.01(d). -/
def attemptGrade38_11 (firstElement : Day) (s : Sub38_11) (c : Circumstances) : Grade :=
  match s with
  | .a1 | .a2 | .a3 | .a4 | .a5 | .b | .c => .third
  | .d1 | .d2 | .j | .j1 | .k => oneCategoryLower (grade38_11 firstElement s c)

#guard attemptGrade38_11 (date 2026 1 1) .a4 { correctional := true } = .third
#guard attemptGrade38_11 (date 2026 1 1) .b deathByDrug = .third
#guard attemptGrade38_11 (date 2026 1 1) .d2 { correctional := true } = .stateJail

/-! ## 3. § 38.12: barratry and solicitation of professional employment -/

/-! ### § 38.01: terms -/

/-- § 38.01(12): "an attorney, chiropractor, physician, surgeon, private
investigator, or any other person licensed, certified, or registered by a state
agency that regulates a health care profession". -/
inductive Profession where
  | attorney | chiropractor | physician | surgeon | privateInvestigator
  | healthCareLicensee
  | other
  deriving DecidableEq, Repr

def isProfessional (p : Profession) : Bool := p != .other

#guard isProfessional .privateInvestigator && !isProfessional .other

/-- § 38.01(8): "anyone related within the third degree of consanguinity or
affinity". `degree` is `none` for one not related. -/
def isFamilyMember (degree : Option Nat) : Bool := degree.any (· ≤ 3)

#guard isFamilyMember (some 3) && !isFamilyMember (some 4) && !isFamilyMember none

structure Nonprofit where
  /-- (A): legal services or legal education are a primary purpose -/
  primaryPurposeIncludesLegal : Bool
  /-- (B): legal services work "is incidental and reasonably related to the
  primary purposes" -/
  legalWorkIncidental : Bool
  /-- (C) -/
  profitsFromLawyersServices : Bool
  /-- (D): the person served, "and not the organization, is recognized as the
  client" -/
  personServedIsClient : Bool
  deriving DecidableEq, Repr

/-- § 38.01(9): a nonprofit meeting all four conditions. -/
def isQualifiedNonprofit (n : Nonprofit) : Bool :=
  !n.primaryPurposeIncludesLegal && n.legalWorkIncidental && !n.profitsFromLawyersServices &&
    n.personServedIsClient

#guard isQualifiedNonprofit ⟨false, true, false, true⟩
#guard !isQualifiedNonprofit ⟨false, true, true, true⟩

inductive Medium where
  | directory | newspaperOrPeriodical | billboardOrSign | broadcast | dialUpRecording
  /-- a written communication, and whether § 38.12(d) prohibits it -/
  | written (prohibitedBy38_12d : Bool)
  | notPublicMedia
  deriving DecidableEq, Repr

/-- § 38.01(10): "public media". -/
def isPublicMedia : Medium → Bool
  | .directory | .newspaperOrPeriodical | .billboardOrSign | .broadcast | .dialUpRecording => true
  | .written prohibited => !prohibited
  | .notPublicMedia => false

#guard isPublicMedia (.written false) && !isPublicMedia (.written true)

inductive Channel where
  | inPerson | telephone
  /-- "through a direct message on a social media platform" -/
  | socialDirectMessage
  /-- "by another electronic communication" -/
  | otherElectronic
  | writing
  deriving DecidableEq, Repr

def Channel.inPersonOrTelephone (c : Channel) : Bool := c == .inPerson || c == .telephone

/-- A communication about professional employment. -/
structure Approach where
  channel : Channel
  /-- "with a prospective client or a member of the prospective client's
  family" -/
  toClientOrFamily : Bool := true
  /-- "concerning professional employment within the scope of" the license,
  arising out of a particular occurrence or an existing problem -/
  concernsEmployment : Bool := true
  /-- "for the purpose of providing professional services to the prospective
  client" -/
  toProvideServices : Bool := true
  /-- The recipient "or anyone acting on that person's behalf has requested the
  communication" -/
  requested : Bool := false
  initiatedByRecipientsFamily : Bool := false
  priorProfessionalRelationship : Bool := false
  /-- By an attorney for a qualified nonprofit with its members, to educate
  them -/
  nonprofitMemberEducation : Bool := false
  /-- "an advertisement by a professional through public media" -/
  advertisementIn : Option Medium := none
  deriving DecidableEq, Repr

/-- § 38.01(11) apart from the channel. -/
def Approach.solicits (a : Approach) : Bool :=
  a.toClientOrFamily && a.concernsEmployment && a.toProvideServices && !a.requested &&
    !a.initiatedByRecipientsFamily && !a.priorProfessionalRelationship &&
    !a.nonprofitMemberEducation && !a.advertisementIn.any isPublicMedia

/-- § 38.01(11): "'Solicit employment' means to communicate in person or by
telephone ..." with the exclusions that follow. -/
def solicitEmployment (a : Approach) : Bool := a.channel.inPersonOrTelephone && a.solicits

#guard solicitEmployment { channel := .telephone }
#guard !solicitEmployment { channel := .telephone, priorProfessionalRelationship := true }
#guard !solicitEmployment { channel := .socialDirectMessage }
#guard !solicitEmployment { channel := .inPerson, advertisementIn := some .broadcast }

/-! ### (a) -/

/-- (a)(2): "solicits employment, in person, by telephone, through a direct
message on a social media platform, or by another electronic communication".
Before September 1, 2025: "either in person or by telephone".

**A choice:** for an offense under the 2025 words, the channels (a)(2) names
govern, though § 38.01(11) still defines soliciting as communicating "in person
or by telephone" (`CaseLaw.definitionChannels`). -/
def a2Solicits (firstElement : Day) (a : Approach) : Bool :=
  (a.channel.inPersonOrTelephone ||
    (reaches (date 2025 9 1) firstElement &&
      (a.channel == .socialDirectMessage || a.channel == .otherElectronic))) &&
    a.solicits

#guard a2Solicits (date 2025 9 1) { channel := .socialDirectMessage }
#guard !a2Solicits (date 2025 8 31) { channel := .socialDirectMessage }
#guard a2Solicits (date 2025 8 31) { channel := .inPerson }
#guard !a2Solicits (date 2026 1 1) { channel := .writing }

/-- The six acts of (a). -/
inductive ActA where
  /-- (1): "knowingly institutes a suit or claim that the person has not been
  authorized to pursue"; `knowsUnauthorized`: is aware of having no
  authority -/
  | institutes (knowingly authorized knowsUnauthorized : Bool)
  /-- (2), "for the person or for another" -/
  | solicits (a : Approach)
  /-- (3): "pays, gives, or advances or offers to pay, give, or advance to a
  prospective client money or anything of value to obtain employment as a
  professional from the prospective client" -/
  | paysProspectiveClient (toObtainEmployment : Bool)
  /-- (4): "pays or gives or offers to pay or give a person money or anything
  of value to solicit employment" -/
  | paysSolicitor (toSolicit : Bool)
  /-- (5): the same to "a family member of a prospective client" -/
  | paysFamilyMember (degree : Option Nat) (toSolicit : Bool)
  /-- (6): "accepts or agrees to accept money or anything of value to solicit
  employment" -/
  | accepts (toSolicit : Bool)
  deriving DecidableEq, Repr

/-- Is the act of (a)(1)–(6) done?

**A choice:** "knowingly" in (a)(1) reaches the lack of authority, a circumstance
of the conduct (§ 6.03(b)), and not the filing alone
(`CaseLaw.knowinglyReachesAuthority`). -/
def ActA.met (firstElement : Day) : ActA → Bool
  | .institutes knowingly authorized knows => knowingly && !authorized && knows
  | .solicits a => a2Solicits firstElement a
  | .paysProspectiveClient obtain => obtain
  | .paysSolicitor s => s
  | .paysFamilyMember degree s => isFamilyMember degree && s
  | .accepts s => s

/-- (c): "It is an exception to prosecution under Subsection (a) or (b) that the
person's conduct is authorized by the Texas Disciplinary Rules of Professional
Conduct or any rule of court." -/
def cException (authorizedByDisciplinaryRules authorizedByCourtRule : Bool) : Bool :=
  authorizedByDisciplinaryRules || authorizedByCourtRule

/-- (a): "with intent to obtain an economic benefit" and one of the six acts;
`authorized` is (c)'s exception. -/
def s38_12a (firstElement : Day) (intentEconomicBenefit : Bool) (act : ActA)
    (authorized : Bool) : Bool :=
  intentEconomicBenefit && act.met firstElement && !authorized

#guard s38_12a (date 2026 1 1) true (.institutes true false true) false
#guard !s38_12a (date 2026 1 1) false (.institutes true false true) false
-- One who files believing the client authorized it.
#guard !s38_12a (date 2026 1 1) true (.institutes true false false) false
#guard s38_12a (date 2026 1 1) true (.paysFamilyMember (some 2) true) false
#guard !s38_12a (date 2026 1 1) true (.accepts true) (cException true false)

/-! ### (b) -/

inductive ActB where
  /-- (1): "knowingly finances the commission of an offense under Subsection
  (a)" -/
  | finances (knowingly anOffenseUnderA : Bool)
  /-- (2): "invests funds the person knows or believes are intended to further
  the commission of an offense under Subsection (a)" -/
  | invests (knowsOrBelievesIntended : Bool)
  /-- (3): a professional who "knowingly accepts employment within the scope of
  the person's license ... that results from the solicitation of employment in
  violation of Subsection (a)" -/
  | professionalAccepts (profession : Profession) (knowingly withinScope : Bool)
      (resultsFromViolation knowsItDid : Bool)
  deriving DecidableEq, Repr

/-- **A choice:** "knowingly" in (b)(3) reaches the source of the employment:
the professional knows it results from unlawful solicitation
(`CaseLaw.knowinglyReachesSource`). -/
def ActB.met : ActB → Bool
  | .finances knowingly offense => knowingly && offense
  | .invests intended => intended
  | .professionalAccepts p knowingly scope results knows =>
    isProfessional p && knowingly && scope && results && knows

/-- (b), with (c)'s exception. No intent to obtain an economic benefit is
asked. -/
def s38_12b (act : ActB) (authorized : Bool) : Bool := act.met && !authorized

#guard s38_12b (.professionalAccepts .attorney true true true true) false
#guard !s38_12b (.professionalAccepts .other true true true true) false
#guard !s38_12b (.professionalAccepts .attorney true true true false) false
#guard s38_12b (.invests true) false

/-! ### (d) and (e): communications to one who has not sought them -/

structure Licensee where
  profession : Profession
  /-- "licensed to practice in this state" -/
  licensedInTexas : Bool := true
  /-- "licensed, certified, or registered by a health care regulatory agency of
  this state" -/
  healthAgencyCredential : Bool := false
  deriving DecidableEq, Repr

/-- (d)(1). -/
def d1Actor (l : Licensee) : Bool :=
  ((l.profession == .attorney || l.profession == .chiropractor || l.profession == .physician ||
      l.profession == .surgeon || l.profession == .privateInvestigator) && l.licensedInTexas) ||
    l.healthAgencyCredential

#guard d1Actor { profession := .attorney }
#guard !d1Actor { profession := .attorney, licensedInTexas := false }
#guard d1Actor { profession := .other, licensedInTexas := false, healthAgencyCredential := true }

structure Outreach where
  actor : Licensee
  /-- "with the intent to obtain professional employment for the person or for
  another" -/
  intentToObtainEmployment : Bool := true
  /-- "provides or knowingly permits to be provided" -/
  provides : Bool := false
  knowinglyPermits : Bool := false
  /-- The individual "has not sought the person's employment, legal
  representation, advice, or care"; `true` if the individual did seek it. -/
  recipientSoughtIt : Bool := false
  providedOn : Day
  /-- (A): concerns personal injury or wrongful death, or otherwise relates to
  an accident or disaster involving the recipient or a relative: the day it
  occurred. -/
  accidentOn : Option Day := none
  /-- (B): concerns a specific matter, relates to legal representation, and the
  actor "knows or reasonably should know" the recipient has a lawyer in it. -/
  knownRepresented : Bool := false
  /-- (C): concerns a lawsuit of any kind in which the recipient or a relative
  is a defendant: the day it was filed. -/
  suitFiledOn : Option Day := none
  /-- (D): evidence apart from the presumption of (e) shows that the injured
  person or relative indicated a desire not to be contacted. -/
  indicatedNoContact : Bool := false
  /-- (e): "an accident report reflects that such an indication has been made" -/
  reportShowsNoContact : Bool := false
  /-- § 2.05(a)(2)(B): the factfinder, which "may" so find from the report "but
  ... is not bound to", does find it. -/
  findsFromReport : Bool := false
  /-- (D): the actor "knows or reasonably should know" of that indication. -/
  knowsOrShouldKnowNoContact : Bool := false
  /-- (E): "coercion, duress, fraud, overreaching, harassment, intimidation, or
  undue influence" -/
  coercive : Bool := false
  /-- (F): "a false, fraudulent, misleading, deceptive, or unfair statement or
  claim" -/
  falseOrUnfair : Bool := false
  deriving DecidableEq, Repr

/-- (d)(2)(A): "provided before the 31st day after the date on which the
accident or disaster occurred".

**A choice:** the 31 days are counted on the calendar and are not carried past a
weekend or holiday by Gov't Code § 311.014(b), which Penal Code § 1.05(b)
applies unless context requires otherwise (`CaseLaw.thirtyDaysRollover`). -/
def d2A (accidentOn providedOn : Day) : Bool := providedOn < accidentOn.plus 31

/-- (d)(2)(C): a lawsuit against the recipient or a relative, "unless the
lawsuit ... has been on file for more than 31 days before the date on which the
communication or solicitation was provided". -/
def d2C (filedOn providedOn : Day) : Bool := !(filedOn.plus 31 < providedOn)

/-- (d)(2)(D), with (e): a desire not to be contacted, indicated or "presumed if
an accident report reflects" it, and an actor who knows or should know of it. The
presumption is against the defendant, so § 2.05(a) makes it permissive: the
report lets the factfinder find the indication and does not bind it.

**A choice:** (e) presumes the desire, not the actor's knowledge of it
(`CaseLaw.presumptionIsNotKnowledge`). -/
def d2D (x : Outreach) : Bool :=
  (x.indicatedNoContact || (x.reportShowsNoContact && x.findsFromReport)) &&
    x.knowsOrShouldKnowNoContact

/-- (d): the actor of (d)(1), the intent and act of (d)(2), and any one of
(A)–(F). No economic benefit is asked and (c)'s exception does not apply. -/
def s38_12d (x : Outreach) : Bool :=
  d1Actor x.actor && x.intentToObtainEmployment && (x.provides || x.knowinglyPermits) &&
    !x.recipientSoughtIt &&
    (x.accidentOn.any (d2A · x.providedOn) || x.knownRepresented ||
      x.suitFiledOn.any (d2C · x.providedOn) || d2D x || x.coercive || x.falseOrUnfair)

#guard d2A (date 2026 3 1) (date 2026 3 31) && !d2A (date 2026 3 1) (date 2026 4 1)
#guard d2C (date 2026 3 1) (date 2026 4 1) && !d2C (date 2026 3 1) (date 2026 4 2)

def letter : Outreach :=
  { actor := { profession := .attorney }, provides := true, providedOn := date 2026 3 31 }

#guard s38_12d { letter with accidentOn := some (date 2026 3 1) }
#guard !s38_12d { letter with accidentOn := some (date 2026 2 28) }
#guard !s38_12d { letter with accidentOn := some (date 2026 3 1), recipientSoughtIt := true }
#guard s38_12d { letter with reportShowsNoContact := true, findsFromReport := true,
                             knowsOrShouldKnowNoContact := true }
-- The factfinder need not follow the report.
#guard !s38_12d { letter with reportShowsNoContact := true, knowsOrShouldKnowNoContact := true }
#guard !s38_12d { letter with reportShowsNoContact := true, findsFromReport := true }
#guard !s38_12d letter

/-- A report alone does not establish the indication: with no other evidence and
no finding from it, (D) is not met. -/
theorem report_alone_does_not_bind (x : Outreach) (h₁ : x.indicatedNoContact = false)
    (h₂ : x.findsFromReport = false) : d2D x = false := by
  simp [d2D, h₁, h₂]

/-- The 31st day after the accident, and any later day, is outside (A). -/
theorem d2A_ends (accidentOn providedOn : Day) (h : accidentOn.plus 31 ≤ providedOn) :
    d2A accidentOn providedOn = false := by
  have h' : (accidentOn.plus 31).n ≤ providedOn.n := h
  simp only [d2A, decide_eq_false_iff_not, Day.lt_def]
  omega

/-! ### (f)–(i): grades -/

/-- (f): "An offense under Subsection (a) or (b) is a felony of the third
degree." -/
def gradeAB : Grade := .third

/-- (g) and (h): an offense under (d) is a Class A misdemeanor, and a third
degree felony if "the defendant has previously been convicted under Subsection
(d)". -/
def gradeD (priorConvictionUnderD : Bool) : Grade :=
  if priorConvictionUnderD then .third else .classA

/-- (i): "Final conviction of felony barratry is a serious crime for all
purposes and acts", including under the State Bar Rules and the Rules of
Disciplinary Procedure. -/
def seriousCrime (g : Grade) (finalConviction : Bool) : Bool := finalConviction && g.isFelony

#guard gradeAB = .third && gradeD false = .classA && gradeD true = .third
#guard seriousCrime gradeAB true && seriousCrime (gradeD true) true && !seriousCrime (gradeD false) true

/-! ## 4. § 39.03: official oppression -/

/-- § 1.07(a)(41): the capacities of a "public servant", "even if he has not
yet qualified for office or assumed his duties". -/
inductive Capacity where
  /-- (A): "an officer, employee, or agent of government" -/
  | officerEmployeeOrAgent
  /-- (B): "a juror or grand juror" -/
  | juror
  /-- (C): arbitrator, referee or other person authorized to determine a
  controversy -/
  | arbitrator
  /-- (D): "an attorney at law or notary public when participating in the
  performance of a governmental function" -/
  | attorneyOrNotaryInGovernmentFunction
  /-- (E): "a candidate for nomination or election to public office" -/
  | candidate
  /-- (F): performing a governmental function "under a claim of right although
  he is not legally qualified" -/
  | claimOfRight
  | privatePerson
  deriving DecidableEq, Repr

def publicServant (c : Capacity) : Bool := c != .privatePerson

/-- (b): "a public servant acts under color of his office or employment if he
acts or purports to act in an official capacity or takes advantage of such
actual or purported capacity." -/
def underColor (acts purports takesAdvantage : Bool) : Bool := acts || purports || takesAdvantage

/-- § 1.07(a)(48): "'Unlawful' means criminal or tortious or both and includes
what would be criminal or tortious but for a defense not amounting to
justification or privilege." -/
structure Unlawfulness where
  criminal : Bool := false
  tortious : Bool := false
  /-- Would be criminal or tortious "but for a defense not amounting to
  justification or privilege". -/
  savedOnlyByOtherDefense : Bool := false
  deriving DecidableEq, Repr

def Unlawfulness.unlawful (u : Unlawfulness) : Bool :=
  u.criminal || u.tortious || u.savedOnlyByOtherDefense

inductive Imposition where
  | mistreatment | arrest | detention | search | seizure | dispossession | assessment | lien
  deriving DecidableEq, Repr

structure Subjecting where
  what : Imposition
  mental : Culpability := .intentional
  conduct : Unlawfulness
  knowsUnlawful : Bool
  deriving DecidableEq, Repr

/-- (a)(1): "intentionally subjects another to mistreatment or to arrest,
detention, search, seizure, dispossession, assessment, or lien that he knows is
unlawful". Following *Edmond*, "that he knows is unlawful" reaches
mistreatment, and the conduct must in fact be unlawful. -/
def a39_1 (x : Subjecting) : Bool :=
  x.mental.proves .intentional && x.knowsUnlawful && x.conduct.unlawful

#guard a39_1 { what := .arrest, conduct := { tortious := true }, knowsUnlawful := true }
#guard !a39_1 { what := .mistreatment, conduct := { tortious := true }, knowsUnlawful := false }
#guard !a39_1 { what := .mistreatment, conduct := {}, knowsUnlawful := true }

/-- (a)(2): "intentionally denies or impedes another in the exercise or
enjoyment of any right, privilege, power, or immunity, knowing his conduct is
unlawful". -/
def a39_2 (mental : Culpability) (deniesOrImpedes rightPrivilegePowerOrImmunity : Bool)
    (conduct : Unlawfulness) (knowsUnlawful : Bool) : Bool :=
  mental.proves .intentional && deniesOrImpedes && rightPrivilegePowerOrImmunity &&
    knowsUnlawful && conduct.unlawful

#guard a39_2 .intentional true true { criminal := true } true
#guard !a39_2 .intentional true true { criminal := true } false

inductive SexualKind where
  | advance | requestForFavors | otherVerbalOrPhysical
  deriving DecidableEq, Repr

/-- "either explicitly or implicitly" -/
inductive Manner where
  | explicit | implicit
  deriving DecidableEq, Repr

structure SexualConduct where
  kind : SexualKind
  /-- The conduct is "of a sexual nature" and intentional. -/
  mental : Culpability := .intentional
  unwelcome : Bool
  /-- The actor knows it is unwelcome. -/
  knowsUnwelcome : Bool
  /-- How submission to it "is made a term or condition of a person's exercise
  or enjoyment of any right, privilege, power, or immunity", if it is. The
  person may be someone other than the recipient. -/
  termOrCondition : Option Manner
  /-- The actor intends that it be. -/
  intendsTerm : Bool
  deriving DecidableEq, Repr

/-- (c) with (a)(3): "unwelcome sexual advances, requests for sexual favors, or
other verbal or physical conduct of a sexual nature, submission to which is made
a term or condition" of a right, privilege, power or immunity. Following
*Sanchez*, all three kinds must be unwelcome, and the actor must know it and
intend both the conduct and the condition. -/
def sexualHarassment (x : SexualConduct) : Bool :=
  x.mental.proves .intentional && x.unwelcome && x.knowsUnwelcome && x.termOrCondition.isSome &&
    x.intendsTerm

def quidProQuo : SexualConduct :=
  { kind := .requestForFavors, unwelcome := true, knowsUnwelcome := true,
    termOrCondition := some .implicit, intendsTerm := true }

#guard sexualHarassment quidProQuo
#guard !sexualHarassment { quidProQuo with termOrCondition := none }
#guard !sexualHarassment { quidProQuo with intendsTerm := false }
#guard !sexualHarassment { quidProQuo with unwelcome := false }

/-- (a): "A public servant acting under color of his office or employment
commits an offense if he" does one of (1)–(3). `act` is the result of `a39_1`,
`a39_2` or `sexualHarassment`. -/
def s39_03 (c : Capacity) (color act : Bool) : Bool := publicServant c && color && act

#guard s39_03 .officerEmployeeOrAgent (underColor false true false) (sexualHarassment quidProQuo)
#guard !s39_03 .privatePerson (underColor true false false) true
#guard !s39_03 .officerEmployeeOrAgent (underColor false false false) true

/-- (d): "a Class A misdemeanor, except that an offense is a felony of the third
degree if the public servant acted with the intent to impair the accuracy of
data reported to the Texas Education Agency through" PEIMS "under a law
requiring that reporting". The exception dates from September 1, 2013. -/
def grade39_03 (firstElement : Day) (intentToImpairPeimsData : Bool) : Grade :=
  if reaches (date 2013 9 1) firstElement && intentToImpairPeimsData then .third else .classA

#guard grade39_03 (date 2026 1 1) false = .classA && grade39_03 (date 2026 1 1) true = .third
#guard grade39_03 (date 2013 8 31) true = .classA

/-! ## 5. § 42.03: obstructing highway or other passageway -/

/-! ### (a)(1) and (b) -/

/-- The listed places, which must be ones "to which the public or a substantial
group of the public has access". -/
inductive Listed where
  | highway | street | sidewalk | railway | waterway | elevator | aisle | hallway | entrance | exit
  deriving DecidableEq, Repr

inductive Passage where
  | listed (l : Listed) (publicOrSubstantialGroupHasAccess : Bool)
  /-- "any other place used for the passage of persons, vehicles, or
  conveyances" -/
  | otherPlace (usedForPassage : Bool)
  deriving DecidableEq, Repr

/-- **A choice:** the access clause qualifies the listed places, not "any other
place used for ... passage" (`CaseLaw.otherPlaceNeedsPublicAccess`). -/
def Passage.covered : Passage → Bool
  | .listed _ access => access
  | .otherPlace used => used

inductive Effect where
  | impassable
  | unreasonablyInconvenient
  | unreasonablyHazardous
  /-- some lesser interference -/
  | lesser
  deriving DecidableEq, Repr

/-- (b): "'obstruct' means to render impassable or to render passage
unreasonably inconvenient or hazardous." -/
def obstructs (e : Effect) : Bool := e != .lesser

/-- (a)(1), "regardless of the means of creating the obstruction and whether the
obstruction arises from his acts alone or from his acts and the acts of
others". -/
def a42_1 (p : Passage) (e : Effect) : Bool := p.covered && obstructs e

#guard a42_1 (.listed .sidewalk true) .unreasonablyInconvenient
#guard !a42_1 (.listed .hallway false) .impassable
#guard !a42_1 (.listed .street true) .lesser

/-! ### (a)(2) -/

inductive Issuer where
  | peaceOfficer | fireman | premisesAuthority | otherPerson
  deriving DecidableEq, Repr

structure MoveOrder where
  disobeys : Bool := true
  /-- "a reasonable request or order to move" -/
  reasonable : Bool
  issuer : Issuer
  /-- The actor "knows to be or is informed" that the issuer is that. -/
  knowsOrInformed : Bool
  /-- (A): "to prevent obstruction of a highway or any of those areas mentioned
  in Subdivision (1)" -/
  toPreventObstruction : Bool := false
  /-- (B): "to maintain public safety by dispersing those gathered in dangerous
  proximity to a fire, riot, or other hazard" -/
  toDisperseFromHazard : Bool := false
  deriving DecidableEq, Repr

def a42_2 (o : MoveOrder) : Bool :=
  o.disobeys && o.reasonable && o.issuer != .otherPerson && o.knowsOrInformed &&
    (o.toPreventObstruction || o.toDisperseFromHazard)

#guard a42_2 { reasonable := true, issuer := .fireman, knowsOrInformed := true,
               toDisperseFromHazard := true }
#guard !a42_2 { reasonable := false, issuer := .peaceOfficer, knowsOrInformed := true,
                toPreventObstruction := true }

/-- (a): "without legal privilege or authority, he intentionally, knowingly, or
recklessly" does (1) or (2). `act` is the result of `a42_1` or `a42_2`. -/
def s42_03a (legalPrivilegeOrAuthority : Bool) (mental : Culpability) (act : Bool) : Bool :=
  !legalPrivilegeOrAuthority && mental.proves .reckless && act

#guard s42_03a false .reckless (a42_1 (.otherPlace true) .impassable)
#guard !s42_03a true .intentional true
#guard !s42_03a false .criminalNegligence true

/-! ### (c)–(f): grades -/

/-- Facts for (c-1). -/
structure Blocking where
  /-- (1): "prevents the passage of an authorized emergency vehicle ... that is
  operating the vehicle's emergency audible or visual signals" -/
  preventsEmergencyVehicleWithSignals : Bool := false
  /-- (2): "obstructs access to a hospital licensed under Chapter 241" -/
  obstructsLicensedHospital : Bool := false
  /-- (2): "or other health care facility that provides emergency medical
  care" -/
  obstructsOtherEmergencyCareFacility : Bool := false
  /-- The actor did so "knowingly". -/
  knowingly : Bool := false
  deriving DecidableEq, Repr

def c1Blocking (x : Blocking) : Bool :=
  x.knowingly && (x.preventsEmergencyVehicleWithSignals || x.obstructsLicensedHospital ||
    x.obstructsOtherEmergencyCareFacility)

structure Driving where
  /-- "an operator of a motor vehicle" -/
  operator : Bool := true
  onHighwayOrStreet : Bool := true
  /-- Persons "assembled for the purpose of spectating the conduct". -/
  spectators : Nat
  intentional : Bool := true
  /-- (1): "breaking the traction of the vehicle's rear tires" -/
  breaksTraction : Bool
  /-- (2): spinning the rear tires continuously by the accelerator and engine
  speed -/
  spinsRearTires : Bool
  /-- (3): "steering the vehicle in a manner designed to rotate the vehicle" -/
  steersToRotate : Bool
  deriving DecidableEq, Repr

/-- (f): "reckless driving exhibition": all of (1), (2) "and" (3), on a highway
or street, before two or more spectators. -/
def recklessExhibition (d : Driving) : Bool :=
  d.operator && d.onHighwayOrStreet && 2 ≤ d.spectators && d.intentional && d.breaksTraction &&
    d.spinsRearTires && d.steersToRotate

def donut : Driving :=
  { spectators := 2, breaksTraction := true, spinsRearTires := true, steersToRotate := true }

#guard recklessExhibition donut
#guard !recklessExhibition { donut with spectators := 1 }
#guard !recklessExhibition { donut with steersToRotate := false }

structure ObstructionFacts where
  blocking : Blocking := {}
  /-- The driving "at the time of the offense", if any. -/
  driving : Option Driving := none
  /-- (e)(1): previously convicted of "an offense punishable under Subsection
  (d)" -/
  priorUnderD : Bool := false
  /-- A prior reckless-exhibition conviction under this section that was itself
  punished under (e). -/
  priorUnderE : Bool := false
  /-- (e)(2): operating while intoxicated (§ 49.01) -/
  intoxicated : Bool := false
  /-- (e)(3): "a person suffered bodily injury as a result of the offense" -/
  bodilyInjury : Bool := false
  deriving DecidableEq, Repr

def exhibiting (x : ObstructionFacts) : Bool := x.driving.any recklessExhibition

/-- (e).

**A choice:** a prior exhibition offense punished under (e) counts under (e)(1)
as one "punishable under Subsection (d)" (`CaseLaw.priorUnderE`). -/
def eExhibition (x : ObstructionFacts) : Bool :=
  exhibiting x && (x.priorUnderD || x.priorUnderE || x.intoxicated || x.bodilyInjury)

/-- (c), (c-1), (d), (e). Before September 1, 2021 the offense was a Class B
misdemeanor whatever the facts.

**A choice:** where (c-1) makes the offense a state jail felony and (d) a Class
A misdemeanor, the felony governs (`CaseLaw.emergencyBlockingExhibition`). -/
def grade42_03 (firstElement : Day) (x : ObstructionFacts) : Grade :=
  if !reaches (date 2021 9 1) firstElement then .classB
  else if eExhibition x || c1Blocking x.blocking then .stateJail
  else if exhibiting x then .classA
  else .classB

def now : Day := date 2026 6 1

#guard grade42_03 now {} = .classB
#guard grade42_03 now { driving := some donut } = .classA
#guard grade42_03 now { driving := some donut, bodilyInjury := true } = .stateJail
#guard grade42_03 now { bodilyInjury := true, intoxicated := true } = .classB
#guard grade42_03 now { blocking := { obstructsLicensedHospital := true, knowingly := true } } = .stateJail
#guard grade42_03 now { blocking := { obstructsLicensedHospital := true } } = .classB
#guard grade42_03 (date 2021 8 31) { driving := some donut, bodilyInjury := true } = .classB

/-- Every offense under the section is between a Class B misdemeanor and a state
jail felony. -/
theorem grade42_03_range (d : Day) (x : ObstructionFacts) :
    Grade.classB ≤ grade42_03 d x ∧ grade42_03 d x ≤ Grade.stateJail := by
  unfold grade42_03
  repeat' split
  all_goals decide

/-- The text gives two grades at once: a driver in a reckless exhibition who
knowingly blocks an ambulance, with none of (e)'s facts, is within (c-1) (state
jail felony) and within (d) (Class A misdemeanor). -/
theorem c1_and_d_overlap :
    let x : ObstructionFacts :=
      { blocking := { preventsEmergencyVehicleWithSignals := true, knowingly := true },
        driving := some donut }
    c1Blocking x.blocking = true ∧ exhibiting x = true ∧ eExhibition x = false := by
  decide

/-! ### (g) -/

/-- (g): where the conduct is also an offense under another law, "the actor may
be prosecuted under this section or the other law, but not both." Added
September 1, 2023. `true` if the chosen prosecution is allowed. -/
def s42_03g (firstElement : Day) (underThisSection underOtherLaw : Bool) : Bool :=
  !reaches (date 2023 9 1) firstElement || !(underThisSection && underOtherLaw)

#guard s42_03g now true false && s42_03g now false true && !s42_03g now true true
#guard s42_03g (date 2023 8 31) true true

/-! ## Sections read -/

def cites : List (Code × String) :=
  [(.PE, "16.02"), (.PE, "38.11"), (.PE, "38.12"), (.PE, "39.03"), (.PE, "42.03"),
   (.PE, "38.01"), (.PE, "1.07"), (.PE, "1.05"), (.PE, "2.05"), (.PE, "6.02"), (.PE, "6.03"), (.PE, "15.01"), (.PE, "49.01"),
   (.CR, "18A.001"), (.CR, "18A.201"), (.GV, "311.014"), (.GV, "500.008"), (.HR, "242.103"),
   (.FA, "51.02"), (.TN, "541.201"), (.TN, "546.003"), (.HS, "481.002"), (.HS, "773.003"),
   (.TX, "154.001"), (.TX, "155.001")]

#guard citesExist cites

/-! ## Questions the text leaves open -/

namespace CaseLaw

/-- `c4`, `ChildConsent`. -/
def vicariousConsent : OpenQuestion where
  sections := [(.PE, "16.02")]
  question := "May a parent consent for a minor child to the recording of the child's conversation, \
    so that 'one of the parties to the communication has given prior consent' (§ 16.02(c)(4)(B))?"
  assumed := "Yes, on a good-faith, objectively reasonable belief that consenting is in the child's \
    best interest (`ChildConsent.good`)."

def vicariousConsent_ruling : Ruling vicariousConsent where
  citation := "Alameda v. State, 235 S.W.3d 218, 223 (Tex. Crim. App. 2007)"
  opinion := 1441561
  court := .highest
  words := "vicarious-consent is acceptable if the parent had an objectively reasonable, good-faith \
    belief that consenting for the child was in the child's best interest. We agree with the court \
    of appeals that Deborah had an objectively reasonable, good-faith basis for believing that \
    recording the conversations was in J.H.'s best interest."
  holding := "A parent with an objectively reasonable, good-faith belief that it is in the child's \
    best interest may consent for a minor child to the recording of the child's telephone \
    conversations, and that consent satisfies the consent exception to § 16.02."
  changed := false
  currency := "§ 16.02(c)(4) is not changed in its words since 2007; later amendments moved the \
    section's cross-references to Code Crim. Proc. chapter 18A (2017). The court of appeals cases \
    it distinguished, on one spouse consenting for another, are not affected."

/-- `b2`, `b3`: `Passing.obtainedInViolation`. -/
def useNeedsViolatingSource : OpenQuestion where
  sections := [(.PE, "16.02")]
  question := "Under § 16.02(b)(2)–(3), must the information in fact have been obtained by an \
    interception that violated (b), or is it enough that the person is reckless about whether it \
    was?"
  assumed := "It must in fact have been so obtained (`Passing.obtainedInViolation`)."

theorem useNeedsViolatingSource_settled : Settled useNeedsViolatingSource := sorry

/-- `c1`. -/
def operatorFacilities : OpenQuestion where
  sections := [(.PE, "16.02")]
  question := "In § 16.02(c)(1), does 'whose facilities are used in the transmission' limit the \
    switchboard operator as well as the carrier's officers, employees and agents?"
  assumed := "Only the carrier's people (`c1`)."

theorem operatorFacilities_settled : Settled operatorFacilities := sorry

/-- `d2`. -/
def advertisementMentalState : OpenQuestion where
  sections := [(.PE, "16.02"), (.PE, "6.02")]
  question := "Does an offense under § 16.02(d)(2)(B), placing an advertisement that promotes \
    nonconsensual interception, require a culpable mental state under § 6.02?"
  assumed := "The block asks none beyond the words of (B) (`d2`)."

theorem advertisementMentalState_settled : Settled advertisementMentalState := sorry

/-- `Defense.applies`. -/
def assistanceAndCovertEntry : OpenQuestion where
  sections := [(.PE, "16.02")]
  question := "May a carrier's officer, employee or agent raise § 16.02(c)(2), assistance to an \
    authorized officer, against a charge of covert entry under (b)(4)?"
  assumed := "Yes: (c) is a defense to prosecution under (b), and (c)(2) is tied to no one act \
    under it (`Defense.applies`)."

def assistanceAndCovertEntry_statute : StatuteAnswer assistanceAndCovertEntry where
  citation := "Tex. Penal Code § 16.02(c)(2)"
  code := .PE
  sect := "16.02"
  words := "It is an affirmative defense to prosecution under Subsection (b) that: ... provides \
    information, facilities, or technical assistance to an investigative or law enforcement \
    officer who is authorized as provided by this section to intercept a wire, oral, or \
    electronic communication"
  holding := "Subsection (c) states affirmative defenses to prosecution under Subsection (b), which \
    includes covert entry in (b)(4). Several of its subdivisions speak only of intercepting, \
    disclosing or using, but (c)(2) speaks of providing information, facilities or technical \
    assistance and is tied to no act in (b), so it may be raised. Whether what the accused did \
    was such assistance to an officer authorized to intercept is a question of fact."
  changed := false

/-- `iDefense`; `iDefenseSomePortion` is the other reading. -/
def portionLeftBehind : OpenQuestion where
  sections := [(.PE, "38.11")]
  question := "Does § 38.11(i)(2) protect a member of the clergy who departs with some of the \
    unconsumed beverage but leaves the rest in the facility?"
  assumed := "No: all that was not consumed must leave with the actor (`iDefense`)."

theorem portionLeftBehind_settled : Settled portionLeftBehind := sorry

/-- `ActA.met`. -/
def knowinglyReachesAuthority : OpenQuestion where
  sections := [(.PE, "38.12"), (.PE, "6.03")]
  question := "Under § 38.12(a)(1), must the actor know that the suit or claim is unauthorized, or \
    only knowingly institute it?"
  assumed := "Must know it is unauthorized (`ActA.met`)."

theorem knowinglyReachesAuthority_settled : Settled knowinglyReachesAuthority := sorry

/-- `liableD1`. -/
def authorizedPossessorAnyAct : OpenQuestion where
  sections := [(.PE, "16.02"), (.GV, "500.008"), (.HR, "242.103")]
  question := "Does the defense of § 16.02(e-1) answer a charge of making or selling a device, or \
    only one of possessing it, when the possessor is authorized?"
  assumed := "Any act under (d)(1), when the device is possessed by an authorized person \
    (`liableD1`)."

theorem authorizedPossessorAnyAct_settled : Settled authorizedPossessorAnyAct := sorry

/-- `a2Solicits` against `solicitEmployment`. -/
def definitionChannels : OpenQuestion where
  sections := [(.PE, "38.12"), (.PE, "38.01")]
  question := "§ 38.12(a)(2) now reaches soliciting by direct message or other electronic \
    communication, but § 38.01(11) defines 'solicit employment' as communicating 'in person or by \
    telephone'. Which governs, in (a)(2) and in (a)(4)–(6)?"
  assumed := "(a)(2)'s own channels govern (a)(2) (`a2Solicits`); elsewhere the definition applies \
    as written (`solicitEmployment`)."

theorem definitionChannels_settled : Settled definitionChannels := sorry

/-- `ActB.met`. -/
def knowinglyReachesSource : OpenQuestion where
  sections := [(.PE, "38.12")]
  question := "Under § 38.12(b)(3), must the professional know that the employment results from \
    solicitation in violation of (a), or only knowingly accept it?"
  assumed := "Must know its source (`ActB.met`)."

theorem knowinglyReachesSource_settled : Settled knowinglyReachesSource := sorry

/-- `d2A`. -/
def thirtyDaysRollover : OpenQuestion where
  sections := [(.PE, "38.12"), (.PE, "1.05"), (.GV, "311.014")]
  question := "When the 30th day after an accident is a Saturday, Sunday or legal holiday, does \
    Gov't Code § 311.014(b) extend the time in which § 38.12(d)(2)(A) bars solicitation?"
  assumed := "No: calendar days (`d2A`)."

theorem thirtyDaysRollover_settled : Settled thirtyDaysRollover := sorry

/-- `d2D`. -/
def presumptionIsNotKnowledge : OpenQuestion where
  sections := [(.PE, "38.12")]
  question := "Does an accident report's note that a person does not wish to be contacted (§ 38.12(e)) \
    also show that the solicitor knew or should have known it?"
  assumed := "No: it presumes the desire only (`d2D`)."

theorem presumptionIsNotKnowledge_settled : Settled presumptionIsNotKnowledge := sorry

/-- `a39_1`. -/
def knowsReachesMistreatment : OpenQuestion where
  sections := [(.PE, "39.03")]
  question := "Does 'that he knows is unlawful' in § 39.03(a)(1) modify 'mistreatment'?"
  assumed := "Yes (`a39_1`)."

def knowsReachesMistreatment_ruling : Ruling knowsReachesMistreatment where
  citation := "State v. Edmond, 933 S.W.2d 120, 126–27 (Tex. Crim. App. 1996)"
  opinion := 1517162
  court := .highest
  words := "Thus, a defendant charged under § 39.02(a)(1) must mistreat another and must also know \
    that his conduct is criminal or tortious."
  holding := "'Knowledge of illegality' modifies 'mistreatment': intentional mistreatment is not by \
    itself criminal."
  changed := false
  currency := "Former § 39.02(a)(1) was renumbered § 39.03(a)(1) in 1993 with the same words; \
    later amendments to § 39.03 changed only (d)."

/-- `a39_1`: `Subjecting.conduct`. -/
def mustBeUnlawfulInFact : OpenQuestion where
  sections := [(.PE, "39.03")]
  question := "Is it enough under § 39.03(a)(1) that the public servant believes the mistreatment \
    unlawful, or must it in fact be unlawful?"
  assumed := "It must in fact be unlawful (`a39_1`)."

def mustBeUnlawfulInFact_ruling : Ruling mustBeUnlawfulInFact where
  citation := "State v. Edmond, 933 S.W.2d 120, 127 (Tex. Crim. App. 1996)"
  opinion := 1517162
  court := .highest
  words := "In order to commit an offense under § 39.02(a)(1), a defendant must “know” that his \
    conduct which constitutes “mistreatment” is unlawful. In order for a defendant to know this, \
    the mistreatment must be, in fact, unlawful."
  holding := "The conduct must actually be unlawful, though an indictment that alleges knowledge of \
    unlawfulness need not allege it separately."
  changed := false
  currency := "Former § 39.02(a)(1) was renumbered § 39.03(a)(1) in 1993 with the same words; \
    later amendments to § 39.03 changed only (d)."

/-- `sexualHarassment`. -/
def harassmentMentalState : OpenQuestion where
  sections := [(.PE, "39.03")]
  question := "For sexual harassment under § 39.03(a)(3) and (c), must the conduct of every kind be \
    unwelcome, and does 'intentionally' reach the term or condition as well as the sexual conduct?"
  assumed := "Yes: every kind must be unwelcome to the actor's knowledge, and he must intend both \
    the conduct and that submission be a term or condition (`sexualHarassment`)."

def harassmentMentalState_ruling : Ruling harassmentMentalState where
  citation := "Sanchez v. State, 995 S.W.2d 677, 688 (Tex. Crim. App. 1999)"
  opinion := 2463775
  court := .highest
  words := "To be liable, the official must intend the sexual nature of his conduct, he must be \
    aware that the conduct is unwelcome, and he must intend submission to the conduct to be made a \
    term or condition of enjoying something of value to the recipient or another person"
  holding := "All forms of sexual harassment under the section must be unwelcome; the official must \
    intend the sexual conduct and the quid pro quo and be aware that the conduct is unwelcome."
  changed := false
  currency := "§ 39.03(a)(3) and (c) keep the words Sanchez read; the 2013 and 2019 amendments \
    changed only (d)."

/-- `Passage.covered`. -/
def otherPlaceNeedsPublicAccess : OpenQuestion where
  sections := [(.PE, "42.03")]
  question := "Must 'any other place used for the passage of persons, vehicles, or conveyances' \
    (§ 42.03(a)(1)) also be one to which the public or a substantial group of the public has \
    access?"
  assumed := "No (`Passage.covered`)."

theorem otherPlaceNeedsPublicAccess_settled : Settled otherPlaceNeedsPublicAccess := sorry

/-- `grade42_03`, `c1_and_d_overlap`. -/
def emergencyBlockingExhibition : OpenQuestion where
  sections := [(.PE, "42.03")]
  question := "When an offense is within both § 42.03(c-1) (state jail felony) and (d) (Class A \
    misdemeanor), which grade applies?"
  assumed := "The state jail felony (`grade42_03`)."

theorem emergencyBlockingExhibition_settled : Settled emergencyBlockingExhibition := sorry

/-- `eExhibition`. -/
def priorUnderE : OpenQuestion where
  sections := [(.PE, "42.03")]
  question := "Is a prior conviction punished under § 42.03(e) one for 'an offense punishable under \
    Subsection (d)' for (e)(1)?"
  assumed := "Yes (`eExhibition`)."

theorem priorUnderE_settled : Settled priorUnderE := sorry

end CaseLaw

end TxLaw.Rules.PE.ObstructionOfficialAndPublicOrder
