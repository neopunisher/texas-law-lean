import TxLaw.Rules.TN.LanesSignalsAndSpecimens
import TxLaw.Rules.TN.RefusalLicenseSuspension

/-!
# Transportation Code §§ 724.011, 724.015, 724.017: implied consent, warnings, blood draws

From the official text, current through 2025.

**Modelled.** Deemed and actual consent (§ 724.011(a), (b)), with what the
chapter does to it on a refusal (§ 724.013) or when the person cannot refuse
(§ 724.014(a)); what the officer must tell a person before requesting a
specimen, the suspension floors and the hearing deadline those warnings state,
and the signed statement of consent (§ 724.015(a), (b), each as limited by
§ 724.002 and dated by the request); who may take blood, where, the
medical-director rules for emergency medical technicians, civil immunity and
discipline, and hospital presence (§ 724.017(a)–(d)). When an officer must require a specimen is § 724.012, in
`TN.LanesSignalsAndSpecimens`; the period of a suspension is § 724.035, in
`TN.RefusalLicenseSuspension`. Both are used here, not restated.

**Not modelled.** Constitutional limits: the statute's deemed consent is not a
finding that a draw satisfies the Fourth Amendment or Texas Constitution art. I,
§ 9. Taking a specimen from a dead or incapable person (§ 724.014(b), (c));
breath analysis and certification (§ 724.016); the person's own additional
specimen (§ 724.019); what an officer's failure to warn does to a consent, a
refusal or the evidence, which §§ 724.011–724.017 do not say. What makes a
technician "qualified", a place "sanitary", a procedure "recognized" or a
possession "immediate" (findings). §§ 724.015(a)(1), (3) and (8) appear only as
items that must be told.

**Versions.** S.B. 335 (Acts 2021, ch. 840) added § 724.015(a)(8) and (b); by
its § 3(d) they reach only a request made on or after September 1, 2021, and the
block dates both duties by the day of the request. S.B. 1787 (Acts 2011) added
(a)(3), effective September 1, 2011, and the list of warnings is dated for that
too; requests before September 1, 2001 are not modelled. H.B. 558 (Acts 2021)
added the § 724.012(a-1) exception to § 724.013 for arrests on or after
September 1, 2021; `barredByRefusal` is the current text only. H.B. 434 (Acts
2013) added § 724.017(c-1) and (c-2), rewrote (a) and (c) and made the
sanitary-place sentence (a-1), effective September 1, 2013, with no transition
clause; the earlier § 724.017 is not modelled (State v. Robinson (Tex. Crim. App. 2011) quotes an earlier (a) that
also listed a chemist). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.TN.SpecimenConsentAndTaking

open TxLaw.Rules
open TxLaw.Rules.TN

/-! ## § 724.002: which vehicles and boats -/

/-- What was operated, with the engine's manufacturer's horsepower rating. -/
inductive Craft where
  | motorVehicle (horsepower : Nat)
  | watercraft (horsepower : Nat)
  deriving DecidableEq, Repr

/-- § 724.002: the suspension provisions, §§ 724.013 and 724.015 among them,
"apply only to a person arrested for an offense involving the operation of a
motor vehicle or watercraft powered with an engine having a manufacturer's
rating of 50 horsepower or above". A choice: the rating limits watercraft only,
as § 724.042(2) words it (`CaseLaw.horsepowerReach`). -/
def suspensionProvisionsApply : Craft → Bool
  | .motorVehicle _ => true
  | .watercraft hp => 50 ≤ hp

#guard suspensionProvisionsApply (.motorVehicle 5)
#guard suspensionProvisionsApply (.watercraft 50) && !suspensionProvisionsApply (.watercraft 49)

/-! ## § 724.011: consent to taking of specimen -/

/-- The acts alleged. -/
structure Operation where
  craft : Craft
  /-- The operation was "in a public place". -/
  publicPlace : Bool := true
  /-- "while intoxicated". -/
  intoxicated : Bool := true
  deriving DecidableEq, Repr

structure Arrest where
  /-- § 724.001(2): includes the taking into custody of a child. -/
  arrested : Bool := true
  /-- The acts the arrest offense is alleged to arise out of. -/
  alleged : Option Operation := none
  /-- "an offense under Section 106.041, Alcoholic Beverage Code". -/
  under106041 : Bool := false
  deriving DecidableEq, Repr

/-- "operating a motor vehicle in a public place, or a watercraft, while
intoxicated": the public place is asked of a motor vehicle only. -/
def describedOperation (o : Operation) : Bool :=
  o.intoxicated &&
    match o.craft with
    | .motorVehicle _ => o.publicPlace
    | .watercraft _ => true

/-- (a): "arrested for an offense arising out of acts alleged to have been
committed while the person was operating ... or an offense under Section
106.041". The offense itself need not be one under Penal Code ch. 49. -/
def describedByA (a : Arrest) : Bool :=
  a.arrested && (a.alleged.any describedOperation || a.under106041)

inductive Specimen where
  | breath | blood
  /-- "any other type of specimen". -/
  | other
  deriving DecidableEq, Repr

/-- What the analysis is to determine. -/
inductive Purpose where
  | alcoholConcentration
  /-- "the presence in the person's body of a controlled substance, drug,
  dangerous drug, or other substance". -/
  | substance
  deriving DecidableEq, Repr

/-- (a): "deemed to have consented, subject to this chapter, to submit to the
taking of one or more specimens of the person's breath or blood". Either purpose,
and any number of specimens. -/
def deemedConsent (a : Arrest) (s : Specimen) : Bool :=
  describedByA a && (s == .breath || s == .blood)

/-- (b): "may consent to submit to the taking of any other type of specimen to
determine the person's alcohol concentration". `agreed` is actual consent. This
is what (b) provides for; it says nothing either way about another purpose. -/
def consentUnderB (a : Arrest) (s : Specimen) (p : Purpose) (agreed : Bool) : Bool :=
  describedByA a && s == .other && p == .alcoholConcentration && agreed

/-- What the person does when a specimen is requested. -/
inductive Response where
  | consents
  | refuses
  /-- § 724.014(a): "dead, unconscious, or otherwise incapable of refusal". -/
  | incapable
  deriving DecidableEq, Repr

/-- § 724.014(a): a person incapable of refusal "is considered not to have
withdrawn the consent provided by Section 724.011". -/
def consentNotWithdrawn (a : Arrest) (r : Response) : Bool := describedByA a && r != .refuses

/-- § 724.013: "Except as provided by Section 724.012(a-1) or (b), a specimen may
not be taken if a person refuses", within § 724.002's reach. -/
def barredByRefusal (c : Craft) (s : LanesSignalsAndSpecimens.Stop) : Bool :=
  suspensionProvisionsApply c && s.refused && LanesSignalsAndSpecimens.required s == .none

/-- Drunk driving on a public road. -/
def roadArrest : Arrest := { alleged := some { craft := .motorVehicle 150 } }

/-- Boating while intoxicated in a 10 horsepower boat, off any public place. -/
def smallBoat : Arrest := { alleged := some { craft := .watercraft 10, publicPlace := false } }

#guard describedOperation { craft := .watercraft 10, publicPlace := false }
#guard !describedOperation { craft := .motorVehicle 150, publicPlace := false }
#guard describedByA roadArrest && describedByA smallBoat && describedByA { under106041 := true }
#guard !describedByA { roadArrest with arrested := false }
#guard deemedConsent roadArrest .breath && deemedConsent roadArrest .blood
#guard !deemedConsent roadArrest .other
#guard consentUnderB roadArrest .other .alcoholConcentration true
#guard !consentUnderB roadArrest .other .substance true
#guard !consentUnderB roadArrest .other .alcoholConcentration false
#guard consentNotWithdrawn roadArrest .incapable && !consentNotWithdrawn roadArrest .refuses
#guard barredByRefusal (.motorVehicle 150) { ch49VehicleArrest := true, refused := true }
#guard !barredByRefusal (.motorVehicle 150) LanesSignalsAndSpecimens.soloCrash

/-! ## § 724.015(a): what the officer must tell the person -/

/-- The eight things of (a)(1)–(8). -/
inductive Warning where
  /-- (1): a refusal "may be admissible in a subsequent prosecution". -/
  | refusalAdmissible
  /-- (2): on refusal, suspension "for not less than 180 days". -/
  | refusalSuspension
  /-- (3): on refusal, "the officer may apply for a warrant". -/
  | warrantApplication
  /-- (4): 21 or older, a test at the ch. 49 level: "not less than 90 days". -/
  | adultTestSuspension
  /-- (5): under 21 with any detectable alcohol: "not less than 60 days". -/
  | minorSuspension
  /-- (6): a resident without a license is denied one. -/
  | unlicensedDenial
  /-- (7): the right to a hearing, on a demand within 15 days. -/
  | hearing
  /-- (8): a blood specimen "will be retained and preserved" under art. 38.50. -/
  | bloodRetention
  deriving DecidableEq, Repr

def allWarnings : List Warning :=
  [.refusalAdmissible, .refusalSuspension, .warrantApplication, .adultTestSuspension,
   .minorSuspension, .unlicensedDenial, .hearing, .bloodRetention]

theorem allWarnings_complete (w : Warning) : w ∈ allWarnings := by
  cases w <;> decide

/-- What was said and handed over. Times are instants in one order. -/
structure Informing where
  orallyAt : Option Nat
  oralItems : List Warning := allWarnings
  inWritingAt : Option Nat
  writtenItems : List Warning := allWarnings
  /-- When the officer requested the specimen. -/
  requestAt : Nat
  /-- The day of that request, which picks the text in force. -/
  requestDay : Day
  deriving Repr

/-- S.B. 1787 (2011), which added (a)(3), takes effect. -/
def sb1787Effective : Day := date 2011 9 1

/-- S.B. 335 (2021), which added (a)(8) and (b), takes effect. Its § 3(d): the
change "applies only to a request for the taking of a breath or blood specimen
... that occurs on or after the effective date". A choice: the day alone is
asked, not the kind of specimen requested (`CaseLaw.otherSpecimenRequest`). -/
def sb335Effective : Day := date 2021 9 1

/-- The items (a) required for a request made on day `d`. -/
def requiredWarnings (d : Day) : List Warning :=
  allWarnings.filter fun
    | .bloodRetention => decide (sb335Effective ≤ d)
    | .warrantApplication => decide (sb1787Effective ≤ d)
    | _ => true

#guard requiredWarnings (date 2021 9 1) = allWarnings
#guard requiredWarnings (date 2021 8 31) = allWarnings.filter (· != .bloodRetention)
#guard (requiredWarnings (date 2011 8 31)).length = 6

/-- (a): "Before requesting ... the officer shall inform the person orally". -/
def informedOrally (i : Informing) : Bool :=
  i.orallyAt.any (· < i.requestAt) && (requiredWarnings i.requestDay).all i.oralItems.contains

/-- (a): "... and in writing". -/
def informedInWriting (i : Informing) : Bool :=
  i.inWritingAt.any (· < i.requestAt) &&
    (requiredWarnings i.requestDay).all i.writtenItems.contains

/-- (a): "orally and in writing", every item then required (all eight for a
request from September 1, 2021), whatever the person's age or license. -/
def warningDutyMet (i : Informing) : Bool := informedOrally i && informedInWriting i

/-- The officer owed the warnings and did not give them as (a) says. What follows
from that is not computed (`CaseLaw.oneFormOnly`). -/
def warningDutyBreached (arrested : Bool) (c : Craft) (i : Informing) : Bool :=
  arrested && suspensionProvisionsApply c && !warningDutyMet i

/-- Both forms, then the request. -/
def properWarning : Informing :=
  { orallyAt := some 1, inWritingAt := some 2, requestAt := 3, requestDay := date 2026 3 1 }

/-- Items (1)–(7) only, both ways. -/
def sevenItems : Informing :=
  { properWarning with
    oralItems := allWarnings.filter (· != .bloodRetention)
    writtenItems := allWarnings.filter (· != .bloodRetention) }

#guard informedOrally properWarning && informedInWriting properWarning && warningDutyMet properWarning
#guard !warningDutyMet { properWarning with inWritingAt := some 3 }
#guard !warningDutyMet { properWarning with inWritingAt := none }
#guard !warningDutyMet { properWarning with oralItems := [.refusalSuspension] }
#guard warningDutyBreached true (.motorVehicle 150) { properWarning with orallyAt := none }
#guard !warningDutyBreached true (.watercraft 10) { properWarning with orallyAt := none }
#guard !warningDutyBreached false (.motorVehicle 150) { properWarning with orallyAt := none }
#guard warningDutyBreached true (.motorVehicle 150) sevenItems
#guard !warningDutyBreached true (.motorVehicle 150) { sevenItems with requestDay := date 2020 3 1 }

/-! ## § 724.015(a)(2), (4)–(7): what the warnings state -/

/-- (a)(2): the least suspension, in days, the warning states for a refusal. -/
def a2Floor (refused : Bool) : Nat := if refused then 180 else 0

/-- (a)(4): "21 years of age or older and submits ... and an analysis ... shows
... an alcohol concentration of a level specified by Chapter 49". -/
def a4Floor (age : Nat) (refused atLevel : Bool) : Nat :=
  if 21 ≤ age && !refused && atLevel then 90 else 0

/-- (a)(5): "younger than 21 years of age and has any detectable amount of
alcohol ... even if the person submits". -/
def a5Floor (age : Nat) (detectable : Bool) : Nat := if age < 21 && detectable then 60 else 0

/-- (a)(5), second half: under 21, submits, detectable but below the ch. 49 level:
"may be subject to criminal penalties less severe than those provided under that
chapter". -/
def a5LesserPenaltyPossible (age : Nat) (refused detectable atLevel : Bool) : Bool :=
  age < 21 && detectable && !refused && !atLevel

/-- (a)(6): a resident without a license is denied one "for the same periods that
would have applied" to a licence holder. -/
def a6DenialFloor (unlicensedResident : Bool) (holderFloor : Nat) : Nat :=
  if unlicensedResident then holderFloor else 0

/-- The longest of the floors (a)(2), (4) and (5) state for one set of facts. -/
def warnedFloor (age : Nat) (refused detectable atLevel : Bool) : Nat :=
  max (a2Floor refused) (max (a4Floor age refused atLevel) (a5Floor age detectable))

#guard a2Floor true == 180 && a2Floor false == 0
#guard a4Floor 21 false true == 90 && a4Floor 20 false true == 0 && a4Floor 30 true true == 0
#guard a5Floor 20 true == 60 && a5Floor 21 true == 0 && a5Floor 20 false == 0
#guard a5LesserPenaltyPossible 20 false true false && !a5LesserPenaltyPossible 20 false true true
#guard !a5LesserPenaltyPossible 21 false true false && !a5LesserPenaltyPossible 20 true true false
#guard a6DenialFloor true (a2Floor true) == 180 && a6DenialFloor false 180 == 0
#guard warnedFloor 20 true true false == 180 && warnedFloor 20 false true false == 60
#guard warnedFloor 21 false true false == 0 && warnedFloor 21 false true true == 90

/-- How a hearing is asked for. -/
inductive DemandForm where
  | written
  | facsimile
  /-- "a request in another form prescribed by the department". -/
  | otherPrescribed
  | unprescribed
  deriving DecidableEq, Repr

structure Demand where
  /-- The day "the department receives" it. -/
  received : Day
  atAustinHeadquarters : Bool := true
  form : DemandForm := .written
  deriving DecidableEq, Repr

/-- (a)(7): "not later than the 15th day after the date on which the person
receives the notice ... or on which the person is considered to have received
the notice by mail". `noticed` is that date; a last day on a weekend or legal
holiday is extended (Gov't Code § 311.014(b), through § 1.002). -/
def hearingDemandDue (holiday : Holidays) (noticed : Day) : Day :=
  (noticed.plus 15).rollPast fun d => isWeekend d || holiday d

/-- (a)(7): a hearing right on this demand. -/
def hearingDemandGood (holiday : Holidays) (noticed : Day) (d : Demand) : Bool :=
  d.atAustinHeadquarters && d.form != .unprescribed &&
    decide (d.received ≤ hearingDemandDue holiday noticed)

#guard hearingDemandDue noHolidays (date 2027 3 1) = date 2027 3 16
-- 1 January 2027 plus 15 days is Saturday the 16th
#guard hearingDemandDue noHolidays (date 2027 1 1) = date 2027 1 18
#guard hearingDemandDue (· == date 2027 1 18) (date 2027 1 1) = date 2027 1 19
#guard hearingDemandGood noHolidays (date 2027 3 1) { received := date 2027 3 16 }
#guard !hearingDemandGood noHolidays (date 2027 3 1) { received := date 2027 3 17 }
#guard !hearingDemandGood noHolidays (date 2027 3 1)
  { received := date 2027 3 2, atAustinHeadquarters := false }
#guard !hearingDemandGood noHolidays (date 2027 3 1) { received := date 2027 3 2, form := .unprescribed }

/-! ## § 724.015(b): the statement of consent -/

/-- What the statement the officer puts forward says. -/
structure ConsentStatement where
  /-- (1) "the officer requested that the person submit to the taking of a specimen" -/
  officerRequested : Bool := true
  /-- (2) "the person was informed of the consequences of not submitting" -/
  informedOfConsequences : Bool := true
  /-- (3) "the person voluntarily consented" -/
  voluntarilyConsented : Bool := true
  deriving DecidableEq, Repr

/-- (b)(1)–(3). -/
def statementComplete (s : ConsentStatement) : Bool :=
  s.officerRequested && s.informedOfConsequences && s.voluntarilyConsented

/-- (b): "If a person consents ... the officer shall request the person to sign".
The duty is to request; `offered` is the statement the officer asked the person
to sign, if any. Whether the person signs is not asked. It is owed only for an
arrest and craft § 724.002 reaches, and for a request from September 1, 2021
(`sb335Effective`). -/
def statementDutyBreached (arrested : Bool) (c : Craft) (requestDay : Day) (consented : Bool)
    (offered : Option ConsentStatement) : Bool :=
  arrested && suspensionProvisionsApply c && decide (sb335Effective ≤ requestDay) &&
    consented && !offered.any statementComplete

#guard statementComplete {} && !statementComplete { voluntarilyConsented := false }
#guard !statementDutyBreached true (.motorVehicle 150) (date 2026 3 1) true (some {})
#guard statementDutyBreached true (.motorVehicle 150) (date 2026 3 1) true none
#guard statementDutyBreached true (.motorVehicle 150) (date 2026 3 1) true
  (some { informedOfConsequences := false })
#guard !statementDutyBreached true (.motorVehicle 150) (date 2026 3 1) false none
#guard !statementDutyBreached true (.watercraft 10) (date 2026 3 1) true none
#guard !statementDutyBreached false (.motorVehicle 150) (date 2026 3 1) true none
#guard statementDutyBreached true (.motorVehicle 150) (date 2021 9 1) true none
#guard !statementDutyBreached true (.motorVehicle 150) (date 2021 8 31) true none

/-! ## § 724.017(a), (c): who may take blood -/

inductive EmsLevel where
  | basic | intermediate | paramedic
  deriving DecidableEq, Repr

/-- The authorization (c) speaks of, and who gave it. -/
structure Authorization where
  /-- "medical director" means "a licensed physician ..." -/
  licensedPhysician : Bool := true
  /-- "... who supervises the provision of emergency medical services by a public
  or private entity" -/
  supervisesEms : Bool := true
  /-- (1) the entity "provides those services" -/
  entityProvides : Bool := true
  /-- (2) how many EMT-intermediates or paramedics the entity employs. -/
  entityEmploys : Nat := 1
  /-- The director is that "for the entity that employs the technician". -/
  forEmployer : Bool := true
  deriving DecidableEq, Repr

structure Taker where
  physician : Bool := false
  /-- (a)(2) "a qualified technician": undefined. -/
  qualifiedTechnician : Bool := false
  registeredNurse : Bool := false
  vocationalNurse : Bool := false
  /-- The level at which the person is "licensed or certified" as an emergency
  medical technician, if at all. -/
  ems : Option EmsLevel := none
  authorization : Option Authorization := none
  deriving DecidableEq, Repr

/-- (c): "medical director". -/
def isMedicalDirector (a : Authorization) : Bool :=
  a.licensedPhysician && a.supervisesEms && a.entityProvides && 1 ≤ a.entityEmploys

/-- An "emergency medical technician-intermediate or ... paramedic". -/
def isIntermediateOrParamedic (t : Taker) : Bool :=
  t.ems == some .intermediate || t.ems == some .paramedic

/-- (c): "only if authorized by the medical director for the entity that employs"
the technician. -/
def authorizedUnderC (t : Taker) : Bool :=
  isIntermediateOrParamedic t &&
    t.authorization.any fun a => isMedicalDirector a && a.forEmployer

/-- (a)(1)–(4). -/
def listedWithoutEms (t : Taker) : Bool :=
  t.physician || t.qualifiedTechnician || t.registeredNurse || t.vocationalNurse

/-- (a): "Only the following may take a blood specimen". A choice: any one listed
capacity suffices, so (c) limits only the technician's capacity under (a)(5)
(`CaseLaw.dualCapacity`). -/
def mayTake (t : Taker) : Bool := listedWithoutEms t || authorizedUnderC t

/-- The other reading of (c): no licensed or certified EMT-intermediate or
paramedic takes blood without the director's authorization. -/
def mayTakeReadingC (t : Taker) : Bool :=
  mayTake t && (!isIntermediateOrParamedic t || authorizedUnderC t)

/-- On what the blood is taken. -/
inductive Basis where
  /-- "at the request or order of a peace officer under this chapter". -/
  | officerRequestOrOrder
  /-- "pursuant to a search warrant as provided by this chapter" (§ 724.012(e)). -/
  | chapterWarrant
  /-- A warrant the chapter does not provide. -/
  | otherWarrant
  deriving DecidableEq, Repr

/-- The reach of (a), (a-1), the protocol of (c), and of (b) and (d), which say
"under this chapter". A choice: a § 724.012(e) warrant draw is a draw under this
chapter; another warrant's is not (`CaseLaw.warrantDraw`). -/
def underChapter (b : Basis) : Bool := b != .otherWarrant

structure Draw where
  taker : Taker
  basis : Basis := .officerRequestOrOrder
  /-- (a-1): "taken in a sanitary place". -/
  sanitaryPlace : Bool := true
  /-- (c): taken "according to a protocol developed by the medical director". -/
  protocolFollowed : Bool := true
  /-- (c-2)(1). -/
  officerObserved : Bool := true
  /-- (c-2)(2): "immediately take possession". -/
  officerTookPossessionAtOnce : Bool := true
  deriving DecidableEq, Repr

/-- (a). -/
def subsectionAMet (d : Draw) : Bool := !underChapter d.basis || mayTake d.taker

/-- (a-1). -/
def subsectionA1Met (d : Draw) : Bool := !underChapter d.basis || d.sanitaryPlace

/-- (c), second sentence: the protocol binds one who draws as a technician. -/
def protocolMet (d : Draw) : Bool :=
  !underChapter d.basis || listedWithoutEms d.taker || !isIntermediateOrParamedic d.taker ||
    d.protocolFollowed

/-- (c-2): "If a licensed or certified" EMT-intermediate or paramedic takes the
specimen "at the request or order of a peace officer", "a peace officer must"
observe and immediately take possession. It turns on the certificate, not the
capacity. A choice: (c-2) does not say "under this chapter", so `basis` is not
asked, and a draw on any warrant counts as one at an officer's request or order
(`CaseLaw.custodyUnderWarrant`). -/
def custodyDutyMet (d : Draw) : Bool :=
  !isIntermediateOrParamedic d.taker ||
    (d.officerObserved && d.officerTookPossessionAtOnce)

/-- An authorized paramedic. -/
def paramedic : Taker := { ems := some .paramedic, authorization := some {} }

/-- A registered nurse also certified as a paramedic, with no authorization. -/
def nurseParamedic : Taker := { registeredNurse := true, ems := some .paramedic }

#guard isMedicalDirector {} && !isMedicalDirector { licensedPhysician := false }
#guard !isMedicalDirector { entityEmploys := 0 }
#guard isIntermediateOrParamedic paramedic && !isIntermediateOrParamedic { ems := some .basic }
#guard authorizedUnderC paramedic
#guard !authorizedUnderC { paramedic with authorization := none }
#guard !authorizedUnderC { paramedic with authorization := some { forEmployer := false } }
#guard !authorizedUnderC { ems := some .basic, authorization := some {} }
#guard listedWithoutEms { physician := true } && listedWithoutEms { vocationalNurse := true }
#guard mayTake paramedic && mayTake { qualifiedTechnician := true } && !mayTake {}
#guard !mayTakeReadingC nurseParamedic && mayTakeReadingC paramedic
#guard underChapter .chapterWarrant && !underChapter .otherWarrant
#guard subsectionAMet { taker := paramedic } && !subsectionAMet { taker := {} }
#guard subsectionAMet { taker := {}, basis := .otherWarrant }
#guard !subsectionA1Met { taker := paramedic, sanitaryPlace := false }
#guard !protocolMet { taker := paramedic, protocolFollowed := false }
#guard protocolMet { taker := nurseParamedic, protocolFollowed := false }
#guard !custodyDutyMet { taker := nurseParamedic, officerObserved := false }
#guard custodyDutyMet { taker := { physician := true }, officerObserved := false }
#guard !custodyDutyMet { taker := paramedic, basis := .otherWarrant, officerTookPossessionAtOnce := false }

/-! ## § 724.017(b): immunity, discipline and negligence -/

inductive Actor where
  /-- "the person who takes the blood specimen". -/
  | taker
  /-- "the facility that employs the person who takes" it. -/
  | employingFacility
  /-- "the hospital where the blood specimen is taken". -/
  | hospital
  | someoneElse
  deriving DecidableEq, Repr

def coveredActor (a : Actor) : Bool := a != .someoneElse

inductive Claim where
  /-- "damages arising from the taking of the blood specimen", without negligence. -/
  | damagesFromTaking
  /-- "liability for negligence in the taking", which (b) does not relieve. -/
  | negligenceInTaking
  | unrelated
  deriving DecidableEq, Repr

/-- (b): "If the blood specimen was taken according to recognized medical
procedures ... immune from civil liability". (b) names "the person who takes the
blood specimen under this chapter", and `basis` covers "at the request or order
of the peace officer or pursuant to a search warrant as provided by this
chapter", so another warrant's draw is outside it (`underChapter`). A choice:
the taker's standing under (a) is not a further condition
(`CaseLaw.unlistedTakerImmunity`). -/
def civilImmunity (recognizedProcedures : Bool) (who : Actor) (basis : Basis) (c : Claim) : Bool :=
  recognizedProcedures && coveredActor who && underChapter basis && c == .damagesFromTaking

/-- (b): "and is not subject to discipline by any licensing or accrediting agency
or body". A choice: for the same draws, and the negligence sentence, which speaks
of "liability", does not lift it (`CaseLaw.negligenceAndDiscipline`). -/
def disciplineBarred (recognizedProcedures : Bool) (who : Actor) (basis : Basis) : Bool :=
  recognizedProcedures && coveredActor who && underChapter basis

inductive Circumstance where
  | objected | resisting | otherFact
  deriving DecidableEq, Repr

/-- (b), last sentence: taking from one who objects or resists "does not in itself
constitute negligence and may not be considered evidence of negligence". -/
def mayBeEvidenceOfNegligence (c : Circumstance) : Bool := c == .otherFact

#guard coveredActor .hospital && !coveredActor .someoneElse
#guard civilImmunity true .taker .officerRequestOrOrder .damagesFromTaking
#guard civilImmunity true .hospital .chapterWarrant .damagesFromTaking
#guard !civilImmunity false .taker .officerRequestOrOrder .damagesFromTaking
#guard !civilImmunity true .taker .officerRequestOrOrder .negligenceInTaking
#guard !civilImmunity true .taker .otherWarrant .damagesFromTaking
#guard !civilImmunity true .someoneElse .officerRequestOrOrder .damagesFromTaking
#guard disciplineBarred true .employingFacility .officerRequestOrOrder
#guard !disciplineBarred false .taker .officerRequestOrOrder
#guard !mayBeEvidenceOfNegligence .objected && !mayBeEvidenceOfNegligence .resisting
#guard mayBeEvidenceOfNegligence .otherFact

/-! ## § 724.017(c-1), (d) -/

/-- The three things of (c-1), each with the words that condition it. -/
inductive RefusalAct where
  /-- (1): go to the person "solely for the purpose of taking that blood specimen". -/
  | goToPerson (solelyToDraw : Bool)
  /-- (2): take it, where the technician "reasonably believes" that doing so
  "would impair or interfere with" patient care or other duties. -/
  | takeSpecimen (reasonablyBelievesInterferes : Bool)
  /-- (3): "provide the equipment or supplies". -/
  | provideEquipment
  deriving DecidableEq, Repr

/-- (c-1): a protocol "may address whether" a technician "engaged in the
performance of official duties is entitled to refuse to" do one of these. The
subsection grants no right itself. -/
def protocolMayAddress (onOfficialDuty : Bool) (act : RefusalAct) : Bool :=
  onOfficialDuty &&
    match act with
    | .goToPerson solely => solely
    | .takeSpecimen interferes => interferes
    | .provideEquipment => true

/-- (d): "A person whose blood specimen is taken under this chapter in a hospital
is not considered to be present in the hospital for medical screening or
treatment unless the appropriate hospital personnel determine that" it is
required. `none`: (d) does not speak, the draw not being under this chapter
(`underChapter`) or not in a hospital. -/
def presentForCare (basis : Basis) (takenInHospital personnelDetermineRequired : Bool) :
    Option Bool :=
  if underChapter basis && takenInHospital then some personnelDetermineRequired else none

#guard protocolMayAddress true (.goToPerson true) && !protocolMayAddress true (.goToPerson false)
#guard protocolMayAddress true (.takeSpecimen true) && !protocolMayAddress true (.takeSpecimen false)
#guard protocolMayAddress true .provideEquipment && !protocolMayAddress false .provideEquipment
#guard presentForCare .officerRequestOrOrder true false == some false
#guard presentForCare .chapterWarrant true true == some true
#guard presentForCare .officerRequestOrOrder false true == none
#guard presentForCare .otherWarrant true false == none

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.TN, "724.011"), (.TN, "724.015"), (.TN, "724.017"), (.TN, "724.001"), (.TN, "724.002"),
   (.TN, "724.012"), (.TN, "724.013"), (.TN, "724.014"), (.TN, "724.035"), (.TN, "724.041"),
   (.TN, "724.042"), (.TN, "1.002"), (.GV, "311.014"), (.AL, "106.041"), (.CR, "38.50")]

#guard citesExist cites

/-- **Deemed consent is to breath or blood only.** -/
theorem no_deemed_consent_to_other (a : Arrest) : deemedConsent a .other = false := by
  have h : (Specimen.other == .breath || Specimen.other == .blood) = false := by decide
  simp only [deemedConsent, h, Bool.and_false]

/-- **No arrest, no deemed consent.** -/
theorem arrest_needed (a : Arrest) (s : Specimen) (h : a.arrested = false) :
    deemedConsent a s = false := by
  simp [deemedConsent, describedByA, h]

/-- **Consent reaches further than the warnings.** A 10 horsepower boat: the
operator is deemed to consent, but § 724.015 does not apply to the arrest. -/
theorem small_boat (i : Informing) :
    deemedConsent smallBoat .blood = true ∧
      warningDutyBreached true (.watercraft 10) i = false := by
  have h : suspensionProvisionsApply (.watercraft 10) = false := by decide
  exact ⟨by decide, by simp [warningDutyBreached, h]⟩

/-- **§ 724.013's bar, read with § 724.002, does not reach a small boat.** -/
theorem small_boat_no_statutory_bar (s : LanesSignalsAndSpecimens.Stop) :
    barredByRefusal (.watercraft 10) s = false := by
  have h : suspensionProvisionsApply (.watercraft 10) = false := by decide
  simp [barredByRefusal, h]

/-- **One form is never enough for the duty**, whatever a court does about it. -/
theorem one_form_not_enough (i : Informing) (h : i.orallyAt = none ∨ i.inWritingAt = none) :
    warningDutyMet i = false := by
  rcases h with h | h <;> simp [warningDutyMet, informedOrally, informedInWriting, h]

/-- **A submitting adult below the level is warned of no suspension.** -/
theorem adult_below_level (age : Nat) (detectable : Bool) (h : 21 ≤ age) :
    warnedFloor age false detectable false = 0 := by
  have h' : ¬ age < 21 := by omega
  simp [warnedFloor, a2Floor, a4Floor, a5Floor, h']

/-- **A refusal's warned floor is 180 days at every age.** -/
theorem refusal_floor (age : Nat) (detectable atLevel : Bool) :
    warnedFloor age true detectable atLevel = 180 := by
  simp only [warnedFloor, a2Floor, a4Floor, a5Floor]
  split <;> simp_all <;> split <;> simp_all

/-- **The 180 days of (a)(2) are kept**: the period § 724.035 gives, with or
without a prior contact, is never shorter. -/
theorem refusal_period_at_least_warned (f : RefusalLicenseSuspension.Facts) (d : Day) :
    d.plus (a2Floor true) ≤ RefusalLicenseSuspension.periodEnd f d := by
  have h : d.plus 730 ≤ plusYears d 2 := (plusMonths_bounds d).2.2.2.2.1
  have hf : a2Floor true = 180 := rfl
  rw [hf]
  unfold RefusalLicenseSuspension.periodEnd
  split
  · exact Nat.le_trans (show d.n + 180 ≤ d.n + 730 by omega) h
  · exact Nat.le_refl _

/-- **The demand is never due before the 15th day.** -/
theorem hearing_at_least_15 (holiday : Holidays) (noticed : Day) :
    noticed.plus 15 ≤ hearingDemandDue holiday noticed :=
  Day.le_rollPast _ _ _

/-- **An EMT-basic with no other capacity may not take blood**, authorized or not. -/
theorem basic_may_not (t : Taker) (h : t.ems = some .basic) (h' : listedWithoutEms t = false) :
    mayTake t = false := by
  have hi : isIntermediateOrParamedic t = false := by
    unfold isIntermediateOrParamedic; rw [h]; decide
  simp [mayTake, authorizedUnderC, h', hi]

/-- **Two answers**: a nurse who is also an unauthorized paramedic is listed by
(a)(3), yet (c) says such a paramedic "may take a blood specimen only if
authorized". -/
theorem nurse_paramedic_two_answers :
    mayTake nurseParamedic = true ∧ mayTakeReadingC nurseParamedic = false := by decide

/-- **Negligence is never immune.** -/
theorem negligence_not_immune (r : Bool) (who : Actor) (b : Basis) :
    civilImmunity r who b .negligenceInTaking = false := by
  have h : (Claim.negligenceInTaking == .damagesFromTaking) = false := by decide
  simp only [civilImmunity, h, Bool.and_false]

namespace CaseLaw

/-- `suspensionProvisionsApply`. -/
def horsepowerReach : OpenQuestion where
  sections := [(.TN, "724.002"), (.TN, "724.015")]
  question := "In 'motor vehicle or watercraft powered with an engine having a manufacturer's \
    rating of 50 horsepower or above', does the rating limit motor vehicles too?"
  assumed := "No, watercraft only, as § 724.042(2) words it."

theorem horsepowerReach_settled : Settled horsepowerReach := sorry

/-- `warningDutyMet`, `warningDutyBreached`. -/
def oneFormOnly : OpenQuestion where
  sections := [(.TN, "724.015")]
  question := "§ 724.015(a) requires the information 'orally and in writing' before the request. \
    Is a person told in only one of those ways nonetheless properly warned, so that a refusal \
    or consent has its usual consequences?"
  assumed := "The duty needs both (`warningDutyMet`); what a breach does is not computed."

theorem oneFormOnly_settled : Settled oneFormOnly := sorry

/-- `mayTake` against `mayTakeReadingC`. -/
def dualCapacity : OpenQuestion where
  sections := [(.TN, "724.017")]
  question := "May a physician, nurse or qualified technician who is also an EMT-intermediate or \
    paramedic, without the medical director's authorization, take blood under § 724.017?"
  assumed := "Yes: the other listed capacity suffices, and the protocol does not bind it."

theorem dualCapacity_settled : Settled dualCapacity := sorry

/-- `underChapter`. -/
def warrantDraw : OpenQuestion where
  sections := [(.TN, "724.017"), (.TN, "724.012")]
  question := "Do § 724.017(a), (a-1), (b) and (d) reach blood taken under a search warrant?"
  assumed := "Under a warrant this chapter provides, yes. Under any other, (a), (a-1) and the \
    protocol of (c) impose nothing, (b) gives no immunity and bars no discipline, and (d) does \
    not speak."

theorem warrantDraw_settled : Settled warrantDraw := sorry

/-- `custodyDutyMet`. -/
def custodyUnderWarrant : OpenQuestion where
  sections := [(.TN, "724.017")]
  question := "§ 724.017(c-2) applies when a technician takes blood 'at the request or order of a \
    peace officer', without saying 'under this chapter'. Does it apply to a draw on a warrant, \
    including one this chapter does not provide?"
  assumed := "Yes: on any warrant an officer must observe and take possession."

theorem custodyUnderWarrant_settled : Settled custodyUnderWarrant := sorry

/-- `sb335Effective`, `requiredWarnings`, `statementDutyBreached`. -/
def otherSpecimenRequest : OpenQuestion where
  sections := [(.TN, "724.015"), (.TN, "724.011")]
  question := "S.B. 335 § 3(d) applies its change to § 724.015 to 'a request for the taking of a \
    breath or blood specimen' on or after September 1, 2021. Do § 724.015(a)(8) and (b) reach \
    a later request for another type of specimen?"
  assumed := "Yes: only the day of the request is asked."

theorem otherSpecimenRequest_settled : Settled otherSpecimenRequest := sorry

/-- `civilImmunity`. -/
def unlistedTakerImmunity : OpenQuestion where
  sections := [(.TN, "724.017")]
  question := "§ 724.017(b) immunizes 'the person who takes the blood specimen under this \
    chapter'. Is a person not listed in (a) who follows recognized procedures immune?"
  assumed := "Yes: only recognized procedures are a condition (`civilImmunity`)."

theorem unlistedTakerImmunity_settled : Settled unlistedTakerImmunity := sorry

/-- `disciplineBarred`. -/
def negligenceAndDiscipline : OpenQuestion where
  sections := [(.TN, "724.017")]
  question := "§ 724.017(b) keeps 'liability for negligence'. May a licensing body still \
    discipline for a negligent draw made according to recognized medical procedures?"
  assumed := "No: the proviso speaks of liability only."

theorem negligenceAndDiscipline_settled : Settled negligenceAndDiscipline := sorry

end CaseLaw

end TxLaw.Rules.TN.SpecimenConsentAndTaking
