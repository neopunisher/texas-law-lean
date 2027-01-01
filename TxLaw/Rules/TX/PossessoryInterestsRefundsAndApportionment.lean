import TxLaw.Rules.TX.PropertyExemptionsAndFees
import TxLaw.Rules.TX.FranchiseLiabilityAndRefunds

/-!
# Tax Code §§ 25.07, 34.08, 112.151 and 171.106: taxable leaseholds in exempt property, challenges to tax sales, refund suits, and apportionment of franchise tax margin

Written from the official text as downloaded (current through the 89th
Legislature): the facts asked about, the text clause by clause, what follows.

**Modelled.**

* § 25.07(a)–(e): when a leasehold or other possessory interest (§ 1.04(16)) in
  exempt property is listed in the name of its owner, every bar of (b), the
  Department of Transportation exclusions of (c), and the port provisions of (d)
  and (e); with the appraisal rule of § 23.13. §§ 11.11(b)–(c) come from
  `PropertyExemptionsAndFees`.
* § 34.08(a)–(d), with § 33.54(a)–(c), whose times (b) borrows, and the
  restrictive covenants and easements of § 34.01(n).
* § 112.151(a)–(f), with the bypass of § 111.106(a), (b), (d), (e) that (a)(2)(B)
  and (c) turn on, the waiver of the hearing in § 111.106(f) that closes
  (a)(2)(A), the issues of § 112.152 and the venue of § 112.001. The refund
  claim of § 111.104 and the written motion of § 111.105(d) come from
  `FranchiseLiabilityAndRefunds`.
* § 171.106(a)–(h), with the Texas receipts of § 171.103(a)–(b), the entire
  receipts of § 171.105, the exclusions of § 171.1055 and the definition of
  Internet hosting of § 151.108(a).

**Court rulings.** Receipts from a sale of goods are Texas receipts when the
buyer takes possession in Texas, wherever the goods go next
(`CaseLaw.transferOrDestination_ruling`); a service is performed where the
people or equipment doing the work are
(`CaseLaw.whereServicePerformed_ruling`); and a taxable entity may not elect
the three-factor formula of the Multistate Tax Compact
(`CaseLaw.compactElection_ruling`).

**Versions.** § 25.07(d)–(e) apply only to tax years beginning on or after
September 1, 2021 (S.B. 1315, 87th Leg., § 2). In § 112.151, the 60 days of (c)
and the bypass of (a)(2)(B) apply to a refund claim pending or filed on or
after September 1, 2021 (S.B. 903, 87th Leg., § 4); before that the time was 30
days. The "sufficient" records of (f), formerly "sufficient contemporaneous"
records, apply to a proceeding pending or filed on or after May 24, 2025
(S.B. 266, 89th Leg., § 12). In § 171.106, (f-1) applies to reports originally
due on or after January 1, 2010, (g) on or after January 1, 2014, and (h) on or
after January 1, 2018. § 171.106 as a whole is taken to be the margin tax of
reports due from 2008; nothing earlier is modelled.

**Not modelled.** Undefined terms are findings: what is a park or "similar
public facility", what serves a public purpose, what is used as an aid to a port
otherwise than § 25.07(d) says, a "correspondent" (12 C.F.R. § 206.2(c)), a
"security" (§ 171.0001(13-a)), a regulated investment company (I.R.C. § 851(a)),
Financial Accounting Standard No. 115, and what is an affidavit of inability to
pay under Rule 145 (the rule has its own requirements, not read). The listing of
property itself, which § 25.06(a) leaves to the owner; who is taxed on a
commercial part of a Department of Transportation facility, which § 25.07(c)
takes out of (a) without saying. Redemption (§ 34.21, see
`CN.TaxSaleRedemption`) is a finding, and the deposit of § 34.08(a) is taken as
computed. The other bars of Title 1 that § 34.08(c) mentions. Refund claims and
hearings themselves (§§ 111.104–111.105), the trial de novo, judgment, interest
and res judicata of a refund suit (§§ 112.154–112.156), protest and injunction
suits (subchapters B and C), and the managed audit suit of § 112.1511. What is total revenue (§ 171.1011)
and what receipts a combined report excludes (§ 171.1014(c)(3)): both are
findings. The comptroller's rules, among them the fair value of a service done
partly in Texas: here such a service is entered as two receipts. The relocation
deduction (§ 171.109) and the rest of § 171.101. § 171.106(h)(4) defines
"programming", which the rule uses only inside "film programming".

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.TX.PossessoryInterestsRefundsAndApportionment

open TxLaw.Rules.TX.PropertyExemptionsAndFees (Land FarmUse TaxPurpose b_taxable c_taxable)
open TxLaw.Rules.TX.RollCorrectionAndJudicialReview (lastDay lastDayBefore)
open TxLaw.Rules.TX.FranchiseLiabilityAndRefunds (Claimant s104_b Period Claim s104_c extend s105_d)

/-! ## 1. § 25.07: possessory interests in exempt property -/

/-! ### § 1.04(16): the interest -/

structure Interest where
  /-- "an interest that exists as a result of possession or exclusive use or a
  right to possession or exclusive use of a property" -/
  fromPossessionOrExclusiveUse : Bool := true
  /-- Whether ownership of a fee simple or life estate goes with it. -/
  withFeeOrLifeEstate : Bool := false
  /-- "involves a right to exhaust a portion of a real property" -/
  rightToExhaust : Bool := false
  deriving DecidableEq, Repr

/-- § 1.04(16): a possessory interest "is unaccompanied by ownership of a fee
simple or life estate" and does not include one "that involves a right to
exhaust a portion of a real property". -/
def s1_04_16 (i : Interest) : Bool :=
  i.fromPossessionOrExclusiveUse && !i.withFeeOrLifeEstate && !i.rightToExhaust

#guard s1_04_16 {} && !s1_04_16 { rightToExhaust := true } && !s1_04_16 { withFeeOrLifeEstate := true }

/-! ### (a): "if the duration of the interest may be at least one year" -/

structure LeaseTerm where
  /-- The first day of the interest. -/
  begins : Day
  /-- The last day it can last, counting every extension or renewal it allows;
  `none` if it may go on without a fixed end. -/
  lastPossible : Option Day
  deriving DecidableEq, Repr

/-- (a): the duration "may be at least one year". Both end days count, so a term
from January 1 through December 31 is a year. **A choice:** "may be" looks to
the longest the interest can last, renewals included
(`CaseLaw.renewalsCount`). -/
def a_mayBeAYear (t : LeaseTerm) : Bool :=
  match t.lastPossible with
  | none => true
  | some e => plusYears t.begins 1 ≤ e.plus 1

#guard a_mayBeAYear ⟨date 2026 1 1, some (date 2026 12 31)⟩
#guard !a_mayBeAYear ⟨date 2026 1 1, some (date 2026 12 30)⟩
#guard a_mayBeAYear ⟨date 2026 1 1, none⟩

/-! ### (e): "navigation-related commerce" -/

inductive NavActivity where
  /-- (e)(1): requires "a maritime-related license or permit issued by a
  navigation district", stevedoring and line handling among them. -/
  | maritimeLicense
  /-- (e)(2): "a franchise issued by a navigation district" -/
  | navigationFranchise
  /-- (e)(3): "possessing a leasehold interest in property owned by a navigation
  district that connects infrastructure to a public dock" -/
  | leaseConnectingPublicDock
  /-- (e)(4): "hauling cargo into or across a public dock" -/
  | haulingCargoAtDock
  /-- (e)(5) -/
  | commercialFishing
  /-- (e)(6): "constructing, fabricating, cleaning, repairing, dismantling, or
  recycling vessels" -/
  | vesselWork
  /-- (e)(7) -/
  | pilotage
  /-- (e)(8): "an activity described by Section 60.101, 61.162, or 63.153, Water Code" -/
  | waterCodeActivity
  /-- Any other. (e) says the term "includes" its list, so another activity may
  be found to be navigation-related commerce. -/
  | other (found : Bool)
  deriving DecidableEq, Repr

/-- (e): the listed activities are included "if engaged in by a person". -/
def e_navigationCommerce : NavActivity → Bool
  | .other found => found
  | _ => true

#guard e_navigationCommerce .pilotage && !e_navigationCommerce (.other false)

/-! ### (d): an aid to a port or waterway -/

/-- (d)(1): "is leased to a person". -/
structure PortTenant where
  /-- (d)(1)(A): the business the person is engaged in. -/
  business : NavActivity := .other false
  /-- (d)(1)(B): leased "for a purpose described by Section 60.101, 61.162, or
  63.153, Water Code, or for the placement on the property of an improvement
  described by those sections". -/
  waterCodePurpose : Bool := false
  deriving DecidableEq, Repr

structure PortUse where
  leasedTo : Option PortTenant := none
  /-- (d)(2)(A): "adjacent to a federal navigation project" -/
  adjacentToFederalProject : Bool := false
  /-- (d)(2)(B): "in a foreign trade zone established and operated under federal law" -/
  inForeignTradeZone : Bool := false
  /-- (d)(3): "includes part of a rail facility that serves the tenants and users
  of the port or waterway" -/
  railServingPort : Bool := false
  /-- A finding that the property is so used in some other way. -/
  otherwiseUsedAsAid : Bool := false
  deriving DecidableEq, Repr

/-- (d)(1). -/
def d_1 (u : PortUse) : Bool :=
  u.leasedTo.any fun t => e_navigationCommerce t.business || t.waterCodePurpose

/-- (d): "property is used as an aid ... if the property" meets (1), (2) "or" (3). -/
def d_deemedAid (u : PortUse) : Bool :=
  d_1 u || (u.adjacentToFederalProject || u.inForeignTradeZone) || u.railServingPort

/-- (b)(6)(B): "used as an aid or facility incidental to or useful in the
operation or development of a port or waterway or in aid of navigation-related
commerce". (d) and (e) apply to tax years beginning on or after September 1,
2021, so from tax year 2022. **A choice:** (d) says "if", not "only if", so a
use it does not list may still be found to be such an aid
(`CaseLaw.portUsesListed`). -/
def b6B_aid (taxYear : Nat) (u : PortUse) : Bool :=
  u.otherwiseUsedAsAid || (2022 ≤ taxYear && d_deemedAid u)

#guard b6B_aid 2022 { inForeignTradeZone := true } && !b6B_aid 2021 { inForeignTradeZone := true }
#guard b6B_aid 2022 { leasedTo := some { business := .commercialFishing } }
#guard !b6B_aid 2022 { leasedTo := some {} }

/-! ### (b)(3): public transportation facilities -/

inductive LocalOwner where
  | municipality | county | other
  deriving DecidableEq, Repr

/-- (b)(3)(A): the building. -/
inductive AirportBuilding where
  /-- "an airport passenger terminal building" -/
  | passengerTerminal
  /-- "used primarily for maintenance of aircraft or other aircraft services" -/
  | primarilyAircraftServices
  /-- "... for aircraft equipment storage" -/
  | primarilyAircraftEquipmentStorage
  /-- "... or for air cargo" -/
  | primarilyAirCargo
  | other
  deriving DecidableEq, Repr

/-- (b)(3)(C): the three conditions on a zone of a joint airport board. -/
structure JointBoardZone where
  /-- (i): "granted to a joint airport board under Subchapter C, Chapter 681,
  Business & Commerce Code" -/
  grantedToJointBoard : Bool
  /-- (ii): acres of the zone "located in the airport operated by the joint
  airport board" -/
  acresInAirport : Nat
  /-- (iii): "established and operating pursuant to federal law" -/
  underFederalLaw : Bool
  deriving DecidableEq, Repr

/-- (b)(3)(C)(i)–(iii), joined by "and"; (ii): "does not exceed 2,500 acres". -/
def b3C (z : JointBoardZone) : Bool :=
  z.grantedToJointBoard && z.acresInAirport ≤ 2500 && z.underFederalLaw

#guard b3C ⟨true, 2500, true⟩ && !b3C ⟨true, 2501, true⟩

/-- (b)(3)(D): the other foreign trade zone. -/
structure AirportLinkedZone where
  /-- (i): the day the zone was "established pursuant to federal law" -/
  established : Day
  /-- (i): "operates pursuant to federal law" -/
  operatesUnderFederalLaw : Bool
  /-- (ii): "contiguous to or has access via a taxiway to an airport" -/
  contiguousOrTaxiway : Bool
  /-- (ii): the airport is "located in two counties" -/
  airportInTwoCounties : Bool
  /-- (ii): population of the larger of them in the federal decennial census
  "most recently preceding the establishment of the foreign trade zone" -/
  largerCountyPopulation : Nat
  /-- (iii): owned, directly or through a development corporation, "by the same
  municipality that owns the airport" -/
  ownedByAirportsMunicipality : Bool
  deriving DecidableEq, Repr

/-- (b)(3)(D)(i)–(iii): "after June 1, 1991" and "500,000 or more". -/
def b3D (z : AirportLinkedZone) : Bool :=
  (date 1991 6 1 < z.established && z.operatesUnderFederalLaw)
    && (z.contiguousOrTaxiway && z.airportInTwoCounties && 500_000 ≤ z.largerCountyPopulation)
    && z.ownedByAirportsMunicipality

#guard b3D ⟨date 1991 6 2, true, true, true, 500_000, true⟩
#guard !b3D ⟨date 1991 6 1, true, true, true, 500_000, true⟩
#guard !b3D ⟨date 1991 6 2, true, true, true, 499_999, true⟩

structure TransportFacility where
  /-- "owned by a municipality or county" -/
  owner : LocalOwner
  building : AirportBuilding := .other
  /-- (B): "an airport fueling system facility" -/
  fuelingSystem : Bool := false
  jointBoardZone : Option JointBoardZone := none
  airportLinkedZone : Option AirportLinkedZone := none
  deriving DecidableEq, Repr

/-- (b)(3): "part of a public transportation facility owned by a municipality or
county and" (A), (B), (C) "or" (D). -/
def b3 (f : TransportFacility) : Bool :=
  (f.owner == .municipality || f.owner == .county)
    && (f.building != .other || f.fuelingSystem || f.jointBoardZone.any b3C
        || f.airportLinkedZone.any b3D)

/-! ### (b)(4): municipal venues -/

inductive Venue where
  /-- (4)(A): "a park, market, fairground, or similar public facility" -/
  | park | market | fairground | similarPublicFacility
  /-- (4)(B) -/
  | conventionCenter | visitorCenter
  /-- "sports facility with permanent seating" -/
  | sportsFacility (permanentSeating : Bool)
  | concertHall | arena | stadium
  | other
  deriving DecidableEq, Repr

structure VenuePart where
  venue : Venue
  ownedByMunicipality : Bool
  /-- (B): the interest "serves a governmental, municipal, or public purpose or
  function when the facility is open to the public". -/
  servesPublicPurposeWhenOpen : Bool := false
  /-- "regardless of whether a fee is charged for admission" -/
  admissionFee : Bool := false
  deriving DecidableEq, Repr

/-- (b)(4)(A) and (B). **A choice:** "as such leasehold or possessory interest
serves a governmental, municipal, or public purpose" is a condition of (B), not
a recital (`CaseLaw.venuePurposeCondition`). -/
def b4 (v : VenuePart) : Bool :=
  v.ownedByMunicipality &&
    match v.venue with
    | .park | .market | .fairground | .similarPublicFacility => true
    | .conventionCenter | .visitorCenter | .concertHall | .arena | .stadium =>
      v.servesPublicPurposeWhenOpen
    | .sportsFacility seating => seating && v.servesPublicPurposeWhenOpen
    | .other => false

#guard b4 ⟨.park, true, false, false⟩ && !b4 ⟨.arena, true, false, false⟩
#guard b4 ⟨.arena, true, true, true⟩ && !b4 ⟨.sportsFacility false, true, true, false⟩

/-! ### (b) and (c) -/

/-- (b)(6)(A): "owned by a municipality, a public port, or a navigation district". -/
inductive PortOwner where
  | municipality | publicPort
  /-- "created or operating under Section 59, Article XVI, Texas Constitution, or
  under a statute enacted under" it. -/
  | section59NavigationDistrict
  | other
  deriving DecidableEq, Repr

/-- (c): what the Department of Transportation has to do with the property. -/
structure TxDot where
  /-- "a rail facility or system or is a highway in the state highway system" -/
  railOrStateHighway : Bool
  /-- (c)(1): "licensed or leased to a private entity by that department under
  Chapter 91 or 223, Transportation Code" -/
  portionLetToPrivateUnder91or223 : Bool := false
  /-- (c)(2): the interest is "granted by the Texas Department of Transportation" -/
  interestGrantedByDepartment : Bool := false
  deriving DecidableEq, Repr

structure Premises where
  /-- The property is real property (a). -/
  realProperty : Bool := true
  /-- "exempt from taxation to the owner of the estate or interest encumbered by
  the possessory interest" -/
  exemptToOwner : Bool := true
  land : Land := .ordinary
  transport : Option TransportFacility := none
  venue : Option VenuePart := none
  /-- (b)(5): the interest "involves only the right to use the property for
  grazing or other agricultural purposes". -/
  onlyAgriculturalUse : Bool := false
  /-- (b)(6)(A): the owner. -/
  portOwner : PortOwner := .other
  /-- (b)(6)(B) and (d). -/
  portUse : PortUse := {}
  /-- (b)(7): "part of a rail facility owned by a rural rail transportation
  district operating under Chapter 172, Transportation Code" -/
  ruralRailDistrictFacility : Bool := false
  /-- (c): the property is a facility the department owns. -/
  txdot : Option TxDot := none
  deriving DecidableEq, Repr

/-- (b)(1): "permanent university fund land". -/
def b1 (l : Land) : Bool := l == .permanentUniversityFund

/-- (b)(2): "county public school fund agricultural land". **A choice:** this is
the "Agricultural or grazing land" of § 11.11(c), which (b) names, so grazing
land is within it (`CaseLaw.grazingSchoolLand`). -/
def b2 (l : Land) : Bool := c_taxable l

/-- (b)(6): owned as (A) says "and" used as (B) says. -/
def b6 (taxYear : Nat) (p : Premises) : Bool :=
  (p.portOwner == .municipality || p.portOwner == .publicPort
      || p.portOwner == .section59NavigationDistrict) && b6B_aid taxYear p.portUse

/-- (b): "may not be listed if" any of (1)–(7). **A choice:** "Except as
provided by Sections 11.11(b) and (c)" keeps the land itself taxable to its
owner under those subsections (`b_taxable`, `c_taxable`); it does not let the
leasehold be listed (`CaseLaw.schoolAndUniversityLeaseholds`). -/
def b_barred (taxYear : Nat) (p : Premises) : Bool :=
  b1 p.land || b2 p.land || p.transport.any b3 || p.venue.any b4 || p.onlyAgriculturalUse
    || b6 taxYear p || p.ruralRailDistrictFacility

/-- (c): "Subsection (a) does not apply to" (1) or (2). -/
def c_outsideA (p : Premises) : Bool :=
  p.txdot.any fun t =>
    t.railOrStateHighway && (t.portionLetToPrivateUnder91or223 || t.interestGrantedByDepartment)

/-- (a): the interest "shall be listed in the name of the owner of the
possessory interest". -/
def a_listedToHolder (taxYear : Nat) (p : Premises) (i : Interest) (t : LeaseTerm) : Bool :=
  p.realProperty && p.exemptToOwner && s1_04_16 i && a_mayBeAYear t
    && !b_barred taxYear p && !c_outsideA p

/-- § 23.13: a taxable leasehold "is appraised at the market value", but "not ...
less than the total rental paid for the interest for the current tax year". -/
def s23_13 (marketValue rentalPaidThisYear : Cents) : Cents := max marketValue rentalPaidThisYear

def twoYears : LeaseTerm := ⟨date 2026 1 1, some (date 2027 12 31)⟩

#guard a_listedToHolder 2026 {} {} twoYears
#guard !a_listedToHolder 2026 {} {} ⟨date 2026 1 1, some (date 2026 6 30)⟩
#guard !a_listedToHolder 2026 { exemptToOwner := false } {} twoYears
#guard !a_listedToHolder 2026 { land := .permanentUniversityFund } {} twoYears
#guard !a_listedToHolder 2026
  { transport := some { owner := .municipality, building := .passengerTerminal } } {} twoYears
#guard !a_listedToHolder 2026 { onlyAgriculturalUse := true } {} twoYears
#guard !a_listedToHolder 2026
  { portOwner := .publicPort, portUse := { adjacentToFederalProject := true } } {} twoYears
#guard a_listedToHolder 2021
  { portOwner := .publicPort, portUse := { adjacentToFederalProject := true } } {} twoYears
#guard !a_listedToHolder 2026 { txdot := some ⟨true, false, true⟩ } {} twoYears
#guard s23_13 50_000_00 60_000_00 == 60_000_00 && s23_13 70_000_00 60_000_00 == 70_000_00
#guard b1 .permanentUniversityFund && !b1 .ordinary
#guard b2 (.countyPublicSchool .grazing) && !b2 (.countyPublicSchool .other)
#guard b6 2026 { portOwner := .municipality, portUse := { railServingPort := true } }
#guard !b6 2026 { portOwner := .other, portUse := { railServingPort := true } }
#guard b_barred 2026 { ruralRailDistrictFacility := true } && !b_barred 2026 {}
#guard c_outsideA { txdot := some ⟨true, true, false⟩ } && !c_outsideA { txdot := some ⟨true, false, false⟩ }
#guard d_1 { leasedTo := some { waterCodePurpose := true } } && d_deemedAid { railServingPort := true }

/-! ## 2. § 34.08: challenging a tax sale -/

/-- (a): "deposits into the registry of the court an amount equal to the amount
of the delinquent taxes, penalties, and interest specified in the judgment of
foreclosure ... plus all costs of the tax sale", or "files an affidavit of
inability to pay under Rule 145". `taxesPenaltiesInterest` is the judgment's
figure. **A choice:** a larger deposit also satisfies "an amount equal to"
(`CaseLaw.largerDeposit`). -/
def s08_a (deposit taxesPenaltiesInterest saleCosts : Cents) (rule145Affidavit : Bool) : Bool :=
  taxesPenaltiesInterest + saleCosts ≤ deposit || rule145Affidavit

#guard s08_a 1_200_00 1_000_00 200_00 false && !s08_a 1_199_99 1_000_00 200_00 false
#guard s08_a 0 1_000_00 200_00 true

/-! ### § 33.54: the times (b) borrows -/

/-- § 33.54(a)(2): what the property was "on the date that the suit to collect
the delinquent tax was filed". -/
inductive AtSuit where
  /-- (A): "the residence homestead of the owner" -/
  | residenceHomestead
  /-- (B): "land appraised or eligible to be appraised under Subchapter C or D,
  Chapter 23" -/
  | openSpaceOrTimberLand
  | other
  deriving DecidableEq, Repr

/-- § 33.54(a)(1)–(2): the anniversary of the filing of the purchaser's deed. -/
def s54_a_years : AtSuit → Nat
  | .residenceHomestead | .openSpaceOrTimberLand => 2
  | .other => 1

/-- § 33.54(a): the action must be commenced "before" the anniversary; the last
day is the day before it, carried past a weekend or holiday by § 1.06.
**A choice:** § 1.06 reaches the commencing of a suit
(`CaseLaw.taxSaleTimesRoll`). -/
def s54_a_lastDay (closed : Holidays) (deedFiled : Day) (p : AtSuit) : Day :=
  lastDayBefore closed (plusYears deedFiled (s54_a_years p))

/-- § 33.54(b): one who "pays taxes on the property" through the period and
"until the commencement" of the challenge. -/
structure TaxPayer where
  isPurchaserOrSuccessor : Bool := false
  paidThroughSuit : Bool := false
  servedInForeclosureSuit : Bool := true
  deriving DecidableEq, Repr

/-- § 33.54(b): "that limitations period does not apply to that person". -/
def s54_b (x : TaxPayer) : Bool :=
  !x.isPurchaserOrSuccessor && x.paidThroughSuit && !x.servedInForeclosureSuit

/-- § 33.54(a)–(b): whether the action is barred. -/
def s54_barred (closed : Holidays) (deedFiled : Day) (p : AtSuit) (x : TaxPayer)
    (commenced : Day) : Bool :=
  !s54_b x && decide (s54_a_lastDay closed deedFiled p < commenced)

/-- A deed filed on Monday, March 2, 2026: a non-homestead owner's last day is
March 1, 2027, a homestead owner's is March 1, 2028. -/
example : s54_a_lastDay noHolidays (date 2026 3 2) .other = date 2027 3 1 ∧
    s54_a_lastDay noHolidays (date 2026 3 2) .residenceHomestead = date 2028 3 1 := by decide

/-! ### (b): the subsequent purchaser -/

/-- Whom the action is against. -/
inductive Defendant where
  /-- "the purchaser of the property at a tax sale" -/
  | taxSalePurchaser
  /-- One who took from that purchaser: "a subsequent purchaser for value who
  acquired the property in reliance on the tax sale" if both are so. -/
  | successor (forValue reliedOnSale : Bool)
  | other
  deriving DecidableEq, Repr

/-- (b): "a subsequent purchaser for value who acquired the property in reliance
on the tax sale". -/
def b_protected : Defendant → Bool
  | .successor forValue relied => forValue && relied
  | _ => false

/-- (b), first sentence: no challenge "after the time set forth in Section
33.54(a)(1) or (2)" against such a purchaser. It names (a) only, so the
tax-payer exception of § 33.54(b) is not applied
(`CaseLaw.payerAgainstSubsequentPurchaser`). -/
def s08_b_barred (closed : Holidays) (deedFiled : Day) (p : AtSuit) (d : Defendant)
    (commenced : Day) : Bool :=
  b_protected d && decide (s54_a_lastDay closed deedFiled p < commenced)

/-- (b), second sentence: the purchaser "may conclusively presume that the tax
sale was valid and shall have full title". **A choice:** the sentence states no
time, so it is read to apply from the purchase, not only once the time of the
first sentence has run (`CaseLaw.presumptionBeforeTimeRuns`). -/
def s08_b_presumption (d : Defendant) : Bool := b_protected d

/-- A claim or encumbrance said to burden the subsequent purchaser's title. -/
inductive PriorInterest where
  /-- A restrictive covenant, and the day it was recorded. -/
  | restrictiveCovenant (recorded : Day)
  /-- "a recorded lien that arose under that restrictive covenant" that the
  foreclosure judgment did not extinguish (§ 34.01(n)); § 34.08(b) does not
  repeat it. -/
  | covenantLien
  /-- An easement: whether valid and of record on the day of sale, and the day
  recorded. -/
  | easement (validAndOfRecordAtSale : Bool) (recorded : Day)
  /-- A right of redemption, and whether it applies. -/
  | redemption (applicable : Bool)
  /-- Any other "right, title, and interest of any person". -/
  | other
  deriving DecidableEq, Repr

/-- (b): the title is subject "only to recorded restrictive covenants and valid
easements of record set forth in Section 34.01(n)" (recorded "before January 1
of the year" the tax lien arose) "and subject to applicable rights of
redemption". **A choice:** (b) names the "restrictive covenants and valid
easements" that § 34.01(n) sets forth and not the lien § 34.01(n) lists beside
them, so the lien is not preserved (`CaseLaw.covenantLienInTitle`). -/
def s08_b_preserved (lienYear : Nat) : PriorInterest → Bool
  | .restrictiveCovenant recorded => recorded < date lienYear 1 1
  | .easement valid recorded => valid && decide (recorded < date lienYear 1 1)
  | .redemption applicable => applicable
  | .covenantLien | .other => false

/-- (b): whether the protected purchaser takes subject to an interest. Only one
"that arose before the tax sale" is cleared. -/
def s08_b_burdens (saleDay arose : Day) (lienYear : Nat) (x : PriorInterest) : Bool :=
  !decide (arose < saleDay) || s08_b_preserved lienYear x

#guard s08_b_burdens (date 2026 3 3) (date 2020 5 1) 2024 (.easement true (date 2023 12 31))
#guard !s08_b_burdens (date 2026 3 3) (date 2020 5 1) 2024 (.easement true (date 2024 1 1))
#guard !s08_b_burdens (date 2026 3 3) (date 2020 5 1) 2024 .covenantLien
#guard !s08_b_burdens (date 2026 3 3) (date 2020 5 1) 2024 .other
#guard s08_b_burdens (date 2026 3 3) (date 2026 4 1) 2024 .other

/-! ### (c) and (d): the two years -/

/-- (c): the "another" who claims the property. -/
structure Holder where
  /-- (1): "pays applicable taxes on the real property before overdue" -/
  paysTaxesBeforeOverdue : Bool
  /-- (2): "claims the property under a registered deed executed pursuant to
  Section 34.01" -/
  registeredTaxDeed : Bool
  deriving DecidableEq, Repr

/-- (c)(1) "and" (2), and (d): (c) "does not apply to a claim based on a forged deed". -/
def s08_c_applies (h : Holder) (forgedDeedClaim : Bool) : Bool :=
  h.paysTaxesBeforeOverdue && h.registeredTaxDeed && !forgedDeedClaim

/-- (c): "no later than two years after the cause of action accrues", the second
anniversary included and carried by § 1.06. -/
def s08_c_lastDay (closed : Holidays) (accrued : Day) : Day := lastDay closed (plusYears accrued 2)

def s08_c_barred (closed : Holidays) (h : Holder) (forged : Bool) (accrued commenced : Day) : Bool :=
  s08_c_applies h forged && decide (s08_c_lastDay closed accrued < commenced)

structure Challenge where
  deposit : Cents := 0
  judgmentTaxesPenaltiesInterest : Cents
  saleCosts : Cents
  rule145Affidavit : Bool := false
  against : Defendant
  /-- The day the tax sale purchaser's deed was filed of record. -/
  deedFiled : Day
  atSuit : AtSuit := .other
  plaintiff : TaxPayer := {}
  holder : Holder := ⟨false, false⟩
  forgedDeedClaim : Bool := false
  accrued : Day
  commenced : Day
  deriving DecidableEq, Repr

/-- § 33.54 reaches an action against the tax sale purchaser. **A choice:** and
against the purchaser's successor, whose full title § 33.54(c) declares
(`CaseLaw.successorUnderSection33_54`). -/
def s54_reaches : Defendant → Bool
  | .taxSalePurchaser | .successor _ _ => true
  | .other => false

/-- Whether the challenge may be brought: the condition of (a), and none of the
time bars of § 33.54, (b) or (c). -/
def mayChallenge (closed : Holidays) (c : Challenge) : Bool :=
  s08_a c.deposit c.judgmentTaxesPenaltiesInterest c.saleCosts c.rule145Affidavit
    && !(s54_reaches c.against && s54_barred closed c.deedFiled c.atSuit c.plaintiff c.commenced)
    && !s08_b_barred closed c.deedFiled c.atSuit c.against c.commenced
    && !s08_c_barred closed c.holder c.forgedDeedClaim c.accrued c.commenced

def homesteadChallenge : Challenge :=
  { deposit := 12_000_00, judgmentTaxesPenaltiesInterest := 10_000_00, saleCosts := 2_000_00,
    against := .taxSalePurchaser, deedFiled := date 2026 3 2, atSuit := .residenceHomestead,
    accrued := date 2026 3 2, commenced := date 2027 6 1 }

#guard mayChallenge noHolidays homesteadChallenge
#guard !mayChallenge noHolidays { homesteadChallenge with atSuit := .other }
#guard !mayChallenge noHolidays { homesteadChallenge with deposit := 10_000_00 }
#guard !mayChallenge noHolidays { homesteadChallenge with commenced := date 2028 3 2 }

#guard s54_b { paidThroughSuit := true, servedInForeclosureSuit := false }
#guard !s54_b { paidThroughSuit := true, servedInForeclosureSuit := true }
#guard s54_barred noHolidays (date 2026 3 2) .other {} (date 2027 3 2)
#guard !s54_barred noHolidays (date 2026 3 2) .other {} (date 2027 3 1)
#guard b_protected (.successor true true) && !b_protected (.successor true false)
#guard s08_b_presumption (.successor true true) && !s08_b_presumption .taxSalePurchaser
#guard s54_reaches .taxSalePurchaser && !s54_reaches .other
#guard s08_c_applies ⟨true, true⟩ false && !s08_c_applies ⟨true, false⟩ false
-- accrual on March 2, 2026: March 2, 2028 (a Thursday) is the last day
#guard !s08_c_barred noHolidays ⟨true, true⟩ false (date 2026 3 2) (date 2028 3 2)
#guard s08_c_barred noHolidays ⟨true, true⟩ false (date 2026 3 2) (date 2028 3 3)

/-! ## 3. § 112.151: suit for a tax refund -/

/-! ### Which text -/

/-- S.B. 903 (87th Leg.), § 4: the 2021 changes apply "to a claim for a refund
that is pending or filed on or after" September 1, 2021. `closed` is the day the
claim stopped being pending, if it has. -/
def amended2021 (claimFiled : Day) (closed : Option Day) : Bool :=
  decide (date 2021 9 1 ≤ claimFiled) || closed.all fun d => decide (date 2021 9 1 ≤ d)

#guard amended2021 (date 2022 1 5) none && amended2021 (date 2020 1 5) none
#guard !amended2021 (date 2020 1 5) (some (date 2021 8 31))

/-! ### § 111.106: bypassing the hearing -/

/-- The comptroller's notice that a conference is required, § 111.106(d). -/
structure ConferenceNotice where
  given : Day
  deriving DecidableEq, Repr

structure Bypass where
  /-- (a)(1): the day of the "letter denying the claim for refund". -/
  denialLetter : Day
  /-- The day the notice of intent was filed. -/
  filed : Day
  /-- (a)(2) -/
  inWriting : Bool := true
  /-- (a)(3): "the material facts and each specific legal basis" -/
  factsAndEveryBasis : Bool := true
  /-- (a)(4): "the amount of the refund claimed" -/
  amountSpecified : Bool := true
  /-- (c), (d): the notice of a conference, if one was sent. -/
  conferenceNotice : Option ConferenceNotice := none
  /-- (b)(1): the day a conference the person participated in concluded. -/
  conferenceConcluded : Option Day := none
  /-- (b)(1): "a later date agreed to by the comptroller" -/
  agreedSuitDay : Option Day := none
  /-- (e): the day the person rescinded the notice and asked for a hearing. -/
  rescinded : Option Day := none
  /-- (e): the person asked to reschedule, and no date was agreed "on or before
  the 90th day". -/
  rescheduleUnagreed : Bool := false
  holiday : Holidays := noHolidays

/-- § 111.106(a)(1)–(4). -/
def s111_106_a (b : Bypass) : Bool :=
  decide (b.filed ≤ extend b.holiday (b.denialLetter.plus 60))
    && b.inWriting && b.factsAndEveryBasis && b.amountSpecified

/-- § 111.106(d): notice "not later than the 30th day after the date the notice
of intent ... was filed". -/
def s111_106_d_timely (b : Bypass) : Bool :=
  b.conferenceNotice.any fun n => decide (n.given ≤ extend b.holiday (b.filed.plus 30))

/-- § 111.106(e): the person "may rescind the notice of intent on or before the
120th day" and request a hearing. What is rescheduled is "the conference date
provided in the notice under Subsection (d)", so there must have been a notice. -/
def s111_106_e (b : Bypass) : Bool :=
  b.conferenceNotice.isSome && b.rescheduleUnagreed && b.rescinded.any fun r => decide (r ≤ extend b.holiday (b.filed.plus 120))

/-- § 111.106(b)(1): the person participated in a conference; the suit must be
filed "on or before the 60th day after the date the conference concludes or a
later date agreed to by the comptroller". The last day, if (1) is met by `suit`. -/
def s111_106_b1_lastDay (b : Bypass) (suit : Day) : Option Day :=
  match b.conferenceConcluded with
  | none => none
  | some c =>
    if c ≤ suit then
      let d := extend b.holiday (c.plus 60)
      some (match b.agreedSuitDay with | none => d | some a => d.later a)
    else none

/-- § 111.106(b)(2): "the comptroller does not provide notice in the time
required by Subsection (d)"; "on or before the 90th day after the date the notice
of intent was filed". It cannot be known that no timely notice came until the
30th day has passed. -/
def s111_106_b2_lastDay (b : Bypass) (suit : Day) : Option Day :=
  if !s111_106_d_timely b && decide (extend b.holiday (b.filed.plus 30) < suit)
  then some (extend b.holiday (b.filed.plus 90)) else none

/-- § 111.106(b): the last day for a suit filed on `suit`, if the person is then
"authorized to bring the suit". **A choice:** where both (1) and (2) are met,
the later day serves (`CaseLaw.bothBypassRoutes`). -/
def s111_106_b_lastDay (b : Bypass) (suit : Day) : Option Day :=
  if !s111_106_a b || s111_106_e b then none else
  match s111_106_b1_lastDay b suit, s111_106_b2_lastDay b suit with
  | some x, some y => some (x.later y)
  | some x, none => some x
  | none, some y => some y
  | none, none => none

/-- Denial letter March 2, 2026; notice of intent March 30; no conference
notice. The 90th day after is Sunday, June 28, so Monday the 29th. -/
def noConference : Bypass := { denialLetter := date 2026 3 2, filed := date 2026 3 30 }

#guard s111_106_a noConference
#guard s111_106_b_lastDay noConference (date 2026 5 15) == some (date 2026 6 29)
#guard s111_106_b_lastDay noConference (date 2026 4 10) == none

/-! ### (a)–(f) -/

/-- § 111.105: the motion for rehearing. -/
structure Motion where
  written : Bool := true
  everySpecificGround : Bool := true
  amountSetOut : Bool := true
  /-- (c): filed "in the time provided by Chapter 2001, Government Code", a finding. -/
  inAPATime : Bool := true
  /-- "the issue date of the denial of the motion for rehearing", if denied. -/
  denied : Option Day := none
  deriving DecidableEq, Repr

structure RefundSuit where
  /-- (a)(1): who filed the refund claim under § 111.104, the claim, and what its
  limitation period turns on. -/
  claimant : Claimant := .directPayer
  claim : Claim
  period : Period
  /-- The day the claim stopped being pending, if it has (for the 2021 text). -/
  claimClosed : Option Day := none
  motion : Option Motion := none
  bypass : Option Bypass := none
  /-- (a)(3): "any additional tax found due in a jeopardy or deficiency
  determination" for the period the claim covers, and what of it has been paid. -/
  additionalTaxFoundDue : Cents := 0
  additionalTaxPaid : Cents := 0
  /-- The day the petition is filed. -/
  suitFiled : Day

/-- (a)(1): "has filed a tax refund claim under Section 111.104". **A choice:**
it must be a claim that section allows: by a person (b) names, and written,
detailed and timely as (c) asks (`CaseLaw.defectiveRefundClaim`). -/
def s151_a1 (s : RefundSuit) : Bool := s104_b s.claimant && s104_c s.period s.claim

/-- § 111.106(f): "Except as provided by Subsection (e), a person who files a
notice of intent under Subsection (a) waives the person's right to a hearing
under Section 111.105." The section reaches a claim pending or filed on or after
September 1, 2021. **A choice:** a notice that does not meet (a)(1)–(4) is not
one "under Subsection (a)" and waives nothing
(`CaseLaw.defectiveNoticeWaiver`). -/
def s111_106_f (s : RefundSuit) : Bool :=
  amended2021 s.claim.filed s.claimClosed
    && s.bypass.any fun b => s111_106_a b && !s111_106_e b

/-- (a)(2)(A): a motion for rehearing filed "as provided by Section 111.105" and
"denied by the comptroller" by the day of suit. The motion follows a hearing, so
there is none for one who has waived the hearing (§ 111.106(f)). -/
def s151_a2A (s : RefundSuit) : Bool :=
  !s111_106_f s && s.motion.any fun m =>
    s105_d m.written m.everySpecificGround m.amountSetOut && m.inAPATime
      && m.denied.any fun d => decide (d ≤ s.suitFiled)

/-- (a)(2)(B): "is authorized to bring the suit under Section 111.106(b)". -/
def s151_a2B (s : RefundSuit) : Bool :=
  amended2021 s.claim.filed s.claimClosed
    && s.bypass.any fun b => (s111_106_b_lastDay b s.suitFiled).isSome

/-- (a)(3): "has paid any additional tax found due". It says tax, not penalty or
interest. -/
def s151_a3 (s : RefundSuit) : Bool := s.additionalTaxFoundDue ≤ s.additionalTaxPaid

/-- (a): (1), (2) (either A or B) and (3). -/
def s151_a (s : RefundSuit) : Bool := s151_a1 s && (s151_a2A s || s151_a2B s) && s151_a3 s

/-- (c): the days after denial of the motion: 60, or 30 under the text before 2021. -/
def s151_c_window (claimFiled : Day) (closed : Option Day) : Nat :=
  if amended2021 claimFiled closed then 60 else 30

/-- (c), first sentence: "before the expiration of 60 days after the issue date
of the denial of the motion for rehearing". The 60th day is the last, carried
past a weekend or holiday (Gov't Code § 311.014). -/
def s151_c_A (s : RefundSuit) : Bool :=
  s151_a2A s && s.motion.any fun m => m.denied.any fun d =>
    decide (s.suitFiled ≤ extend s.period.holiday (d.plus (s151_c_window s.claim.filed s.claimClosed)))

/-- (c), second sentence: "during the time provided by Section 111.106(b)". -/
def s151_c_B (s : RefundSuit) : Bool :=
  s151_a2B s && s.bypass.any fun b =>
    (s111_106_b_lastDay b s.suitFiled).any fun d => decide (s.suitFiled ≤ d)

/-- (c): in time by the route relied on, "or it is barred". -/
def s151_c (s : RefundSuit) : Bool := s151_c_A s || s151_c_B s

/-- Where the petition is filed. -/
inductive Forum where
  | districtCourt (inTravisCounty : Bool)
  | otherCourt
  deriving DecidableEq, Repr

/-- (b): "against both the comptroller and the attorney general and ... in a
district court". -/
def s151_b (againstComptroller againstAG : Bool) : Forum → Bool
  | .districtCourt _ => againstComptroller && againstAG
  | .otherCourt => false

/-- § 112.001: "The district courts of Travis County have exclusive, original
jurisdiction of a taxpayer suit brought under this chapter." -/
def s112_001 : Forum → Bool
  | .districtCourt travis => travis
  | .otherCourt => false

structure Petition where
  againstComptroller : Bool := true
  againstAG : Bool := true
  forum : Forum := .districtCourt true
  /-- (d): "The amount of the refund sought must be set out". -/
  amountSetOut : Bool := true
  /-- (d): the motion or the notice of intent attached to the petition filed. -/
  attachedToFiled : Bool := true
  /-- (d): and "to the copies of the original petition served on the comptroller
  and the attorney general". -/
  attachedToServedCopies : Bool := true
  deriving DecidableEq, Repr

/-- (d). -/
def s151_d (p : Petition) : Bool := p.amountSetOut && p.attachedToFiled && p.attachedToServedCopies

/-- (e): "A person may not intervene in the suit." -/
def s151_e_mayIntervene : Bool := false

/-- (f): "sufficient records and supporting documentation ... to substantiate and
enable verification" of the claim. A proceeding neither pending nor filed on or
after May 24, 2025 is under the former text, which asked for "contemporaneous"
records too. The 2011 addition of (f) is taken as given. -/
def s151_f (pendingOrFiledFromMay2025 sufficient contemporaneous : Bool) : Bool :=
  sufficient && (pendingOrFiledFromMay2025 || contemporaneous)

/-- A suit that meets (a), (b), § 112.001, (c) and (d). **A choice:** (d) is
treated as part of a proper suit; the section does not say what a defect does,
and curing one is not modelled (`CaseLaw.petitionDefect`). -/
def suitProper (s : RefundSuit) (p : Petition) : Bool :=
  s151_a s && s151_b p.againstComptroller p.againstAG p.forum && s112_001 p.forum
    && s151_c s && s151_d p

/-! ### § 112.152: the issues -/

structure Issue where
  inMotionGrounds : Bool := false
  inNoticeOfIntent : Bool := false
  /-- (b): the period was "considered in the comptroller's decision". -/
  periodInDecision : Bool := false
  /-- (b): or "covered by the notice of intent". -/
  periodInNotice : Bool := false
  deriving DecidableEq, Repr

/-- The route to suit. -/
inductive Route where
  | rehearing | bypass
  deriving DecidableEq, Repr

/-- § 112.152(a)–(b): the only issues are the grounds of the motion, or the facts
and legal bases of the notice of intent, "as applicable", for a period of (b). -/
def s152 (r : Route) (i : Issue) : Bool :=
  match r with
  | .rehearing => i.inMotionGrounds && i.periodInDecision
  | .bypass => i.inNoticeOfIntent && i.periodInNotice

/-- Payment was required by May 16, 2022; the claim is filed in 2025 and the
motion denied on Monday, March 2, 2026. The 60th day is Friday, May 1. -/
def refund2026 : RefundSuit :=
  { claim := { written := true, everyGroundInDetail := true, filed := date 2025 1 6 },
    period := { printedPaymentDay := date 2022 5 16 },
    motion := some { denied := some (date 2026 3 2) },
    suitFiled := date 2026 5 1 }

#guard suitProper refund2026 {}
#guard !suitProper { refund2026 with suitFiled := date 2026 5 2 } {}
#guard !suitProper { refund2026 with additionalTaxFoundDue := 100_00, additionalTaxPaid := 99_99 } {}
#guard !suitProper refund2026 { forum := .districtCourt false }
#guard !suitProper refund2026 { attachedToServedCopies := false }
#guard s151_f true true false && !s151_f false true false && s151_f false true true
#guard s152 .rehearing { inMotionGrounds := true, periodInDecision := true }
#guard !s152 .rehearing { inNoticeOfIntent := true, periodInDecision := true }
#guard s151_a1 refund2026 && !s151_a1 { refund2026 with claimant := .paidItToAnother }
#guard s151_a2A refund2026 && !s151_a2B refund2026 && s151_a3 refund2026
#guard s151_c_A refund2026 && !s151_c_B refund2026
#guard s151_c_window (date 2020 1 6) (some (date 2021 6 1)) == 30

/-- The same claim taken to suit by bypassing the hearing. -/
def bypassed2026 : RefundSuit :=
  { refund2026 with motion := none, bypass := some noConference, suitFiled := date 2026 6 29 }

#guard suitProper bypassed2026 {} && !suitProper { bypassed2026 with suitFiled := date 2026 6 30 } {}
#guard s111_106_d_timely { noConference with conferenceNotice := some ⟨date 2026 4 29⟩ }
#guard !s111_106_d_timely { noConference with conferenceNotice := some ⟨date 2026 4 30⟩ }
/-- A conference noticed on April 29, rescheduling asked and not agreed, and the
notice of intent rescinded on July 28, the 120th day. -/
def rescindedNotice : Bypass :=
  { noConference with conferenceNotice := some ⟨date 2026 4 29⟩, rescheduleUnagreed := true,
                      rescinded := some (date 2026 7 28) }

#guard s111_106_e rescindedNotice
#guard !s111_106_e { rescindedNotice with rescinded := some (date 2026 7 29) }
#guard !s111_106_e { rescindedNotice with rescheduleUnagreed := false }
#guard !s111_106_e { rescindedNotice with conferenceNotice := none }

/-- A notice of intent on March 30, a motion denied April 1, suit April 10. -/
def waivedSuit : RefundSuit :=
  { refund2026 with motion := some { denied := some (date 2026 4 1) },
                    bypass := some noConference, suitFiled := date 2026 4 10 }

#guard s111_106_f waivedSuit && !s151_a2A waivedSuit && !suitProper waivedSuit {}
#guard suitProper { waivedSuit with bypass := none } {}
-- A notice filed after the 60th day is not one under (a).
#guard s151_a2A { waivedSuit with bypass := some { noConference with filed := date 2026 5 15 },
                                  suitFiled := date 2026 5 20 }
-- Rescinded under (e), the hearing and the motion are open again.
#guard suitProper
  { waivedSuit with bypass := some rescindedNotice,
                    motion := some { denied := some (date 2026 9 1) },
                    suitFiled := date 2026 10 1 } {}

/-! ## 4. § 171.106: apportionment of margin -/

/-! ### § 171.103(a): where a receipt arises -/

/-- What the receipt is from, with the fact § 171.103(a) asks about each. -/
inductive Source where
  /-- (1): goods. `takenInState`: the buyer took possession and control at a
  location in this state; a go-between the law requires is not the buyer
  (Lockheed Martin Corp. v. Hegar, 601 S.W.3d 769 (Tex. 2020)).
  `destinationInState`: where the buyer meant to use them. -/
  | goods (takenInState destinationInState : Bool)
  /-- (2): a service. `performedInState`: the personnel or equipment doing the
  work are in this state. -/
  | service (performedInState customerInState : Bool)
  /-- (2): "servicing loans secured by real property" -/
  | loanServicing (propertyInState performedInState : Bool)
  /-- (3): "rental of property situated in this state" -/
  | rental (propertyInState : Bool)
  /-- (4): "the use of a patent, copyright, trademark, franchise, or license" -/
  | intangibleUse (usedInState : Bool)
  /-- (5): "sale of real property ... including royalties from oil, gas, or other
  mineral interests". `mineralRoyalty`: the receipt is such a royalty. -/
  | realProperty (locatedInState mineralRoyalty : Bool)
  /-- (6): "other business done in this state" -/
  | otherBusiness (doneInState : Bool)
  deriving DecidableEq, Repr

/-- § 171.103(a)(1)–(6). For goods, "delivered or shipped to a buyer in this
state regardless of the FOB point" (`CaseLaw.transferOrDestination_ruling`);
for a service, where it is performed
(`CaseLaw.whereServicePerformed_ruling`). -/
def s103_a : Source → Bool
  | .goods taken _ => taken
  | .service performed _ => performed
  | .loanServicing property _ => property
  | .rental property => property
  | .intangibleUse used => used
  | .realProperty located _ => located
  | .otherBusiness done => done

#guard s103_a (.goods true false) && !s103_a (.goods false true)
#guard !s103_a (.service false true) && s103_a (.loanServicing true false)

/-! ### § 171.105(a): the entire business -/

/-- § 171.105(a)(1)–(3): goods; "each service, rental, or royalty"; and "other
business". Royalties, for the use of an intangible or from a mineral interest,
are in (2); a sale of real property is not one of (1) or (2). Every source is in
one of the three, so every receipt is in the denominator unless something takes
it out. -/
def s105_a : Source → Nat
  | .goods _ _ => 1
  | .service _ _ | .loanServicing _ _ | .rental _ | .intangibleUse _ => 2
  | .realProperty _ royalty => if royalty then 2 else 3
  | .otherBusiness _ => 3

/-! ### § 171.106(d)–(h) -/

/-- (d): what the bank's interest is earned on. -/
inductive InterestOn where
  /-- "federal funds" -/
  | federalFunds
  /-- "securities sold under an agreement to repurchase" -/
  | repurchaseSecurities
  deriving DecidableEq, Repr

structure BankInterest where
  bankingCorporation : Bool := true
  earnedOn : InterestOn
  /-- "held in this state in a correspondent bank that is domiciled in this state" -/
  heldHereInDomiciledCorrespondent : Bool
  deriving DecidableEq, Repr

/-- (d): such interest is excluded "from the numerator". **A choice:** "that are
held in this state in a correspondent bank" limits the federal funds as well as
the securities (`CaseLaw.heldClauseReach`). -/
def s106_d (i : BankInterest) : Bool := i.bankingCorporation && i.heldHereInDomiciledCorrespondent

/-- The other reading: the clause limits only the securities just before it. -/
def s106_d_lastAntecedent (i : BankInterest) : Bool :=
  i.bankingCorporation && (i.earnedOn == .federalFunds || i.heldHereInDomiciledCorrespondent)

/-- (e): "Receipts from services that a defense readjustment project performs in
a defense economic readjustment zone are not receipts from business done in
this state." -/
def s106_e (defenseProjectServiceInZone : Bool) : Bool := defenseProjectServiceInZone

/-- (f), (f-1): how a loan or security is treated. -/
inductive LoanOrSecurity where
  | no
  /-- (f): "treated as inventory of the seller for federal income tax purposes" -/
  | federalInventory
  /-- (f-1): categorized as "Securities Available for Sale" or "Trading
  Securities" under FAS 115, by a lending institution or not. -/
  | fas115 (lendingInstitution : Bool)
  deriving DecidableEq, Repr

/-- (f), (f-1): "the gross proceeds of the sale of that loan or security are
considered gross receipts", "Notwithstanding Section 171.1055". (f-1) is for
reports originally due from January 1, 2010. -/
def s106_f (reportDue : Day) : LoanOrSecurity → Bool
  | .no => false
  | .federalInventory => true
  | .fas115 lender => lender && decide (date 2010 1 1 ≤ reportDue)

#guard s105_a (.goods true true) == 1 && s105_a (.rental false) == 2 && s105_a (.otherBusiness true) == 3
#guard s105_a (.intangibleUse true) == 2 && s105_a (.realProperty true true) == 2
#guard s105_a (.realProperty true false) == 3
#guard s106_d ⟨true, .federalFunds, true⟩ && !s106_d ⟨false, .federalFunds, true⟩
#guard !s106_d ⟨true, .federalFunds, false⟩ && s106_d_lastAntecedent ⟨true, .federalFunds, false⟩
#guard !s106_d_lastAntecedent ⟨true, .repurchaseSecurities, false⟩
#guard s106_e true && !s106_e false
#guard s106_f (date 2010 5 15) (.fas115 true) && !s106_f (date 2009 5 15) (.fas115 true)
#guard !s106_f (date 2026 5 15) (.fas115 false) && s106_f (date 2026 5 15) .federalInventory

/-- § 151.108(a): the elements of "Internet hosting". -/
structure Hosting where
  /-- "to an unrelated user" -/
  unrelatedUser : Bool := true
  /-- "access over the Internet to computer services" -/
  overInternet : Bool := true
  /-- "property that is owned or leased and managed by the provider" -/
  providerManagesProperty : Bool := true
  /-- the user "may store or process the user's own data or use software" -/
  userStoresOrUses : Bool := true
  /-- "does not include telecommunications services" -/
  telecommunications : Bool := false
  deriving DecidableEq, Repr

def s151_108_a (h : Hosting) : Bool :=
  h.unrelatedUser && h.overInternet && h.providerManagesProperty && h.userStoresOrUses
    && !h.telecommunications

/-- (h)(1)(A)–(D): the four kinds of broadcaster. -/
inductive Media where
  /-- "television station licensed by the Federal Communications Commission" -/
  | licensedTelevisionStation
  | broadcastNetwork | cableNetwork | televisionDistribution
  | other
  deriving DecidableEq, Repr

structure Licensor where
  media : Media
  /-- "a cable service provider or a direct broadcast satellite service" -/
  cableProviderOrSatellite : Bool := false
  deriving DecidableEq, Repr

/-- (h)(1): "not including a cable service provider or a direct broadcast
satellite service". -/
def s106_h_1 (l : Licensor) : Bool := l.media != .other && !l.cableProviderOrSatellite

/-- (h)(2): "a person, including a licensee, that has a direct connection or
contractual relationship with a broadcaster under which the broadcaster derives
revenue". -/
def s106_h_2 (directConnection contract broadcasterDerivesRevenue : Bool) : Bool :=
  (directConnection || contract) && broadcasterDerivesRevenue

/-- (h)(3): "all or part of a live or recorded performance, event, or production
intended to be distributed for visual and auditory perception by an audience". -/
def s106_h_3 (performanceEventOrProduction intendedToBeSeenAndHeard : Bool) : Bool :=
  performanceEventOrProduction && intendedToBeSeenAndHeard

/-- Licensing income "from broadcasting or otherwise distributing film
programming by any means". -/
structure FilmLicence where
  licensor : Licensor
  filmProgramming : Bool := true
  /-- "the legal domicile of the broadcaster's customer is in this state" -/
  customerDomiciledInState : Bool
  deriving DecidableEq, Repr

/-- (g), from reports due January 1, 2014: a receipt from Internet hosting is a
Texas receipt "only if the customer ... is located in this state". `none`: not
from hosting. -/
def s106_g (reportDue : Day) : Option (Hosting × Bool) → Bool
  | none => true
  | some (h, customerInState) =>
    !(decide (date 2014 1 1 ≤ reportDue) && s151_108_a h) || customerInState

/-- (h), from reports due January 1, 2018: a broadcaster includes such licensing
income in the numerator "only if the legal domicile of the broadcaster's
customer is in this state". **A choice**, for (g) too: "only if" sets a
condition the receipt must meet besides § 171.103, not one that is enough alone
(`CaseLaw.customerTestAlone`). -/
def s106_h (reportDue : Day) : Option FilmLicence → Bool
  | none => true
  | some f =>
    !(decide (date 2018 1 1 ≤ reportDue) && s106_h_1 f.licensor && f.filmProgramming)
      || f.customerDomiciledInState

#guard s151_108_a {} && !s151_108_a { telecommunications := true }
#guard s106_h_1 ⟨.licensedTelevisionStation, false⟩ && !s106_h_1 ⟨.other, false⟩
#guard s106_h_2 false true true && !s106_h_2 true true false
#guard s106_h_3 true true && !s106_h_3 true false
#guard !s106_g (date 2026 5 15) (some ({}, false)) && s106_g (date 2026 5 15) (some ({}, true))
#guard !s106_h (date 2018 1 1) (some { licensor := ⟨.broadcastNetwork, false⟩, customerDomiciledInState := false })
#guard s106_h (date 2017 12 31) (some { licensor := ⟨.broadcastNetwork, false⟩, customerDomiciledInState := false })

/-! ### §§ 171.103(b), 171.105(b)–(c), 171.1055: what is counted -/

/-- A transaction between members of a combined group that is excluded under
§ 171.1014(c)(3). -/
structure Intercompany where
  /-- "the sale of tangible personal property" -/
  goods : Bool := true
  /-- "one member party to the transaction does not have nexus in this state" -/
  memberLacksNexus : Bool := false
  /-- "the amount paid for the tangible personal property by the third party
  purchaser" in this state, to the extent the member without nexus resells it
  there "without substantial modification". -/
  resoldHereFor : Cents := 0
  deriving DecidableEq, Repr

structure Receipt where
  source : Source
  /-- The gross amount. -/
  amount : Cents
  /-- § 171.105(b): the basis, if this is a sale of "an investment or capital
  asset". -/
  investmentBasis : Option Cents := none
  /-- § 171.1055(a): "excluded from total revenue ... under Section 171.1011". -/
  excludedFromRevenue : Bool := false
  intercompany : Option Intercompany := none
  /-- § 171.103(b): the member of a combined group "has a nexus with this state".
  True for an entity not in a group. -/
  memberHasNexus : Bool := true
  bankInterest : Option BankInterest := none
  defenseZoneService : Bool := false
  loan : LoanOrSecurity := .no
  /-- The hosting, and whether its customer is located in this state. -/
  hosting : Option (Hosting × Bool) := none
  filmLicence : Option FilmLicence := none
  deriving DecidableEq, Repr

/-- § 171.105(b): the sale of an investment or capital asset counts "only the net
gain". **A choice:** sale by sale, a loss counting as nothing and reducing no
other receipt (`CaseLaw.lossesAgainstGains`); and in the numerator as well as
the denominator (`CaseLaw.netGainInNumerator`). -/
def s105_b (r : Receipt) : Cents :=
  match r.investmentBasis with
  | none => r.amount
  | some b => r.amount - b

/-- The amount the receipt counts for. **A choice:** the "gross proceeds" of
§ 171.106(f) and (f-1) count even for an investment asset
(`CaseLaw.grossProceedsOrNetGain`). -/
def counted (reportDue : Day) (r : Receipt) : Cents :=
  if s106_f reportDue r.loan then r.amount else s105_b r

/-- § 171.1055(b), the exception: third-party receipts "shall be included" in
Texas receipts. -/
def s1055_b (i : Intercompany) : Cents :=
  if i.goods && i.memberLacksNexus then i.resoldHereFor else 0

/-- The receipt's part of the denominator: §§ 171.105(a)–(c), 171.1055(a), (c),
and 171.106(f). A combined group counts every member, nexus or not. -/
def inEntire (reportDue : Day) (r : Receipt) : Cents :=
  if !s106_f reportDue r.loan && (r.excludedFromRevenue || r.intercompany.isSome) then 0
  else counted reportDue r

/-- The receipt's part of the numerator: §§ 171.103(a)–(b), 171.1055(a)–(b) and
171.106(d)–(h). -/
def inTexas (reportDue : Day) (r : Receipt) : Cents :=
  match s106_f reportDue r.loan, r.intercompany with
  | false, some i => if r.excludedFromRevenue then 0 else s1055_b i
  | gross, _ =>
    if r.memberHasNexus && (gross || !r.excludedFromRevenue) && s103_a r.source
        && !r.bankInterest.any s106_d && !s106_e r.defenseZoneService
        && s106_g reportDue r.hosting && s106_h reportDue r.filmLicence
    then counted reportDue r else 0

def texasReceipts (reportDue : Day) (rs : List Receipt) : Cents := (rs.map (inTexas reportDue)).sum
def entireReceipts (reportDue : Day) (rs : List Receipt) : Cents := (rs.map (inEntire reportDue)).sum

def due2026 : Day := date 2026 5 15

def sale : Receipt := { source := .goods true true, amount := 500_00 }
def interest : Receipt := { source := .otherBusiness true, amount := 500_00 }
def fedFunds : Receipt :=
  { interest with
    bankInterest := some { earnedOn := .federalFunds, heldHereInDomiciledCorrespondent := true } }
def between : Receipt :=
  { sale with amount := 100_00,
              intercompany := some { memberLacksNexus := true, resoldHereFor := 130_00 } }
def hosted : Receipt :=
  { source := .service true false, amount := 500_00, hosting := some ({}, false) }
def licensed (cableProvider : Bool) : Receipt :=
  { source := .intangibleUse true, amount := 500_00,
    filmLicence := some { licensor := ⟨.cableNetwork, cableProvider⟩,
                          customerDomiciledInState := false } }

#guard inTexas due2026 { sale with source := .goods true false } == 500_00
#guard inEntire due2026 { sale with investmentBasis := some 300_00 } == 200_00
#guard inEntire due2026 { sale with investmentBasis := some 900_00 } == 0
#guard inEntire due2026 { sale with excludedFromRevenue := true } == 0
#guard inEntire due2026 { interest with excludedFromRevenue := true, loan := .federalInventory } == 500_00
#guard inTexas due2026 fedFunds == 0 && inEntire due2026 fedFunds == 500_00
#guard inTexas due2026 between == 130_00 && inEntire due2026 between == 0
#guard inTexas due2026 hosted == 0 && inTexas (date 2013 5 15) hosted == 500_00
#guard inTexas due2026 (licensed false) == 0 && inTexas due2026 (licensed true) == 500_00
#guard s105_b { sale with investmentBasis := some 300_00 } == 200_00
#guard counted due2026 { sale with investmentBasis := some 300_00, loan := .federalInventory } == 500_00
#guard s1055_b { memberLacksNexus := true, resoldHereFor := 130_00 } == 130_00
#guard s1055_b { resoldHereFor := 130_00 } == 0
#guard texasReceipts due2026 [sale, fedFunds] == 500_00 && entireReceipts due2026 [sale, fedFunds] == 1_000_00

/-! ### (a)–(c): the fractions -/

/-- Margin multiplied by a fraction, rounded down to the cent (the section does
not say how to round); `none` when the denominator is zero, which it does not
provide for. -/
def apportion (margin : Cents) (num den : Nat) : Option Cents :=
  if den = 0 then none else some (margin * num / den)

/-- (a): the gross receipts fraction. -/
def s106_a (reportDue : Day) (margin : Cents) (rs : List Receipt) : Option Cents :=
  apportion margin (texasReceipts reportDue rs) (entireReceipts reportDue rs)

/-- (b): a shareholder of the investment company, counted in the numerator if
"commercially domiciled in this state or, if the shareholders are individuals,
... residents of this state". -/
inductive Shareholder where
  | individual (resident : Bool)
  | entity (commerciallyDomiciledHere : Bool)
  deriving DecidableEq, Repr

def s106_b_here : Shareholder → Bool
  | .individual resident => resident
  | .entity domiciled => domiciled

/-- Shares, or beneficiaries, counted at the beginning and at the end of the year:
those "in Texas" and all. -/
structure YearCounts where
  beginningHere : Nat
  endHere : Nat
  beginningAll : Nat
  endAll : Nat
  deriving DecidableEq, Repr

/-- (b): margin from services to a regulated investment company, by "the average
of the sum of shares owned at the beginning of the year and ... at the end" by
Texas shareholders over the same for all. The two halvings cancel
(`average_cancels`). -/
def s106_b (margin : Cents) (shares : YearCounts) : Option Cents :=
  apportion margin (shares.beginningHere + shares.endHere) (shares.beginningAll + shares.endAll)

/-- (c): margin from services to an employee retirement plan, by beneficiaries
"domiciled in Texas" over all beneficiaries. -/
def s106_c (margin : Cents) (beneficiaries : YearCounts) : Option Cents :=
  apportion margin (beneficiaries.beginningHere + beneficiaries.endHere)
    (beneficiaries.beginningAll + beneficiaries.endAll)

#guard s106_b 900_00 ⟨10, 20, 40, 50⟩ == some 300_00
#guard s106_c 1_000_00 ⟨0, 0, 5, 5⟩ == some 0 && s106_c 1_000_00 ⟨0, 0, 0, 0⟩ == none

structure Plan where
  /-- "qualified under Section 401(a), Internal Revenue Code" -/
  qualified401a : Bool := false
  /-- "satisfies the requirements of Section 403" -/
  satisfies403 : Bool := false
  /-- "a government plan described in Section 414(d)" -/
  government414d : Bool := false
  /-- "an individual retirement account or individual retirement annuity within
  the meaning of Section 408" -/
  ira408 : Bool := false
  deriving DecidableEq, Repr

/-- (c): "employee retirement plan". -/
def s106_c_plan (p : Plan) : Bool :=
  (p.qualified401a || p.satisfies403 || p.government414d) && !p.ira408

#guard s106_c_plan { government414d := true } && !s106_c_plan { qualified401a := true, ira408 := true }

#guard s106_b_here (.individual true) && !s106_b_here (.entity false)

/-- Which fraction apportions a piece of margin. -/
inductive Method where
  | receipts | shares | beneficiaries
  deriving DecidableEq, Repr

/-- The kinds of service (b) and (c) name. -/
inductive ServiceKind where
  | management | distribution | administration | investment | other
  deriving DecidableEq, Repr

/-- A sale of a service, as (b) and (c) ask about it. -/
structure ServiceSale where
  kind : ServiceKind
  /-- Sold "to" a regulated investment company. -/
  toInvestmentCompany : Bool := false
  /-- Sold "on behalf of" one, which only (b) reaches. -/
  onBehalfOfInvestmentCompany : Bool := false
  /-- The retirement plan or arrangement it is sold "to", if any. -/
  toPlan : Option Plan := none
  deriving DecidableEq, Repr

/-- (b): "management, distribution, or administration services to or on behalf of
a regulated investment company". -/
def s106_b_service (x : ServiceSale) : Bool :=
  (x.kind == .management || x.kind == .distribution || x.kind == .administration)
    && (x.toInvestmentCompany || x.onBehalfOfInvestmentCompany)

/-- (c): "management, administration, or investment services to an employee
retirement plan". -/
def s106_c_service (x : ServiceSale) : Bool :=
  (x.kind == .management || x.kind == .administration || x.kind == .investment)
    && x.toPlan.any s106_c_plan

/-- (a), "Except as provided by this section": (b) or (c) for margin from the
services each names, (a) for the rest. **A choice:** where (b) and (c) both
describe a sale, (b) is applied (`CaseLaw.companyAndPlan`). -/
def methodFor (x : ServiceSale) : Method :=
  if s106_b_service x then .shares
  else if s106_c_service x then .beneficiaries
  else .receipts

def aPlan : Plan := { qualified401a := true }

#guard methodFor { kind := .distribution, onBehalfOfInvestmentCompany := true } == .shares
#guard methodFor { kind := .distribution, toPlan := some aPlan } == .receipts
#guard methodFor { kind := .investment, onBehalfOfInvestmentCompany := true } == .receipts
#guard methodFor { kind := .investment, toPlan := some aPlan } == .beneficiaries
#guard methodFor { kind := .administration, toPlan := some { ira408 := true } } == .receipts
#guard methodFor { kind := .management, onBehalfOfInvestmentCompany := true,
                   toPlan := some aPlan } == .shares
#guard methodFor { kind := .other, toInvestmentCompany := true } == .receipts

/-- A taxable entity's margin, and the parts of it from the services of (b) and (c). -/
structure Margins where
  total : Cents
  fromInvestmentCompanies : Cents := 0
  fromRetirementPlans : Cents := 0
  deriving DecidableEq, Repr

/-- A part's apportioned amount: nothing to apportion needs no fraction. -/
def part (margin : Cents) (x : Option Cents) : Option Cents := if margin = 0 then some 0 else x

/-- (a)–(c) together. **A choice:** the receipts from the services of (b) and (c)
stay in the fraction of (a), which speaks of the entity's receipts without
excepting them (`CaseLaw.receiptsOfSpecialServices`). -/
def apportionedMargin (reportDue : Day) (m : Margins) (rs : List Receipt)
    (shares beneficiaries : YearCounts) : Option Cents := do
  let rest := m.total - m.fromInvestmentCompanies - m.fromRetirementPlans
  let a ← part rest (s106_a reportDue rest rs)
  let b ← part m.fromInvestmentCompanies (s106_b m.fromInvestmentCompanies shares)
  let c ← part m.fromRetirementPlans (s106_c m.fromRetirementPlans beneficiaries)
  pure (a + b + c)

def mixedReceipts : List Receipt :=
  [{ source := .goods true false, amount := 250_00 }, { source := .service false true, amount := 750_00 }]

#guard s106_a due2026 1_000_00 mixedReceipts == some 250_00
#guard apportionedMargin due2026 { total := 1_000_00 } mixedReceipts ⟨0, 0, 0, 0⟩ ⟨0, 0, 0, 0⟩
  == some 250_00
#guard apportionedMargin due2026 { total := 1_900_00, fromInvestmentCompanies := 900_00 } mixedReceipts
  ⟨10, 20, 40, 50⟩ ⟨0, 0, 0, 0⟩ == some 550_00

/-- The apportionment formulas a taxable entity might ask to use. -/
inductive Formula where
  /-- The single fraction of § 171.106. -/
  | grossReceipts
  /-- Property, payroll and sales, under the Multistate Tax Compact (ch. 141). -/
  | compactThreeFactor
  deriving DecidableEq, Repr

/-- § 171.106(a) "Except as provided by this section": no election of the
Compact's formula (`CaseLaw.compactElection_ruling`). -/
def formulaAllowed : Formula → Bool
  | .grossReceipts => true
  | .compactThreeFactor => false

#guard formulaAllowed .grossReceipts && !formulaAllowed .compactThreeFactor
#guard s151_e_mayIntervene == false

/-! ## 5. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.TX, "25.07"), (.TX, "25.06"), (.TX, "23.13"), (.TX, "11.11"), (.TX, "1.04"), (.TX, "1.06"),
   (.TX, "34.08"), (.TX, "34.01"), (.TX, "33.54"), (.TX, "34.21"),
   (.TX, "112.001"), (.TX, "112.151"), (.TX, "112.152"), (.TX, "111.104"), (.TX, "111.105"),
   (.TX, "111.106"), (.TX, "111.0041"),
   (.TX, "171.101"), (.TX, "171.103"), (.TX, "171.105"), (.TX, "171.1055"), (.TX, "171.106"),
   (.TX, "171.1014"), (.TX, "171.0001"), (.TX, "151.108"), (.GV, "311.014")]

#guard citesExist cites

/-! ### § 25.07 -/

/-- A bar of (b) wins whatever the duration or the interest. -/
theorem barred_never_listed (y : Nat) (p : Premises) (i : Interest) (t : LeaseTerm)
    (h : b_barred y p = true) : a_listedToHolder y p i t = false := by
  simp [a_listedToHolder, h]

/-- Property that is taxable to its owner is not listed in the holder's name. -/
theorem taxable_to_owner_not_listed (y : Nat) (p : Premises) (i : Interest) (t : LeaseTerm)
    (h : p.exemptToOwner = false) : a_listedToHolder y p i t = false := by
  simp [a_listedToHolder, h]

/-- University and school fund land: the land is taxed to its owner under
§ 11.11(b)–(c), and no leasehold in it is listed, even for county taxes. -/
theorem fund_land (y : Nat) (p : Premises) (i : Interest) (t : LeaseTerm)
    (h : p.land = .permanentUniversityFund) :
    b_taxable p.land .county = true ∧ a_listedToHolder y p i t = false := by
  refine ⟨by rw [h]; rfl, barred_never_listed y p i t ?_⟩
  simp [b_barred, b1, h]

/-- (b)(4): an admission fee never matters. -/
theorem admission_fee_irrelevant (v : VenuePart) (fee : Bool) :
    b4 { v with admissionFee := fee } = b4 v := rfl

/-- An interest with no fixed end may last a year. -/
theorem open_ended_may_be_a_year (d : Day) : a_mayBeAYear ⟨d, none⟩ = true := rfl

/-- The appraised value is never below the year's rental. -/
theorem never_below_rent (m r : Cents) : r ≤ s23_13 m r := Nat.le_max_right _ _

/-! ### § 34.08 -/

/-- **No deposit and no affidavit, no action**, whatever else is true. -/
theorem no_deposit_no_action (closed : Holidays) (c : Challenge)
    (h : c.deposit < c.judgmentTaxesPenaltiesInterest + c.saleCosts)
    (ha : c.rule145Affidavit = false) : mayChallenge closed c = false := by
  have : s08_a c.deposit c.judgmentTaxesPenaltiesInterest c.saleCosts c.rule145Affidavit = false := by
    simp [s08_a, ha, Nat.not_le.mpr h]
  simp [mayChallenge, this]

/-- (d): the two years of (c) never bar a claim based on a forged deed. -/
theorem forged_deed_not_cut_off (closed : Holidays) (h : Holder) (accrued commenced : Day) :
    s08_c_barred closed h true accrued commenced = false := by
  simp [s08_c_barred, s08_c_applies]

/-- Rolling forward from a day stops no later than an open day at or after it. -/
theorem rollPast_le_open (c : Day → Bool) (y : Day) (hy : c y = false) :
    ∀ (k : Nat) (x : Day), x ≤ y → x.rollPast c k ≤ y := by
  intro k
  induction k with
  | zero => intro x h; exact h
  | succ k ih =>
    intro x h
    simp only [Day.rollPast]
    split
    · rename_i hc
      rcases Nat.lt_or_eq_of_le h with hlt | heq
      · exact ih (x.plus 1) hlt
      · rw [show x = y from congrArg LawCore.Day.mk heq, hy] at hc; cases hc
    · exact h

/-- A later day never rolls to an earlier one. -/
theorem rollPast_mono (c : Day → Bool) :
    ∀ (k : Nat) (x y : Day), x ≤ y → x.rollPast c k ≤ y.rollPast c k := by
  intro k
  induction k with
  | zero => intro x y h; exact h
  | succ k ih =>
    intro x y h
    cases hy : c y with
    | false =>
      have : y.rollPast c (k + 1) = y := by simp [Day.rollPast, hy]
      rw [this]; exact rollPast_le_open c y hy _ x h
    | true =>
      have hr : y.rollPast c (k + 1) = (y.plus 1).rollPast c k := by simp [Day.rollPast, hy]
      rw [hr]
      simp only [Day.rollPast]
      split
      · exact ih _ _ (Nat.succ_le_succ h)
      · exact Nat.le_trans h (Nat.le_trans (Nat.le_succ y.n) (Day.le_rollPast c (y.plus 1) k))

/-- The homestead or open-space owner never has less time than others. -/
theorem homestead_time_not_shorter (closed : Holidays) (d : Day) :
    s54_a_lastDay closed d .other ≤ s54_a_lastDay closed d .residenceHomestead :=
  rollPast_mono _ _ _ _ (Nat.sub_le_sub_right
    (plusYears_mono (a := d) (b := d) (j := 1) (k := 2) (by omega) (Nat.le_refl d.n)) 1)

/-- **Two answers** for a timely challenge against a protected subsequent
purchaser: the first sentence of (b) does not bar it, and the second lets the
purchaser conclusively presume the sale valid. -/
theorem timely_suit_meets_presumption :
    ∃ (d : Defendant) (filed commenced : Day),
      s08_b_barred noHolidays filed .other d commenced = false ∧ s08_b_presumption d = true :=
  ⟨.successor true true, date 2026 3 2, date 2026 4 1, by decide⟩

/-- **Two answers** for one who paid the taxes and was not served: § 33.54(b)
lifts the time limit, and § 34.08(b), which names only § 33.54(a), keeps it for a
subsequent purchaser. -/
theorem payer_and_subsequent_purchaser :
    ∃ (x : TaxPayer) (filed commenced : Day),
      s54_barred noHolidays filed .other x commenced = false ∧
        s08_b_barred noHolidays filed .other (.successor true true) commenced = true :=
  ⟨{ paidThroughSuit := true, servedInForeclosureSuit := false }, date 2026 3 2, date 2029 4 2,
    by decide⟩

/-- On the reading of `s08_b_preserved`, a lien under a restrictive covenant,
which § 34.01(n) keeps against the tax deed, is cut off from the title of the
protected purchaser (`CaseLaw.covenantLienInTitle`). -/
theorem covenant_lien_cleared (saleDay arose : Day) (y : Nat) (h : arose < saleDay) :
    s08_b_burdens saleDay arose y .covenantLien = false := by
  simp [s08_b_burdens, s08_b_preserved, h]

/-! ### § 112.151 -/

/-- **Unpaid additional tax bars the suit** by either route. -/
theorem unpaid_deficiency_no_suit (s : RefundSuit) (p : Petition)
    (h : s.additionalTaxPaid < s.additionalTaxFoundDue) : suitProper s p = false := by
  have : s151_a3 s = false := by simp [s151_a3, Nat.not_le.mpr h]
  simp [suitProper, s151_a, this]

/-- Neither route, no suit: a denied claim alone is not enough. -/
theorem claim_alone_not_enough (s : RefundSuit) (p : Petition) (h1 : s.motion = none)
    (h2 : s.bypass = none) : suitProper s p = false := by
  simp [suitProper, s151_a, s151_a2A, s151_a2B, h1, h2]

/-- A notice of intent that stands leaves no rehearing route (§ 111.106(f)). -/
theorem bypass_waives_rehearing (s : RefundSuit) (b : Bypass)
    (h21 : amended2021 s.claim.filed s.claimClosed = true) (hb : s.bypass = some b)
    (ha : s111_106_a b = true) (he : s111_106_e b = false) : s151_a2A s = false := by
  simp [s151_a2A, s111_106_f, h21, hb, ha, he]

/-- A suit outside Travis County is not proper. -/
theorem travis_only (s : RefundSuit) (p : Petition) (h : p.forum = .districtCourt false) :
    suitProper s p = false := by
  simp [suitProper, h, s112_001]

/-- The 2021 text never shortens the time after a denial. -/
theorem window_at_least_thirty (filed : Day) (closed : Option Day) :
    30 ≤ s151_c_window filed closed := by
  unfold s151_c_window; split <;> omega

/-- **(b)(1) and (b)(2) can both be met** with different last days: a conference
noticed late, on a day the person attends. -/
theorem two_bypass_days :
    ∃ (b : Bypass) (suit x y : Day),
      s111_106_b1_lastDay b suit = some x ∧ s111_106_b2_lastDay b suit = some y ∧ x ≠ y :=
  ⟨{ noConference with conferenceNotice := some ⟨date 2026 5 15⟩,
                       conferenceConcluded := some (date 2026 6 1) },
   date 2026 6 2, date 2026 7 31, date 2026 6 29, by decide⟩

/-! ### § 171.106 -/

/-- The two averages of (b) and (c) cancel: each sum is twice its average, and
the fraction of the sums apportions what the fraction of the averages would. -/
theorem average_cancels (margin : Cents) (averageHere averageAll : Nat) :
    apportion margin (2 * averageHere) (2 * averageAll) = apportion margin averageHere averageAll := by
  unfold apportion
  by_cases h : averageAll = 0
  · simp [h]
  · have h2 : 2 * averageAll ≠ 0 := by omega
    rw [ite_eq_right h2, ite_eq_right h, Nat.mul_left_comm, Nat.mul_div_mul_left _ _ (by omega : 0 < 2)]

/-- A fraction no greater than one never apportions more than the margin. -/
theorem apportion_le (margin : Cents) (num den : Nat) (h : num ≤ den) (x : Cents)
    (hx : apportion margin num den = some x) : x ≤ margin := by
  unfold apportion at hx
  split at hx
  · cases hx
  · cases hx
    apply Nat.div_le_of_le_mul
    rw [Nat.mul_comm den]
    exact Nat.mul_le_mul_left margin h

/-- With no intercompany transaction, a receipt counts no more in Texas than it
does everywhere. -/
theorem texas_le_entire (due : Day) (r : Receipt) (h : r.intercompany = none) :
    inTexas due r ≤ inEntire due r := by
  cases hf : s106_f due r.loan <;> cases he : r.excludedFromRevenue <;>
    simp only [inTexas, inEntire, hf, he, h, Option.isSome_none, Bool.not_false, Bool.not_true,
      Bool.and_false, Bool.and_true, Bool.false_and, Bool.or_false, Bool.or_true,
      Bool.false_eq_true, ite_true, ite_false] <;>
    (try split) <;> first | exact Nat.le_refl _ | exact Nat.zero_le _

/-- So the fraction of (a) is then at most one. -/
theorem texasReceipts_le (due : Day) (rs : List Receipt) (h : ∀ r ∈ rs, r.intercompany = none) :
    texasReceipts due rs ≤ entireReceipts due rs := by
  induction rs with
  | nil => exact Nat.le_refl _
  | cons r rs ih =>
    simp only [texasReceipts, entireReceipts, List.map_cons, List.sum_cons] at *
    exact Nat.add_le_add (texas_le_entire due r (h r List.mem_cons_self))
      (ih fun x hx => h x (List.mem_cons_of_mem _ hx))

/-- Where the goods are to be used does not change where their sale is counted. -/
theorem destination_irrelevant (taken a b : Bool) : s103_a (.goods taken a) = s103_a (.goods taken b) :=
  rfl

/-- Where the customer of a service is does not either. -/
theorem customer_irrelevant (done a b : Bool) : s103_a (.service done a) = s103_a (.service done b) :=
  rfl

/-- **Two answers** for federal funds interest not held with a Texas
correspondent: excluded from the numerator under one reading of (d), not the
other. -/
theorem federal_funds_two_readings :
    ∃ i : BankInterest, i.earnedOn = .federalFunds ∧ s106_d i = false ∧
      s106_d_lastAntecedent i = true :=
  ⟨⟨true, .federalFunds, false⟩, by decide⟩

/-- (d) takes the interest out of the numerator only. -/
theorem bank_interest_stays_in_denominator (due : Day) (r : Receipt) (i : BankInterest) :
    inEntire due { r with bankInterest := some i } = inEntire due r := rfl

/-- The net-gain rule of § 171.105(b) puts less than the gross amount below the
line. Were the numerator, of which it says nothing, to take the gross amount,
Texas receipts could exceed the whole; the choice in `s105_b` avoids that. -/
theorem gross_numerator_could_exceed :
    ∃ r : Receipt, s103_a r.source = true ∧ inEntire due2026 r < r.amount :=
  ⟨{ source := .realProperty true false, amount := 500_00, investmentBasis := some 300_00 },
    by decide⟩

/-! ## 6. Questions the text does not settle -/

namespace CaseLaw

/-- `a_mayBeAYear`. -/
def renewalsCount : OpenQuestion where
  sections := [(.TX, "25.07")]
  question := "§ 25.07(a) lists a possessory interest 'if the duration of the interest may be at \
    least one year'. Do renewals or extensions that are only possible count toward the year?"
  assumed := "Yes: the longest the interest can last, renewals included (`a_mayBeAYear`)."

/-- `b_barred`. -/
def schoolAndUniversityLeaseholds : OpenQuestion where
  sections := [(.TX, "25.07"), (.TX, "11.11")]
  question := "§ 25.07(b) bars listing a leasehold in university or school fund land 'Except as \
    provided by Sections 11.11(b) and (c)'. Does the exception let the leasehold itself be listed?"
  assumed := "No: it keeps the land taxable to its owner; the leasehold is not listed (`b_barred`)."

/-- `b2`. -/
def grazingSchoolLand : OpenQuestion where
  sections := [(.TX, "25.07"), (.TX, "11.11")]
  question := "Is county public school fund grazing land 'county public school fund agricultural \
    land' under § 25.07(b)(2)?"
  assumed := "Yes: it is the agricultural or grazing land of § 11.11(c) (`b2`)."

/-- `s54_a_lastDay`, `s08_c_lastDay`. -/
def taxSaleTimesRoll : OpenQuestion where
  sections := [(.TX, "33.54"), (.TX, "34.08"), (.TX, "1.06")]
  question := "Does § 1.06 carry the last day to commence a challenge to a tax sale past a weekend \
    or holiday?"
  assumed := "Yes."

/-- `s08_b_barred`. -/
def payerAgainstSubsequentPurchaser : OpenQuestion where
  sections := [(.TX, "34.08"), (.TX, "33.54")]
  question := "Does the exception of § 33.54(b) for one who paid the taxes and was not served \
    reach the time bar of § 34.08(b), which names only § 33.54(a)(1) and (2)?"
  assumed := "No (`s08_b_barred`)."

/-- `s08_b_presumption`. -/
def presumptionBeforeTimeRuns : OpenQuestion where
  sections := [(.TX, "34.08")]
  question := "May a subsequent purchaser conclusively presume the tax sale valid under § 34.08(b) \
    before the time set by § 33.54(a) has run?"
  assumed := "Yes: the second sentence states no time (`s08_b_presumption`)."

/-- `s54_reaches`. -/
def successorUnderSection33_54 : OpenQuestion where
  sections := [(.TX, "33.54"), (.TX, "34.08")]
  question := "§ 33.54(a) speaks of an action 'against the purchaser of the property at a tax \
    sale'. Does it bar a late action against the purchaser's successor who is not a purchaser for \
    value in reliance under § 34.08(b)?"
  assumed := "Yes: § 33.54(c) gives the successor full title (`s54_reaches`)."

/-- `s151_a1`. -/
def defectiveRefundClaim : OpenQuestion where
  sections := [(.TX, "112.151"), (.TX, "111.104")]
  question := "Has a person 'filed a tax refund claim under Section 111.104' for § 112.151(a)(1) \
    when the claim was late or did not state its grounds in detail?"
  assumed := "No (`s151_a1`)."

/-- `s111_106_b_lastDay`. -/
def bothBypassRoutes : OpenQuestion where
  sections := [(.TX, "111.106"), (.TX, "112.151")]
  question := "When the comptroller's conference notice is late but the person attends the \
    conference, both § 111.106(b)(1) and (2) are met. Which time governs the suit?"
  assumed := "The later (`s111_106_b_lastDay`)."

/-- `b6B_aid`. -/
def portUsesListed : OpenQuestion where
  sections := [(.TX, "25.07")]
  question := "§ 25.07(d) says property is used as an aid to a port 'if' it meets its list. May a \
    use outside the list still be an aid or facility under § 25.07(b)(6)(B)?"
  assumed := "Yes, on a finding (`b6B_aid`)."

/-- `b4`. -/
def venuePurposeCondition : OpenQuestion where
  sections := [(.TX, "25.07")]
  question := "In § 25.07(b)(4)(B), is 'as such leasehold or possessory interest serves a \
    governmental, municipal, or public purpose' a condition of the bar?"
  assumed := "Yes (`b4`)."

/-- `s08_a`. -/
def largerDeposit : OpenQuestion where
  sections := [(.TX, "34.08")]
  question := "Does a deposit larger than the judgment's taxes, penalties, and interest plus \
    costs satisfy § 34.08(a)(1), which asks for 'an amount equal to'?"
  assumed := "Yes (`s08_a`)."

/-- `s08_b_preserved`. -/
def covenantLienInTitle : OpenQuestion where
  sections := [(.TX, "34.08"), (.TX, "34.01")]
  question := "Does a recorded lien that arose under a restrictive covenant, which § 34.01(n) \
    preserves against the tax deed, also burden the title of the subsequent purchaser under \
    § 34.08(b), which names only the covenants and easements?"
  assumed := "No (`s08_b_preserved`)."

/-- `s111_106_f`. -/
def defectiveNoticeWaiver : OpenQuestion where
  sections := [(.TX, "111.106")]
  question := "Does a notice of intent that does not meet § 111.106(a)(1)-(4), a late one say, \
    still waive the hearing under § 111.106(f)?"
  assumed := "No (`s111_106_f`)."

/-- `s106_d`. -/
def heldClauseReach : OpenQuestion where
  sections := [(.TX, "171.106")]
  question := "In § 171.106(d), does 'that are held in this state in a correspondent bank that is \
    domiciled in this state' limit the interest on federal funds, or only on the securities?"
  assumed := "Both (`s106_d`)."

/-- `suitProper`. -/
def petitionDefect : OpenQuestion where
  sections := [(.TX, "112.151")]
  question := "Does a petition that omits the amount or the attachment § 112.151(d) requires fail?"
  assumed := "Yes, as filed (`suitProper`); cure by amendment is not modelled."

/-- `s105_b`. -/
def netGainInNumerator : OpenQuestion where
  sections := [(.TX, "171.105"), (.TX, "171.106")]
  question := "§ 171.105(b) counts only the net gain from an investment or capital asset in the \
    receipts from entire business. Is only the net gain counted in Texas receipts too?"
  assumed := "Yes (`inTexas`, `counted`)."

/-- `s105_b`. Look first at Hallmark Marketing Co. v. Hegar, 488 S.W.3d 795
(Tex. 2016), whose opinion is not among those on disk and has not been read. -/
def lossesAgainstGains : OpenQuestion where
  sections := [(.TX, "171.105")]
  question := "Do losses on some sales of investments or capital assets reduce the net gains on \
    others in the receipts from entire business?"
  assumed := "No: sale by sale, a loss counts as nothing (`s105_b`)."

/-- `counted`. -/
def grossProceedsOrNetGain : OpenQuestion where
  sections := [(.TX, "171.106"), (.TX, "171.105")]
  question := "§ 171.106(f) and (f-1) count the gross proceeds of a loan or security \
    'Notwithstanding Section 171.1055'. Do they also displace the net-gain rule of § 171.105(b)?"
  assumed := "Yes: gross proceeds (`counted`)."

/-- `s106_g`, `s106_h`. -/
def customerTestAlone : OpenQuestion where
  sections := [(.TX, "171.106"), (.TX, "171.103")]
  question := "Under § 171.106(g) and (h), is a Texas customer enough to make the receipt a Texas \
    receipt, or only necessary besides § 171.103?"
  assumed := "Only necessary (`s106_g`, `s106_h`)."

/-- `apportionedMargin`. -/
def receiptsOfSpecialServices : OpenQuestion where
  sections := [(.TX, "171.106")]
  question := "Do receipts from the services apportioned under § 171.106(b) or (c) stay in the \
    gross receipts fraction of (a) that apportions the rest of the margin?"
  assumed := "Yes (`apportionedMargin`)."

/-- `methodFor`. -/
def companyAndPlan : OpenQuestion where
  sections := [(.TX, "171.106")]
  question := "A management or administration service sold to an employee retirement plan on \
    behalf of a regulated investment company is within both § 171.106(b) and (c). Which fraction \
    applies?"
  assumed := "That of (b) (`methodFor`)."

/-- `s103_a`, goods. -/
def transferOrDestination : OpenQuestion where
  sections := [(.TX, "171.103")]
  question := "Are goods 'delivered or shipped to a buyer in this state' judged by where the buyer \
    takes them, or by where the buyer means to use them?"
  assumed := "Where the buyer takes possession (`s103_a`)."

/-- `s103_a`, services. -/
def whereServicePerformed : OpenQuestion where
  sections := [(.TX, "171.103"), (.TX, "171.106")]
  question := "Is a 'service performed in this state' located where the work is done, or where the \
    customer receives it?"
  assumed := "Where the personnel or equipment doing the work are (`s103_a`)."

/-- `formulaAllowed`. -/
def compactElection : OpenQuestion where
  sections := [(.TX, "171.106")]
  question := "May a taxable entity elect the three-factor formula of the Multistate Tax Compact \
    (ch. 141) instead of the fraction of § 171.106?"
  assumed := "No (`formulaAllowed`)."

theorem renewalsCount_settled : Settled renewalsCount := sorry
theorem schoolAndUniversityLeaseholds_settled : Settled schoolAndUniversityLeaseholds := sorry
theorem grazingSchoolLand_settled : Settled grazingSchoolLand := sorry

def taxSaleTimesRoll_statute : StatuteAnswer taxSaleTimesRoll where
  citation := "Tex. Tax Code § 1.06"
  code := .TX
  sect := "1.06"
  words := "An act is timely if: (1) the last day for the performance of the act is: (A) a Saturday, \
    Sunday, or legal state or national holiday; or (B) in the case of a payment of taxes \
    imposed by a taxing unit, a day on which the office of the collector for the taxing unit \
    is closed; and (2) the act is performed on the next regular business day."
  holding := "Yes. Commencing a suit is an act, and §§ 33.54 and 34.08 are in the same title as § 1.06. \
    When the last day to sue (the day before the anniversary) is a weekend or holiday, suit on \
    the next regular business day is timely."
  changed := false

theorem payerAgainstSubsequentPurchaser_settled : Settled payerAgainstSubsequentPurchaser := sorry
theorem presumptionBeforeTimeRuns_settled : Settled presumptionBeforeTimeRuns := sorry
theorem successorUnderSection33_54_settled : Settled successorUnderSection33_54 := sorry
theorem defectiveRefundClaim_settled : Settled defectiveRefundClaim := sorry
theorem bothBypassRoutes_settled : Settled bothBypassRoutes := sorry
theorem petitionDefect_settled : Settled petitionDefect := sorry
theorem portUsesListed_settled : Settled portUsesListed := sorry
theorem venuePurposeCondition_settled : Settled venuePurposeCondition := sorry
theorem largerDeposit_settled : Settled largerDeposit := sorry
theorem covenantLienInTitle_settled : Settled covenantLienInTitle := sorry
theorem defectiveNoticeWaiver_settled : Settled defectiveNoticeWaiver := sorry
theorem heldClauseReach_settled : Settled heldClauseReach := sorry
theorem netGainInNumerator_settled : Settled netGainInNumerator := sorry
theorem lossesAgainstGains_settled : Settled lossesAgainstGains := sorry
theorem grossProceedsOrNetGain_settled : Settled grossProceedsOrNetGain := sorry
theorem customerTestAlone_settled : Settled customerTestAlone := sorry
theorem receiptsOfSpecialServices_settled : Settled receiptsOfSpecialServices := sorry
theorem companyAndPlan_settled : Settled companyAndPlan := sorry

def transferOrDestination_ruling : Ruling transferOrDestination where
  citation := "NuStar Energy, L.P. v. Hancock, No. 24-0037 (Tex. Mar. 13, 2026)"
  opinion := 11275138
  court := .highest
  words := "The statute unambiguously sources receipts from sales of tangible personal property \
    to Texas if the taxpayer yields possession and control of the goods to a buyer at a location \
    in this state even if the buyer subsequently transports those goods to another jurisdiction \
    for consumption or use."
  holding := "§ 171.103(a)(1) looks to where the buyer takes the goods, not to their ultimate \
    destination."
  changed := false
  currency := "The opinion of 2026 reads the present § 171.103(a)(1)."

def whereServicePerformed_ruling : Ruling whereServicePerformed where
  citation := "Sirius XM Radio, Inc. v. Hegar, 643 S.W.3d 402 (Tex. 2022)"
  opinion := 6327119
  court := .highest
  words := "A “service” is “performed in this state” if the labor for the benefit of another is \
    done in Texas."
  holding := "A service is located where the taxpayer's personnel or equipment physically does the \
    useful work for the customer, not where the customer receives it."
  changed := false
  currency := "§ 171.103(a)(2) has not been amended since the opinion; its last amendment took \
    effect January 1, 2014."

def compactElection_ruling : Ruling compactElection where
  citation := "Graphic Packaging Corp. v. Hegar, 538 S.W.3d 89 (Tex. 2017)"
  opinion := 6107722
  court := .highest
  words := "Section 171.106 continues to provide the exclusive formula for apportioning the \
    franchise tax and, by its terms, precludes the taxpayer from using the Compact’s three-factor \
    formula."
  holding := "The Compact's election is not open for the franchise tax; § 171.106 is the only \
    way to apportion margin."
  changed := false
  currency := "The opinion read § 171.106 for reports of 2008 to 2010. Two later changes added \
    subsection (g) for Internet hosting (H.B. 500, reports due from January 1, 2014) and \
    subsection (h) for broadcasters (effective January 1, 2018). Each is another exception within \
    the section and leaves (a) as the court read it."

end CaseLaw

end TxLaw.Rules.TX.PossessoryInterestsRefundsAndApportionment
