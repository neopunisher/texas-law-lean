import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 28, Subchapter 28E: Metal Recycling Entities

The Regulations of Harris County, Texas Governing Metal Recycling Entities
(Order of 12-4-2012), Sections 1–20: who needs a license and what it costs
(§§ 3–5, 10), what is recorded for each purchase and for how long (§§ 6, 9,
13–16), the 72-hour hold and its exceptions (§ 8), the peace officer hold on
suspected stolen property (§ 12), what may not be bought at all (§§ 9, 14–17),
the yard standards and purchasing hours (§ 18), and rejection, revocation,
notice, appeal and hearing (§ 19). Written from `data/derived/harris/text.jsonl`
in the three passes of `TxLaw.Rules.Theft`:

1. **Types** – the facts the regulations ask about.
2. **The text, clause by clause** – each test named after its section.
3. **Statements and proofs** – what follows, including gaps and conflicts.

Money is in cents; heights and distances in inches or feet as named; times of
day in minutes after midnight; clock times in whole hours counted from Monday
00:00 of week 0 (so day `h / 24`, weekday `(h / 24) % 7` with 0 = Monday);
retention periods and deadlines in days.

Findings stated as theorems rather than settled silently:
* § 2 takes "a purchase of regulated material from a ... commercial, retail,
  or other seller that sells regulated material in the ordinary course of the
  seller's business" outside the whole article, yet § 8(c) sets record-keeping
  conditions for exactly such purchases (`sec2_swallows_8c`).
* § 9(a) lets an entity receive items from a minor accompanied by a consenting
  parent, but § 6(a)(4) requires verified evidence that "the person
  transferring, selling or otherwise giving the items is at least 18 years of
  age"; outside aluminum cans the permitted transaction cannot be recorded
  (`minor_with_parent_cannot_be_recorded`).
* § 14(b) covers property of "a governmental agency, including ... political
  subdivisions", which includes Harris County, and lets it be bought on a
  receipt from the agency; § 14(a) allows County property only on a County
  Purchasing Agent bill of sale or Commissioners Court order
  (`county_property_14b_allows_14a_forbids`).
* § 18(c)(1) sets a separate rule for sides within 100 feet of a street, but
  gives the same six-foot height as § 18(c)(2) for all other sides; the
  distinction does nothing (`street_side_rule_is_idle`).
* § 17 exempts window air conditioning units from the HVAC-permit rule, but
  "air conditioning units" are "building construction materials" (§ 1), so
  § 13(b) still applies to them (`window_unit_still_section13`).
* § 13(a) requires compliance with "Sections 6, 7, 8, 9 and 10 and Section
  12"; § 10 is about changing the business name or address and says nothing
  about items, while § 11 (no theft offenses) is left out (`sec13a_list`).
* § 19(d) says the decision is delivered "in the same manner as a notice under
  subsection D(1) above"; there is no D(1), and the notice rule is § 19(b)
  (`no_subsection_d1_notice`).
* § 12(b) overrides § 8 ("Notwithstanding"), so an item exempt from the 72-hour
  hold under § 8(c) is still held 60 days on a peace officer's request
  (`officer_hold_beats_8c`).
* Video is kept one year (§ 6(e)), every other record three
  (`video_shortest_retention`).
* §§ 6(b), 6(e), 7, 12(c) and 18(m) each make their own breach a ground for
  revocation; § 19(a) already makes "failure to comply with any provision" one
  (`specific_grounds_redundant`).
* § 4(b) has "the County" decide; § 19(a) has rejection turn on what "the
  Sheriff determines". Both are kept as separate inputs.
* § 19(a), (c) speak of an existing "permit" though the instrument is a
  "license" everywhere else; read as the license.
* The "State Law Reference" cites Transportation Code ch. 396 (junkyards); the
  definitions are those of Occupations Code § 1956.001, cited in § 1 with
  malformed pin cites ("1956(4)", "1956.-001(8)").
* §§ 15 and 18(g) speak of "a recycling entity" and "recycled metal facility",
  terms not defined; read as a metal recycling entity.

Not modelled: the content of Occupations Code § 1956.001's definitions and the
§ 1956.037 hold procedure (cited), the County Fire Marshal's fuel storage
requirements and the Flood Plain Management regulations (parameters), and the
penalty for the § 6(d) misdemeanor, which the text does not give (parameter).
A reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BusinessMetalRecycling

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Days of the week, for § 18(n). -/
inductive Weekday where
  | mon | tue | wed | thu | fri | sat | sun
  deriving DecidableEq, Repr

/-- Weekday of an hour counted from Monday 00:00 of week 0. -/
def weekdayOfHour (h : Nat) : Weekday :=
  match (h / 24) % 7 with
  | 0 => .mon | 1 => .tue | 2 => .wed | 3 => .thu | 4 => .fri | 5 => .sat
  | _ => .sun

/-- Kind of seller, § 2(1). -/
inductive SellerKind where
  /-- A public utility. -/
  | publicUtility
  /-- A manufacturing, industrial, commercial, retail or other seller that
  sells regulated material in the ordinary course of its business. -/
  | ordinaryCourse
  /-- Anyone else: the general public. -/
  | general
  deriving DecidableEq, Repr

/-- How a § 8(c) seller established that it sells in the ordinary course. -/
inductive Credential where
  /-- § 8(c)(1): a valid city or county metal recycling entity license. -/
  | mreLicense
  /-- § 8(c)(2): a valid city or county construction, demolition,
  electrical, plumbing or HVAC permit. -/
  | constructionPermit
  /-- § 8(c)(3): a valid state professional license or a Comptroller sales
  tax identification number. -/
  | stateLicenseOrTaxId
  deriving DecidableEq, Repr

/-- Markings on an item, §§ 14–16. -/
inductive Marking where
  | none
  /-- "Property of Harris County" or other marks of County ownership, § 14(a). -/
  | harrisCounty
  /-- Another governmental agency (City of Houston, State, United States ...), § 14(b). -/
  | otherGovernment
  /-- An electrical, telephone, cable or other public utility, § 14(c). -/
  | utility
  /-- A private company, § 16. -/
  | privateCompany
  deriving DecidableEq, Repr

/-- Documents a seller can present for an item. -/
structure Documents where
  /-- § 14(a): bill of sale from the County Purchasing Agent, or certified
  copy of a Commissioners Court order authorizing the sale. -/
  countySale : Bool := false
  /-- § 14(b)(1): seller is an authorized agency employee with written authorization. -/
  agencyAuthorization : Bool := false
  /-- §§ 14(b)(2), 14(c), 15: a valid receipt evidencing the seller's purchase. -/
  receipt : Bool := false
  /-- §§ 13(b)(2), 16: a written signed statement of lawful ownership, a
  receipt from the lawful owner, or the owner's written authorization. -/
  ownershipStatement : Bool := false
  /-- § 17: a valid city HVAC permit or state HVAC license. -/
  hvacCredential : Bool := false
  deriving DecidableEq, Repr

/-- One item offered to a metal recycling entity. -/
structure Item where
  aluminumCans : Bool := false
  /-- A building construction material, § 1. -/
  buildingMaterial : Bool := false
  marking : Marking := .none
  /-- The entity "knows or should reasonably be expected to know" the item
  belongs to a government (§ 14(b)), a utility (§ 14(c)) or private company (§ 16). -/
  knownOwner : Marking := .none
  originalPackaging : Bool := false
  centralAcPart : Bool := false
  windowAcUnit : Bool := false
  /-- § 13(b)(1): serial number or other identifying characteristics recorded. -/
  serialRecorded : Bool := false
  deriving DecidableEq, Repr

/-- The person offering items. -/
structure Seller where
  kind : SellerKind := .general
  age : Nat
  /-- § 9(a)(1): accompanied by a parent or guardian who consents in writing. -/
  parentConsentInWriting : Bool := false
  deriving DecidableEq, Repr

/-- The § 6(a) entries for one transaction. -/
structure Record where
  dateTime : Bool
  nameAddress : Bool
  thumbprint : Bool
  /-- § 6(a)(4): verified evidence, by a photo personal identification
  document, that the transferor "is at least 18 years of age". -/
  ageVerified18 : Bool
  vehicleAndPlate : Bool
  transactionNumber : Bool
  itemDescription : Bool
  photo : Bool
  employee : Bool
  /-- § 6(a)(10): ownership document presented or ownership statement signed. -/
  ownershipShown : Bool
  /-- Entered daily, in English, in the real-time electronic web-based database. -/
  inDatabase : Bool
  deriving DecidableEq, Repr

/-- The § 4(a) application. -/
structure Application where
  nameResidence : Bool
  citizenshipStatement : Bool
  federalTaxId : Bool
  /-- Partners, officers and directors, or owners/officers/managers. -/
  principals : Bool
  /-- Fixed location and proof of ownership or the owner's written permission. -/
  locationAndOwnerConsent : Bool
  daysAndHours : Bool
  /-- Birth date and place, residences in the five preceding years. -/
  birthAndResidences : Bool
  criminalHistoryStatement : Bool
  /-- Statement that no one listed had a license revoked "during the past one
  year period"; `false` if it cannot truthfully be made. -/
  noRevocationPastYear : Bool
  signed : Bool
  swornAndNotarized : Bool
  /-- Applicant's age shown by a photo personal identification document. -/
  applicantAge : Nat
  /-- "such other information as determined to be necessary by the County". -/
  otherRequired : Bool := true
  deriving DecidableEq, Repr

/-- A yard side for § 18(c)–(d). Lengths in inches. -/
structure Side where
  /-- Generally parallel to and within 100 feet of a public street right-of-way. -/
  nearStreet : Bool
  heightIn : Nat
  solid : Bool
  /-- Materials used on this side (wood, masonry, corrugated metal, chain link). -/
  materials : List String
  chainLinkWithSlats : Bool := true
  gapToGroundIn : Nat
  plumbAndSquare : Bool := true
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 1: definitions -/

/-- § 1, "Minor": "any person under 18 years of age". -/
def isMinor (age : Nat) : Bool := age < 18

/-- § 1, "County Peace Officer": the Sheriff, a Constable, or their deputies. -/
inductive CountyPeaceOfficer where
  | sheriff | constable | deputy
  deriving DecidableEq, Repr

/-- § 1, "Building construction materials", the listed kinds ("and other
similar materials" makes the list open, modelled by `Item.buildingMaterial`). -/
def buildingMaterialsListed : List String :=
  ["copper pipe", "copper tubing", "copper wiring", "aluminum wire",
   "aluminum siding", "plumbing supplies", "electrical supplies", "window glass",
   "window frames", "doors", "doorframes", "downspouts", "gutters", "lumber",
   "air conditioning units"]

/-! ### § 2: activities the regulations do not reach -/

/-- § 2: the article does not apply to (1) a purchase from a public utility or
an ordinary-course seller, (2) a purchase by an iron and steel manufacturer
melting scrap, or (3) transport to or from the entity. -/
def sec2Exempt (seller : SellerKind) (buyerIsSteelMelter transportOnly : Bool) : Bool :=
  seller == .publicUtility || seller == .ordinaryCourse || buyerIsSteelMelter || transportOnly

/-! ### §§ 3–5, 10: license -/

/-- § 3: acting as a metal recycling entity in the unincorporated area
requires a license, one per permanent location. -/
def licensed (locations licenses : Nat) : Bool := locations ≤ licenses

/-- § 3: the license is posted in a conspicuous place on the premises. -/
def posted (conspicuous : Bool) : Bool := conspicuous

/-- § 4(a): the application is complete. -/
def Application.complete (a : Application) : Bool :=
  a.nameResidence && a.citizenshipStatement && a.federalTaxId && a.principals &&
  a.locationAndOwnerConsent && a.daysAndHours && a.birthAndResidences &&
  a.criminalHistoryStatement && a.noRevocationPastYear && a.signed &&
  a.swornAndNotarized && 18 ≤ a.applicantAge && a.otherRequired

/-- § 4(b): the County "shall ... issue a license unless it finds the
information ... incomplete, materially false or incorrect or the applicant has
failed in any material way to comply". -/
def mustIssue (a : Application) (materiallyFalse failedToComply : Bool) : Bool :=
  a.complete && !materiallyFalse && !failedToComply

/-- § 4(c): a refusal leads to Section 19. -/
def refusalProcedure : String := "Section 19"

/-- § 4(d): written notice of a change in application information "within
seven days after such change". -/
def changeNoticeDays : Nat := 7
def changeNoticeTimely (daysAfterChange : Nat) : Bool := daysAfterChange ≤ changeNoticeDays

/-- § 5: "$250.00 yearly, payable prior to the issuance of the license". -/
def licenseFee : Nat := 250_00

/-- § 5: valid one year from issuance. Choice: a year is 365 days. -/
def expiresOn (issuedDay : Nat) : Nat := issuedDay + 365

/-- Fees for `years` years of licensing at one location with `moves` changes
of name or address (§ 10: "pay the full license fee" again for each). -/
def feesOver (years moves : Nat) : Nat := (years + moves) * licenseFee

/-- § 10: on a change of name or address the licensee "immediately" applies
for a new license; the original is surrendered when the amended one issues. -/
structure Change where
  appliedImmediately : Bool
  paidFullFee : Bool
  newSiteApproved : Bool
  originalSurrendered : Bool
  deriving DecidableEq, Repr

def Change.newLicenseIssues (c : Change) : Bool :=
  c.appliedImmediately && c.paidFullFee && c.newSiteApproved && c.originalSurrendered

/-! ### § 6: records -/

/-- § 6(a): the record of a transaction. Sales or transfers of aluminum cans
are excepted. -/
def Record.complete (r : Record) : Bool :=
  r.dateTime && r.nameAddress && r.thumbprint && r.ageVerified18 &&
  r.vehicleAndPlate && r.transactionNumber && r.itemDescription && r.photo &&
  r.employee && r.ownershipShown && r.inDatabase

def sec6aSatisfied (cansOnly : Bool) (r : Record) : Bool := cansOnly || r.complete

/-- § 6(a)(4) can only be entered truthfully when the transferor is 18 or over. -/
def canVerify18 (s : Seller) : Bool := 18 ≤ s.age

/-- § 6(b): the record (less the thumbprint) is forwarded "before the close of
business on each day" the entity is open. `forwardedSameDay`: sent that day. -/
def sec6bSatisfied (openThatDay forwardedSameDay : Bool) : Bool :=
  !openThatDay || forwardedSameDay

/-- Retention periods, in days (a year is 365 days). -/
def year : Nat := 365
/-- § 6(b): thumbprints "no less than three years". -/
def thumbprintRetention : Nat := 3 * year
/-- § 6(c): receipts "not less than three years from the date of each transaction". -/
def receiptRetention : Nat := 3 * year
/-- § 6(e): video "one year from the date of the latest transaction recorded thereon". -/
def videoRetention : Nat := 1 * year
/-- § 8(c): the copy or number of the seller's credential, three years. -/
def credentialRetention : Nat := 3 * year
/-- § 9(b): parental consent statements, three years. -/
def consentRetention : Nat := 3 * year
/-- §§ 14(a)–(c), 15, 16: sale documents, three years. -/
def saleDocRetention : Nat := 3 * year

def retentions : List Nat :=
  [thumbprintRetention, receiptRetention, videoRetention, credentialRetention,
   consentRetention, saleDocRetention]

/-- § 6(c): a consecutively numbered receipt dated on the day of the
transaction listing the items; the printed database record suffices. -/
def receiptOk (numberedConsecutively datedSameDay listsItems printedRecord : Bool) : Bool :=
  printedRecord || (numberedConsecutively && datedSameDay && listsItems)

/-- § 6(d): refusing to show records on request, or not keeping them, is a
misdemeanor. The penalty is not given in the text: `fine` is a parameter. -/
def sec6dOffense (maintained exhibitedOnRequest : Bool) : Bool :=
  !maintained || !exhibitedOnRequest

/-- § 6(d) penalty: whatever amount (in cents) other law sets; the text gives none. -/
def sec6dPenalty (fine : Nat) (maintained exhibitedOnRequest : Bool) : Nat :=
  if sec6dOffense maintained exhibitedOnRequest then fine else 0

/-- § 6(e): each transaction video recorded and a notice posted to the
Sheriff's specification (text, print size, colours and location are the
Sheriff's: the parameter `meetsSheriffSpec`). -/
def sec6eSatisfied (videoed : Bool) (videoAgeDays : Nat) (kept : Bool)
    (noticePosted meetsSheriffSpec : Bool) : Bool :=
  videoed && (videoAgeDays > videoRetention || kept) && noticePosted && meetsSheriffSpec

/-! ### § 7: stock open for examination -/

/-- § 7: stock accessible to any peace officer "at any time during ordinary
business hours". -/
def sec7Violated (duringBusinessHours accessible : Bool) : Bool :=
  duringBusinessHours && !accessible

/-! ### § 8: the hold -/

/-- An hour counts toward § 8(a)'s 72 hours unless its day is a Saturday,
Sunday or holiday. The holiday calendar is not in the text: `holiday` (on day
numbers) is a parameter. -/
def counts (holiday : Nat → Bool) (h : Nat) : Bool :=
  let d := h / 24
  d % 7 < 5 && !holiday d

/-- Counted hours among the `n` hours starting at `start`. -/
def countedHours (holiday : Nat → Bool) (start : Nat) : Nat → Nat
  | 0 => 0
  | n + 1 => countedHours holiday start n + (if counts holiday (start + n) then 1 else 0)

/-- § 8(a): "72 hours after receipt, excluding weekends and holidays". -/
def holdHours : Nat := 72

/-- § 8(a): aluminum cans need not be kept "for more than 24 hours". Choice:
these are plain clock hours (the text excludes weekends only from the 72). -/
def canHoldHours : Nat := 24

/-- § 8(c): the hold does not apply if the entity verified and recorded one of
the listed credentials. -/
def sec8cExempt (cred : Option Credential) (recorded : Bool) : Bool :=
  cred.isSome && recorded

/-- § 8(a): may the entity sell, dismantle, deface, alter or dispose of an item
received at hour `received`, at hour `now`? -/
def mayDispose (holiday : Nat → Bool) (cans : Bool) (cred : Option Credential)
    (recorded : Bool) (received now : Nat) : Bool :=
  received ≤ now &&
  (sec8cExempt cred recorded ||
    (if cans then received + canHoldHours ≤ now
     else holdHours ≤ countedHours holiday received (now - received)))

/-- § 8(a): during the hold items are kept at the business location, in the
exact form received, identifiable from the database, and examinable. -/
def heldProperly (atLocation exactForm identifiable examinable : Bool) : Bool :=
  atLocation && exactForm && identifiable && examinable

/-! ### § 9: minors -/

/-- § 9(a): no purchase or receipt of an item claimed by, or in the possession
or control of, a minor unless (1) a parent or guardian is present and consents
in writing, or (2) the items are only aluminum cans. -/
def sec9aAllows (s : Seller) (cansOnly : Bool) : Bool :=
  !isMinor s.age || s.parentConsentInWriting || cansOnly

/-! ### § 11: prohibited acts -/

/-- § 11: things a metal recycling entity shall not do. -/
inductive Sec11Act where
  | violateChapter | violateHealthRule | theftOffense | penal37_09 | penal37_10
  | falsifyApplication | falsifyRenewal | falsifyRecords
  deriving DecidableEq, Repr

/-- Every § 11 act is forbidden; the Sheriff may investigate any of them. -/
def sec11Forbidden (_ : Sec11Act) : Bool := true

/-! ### § 12: suspected stolen property -/

/-- § 12(a): report "immediately" by formal complaint to the Sheriff any offer
of property known, or that by reasonable diligence should be known, to be
stolen, and any acquired property later suspected stolen. -/
def mustReport (knownOrShouldKnowStolen laterSuspected : Bool) : Bool :=
  knownOrShouldKnowStolen || laterSuspected

/-- § 12(b): a peace officer's hold lasts 60 days. -/
def officerHoldDays : Nat := 60
/-- § 12(b)(3): extension "for up to 24 months from the date the request is
received". Choice: a month is 30 days. -/
def maxExtensionDays : Nat := 24 * 30

/-- Ways a § 12(b) hold ends early. -/
structure HoldRelease where
  releasedToOfficer : Bool := false
  officerReleased : Bool := false
  courtOrder : Bool := false
  /-- Days of a written extension request, if one was made. -/
  extendedTo : Option Nat := none
  deriving DecidableEq, Repr

/-- § 12(b): may the property be processed or removed `day` days after the
peace officer's request? -/
def mayRemove12b (r : HoldRelease) (day : Nat) : Bool :=
  r.releasedToOfficer || r.officerReleased || r.courtOrder ||
  match r.extendedTo with
  | some e => min e maxExtensionDays ≤ day
  | none => officerHoldDays ≤ day

/-- §§ 8 and 12(b) together: "Notwithstanding the provisions of Section 8", a
requested hold applies whether or not § 8 would allow disposal. -/
def mayDisposeOverall (holiday : Nat → Bool) (cans : Bool) (cred : Option Credential)
    (recorded : Bool) (received now : Nat) (officerHold : Option (HoldRelease × Nat)) : Bool :=
  mayDispose holiday cans cred recorded received now &&
  match officerHold with
  | some (r, day) => mayRemove12b r day
  | none => true

/-! ### § 13: building construction materials -/

/-- § 13(a): "Sections 6, 7, 8, 9 and 10 and Section 12". -/
def sec13aSections : List Nat := [6, 7, 8, 9, 10, 12]

/-- § 13(b): before receiving or disposing of building construction material,
record its serial number or identifying characteristics, and obtain an
ownership statement, owner's receipt, or owner's authorization. -/
def sec13bSatisfied (i : Item) (d : Documents) : Bool :=
  !i.buildingMaterial || (i.serialRecorded && d.ownershipStatement)

/-! ### §§ 14–17: property that may not be bought -/

/-- § 14(a): County-marked property only on a County sale with a Purchasing
Agent bill of sale or certified Commissioners Court order. -/
def sec14aAllows (i : Item) (d : Documents) : Bool :=
  i.marking != .harrisCounty || d.countySale

/-- Is the item a government's, by marking or knowledge, for § 14(b)? The text
names "political subdivisions", which includes the County. -/
def governmental (m : Marking) : Bool := m == .harrisCounty || m == .otherGovernment

/-- § 14(b): government property only from an authorized employee with written
authorization, or on the seller's receipt from the agency. -/
def sec14bAllows (i : Item) (d : Documents) : Bool :=
  !(governmental i.marking || governmental i.knownOwner) || d.agencyAuthorization || d.receipt

/-- § 14(c): utility property only on the seller's receipt from the utility. -/
def sec14cAllows (i : Item) (d : Documents) : Bool :=
  !(i.marking == .utility || i.knownOwner == .utility) || d.receipt

/-- § 15: original packaging only with a receipt or proof of purchase. -/
def sec15Allows (i : Item) (d : Documents) : Bool := !i.originalPackaging || d.receipt

/-- § 16: private company property only with an ownership statement,
owner's receipt or owner's authorization. -/
def sec16Allows (i : Item) (d : Documents) : Bool :=
  !(i.marking == .privateCompany || i.knownOwner == .privateCompany) || d.ownershipStatement

/-- § 17: central air conditioning unit parts only from someone presenting a
city HVAC permit or state HVAC license; window units are not covered. -/
def sec17Allows (i : Item) (d : Documents) : Bool :=
  !i.centralAcPart || i.windowAcUnit || d.hvacCredential

/-- §§ 9(a), 13(b), 14–17 together: may the entity buy or receive the item? -/
def mayReceive (s : Seller) (i : Item) (d : Documents) : Bool :=
  sec9aAllows s i.aluminumCans && sec13bSatisfied i d && sec14aAllows i d &&
  sec14bAllows i d && sec14cAllows i d && sec15Allows i d && sec16Allows i d &&
  sec17Allows i d

/-! ### § 18: yards and hours -/

/-- § 18(a): every lot or tract used by a metal recycling entity in the
unincorporated area must meet § 18. -/
def sec18Applies (usedAsYard unincorporated : Bool) : Bool := usedAsYard && unincorporated

/-- § 18(b): fuels drained before a vehicle enters the yard, and stored per the
County Fire Marshal (whose requirements are the parameter `marshalOk`). -/
def sec18bSatisfied (fuelDrained marshalOk : Bool) : Bool := fuelDrained && marshalOk

/-- § 18(c)(1): a street side, "at least six feet in height", in inches. -/
def streetSideMinIn : Nat := 6 * 12
/-- § 18(c)(2): every other side, "at least six feet in height", in inches. -/
def otherSideMinIn : Nat := 6 * 12

/-- § 18(c): minimum height of a side. -/
def minHeight (s : Side) : Nat := if s.nearStreet then streetSideMinIn else otherSideMinIn

/-- The four materials § 18(d)(1) allows. -/
def allowedMaterials : List String := ["wood", "masonry", "corrugated sheet metal", "chain link"]

/-- § 18(c)–(d): a side complies: solid, tall enough, of allowed materials but
only one on any one side, slatted galvanized chain link, within three inches of
the ground, plumb and square. Flood plain compliance (§ 18(d)(4)) is the
parameter `floodOk`. -/
def sideComplies (floodOk : Bool) (s : Side) : Bool :=
  s.solid && minHeight s ≤ s.heightIn &&
  s.materials.all (allowedMaterials.contains ·) && s.materials.length == 1 &&
  (!s.materials.contains "chain link" || s.chainLinkWithSlats) &&
  s.gapToGroundIn ≤ 3 && s.plumbAndSquare && floodOk

/-- § 18(c): the yard "completely surrounded and enclosed". § 18(e): a side may
be a wall or door of an enclosed building meeting the same requirements, so
such sides are just `Side`s here. -/
def enclosureComplies (floodOk : Bool) (sides : List Side) : Bool :=
  !sides.isEmpty && sides.all (sideComplies floodOk)

/-- § 18(f): gates built like the fence and "closed and securely locked at all
times except during normal business hours". -/
def gateOk (builtLikeFence closedAndLocked duringBusinessHours : Bool) : Bool :=
  builtLikeFence && (duringBusinessHours || closedAndLocked)

/-- § 18(g): nothing displayed, stored or worked on outside the fence. -/
def sec18gViolated (itemsOutside : Nat) : Bool := 0 < itemsOutside

/-- § 18(h): material within 10 feet of the fence no higher than six feet
(both in inches); access for fire, health and police officials. -/
def stackOk (distanceFromFenceIn heightIn : Nat) : Bool :=
  10 * 12 ≤ distanceFromFenceIn || heightIn ≤ 6 * 12

/-- § 18(i): vegetation no more than nine inches high. -/
def vegetationOk (heightIn : Nat) : Bool := heightIn ≤ 9

/-- § 18(j): full compliance with County and State health and safety rules,
including the Fire Marshal's (the parameter `othersOk`). -/
def sec18jSatisfied (othersOk : Bool) : Bool := othersOk

/-- § 18(k): an all-weather hard surface and drainage, except in inventory
storage and processing areas. -/
def surfaceOk (storageOrProcessingArea hardSurface drained : Bool) : Bool :=
  storageOrProcessingArea || (hardSurface && drained)

/-- § 18(l): vector and rodent control "at least once within a 90-day period". -/
def vectorControlOk (daysSinceLast : Nat) : Bool := daysSinceLast ≤ 90

/-- § 18(n): purchases from the general public Monday–Friday 6:00 a.m. to
7:00 p.m., Saturday 9:00 a.m. to 5:00 p.m., never Sunday. Choice: both ends
inclusive ("between the hours of"). -/
def mayPurchaseAt (d : Weekday) (minute : Nat) : Bool :=
  match d with
  | .sat => 9 * 60 ≤ minute && minute ≤ 17 * 60
  | .sun => false
  | _ => 6 * 60 ≤ minute && minute ≤ 19 * 60

/-- § 18(n) only reaches purchases "from the general public". -/
def hoursRuleOk (s : SellerKind) (d : Weekday) (minute : Nat) : Bool :=
  s != .general || mayPurchaseAt d minute

/-! ### Grounds for revocation (§§ 6(b), 6(e), 7, 12(c), 18(m), 19(a)) -/

/-- Provisions a breach of which the text names as a ground. -/
inductive Provision where
  | s3 | s4 | s5 | s6a | s6b | s6c | s6d | s6e | s7 | s8 | s9 | s10 | s11
  | s12 | s13 | s14 | s15 | s16 | s17 | s18
  deriving DecidableEq, Repr

/-- The sections that say on their own that a breach is a ground for
revocation or refusal to issue or renew. -/
def specificGround : Provision → Bool
  | .s6b | .s6e | .s7 | .s12 | .s18 => true
  | _ => false

/-- § 19(a): "Failure to comply with any provision of these regulations shall
be grounds for the rejection ..., renewal or revocation". -/
def generalGround (_ : Provision) : Bool := true

def isGround (p : Provision) : Bool := specificGround p || generalGround p

/-! ### § 19: rejection, notice, appeal, hearing -/

/-- § 19(a): the County may reject or terminate if the Sheriff determines the
place of business violates the regulations. -/
def mayReject (sheriffFindsViolation : Bool) : Bool := sheriffFindsViolation

/-- § 19(b): written notice by certified mail to the application address,
stating the reasons specifically. -/
def noticeOk (certifiedMail toApplicationAddress reasonsStated : Bool) : Bool :=
  certifiedMail && toApplicationAddress && reasonsStated

/-- § 19(c): 30 days from mailing to appeal to the Permit Office. -/
def appealDays : Nat := 30
def appealTimely (daysSinceMailing : Nat) : Bool := daysSinceMailing ≤ appealDays

/-- The decision § 19 reviews. -/
inductive Decision where
  | rejectOriginal | refuseRenewal | revoke
  deriving DecidableEq, Repr

/-- § 19(c): after a refusal to renew or a revocation, the license stays in
effect for the 30 days and, if appealed in time, until the appeal is decided.
A rejected original application has no license to keep. -/
def stillInEffect (dec : Decision) (daysSinceMailing : Nat) (appealedInTime appealDecided : Bool) : Bool :=
  dec != .rejectOriginal &&
  (daysSinceMailing ≤ appealDays || (appealedInTime && !appealDecided))

/-- § 19(d): a hearing officer appointed by Commissioners Court; County rules
of an informal kind, with these rights. -/
structure Hearing where
  officerAppointedByCC : Bool
  attorneyAllowed : Bool
  witnessesAllowed : Bool
  crossExamination : Bool
  onlyHearingEvidence : Bool
  writtenDecision : Bool
  deriving DecidableEq, Repr

def Hearing.ok (h : Hearing) : Bool :=
  h.officerAppointedByCC && h.attorneyAllowed && h.witnessesAllowed &&
  h.crossExamination && h.onlyHearingEvidence && h.writtenDecision

/-- § 19(d): the hearing officer "may affirm or reverse". -/
inductive Outcome where
  | affirm | reverse
  deriving DecidableEq, Repr

/-- The subsections of § 19 and whether each states how a notice is given. -/
def sec19Subsections : List (String × Bool) :=
  [("a", false), ("b", true), ("c", false), ("d", false)]

/-- The numbered items of § 19(d) (attorney, witnesses, cross-examination,
evidence). None is about notice. -/
def sec19dItems : List (Nat × Bool) := [(1, false), (2, false), (3, false), (4, false)]

/-! ### § 20: enforcement -/

/-- § 20: the County Attorney may enforce, including by injunction; other
remedies and State enforcement are not limited. -/
inductive Remedy where
  | injunction | otherCountyAttorneyAction | otherLaw | stateEnforcement
  | revocationOrRefusal | misdemeanor
  deriving DecidableEq, Repr

def remedyAvailable (_ : Remedy) : Bool := true

/-! ## 3. Statements and proofs -/

/-- § 2 vs § 8(c): every seller § 8(c) contemplates (one shown to sell in the
ordinary course) is outside the whole article under § 2(1), so § 8(c)'s
record-keeping can never bind. -/
theorem sec2_swallows_8c (steel transport : Bool) :
    sec2Exempt .ordinaryCourse steel transport = true := by
  simp [sec2Exempt]

/-- § 9(a) vs § 6(a)(4): a minor with a consenting parent may sell non-can
items under § 9(a), but the record cannot verify the transferor is 18. -/
theorem minor_with_parent_cannot_be_recorded (s : Seller) (h : s.age < 18)
    (hp : s.parentConsentInWriting = true) :
    sec9aAllows s false = true ∧ canVerify18 s = false := by
  simp [sec9aAllows, canVerify18, isMinor, hp]
  omega

/-- § 14(a) vs § 14(b): a County street sign offered with the seller's receipt
from the County passes § 14(b) but not § 14(a). -/
theorem county_property_14b_allows_14a_forbids :
    let i : Item := { marking := .harrisCounty }
    let d : Documents := { receipt := true }
    sec14bAllows i d = true ∧ sec14aAllows i d = false := by
  decide

/-- So § 14(a) binds: such an item is not receivable overall. -/
example : mayReceive { age := 40 } { marking := .harrisCounty } { receipt := true } = false := by
  decide

/-- § 18(c): the street-side rule gives the same height as the other sides. -/
theorem street_side_rule_is_idle (s : Side) : minHeight s = 72 := by
  unfold minHeight streetSideMinIn otherSideMinIn; split <;> rfl

/-- § 17 vs § 13(b): a window unit escapes § 17 but, being an "air
conditioning unit", not § 13(b). -/
theorem window_unit_still_section13 :
    let i : Item := { windowAcUnit := true, centralAcPart := true, buildingMaterial := true }
    sec17Allows i {} = true ∧ sec13bSatisfied i {} = false := by
  decide

/-- "air conditioning units" are on the § 1 list. -/
example : buildingMaterialsListed.contains "air conditioning units" = true := by decide

/-- § 13(a) names § 10 (name or address changes) and leaves out § 11. -/
theorem sec13a_list : 10 ∈ sec13aSections ∧ 11 ∉ sec13aSections := by decide

/-- § 19(d)'s "subsection D(1)" is not a notice provision; the only notice
rule in § 19 is (b). -/
theorem no_subsection_d1_notice :
    sec19dItems.lookup 1 = some false ∧
    (sec19Subsections.filter (·.2)).map (·.1) = ["b"] := by decide

/-- § 12(b) beats § 8(c): an exempt item, past 72 hours, under a fresh peace
officer hold, may not be disposed of. -/
theorem officer_hold_beats_8c (holiday : Nat → Bool) (received now day : Nat)
    (h : received ≤ now) (hd : day < 60) :
    mayDispose holiday false (some .mreLicense) true received now = true ∧
    mayDisposeOverall holiday false (some .mreLicense) true received now (some ({}, day)) = false := by
  have h1 : mayDispose holiday false (some .mreLicense) true received now = true := by
    simp [mayDispose, sec8cExempt, h]
  refine ⟨h1, ?_⟩
  simp only [mayDisposeOverall, h1, mayRemove12b, officerHoldDays, Bool.true_and]
  simp
  exact decide_eq_false (by omega)

/-- The hold ends at 60 days, or at the extension, capped at 24 months. -/
theorem extension_capped (e day : Nat) (h : 720 ≤ day) :
    mayRemove12b { extendedTo := some e } day = true := by
  simp only [mayRemove12b, maxExtensionDays]
  simp
  exact decide_eq_true (by omega)

/-- Video has the shortest retention; every other record is kept three years. -/
theorem video_shortest_retention : ∀ r ∈ retentions, videoRetention ≤ r := by decide

theorem others_three_years :
    thumbprintRetention = receiptRetention ∧ receiptRetention = credentialRetention ∧
    credentialRetention = consentRetention ∧ consentRetention = saleDocRetention := by decide

/-- The specific "grounds for revocation" clauses add nothing to § 19(a). -/
theorem specific_grounds_redundant (p : Provision) : isGround p = generalGround p := by
  cases p <;> rfl

set_option maxRecDepth 20000

/-- § 8(a): received Friday 00:00 (hour 96) with no holidays, an item may not
be disposed of on Tuesday at noon, and may be by Wednesday 00:00 (hour 216):
Friday, Monday and Tuesday make the 72 hours. -/
example : mayDispose (fun _ => false) false none false 96 (96 + 108) = false := by decide
example : mayDispose (fun _ => false) false none false 96 216 = true := by decide

/-- A holiday on the Monday (day 7) pushes the end to Thursday 00:00 (hour 240). -/
example : mayDispose (fun d => d == 7) false none false 96 216 = false := by decide
example : mayDispose (fun d => d == 7) false none false 96 240 = true := by decide

/-- Aluminum cans: 24 clock hours, weekend or not. Received Saturday 00:00
(hour 120), free Sunday 00:00. -/
example : mayDispose (fun _ => false) true none false 120 144 = true := by decide

/-- Counted hours never exceed elapsed hours, so the hold is at least 72 hours. -/
theorem countedHours_le (holiday : Nat → Bool) (start n : Nat) :
    countedHours holiday start n ≤ n := by
  induction n with
  | zero => simp [countedHours]
  | succ n ih => simp only [countedHours]; split <;> omega

theorem hold_at_least_72 (holiday : Nat → Bool) (received now : Nat)
    (h : mayDispose holiday false none false received now = true) : received + 72 ≤ now := by
  simp [mayDispose, sec8cExempt] at h
  have := countedHours_le holiday received (now - received)
  simp [holdHours] at h
  omega

/-- § 18(n): Sunday purchases from the public are never allowed; a dealer
buying in the ordinary course is outside the rule. -/
theorem no_sunday (m : Nat) : hoursRuleOk .general .sun m = false := rfl
example : hoursRuleOk .ordinaryCourse .sun 600 = true := rfl
example : mayPurchaseAt .fri (19 * 60) = true := by decide
example : mayPurchaseAt .sat (18 * 60) = false := by decide

/-- § 18(n): Saturday's window lies inside the weekday window. -/
theorem saturday_within_weekday (m : Nat) (h : mayPurchaseAt .sat m = true) :
    mayPurchaseAt .mon m = true := by
  simp [mayPurchaseAt] at *
  omega

/-- § 5 and § 10: three years with one move costs $1,000. -/
example : feesOver 3 1 = 1_000_00 := rfl

/-- § 4(b): a complete, true, compliant application must be granted; an
applicant under 18 cannot complete one. -/
theorem under18_incomplete (a : Application) (h : a.applicantAge < 18) :
    a.complete = false := by
  simp [Application.complete]
  intros
  omega

/-- § 19(c): a revoked license is in effect on day 30 even with no appeal, and
not after; a rejected original application never is. -/
example : stillInEffect .revoke 30 false false = true := rfl
example : stillInEffect .revoke 31 false false = false := rfl
example : stillInEffect .revoke 200 true false = true := rfl
theorem original_never_in_effect (d : Nat) (a b : Bool) :
    stillInEffect .rejectOriginal d a b = false := rfl

/-- § 18(c)–(d): a six-foot slatted chain link side, two inches off the ground. -/
example : sideComplies true
    { nearStreet := true, heightIn := 72, solid := true, materials := ["chain link"],
      gapToGroundIn := 2 } = true := by decide

/-- § 18(d)(1): mixing two materials on one side fails. -/
example : sideComplies true
    { nearStreet := false, heightIn := 96, solid := true, materials := ["wood", "masonry"],
      gapToGroundIn := 0 } = false := by decide

/-- § 18(h): an eight-foot pile five feet from the fence is too high. -/
example : stackOk 60 96 = false := by decide

/-- § 9(a): a 16-year-old alone may sell only aluminum cans. -/
example : sec9aAllows { age := 16 } true = true := rfl
example : sec9aAllows { age := 16 } false = false := rfl

/-- § 6(d): the misdemeanor's amount is a parameter; for every fine, keeping
and showing records costs nothing. -/
theorem compliant_no_penalty (fine : Nat) : sec6dPenalty fine true true = 0 := rfl

/-! ## Citations -/

/-- County provisions encoded here. -/
def countyCites : List (Nat × String) :=
  [(28, "Sec_1_Definitions_Metal_Recycling"),
   (28, "Sec_2_Regulations_Inapplicable_To_Certain_Activities"),
   (28, "Sec_3_License_Required"),
   (28, "Sec_4a_Information_On_Application"),
   (28, "Sec_4b_Review_By_County"),
   (28, "Sec_4c_Provision_For_Hearing"),
   (28, "Sec_4d_Change_In_Information"),
   (28, "Sec_5_Licenses_Fees"),
   (28, "Sec_6a_Information_Required_For_Each_Item"),
   (28, "Sec_6b_Forwarding_Records_To_Website"),
   (28, "Sec_6c_Numbered_Receipts"),
   (28, "Sec_6d_Inspection_And_Copying"),
   (28, "Sec_6e_Video_Recordings"),
   (28, "Sec_7_Stock_To_Be_Open_For_Examination"),
   (28, "Sec_8a_Hold_Period"),
   (28, "Sec_8b_Peace_Officer_Hold"),
   (28, "Sec_8c_Exceptions"),
   (28, "Sec_9a_Items_From_A_Minor"),
   (28, "Sec_9b_Records"),
   (28, "Sec_10_Change_In_Business_Name_Or_Address"),
   (28, "Sec_11_Investigations"),
   (28, "Sec_12a_Report_To_Sheriff"),
   (28, "Sec_12b_Holds_By_Peace_Officer"),
   (28, "Sec_12c_Failure_To_Comply"),
   (28, "Sec_13a_Compliance_With_Other_Sections"),
   (28, "Sec_13b_Additional_Requirements"),
   (28, "Sec_14a_Harris_County_Property"),
   (28, "Sec_14b_Other_Governmental_Property"),
   (28, "Sec_14c_Public_Utility_Company"),
   (28, "Sec_15_Original_Packaging"),
   (28, "Sec_16_Property_Inscribed_With_Company_Name"),
   (28, "Sec_17_Air_Conditioning_Unit_Parts"),
   (28, "Sec_18a_Compliance"),
   (28, "Sec_18b_Flammable_Liquids_In_Vehicles"),
   (28, "Sec_18c_Fencing,_Wall_Requirements"),
   (28, "Sec_18d_Construction,_Maintenance_Of_Fence_Or_Wall"),
   (28, "Sec_18e_Wall,_Door_As_Part_Of_Fence"),
   (28, "Sec_18f_Gates"),
   (28, "Sec_18g_Use_Of_Premises_Outside_Enclosure"),
   (28, "Sec_18h_Arrangement_Of_Materials"),
   (28, "Sec_18i_Control_Of_Vegetation"),
   (28, "Sec_18j_Compliance_With_Regulations"),
   (28, "Sec_18k_Improved_Surface"),
   (28, "Sec_18l_Vector_And_Rodent_Control"),
   (28, "Sec_18m_Violations_And_Penalties"),
   (28, "Sec_18n_Hours_For_Purchasing_Regulated_Material"),
   (28, "Sec_19a_Grounds_For_Rejection"),
   (28, "Sec_19b_Notice"),
   (28, "Sec_19c_Appeal"),
   (28, "Sec_19d_Hearings"),
   (28, "Sec_20_Enforcement_Proceedings")]

#guard countyCitesExist countyCites

/-- State law the regulations rest on or cite: Occupations Code ch. 1956
definitions (§ 1) and hold procedure (§ 8(b)); Penal Code §§ 37.09, 37.10
(§ 11); Transportation Code ch. 396 (the "State Law Reference"). -/
def cites : List (Code × String) :=
  [(.OC, "1956.001"), (.OC, "1956.037"), (.PE, "37.09"), (.PE, "37.10"), (.TN, "396.001")]

#guard TxLaw.Rules.citesExist cites

end TxLaw.Harris.Rules.BusinessMetalRecycling
