import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 28, Article I: miscellaneous offenses

Written from the printed code (Supplement No. 92), §§ 28-1 to 28-49, in three
passes: the facts each section turns on, the rules clause by clause, and
statements and proofs.

The general penalty, § 1-6(a), is "a fine of not exceeding $500.00" where no
specific penalty is provided, and "each day any violation ... shall continue
shall constitute a separate offense". Sections that state no penalty are read
with it. The state cap, Local Government Code § 54.001(b), is $500, except
$2,000 for rules that govern "fire safety, zoning, or public health and
sanitation, other than the dumping of refuse", and $4,000 for "the dumping of
refuse".

What the text leaves open, each stated as a theorem:

* **§ 28-22 points at the wrong subsection.** It makes "each day of display
  for sale prohibited by section 28-21(f)" a separate offense, but § 28-21(F)
  is the proof-of-age presumption; the display rule (the point-of-sale sign)
  is (E) (`display_rule_is_E_not_F`). Read as meaning (E).
* **§ 28-17 bans a term it does not define.** (a)(5) defines "sexually
  explicit nudity"; the nuisance in (b)(1) is showing "sexually implicit
  nudity" (`implicit_is_not_defined`). Read as "explicit", the defined term.
* **§ 28-34 cites "item (4) of subsection (c)" and "the dates specified in
  subsection (c)"; both are in subsection (d)** (`improvement_bar_is_in_d`).
  § 28-34(f)(2)b. also calls an improvement application a "transfer application".
* **§ 28-1's $4,000 fine fits the state cap only for refuse.** § 54.001(b)(2)
  allows $4,000 for "the dumping of refuse"; a ditch obstructed by something
  that is not refuse is under a $2,000 cap at most (`ditch_fine_over_cap`).
* **Fines above $500 for offenses outside the § 54.001 categories.**
  §§ 28-14, 28-44 and 28-48 allow $2,000 for prostitution and drug offenses,
  which are not fire safety, zoning or public health on their face
  (`prostitution_fine_needs_category`); each also yields to state law where the
  conduct is a state offense, which is how most such conduct would be tried.
* **§ 28-21 signs leave out six chemicals of (B).** The sign text of (E)
  lists the 20 solvents of (A), which is all (E) requires, since the sign is
  for glue and aerosol products; but six of the 18 chemicals whose sale to
  minors (B) also forbids are not on it, among them nitrous oxide, so the sign
  understates the rule (`sign_omits_B_chemicals`).
* **Dead state citations.** § 28-44 defines its terms by Articles 4476-13a,
  -14 and -15 of the Revised Civil Statutes, repealed and recodified in the
  Health and Safety Code (chapters 481, 483, 485); § 28-47(h) cites "article
  45.54" of the Code of Criminal Procedure, which is not in it (deferred
  disposition is now chapter 45A). Recorded as `CaseLaw.deadStateCitations`.
* **§ 28-47(f) ends its first list with "or" and no fourth item**
  (`firearm_defense_list_dangles`).
* **§ 28-7 sets two ages and a five-minute rule**; the boundary cases are
  proved (`child_six_alone_five_minutes`).

Choices, each marked "**A choice:**" where made.

Not modelled: what counts as "obstruct", "to the danger of others",
"suspicious circumstances", "patently offensive", "erotic", "lewdness",
"in a manner calculated to cause a disturbance"; each is a Bool input. The
electric-fence energizer limits incorporated from IEC 60335-2-76; the § 28-34
planning-commission criteria other than the $500,000 investment.
A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch28MiscOffenses

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state authority for the fines (§ 54.001), the Penal Code sections
§§ 28-7, 28-41 and 28-45 borrow, and the annexation notice § 28-34(e) cites
(LG § 43.052, which the page's note says was repealed in 2019 by H.B. 347). -/
def cites : List (Code × String) :=
  [(.LG, "54.001"), (.PE, "43.24"), (.PE, "1.07"), (.LG, "43.052"), (.PE, "43.02")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["28-1", "28-2", "28-3", "28-4", "28-5", "28-7", "28-8", "28-9", "28-10", "28-11",
   "28-12", "28-13", "28-14", "28-15", "28-16", "28-17", "28-18", "28-19", "28-20",
   "28-21", "28-22", "28-23", "28-24", "28-26", "28-29", "28-30", "28-31", "28-32",
   "28-33", "28-34", "28-37", "28-38", "28-39", "28-41", "28-42", "28-43", "28-44",
   "28-45", "28-46", "28-47", "28-48", "28-49"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Fines -/

/-- A fine range in cents, for one offense. -/
structure Fine where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

/-- § 1-6(a): "a fine of not exceeding $500.00" where no penalty is stated. -/
def generalPenalty : Fine := ⟨0, generalFineCap⟩

/-- A fine fits the Local Government Code § 54.001(b) cap for a rule governing `c`
(Common's `withinStateCap` on the top of the range). -/
def fitsCap (f : Fine) (c : PenaltySubject) : Bool := withinStateCap c f.hi

/-! ## 2. The text, section by section -/

/-- § 28-1: "throw or deposit in any ditch anything which will in any way
obstruct the free flow of water", "a fine of not more than $4,000.00".
Whether a thing obstructs is a Bool input. -/
def ditchOffense (deposited obstructsFlow : Bool) : Bool := deposited && obstructsFlow
def ditchFine : Fine := ⟨0, dollars 4_000⟩

/-- § 28-2: a hose or device "which could be used to siphon gasoline" in a
public place. -/
def siphonOffense (inPublicPlace canSiphon : Bool) : Bool := inPublicPlace && canSiphon

/-- § 28-3: a missile possessed "with the intent to injure or do harm to any
person or to property, or with the intent to commit any unlawful act". -/
def missileOffense (possessesHardObject intentHarm intentUnlawful : Bool) : Bool :=
  possessesHardObject && (intentHarm || intentUnlawful)

/-- § 28-4: selling or displaying goods "in the doorway, lobby, stairway or
entrance of any unoccupied store building or office building". -/
def unoccupiedDoorwaySale (sellsOrDisplays inEntryway buildingUnoccupied : Bool) : Bool :=
  sellsOrDisplays && inEntryway && buildingUnoccupied

/-- § 28-5: a guard dog on premises "other than a private residence" needs
notice: written notice to police, or a sign at each entrance with letters
"not less than one inch in height", and the sign "shall state the following:
\"WARNING: WATCH DOG ON PREMISES.\"" Heights in sixteenths of an inch. -/
structure DogNotice where
  privateResidence : Bool
  writtenNotice : Bool
  signAtEachEntrance : Bool
  letterHeight16ths : Nat
  approvedSign : Bool
  statesWarning : Bool

def guardDogOffense (n : DogNotice) : Bool :=
  !n.privateResidence && !n.writtenNotice &&
    !(n.signAtEachEntrance && n.approvedSign && n.statesWarning && 16 ≤ n.letterHeight16ths)

/-- § 28-7: a child left in a motor vehicle "for longer than five minutes"
if "younger than seven years of age" and "not attended by an individual who
is 14 years of age or older". Culpable mental state is a Bool input. -/
structure CarChild where
  childAge : Nat
  minutesLeft : Nat
  /-- age of the oldest person with the child, `none` if no one -/
  attendantAge : Option Nat
  culpable : Bool

def unattendedChild (c : CarChild) : Bool :=
  c.culpable && 5 < c.minutesLeft && c.childAge < 7 &&
    (match c.attendantAge with
     | some a => a < 14
     | none => true)

/-- § 28-8: "any railing or fencing along the sidewalks next to the street",
"except as otherwise provided". -/
def sidewalkFence (alongSidewalkNextToStreet otherwiseProvided : Bool) : Bool :=
  alongSidewalkNextToStreet && !otherwiseProvided

/-- § 28-9: barbed wire is allowed if "all of the barbed-wire portion thereof
is six feet or more from the ground", or on "a plot of ground containing one
acre or more" where it "does not abut to any extent whatsoever on a sidewalk"
or pedestrian path. Heights in inches, area in square feet (43,560 to the acre). -/
structure BarbedFence where
  lowestBarbInches : Nat
  lotSqFt : Nat
  abutsSidewalkOrPath : Bool

def barbedWireOffense (f : BarbedFence) : Bool :=
  !(72 ≤ f.lowestBarbInches) && !(43_560 ≤ f.lotSqFt && !f.abutsSidewalkOrPath)

/-- § 28-10(a): an electrified fence, in the units the section uses (inches,
feet, volts, minutes of the day). -/
structure ElectricFence where
  batteryVolts : Nat
  solarCharged : Bool
  otherPowerConnected : Bool
  perimeterHeightFt : Nat
  /-- closest and farthest gap between perimeter and electric fence, inches -/
  gapMinInches : Nat
  gapMaxInches : Nat
  commercialOutdoorStorage : Bool
  /-- distance to public right-of-way or sidewalk, feet -/
  distToRowFt : Nat
  solidBarrier : Bool
  /-- distance to a hazardous-materials area, feet -/
  distToHazmatFt : Nat
  heightFt : Nat
  /-- longest stretch of perimeter without a sign, feet; and signs per side -/
  signIntervalFt : Nat
  minSignsPerSide : Nat
  gateMarkInches : Nat
  registered : Bool
  zoo : Bool
  /-- (2): nothing in the space between the fences, and they never touch -/
  clearAndApart : Bool
  /-- (2): the perimeter fence adjoins a residential lot (at installation) -/
  adjacentResidential : Bool
  /-- (5): the signs read "Warning—Electric Fence" in English, Spanish and
  Vietnamese -/
  signsThreeLanguages : Bool
  /-- (7): a key box to the fire department's standards -/
  keyBox : Bool

/-- § 28-10(a)(1)a., (2)–(5), (7), (8): the standards. **A choice:** "intervals
of not less than fifty feet" is read as signs no farther apart than 50 feet
(see `CaseLaw.signIntervals`). **A choice:** "within five feet" and "within 25
feet" include that distance, as "within 300 feet" does in § 28-34. A
perimeter fence adjacent to residential lots must be a wood privacy fence,
slatted chain link "or an equivalent solid barrier fence" ((a)(2)). -/
def fenceStandardsMet (f : ElectricFence) : Bool :=
  f.batteryVolts ≤ 12 && f.solarCharged && !f.otherPowerConnected &&       -- (1)a.
  6 ≤ f.perimeterHeightFt && f.perimeterHeightFt ≤ 8 &&                    -- (2)
  12 ≤ f.gapMinInches && f.gapMaxInches ≤ 60 &&                             -- (2)
  f.commercialOutdoorStorage &&                                              -- (3)a.
  (5 < f.distToRowFt || f.solidBarrier) &&                                   -- (3)b.
  25 < f.distToHazmatFt &&                                                   -- (3)c.
  f.clearAndApart && (!f.adjacentResidential || f.solidBarrier) &&           -- (2)
  f.signsThreeLanguages && f.keyBox &&                                       -- (5), (7)
  6 ≤ f.heightFt && f.heightFt ≤ 10 &&                                       -- (4)
  f.signIntervalFt ≤ 50 && 1 ≤ f.minSignsPerSide && 3 ≤ f.gateMarkInches &&  -- (5)
  f.registered                                                               -- (8)

/-- § 28-10(a)(6): "Shall not be activated between the hours of 8:00 a.m. and
5:00 p.m., except" on days the business is closed or with security on site.
Minutes of the day; "between" includes both ends. -/
def activationAllowed (minute : Nat) (closedDay securityOnSite : Bool) : Bool :=
  !inWindow (hm 8 0) (hm 17 0) minute || closedDay || securityOnSite

/-- § 28-10(b), (c): an offense unless the fence is at a public zoo. -/
def electricFenceOffense (f : ElectricFence) (minute : Nat) (closedDay security : Bool) : Bool :=
  !f.zoo && !(fenceStandardsMet f && activationAllowed minute closedDay security)

/-- § 28-11: a well, cistern or excavation left open "to the danger of others". -/
def openWell (open_ dangerToOthers : Bool) : Bool := open_ && dangerToOthers

/-- § 28-12(a): an abandoned excavation must be enclosed by a chain link or
masonry fence "at least six feet in height" or filled; an affirmative defense
for an active foundation or a chapter 43 pool. -/
structure Excavation where
  abandoned : Bool
  fenceHeightInches : Nat
  fullyEnclosed : Bool
  filled : Bool
  activeFoundation : Bool
  regulatedPool : Bool
  /-- (a): "a chain link fence or masonry fence" -/
  chainLinkOrMasonry : Bool

def excavationOffense (e : Excavation) : Bool :=
  e.abandoned && !(e.filled || (e.chainLinkOrMasonry && e.fullyEnclosed && 72 ≤ e.fenceHeightInches)) &&
    !(e.activeFoundation || e.regulatedPool)

/-- § 28-12(b): "not less than $100.00 nor more than $2,000.00 for each
violation, and each day shall constitute a separate offense". -/
def excavationFine : Fine := ⟨dollars 100, dollars 2_000⟩

/-- § 28-13: soliciting a patron to buy food or drink for staff; defenses for
known relatives and prior friends; (e) not for TABC-licensed places. -/
def drinkSolicitation (solicits knownRelative priorFriend tabcLicensed : Bool) : Bool :=
  solicits && !knownRelative && !priorFriend && !tabcLicensed

/-- § 28-13(b): the person having control of the establishment may not
"permit, allow or suffer" an employee's soliciting. The (c) defenses and the
(e) exemption are to the whole section. -/
def permitSolicitation (inControl permits employeeSolicits knownRelative priorFriend
    tabcLicensed : Bool) : Bool :=
  inControl && permits && drinkSolicitation employeeSolicits knownRelative priorFriend tabcLicensed

/-- § 28-14(c): the affirmative defense of a rental "for a continuous period
exceeding 27 days" paid for in full "on a specified day". -/
def longRentalDefense (days : Nat) (paidInFull : Bool) : Bool := 27 < days && paidInFull

/-- § 28-14(a): knowingly renting to one who engages in the listed conduct. -/
def rentingForProstitution (knowingly tenantEngages : Bool) (days : Nat) (paid : Bool) : Bool :=
  knowingly && tenantEngages && !longRentalDefense days paid

/-- § 28-14(b): "not less than $500.00 nor more than $2,000.00". -/
def rentingFine : Fine := ⟨dollars 500, dollars 2_000⟩

/-- §§ 28-15, 28-16: bringing persons together, or transporting a person,
for "lewdness, assignation or prostitution" (§ 28-16 adds "any other unlawful
or immoral purpose"). The purpose is a Bool input. -/
def bringingTogether (persons : Nat) (lewdPurpose : Bool) : Bool := 2 ≤ persons && lewdPurpose
def transporting (onCityStreets lewdPurpose otherUnlawfulPurpose : Bool) : Bool :=
  onCityStreets && (lewdPurpose || otherUnlawfulPurpose)

/-- § 28-17(a)(2): "Minor is a human being under the age of 17 years." -/
def minor17 (age : Nat) : Bool := age < 17

/-- § 28-17(b), (c): a public nuisance only if the screen is visible from
public property and all three tests are met. The tests are Bool inputs. -/
def theaterNuisance (visibleFromPublic nudity prurient erotic : Bool) : Bool :=
  visibleFromPublic && nudity && prurient && erotic

/-- § 28-18: complete nudity, or exposure of genitalia or buttocks, or for a
female the breasts, where observed by the public on a thoroughfare. -/
def publicNudity (observable nude genitalsOrButtocks femaleBreasts : Bool) : Bool :=
  observable && (nude || genitalsOrButtocks || femaleBreasts)

/-- § 28-19: "in any public place or in immediate proximity thereto where such
place has not been designated as a restroom". -/
def publicUrination (inOrBesidePublicPlace designatedRestroom : Bool) : Bool :=
  inOrBesidePublicPlace && !designatedRestroom

/-- § 28-20: entering the opposite sex's restroom knowingly and intentionally,
without permission, "in a manner calculated to cause a disturbance"; all three
are needed. -/
def restroomEntry (knowingIntent permission disturbance : Bool) : Bool :=
  knowingIntent && !permission && disturbance

/-! ### § 28-21 glue and volatile chemicals; § 28-22 penalty -/

/-- The chemicals §§ 28-21(A)(2) and (B) name. -/
inductive Chem where
  | acetone | amylAcetate | benzene | butylAcetate | butylAlcohol | carbonTet
  | chloroform | cyclohexanone | ethanol | ethylAcetate | hexane | isopropanol
  | isopropylAcetate | methylCellosolveAcetate | mek | mibk | toluene
  | trichlorethylene | tricresylPhosphate | xylene
  | trichloroethane | methanol | amylNitrite | butylNitrite | nitrousOxide | diethylEther
  deriving DecidableEq, Repr

/-- § 28-21(A)(2): the 20 solvents of an "abusable glue, aerosol paint or
aerosol shoeshine product"; also the list on the (E) sign. -/
def solventsA : List Chem :=
  [.acetone, .amylAcetate, .benzene, .butylAcetate, .butylAlcohol, .carbonTet,
   .chloroform, .cyclohexanone, .ethanol, .ethylAcetate, .hexane, .isopropanol,
   .isopropylAcetate, .methylCellosolveAcetate, .mek, .mibk, .toluene,
   .trichlorethylene, .tricresylPhosphate, .xylene]

/-- § 28-21(B): the 18 "volatile chemicals" (toluol and toluene both listed,
here one). -/
def volatileB : List Chem :=
  [.toluene, .hexane, .trichlorethylene, .acetone, .ethylAcetate, .mek,
   .trichloroethane, .carbonTet, .methanol, .mibk, .methylCellosolveAcetate,
   .cyclohexanone, .amylNitrite, .butylNitrite, .nitrousOxide, .chloroform, .diethylEther]

/-- The sign text of § 28-21(E) lists the (A) solvents. -/
def signListE : List Chem := solventsA

/-- § 28-21(B), (H), (I): a sale to a person "under the age of eighteen (18)"
of "any abusable glue, aerosol paint or aerosol shoeshine product" (a glue or
aerosol product containing an (A) solvent) "or any substance containing one or
more of the following volatile chemicals" of (B), unless by a physician,
dentist, veterinarian, researcher, or licensed pharmacy or institution. An (A)
solvent alone (ethanol, say) counts only in a glue or aerosol product. -/
def glueSaleToMinor (glueOrAerosol : Bool) (contains : List Chem) (buyerAge : Nat)
    (knowingly professional : Bool) : Bool :=
  knowingly && buyerAge < 18 &&
    ((glueOrAerosol && contains.any solventsA.contains) || contains.any volatileB.contains) &&
    !professional

/-- § 28-21(C), (H), (I): "knowingly sell or offer for sale" in less than
five-gallon quantities without "said volatile chemical or chemicals" on the
label; the physician and institution defenses reach "any prosecution under this
section" for a sale. **A choice:** `hasVolatileB` is one of the (B) chemicals,
the only ones the section calls "volatile chemicals", so an (A) glue with none
of them (ethanol only) has nothing to list. Quantity in fluid ounces (640 to
five gallons). -/
def labelOffense (knowingly hasVolatileB labelListsIt : Bool) (ounces : Nat)
    (professional : Bool) : Bool :=
  knowingly && hasVolatileB && ounces < 640 && !labelListsIt && !professional

/-- § 28-21(D): "knowingly manufacture, mix, or otherwise prepare for sale"
such a product unless its label lists the chemical; not for one prepared "for
sale in interstate commerce". `hasVolatileB` as in (C). -/
def manufactureLabelOffense (knowingly hasVolatileB labelListsIt interstate : Bool) : Bool :=
  knowingly && hasVolatileB && !labelListsIt && !interstate

/-- § 28-21(G), (H), (I): possession "with the intent to inhale such products or
chemicals", at any age. `hasListedChem`: an (A) glue or aerosol product, or a
substance with a (B) chemical. The defenses reach "any prosecution under this
section" where the product was "given, or made available" by a physician,
dentist, veterinarian, researcher or licensed institution (`professional`). -/
def inhalantPossession (possesses hasListedChem intendsToInhale professional : Bool) : Bool :=
  possesses && hasListedChem && intendsToInhale && !professional

/-- § 28-21(E): the sign "a minimum of ten (10) inches wide by fifteen (15)
inches in length", letters "at least one-half inch high and an eighth of an
inch wide". Sixteenths of an inch. -/
def signOk (wide16 long16 letterHigh16 letterWide16 : Nat) : Bool :=
  160 ≤ wide16 && 240 ≤ long16 && 8 ≤ letterHigh16 && 2 ≤ letterWide16

/-- § 28-21(F): the seller is presumed to know the buyer's age unless shown a
current driver's license, a DPS identification card or a current passport. -/
inductive AgeProof where
  | driversLicense | dpsId | passport | none_ | other
  deriving DecidableEq, Repr

def presumedToKnow (p : AgeProof) : Bool :=
  match p with
  | .driversLicense | .dpsId | .passport => false
  | _ => true

/-- § 28-22: "not less than $100.00 nor more than $2,000.00 for each offense". -/
def glueFine : Fine := ⟨dollars 100, dollars 2_000⟩

/-- Subsections of § 28-21, as lettered. -/
inductive Sub21 where
  | A | B | C | D | E | F | G | H | I
  deriving DecidableEq, Repr

/-- What each subsection of § 28-21 does. -/
def sub21Is : Sub21 → String
  | .A => "definitions" | .B => "sale to minors" | .C => "labels on products for sale"
  | .D => "labels on manufactured products" | .E => "sign at point of sale"
  | .F => "proof of age" | .G => "possession with intent to inhale"
  | .H => "defense: physicians" | .I => "defense: institutions"

/-- § 28-22: the subsection it names for "each day of display for sale". -/
def section28_22_displayRef : Sub21 := .F

/-! ### §§ 28-23 to 28-33 -/

/-- § 28-23: it is the franchised utility or cable company, "its officers,
agents or employees", that may not "direct or permit" a worker onto an easement
over private land unless the worker has identification or is "under the
immediate supervision" of one who has it. -/
def utilityIdOffense (directsOrPermits hasId supervisedByIdHolder : Bool) : Bool :=
  directsOrPermits && !hasId && !supervisedByIdHolder

/-- § 28-24: "on the premises of another in the nighttime, under suspicious
circumstances". **A choice:** "nighttime" is not defined in Chapter 28;
taken as a Bool input. -/
def nightTrespass (onAnothersPremises nighttime suspicious : Bool) : Bool :=
  onAnothersPremises && nighttime && suspicious

/-- § 28-26: altering or removing a city notice or placard. -/
def noticeRemoval (altersOrRemoves postedByCity : Bool) : Bool := altersOrRemoves && postedByCity

/-- § 28-29: "make a charge for the use of a toilet" open to the public. -/
def payToilet (charge : Cents) (openToPublic : Bool) : Bool := openToPublic && 0 < charge

/-- § 28-30: on a mass-transit vehicle, eating (driver of a vehicle not in
motion excepted), littering, or audible electronics (driver's equipment excepted). -/
structure BusConduct where
  massTransit : Bool
  eats : Bool
  isDriver : Bool
  inMotion : Bool
  litters : Bool
  audibleDevice : Bool
  driversTransitDevice : Bool

def busOffense (b : BusConduct) : Bool :=
  b.massTransit &&
    ((b.eats && !(b.isDriver && !b.inMotion)) || b.litters ||
     (b.audibleDevice && !b.driversTransitDevice))

/-- § 28-31: a dog in a convention-department or library building; defenses
for a city dog, a guide dog with a blind person, a rental agreement, parking areas. -/
def dogInBuilding (inBuilding cityDog guideDog rental parkingOnly : Bool) : Bool :=
  inBuilding && !(cityDog || guideDog || rental || parkingOnly)

/-- § 28-32: a lit candle on the listed grounds needs a container "sufficiently
large enough to catch and to retain the wax droppings". -/
def candleOffense (onListedGrounds lit catchesWax : Bool) : Bool := onListedGrounds && lit && !catchesWax

/-- § 28-33(a): a stick at a demonstration must be, if rectangular, no more
than 1/4 inch thick and 2 inches wide; otherwise no more than 3/4 inch at its
thickest; and of wood or cellulose. Sixteenths of an inch. (c): a defense for
an ambulatory aid with medical need. -/
def stickOk (rectangular : Bool) (thick16 wide16 : Nat) (cellulose : Bool) : Bool :=
  cellulose && (if rectangular then thick16 ≤ 4 && wide16 ≤ 32 else thick16 ≤ 12)

def stickOffense (atDemonstration rectangular : Bool) (thick16 wide16 : Nat)
    (cellulose ambulatoryAid : Bool) : Bool :=
  atDemonstration && !stickOk rectangular thick16 wide16 cellulose && !ambulatoryAid

/-! ### § 28-34 storage lots and salvage yards near churches, schools, homes -/

/-- § 28-34: the facts about a lot. Distances in feet. -/
structure Lot where
  /-- straight-line distance to a church, school or residence -/
  distanceFt : Nat
  /-- the use existed when the original application was filed -/
  lawfullyOperatingFirst : Bool
  specialPermit : Bool
  /-- longest consecutive cessation of use, days -/
  daysCeased : Nat
  bodyShop : Bool

/-- § 28-34(a): "within 300 feet". **A choice:** "within" includes 300. -/
def within300 (d : Nat) : Bool := d ≤ 300

/-- § 28-34(a), (b), (d), (h): unlawful within 300 feet unless the lot came
first or holds a special permit; a special permit "shall expire" if use is
"suspended ... for a period of 90 or more consecutive days". -/
def lotOffense (l : Lot) : Bool :=
  !l.bodyShop && within300 l.distanceFt && !l.lawfullyOperatingFirst &&
    !(l.specialPermit && l.daysCeased < 90)

/-- § 28-34(d)(1), (e): apply for a special permit "within 30 days". -/
def specialPermitTimely (daysAfter : Nat) : Bool := daysAfter ≤ 30

/-- § 28-34(d)(3): improvements damaged "in excess of 50 percent" of market
value "shall not be rebuilt". In dollars. -/
def mayRebuild (damage marketValue : Nat) : Bool := !(marketValue < 2 * damage)

/-- § 28-34(f)(4)d.: "a capital investment of at least $500,000.00". -/
def investmentOk (bookValue : Cents) : Bool := dollars 500_000 ≤ bookValue

/-- § 28-34(f)(2): newspaper notice and mailed notice "at least 15 days
before" the meeting; the sign posted "at least 15 days prior". -/
def improvementNoticeOk (newspaperDays mailDays signDays : Nat) : Bool :=
  15 ≤ newspaperDays && 15 ≤ mailDays && 15 ≤ signDays

/-- § 28-34(f): appeal notice "by the tenth day following the rendition". -/
def improvementAppealTimely (day : Nat) : Bool := day ≤ 10

/-- § 28-34's own subsection letters. -/
inductive Sub34 where
  | a | b | c | d | e | f | g | h
  deriving DecidableEq, Repr

/-- Where the improvement bar ("No holder of a special permit shall be
entitled to expand") and the 1982/1993 dates actually are. -/
def improvementBarAt : Sub34 := .d
/-- Where § 28-34(e) and (f)(1) say they are. -/
def improvementBarCited : Sub34 := .c

/-! ### §§ 28-37 to 28-43 signs and handbills -/

/-- § 28-37(d): "not less than $300.00 and not more than $500.00 for each
violation. Each day ... a separate offense." Same for §§ 28-38(d), 28-39(d). -/
def signFine : Fine := ⟨dollars 300, dollars 500⟩

/-- § 28-37(a), (b): an outdoor device to attract attention to a commercial
business, not permitted under the Sign Code. -/
def attentionDevice (outdoors commercial signCodePermitted : Bool) : Bool :=
  outdoors && commercial && !signCodePermitted

/-- § 28-38(a): posting on public property without council consent "entered
on its minutes". -/
def publicPosting (onPublicPlace councilConsent : Bool) : Bool := onPublicPlace && !councilConsent

/-- § 28-39(a): posting on a pole, tree, hydrant or sign in a public place. -/
def polePosting (onPublicStructure : Bool) : Bool := onPublicStructure

/-- §§ 28-38(b), 28-39(b): impounded signs are held "for a period of not more
than 30 days". -/
def heldLawfully (days : Nat) : Bool := days ≤ 30

/-- § 28-41: obscene matter (Penal Code § 43.24) visible where minors would be. -/
def obscenePosting (obscene visibleWhereMinors : Bool) : Bool := obscene && visibleWhereMinors

/-- § 28-42: "No bill distributor shall hand to or foist upon any person a
handbill without the consent of such person." -/
def handbillOffense (billDistributor consent : Bool) : Bool := billDistributor && !consent

/-- § 28-43(a)(3): the warning's stated fine; § 28-43(b) the warning on each face. -/
def warningStatesFine : Cents := dollars 500

def politicalWarningOffense (faces facesWithWarning : Nat) : Bool := facesWithWarning < faces

/-! ### §§ 28-44 to 28-49 -/

/-- § 28-44(b), (c), (e), (f): soliciting a prohibited substance. (c) asks two
things: corroboration of the solicited person's testimony, and circumstances
"strongly corroborative of both the solicitation itself and the actor's intent
that the other person act on the solicitation". (f): conduct that is also a state offense "shall not be prosecuted
under this section". -/
def drugSolicitation (solicits intentToAcquire corroborated circumstancesCorroborate
    lawfulTransaction officer stateOffense : Bool) : Bool :=
  solicits && intentToAcquire && corroborated && circumstancesCorroborate &&
    !lawfulTransaction && !officer && !stateOffense

/-- § 28-44(f): "not less than one hundred dollars ($100.00) nor more than two
thousand dollars ($2,000.00)". -/
def drugSolicitationFine : Fine := ⟨dollars 100, dollars 2_000⟩

/-- § 28-45(a): "Repeatedly shall mean on more than one occasion within a
one-year period." One entry per occasion, so two on one day count. **A
choice:** the period is any twelve months, counted as a calendar year from
either occasion with both end dates in (§ 1-2 "Year, month"), not the January
to December year. -/
def repeatedly : List Day → Bool
  | [] => false
  | a :: rest =>
    rest.any (fun b => decide (a.n ≤ (plusYears b 1).n) && decide (b.n ≤ (plusYears a 1).n)) ||
      repeatedly rest

/-- § 28-45(b)–(d): knowingly and repeatedly harass, or follow a person the
actor has previously harassed; a peace officer's investigation is a defense;
conduct that is also a state offense "shall not be prosecuted under this
section". `occasions`: the harassing, or the following. -/
def harassment (knowingly : Bool) (occasions : List Day) (officerInvestigating
    stateOffense : Bool) : Bool :=
  knowingly && repeatedly occasions && !officerInvestigating && !stateOffense

def harassmentFine : Fine := ⟨dollars 100, dollars 500⟩

/-- § 28-46(b), (d): after a request to stop, a solicitor in a public place
must stop "until there is a space of at least eight feet"; and no solicitation
"within a distance of eight feet" of an ATM, pay phone, meter, transit
facility, fuel pump or outdoor dining. Inches; "within eight feet" excludes
exactly eight feet, since (b) allows "at least eight feet". -/
def panhandlingOffense (inPublic requested : Bool) (inchesToSolicitee : Nat)
    (inchesToProtectedPlace : Option Nat) : Bool :=
  (inPublic && requested && inchesToSolicitee < 96) ||
    (match inchesToProtectedPlace with
     | some d => d < 96
     | none => false)

/-- § 28-47(b): an adult is "18 years of age or older", a child "younger than 18". -/
def isChild (age : Nat) : Bool := age < 18

/-- § 28-47(c)–(f): a child's discharge, or an adult's permitting a child's
discharge or possession by allowing unsupervised access; defenses for a supervised range, unlawful entry, justification, and
(for adults) reasonable precautions. -/
def childDischarge (age : Nat) (culpable range unlawfulEntry justified : Bool) : Bool :=
  isChild age && culpable && !(range || unlawfulEntry || justified)

def adultAccessOffense (age childAge : Nat) (culpable unsupervisedAccess
    childPossessesOrDischarges range unlawfulEntry justified precautions : Bool) : Bool :=
  !isChild age && isChild childAge && culpable && unsupervisedAccess &&
    childPossessesOrDischarges &&                                  -- (d), (e)
    !(range || unlawfulEntry || justified || precautions)

/-- § 28-47(g): "not less than $200.00 nor more than $500.00 per violation". -/
def firearmFine : Fine := ⟨dollars 200, dollars 500⟩

/-- § 28-47(f): the items of its first list as printed, each with whether it
ends in "or" (promising another item); all three do, the last included. -/
def firearmDefenseItems : List (String × Bool) :=
  [("range under adult supervision", true), ("access by unlawful entry", true),
   ("justified under Penal Code chapter 9", true)]

/-- § 28-48(b): a "known prostitute" was, "within one year previous to the date
of arrest", and "within the knowledge of the arresting officer", convicted of
prostitution or a listed offense. A calendar year (§ 1-2 "Year, month"),
counted back from the arrest. -/
def knownProstitute (conviction arrest : Day) (knownToOfficer : Bool) : Bool :=
  knownToOfficer && decide (conviction.n < arrest.n) && decide ((minusYears arrest 1).n ≤ conviction.n)

/-- § 28-48(a): loitering in a public place with intent; a defense that the
explanation given "was true and disclosed a lawful purpose". -/
def loiteringProstitution (intent explanationTrueLawful : Bool) : Bool :=
  intent && !explanationTrueLawful

/-- § 28-48(a): "No arrest shall be made ... unless the arresting officer first
affords the actor an opportunity to explain his conduct". It bars the arrest;
it is not an element of the offense. -/
def loiteringArrestAllowed (affordedOpportunity : Bool) : Bool := affordedOpportunity

/-- § 28-48(d): "not less than $500.00 nor more than $2,000.00". -/
def loiteringFine : Fine := ⟨dollars 500, dollars 2_000⟩

/-- § 28-49(a): a major event draws "75,000 or more persons" to "an area of one
square mile or less". Area in acres (640 to the square mile). -/
def majorEvent (persons acres : Nat) : Bool := 75_000 ≤ persons && acres ≤ 640

/-- § 28-49(b): the mayor's order filed "at least ten days before" the zone
period. (c), (d): a tent in a zone is unlawful unless it is part of the event's
support apparatus, "set up by or on authorization of the persons conducting the
major event", and not used commercially. -/
def zoneOrderTimely (daysBefore : Nat) : Bool := 10 ≤ daysBefore

def tentOffense (inZoneDuringPeriod eventApparatus authorized commercialUse : Bool) : Bool :=
  inZoneDuringPeriod && !(eventApparatus && authorized && !commercialUse)

/-! ## 3. Statements and proofs -/

/-- § 28-22's per-day rule for display points at (F), which is about proof of
age; the display rule is (E). -/
theorem display_rule_is_E_not_F :
    sub21Is section28_22_displayRef = "proof of age" ∧
    sub21Is .E = "sign at point of sale" ∧ section28_22_displayRef ≠ .E := by decide

/-- § 28-17: the defined term and the term used differ. -/
def definedTerm17 : String := "sexually explicit nudity"
def usedTerm17 : String := "sexually implicit nudity"

theorem implicit_is_not_defined : usedTerm17 ≠ definedTerm17 := by decide

/-- § 28-34 points to (c) for the improvement bar and dates; they are in (d). -/
theorem improvement_bar_is_in_d : improvementBarCited ≠ improvementBarAt := by decide

/-- § 28-1's $4,000 maximum fits § 54.001 only as refuse dumping. -/
theorem ditch_fine_over_cap :
    fitsCap ditchFine .dumpingRefuse = true ∧ fitsCap ditchFine .fireSafety = false ∧
    fitsCap ditchFine .zoning = false ∧ fitsCap ditchFine .publicHealthSanitation = false ∧
    fitsCap ditchFine .ordinary = false := by decide

/-- §§ 28-14, 28-44, 28-48: a $2,000 maximum fits § 54.001 only in the
fire, zoning or health category, not as an ordinary rule. -/
theorem prostitution_fine_needs_category :
    fitsCap rentingFine .ordinary = false ∧ fitsCap loiteringFine .ordinary = false ∧
    fitsCap drugSolicitationFine .ordinary = false ∧
    fitsCap rentingFine .fireSafety = true ∧ fitsCap rentingFine .zoning = true ∧
    fitsCap rentingFine .publicHealthSanitation = true := by decide

/-- The $300–$500 sign fines and the general penalty fit every category. -/
theorem sign_fines_fit (c : PenaltySubject) :
    fitsCap signFine c = true ∧ fitsCap generalPenalty c = true := by cases c <;> decide

/-- § 28-21: six chemicals of (B) are not on the (E) sign. -/
theorem sign_omits_B_chemicals :
    (volatileB.filter fun c => !signListE.contains c) =
      [.trichloroethane, .methanol, .amylNitrite, .butylNitrite, .nitrousOxide, .diethylEther] := by
  decide

/-- The (A) list and the sign agree in length: 20 solvents each. -/
theorem sign_matches_A : solventsA.length = 20 ∧ signListE = solventsA := by decide

/-- Selling nitrous oxide to a 17-year-old is an offense though no sign warns of it. -/
example : glueSaleToMinor false [.nitrousOxide] 17 true false = true := by decide
example : glueSaleToMinor false [.nitrousOxide] 18 true false = false := by decide
/-- Ethanol is an (A) solvent but not a (B) chemical: only a glue or aerosol
product containing it is covered. -/
example : glueSaleToMinor false [.ethanol] 17 true false = false ∧
    glueSaleToMinor true [.ethanol] 17 true false = true := by decide

/-- § 28-47(f): the first list's last item ends in "or" with nothing after. -/
theorem firearm_defense_list_dangles :
    firearmDefenseItems.length = 3 ∧ (firearmDefenseItems.getLast?.map (·.2)) = some true := by
  decide

/-- § 28-7: a six-year-old alone for six minutes is an offense; for five
minutes it is not; a 14-year-old attendant is enough, a 13-year-old is not. -/
theorem child_six_alone_five_minutes :
    unattendedChild ⟨6, 6, none, true⟩ = true ∧
    unattendedChild ⟨6, 5, none, true⟩ = false ∧
    unattendedChild ⟨6, 30, some 14, true⟩ = false ∧
    unattendedChild ⟨6, 30, some 13, true⟩ = true ∧
    unattendedChild ⟨7, 30, none, true⟩ = false := by decide

/-- § 28-7 never reaches a child of seven or older, whatever the facts. -/
theorem seven_never_covered (c : CarChild) (h : 7 ≤ c.childAge) : unattendedChild c = false := by
  simp [unattendedChild]; intro _ _; omega

/-- § 28-9: wire at six feet is lawful anywhere; lower wire on a full acre is
lawful only away from sidewalks. -/
theorem barbed_wire_cases :
    barbedWireOffense ⟨72, 1_000, true⟩ = false ∧
    barbedWireOffense ⟨60, 43_560, false⟩ = false ∧
    barbedWireOffense ⟨60, 43_560, true⟩ = true ∧
    barbedWireOffense ⟨60, 43_559, false⟩ = true := by decide

/-- § 28-10: the electric fence must be at least as tall as the lowest lawful
perimeter wall (6 ft), and may be taller than the tallest (8 ft is less than 10). -/
theorem electric_fence_heights :
    ∃ e : ElectricFence, fenceStandardsMet e = true ∧ e.perimeterHeightFt < e.heightFt := by
  exact ⟨⟨12, true, false, 6, 12, 60, true, 6, false, 26, 10, 50, 1, 3, true, false,
    true, false, true, true⟩, by decide, by decide⟩

/-- § 28-10(a)(6): at noon on an open day without security, the fence may not
be live; at 5:01 p.m. it may. -/
theorem fence_hours :
    activationAllowed (hm 12 0) false false = false ∧ activationAllowed (hm 17 1) false false = true ∧
    activationAllowed (hm 12 0) true false = true := by decide

/-- § 28-10: an electrified fence exactly five feet from a sidewalk is "within
five feet", so an open perimeter fence fails there and a solid one does not. An
open perimeter fence next to a home fails wherever the sidewalk is. -/
example :
    fenceStandardsMet ⟨12, true, false, 6, 12, 60, true, 5, false, 26, 10, 50, 1, 3, true, false,
      true, false, true, true⟩ = false ∧
    fenceStandardsMet ⟨12, true, false, 6, 12, 60, true, 5, true, 26, 10, 50, 1, 3, true, false,
      true, false, true, true⟩ = true ∧
    fenceStandardsMet ⟨12, true, false, 6, 12, 60, true, 50, false, 26, 10, 50, 1, 3, true, false,
      true, true, true, true⟩ = false := by decide

/-- § 28-5: a sign that does not state the warning is no notice. -/
example : guardDogOffense ⟨false, false, true, 16, true, false⟩ = true ∧
    guardDogOffense ⟨false, false, true, 16, true, true⟩ = false := by decide

/-- § 28-12: a 72-inch fence enclosing an abandoned hole suffices; 71 does not. -/
example : excavationOffense ⟨true, 72, true, false, false, false, true⟩ = false := by decide
example : excavationOffense ⟨true, 71, true, false, false, false, true⟩ = true := by decide
/-- A six-foot wooden fence is neither chain link nor masonry. -/
example : excavationOffense ⟨true, 72, true, false, false, false, false⟩ = true := by decide

/-- § 28-12(b): ten days of an open excavation, at most $20,000. -/
example : perDay excavationFine.hi 10 = dollars 20_000 := by decide

/-- § 28-14(c): 27 days is not enough for the defense; 28 is. -/
theorem long_rental_boundary :
    longRentalDefense 27 true = false ∧ longRentalDefense 28 true = true := by decide

/-- § 28-33: a 1/4-inch by 2-inch lath is lawful; a 3/4-inch dowel is; a
1-inch dowel is not. -/
example : stickOk true 4 32 true = true ∧ stickOk false 12 0 true = true ∧
    stickOk false 16 0 true = false := by decide

/-- § 28-34: a lot 300 feet from a home without a special permit is
unlawful; at 301 feet it is not; a special permit is lost by 90 days' cessation. -/
theorem lot_boundary :
    lotOffense ⟨300, false, false, 0, false⟩ = true ∧
    lotOffense ⟨301, false, false, 0, false⟩ = false ∧
    lotOffense ⟨100, false, true, 89, false⟩ = false ∧
    lotOffense ⟨100, false, true, 90, false⟩ = true := by decide

/-- § 28-34(d)(3): damage of exactly half the value may be rebuilt; more may not. -/
example : mayRebuild 50 100 = true ∧ mayRebuild 51 100 = false := by decide

/-- § 28-45: two occasions on one day are "repeatedly"; so are two exactly a
year apart, across a leap day too; a day more is not. -/
theorem repeatedly_boundary :
    repeatedly [date 2027 3 1, date 2027 3 1] = true ∧
    repeatedly [date 2027 3 1, date 2028 3 1] = true ∧
    repeatedly [date 2027 3 1, date 2028 3 2] = false ∧
    repeatedly [date 2027 3 1] = false := by decide

/-- § 28-48(b): a conviction 366 days before the arrest, across a leap day, is
within one year; one the officer does not know of does not count. -/
example : knownProstitute (date 2027 3 1) (date 2028 3 1) true = true ∧
    knownProstitute (date 2027 3 1) (date 2028 3 2) true = false ∧
    knownProstitute (date 2027 3 1) (date 2028 3 1) false = false ∧
    knownProstitute (date 2028 3 1) (date 2028 3 1) true = false := by decide

/-- § 28-48(a): no chance to explain bars the arrest, not the offense. -/
example : loiteringProstitution true false = true ∧ loiteringArrestAllowed false = false := by decide

/-- § 28-13(b), § 28-21(G): the manager who lets it happen, and possession to
inhale. § 28-42 reaches only a bill distributor. -/
example : permitSolicitation true true true false false false = true ∧
    inhalantPossession true true true false = true ∧
    inhalantPossession true true true true = false ∧
    handbillOffense false false = false ∧ handbillOffense true false = true := by decide

/-- § 28-21(C): a small unlabeled can is an offense, but not a physician's sale.
§ 28-23: no direction or permission, no offense. -/
example : labelOffense true true false 12 false = true ∧ labelOffense true true false 12 true = false ∧
    utilityIdOffense true false false = true ∧ utilityIdOffense false false false = false := by decide

/-- § 28-47(d)–(e): access alone, with no possession or discharge, is not it;
§ 28-49(d): an unauthorized tent has no defense. -/
example : adultAccessOffense 30 10 true true false false false false false = false ∧
    tentOffense true true false false = true ∧ tentOffense true true true false = false := by decide

/-- § 28-46: a solicitor exactly eight feet from an ATM is lawful; an inch
closer is not; a request at nine feet does not make it an offense. -/
theorem panhandling_boundary :
    panhandlingOffense true false 0 (some 96) = false ∧
    panhandlingOffense true false 0 (some 95) = true ∧
    panhandlingOffense true true 108 none = false := by decide

/-- § 28-47: an 18-year-old's discharge is not under (c); a supervised range is a defense. -/
example : childDischarge 18 true false false false = false ∧
    childDischarge 17 true false false false = true ∧
    childDischarge 17 true true false false = false := by decide

/-- § 28-49: 75,000 people in 640 acres is a major event; in 641 acres it is not. -/
example : majorEvent 75_000 640 = true ∧ majorEvent 75_000 641 = false ∧
    majorEvent 74_999 1 = false := by decide

/-- The sign fines, each day: a sign left up for a week can reach $3,500. -/
example : perDay signFine.hi 7 = dollars 3_500 := by decide

/-- § 28-43's warning states $500, the maximum of §§ 28-38 and 28-39. -/
theorem warning_matches_fine : warningStatesFine = signFine.hi := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def deadStateCitations : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 28-44 and 28-47(h) cite Articles 4476-13a, 4476-14 and \
    4476-15 of the Revised Civil Statutes and 'article 45.54' of the Code of Criminal \
    Procedure, none in force. Do the definitions follow the Health and Safety Code \
    successors (chs. 481, 483, 485), as § 28-44's 'or any amendments thereto' suggests?"
  assumed := "Yes; the terms are read through the recodified statutes."

def signIntervals : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 28-10(a)(5): are warning signs 'at intervals of not less \
    than fifty feet' a minimum spacing or a maximum gap?"
  assumed := "A maximum gap: signs no more than 50 feet apart (`fenceStandardsMet`)."

def ditchCategory : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 28-1: is obstructing a ditch 'the dumping of refuse' under \
    Local Government Code § 54.001(b)(2), so that the $4,000 maximum may stand?"
  assumed := "Only when the thing deposited is refuse (`ditch_fine_over_cap`)."

theorem deadStateCitations_settled : Settled deadStateCitations := sorry
theorem signIntervals_settled : Settled signIntervals := sorry
theorem ditchCategory_settled : Settled ditchCategory := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch28MiscOffenses
