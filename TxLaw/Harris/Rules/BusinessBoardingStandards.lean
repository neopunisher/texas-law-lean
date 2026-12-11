import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 28, Appendix A: Texas Boarding House Model Standards

The model standards HHSC published under Health and Safety Code § 260.003,
which the county's boarding home regulations make mandatory for a Class 1
permit (Order of 1-26-2021, app. A; Order of 9-14-2021): the definitions, and
Standards 1–7 (construction, sanitation, incidents and resident safety,
assistance with medication, staff training, criminal history, assessment of
residents). Written from `data/derived/harris/text.jsonl` in the three passes
of `TxLaw.Rules.Theft`:

1. **Types** – the facts the standards ask about.
2. **The text, clause by clause** – each test named after its standard and
   paragraph (paragraphs lettered and numbered in reading order, since the
   source prints no letters except "E." in Standard 6).
3. **Statements and proofs** – what follows, and where the text is open or
   disagrees with itself.

Units: lengths in inches, areas in square feet, temperatures in degrees
Fahrenheit (`Int`, since frozen food is held at 0 °F "or below"), times of day
in minutes after midnight, periods in hours, days or months as named.

Qualitative duties ("kept clean", "in good repair") are modelled as `Bool`
facts a finder of fact supplies; the standards' content is which facts must
hold, when, and with what numbers.

Values the text leaves to other documents are parameters, with the document
named: the local zoning, building, fire, health and accessibility codes
(Standard 1 ¶ B), "the requirements of the local fire authority", the
county's medication-disposal requirements (Standard 4), the American Red Cross
food, water and first-aid recommendations and the USDA daily allowances
(Standard 2), and the manner the county specifies for paying criminal history
fees (Standard 6 ¶ B).

Findings stated as theorems rather than settled silently:
* "Personal care services" includes "the assistance with or supervision of
  medication", while a boarding home facility may provide "assistance with
  self-administration of medication but does not provide personal care
  services". Read literally, a home that assists with self-administration
  provides personal care and is not a boarding home facility
  (`literal_reading_excludes_med_assist`); the carve-out reading is the one
  Standard 4 presupposes (`readings_differ_on_med_assist`).
* Standard 1 requires a dining room of "not less than 70 square feet"; its
  kitchen paragraph requires "a minimum floor space of 60 square feet for
  dining area" (`dining_minimums_differ`).
* Standard 3 ¶ C gives residents access within 48 hours to "the inspection
  records as described in A (1)"; ¶ A(1) describes injury and incident
  documentation, not inspection records, which are the Standard 1 file
  (`access_cross_reference_readings_differ`).
* Standard 4 bars assistance to "minors", but a "person with a disability" may
  be under 18 with the disabilities of minority removed; such a resident counts
  toward a boarding home but, if "minor" means under 18, cannot be assisted
  (`emancipated_minor_counts_but_cannot_be_assisted`).
* Standard 6 ¶ A says a permit "may be denied" for a ¶ C or ¶ D conviction,
  ¶ C that a ¶ C conviction "will disqualify" (`c_mandatory_a_discretionary`).
  ¶ A also reaches an owner whose employee has a ¶ D conviction though ¶ D
  bars that person only from direct-contact positions
  (`a_reaches_beyond_d`).
* Standard 6 ¶ C bars for life on a Class B misdemeanor (indecent exposure),
  while ¶ D bars a felony not in ¶ C only for five years
  (`misdemeanor_permanent_felony_temporary`).
* Standard 6 ¶ E: a check "completed within the past two years, and ...
  repeated every year thereafter" (`check_readings_differ`).
* Standard 7 ¶ D attaches duties only to inability to perform the personal
  care elements of ¶ C, not the medication elements of ¶ B, though ¶ A says
  both are assessed (`medication_failure_triggers_no_duty`).
* Standard 3 ¶ D repeats Standard 1's telephone rule as "should"; Standard 1's
  "must" controls (`telephone_rule_must`).
* Standard 7's DFPS number is printed "1800-252-5400".

Not modelled: the Texas Register publication itself, the content of the
abuse/neglect/exploitation definitions beyond who must commit them, and which
other codes apply. A reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BusinessBoardingStandards

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The services a boarding home facility may provide (Definitions,
"Boarding home facility" (2)). -/
inductive Service where
  | communityMeals | lightHousework | mealPreparation | transportation
  | groceryShopping | moneyManagement | laundry
  /-- "assistance with self-administration of medication" -/
  | selfAdminMedAssist
  deriving DecidableEq, Repr

/-- The kinds of "personal care services" (Definitions). -/
inductive PersonalCare where
  /-- (1) "assistance with meals, dressing, movement, bathing, or other
  personal needs or maintenance" -/
  | personalNeeds
  /-- (2) "the administration of medication by a person licensed to administer
  medication" -/
  | licensedAdministration
  /-- (2) "or the assistance with or supervision of medication" -/
  | medAssistOrSupervision
  /-- (3) "general supervision or oversight of the physical and mental
  well-being" of a person who needs it. -/
  | generalSupervision
  deriving DecidableEq, Repr

/-- A person lodged (Definitions, "Elderly person", "Person with a
disability"). -/
structure Person where
  age : Nat
  /-- "a mental, physical, or developmental disability that substantially
  impairs the person's ability to provide adequately for the person's care or
  protection" -/
  impairingDisability : Bool := false
  /-- "has had the disabilities of minority removed" -/
  minorityRemoved : Bool := false
  /-- "related to the owner of the establishment by blood or marriage" -/
  relatedToOwner : Bool := false
  deriving DecidableEq, Repr

/-- An establishment, for the boarding home facility definition. -/
structure Establishment where
  lodgers : List Person
  services : List Service
  /-- Services the establishment actually performs that fall in a personal
  care category, as the operator describes them. -/
  care : List PersonalCare := []
  deriving DecidableEq, Repr

/-- The listed kinds of event in "injury, incident or unusual accident". -/
inductive EventKind where
  | abuseNeglectExploitationAllegation | death | riskyAbsence | fire
  | criminalAct | residentAltercation
  deriving DecidableEq, Repr

/-- An event at a boarding home (Definitions, "injury, incident or unusual
accident"). -/
structure Event where
  /-- "resulted in a change in the resident's physical or mental status" -/
  statusChanged : Bool
  /-- "occurred in the boarding home facility or on the grounds" -/
  onPremises : Bool
  /-- "requires intervention by a private or public entity responsible for
  physical or mental health services" -/
  needsOutsideHealthIntervention : Bool
  /-- One of the listed events requiring "resident safety and protection
  measures", if it is one. -/
  kind : Option EventKind := none
  deriving DecidableEq, Repr

/-- Who did an act, for the Human Resources Code § 48.002 definitions quoted
in the Definitions. -/
inductive Actor where
  | caretaker | familyMember | ongoingRelationship | stranger | self
  deriving DecidableEq, Repr

/-- A sleeping room (Standard 1 ¶ M). -/
structure SleepingRoom where
  occupants : Nat
  areaSqFt : Nat
  ceilingIn : Nat
  /-- Least spacing between beds side by side or end to end, inches; `none`
  if there is only one bed. -/
  bedSpacingIn : Option Nat := none
  /-- Shortest bed length and width, inches. -/
  bedLengthIn : Nat
  bedWidthIn : Nat
  /-- Springs, mattress and mattress cover as required. -/
  bedding : Bool := true
  /-- Pillow, pillowcase, two sheets, cover, cleaned weekly; extra linens. -/
  linens : Bool := true
  /-- Lockable chest of drawers or equivalent. -/
  lockableDrawers : Bool := true
  chairs : Nat := 1
  /-- End tables adjacent to beds, and the number of beds. -/
  endTables : Nat := 1
  beds : Nat := 1
  hangingSpace : Bool := true
  clothingOnFloor : Bool := false
  toiletries : Bool := true
  /-- "access to emergency exit without passing through another sleeping
  room" -/
  exitWithoutOtherRoom : Bool := true
  /-- Accessibility for non-ambulatory and limited-mobility residents. -/
  accessible : Bool := true
  deriving DecidableEq, Repr

/-- The inspections Standard 1 ¶ T requires. -/
inductive Inspection where
  | fireAuthority | alarmSystem | kitchenHealth | gasPipePressure
  | extinguishers | lpGas
  deriving DecidableEq, Repr

/-- A boarding home's building and equipment (Standard 1). Codes compliance is
a parameter-like fact: which codes apply lives in the local zoning and building
codes, the federal, state and local fire and health codes, and the federal and
state accessibility regulations, none of which is in this text. -/
structure Building where
  meetsZoningBuilding : Bool := true
  meetsFireCodes : Bool := true
  meetsHealthCodes : Bool := true
  meetsAccessibility : Bool := true
  isMobileHome : Bool := false
  doorsFitAndWork : Bool := true
  privacyLocks : Bool := true
  closetsOpenFromInside : Bool := true
  bathroomLocksOpenable : Bool := true
  pathwaysLitAndWide : Bool := true
  electricSafe : Bool := true
  heatingCoolingSafe : Bool := true
  /-- Temperatures of rooms intended for human occupancy, °F. -/
  roomTemps : List Int
  waterHeaterSafe : Bool := true
  /-- Water temperatures at every required sink, basin, tub or shower, °F. -/
  waterTemps : List Int
  /-- Per habitable room: an openable window or other ventilating device. -/
  roomsVentilated : Bool := true
  exteriorLocksOpenFromInside : Bool := true
  windowsOpenWithoutTools : Bool := true
  windowsMeetEgressCode : Bool := true
  /-- Height of the bottom of each window opening above the floor, inches. -/
  sillHeightsIn : List Nat
  sleepingRooms : List SleepingRoom
  furnishingsClean : Bool := true
  residents : Nat
  /-- Fixtures counted per building: toilets, lavatories, tubs or showers. -/
  toilets : Nat
  lavatories : Nat
  bathsOrShowers : Nat
  fixturesOnEachFloor : Bool := true
  fixturesReachableInside : Bool := true
  telephone24h : Bool := true
  emergencyNumbersPosted : Bool := true
  washers : Nat
  dryers : Nat
  laundryVentedOutsideKitchen : Bool := true
  communalRoom : Bool := true
  diningSameFloorNearKitchen : Bool := true
  diningReachable : Bool := true
  diningAreaSqFt : Nat
  diningChairs : Nat
  /-- Linear feet of dining table. -/
  diningTableFt : Nat
  kitchenReachable : Bool := true
  foodPrepSqFt : Nat
  /-- Kitchen floor area and whether dining is attached to it. -/
  kitchenSqFt : Nat
  kitchenWithDining : Bool := false
  sinkCompartments : Nat
  gasOrElectricStove : Bool := true
  foodCabinet : Bool := true
  kitchenEquipped : Bool := true
  fireExits : Bool := true
  writtenEvacuationPlan : Bool := true
  evacuationPlanPosted : Bool := true
  flammablesStoredInside : Bool := false
  extinguishersAccessible : Bool := true
  /-- Days since extinguishers were last checked and months since last
  recharged by a certified person. -/
  extinguisherCheckDays : Nat
  extinguisherRechargeMonths : Nat
  /-- "in accordance with requirements of the local fire authority" (a
  parameter: those requirements are not in this text). -/
  meetsLocalFireAuthority : Bool := true
  smokeDetectorsHardwiredEverywhere : Bool := true
  hearingImpairedResident : Bool := false
  visualSmokeDetector : Bool := false
  coDetectorsNearSleeping : Bool := true
  /-- Hours after arrival each resident was shown the exits (the largest). -/
  exitOrientationHours : Nat
  /-- Months since the last passing inspection of each kind; `none` if never. -/
  inspectionAge : Inspection → Option Nat
  inspectionFileOnSite : Bool := true
  inspectionsClear : Bool := true

/-- Sanitation and food facts (Standard 2). -/
structure Sanitation where
  premisesClean : Bool := true
  goodRepair : Bool := true
  wallsSound : Bool := true
  openingsTight : Bool := true
  waterSafeTCEQ : Bool := true
  plumbingSound : Bool := true
  usesWell : Bool := false
  /-- Months since the last water sample to the permit-issuing entity. -/
  wellSampleMonths : Nat := 0
  /-- Coliform shown, and days from receipt of the results to the re-sample. -/
  coliformResampleDays : Option Nat := none
  garbageContained : Bool := true
  pestsExterminated : Bool := true
  bathroomsClean : Bool := true
  bathroomsSupplied : Bool := true
  nonSlipAndPrivacy : Bool := true
  kitchenClean : Bool := true
  prepSurfaceProper : Bool := true
  fridgeWithThermometer : Bool := true
  meetsSanitaryCodes : Bool := true
  linensHandled : Bool := true
  poisonsHandled : Bool := true
  utensilsSanitized : Bool := true
  foodSound : Bool := true
  /-- Highest temperature of perishable cold food, °F. -/
  coldFoodMax : Int := 41
  /-- Lowest temperature of hot food ready to serve, °F. -/
  hotFoodMin : Int := 140
  /-- Highest freezer temperature, °F. -/
  freezerMax : Int := 0
  containersLabeled : Bool := true
  /-- Meets "the USDA recommended daily allowances" (a parameter: the
  allowances are not in this text). -/
  meetsUSDA : Bool := true
  /-- Non-service animals in food or utensil areas. -/
  animalsInFoodAreas : Bool := false
  /-- Meals served on a day: start times in minutes after midnight, and how
  many are hot. -/
  mealStarts : List Nat
  hotMeals : Nat
  regularHours : Bool := true
  sufficientMeals : Bool := true
  /-- Minutes from the start of the evening meal to the start of the next
  morning meal. -/
  overnightGapMin : Nat
  dietAlternatives : Bool := true
  scheduleDailyPosted : Bool := true
  foodHandlersSanitary : Bool := true
  contagiousHandlerAssigned : Bool := false
  /-- A valid food handling permit for this facility in the owner/operator's
  name. -/
  foodPermit : Bool := true
  /-- Staff prepare residents' meals, and all such staff hold food-handler's
  permits. -/
  staffCook : Bool := true
  cooksPermitted : Bool := true
  /-- Food, water and first aid "as recommended by the American Red Cross" (a
  parameter: the recommendations are not in this text). -/
  redCrossSupply : Bool := true
  redCrossFirstAid : Bool := true
  deriving DecidableEq, Repr

/-- Standard 3 ¶ A: one documented injury, incident or unusual accident. Each
field is whether the record has the item. -/
structure IncidentRecord where
  dateTime : Bool
  description : Bool
  treatment : Bool
  /-- Steps taken, required "if a problem at the boarding home facility
  resulted in" the event. -/
  preventionSteps : Bool
  facilityCaused : Bool
  guardianNotifiedWhen : Bool
  deriving DecidableEq, Repr

/-- Standard 3 ¶ G: acts that are a financial conflict of interest. -/
inductive FinancialAct where
  | borrowFromResident | lendToResident | witnessWillAsBeneficiary
  | commingleFunds | becomeGuardianConservatorOrPOA
  /-- Acting as representative payee or helping with money management,
  allowed under ¶ H. -/
  | representativePayee
  | other
  deriving DecidableEq, Repr

/-- Standard 3 ¶ H: an owner/operator's representative-payee bookkeeping. -/
structure PayeeRecords where
  separateRecords : Bool
  itemized : Bool
  receipts : Bool
  budgetWithResident : Bool
  nonRoutineDiscussed : Bool
  deriving DecidableEq, Repr

/-- Records a resident may ask to see (Standard 3 ¶¶ C, H(5)). -/
inductive RecordKind where
  /-- Injury, incident and accident documentation (Standard 3 ¶ A). -/
  | incidentDocs
  /-- The inspection file of Standard 1 ¶ T. -/
  | inspectionFile
  /-- Representative-payee financial records (Standard 3 ¶ H). -/
  | financial
  deriving DecidableEq, Repr

/-- Acts of medication help (Standard 4 ¶ B). -/
inductive MedAct where
  | remind | openContainer | removeFromContainer | placeInHandOrSurface
  | refillReminder
  /-- Anything else: administering, injecting, deciding dosage. -/
  | other
  deriving DecidableEq, Repr

/-- Medication storage (Standard 4 ¶¶ C–H). -/
structure MedStorage where
  allLocked : Bool := true
  central : Bool := false
  staffAlwaysAvailable : Bool := true
  separatedPerResident : Bool := true
  needsRefrigeration : Bool := false
  lockedRefrigeration : Bool := true
  externalSeparate : Bool := true
  poisonsLabeledSeparate : Bool := true
  storesControlled : Bool := false
  diversionPolicy : Bool := false
  deriving DecidableEq, Repr

/-- The initial training topics of Standard 5 ¶ A. -/
inductive Topic where
  | employerRules | abuseReporting | residentRights | emergencyContact
  | complaintProcess | medAssist | injuryPrevention | disasterPlan
  | nutrition | sanitation | laundry | housework
  deriving DecidableEq, Repr

/-- The grade of a conviction (Standard 6). -/
inductive Grade where
  | felony | classA | classB | classC
  deriving DecidableEq, Repr

/-- The offenses Standard 6 names, by the Penal Code provision; a conviction
"under the laws of another state, federal law, or the Uniform Code of Military
Justice for an offense containing elements that are substantially similar" is
entered as the Texas offense it is similar to (¶ C(26), ¶ D(6)). -/
inductive Offense where
  | homicide | kidnapping | continuousSexualAbuse | indecencyWithChild
  | sexualAssault | aggravatedAssault | injuryToVulnerable | abandoningChild
  | aidingSuicide | agreementToAbduct | saleOfChild | arson | robbery
  | aggravatedRobbery | indecentExposure | educatorRelationship
  | improperPhotography | deadlyConduct | aggravatedSexualAssault
  | terroristicThreat | onlineSolicitation | moneyLaundering | medicaidFraud
  | animalCruelty | burglary | theft
  | assault | misapplicationFiduciary | documentByDeception
  | falsePeaceOfficerId
  /-- § 42.01(a) disorderly conduct, by the subdivision of (a). -/
  | disorderlyConduct (subdivision : Nat)
  | other
  deriving DecidableEq, Repr

/-- A conviction, with complete years since the date of conviction. -/
structure Conviction where
  offense : Offense
  grade : Grade
  yearsSince : Nat
  deriving DecidableEq, Repr

/-- What Standard 7 ¶¶ B–C assess. -/
structure Assessment where
  /-- ¶ B: identify the name; give a reason (or decline); distinguish color or
  shape; prepare the dose; confirm the time; read labels — "with little
  assistance". -/
  medElementsOk : Bool
  /-- ¶ C: eat independently, bathe, dress, move and transfer. -/
  eats : Bool
  bathes : Bool
  dresses : Bool
  transfers : Bool
  /-- ¶ E: "outside professional services that meet the resident's need". -/
  outsideServicesMeetNeeds : Bool := false
  /-- ¶ D: the owner/operator "believes that a higher level of care is needed". -/
  believesHigherCareNeeded : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Definitions -/

/-- "Elderly person means a person who is 65 years of age or older." -/
def Person.elderly (p : Person) : Bool := 65 ≤ p.age

/-- "Person with a disability": an impairing disability, and 18 or older or
under 18 with the disabilities of minority removed. -/
def Person.withDisability (p : Person) : Bool :=
  p.impairingDisability && (18 ≤ p.age || p.minorityRemoved)

/-- Who counts toward the three: persons with disabilities or elderly persons
"unrelated to the owner ... by blood or marriage". -/
def Person.counts (p : Person) : Bool :=
  (p.withDisability || p.elderly) && !p.relatedToOwner

/-- How to read "the assistance with or supervision of medication" in the
personal care definition against the boarding home definition's permission to
provide "assistance with self-administration of medication". -/
inductive Reading where
  /-- Every service the text puts in a personal care category is personal
  care; self-administration assistance is "assistance with ... medication". -/
  | literal
  /-- Self-administration assistance is carved out of personal care. -/
  | carveOut
  deriving DecidableEq, Repr

/-- Does the establishment provide personal care services? -/
def providesPersonalCare (r : Reading) (e : Establishment) : Bool :=
  !e.care.isEmpty ||
    (r == .literal && e.services.contains .selfAdminMedAssist)

/-- "Boarding home facility": lodging "to three or more" counted persons,
providing at least one listed service, and not providing personal care. -/
def isBoardingHome (r : Reading) (e : Establishment) : Bool :=
  3 ≤ (e.lodgers.filter Person.counts).length && !e.services.isEmpty &&
    !providesPersonalCare r e

/-- "An injury, incident or unusual accident": a change in status on the
premises needing outside health intervention, or one of the listed events. -/
def isIncident (ev : Event) : Bool :=
  (ev.statusChanged && ev.onPremises && ev.needsOutsideHealthIntervention) ||
    ev.kind.isSome

/-- "Abuse", "exploitation": committed "by the person's caretaker, family
member, or other individual who has an ongoing relationship with the
person". -/
def Actor.related : Actor → Bool
  | .caretaker | .familyMember | .ongoingRelationship => true
  | _ => false

/-- "Abuse": (1) negligent or willful infliction of injury, unreasonable
confinement, intimidation or cruel punishment with physical or emotional harm
or pain, or (2) sexual abuse under Penal Code § 21.08 or ch. 22, either by a
related actor. -/
def isAbuse (a : Actor) (inflictedWithHarm sexualAbuse : Bool) : Bool :=
  a.related && (inflictedWithHarm || sexualAbuse)

/-- "Exploitation": a related actor using the person's resources for benefit
"without the informed consent" of the person. -/
def isExploitation (a : Actor) (usesResourcesForBenefit informedConsent : Bool) : Bool :=
  a.related && usesResourcesForBenefit && !informedConsent

/-- "Neglect": failure to provide for one's self, or a caretaker's failure to
provide, goods or services "necessary to avoid physical or emotional harm or
pain". -/
def isNeglect (a : Actor) (necessaryServicesNotProvided : Bool) : Bool :=
  necessaryServicesNotProvided && (a == .self || a == .caretaker)

/-! ### Standard 1: construction and remodeling -/

/-- ¶ I: rooms "between sixty-eight (68) and eighty-two (82) degrees". Choice:
both ends included. -/
def roomTempOk (t : Int) : Bool := 68 ≤ t && t ≤ 82

/-- ¶ J: water "between one hundred and ten (110) and one hundred and twenty
(120) degrees". Both ends included. -/
def waterTempOk (t : Int) : Bool := 110 ≤ t && t ≤ 120

/-- ¶ K: "The bottom of the window opening must not be more than 44 inches
above the floor." -/
def sillOk (h : Nat) : Bool := h ≤ 44

/-- ¶ L(2): seven feet six inches, in inches. -/
def minCeilingIn : Nat := 7 * 12 + 6

/-- ¶ L(1)–(2): 70 square feet single, 60 per occupant multi. -/
def minRoomArea (occupants : Nat) : Nat :=
  if occupants ≤ 1 then 70 else 60 * occupants

/-- ¶ L: a sleeping room's requirements. -/
def SleepingRoom.ok (s : SleepingRoom) : Bool :=
  minRoomArea s.occupants ≤ s.areaSqFt &&
  (match s.bedSpacingIn with | some d => 36 ≤ d | none => true) &&
  minCeilingIn ≤ s.ceilingIn &&
  s.accessible &&
  72 ≤ s.bedLengthIn && 36 ≤ s.bedWidthIn && s.bedding &&
  s.linens && s.lockableDrawers && 1 ≤ s.chairs && s.beds ≤ s.endTables &&
  s.hangingSpace && !s.clothingOnFloor && s.toiletries && s.exitWithoutOtherRoom

/-- "for every six residents, or fraction thereof": ⌈n / 6⌉. -/
def perSix (n : Nat) : Nat := (n + 5) / 6

/-- "A washer and dryer for every 10 residents, or fraction thereof": ⌈n / 10⌉. -/
def perTen (n : Nat) : Nat := (n + 9) / 10

/-- ¶ N: fixtures "in the ratio of one toilet and one lavatory, and one bathtub
or shower for every six residents, or fraction thereof", on each floor, reached
indoors without crossing another's room. -/
def fixturesOk (b : Building) : Bool :=
  perSix b.residents ≤ b.toilets && perSix b.residents ≤ b.lavatories &&
  perSix b.residents ≤ b.bathsOrShowers && b.fixturesOnEachFloor &&
  b.fixturesReachableInside

/-- ¶ Q(1): washers and dryers, vented, outside the kitchen. -/
def laundryOk (b : Building) : Bool :=
  perTen b.residents ≤ b.washers && perTen b.residents ≤ b.dryers &&
  b.laundryVentedOutsideKitchen

/-- ¶ Q(3): the dining room: "not less than 70 square feet", and "one dining
chair and 2 linear feet of dining table space for each resident". -/
def diningOk (b : Building) : Bool :=
  b.diningSameFloorNearKitchen && b.diningReachable && 70 ≤ b.diningAreaSqFt &&
  b.residents ≤ b.diningChairs && 2 * b.residents ≤ b.diningTableFt

/-- ¶ Q(4)(c): "a minimum floor space of 60 square feet for dining area or,
each kitchen with dining attached must be at least 100 square feet". -/
def kitchenDiningOk (b : Building) : Bool :=
  if b.kitchenWithDining then 100 ≤ b.kitchenSqFt else 60 ≤ b.diningAreaSqFt

/-- ¶ Q(4): the kitchen. -/
def kitchenOk (b : Building) : Bool :=
  b.kitchenReachable && 6 ≤ b.foodPrepSqFt && kitchenDiningOk b &&
  2 ≤ b.sinkCompartments && b.gasOrElectricStove && b.foodCabinet && b.kitchenEquipped

/-- ¶ R: fire precautions. -/
def firePrecautionsOk (b : Building) : Bool :=
  b.fireExits && b.writtenEvacuationPlan && b.evacuationPlanPosted && !b.flammablesStoredInside

/-- ¶ S: alarm precautions. "checked monthly and recharged annually": Choice:
a month is at most 31 days, annually is at most 12 months. Exits shown "within
24 hours of arrival". -/
def alarmsOk (b : Building) : Bool :=
  b.extinguishersAccessible && b.extinguisherCheckDays ≤ 31 &&
  b.extinguisherRechargeMonths ≤ 12 && b.meetsLocalFireAuthority &&
  b.smokeDetectorsHardwiredEverywhere &&
  (!b.hearingImpairedResident || b.visualSmokeDetector) &&
  b.coDetectorsNearSleeping && b.exitOrientationHours ≤ 24

/-- ¶ T: how often each inspection is due, in months: annual, except the gas
pipe pressure test "once every three years". -/
def Inspection.intervalMonths : Inspection → Nat
  | .gasPipePressure => 36
  | _ => 12

/-- ¶ T: all six inspections current, on file, signed and clear. -/
def inspectionsOk (b : Building) : Bool :=
  [Inspection.fireAuthority, .alarmSystem, .kitchenHealth, .gasPipePressure,
    .extinguishers, .lpGas].all (fun i =>
      match b.inspectionAge i with
      | some m => m ≤ i.intervalMonths
      | none => false) &&
  b.inspectionFileOnSite && b.inspectionsClear

/-- Standard 1, whole. -/
def standard1 (b : Building) : Bool :=
  b.meetsZoningBuilding && b.meetsFireCodes && b.meetsHealthCodes && b.meetsAccessibility &&
  !b.isMobileHome && b.doorsFitAndWork && b.privacyLocks && b.closetsOpenFromInside &&
  b.bathroomLocksOpenable && b.pathwaysLitAndWide && b.electricSafe &&
  b.heatingCoolingSafe && b.roomTemps.all roomTempOk &&
  b.waterHeaterSafe && b.waterTemps.all waterTempOk &&
  b.roomsVentilated && b.exteriorLocksOpenFromInside && b.windowsOpenWithoutTools &&
  b.windowsMeetEgressCode && b.sillHeightsIn.all sillOk &&
  b.sleepingRooms.all SleepingRoom.ok && b.furnishingsClean && fixturesOk b &&
  b.telephone24h && b.emergencyNumbersPosted && laundryOk b && b.communalRoom &&
  diningOk b && kitchenOk b && firePrecautionsOk b && alarmsOk b && inspectionsOk b

/-! ### Standard 2: sanitary and related conditions -/

/-- ¶ G: well water sampled "at least annually"; with coliform, a re-sample
"within seven (7) days of receipt of the results". -/
def wellOk (s : Sanitation) : Bool :=
  !s.usesWell ||
    (s.wellSampleMonths ≤ 12 &&
      match s.coliformResampleDays with
      | some d => d ≤ 7
      | none => true)

/-- ¶ O: 41 °F or below, 140 °F or above, 0 °F or below. -/
def foodTempsOk (s : Sanitation) : Bool :=
  s.coldFoodMax ≤ 41 && 140 ≤ s.hotFoodMin && s.freezerMax ≤ 0

/-- ¶ R: meals "at least three (3) times per day", "at least one hot meal per
day", "no more than 14 hours between the beginning of the evening meal and the
beginning of the morning meal". -/
def mealsOk (s : Sanitation) : Bool :=
  3 ≤ s.mealStarts.length && 1 ≤ s.hotMeals && s.regularHours && s.sufficientMeals &&
  s.overnightGapMin ≤ 14 * 60 && s.dietAlternatives

/-- The overnight gap from an evening start to the next morning's start, both
minutes after midnight. -/
def overnightGap (evening morning : Nat) : Nat := 24 * 60 - evening + morning

/-- ¶¶ U–V: the facility's food handling permit "Regardless of the number of
residents", and food-handler's permits for staff who cook. -/
def permitsOk (s : Sanitation) : Bool :=
  s.foodPermit && (!s.staffCook || s.cooksPermitted)

/-- Standard 2, whole. -/
def standard2 (s : Sanitation) : Bool :=
  s.premisesClean && s.goodRepair && s.wallsSound && s.openingsTight &&
  s.waterSafeTCEQ && s.plumbingSound && wellOk s && s.garbageContained &&
  s.pestsExterminated && s.bathroomsClean && s.bathroomsSupplied && s.nonSlipAndPrivacy &&
  s.kitchenClean && s.prepSurfaceProper && s.fridgeWithThermometer &&
  s.meetsSanitaryCodes && s.linensHandled && s.poisonsHandled && s.utensilsSanitized &&
  s.foodSound && foodTempsOk s && s.containersLabeled && s.meetsUSDA &&
  !s.animalsInFoodAreas && mealsOk s && s.scheduleDailyPosted &&
  s.foodHandlersSanitary && !s.contagiousHandlerAssigned && permitsOk s &&
  s.redCrossSupply && s.redCrossFirstAid

/-! ### Standard 3: incidents, reporting, residents' safety -/

/-- ¶ A(1): the minimum content ("should include, but are not limited to");
prevention steps only where the facility caused it. -/
def IncidentRecord.complete (r : IncidentRecord) : Bool :=
  r.dateTime && r.description && r.treatment &&
  (!r.facilityCaused || r.preventionSteps) && r.guardianNotifiedWhen

/-- ¶¶ C, H(5): access "within 48 hours" of the request. -/
def accessHours : Nat := 48

/-- Which records ¶ C's "inspection records as described in A (1)" reaches.
`.literalWords` takes "inspection records" (the Standard 1 file);
`.crossReference` takes "as described in A (1)" (the incident
documentation). The financial records are reached by ¶ H(5) either way. -/
inductive AccessReading where
  | literalWords | crossReference
  deriving DecidableEq, Repr

def accessWithin48 (r : AccessReading) : RecordKind → Bool
  | .financial => true
  | .inspectionFile => r == .literalWords
  | .incidentDocs => r == .crossReference

/-- ¶ B, with Human Resources Code ch. 48: report to DFPS any allegation of
abuse, neglect or exploitation "of an adult age 65 or older or an adult with a
disability". -/
def mustReportToDFPS (victim : Person) (allegation : Bool) : Bool :=
  allegation && 18 ≤ victim.age && (65 ≤ victim.age || victim.impairingDisability)

/-- ¶ B: "Failure to report ... is a Class A misdemeanor." -/
def failureToReportGrade : Grade := .classA

/-- ¶ G: the financial conflicts of interest. -/
def FinancialAct.prohibited : FinancialAct → Bool
  | .borrowFromResident | .lendToResident | .witnessWillAsBeneficiary
  | .commingleFunds | .becomeGuardianConservatorOrPOA => true
  | _ => false

/-- ¶ H(1): keep each resident's records while payee and "for one year past
the last calendar day" of it. `monthsSinceEnd` is `none` while still payee.
Choice: a year is 12 months. -/
def mustKeepPayeeRecords (monthsSinceEnd : Option Nat) : Bool :=
  match monthsSinceEnd with
  | none => true
  | some m => m < 12

/-- ¶ H(1)–(4). -/
def PayeeRecords.ok (p : PayeeRecords) : Bool :=
  p.separateRecords && p.itemized && p.receipts && p.budgetWithResident && p.nonRoutineDiscussed

/-- ¶¶ D–F, I: the remaining duties, each a fact: telephone access, no
retaliation, a copy of the ch. 48 definitions to each resident, access for
law enforcement, EMS and fire personnel responding to a call, a signed service
agreement with each resident. -/
structure Std3Duties where
  telephone : Bool
  noRetaliation : Bool
  definitionsGiven : Bool
  responderAccess : Bool
  signedServiceAgreements : Bool
  policiesAdopted : Bool
  deriving DecidableEq, Repr

def standard3 (d : Std3Duties) (records : List IncidentRecord)
    (acts : List FinancialAct) (payee : Option PayeeRecords) : Bool :=
  d.policiesAdopted && records.all IncidentRecord.complete && d.telephone &&
  d.noRetaliation && d.definitionsGiven && d.responderAccess &&
  !acts.any FinancialAct.prohibited &&
  (match payee with | some p => p.ok | none => true) && d.signedServiceAgreements

/-! ### Standard 4: assistance with self-administration of medication -/

/-- How to read "minors" in ¶ A. -/
inductive MinorReading where
  /-- Under 18. -/
  | underEighteen
  /-- Under 18 without the disabilities of minority removed. -/
  | unemancipated
  deriving DecidableEq, Repr

def isMinor (r : MinorReading) (p : Person) : Bool :=
  match r with
  | .underEighteen => p.age < 18
  | .unemancipated => p.age < 18 && !p.minorityRemoved

/-- ¶ A: assistance "may be provided to adult residents who can identify their
medication and know when their medication should be taken"; "may not be
provided to minors". -/
def mayAssist (r : MinorReading) (p : Person) (identifies knowsWhen : Bool) : Bool :=
  !isMinor r p && identifies && knowsWhen

/-- ¶ B: assistance "is limited to" these acts. -/
def MedAct.allowed : MedAct → Bool
  | .other => false
  | _ => true

/-- ¶¶ C–H: storage. Disposal (¶ I) follows "applicable county or
municipality requirements", which are not in this text. -/
def MedStorage.ok (m : MedStorage) : Bool :=
  m.allLocked && (!m.central || (m.staffAlwaysAvailable && m.separatedPerResident)) &&
  (!m.needsRefrigeration || m.lockedRefrigeration) && m.externalSeparate &&
  m.poisonsLabeledSeparate && (!m.storesControlled || m.diversionPolicy)

/-- ¶ I: leftover medication "properly disposed of ... in accordance with
applicable county or municipality requirements"; `localRule` is those
requirements. -/
def disposalOk (localRule : Bool) (disposedPerLocalRule : Bool) : Bool :=
  !localRule || disposedPerLocalRule

/-! ### Standard 5: in-service education -/

def allTopics : List Topic :=
  [.employerRules, .abuseReporting, .residentRights, .emergencyContact,
    .complaintProcess, .medAssist, .injuryPrevention, .disasterPlan,
    .nutrition, .sanitation, .laundry, .housework]

/-- ¶ A: every initial topic "prior to contact with residents". -/
def mayContactResidents (trained : List Topic) : Bool :=
  allTopics.all trained.contains

/-- ¶ B(1): policy changes trained "within 10 days" of becoming aware. -/
def policyUpdateDays : Nat := 10
/-- ¶ B(2)–(3): orientation "within one day" of move-in or of learning of
changed needs. -/
def orientationDays : Nat := 1

def ongoingTrainingOk (policyLag newResidentLag changedNeedLag : Nat) : Bool :=
  policyLag ≤ policyUpdateDays && newResidentLag ≤ orientationDays &&
  changedNeedLag ≤ orientationDays

/-! ### Standard 6: criminal history -/

/-- The Penal Code provision each offense names (chapters by a section in
them). -/
def Offense.cite : Offense → Option String
  | .homicide => some "19.02" | .kidnapping => some "20.03"
  | .continuousSexualAbuse => some "21.02" | .indecencyWithChild => some "21.11"
  | .sexualAssault => some "22.011" | .aggravatedAssault => some "22.02"
  | .injuryToVulnerable => some "22.04" | .abandoningChild => some "22.041"
  | .aidingSuicide => some "22.08" | .agreementToAbduct => some "25.031"
  | .saleOfChild => some "25.08" | .arson => some "28.02" | .robbery => some "29.02"
  | .aggravatedRobbery => some "29.03" | .indecentExposure => some "21.08"
  | .educatorRelationship => some "21.12" | .improperPhotography => some "21.15"
  | .deadlyConduct => some "22.05" | .aggravatedSexualAssault => some "22.021"
  | .terroristicThreat => some "22.07" | .onlineSolicitation => some "33.021"
  | .moneyLaundering => some "34.02" | .medicaidFraud => some "35A.02"
  | .animalCruelty => some "42.09" | .burglary => some "30.02" | .theft => some "31.03"
  | .assault => some "22.01" | .misapplicationFiduciary => some "32.45"
  | .documentByDeception => some "32.46" | .falsePeaceOfficerId => some "37.12"
  | .disorderlyConduct _ => some "42.01" | .other => none

/-- ¶ C: the permanently disqualifying convictions: every listed offense of any
grade, except theft (ch. 31) only "that is punishable as a felony". -/
def inListC (c : Conviction) : Bool :=
  match c.offense with
  | .theft => c.grade == .felony
  | .assault | .misapplicationFiduciary | .documentByDeception
  | .falsePeaceOfficerId | .disorderlyConduct _ | .other => false
  | _ => true

/-- ¶ D's listed non-felony offenses. -/
def inListD (c : Conviction) : Bool :=
  match c.offense with
  | .assault | .misapplicationFiduciary | .documentByDeception => c.grade == .classA
  | .falsePeaceOfficerId => true
  | .disorderlyConduct n => n == 7 || n == 8 || n == 9
  | _ => false

/-- ¶ D: "before the fifth anniversary of the date the person is convicted of
any felony offense not listed in subsection C or" a ¶ D offense. -/
def barredByD (c : Conviction) : Bool :=
  c.yearsSince < 5 && ((c.grade == .felony && !inListC c) || inListD c)

/-- ¶ C: disqualifies from a permit and bars employment, with no time limit. -/
def disqualifiedOwner (cs : List Conviction) : Bool :=
  cs.any fun c => inListC c || barredByD c

/-- ¶¶ C–D for an employee: ¶ C bars "being employed by a boarding home
facility"; ¶ D bars only "a position the duties of which involve direct
contact with a resident". -/
def barredEmployee (directContact : Bool) (cs : List Conviction) : Bool :=
  cs.any fun c => inListC c || (directContact && barredByD c)

/-- ¶ A: the permit "may be denied, revoked, suspended, or denied for renewal"
if the owner/operator or "any person" in its employ has a ¶ C or ¶ D
conviction (the time limit of ¶ D read in). -/
def mayActOnPermit (owner : List Conviction) (employees : List (List Conviction)) : Bool :=
  let hit := fun (cs : List Conviction) => cs.any fun c => inListC c || barredByD c
  hit owner || employees.any hit

/-- ¶ C: a ¶ C conviction "will disqualify" the owner from obtaining a permit. -/
def mustDenyPermit (owner : List Conviction) : Bool := owner.any inListC

/-- ¶ B: the owner pays, beyond the permit fee, the state or federal fees for
the report "in a manner specified by the county/municipality"; the fee and the
manner are parameters. -/
def criminalHistoryCharge (permitFee stateFederalFee : Nat) : Nat :=
  permitFee + stateFederalFee

/-- ¶ E: "completed within the past two years, and is repeated every year
thereafter". Two readings of how old the latest check may be, in months. -/
inductive CheckReading where
  | twoYears | annual
  deriving DecidableEq, Repr

def checkCurrent (r : CheckReading) (monthsSinceCheck : Nat) : Bool :=
  match r with
  | .twoYears => monthsSinceCheck ≤ 24
  | .annual => monthsSinceCheck ≤ 12

/-- ¶ E: a non-resident employee or volunteer whose check shows a barring
conviction must be discharged "immediately". -/
def mustDischarge (resident directContact : Bool) (cs : List Conviction) : Bool :=
  !resident && barredEmployee directContact cs

/-! ### Standard 7: assessment and monitoring -/

/-- ¶ A: an "annual assessment". Choice: at most 12 months apart. -/
def assessmentCurrent (monthsSince : Nat) : Bool := monthsSince ≤ 12

/-- ¶ C: can the resident perform the personal care elements? -/
def Assessment.personalCareOk (a : Assessment) : Bool :=
  a.eats && a.bathes && a.dresses && a.transfers

/-- ¶¶ D–E: "a state of possible self-neglect due to no longer being able to
perform basic elements of personal care as listed in Subsection C", unless
outside professional services meet the need. -/
def Assessment.selfNeglect (a : Assessment) : Bool :=
  !a.personalCareOk && !a.outsideServicesMeetNeeds

/-- ¶ D: the duties (call DFPS Statewide Intake, notify the guardian or
representative, contact the health or human services authority) arise on
self-neglect plus the belief that a higher level of care is needed. -/
def Assessment.dutiesArise (a : Assessment) : Bool :=
  a.selfNeglect && a.believesHigherCareNeeded

/-- ¶ E: the resident "can remain" where all needs are met by outside services. -/
def Assessment.mayRemain (a : Assessment) : Bool :=
  !a.selfNeglect

/-! ## 3. Statements and proofs -/

/-! ### Definitions -/

/-- A literal reading of "personal care services" removes every home that
assists with self-administration from the definition. -/
theorem literal_reading_excludes_med_assist (e : Establishment)
    (h : e.services.contains .selfAdminMedAssist = true) :
    isBoardingHome .literal e = false := by
  unfold isBoardingHome providesPersonalCare
  rw [h]; simp

/-- Three elderly lodgers, medication reminders only. -/
def medAssistHome : Establishment :=
  { lodgers := [⟨70, false, false, false⟩, ⟨72, false, false, false⟩, ⟨80, false, false, false⟩]
    services := [.communityMeals, .selfAdminMedAssist] }

theorem readings_differ_on_med_assist :
    isBoardingHome .carveOut medAssistHome = true ∧
    isBoardingHome .literal medAssistHome = false := by decide

/-- Two counted lodgers are not enough; a related third does not count. -/
example : isBoardingHome .carveOut
    { lodgers := [⟨70, false, false, false⟩, ⟨72, false, false, false⟩, ⟨80, false, false, true⟩]
      services := [.communityMeals] } = false := by decide

/-- A 30-year-old without an impairing disability never counts. -/
theorem nondisabled_adult_not_counted (p : Person) (h1 : p.age < 65)
    (h2 : p.impairingDisability = false) : p.counts = false := by
  simp [Person.counts, Person.withDisability, Person.elderly, h2]
  omega

/-- Every listed event is an incident, whatever its effects. -/
theorem listed_events_are_incidents (ev : Event) (k : EventKind) (h : ev.kind = some k) :
    isIncident ev = true := by
  simp [isIncident, h]

/-- Abuse and exploitation need a related actor; a stranger's theft is
neither. -/
theorem stranger_not_abuse (x y : Bool) : isAbuse .stranger x y = false ∧
    isExploitation .stranger x y = false := by
  cases x <;> cases y <;> decide

/-! ### Standard 1 -/

theorem fixtures_for_seven : perSix 7 = 2 := by decide
theorem fixtures_for_six : perSix 6 = 1 := by decide
theorem washers_for_eleven : perTen 11 = 2 := by decide

/-- "or fraction thereof" is the ceiling: `perSix n` fixtures serve n. -/
theorem perSix_enough (n : Nat) : n ≤ 6 * perSix n := by
  unfold perSix; omega

/-- A multi-occupancy room needs less per head than a single (60 against 70):
two occupants need 120 square feet, not 140. -/
theorem double_room_needs_120 : minRoomArea 2 = 120 := by decide

/-- The ceiling minimum is 90 inches. -/
theorem ceiling_is_90 : minCeilingIn = 90 := by decide

/-- The two dining minimums: a 65 square foot dining area without an attached
kitchen passes the kitchen paragraph's 60 but fails the dining room's 70. -/
theorem dining_minimums_differ (b : Building) (h1 : b.diningAreaSqFt = 65)
    (h2 : b.kitchenWithDining = false) :
    kitchenDiningOk b = true ∧ (70 ≤ b.diningAreaSqFt) = False := by
  simp [kitchenDiningOk, h1, h2]

/-- Room temperatures 68 and 82 pass, 67 and 83 fail. -/
example : roomTempOk 68 && roomTempOk 82 && !roomTempOk 67 && !roomTempOk 83 := by decide
example : waterTempOk 110 && waterTempOk 120 && !waterTempOk 125 := by decide

/-- A hearing-impaired resident needs a visual smoke detector. -/
theorem hearing_impaired_needs_visual (b : Building) (h1 : b.hearingImpairedResident = true)
    (h2 : b.visualSmokeDetector = false) : alarmsOk b = false := by
  simp [alarmsOk, h1, h2]

/-- A mobile home never meets Standard 1. -/
theorem mobile_home_fails (b : Building) (h : b.isMobileHome = true) : standard1 b = false := by
  simp [standard1, h]

/-- A gas pipe test 30 months old is current; a fire inspection 13 months old
is not. -/
example : (30 ≤ Inspection.gasPipePressure.intervalMonths) ∧
    ¬ (13 ≤ Inspection.fireAuthority.intervalMonths) := by decide

/-! ### Standard 2 -/

/-- Dinner at 6 p.m., breakfast at 7 a.m.: 13 hours, allowed. Dinner at
5:30 p.m., breakfast at 8 a.m.: 14 and a half hours, not allowed. -/
example : overnightGap (18 * 60) (7 * 60) ≤ 14 * 60 := by decide
example : ¬ overnightGap (17 * 60 + 30) (8 * 60) ≤ 14 * 60 := by decide

/-- Two meals a day never suffice. -/
theorem two_meals_fail (s : Sanitation) (h : s.mealStarts.length = 2) : mealsOk s = false := by
  simp [mealsOk, h]

/-- A well with coliform re-sampled on day 8 fails. -/
def resampledLate : Sanitation :=
  { usesWell := true, coliformResampleDays := some 8, mealStarts := [], hotMeals := 0, overnightGapMin := 0 }

example : wellOk resampledLate = false := by decide

/-- The food permit is needed "Regardless of the number of residents". -/
theorem food_permit_always (s : Sanitation) (h : s.foodPermit = false) : standard2 s = false := by
  simp [standard2, permitsOk, h]

/-! ### Standard 3 -/

/-- The two readings of ¶ C's cross-reference reach different records. -/
theorem access_cross_reference_readings_differ :
    accessWithin48 .literalWords .inspectionFile = true ∧
    accessWithin48 .crossReference .inspectionFile = false ∧
    accessWithin48 .literalWords .incidentDocs = false ∧
    accessWithin48 .crossReference .incidentDocs = true := by decide

/-- Financial records are reachable in 48 hours under either reading. -/
theorem financial_always_accessible (r : AccessReading) :
    accessWithin48 r .financial = true := rfl

/-- A 30-year-old resident without a disability is outside the duty to report
to DFPS; a 65-year-old is inside it. -/
example : mustReportToDFPS ⟨30, false, false, false⟩ true = false ∧
    mustReportToDFPS ⟨65, false, false, false⟩ true = true := by decide

/-- Payee records are kept for 11 months after the payee relationship ends
but may go at 12. -/
example : mustKeepPayeeRecords (some 11) = true ∧ mustKeepPayeeRecords (some 12) = false := by
  decide

/-- Acting as representative payee is not itself a conflict, but becoming a
guardian is. -/
example : FinancialAct.representativePayee.prohibited = false ∧
    FinancialAct.becomeGuardianConservatorOrPOA.prohibited = true := by decide

/-- Standard 1's telephone rule is mandatory ("must"); Standard 3 ¶ D repeats
it with "should". The mandatory one governs Standard 1 compliance. -/
theorem telephone_rule_must (b : Building) (h : b.telephone24h = false) :
    standard1 b = false := by
  simp [standard1, h]

/-! ### Standard 4 -/

/-- An emancipated 17-year-old with an impairing disability counts toward a
boarding home, yet, if "minors" means under 18, cannot be assisted. -/
theorem emancipated_minor_counts_but_cannot_be_assisted :
    let p : Person := ⟨17, true, true, false⟩
    p.counts = true ∧ mayAssist .underEighteen p true true = false ∧
      mayAssist .unemancipated p true true = true := by decide

/-- Only the listed acts are allowed. -/
theorem only_listed_acts (a : MedAct) (h : a.allowed = true) : a ≠ .other := by
  intro e; subst e; simp [MedAct.allowed] at h

/-- Storing controlled drugs without a diversion policy fails. -/
example : MedStorage.ok { storesControlled := true, diversionPolicy := false } = false := by
  decide

/-! ### Standard 5 -/

/-- Missing any one initial topic bars contact with residents. -/
example : mayContactResidents (allTopics.erase .housework) = false := by decide
example : mayContactResidents allTopics = true := by decide

/-- A policy change trained on day 11 is late. -/
example : ongoingTrainingOk 11 0 0 = false := by decide

/-! ### Standard 6 -/

/-- ¶ C convictions disqualify forever: 40 years on, still barred. -/
example : disqualifiedOwner [⟨.arson, .felony, 40⟩] = true := by decide

/-- A Class B indecent exposure conviction disqualifies for life, while a
felony outside ¶ C (fraud, say: `.other`) bars only for five years. -/
theorem misdemeanor_permanent_felony_temporary :
    disqualifiedOwner [⟨.indecentExposure, .classB, 30⟩] = true ∧
    disqualifiedOwner [⟨.other, .felony, 4⟩] = true ∧
    disqualifiedOwner [⟨.other, .felony, 5⟩] = false := by decide

/-- Misdemeanor theft is in neither list. -/
example : disqualifiedOwner [⟨.theft, .classA, 1⟩] = false := by decide

/-- Class A assault bars for five years; Class C assault never. -/
example : disqualifiedOwner [⟨.assault, .classA, 2⟩] = true ∧
    disqualifiedOwner [⟨.assault, .classC, 0⟩] = false := by decide

/-- Disorderly conduct bars only under § 42.01(a)(7)–(9). -/
example : barredByD ⟨.disorderlyConduct 8, .classB, 0⟩ = true ∧
    barredByD ⟨.disorderlyConduct 1, .classC, 0⟩ = false := by decide

/-- ¶ C is mandatory, ¶ A discretionary: for a ¶ C conviction the permit must
be denied, and `mayActOnPermit` adds nothing. -/
theorem c_mandatory_a_discretionary (owner : List Conviction)
    (h : mustDenyPermit owner = true) : mayActOnPermit owner [] = true := by
  simp only [mustDenyPermit, List.any_eq_true] at h
  obtain ⟨c, hc, hC⟩ := h
  simp only [mayActOnPermit, List.any_eq_true, Bool.or_eq_true]
  exact Or.inl ⟨c, hc, Or.inl hC⟩

/-- An employee with a recent Class A assault in a job without direct
contact: ¶ D does not bar the employee, but ¶ A lets the county act on the
owner's permit. -/
theorem a_reaches_beyond_d :
    let cs := [Conviction.mk .assault .classA 1]
    barredEmployee false cs = false ∧ mayActOnPermit [] [cs] = true := by decide

/-- The two readings of ¶ E part at 18 months. -/
theorem check_readings_differ :
    checkCurrent .twoYears 18 = true ∧ checkCurrent .annual 18 = false := by decide

/-- The annual reading is the stricter. -/
theorem annual_stricter (m : Nat) (h : checkCurrent .annual m = true) :
    checkCurrent .twoYears m = true := by
  simp [checkCurrent] at *; omega

/-- A resident volunteer need not be discharged under ¶ E. -/
example : mustDischarge true true [⟨.robbery, .felony, 1⟩] = false := by decide

/-- Whatever the state or federal fee, the owner pays at least the permit fee. -/
theorem charge_covers_permit (p f : Nat) : p ≤ criminalHistoryCharge p f := by
  unfold criminalHistoryCharge; omega

/-! ### Standard 7 -/

/-- Failing only the medication elements of ¶ B triggers no ¶ D duty. -/
theorem medication_failure_triggers_no_duty (a : Assessment)
    (h : a.personalCareOk = true) : a.dutiesArise = false := by
  simp [Assessment.dutiesArise, Assessment.selfNeglect, h]

/-- Outside services that meet the need end self-neglect and the duties. -/
theorem outside_services_end_duties (a : Assessment) (h : a.outsideServicesMeetNeeds = true) :
    a.dutiesArise = false ∧ a.mayRemain = true := by
  simp [Assessment.dutiesArise, Assessment.selfNeglect, Assessment.mayRemain, h]

example : Assessment.dutiesArise
    { medElementsOk := true, eats := true, bathes := false, dresses := true,
      transfers := true, believesHigherCareNeeded := true } = true := by decide

/-! ## Citations -/

/-- The provisions this block encodes. -/
def countyCites : List (Nat × String) :=
  [(28, "Definitions_Texas_Standards"),
   (28, "Standard_1_Construction/Remodeling"),
   (28, "Standard_2_Sanitary_And_Related_Conditions"),
   (28, "Standard_3_Reporting_And_Investigation_Of_Injuries,_Incidents_And_Unusual_Accidents_And_The_Establishment_Of_Other_Policies_And_Procedures_To_Ensure_Resident_Health_And_Safety"),
   (28, "Standard_4_Assistance_With_Self-Administration_Of_Medication"),
   (28, "Standard_5_Requirements_For_In-Service_Education_Of_Facility's_Staff"),
   (28, "Standard_6_Criminal_Background_History_Checks"),
   (28, "Standard_7_Assessment_And_Periodic_Monitoring_Of_Residents")]

#guard countyCitesExist countyCites

/-- State sections the standards rest on or cite. -/
def cites : List (Code × String) :=
  [(.HS, "260.003"), (.HR, "48.002"), (.HR, "102.001"), (.HR, "112.001"),
   (.PR, "301.001"), (.PR, "92.001"), (.PE, "21.08"), (.PE, "42.01")]

#guard citesExist cites

-- Every Penal Code provision Standard 6 names is in the corpus.
#guard citesExist
  ([Offense.homicide, .kidnapping, .continuousSexualAbuse, .indecencyWithChild,
    .sexualAssault, .aggravatedAssault, .injuryToVulnerable, .abandoningChild,
    .aidingSuicide, .agreementToAbduct, .saleOfChild, .arson, .robbery,
    .aggravatedRobbery, .indecentExposure, .educatorRelationship,
    .improperPhotography, .deadlyConduct, .aggravatedSexualAssault,
    .terroristicThreat, .onlineSolicitation, .moneyLaundering, .medicaidFraud,
    .animalCruelty, .burglary, .theft, .assault, .misapplicationFiduciary,
    .documentByDeception, .falsePeaceOfficerId, .disorderlyConduct 7].filterMap
      fun o => o.cite.map fun s => (Code.PE, s))

end TxLaw.Harris.Rules.BusinessBoardingStandards
