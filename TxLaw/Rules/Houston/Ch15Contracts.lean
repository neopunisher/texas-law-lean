import TxLaw.Rules.Core
import TxLaw.Rules.Houston.Common
import TxLaw.Houston.Gen

/-!
# Houston Code of Ordinances, Chapter 15: contracts (Articles I–IV, VII, VIII, X)

Written from the printed code (Supplement No. 92; Chapter 15 as amended through
Ord. No. 2025-378). The business programs of Articles V, VI, XI and XII are in
`Ch15BusinessPrograms.lean`.

Written out:

* § 15-1 the public policy against contracts with city employees, their firms
  (over one percent), entities indebted to the city, and wage thieves, the
  golf-and-tennis defense to prosecution and the assistance-program exception;
* Article II: the $50,000 line between exempt and nonexempt contracts (§§ 15-17,
  15-21), notice to bidders (§ 15-18), the commission's membership and terms
  (§ 15-19), the 14-day steps of the noncompliance procedure (§ 15-22), and
  council's 30 days (§ 15-24);
* Article III, procurement: the threshold (§ 15-42), the CPO's control above it
  (§ 15-43), the methods (§ 15-44), bids, bid bonds, performance and payment
  bonds and the return of deposits (§ 15-45), best value, RFP and RFQ
  (§§ 15-46 to 15-48), noncompetitive and innovative methods (§§ 15-49, 15-50),
  revenue contracts (§ 15-51), informal procurement above $3,000 (§ 15-52),
  construction bonds (§ 15-53), disclosure of conflicts (§ 15-55), and bid
  splitting (§ 15-57);
* Article IV, wage theft: the definitions (§ 15-61), complaints (§ 15-62), the
  database and its five years (§ 15-63), retaliation (§ 15-64), and the
  five-year license sanction (§ 15-65);
* Article VII, debarment: the four-year look-back, the 14- and 30-day steps,
  the five-year cap and reinstatement at half-time (§§ 15-101 to 15-108,
  15-110);
* Article VIII, indebtedness: debt over $100, owners of ten percent, the
  business-day deadlines and the March 1 expiry (§§ 15-121 to 15-123), and the
  exceptions (§ 15-125);
* Article X, worker classification (§§ 15-151 to 15-157).

Findings, each stated as a theorem:

* **Broken cross-references.** § 15-45(f)(2) describes the performance bond "as
  described in section 15-52"; § 15-52 is informal procurement, and the bond is
  described in § 15-53(b) (`performance_bond_in_15_53`). § 15-102(b) preserves
  "completion of existing subcontracts as provided in section 15-110(b)";
  § 15-110 has no subsection (b) (`no_15_110_b`). § 15-110 bars debarred
  contractors from "certification under articles IV, V, or VI"; Article IV has
  no certification, and Article XII's veteran certification, added in 2025, is
  not named (`debarment_certification_articles`).
* **"Qualifying entity" is never defined.** § 15-1(c) reaches entities indebted
  "to the city or a qualifying entity, as set forth in article VIII"; Article
  VIII speaks only of debts to the city (`qualifying_entity_undefined`).
* **What "threshold" means decides $100,000 exactly.** State law requires
  competitive procurement for "more than $100,000" (Local Government Code
  § 252.021). If the § 15-42 "threshold" is $100,000 itself, a purchase of
  exactly $100,000 is not "less than the threshold" for § 15-52's informal
  procurement, though state law does not require it to be bid
  (`threshold_seam`); it is not left without a method (the city may still bid
  it under §§ 15-44, 15-45(a)), but the informal route is closed. Read as the
  smallest amount that triggers bidding, every amount over $3,000 is informal or
  must be bid (`threshold_no_seam_other_reading`). The same choice decides
  whether § 15-1(c) reaches a $100,000 contract.
* **The license sanction can outlast the database listing, on one reading.**
  § 15-63(b) lists employers convicted up to five years before the article took
  effect, and § 15-63(d) removes them five years after the conviction;
  § 15-65(b) withholds licenses "for a period of five years following the
  employer's inclusion". An employer convicted four years before is listed for
  one year and, read literally, loses licenses for five
  (`sanction_outlasts_listing`). Two readings end it sooner: § 15-65(b) speaks
  of "an employer included in the wage theft database", so it may last only
  while the employer is listed (`sanction_ends_at_removal_other_reading`); and
  it acts only on "the employer's conviction of an offense set forth in section
  1-10(b)(8)", which makes a conviction grounds "for a period of five years
  following the date of such conviction"
  (`sanction_ends_with_conviction_other_reading`;
  `CaseLaw.licenseSanctionEnd`).
* **§ 15-63(c) lets the IG's confirmation alone list an employer**, without the
  30 days' notice of (c)(2), because the two are joined by "or"
  (`listing_without_notice`). (c)(2)'s "the employer named in such complaint"
  has no complaint to refer to in § 15-63.
* **Debarment arithmetic.** A five-year debarment may be petitioned against after
  30 months (`reinstatement_halfway`); the steps of §§ 15-105 run 14 + 30 + 14
  days before council (`debarment_appeal_days`).

Choices, each marked "**A choice:**" where made: days are counted with the
first day left out and the last day in; business days are counted on a
Monday-first week without holidays. A period of years is § 1-2's calendar
years (`plusYears`).

Not modelled: the text of the equal employment opportunity clause (§ 15-17),
which is a contract term; the hearing rules of § 15-23; the CPO's duties and
procedures that compute nothing (§§ 15-43(a), (c), 15-54, 15-56); judgments
("good cause", "best interests of the city", "significant and material") as
Bool inputs. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch15Contracts

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections the chapter applies or defers to: the competitive
purchasing threshold, the award to a responsible bidder, the bond statute,
wage theft, theft of service, professional services, degrees of relationship,
and the offense of splitting purchases. -/
def cites : List (Code × String) :=
  [(.LG, "252.021"), (.LG, "252.043"), (.GV, "2253.021"), (.LA, "61.019"), (.LA, "61.001"),
   (.PE, "31.04"), (.GV, "2254.002"), (.GV, "573.002"), (.LG, "252.062")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["15-1", "15-17", "15-18", "15-19", "15-21", "15-22", "15-24",
   "15-42", "15-43", "15-44", "15-45", "15-46", "15-47", "15-48", "15-49", "15-50",
   "15-51", "15-52", "15-53", "15-55", "15-57",
   "15-61", "15-62", "15-63", "15-64", "15-65",
   "15-101", "15-102", "15-103", "15-104", "15-105", "15-106", "15-107", "15-108", "15-110",
   "15-121", "15-122", "15-123", "15-125",
   "15-151", "15-152", "15-153", "15-154", "15-155", "15-156", "15-157",
   "1-2", "1-10"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## The threshold

Money is in cents (`Cents`, from `TxLaw.Rules`). -/

/-- Local Government Code § 252.021(a): competitive procurement "Before a
municipality may enter into a contract that requires an expenditure of more than
$100,000". -/
def stateRequiresBids (c : Cents) : Bool := 100_000_00 < c

/-- § 15-42 "Threshold means the amount of expenditure that triggers a
requirement for a competitive procurement under state law". Reading A: the
figure the statute names, $100,000. -/
def thresholdA : Cents := 100_000_00

/-- Reading B: the least amount that does trigger it, $100,000.01. -/
def thresholdB : Cents := 100_000_01

/-- § 15-52: "Any purchase exceeding $3,000.00 but less than the threshold may be
made by soliciting quotes from one or more vendors, provided that a city-wide
contract is not available". -/
def informalAllowed (threshold : Cents) (c : Cents) (citywideAvailable : Bool) : Bool :=
  3_000_00 < c && c < threshold && !citywideAvailable

/-- **Finding.** On reading A, $100,000 exactly is not informal under § 15-52,
though state law does not require it to be bid; it goes through a § 15-44
competitive method instead. -/
theorem threshold_seam :
    informalAllowed thresholdA 100_000_00 false = false ∧ stateRequiresBids 100_000_00 = false := by
  decide

/-- On reading B, every amount over $3,000 is informal or must be bid. -/
theorem threshold_no_seam_other_reading (c : Nat) (h : 3_000_00 < c) :
    informalAllowed thresholdB c false = true ∨ stateRequiresBids c = true := by
  unfold informalAllowed thresholdB stateRequiresBids
  by_cases h2 : c < 100_000_01
  · left; simp [h, h2]
  · right
    have h3 : 10000001 ≤ c := Nat.le_of_not_lt h2
    simp only [decide_eq_true_eq]
    exact Nat.lt_of_lt_of_le (by decide) h3

/-- § 15-52's quotes route starts above $3,000. A smaller purchase is not left
without a method: § 15-45(a) competitive bidding for "goods, equipment, and work
services" and § 15-49's sole source and emergency methods state no floor, and
§ 15-44(10) names "Informal procurements for purchases under the threshold". -/
example : informalAllowed thresholdB 3_000_00 false = false := by decide

/-! ## § 15-1: public policy -/

/-- The facts § 15-1 turns on. -/
structure Bidder where
  isCityEmployee : Bool
  /-- largest share, in hundredths of a percent, any city employee owns -/
  employeeOwnershipBp : Nat
  /-- (f) a golf or tennis instructor under a concession contract, outside working hours -/
  golfTennisConcession : Bool
  /-- (g) taking part in a city assistance program as the public does -/
  assistanceProgram : Bool
  indebted : Bool
  wageTheft : Bool

/-- § 15-1(a)–(b): against policy for "any employee of the city to bid on or to
be awarded any contract", and for a firm "in which any employee of the city has
any ownership interest in excess of one percent"; (g): "It is an exception under
this section that an employee ... may participate in a city assistance program".
**A choice:** (f) is only "a defense to prosecution under this section"
(`golfTennisDefense`), so it lifts neither the policy of (a)–(b) nor the
voidness of (e) (`CaseLaw.golfDefenseReach`). -/
def employeeInterestBars (b : Bidder) : Bool :=
  (b.isCityEmployee || 100 < b.employeeOwnershipBp) && !b.assistanceProgram

/-- § 15-1(f): "It is a defense to prosecution under this section that the person
contracting with the city is employed at one of the city's golf or tennis
facilities and has executed a concession contract with the city to teach golf or
tennis lessons at such facilities at times outside the person's regular working
hours." The words are "a defense to prosecution under this section", yet § 15-1
itself creates no offense. -/
def golfTennisDefense (b : Bidder) : Bool := b.golfTennisConcession

/-- A golf instructor's concession has a defense to prosecution and is still
within (a). -/
example : golfTennisDefense ⟨true, 0, true, false, false, false⟩ = true ∧
    employeeInterestBars ⟨true, 0, true, false, false, false⟩ = true := by decide

/-- One percent exactly is not "in excess of one percent". -/
example : employeeInterestBars ⟨false, 100, false, false, false, false⟩ = false ∧
    employeeInterestBars ⟨false, 101, false, false, false, false⟩ = true := by decide

/-- § 15-1(c): against policy to contract, amend or extend where the
expenditure is "equal to or exceeding the amount that requires the taking of
competitive bids under state law", or a right is "valued, in any one year
period" at that amount, "if the proposed contracting entity or any owner thereof
is then indebted to the city or a qualifying entity". (d): wage theft. -/
def indebtednessBars (threshold : Cents) (expenditure yearlyValue : Cents) (b : Bidder) : Bool :=
  (threshold ≤ expenditure || threshold ≤ yearlyValue) && b.indebted

/-- § 15-1(d): against policy to contract with an employer "convicted of wage theft", penalized or adjudicated for it. -/
def wageTheftBars (b : Bidder) : Bool := b.wageTheft

/-- On reading A, § 15-1(c) reaches a $100,000 contract; on reading B it does not. -/
example :
    indebtednessBars thresholdA 100_000_00 0 ⟨false, 0, false, false, true, false⟩ = true ∧
    indebtednessBars thresholdB 100_000_00 0 ⟨false, 0, false, false, true, false⟩ = false := by
  decide

/-- The creditors Article VIII counts debts to (§ 15-122 "Debt": "levied,
imposed or assessed ... by the city"). -/
inductive Creditor where
  | city | qualifyingEntity
  deriving DecidableEq, Repr

/-- Whether Article VIII counts a debt owed to this creditor. -/
def article8Creditor : Creditor → Bool
  | .city => true
  | .qualifyingEntity => false

/-- **Finding.** § 15-1(c)'s "qualifying entity, as set forth in article VIII"
has no counterpart in Article VIII. -/
theorem qualifying_entity_undefined : article8Creditor .qualifyingEntity = false := rfl

/-- § 15-1(e): a contract made in violation of (a) or (b) "shall be null and
void and shall be discontinued". -/
def contractVoid (b : Bidder) : Bool := employeeInterestBars b

/-- § 15-1(g): an employee in an assistance program may not administer it or
decide on it "as it relates to the employee or any of the employee's relatives
within the first, second, or third degree". `degree` 0 is the employee. -/
def assistanceConflict (degree : Nat) (administersOrDecides : Bool) : Bool :=
  administersOrDecides && degree ≤ 3

example : assistanceConflict 0 true = true ∧ assistanceConflict 3 true = true ∧
    assistanceConflict 4 true = false := by decide

/-! ## Article II: anti-discrimination -/

/-- § 15-17: contracts "involving the expenditure of $50,000.00 or more of public
funds ('nonexempt city contracts')" carry the equal employment opportunity
clause; § 15-21(c): "less than $50,000.00 of city funds ('exempt city
contracts')". -/
def nonexempt (c : Cents) : Bool := 50_000_00 ≤ c

/-- § 15-21(c): "less than $50,000.00 of city funds ('exempt city contracts')". -/
def exempt (c : Cents) : Bool := c < 50_000_00

/-- Every amount is exactly one of exempt and nonexempt. -/
theorem exempt_partition (c : Nat) : exempt c = !nonexempt c := by
  unfold exempt nonexempt
  by_cases h : c < 50_000_00
  · have : ¬ 50_000_00 ≤ c := by omega
    simp [h, this]
  · have : 50_000_00 ≤ c := by omega
    simp [h, this]

/-- § 15-18: notices to bidders "must include as a part of the contract
specifications that all bidders will be required to comply". -/
def bidNoticeOk (includesCompliance : Bool) : Bool := includesCompliance

/-- § 15-19(c): "(1) One person from the construction industry; (2) Two persons
from the minority group containing the largest number of minority workers ...;
(3) One person from the minority group containing the second largest number ...;
and (4) One person from the public at large." -/
def commissionSeats : List Nat := [1, 2, 1, 1]

/-- § 15-19(d): initial terms "two ... for a term of two years and three ... for
a term of one year". -/
def initialTerms : List (Nat × Nat) := [(2, 2), (3, 1)]

/-- The seats fill the five members of (a), and so do the initial terms. -/
theorem commission_adds_up :
    commissionSeats.foldl (· + ·) 0 = 5 ∧ (initialTerms.map Prod.fst).foldl (· + ·) 0 = 5 := by
  decide

/-- § 15-22(1): a notice of noncompliance gives "14 days after receipt" to show
cause; (2): failing that, a notice of proposed sanctions; (3): "14 days from
receipt" to answer and ask for a hearing; (5): if none, the contractor "shall be
deemed to have waived the right of a hearing". Days are day numbers. -/
def showCauseOpen (receivedDay day : Nat) : Bool := receivedDay ≤ day && day ≤ receivedDay + 14

/-- § 15-22(3), (5): no answer and hearing request within 14 days of receipt is a waiver. -/
def hearingWaived (receivedDay : Nat) (requestDay : Option Nat) : Bool :=
  match requestDay with
  | some r => receivedDay + 14 < r
  | none => true

/-- From the first notice to a deemed waiver takes at least 28 days after
receipt of the first, if the second is received at once. -/
example : hearingWaived 14 (some 29) = true ∧ hearingWaived 14 (some 28) = false := by decide

/-- § 15-24(a): council "shall review and consider the recommendation of the
commission within 30 days"; (b): its four choices. -/
inductive CouncilChoice where
  | adopt | adoptModified | returnForEvidence | reject
  deriving DecidableEq, Repr

/-- § 15-24(a): council considers the recommendation "within 30 days". -/
def councilTimely (receivedDay decidedDay : Nat) : Bool := decidedDay ≤ receivedDay + 30

/-! ## Article III: procurement -/

/-- § 15-42 "Public private partnership (P3)": private assets or services "for an
extended term in exchange for fixed payments over a term of 20 years or more". -/
def isP3 (termYears : Nat) (fixedPayments : Bool) : Bool := fixedPayments && 20 ≤ termYears

/-- § 15-43(b): "no department director ... shall order the procurement in excess
of the threshold ... other than through the office of or with the approval of the
CPO." -/
def procurementAuthorized (threshold : Cents) (c : Cents) (throughCPO : Bool) : Bool :=
  c ≤ threshold || throughCPO

/-- § 15-44: the methods. -/
inductive Method where
  | competitiveBid | bestValue | rfp | rfq | hybrid | soleSource | emergency
  | interlocal | p3 | innovative | reverseAuction | cooperative | otherByLaw
  | revenueGenerating | alternativeDelivery | informal
  deriving DecidableEq, Repr

/-- § 15-44(10): informal procurements are "for purchases under the threshold". -/
def methodFits (threshold : Cents) (m : Method) (c : Cents) : Bool :=
  match m with
  | .informal => c < threshold
  | _ => true

/-- § 15-45(c): a bid opening may be rescheduled without readvertising if the ITB
gave notice and "the rescheduled date or time may not be earlier than the time or
date identified in the original solicitation", and a letter of clarification
issues; (d): "Late or unsealed bids shall not be read". -/
def rescheduleOk (noticeInItb : Bool) (originalHour newHour : Nat) (clarification : Bool) : Bool :=
  noticeInItb && originalHour ≤ newHour && clarification

/-- § 15-45(d): "Late or unsealed bids shall not be read and shall be returned to the bidder unopened." -/
def bidRead (late sealed : Bool) : Bool := !late && sealed

/-- § 15-45(e)(3): the surety pays "an amount equal to the difference between
the bid of the bidder on whom the bond was written and the bid of the bidder who
is finally awarded the contract ..., up to the penal sum of the bond". -/
def suretyOwes (defaultingBid finalBid penalSum : Cents) : Cents :=
  min (finalBid - defaultingBid) penalSum

example : suretyOwes 900_000_00 950_000_00 90_000_00 = 50_000_00 := by decide
example : suretyOwes 900_000_00 1_000_000_00 90_000_00 = 90_000_00 := by decide

/-- § 15-45(f)(1), (g): "a bid bond or a certified or cashier's check in an amount
equal to ten percent of their bids". -/
def bidSecurityOk (bid security : Cents) : Bool := bid ≤ 10 * security

/-- § 15-45(f): bid documents "for public works projects or for contracts for the
maintenance of public property" require a performance bond (f)(2) and a payment
bond (f)(3) if the contract amount exceeds "the amount set by state law or other
amount stated in the project documents"; Government Code § 2253.021(a): a
performance bond "in excess of $100,000", a payment bond for a municipality "in
excess of $50,000". Exceeding either figure requires the bond: a higher figure
in the documents cannot waive the state statute. Returns (performance,
payment). (f)(4)'s other bonds are not modelled. -/
def bondsRequired (contract : Cents) (publicWorksOrMaintenance : Bool := true)
    (documentsPerformance : Option Cents := none) (documentsPayment : Option Cents := none) :
    Bool × Bool :=
  (publicWorksOrMaintenance && (100_000_00 < contract || documentsPerformance.any (· < contract)),
   publicWorksOrMaintenance && (50_000_00 < contract || documentsPayment.any (· < contract)))

/-- § 15-45(f)(2): "a performance bond in an amount equal to 100 percent of the contract amount". -/
def performanceBondAmount (contract : Cents) : Cents := contract

example : bondsRequired 75_000_00 = (false, true) ∧ bondsRequired 150_000_00 = (true, true) := by
  decide

/-- A $25,000 figure in the project documents reaches a $75,000 contract; a
purchase of goods is outside (f). -/
example : bondsRequired 75_000_00 true (some 25_000_00) = (true, true) ∧
    bondsRequired 150_000_00 false = (false, false) := by decide

/-- Where Article III describes the performance bond. -/
inductive Sec15 where
  | s15_45 | s15_52 | s15_53
  deriving DecidableEq, Repr

/-- The section with "'performance bond' means a valid and enforceable bond":
§ 15-53(b). -/
def describesPerformanceBond : Sec15 → Bool
  | .s15_53 => true
  | _ => false

/-- **Finding.** § 15-45(f)(2) cites § 15-52 for the bond; the description is in
§ 15-53(b). -/
theorem performance_bond_in_15_53 :
    describesPerformanceBond .s15_52 = false ∧ describesPerformanceBond .s15_53 = true := by decide

/-- § 15-45(h): deposits are returned on tabulation "except that the CPO shall
retain any such deposit made by the lowest and second lowest bidders", until a
contract is awarded. `rank` 1 is the lowest bid. -/
def depositRetained (rank : Nat) (awarded : Bool) : Bool := !awarded && rank ≤ 2

/-- § 15-46: in a best value bid "The criteria upon which the outcome will be
determined will be identified in the ITB." § 15-47(a): an RFP states "the scope
of services, the process ..., the criteria ..., and a list of submission
requirements". -/
def bestValueOk (criteriaInItb : Bool) : Bool := criteriaInItb

/-- § 15-47(a): the RFP "shall, at a minimum, clearly state" these four things. -/
def rfpDocumentOk (scope process criteria submissions : Bool) : Bool :=
  scope && process && criteria && submissions

/-- § 15-48(b): for architects, engineers and land surveyors, "Price shall not be
considered in such selection" (Government Code § 2254.004). -/
inductive Profession where
  | architect | engineer | landSurveyor | other
  deriving DecidableEq, Repr

/-- § 15-48(b): "Price shall not be considered in such selection" for these professions. -/
def priceMayBeConsidered : Profession → Bool
  | .architect | .engineer | .landSurveyor => false
  | .other => true

/-- § 15-49(2): emergency grounds; "Any emergency purchases made in excess of the
threshold shall be submitted to city council for approval as soon as
practicable." -/
def emergencyGround (health repairs disruption records bestInterest : Bool) : Bool :=
  health || repairs || disruption || records || bestInterest

/-- § 15-49(2): emergency purchases "in excess of the threshold shall be submitted to city council". -/
def emergencyNeedsCouncil (threshold : Cents) (c : Cents) : Bool := threshold < c

/-- § 15-49(1): sole source only if "such supplies ... can only be obtained from
a single source". -/
def soleSourceOk (sources : Nat) : Bool := sources == 1

/-- § 15-50: an innovative method needs the CPO's "determination that such
process is competitive and in the best interest of the city"; (2) a P3 is chosen
by "a competitive process". -/
def innovativeOk (competitive bestInterest : Bool) : Bool := competitive && bestInterest

/-- § 15-51: "The CPO shall be informed prior to or at the commencement of the
negotiation of all revenue generating contracts." Day numbers. -/
def revenueContractInformed (informedDay negotiationStart : Nat) : Bool := informedDay ≤ negotiationStart

/-- § 15-53(b): for construction "in excess of the amount set in state law or
other amount set forth in the project documents" the vendor furnishes a
performance bond, by an authorized corporate surety, payable to the city,
conditioned on faithful performance, meeting the bid package, with evidence of
the agent's authority. -/
def performanceBondValid (surety payableToCity faithful special agentAuthority : Bool) : Bool :=
  surety && payableToCity && faithful && special && agentAuthority

/-- § 15-55: "Anyone involved in procurement is required to disclose any conflict
or appearance of conflict before participating". -/
def conflictDisclosedInTime (conflict : Bool) (disclosedBeforeParticipating : Bool) : Bool :=
  !conflict || disclosedBeforeParticipating

/-- § 15-57(2): "In accordance with state law, it shall be unlawful to split
purchases for the purpose of avoiding a procurement process. The appropriate
process shall be determined based on the entirety of the scope". **A choice:** any
"procurement process", at any amount; "In accordance with state law" could instead
confine the ban to what Local Government Code § 252.062(a) punishes, purchases
made "to avoid the competitive bidding requirements of Section 252.021"
(`CaseLaw.splitReach`). -/
def splitViolation (parts : List Cents) (purposeToAvoid : Bool) : Bool :=
  purposeToAvoid && 2 ≤ parts.length

/-- § 15-57(2): "The appropriate process shall be determined based on the entirety
of the scope": the amount that picks the process. -/
def scopeAmount (parts : List Cents) : Cents := parts.foldl (· + ·) 0

/-- § 15-57(2): "Public officials and employees shall not segregate components of
a project to avoid a procurement or approval process." -/
def segregationBarred (officialOrEmployee segregates avoidsProcurement avoidsApproval : Bool) :
    Bool :=
  officialOrEmployee && segregates && (avoidsProcurement || avoidsApproval)

/-- Three $40,000 orders split from one $120,000 need; and four $2,500 orders
split from a $10,000 need to stay out of § 15-52's quotes. -/
example : splitViolation [40_000_00, 40_000_00, 40_000_00] true = true ∧
    splitViolation [2_500_00, 2_500_00, 2_500_00, 2_500_00] true = true ∧
    scopeAmount [2_500_00, 2_500_00, 2_500_00, 2_500_00] = 10_000_00 ∧
    splitViolation [10_000_00] true = false := by decide

/-- Segregating a project to get round an approval is enough. -/
example : segregationBarred true true false true = true ∧
    segregationBarred true true false false = false := by decide

/-! ## Article IV: wage theft -/

/-- § 15-61 "Wage theft": with "intent to avoid payment of any wages for a
service that the employer knows is provided only for compensation, intentionally
or knowingly secures the performance of the service by agreeing to provide
compensation and, after the service is rendered, fails to make payment after
receiving notice demanding payment. In no event shall wage theft be interpreted
to include a dispute over wage rates." -/
structure WageFacts where
  intentToAvoid : Bool
  knowsForCompensation : Bool
  securedByAgreeing : Bool
  serviceRendered : Bool
  noticeDemanding : Bool
  unpaid : Bool
  rateDispute : Bool

/-- § 15-61 "Wage theft": every element present and no dispute over wage rates. -/
def isWageTheft (w : WageFacts) : Bool :=
  w.intentToAvoid && w.knowsForCompensation && w.securedByAgreeing && w.serviceRendered &&
  w.noticeDemanding && w.unpaid && !w.rateDispute

/-- § 15-61 "Employee" leaves out "a person related to the employer or the
employer's spouse within the first or second degree". -/
def countsAsEmployee (relativeDegree : Option Nat) (independentContractor : Bool) : Bool :=
  !independentContractor &&
  match relativeDegree with
  | some d => 2 < d
  | none => true

/-- § 15-62(b): a complaint is dismissed if it does not allege wage theft "as
defined", or "if no city contract is involved", and then "No record shall be
maintained"; (g): unresolved, the complainant goes to the commission "unless the
same claim is then on file with that agency". -/
inductive Outcome where
  | dismissed | dismissedAndReferred | notInvestigated | investigated
  deriving DecidableEq, Repr

/-- § 15-62(b)–(c): what the IG does with a complaint at intake. A complaint with
no city contract is dismissed "and the complainant referred to the commission",
whatever else is wrong with it; (c) investigates only "If the IG is satisfied
that a complaint alleges sufficient facts to support further inquiry", and says
nothing of the rest (`notInvestigated`). -/
def screenComplaint (allegesWageTheft cityContract : Bool) (sufficientFacts : Bool := true) :
    Outcome :=
  if !cityContract then .dismissedAndReferred
  else if !allegesWageTheft then .dismissed
  else if !sufficientFacts then .notInvestigated
  else .investigated

example : screenComplaint false false = .dismissedAndReferred ∧
    screenComplaint false true = .dismissed ∧ screenComplaint true true false = .notInvestigated ∧
    screenComplaint true true = .investigated := by decide

/-- § 15-63(b): "any conviction ... within the five year period preceding the
effective date of this article or at any time thereafter shall be cause for
inclusion"; administrative penalties and civil adjudications before that date
are not. (d): removed "if more than five years has elapsed since" the most
recent. § 1-2 "Year, month": calendar years. -/
def convictionCounts (effective conviction : Day) : Bool := effective ≤ plusYears conviction 5

/-- § 15-63(d): removed "if more than five years has elapsed since the date of the employer's most recent conviction, adjudication, or assessment". -/
def stillListed (lastEvent today : Day) : Bool := today ≤ plusYears lastEvent 5

/-- Exactly five years is not "more than five years". -/
example : stillListed (date 2021 1 15) (date 2026 1 15) = true ∧
    stillListed (date 2021 1 15) (date 2026 1 16) = false := by decide

/-- § 15-63(c): "No employer shall be included ... unless: (1) The finance
director has received confirmation from the Inspector General ...; or (2) The
employer ... has received 30 days' written notice ... and has failed to
demonstrate that the criteria ... have not been met." -/
def mayList (igConfirmed : Bool) (noticeDays : Nat) (failedToRebut : Bool) : Bool :=
  igConfirmed || (30 ≤ noticeDays && failedToRebut)

/-- **Finding.** Confirmation alone suffices; no notice is needed. -/
theorem listing_without_notice : mayList true 0 false = true := rfl

/-- § 15-64(a): retaliation is "action to discharge from employment, discipline
or otherwise punish an employee for filing a wage theft complaint in good
faith"; (b): no department acts "based solely on the filing". -/
def retaliation (goodFaithComplaint punished becauseOfComplaint : Bool) : Bool :=
  goodFaithComplaint && punished && becauseOfComplaint

/-- § 15-65(b): licenses are refused or revoked "for a period of five years
following the employer's inclusion in the wage theft database", "provided such
action is based upon the employer's conviction of an offense set forth in section
1-10(b)(8)". Calendar years (§ 1-2); the fifth anniversary is the last day.
**A choice:** the five years run from inclusion alone, although § 1-10(b)(8)
makes such a conviction grounds "for a period of five years following the date
of such conviction" (`licenseBarredWhileGrounds`). -/
def licenseBarred (included today : Day) (basedOnConviction : Bool) : Bool :=
  basedOnConviction && included ≤ today && today ≤ plusYears included 5

example : licenseBarred (date 2021 1 15) (date 2026 1 15) true = true ∧
    licenseBarred (date 2021 1 15) (date 2026 1 16) true = false := by decide

/-- **Finding.** Convicted four years before the article took effect, listed when
it took effect: removed from the database one year later, but still barred from
licenses. -/
theorem sanction_outlasts_listing :
    convictionCounts (date 2014 1 15) (date 2010 1 15) = true ∧
      stillListed (date 2010 1 15) (date 2016 1 15) = false ∧
      licenseBarred (date 2014 1 15) (date 2016 1 15) true = true := by
  decide

/-- The other reading of § 15-65(b): the sanction reaches only "an employer
included in the wage theft database", so it lasts while the employer is listed. -/
def licenseBarredWhileListed (conviction included today : Day) (basedOnConviction : Bool) :
    Bool :=
  licenseBarred included today basedOnConviction && stillListed conviction today

/-- On that reading the same employer's sanction ends with the listing. -/
theorem sanction_ends_at_removal_other_reading :
    licenseBarredWhileListed (date 2010 1 15) (date 2014 1 15) (date 2016 1 15) true = false ∧
    licenseBarredWhileListed (date 2010 1 15) (date 2014 1 15) (date 2015 1 15) true = true := by
  decide

/-- The reading that applies § 1-10(b)(8)'s limit to the action § 15-65(b) takes:
the conviction is grounds only "for a period of five years following the date of
such conviction", whatever later adjudication keeps the employer listed. -/
def licenseBarredWhileGrounds (conviction included today : Day) (basedOnConviction : Bool) :
    Bool :=
  licenseBarred included today basedOnConviction && today ≤ plusYears conviction 5

/-- On that reading the sanction ends five years after the conviction, even if a
later adjudication keeps the employer listed. -/
theorem sanction_ends_with_conviction_other_reading :
    licenseBarredWhileGrounds (date 2010 1 15) (date 2014 1 15) (date 2016 1 15) true = false ∧
    licenseBarredWhileGrounds (date 2010 1 15) (date 2014 1 15) (date 2015 1 15) true = true ∧
    stillListed (date 2014 6 1) (date 2016 1 15) = true := by
  decide

/-! ## Article VII: debarment -/

/-- § 15-103: the grounds, for acts "in the four-year period preceding referral". -/
inductive Wrong where
  /-- (1) a significant and material breach, without good cause -/
  | breach
  /-- (2) knowingly using a debarred contractor as a subcontractor -/
  | usedDebarred
  /-- (3) a conviction or civil adjudication showing a lack of business integrity -/
  | integrity
  /-- (4) other conduct showing inability to complete contracts responsibly -/
  | other
  deriving DecidableEq, Repr

/-- § 15-101 "Wrongful conduct means any of the types of conduct or offenses
listed in section 15-103(1)— (4)"; § 15-103: "committed ... in the four-year
period preceding referral". Calendar years (§ 1-2). -/
def debarrable (act referral : Day) : Bool := act ≤ referral && referral ≤ plusYears act 4

/-- Four calendar years, with their leap day, are within the period. -/
example : debarrable (date 2022 12 23) (date 2026 12 23) = true ∧
    debarrable (date 2022 12 22) (date 2026 12 23) = false := by decide

/-- § 15-102: a debarred contractor is not eligible for award, is not a
responsible bidder, and may not serve as subcontractor or supplier; but
"Unless otherwise determined by the CPO, this provision shall not be construed
to preclude completion of existing subcontracts". Completion is allowed by
default; the CPO may preclude it. -/
def mayServe (debarred existingSubcontract cpoPrecludes : Bool) : Bool :=
  !debarred || (existingSubcontract && !cpoPrecludes)

/-- Without any CPO determination, a debarred subcontractor finishes its existing subcontract. -/
example : mayServe true true false = true ∧ mayServe true false false = false := by decide

/-- The subsections § 15-110 has. -/
def subsections15_110 : List Char := []

/-- **Finding.** § 15-102(b) cites "section 15-110(b)"; § 15-110 is a single
paragraph. -/
theorem no_15_110_b : 'b' ∉ subsections15_110 := by decide

/-- § 15-104(c): the CPO's three choices; (d): "A contractor's failure to make a
timely request for a hearing renders the CPO's decision final." -/
inductive CpoChoice where
  | affirmOrDeny | returnForInvestigation | referToCommission
  deriving DecidableEq, Repr

/-- § 15-105(a): appeal to the commission "not later than 14 days after the date
of the debarment decision"; (b): hearing "within 30 days after the date it
receives a valid notice"; (d): to council "not later than 14 days after the date
of the decision of the commission". Unlike `Common.withinDays`, bare day
numbers, no Sunday extension, and an act before `fromDay` does not count. -/
def withinNatDays (n fromDay toDay : Nat) : Bool := fromDay ≤ toDay && toDay ≤ fromDay + n

/-- The longest run of the steps, if each party uses all its days and the
commission decides at its hearing. -/
theorem debarment_appeal_days : 14 + 30 + 14 = 58 ∧ withinNatDays 14 0 14 = true ∧
    withinNatDays 14 0 15 = false := by decide

/-- § 15-106(a): council's four choices. -/
inductive CouncilDebarment where
  | affirm | affirmModifiedPeriod | returnToCpo | overturn
  deriving DecidableEq, Repr

/-- § 15-107(a): "in no case shall the period exceed five years"; (b): a petition
for reinstatement "after one-half the period of debarment has passed". Months. -/
def debarmentPeriodOk (months : Nat) : Bool := months ≤ 60

/-- § 15-107(b): a petition "after one-half the period of debarment has passed". -/
def mayPetition (periodMonths elapsedMonths : Nat) : Bool := periodMonths ≤ 2 * elapsedMonths

/-- A five-year debarment may be petitioned against after 30 months. -/
theorem reinstatement_halfway : mayPetition 60 30 = true ∧ mayPetition 60 29 = false := by decide

/-- § 15-108(a): debarment "constitutes a finding under section 252.043(a) ...
that the contractor is not responsible and operates as the city's rejection of
any bid submitted ... during the debarment period". -/
def bidConsidered (debarredNow : Bool) : Bool := !debarredNow

/-- The articles of Chapter 15 that certify businesses. -/
def certifyingArticles : List Nat := [5, 6, 12]

/-- § 15-110: "A debarred contractor is not eligible for certification under
articles IV, V, or VI". -/
def articlesNamed15_110 : List Nat := [4, 5, 6]

/-- **Finding.** § 15-110 names Article IV, which certifies no one, and omits
Article XII. -/
theorem debarment_certification_articles :
    4 ∈ articlesNamed15_110 ∧ 4 ∉ certifyingArticles ∧
    12 ∈ certifyingArticles ∧ 12 ∉ articlesNamed15_110 := by decide

/-! ## Article VIII: indebtedness to the city -/

/-- § 15-122 "Debt means any delinquent sum of money in an amount greater than
$100.00 ... by the city for ad valorem taxes on real or personal property located
within the boundaries of the city"; "Indebted" excludes "a debtor who remains
current on all obligations of an installment agreement"; "Owner" is one who
"owns ten percent or more", or an officer of a non-profit. Shares in hundredths
of a percent. -/
def isDebt (c : Cents) (delinquent adValoremTaxOnCityProperty : Bool) : Bool :=
  adValoremTaxOnCityProperty && delinquent && 100_00 < c

/-- § 15-122 "Indebted": owing a delinquent debt, unless current on an installment agreement. -/
def indebted (c : Cents) (delinquent currentOnInstallments adValoremTaxOnCityProperty : Bool) :
    Bool :=
  isDebt c delinquent adValoremTaxOnCityProperty && !currentOnInstallments

/-- § 15-122 "Owner": one who "owns ten percent or more", or an officer of a non-profit (shares in hundredths of a percent). -/
def isOwner (shareBp : Nat) (nonprofitOfficer : Bool) : Bool := nonprofitOfficer || 1_000 ≤ shareBp

/-- A delinquent $500 water bill or fine is not a "Debt". -/
example : indebted 100_00 true false true = false ∧ indebted 100_01 true false true = true ∧
    indebted 500_00 true false false = false := by decide

/-- § 15-121(a): no contract within § 15-1(c) with an indebted entity, "Except as
provided in section 15-125 ... or subsection (b)"; no amendment or extension if
indebted since inception "unless such indebtedness is fully paid prior to any
council action". -/
def mayLet (within15_1c indebtedNow excepted : Bool) : Bool :=
  !within15_1c || !indebtedNow || excepted

/-- § 15-121(a): no amendment or extension if indebted since inception "unless such indebtedness is fully paid prior to any council action". -/
def mayAmend (becameIndebted paidBeforeCouncil excepted : Bool) : Bool :=
  !becameIndebted || paidBeforeCouncil || excepted

/-- § 15-123(e): the certificate "will be deemed to have been received by the
contracting entity within three business days after its deposit in the U.S.
mail". Monday to Friday; holidays are not skipped. -/
def deemedReceived (mailedDay : Day) : Day := plusBusinessDays noHolidays mailedDay 3

/-- Mailed on Thursday, March 5, 2026: deemed received Tuesday, March 10. -/
example : deemedReceived (date 2026 3 5) = date 2026 3 10 := by decide

/-- § 15-123(f): if the controller does not certify "within ten business days
from receipt of an ownership information form, the affected contracting entity
and all owners thereof will be deemed not to be indebted". -/
def deemedNotIndebted (formDay : Day) (certifiedDay : Option Day) : Bool :=
  match certifiedDay with
  | some c => plusBusinessDays noHolidays formDay 10 < c
  | none => true

/-- Form received Monday, March 2, 2026: the tenth business day is the Monday two
weeks later, March 16. -/
example : plusBusinessDays noHolidays (date 2026 3 2) 10 = date 2026 3 16 ∧
    deemedNotIndebted (date 2026 3 2) (some (date 2026 3 16)) = false ∧
    deemedNotIndebted (date 2026 3 2) (some (date 2026 3 17)) = true := by decide

/-- § 15-123(g): a certificate is "valid only until the first of March next
following its date of issue". A date as (year, month, day). **A choice:**
"until" excludes March 1 itself (the next sentence's "after the first of
March" could be read to keep March 1 in). -/
def certificateValidOn (issued day : Nat × Nat × Nat) : Bool :=
  let (iy, im, _) := issued
  let expiryYear := if im < 3 then iy else iy + 1
  let (y, m, _) := day
  le issued day && (y < expiryYear || (y = expiryYear && m < 3))
where
  le (a b : Nat × Nat × Nat) : Bool := a.1 < b.1 || (a.1 = b.1 && (a.2.1 < b.2.1 ||
    (a.2.1 = b.2.1 && a.2.2 ≤ b.2.2)))

/-- Issued in February, a certificate lasts weeks; issued in March, almost a year. -/
example : certificateValidOn (2026, 2, 27) (2026, 3, 1) = false ∧
    certificateValidOn (2026, 3, 1) (2027, 2, 28) = true := by decide

/-- § 15-125(a): the ten exceptions; (b): council may waive "as to other matters". -/
inductive Exception where
  | emergency | soleSource | insignificantDebt | pendingBankruptcy | dischargedInBankruptcy
  | membership | condemnation | propertyAcquisition | insurance | banking | councilWaiver
  deriving DecidableEq, Repr

/-- § 15-125(a)(8): property acquisitions and leases are excepted, "excluding any
lease of city-owned property below fair market rental". -/
def exceptionApplies (e : Exception) (leaseOfCityPropertyBelowMarket : Bool) : Bool :=
  match e with
  | .propertyAcquisition => !leaseOfCityPropertyBelowMarket
  | _ => true

/-! ## Article X: contractor employee classification -/

/-- § 15-151(c): "Contractors awarded contracts for professional services, as
defined in § 2254.002 of the Texas Government Code, are excluded". -/
def articleXApplies (professionalServices : Bool) : Bool := !professionalServices

/-- § 15-152 "Independent contractor": one whose contractor "has the right to
control or direct only the result of the work and not the means and methods",
or whom the IRS has so determined. -/
def isIndependentContractor (controlsOnlyResult irsDetermined : Bool) : Bool :=
  controlsOnlyResult || irsDetermined

/-- § 15-153: the list of workers, a 1099-Misc for each independent contractor,
each written contract, and an SS-8 filing, each "upon request of the city" (the
list too: (a) "and produce a copy of the list upon request of the city");
§ 15-154: "It is unlawful for a contractor to fail to maintain, fail to produce
or fail to submit" them. -/
def recordsViolation (applies requested : Bool)
    (listKept producedList produced1099 producedContracts filedSS8 : Bool) : Bool :=
  applies && (!listKept ||
    (requested && (!producedList || !produced1099 || !producedContracts || !filedSS8)))

/-- A list kept but withheld from the city is a violation. -/
example : recordsViolation true true true false true true true = true ∧
    recordsViolation true true true true true true true = false := by decide

/-- § 15-155: a worker "who is not classified as an independent contractor on the
list ..., and who has not been provided a 1099-Misc. form ..., and with whom a
written contract ... does not exist, is presumed to be an employee". -/
def presumedEmployee (listedAsIC got1099 writtenContract : Bool) : Bool :=
  !listedAsIC && !got1099 && !writtenContract

/-- Any one of the three defeats the presumption. -/
theorem presumption_needs_all_three (a b c : Bool) :
    presumedEmployee a b c = true ↔ (a = false ∧ b = false ∧ c = false) := by
  cases a <;> cases b <;> cases c <;> decide

/-- § 15-156: failure to comply "constitutes grounds for debarment"; § 15-157: "a
misdemeanor criminal offense ... punishable pursuant to section 1-6", which is
"a fine of not exceeding $500.00" with "Each day ... a separate offense":
`Common.generalMaxFine`. The highest fine for a violation of three days. -/
example : generalMaxFine 3 = dollars 1_500 := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def thresholdFigure : OpenQuestion where
  sections := [(.LG, "252.021")]
  question := "Houston Code §§ 15-1(c), 15-42, 15-52: is the 'threshold' ('the amount of \
    expenditure that triggers a requirement for a competitive procurement') the $100,000 named \
    in Local Government Code § 252.021(a), or the least amount over it?"
  assumed := "Both are modelled (`thresholdA`, `thresholdB`); `threshold_seam` shows that on \
    the first, $100,000 exactly may not be bought informally though state law does not require bids."

def qualifyingEntity : OpenQuestion where
  sections := [(.LG, "252.021")]
  question := "Houston Code § 15-1(c): who is a 'qualifying entity, as set forth in article \
    VIII', when Article VIII defines no such entity?"
  assumed := "No one; only debts to the city count (`article8Creditor`)."

def licenseSanctionEnd : OpenQuestion where
  sections := [(.LA, "61.019")]
  question := "Houston Code §§ 15-65(b), 1-10(b)(8): does the license sanction run five \
    years from the employer's inclusion in the wage theft database, or end five years \
    after the conviction, or when the employer is removed from the database?"
  assumed := "Five years from inclusion (`licenseBarred`); the others are \
    `licenseBarredWhileGrounds` and `licenseBarredWhileListed`."

def golfDefenseReach : OpenQuestion where
  sections := [(.LG, "252.021")]
  question := "Houston Code § 15-1(e)-(f): is a golf or tennis instructor's concession \
    contract outside the policy of subsection (a) and so not void, or does (f) give only \
    'a defense to prosecution'?"
  assumed := "A defense to prosecution only (`golfTennisDefense`)."

def splitReach : OpenQuestion where
  sections := [(.LG, "252.062")]
  question := "Houston Code § 15-57(2): does 'In accordance with state law' confine the ban on \
    splitting purchases to avoiding state competitive bidding (Local Government Code \
    § 252.062(a)), or does it reach any 'procurement process' at any amount?"
  assumed := "Any procurement process, at any amount (`splitViolation`)."

theorem splitReach_settled : Settled splitReach := sorry
theorem licenseSanctionEnd_settled : Settled licenseSanctionEnd := sorry
theorem golfDefenseReach_settled : Settled golfDefenseReach := sorry
theorem thresholdFigure_settled : Settled thresholdFigure := sorry
theorem qualifyingEntity_settled : Settled qualifyingEntity := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch15Contracts
