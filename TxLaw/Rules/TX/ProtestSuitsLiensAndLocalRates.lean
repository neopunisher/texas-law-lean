import TxLaw.Rules.Core
import TxLaw.Rules.TX.FranchiseLiabilityAndRefunds
import TxLaw.Rules.TX.RollCorrectionAndJudicialReview

/-!
# Tax Code §§ 26.07, 32.06, 112.051 and 321.203: tax rate elections, transfer of a tax lien, protest payment suits, and where a sale is consummated

Written from the official text as downloaded (current through the 89th
Legislature, 2025): the facts asked about, the text clause by clause, what follows.
Only the current text is read; earlier versions are not modelled.

**§ 26.07.** Modelled: (a)–(g), with "special taxing unit" and "de minimis
rate" from § 26.012(19) and (8-a). In (f) only whether corrected bills are owed
is asked, not the explanation that goes with them.

**§ 32.06.** Modelled: (a)(2), (a-1), (a-2), (a-3), (a-5), (a-6), (a-7), (a-8),
(b), (b-1), (d), (d-1), (e), (e-1), (e-2), (f), (f-1), (f-3), (f-4), (g), (h),
(i), (j), (k), (k-1), (l). (f-2) is structural: the redemption definitions take no
payoff notice. Left out: (a)(1), which only borrows a definition; (a-4) and (a-9),
rulemaking by the Finance Commission; (c), which sends the manner of foreclosure
to the law for tax liens; (c-1), repealed; in (b), the collector's seal or
notarized signature and the account field for the transfer date; in (f-3), how
far federal privacy law lets payoff information be given and what Property Code
§ 12.017 puts in a payoff statement; § 32.065 (the contract between owner and
transferee).

**§ 112.051**, with the suit it leads to. Modelled: § 112.051(a)–(d); § 112.052(a)–(c);
§ 112.053(a)–(c) and (e). The time to pay under protest is the refund claim period
of § 111.104(c)(3), taken from `TX.FranchiseLiabilityAndRefunds`. Left out:
§ 112.052(d) (records, § 111.0041); § 112.053(d) (who represents the comptroller);
§§ 112.054–112.060 (trial, class actions, later protest payments, the money).
An earlier § 112.052(b), quoted in opinions, had an exception for franchise tax
report extensions; the current text has none.

**§ 321.203.** Modelled: (a)–(k), (m), (n) ((l) is repealed), with "place of
business of the retailer" from § 321.002(a)(3). Left out: use tax (§§ 321.204–
321.205), county tax (§ 323.203), direct payment permits, and the Comptroller's
rule, 34 Tex. Admin. Code § 3.334, which says more about where an order is
"received".

Terms the text leaves undefined are findings: "established", "significant business
services", "reasonable" fees and closing costs, which voter-approval and
no-new-revenue rates a unit has (§§ 26.04, 26.041, 26.042). Also not modelled: the
petition election of § 26.075, and the codes that apply § 26.07 to a district of
their own. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.TX.ProtestSuitsLiensAndLocalRates

open TxLaw.Rules.TX.FranchiseLiabilityAndRefunds (Period s104_c_3 extend)
open TxLaw.Rules.TX.RollCorrectionAndJudicialReview (lastDay)

/-! ## 1. § 26.07: election to approve a tax rate -/

/-- A tax rate, in millionths of a dollar per $100 of taxable value: 2.5 cents
is `25_000`. -/
abbrev Rate := Nat

inductive UnitKind where
  | schoolDistrict
  | municipality (population : Nat)
  | juniorCollegeDistrict
  | hospitalDistrict
  /-- A county or any other taxing unit. -/
  | other
  deriving DecidableEq, Repr

structure TaxingUnit where
  kind : UnitKind
  /-- "the maintenance and operations tax rate proposed for the current tax year" -/
  proposedMO : Rate
  deriving DecidableEq, Repr

structure Rates where
  adopted : Rate
  voterApproval : Rate
  /-- "no-new-revenue maintenance and operations rate" -/
  noNewRevenueMO : Rate
  /-- "current debt rate" -/
  currentDebt : Rate
  /-- "current total value", in whole dollars. -/
  totalValue : Nat
  /-- The rate for the preceding tax year. -/
  previousYear : Rate := 0
  deriving DecidableEq, Repr

/-- (a): "a taxing unit other than a school district". -/
def s07_a (u : TaxingUnit) : Bool := u.kind != .schoolDistrict

/-- § 26.012(19): "(A) a taxing unit, other than a school district, for which the
maintenance and operations tax rate proposed for the current tax year is 2.5
cents or less per $100 of taxable value; (B) a junior college district; or (C) a
hospital district." -/
def specialTaxingUnit (u : TaxingUnit) : Bool :=
  s07_a u && (decide (u.proposedMO ≤ 25_000) || u.kind == .juniorCollegeDistrict
    || u.kind == .hospitalDistrict)

/-- § 26.012(8-a): the adopted rate "exceeds" the de minimis rate, the sum of the
no-new-revenue maintenance and operations rate, "the rate that, when applied to a
taxing unit's current total value, will impose an amount of taxes equal to
$500,000", and the current debt rate. Compared by multiplying through by the
value, so nothing is rounded: $500,000 in these units is 500,000 × 10^8. -/
def exceedsDeMinimis (r : Rates) : Bool :=
  decide ((r.noNewRevenueMO + r.currentDebt) * r.totalValue + 500_000 * 100_000_000
    < r.adopted * r.totalValue)

/-- (b), first part: "a special taxing unit or a municipality with a population of
30,000 or more adopts a tax rate that exceeds the taxing unit's voter-approval
tax rate". -/
def s07_b_first (u : TaxingUnit) (r : Rates) : Bool :=
  (specialTaxingUnit u || match u.kind with | .municipality p => decide (30_000 ≤ p) | _ => false)
    && decide (r.voterApproval < r.adopted)

/-- (b), second part: "a taxing unit other than a special taxing unit or a
municipality with a population of less than 30,000 regardless of whether it is a
special taxing unit adopts a tax rate that exceeds the greater of the taxing
unit's voter-approval tax rate or de minimis rate". -/
def s07_b_second (u : TaxingUnit) (r : Rates) : Bool :=
  (!specialTaxingUnit u || match u.kind with | .municipality p => decide (p < 30_000) | _ => false)
    && decide (r.voterApproval < r.adopted) && exceedsDeMinimis r

/-- A municipality of under 30,000 that is also a special taxing unit: both parts
of (b) name it. -/
def smallSpecialCity (u : TaxingUnit) : Bool :=
  specialTaxingUnit u && match u.kind with | .municipality p => decide (p < 30_000) | _ => false

/-- A city of 30,000 or more that is not a special taxing unit: the first part of
(b) names it by its population, and it is also "a taxing unit other than a
special taxing unit", which the second part names. -/
def largeOrdinaryCity (u : TaxingUnit) : Bool :=
  !specialTaxingUnit u && match u.kind with | .municipality p => decide (30_000 ≤ p) | _ => false

/-- (b): must the voters "determine whether to approve the adopted tax rate"?
**A choice:** for a special taxing unit that is a city of under 30,000, the words
"regardless of whether it is a special taxing unit" put it under the second part
only, so the de minimis rate shields it (`CaseLaw.smallSpecialCity`).
**A choice:** for a city of 30,000 or more that is not a special taxing unit, the
first part, which names it by its population, governs, so a rate above the
voter-approval rate calls for an election whatever the de minimis rate
(`CaseLaw.largeOrdinaryCity`). -/
def s07_b (u : TaxingUnit) (r : Rates) : Bool :=
  s07_a u && if smallSpecialCity u then s07_b_second u r else s07_b_first u r || s07_b_second u r

/-- The other reading of (b): an election if either part is met as written. -/
def s07_b_either (u : TaxingUnit) (r : Rates) : Bool :=
  s07_a u && (s07_b_first u r || s07_b_second u r)

/-- (c): "the uniform election date prescribed by Section 41.001, Election Code,
that occurs in November of the applicable tax year": § 41.001(a)(3), "the first
Tuesday after the first Monday in November". -/
def s07_c_electionDay (taxYear : Nat) : Day :=
  let first := date taxYear 11 1
  first.plus ((7 - first.weekday) % 7 + 1)

/-- (c): the order "may not be issued later than the 71st day before the date of
the election". § 1.06: when that day is a weekend or legal holiday, the next
regular business day. **A choice:** § 1.06 reaches a day counted back from the
election (`CaseLaw.orderDayOnHoliday`). -/
def s07_c_orderTimely (holiday : Holidays) (election ordered : Day) : Bool :=
  decide (ordered ≤ lastDay holiday (election.minus 71))

/-- (c): what the ballot shows of the prescribed proposition. -/
structure Ballot where
  adopted : Rate
  higherBy : Rate
  lastYear : Rate
  /-- "(name of taxing unit)", in each place the form calls for it. -/
  namesTaxingUnit : Bool
  /-- "for the purpose of (description of purpose of increase)" -/
  describesPurpose : Bool
  /-- "prepared to permit voting for or against the proposition" -/
  forOrAgainst : Bool
  deriving DecidableEq, Repr

/-- (c): the ballots are "prepared to permit voting for or against the
proposition" in the prescribed words, which name the unit and describe the
"purpose of increase"; and "The ballot proposition must include the adopted tax
rate, the difference between the adopted tax rate and the voter-approval tax
rate, and the taxing unit's tax rate for the preceding tax year". -/
def s07_c_ballot (r : Rates) (b : Ballot) : Bool :=
  b.adopted == r.adopted && b.higherBy == r.adopted - r.voterApproval && b.lastYear == r.previousYear
    && b.namesTaxingUnit && b.describesPurpose && b.forOrAgainst

structure Votes where
  inFavor : Nat
  against : Nat
  deriving DecidableEq, Repr

/-- (d): "a majority of the votes cast in the election favor the proposition". -/
def s07_d_approved (v : Votes) : Bool := decide (v.inFavor + v.against < 2 * v.inFavor)

/-- (d)–(e): the rate for the current year: the adopted rate if approved;
otherwise "the taxing unit's voter-approval tax rate". Where (b) calls for no
election the adopted rate stands (§ 26.075 aside). -/
def s07_e_rate (u : TaxingUnit) (r : Rates) (v : Votes) : Rate :=
  if s07_b u r && !s07_d_approved v then r.voterApproval else r.adopted

/-- (f): "If, after tax bills for the taxing unit have been mailed, a proposition
... is not approved", the assessor "shall prepare and mail corrected tax bills",
with "a brief explanation of the reason for and effect of the corrected bill". -/
def s07_f (u : TaxingUnit) (r : Rates) (v : Votes) (billsMailed : Bool) : Bool :=
  billsMailed && s07_b u r && !s07_d_approved v

/-- (g): what is refunded to an owner who paid "using the originally adopted tax
rate", when the voters did not approve it. A difference of "$1 or more" is
refunded without asking; a smaller one "on request", and the application "must be
made within 90 days after the date the refund becomes due or the taxpayer
forfeits the right". § 1.06 carries the 90th day past a weekend or holiday. -/
def s07_g (holiday : Holidays) (paidAtAdopted approved : Bool) (paid dueAtVoterApproval : Cents)
    (refundDue : Day) (applied : Option Day) : Cents :=
  let difference := paid - dueAtVoterApproval
  if !paidAtAdopted || approved then 0
  else if 100 ≤ difference then difference
  else if applied.any (fun a => decide (a ≤ lastDay holiday (refundDue.plus 90))) then difference
  else 0

/-- A county: $100 million of value, no-new-revenue M&O 30 cents, debt 10 cents,
voter-approval rate 45 cents. $500,000 is 50 cents, so de minimis is 90 cents. -/
def countyRates (adopted : Rate) : Rates :=
  { adopted, voterApproval := 450_000, noNewRevenueMO := 300_000, currentDebt := 100_000,
    totalValue := 100_000_000, previousYear := 440_000 }
def county : TaxingUnit := { kind := .other, proposedMO := 300_000 }
def bigCity : TaxingUnit := { kind := .municipality 30_000, proposedMO := 300_000 }
def smallCity : TaxingUnit := { kind := .municipality 29_999, proposedMO := 25_000 }

#guard s07_a county && !s07_a { kind := .schoolDistrict, proposedMO := 0 }
#guard specialTaxingUnit smallCity && !specialTaxingUnit { smallCity with proposedMO := 25_001 }
#guard specialTaxingUnit { kind := .hospitalDistrict, proposedMO := 900_000 }
#guard exceedsDeMinimis (countyRates 900_001) && !exceedsDeMinimis (countyRates 900_000)
#guard s07_b county (countyRates 900_001) && !s07_b county (countyRates 900_000)
#guard s07_b bigCity (countyRates 450_001) && !s07_b bigCity (countyRates 450_000)
#guard s07_c_electionDay 2026 == date 2026 11 3 && s07_c_electionDay 2027 == date 2027 11 2
#guard s07_c_orderTimely noHolidays (date 2026 11 3) (date 2026 8 24) &&
  !s07_c_orderTimely noHolidays (date 2026 11 3) (date 2026 8 25)
-- 71 days before 6 November 2029 is Monday 27 August, a state holiday
#guard s07_c_orderTimely (fun d => d == date 2029 8 27) (date 2029 11 6) (date 2029 8 28)
#guard s07_c_ballot (countyRates 950_000) ⟨950_000, 500_000, 440_000, true, true, true⟩
#guard !s07_c_ballot (countyRates 950_000) ⟨950_000, 500_000, 440_000, true, false, true⟩
#guard largeOrdinaryCity bigCity && !largeOrdinaryCity smallCity && !largeOrdinaryCity county
#guard s07_d_approved ⟨501, 500⟩ && !s07_d_approved ⟨500, 500⟩ && !s07_d_approved ⟨0, 0⟩
#guard s07_e_rate county (countyRates 950_000) ⟨500, 501⟩ == 450_000
#guard s07_e_rate county (countyRates 950_000) ⟨501, 500⟩ == 950_000
#guard s07_e_rate county (countyRates 800_000) ⟨0, 9⟩ == 800_000
#guard s07_f county (countyRates 950_000) ⟨1, 2⟩ true && !s07_f county (countyRates 950_000) ⟨1, 2⟩ false
#guard s07_g noHolidays true false 500_00 499_00 (date 2026 12 1) none == 1_00
#guard s07_g noHolidays true false 500_00 499_01 (date 2026 12 1) none == 0
-- 90 days after 1 December 2026 is Monday 1 March 2027
#guard s07_g noHolidays true false 500_00 499_01 (date 2026 12 1) (some (date 2027 3 1)) == 99
#guard s07_g noHolidays true false 500_00 499_01 (date 2026 12 1) (some (date 2027 3 2)) == 0

/-! ## 2. § 32.06: property tax loans and transfer of a tax lien -/

structure Transferee where
  /-- "licensed under Chapter 351, Finance Code" -/
  licensed : Bool
  /-- "exempt from the application of that chapter under Section 351.051(c)" -/
  exempt : Bool := false
  /-- (A): "authorized to pay the taxes of another" -/
  authorizedToPay : Bool := true
  /-- (B): "a successor in interest to a tax lien that is transferred" -/
  successorToLien : Bool := false
  deriving DecidableEq, Repr

/-- (a)(2): "Transferee". -/
def s06_a2 (t : Transferee) : Bool :=
  (t.licensed || t.exempt) && (t.authorizedToPay || t.successorToLien)

structure Authorization where
  /-- "executing and filing with the collector" -/
  executedAndFiled : Bool
  sworn : Bool
  /-- (1)(A) -/
  statesAuthorization : Bool
  /-- (1)(B): "the name and street address of the transferee" -/
  namesTransfereeAndStreetAddress : Bool
  /-- (1)(C): "by street address, if applicable" -/
  hasStreetAddress : Bool := true
  describesByStreetAddress : Bool
  legalDescription : Bool
  /-- (1)(D): the notice of tax deferral for a disabled owner under § 33.06. -/
  statesDeferralNotice : Bool
  /-- (2): "the information required by Section 351.054, Finance Code" -/
  financeCodeInformation : Bool
  deriving DecidableEq, Repr

/-- (a-1): the authorization. -/
def s06_a1 (a : Authorization) : Bool :=
  a.executedAndFiled && a.sworn && a.statesAuthorization && a.namesTransfereeAndStreetAddress
    && (!a.hasStreetAddress || a.describesByStreetAddress) && a.legalDescription
    && a.statesDeferralNotice && a.financeCodeInformation

/-- The state of the taxes at a given time. -/
inductive TaxStatus where
  | delinquent
  | dueNotDelinquent
  | notYetDue
  deriving DecidableEq, Repr

structure Property where
  /-- (a-8)(1): "financed, wholly or partly, with a grant or below market rate
  loan provided by a governmental program or nonprofit organization" -/
  assistedFinancing : Bool := false
  /-- (a-8)(1): "and is subject to the covenants of the grant or loan" -/
  subjectToCovenants : Bool := false
  /-- (a-8)(2): "a lien recorded under Subchapter A, Chapter 214, Local Government Code" -/
  municipalBuildingLien : Bool := false
  /-- (a-2)(2): "subject to a recorded mortgage lien" -/
  recordedMortgage : Bool := false
  deriving DecidableEq, Repr

structure Owner where
  age : Nat
  /-- (a-3): eligible to claim on this property "an exemption from taxation under
  Section 11.13(c)". -/
  eligible1113c : Bool := false
  deriving DecidableEq, Repr

/-- (a-8): "A tax lien may not be transferred" for such property. -/
def s06_a8 (p : Property) : Bool :=
  (p.assistedFinancing && p.subjectToCovenants) || p.municipalBuildingLien

/-- (a-3): "A person who is 65 years of age or older may not authorize a transfer"
for property on which the person is eligible for the § 11.13(c) exemption. Both
are needed: a disabled owner under 65 is eligible under § 11.13(c) and not barred. -/
def s06_a3 (o : Owner) : Bool := decide (65 ≤ o.age) && o.eligible1113c

/-- (a-2)(1)–(2): taxes "delinquent at the time of payment", or "due but not
delinquent at the time of payment if the property is not subject to a recorded
mortgage lien". -/
def s06_a2_taxes (atPayment : TaxStatus) (p : Property) : Bool :=
  match atPayment with
  | .delinquent => true
  | .dueNotDelinquent => !p.recordedMortgage
  | .notYetDue => false

/-- (a-1)–(a-3), (a-8): may the tax lien be transferred to the one who pays? -/
def s06_mayTransfer (t : Transferee) (a : Authorization) (o : Owner) (p : Property)
    (atPayment : TaxStatus) : Bool :=
  s06_a2 t && s06_a1 a && !s06_a3 o && !s06_a8 p && s06_a2_taxes atPayment p

/-- (a-5): with the disclosure statement, the transferee "must also describe the
type and approximate cost range of each additional charge or fee". -/
def s06_a5 (gaveDisclosure describedTypes describedCostRanges : Bool) : Bool :=
  !gaveDisclosure || (describedTypes && describedCostRanges)

/-- (a-6): the Finance Commission's period for a payoff statement "must allow the
transferee at least seven business days after the date the request is received".
The lender may ask before the loan is delinquent, so delinquency is not an input. -/
def s06_a6_periodValid (holiday : Holidays) (received ruleDeadline : Day) : Bool :=
  decide (plusBusinessDays holiday received 7 ≤ ruleDeadline)

/-- (a-6): the commissioner "may assess an administrative penalty" against one
"who wilfully fails to provide the payoff statement as prescribed by finance
commission rule": "on the prescribed form within a period prescribed". A
statement in time but not on the form is not provided as prescribed. -/
def s06_a6_penaltyAllowed (ruleDeadline : Day) (delivered : Option Day) (onPrescribedForm wilful : Bool) :
    Bool :=
  wilful && !(onPrescribedForm && delivered.any (fun d => decide (d ≤ ruleDeadline)))

/-- (a-7): the contract is void if it purports to authorize payment of taxes "not
delinquent or due at the time of the authorization", or "lacks the authorization
described by Subsection (a-1)". -/
def s06_a7_void (atAuthorization : TaxStatus) (a : Authorization) : Bool :=
  atAuthorization == .notYetDue || !s06_a1 a

/-- (b): the collector "shall issue a tax receipt" to a transferee authorized
under (a-1) who "pays the taxes and any penalties, interest, and collection costs
imposed". -/
def s06_b_receipt (t : Transferee) (a : Authorization) (paid imposed : Cents) : Bool :=
  s06_a2 t && t.authorizedToPay && s06_a1 a && decide (imposed ≤ paid)

/-- (b), with (a-2), (a-3), (a-8): the collector also certifies "that the taxing
unit's tax lien is transferred to that transferee". (b) states no exception, but a
lien that "may not be transferred", or whose transfer the owner "may not
authorize", is not certified as transferred. -/
def s06_b_certify (t : Transferee) (a : Authorization) (o : Owner) (p : Property)
    (atPayment : TaxStatus) (paid imposed : Cents) : Bool :=
  s06_mayTransfer t a o p atPayment && s06_b_receipt t a paid imposed

/-- (b): receipt and certified statement go to the transferee "within 30 days".
**A choice:** 30 days after the payment; the sentence names no starting day
(`CaseLaw.thirtyDaysFromWhat`). -/
def s06_b_deliveredInTime (holiday : Holidays) (paid delivered : Day) : Bool :=
  decide (delivered ≤ lastDay holiday (paid.plus 30))

/-- (b): on release "the transferee shall file a release with the county clerk of
each county in which the property encumbered by the lien is located ... and send a
copy to the collector". -/
def s06_b_release (counties filedIn : List String) (copyToCollector : Bool) : Bool :=
  counties.all filedIn.contains && copyToCollector

/-- (b-1): "Not later than the 10th business day after the date the certified
statement is received", a copy of the sworn document "by certified mail ... to any
mortgage servicer and to each holder of a recorded first lien". -/
def s06_b1 (holiday : Holidays) (received sent : Day) (certifiedMail toEach : Bool) : Bool :=
  certifiedMail && toEach && decide (sent ≤ plusBusinessDays holiday received 10)

/-- (d): the lien is recorded, with the certified statement, "in the deed records
of each county in which the property ... is located". -/
def s06_d (counties recordedWithStatement : List String) : Bool :=
  counties.all recordedWithStatement.contains

/-- (d-1): the federal right of rescission applies to a lien "on residential
property owned and used by the property owner for personal, family, or household
purposes". -/
def s06_d1 (residential ownedAndUsedByOwner forPersonalUse : Bool) : Bool :=
  residential && ownedAndUsedByOwner && forPersonalUse

/-- (e): "Funds advanced are limited to the taxes, penalties, interest, and
collection costs paid as shown on the tax receipt, expenses paid to record the
lien, plus reasonable closing costs." -/
def s06_e_funds (receipt recording reasonableClosing : Cents) : Cents :=
  receipt + recording + reasonableClosing

/-- (e): not "a greater rate of interest than 18 percent a year on the funds
advanced". The rate is in basis points a year. -/
def s06_e_rateOk (basisPoints : Nat) : Bool := decide (basisPoints ≤ 1800)

/-- Charges for expenses arising after closing, as (e-1) sorts them. -/
inductive Fee where
  /-- (1): interest expressly authorized by the section. -/
  | interest
  /-- (2): filing the release under (b), "a reasonable fee". `reasonable` here and
  below is the finding that the amount charged is. -/
  | releaseFiling (reasonable : Bool)
  /-- (3): a payoff statement under (f-3), "a reasonable fee". -/
  | payoffStatement (initialAlreadyProvided reasonable : Bool)
  /-- (4): current balance information under (g), "a reasonable fee". -/
  | balanceInformation (allowedByG reasonable : Bool)
  /-- (5): "fees expressly authorized under Section 351.0021, Finance Code" -/
  | financeCode351_0021
  /-- Anything else, "including collection costs". -/
  | other
  deriving DecidableEq, Repr

/-- (e-1), with (b) ("a reasonable fee for filing the release"), (f-3) ("a
reasonable fee for a payoff statement that is requested after an initial payoff
statement is provided") and (g) ("pay a reasonable fee"). -/
def s06_e1 : Fee → Bool
  | .interest | .financeCode351_0021 => true
  | .releaseFiling reasonable => reasonable
  | .payoffStatement initialAlreadyProvided reasonable => initialAlreadyProvided && reasonable
  | .balanceInformation allowedByG reasonable => allowedByG && reasonable
  | .other => false

/-- (e-2): the contract may add default interest "if any part of the installment
remains unpaid after the 10th day after the date the installment is due, including
Sundays and holidays". `paidInFull` is the day the last of it was paid.
**A choice:** a 10th day that falls on a weekend or holiday is not carried to the
next business day; the words "including Sundays and holidays" are read to end the
period where it falls (`CaseLaw.graceDayOnWeekend`). -/
def s06_e2_default (contractProvides : Bool) (due today : Day) (paidInFull : Option Day) : Bool :=
  contractProvides && decide (due.plus 10 < today)
    && !paidInFull.any (fun d => decide (d ≤ due.plus 10))

/-- (e-2): on residential property used for personal purposes the additional
interest "may not exceed five cents for each $1 of a scheduled installment".
`none`: the text sets no cap. Fractions of a cent are dropped. -/
def s06_e2_cap (residentialPersonal : Bool) (installment : Cents) : Option Cents :=
  if residentialPersonal then some (installment * 5 / 100) else none

/-- (f): the 120th day of delinquency, "or, if the 120th day is not a business
day, ... the next business day". `first` is the first day of delinquency.
**A choice:** that day is day 1 (`CaseLaw.firstDayOfDelinquency`). -/
def s06_f_noticeDeadline (holiday : Holidays) (first : Day) : Day :=
  (first.plus 119).rollPast fun d => !isBusinessDay holiday d

/-- What one holder of a recorded preexisting lien was sent. -/
structure Notice where
  sent : Option Day
  certifiedMail : Bool
  deriving DecidableEq, Repr

/-- (f): a loan "delinquent for 90 consecutive days" calls for notice "by
certified mail on or before" that day "to any holder of a recorded preexisting
lien on the property". Is the duty met? `holders` has one entry for each such
holder; with none there is no one to notify. A notice "of the delinquency" is not
sent before the delinquency begins on `first`. -/
def s06_f_dutyMet (holiday : Holidays) (first : Day) (consecutiveDays : Nat) (holders : List Notice) :
    Bool :=
  decide (consecutiveDays < 90)
    || holders.all fun n =>
      n.certifiedMail && n.sent.any fun s =>
        decide (first ≤ s) && decide (s ≤ s06_f_noticeDeadline holiday first)

/-- (f-1): the first lienholder "may send a notice" when the obligation it holds is
"delinquent for at least 90 consecutive days" and "has been referred to a
collection specialist". -/
def s06_f1_maySend (consecutiveDays : Nat) (referred : Bool) : Bool :=
  decide (90 ≤ consecutiveDays) && referred

/-- Which notice was sent. -/
inductive ReleaseNotice where
  /-- (f): by the holder of the loan secured by the transferred lien. -/
  | underF (sent : Day)
  /-- (f-1): by the first lienholder or its servicer, with how long the first lien
  obligation had then been delinquent and whether it had "been referred to a
  collection specialist". -/
  | underF1 (sent : Day) (consecutiveDays : Nat) (referred : Bool)
  deriving DecidableEq, Repr

/-- Who pays the transferee. "Preexisting" liens are recorded ones. -/
inductive Payer where
  | firstLienholder
  | firstLienServicer
  /-- the holder of a recorded preexisting lien other than the first -/
  | otherLienholder
  | otherLienServicer
  | other
  deriving DecidableEq, Repr

/-- (f): "The holder or mortgage servicer of a recorded preexisting lien"; (f-1):
"The mortgage servicer or the first lienholder". -/
def s06_release_who : ReleaseNotice → Payer → Bool
  | .underF _, who => who != .other
  | .underF1 .., who => who == .firstLienholder || who == .firstLienServicer

/-- The day "on which the notice is sent", if it is a notice that opens the six
months: an (f-1) notice only when (f-1) lets it be sent. -/
def s06_release_noticeDay : ReleaseNotice → Option Day
  | .underF sent => some sent
  | .underF1 sent days referred => if s06_f1_maySend days referred then some sent else none

/-- (f), (f-1): a release of the transferred lien may be obtained "within six
months after the date on which" the notice is sent, "by paying ... the amount owed
under the contract". `none`: no notice was sent. Six months by Gov't Code
§ 311.014(c), then § 1.06.
**A choice:** until a notice is sent there is no release under (f) or (f-1), though
no six months has begun to run out (`CaseLaw.releaseWithoutNotice`). -/
def s06_release (holiday : Holidays) (notice : Option ReleaseNotice) (who : Payer) (paidOn : Day)
    (paid owedUnderContract : Cents) : Bool :=
  notice.any (fun k => s06_release_who k who && (s06_release_noticeDay k).any fun n =>
      decide (n ≤ paidOn) && decide (paidOn ≤ lastDay holiday (plusMonths n 6)))
    && decide (owedUnderContract ≤ paid)

/-- (f-3): the transferee "is not required to release payoff information pursuant
to a notice under Subsection (f-1) unless the notice contains the information
prescribed". -/
def s06_f3_mustRelease (underF1Notice noticeHasPrescribed : Bool) : Bool :=
  !underF1Notice || noticeHasPrescribed

inductive Failure where
  | b1 | f | f1
  | another
  deriving DecidableEq, Repr

/-- (f-4): failure to comply with (b-1), (f) or (f-1) "does not invalidate a tax
lien transferred under this section or a deed of trust". `some false`: it does
not; `none`: (f-4) says nothing about that failure. -/
def s06_f4_invalidates : Failure → Option Bool
  | .b1 | .f | .f1 => some false
  | .another => none

/-- (g): "At any time after the end of the six-month period specified by
Subsection (f) and before a notice of foreclosure ... is sent", the transferee may
require written authorization and a reasonable fee before giving the balance. -/
def s06_g (holiday : Holidays) (fNoticeSent : Option Day) (foreclosureNoticeSent : Option Day)
    (today : Day) : Bool :=
  fNoticeSent.any (fun n => decide (lastDay holiday (plusMonths n 6) < today))
    && !foreclosureNoticeSent.any (fun s => decide (s ≤ today))

/-- (h): "A mortgage servicer who pays a property tax loan secured by a tax lien
transferred under this section becomes subrogated to all rights in the lien." -/
def s06_h (servicerPaidTheLoan : Bool) : Bool := servicerPaidTheLoan

/-- (i), (j): the day the lien "is recorded in all counties in which the property
is located": the latest of the recording days, `none` while a county is missing
(or with no county given). -/
def recordedInAll : List (Option Day) → Option Day
  | [] => none
  | [r] => r
  | r :: rs => r.bind fun d => (recordedInAll rs).map d.later

/-- (i), (j): may a judicial foreclosure be instituted on `filed`? Not "within one
year from the date on which the lien is recorded in all counties", and "After one
year" it may, in each case "unless the contract ... provides otherwise".
`contractFrom` is the first day a contract that does provide otherwise allows it.
**A choice:** a year that ends on a weekend or holiday is not extended under Gov't
Code § 311.014(b): the year is a wait before suit, not time given to do an act
(`CaseLaw.foreclosureBarOnWeekend`). -/
def s06_i (recorded : Option Day) (contractFrom : Option Day) (filed : Day) : Bool :=
  match contractFrom with
  | some d => decide (d ≤ filed)
  | none => recorded.any fun r => decide (plusYears r 1 < filed)

/-- Pay each claim in turn as far as the money goes; what is left over comes second. -/
def payInOrder : Cents → List Cents → List Cents × Cents
  | money, [] => ([], money)
  | money, claim :: rest =>
    let next := payInOrder (money - min money claim) rest
    (min money claim :: next.1, next.2)

/-- (j): sale proceeds go "first to the payment of court costs, then to payment of
the judgment, including accrued interest, and then to the payment of any attorney's
fees fixed in the judgment", then to other lienholders "in the order of their
priority and then to the person whose property was sold". -/
def s06_j (proceeds courtCosts judgmentWithInterest attorneysFees : Cents)
    (otherLiens : List Cents) : List Cents × Cents :=
  payInOrder proceeds (courtCosts :: judgmentWithInterest :: attorneysFees :: otherLiens)

inductive Redeemer where
  /-- "the person whose property is sold" -/
  | formerOwner
  /-- "the mortgage servicer of a prior recorded lien against the property" -/
  | priorLienServicer
  | other
  deriving DecidableEq, Repr

/-- (k): who "is entitled to redeem". -/
def s06_k_who : Redeemer → Bool
  | .formerOwner | .priorLienServicer => true
  | .other => false

/-- (k-1): what was sold. -/
structure Sold where
  residenceHomestead : Bool := false
  agricultural : Bool := false
  mineralInterest : Bool := false
  deriving DecidableEq, Repr

def s06_k1_twoYear (s : Sold) : Bool := s.residenceHomestead || s.agricultural || s.mineralInterest

/-- (k-1): "on or before the second anniversary of the date on which the
purchaser's deed is filed of record" for a homestead, agricultural land or a
mineral interest; "not later than the 180th day after" it "For any other
property". § 1.06 carries a last day past a weekend or holiday. -/
def s06_k1_lastDay (holiday : Holidays) (s : Sold) (deedFiled : Day) : Day :=
  lastDay holiday (if s06_k1_twoYear s then plusMonths deedFiled 24 else deedFiled.plus 180)

/-- (k), (k-1): "Beginning on the date the foreclosure deed is recorded". -/
def s06_k_timely (holiday : Holidays) (s : Sold) (deedFiled redeem : Day) : Bool :=
  decide (deedFiled ≤ redeem) && decide (redeem ≤ s06_k1_lastDay holiday s deedFiled)

/-- (k)(1): "125 percent of the purchase price during the first year of the
redemption period or 150 percent ... during the second year". **A choice:** the
first year ends on the first anniversary and is not carried past a weekend
(`CaseLaw.firstYearOnWeekend`), as `CN.TaxSaleRedemption` reads § 34.21(a). -/
def s06_k_percent (deedFiled redeem : Day) : Nat :=
  if redeem ≤ plusMonths deedFiled 12 then 125 else 150

/-- (k)(1)–(2): what is paid, times 100: the premium on the price, and "the amount
reasonably spent by the purchaser ... as costs within the meaning of Section
34.21(g) and the legal judgment rate of return on that amount". -/
def s06_k_dueX100 (price costs returnOnCosts : Cents) (deedFiled redeem : Day) : Nat :=
  price * s06_k_percent deedFiled redeem + (costs + returnOnCosts) * 100

/-- (k-1): "If a person redeems the property as provided by Subsection (k) and
this subsection, the purchaser ... shall deliver a deed without warranty". Redeemed
as provided: by one entitled, in time, for at least the (k) amount, paid (k)(1)
"with cash or cash equivalent funds" (`cashOrEquivalent`). -/
def s06_k1_deedOwed (holiday : Holidays) (who : Redeemer) (s : Sold) (deedFiled redeem : Day)
    (cashOrEquivalent : Bool) (paid price costs returnOnCosts : Cents) : Bool :=
  s06_k_who who && s06_k_timely holiday s deedFiled redeem && cashOrEquivalent
    && decide (s06_k_dueX100 price costs returnOnCosts deedFiled redeem ≤ paid * 100)

/-- Is that duty met? The deed the sentence calls for is one "without warranty". -/
def s06_k1_deedDutyMet (owed delivered withoutWarranty : Bool) : Bool :=
  !owed || (delivered && withoutWarranty)

/-- (k-1), last sentence: when the former owner redeems, "all liens existing on the
property at the time of the tax sale remain in effect to the extent not paid from
the sale proceeds". `none`: the sentence does not speak to a redemption by
another. -/
def s06_k1_lienRemaining (who : Redeemer) (lien paidFromProceeds : Cents) : Option Cents :=
  if who == .formerOwner then some (lien - paidFromProceeds) else none

/-- (l): "Except as specifically provided by this section, a property owner cannot
waive or limit any requirement imposed on a transferee by this section." -/
def s06_l_waiverEffective (specificallyProvided : Bool) : Bool := specificallyProvided

def lender : Transferee := { licensed := true }
def goodAuthorization : Authorization :=
  { executedAndFiled := true, sworn := true, statesAuthorization := true,
    namesTransfereeAndStreetAddress := true, describesByStreetAddress := true,
    legalDescription := true, statesDeferralNotice := true, financeCodeInformation := true }

#guard s06_a2 lender && s06_a2 { licensed := false, exempt := true } && !s06_a2 { licensed := false }
#guard s06_a1 goodAuthorization && !s06_a1 { goodAuthorization with statesDeferralNotice := false }
#guard s06_a1 { goodAuthorization with hasStreetAddress := false, describesByStreetAddress := false }
#guard s06_a8 { assistedFinancing := true, subjectToCovenants := true } &&
  !s06_a8 { assistedFinancing := true } && s06_a8 { municipalBuildingLien := true }
#guard s06_a3 ⟨65, true⟩ && !s06_a3 ⟨64, true⟩ && !s06_a3 ⟨80, false⟩
#guard s06_mayTransfer lender goodAuthorization ⟨40, false⟩ {} .delinquent
#guard !s06_mayTransfer lender goodAuthorization ⟨40, false⟩ { recordedMortgage := true } .dueNotDelinquent
#guard s06_a5 true true true && !s06_a5 true true false
-- seven business days after Monday 2 November 2026 end on Wednesday the 11th
#guard s06_a6_periodValid noHolidays (date 2026 11 2) (date 2026 11 11) &&
  !s06_a6_periodValid noHolidays (date 2026 11 2) (date 2026 11 10)
#guard s06_a6_penaltyAllowed (date 2026 11 11) none false true &&
  !s06_a6_penaltyAllowed (date 2026 11 11) none false false
#guard !s06_a6_penaltyAllowed (date 2026 11 11) (some (date 2026 11 5)) true true &&
  s06_a6_penaltyAllowed (date 2026 11 11) (some (date 2026 11 5)) false true
#guard s06_a7_void .notYetDue goodAuthorization && !s06_a7_void .dueNotDelinquent goodAuthorization
#guard s06_b_receipt lender goodAuthorization 900_00 900_00 &&
  !s06_b_receipt lender goodAuthorization 899_99 900_00
-- a successor in interest who is not "authorized to pay" under (a-1)
#guard !s06_b_receipt { licensed := true, authorizedToPay := false, successorToLien := true }
  goodAuthorization 900_00 900_00
#guard s06_b_certify lender goodAuthorization ⟨40, false⟩ {} .delinquent 900_00 900_00 &&
  !s06_b_certify lender goodAuthorization ⟨40, false⟩ {} .delinquent 899_99 900_00
#guard !s06_b_certify lender goodAuthorization ⟨70, true⟩ {} .delinquent 900_00 900_00 &&
  !s06_b_certify lender goodAuthorization ⟨40, false⟩ { municipalBuildingLien := true } .delinquent 900_00 900_00
#guard s06_b_deliveredInTime noHolidays (date 2026 3 2) (date 2026 4 1) &&
  !s06_b_deliveredInTime noHolidays (date 2026 3 2) (date 2026 4 2)
#guard s06_b_release ["Travis", "Hays"] ["Hays", "Travis"] true && !s06_b_release ["Travis", "Hays"] ["Travis"] true
#guard s06_b1 noHolidays (date 2026 11 2) (date 2026 11 16) true true &&
  !s06_b1 noHolidays (date 2026 11 2) (date 2026 11 17) true true
#guard s06_d ["Bexar"] ["Bexar"] && !s06_d ["Bexar", "Comal"] ["Bexar"]
#guard s06_d1 true true true && !s06_d1 true true false
#guard s06_e_funds 8_000_00 40_00 500_00 == 8_540_00
#guard s06_e_rateOk 1800 && !s06_e_rateOk 1801
#guard s06_e1 (.releaseFiling true) && !s06_e1 (.releaseFiling false) && !s06_e1 .other
#guard s06_e1 (.payoffStatement true true) && !s06_e1 (.payoffStatement false true) &&
  !s06_e1 (.payoffStatement true false)
#guard s06_e1 (.balanceInformation true true) && !s06_e1 (.balanceInformation true false)
#guard !s06_e2_default true (date 2026 3 1) (date 2026 3 11) none &&
  s06_e2_default true (date 2026 3 1) (date 2026 3 12) none
#guard !s06_e2_default true (date 2026 3 1) (date 2026 4 1) (some (date 2026 3 11))
-- day 10 from 4 March 2026 is Saturday the 14th: paid Monday the 16th, late
#guard s06_e2_default true (date 2026 3 4) (date 2026 3 16) (some (date 2026 3 16))
#guard s06_e2_cap true 250_00 == some 12_50 && s06_e2_cap false 250_00 == none
-- delinquent from 1 January 2026: day 120 is Thursday 30 April
#guard s06_f_noticeDeadline noHolidays (date 2026 1 1) == date 2026 4 30
-- day 120 from 5 January is Monday 4 May; from 3 January, Saturday 2 May, so Monday 4 May
#guard s06_f_noticeDeadline noHolidays (date 2026 1 3) == date 2026 5 4
#guard s06_f_dutyMet noHolidays (date 2026 1 1) 90 [⟨some (date 2026 4 30), true⟩] &&
  !s06_f_dutyMet noHolidays (date 2026 1 1) 90 [⟨some (date 2026 5 1), true⟩] &&
  s06_f_dutyMet noHolidays (date 2026 1 1) 89 [⟨none, false⟩]
#guard !s06_f_dutyMet noHolidays (date 2026 1 1) 90 [⟨some (date 2025 12 31), true⟩]
-- no recorded preexisting lien; and one holder of two left out
#guard s06_f_dutyMet noHolidays (date 2026 1 1) 150 [] &&
  !s06_f_dutyMet noHolidays (date 2026 1 1) 150 [⟨some (date 2026 4 30), true⟩, ⟨none, false⟩]
#guard s06_f1_maySend 90 true && !s06_f1_maySend 89 true && !s06_f1_maySend 120 false
#guard s06_release noHolidays (some (.underF (date 2026 4 30))) .otherLienServicer (date 2026 10 30)
    9_000_00 9_000_00 &&
  !s06_release noHolidays (some (.underF (date 2026 4 30))) .firstLienholder (date 2026 11 3)
    9_000_00 9_000_00 &&
  !s06_release noHolidays (some (.underF (date 2026 4 30))) .other (date 2026 5 1) 9_000_00 9_000_00
#guard !s06_release noHolidays none .firstLienholder (date 2026 5 1) 9_000_00 9_000_00
#guard s06_release noHolidays (some (.underF1 (date 2026 4 30) 90 true)) .firstLienholder
    (date 2026 5 1) 9_000_00 9_000_00 &&
  !s06_release noHolidays (some (.underF1 (date 2026 4 30) 90 true)) .otherLienholder
    (date 2026 5 1) 9_000_00 9_000_00 &&
  !s06_release noHolidays (some (.underF1 (date 2026 4 30) 10 false)) .firstLienholder
    (date 2026 5 1) 9_000_00 9_000_00
#guard s06_f3_mustRelease false false && !s06_f3_mustRelease true false
#guard s06_f4_invalidates .b1 == some false && s06_f4_invalidates .another == none
#guard s06_g noHolidays (some (date 2026 4 30)) none (date 2026 11 3) &&
  !s06_g noHolidays (some (date 2026 4 30)) none (date 2026 10 30) &&
  !s06_g noHolidays (some (date 2026 4 30)) (some (date 2026 11 1)) (date 2026 11 3)
#guard s06_h true && !s06_h false
#guard recordedInAll [some (date 2026 3 2), some (date 2026 3 9)] == some (date 2026 3 9)
#guard recordedInAll [some (date 2026 3 2), none] == none
#guard !s06_i (some (date 2026 3 9)) none (date 2027 3 9) && s06_i (some (date 2026 3 9)) none (date 2027 3 10)
#guard s06_i (some (date 2026 3 9)) (some (date 2026 6 1)) (date 2026 6 1)
-- the year from 7 March 2025 ends on Saturday 7 March 2026
#guard s06_i (some (date 2025 3 7)) none (date 2026 3 9)
#guard s06_j 10_000_00 500_00 8_000_00 1_000_00 [2_000_00] == ([500_00, 8_000_00, 1_000_00, 500_00], 0)
#guard s06_k_who .priorLienServicer && !s06_k_who .other
-- a deed filed Monday 2 March 2026: day 180 is Saturday 29 August
#guard s06_k1_lastDay noHolidays {} (date 2026 3 2) == date 2026 8 31
#guard s06_k1_lastDay noHolidays { residenceHomestead := true } (date 2026 3 2) == date 2028 3 2
#guard s06_k_timely noHolidays {} (date 2026 3 2) (date 2026 8 31) &&
  !s06_k_timely noHolidays {} (date 2026 3 2) (date 2026 9 1)
#guard s06_k_percent (date 2026 3 2) (date 2027 3 2) == 125 && s06_k_percent (date 2026 3 2) (date 2027 3 3) == 150
#guard s06_k_dueX100 10_000_00 200_00 20_00 (date 2026 3 2) (date 2026 5 1) == 12_720_00 * 100
#guard s06_k1_deedOwed noHolidays .formerOwner {} (date 2026 3 2) (date 2026 5 1) true 12_720_00
    10_000_00 200_00 20_00 &&
  !s06_k1_deedOwed noHolidays .formerOwner {} (date 2026 3 2) (date 2026 5 1) true 12_719_99
    10_000_00 200_00 20_00 &&
  !s06_k1_deedOwed noHolidays .formerOwner {} (date 2026 3 2) (date 2026 5 1) false 12_720_00
    10_000_00 200_00 20_00
#guard s06_k1_deedDutyMet true true true && !s06_k1_deedDutyMet true true false &&
  s06_k1_deedDutyMet false false false
#guard s06_k1_lienRemaining .formerOwner 5_000_00 1_000_00 == some 4_000_00
#guard s06_l_waiverEffective true && !s06_l_waiverEffective false

/-! ## 3. §§ 112.051–112.053: the protest payment and the suit -/

/-- § 112.051(a): the tax. -/
inductive TaxSource where
  /-- "a tax imposed by this title" -/
  | imposedByTitle
  /-- "or collected by the comptroller under any law, including a local tax
  collected by the comptroller" -/
  | collectedByComptroller
  | other
  deriving DecidableEq, Repr

/-- § 112.051(a): what the person contends. -/
inductive Contention where
  /-- "that the tax is unlawful" -/
  | taxUnlawful
  /-- "that the public official ... may not legally demand or collect the tax" -/
  | officialMayNotCollect
  | neither
  deriving DecidableEq, Repr

structure Protest where
  /-- The person "is required to pay" the tax. -/
  requiredToPay : Bool := true
  tax : TaxSource
  contends : Contention
  claimedByState : Cents
  paid : Cents
  payDay : Day
  /-- (a): "submit with the payment a protest" -/
  protestWithPayment : Bool
  /-- (b): "in writing" -/
  inWriting : Bool
  /-- (b): "state fully and in detail each reason for recovering the payment" -/
  everyReasonInDetail : Bool
  /-- (c): the facts of the refund claim period for this tax. -/
  period : Period

/-- (a): does § 112.051 reach the person and the complaint? -/
def s051_a_covers (p : Protest) : Bool :=
  p.requiredToPay && p.tax != .other && p.contends != .neither

/-- (b): the protest's form. -/
def s051_b (p : Protest) : Bool := p.inWriting && p.everyReasonInDetail

/-- (c): the payment is made "within the period of time set out in Subdivision (3)
of Subsection (c) of Section 111.104 of this code for the filing of refund claims". -/
def s051_c (p : Protest) : Bool := s104_c_3 p.period p.payDay

/-- (a)–(c): a protest payment that will support a suit: "the amount claimed by
the state", with a protest. -/
def s051 (p : Protest) : Bool :=
  s051_a_covers p && decide (p.claimedByState ≤ p.paid) && p.protestWithPayment
    && s051_b p && s051_c p

/-- (d): this section and § 112.052 "are not severable"; if either "is held
invalid for any reason, the entire subchapter is invalid". -/
def s051_d_subchapterFalls (held051Invalid held052Invalid : Bool) : Bool :=
  held051Invalid || held052Invalid

/-- § 112.052(b): the last day to sue, "before the 91st day after the date the
protest payment was made". Gov't Code § 311.014(b) carries a 90th day on a weekend
or holiday forward. **A choice:** it does so although the suit is otherwise
"barred" (`CaseLaw.suitDayOnWeekend`). -/
def s052_b_lastDay (holiday : Holidays) (payDay : Day) : Day := extend holiday (payDay.plus 90)

/-- § 112.052(a)–(b): may the suit be maintained? "first paid the tax under
protest as required by Section 112.051". -/
def s052 (holiday : Holidays) (p : Protest) (filed : Day) : Bool :=
  s051 p && decide (p.payDay ≤ filed) && decide (filed ≤ s052_b_lastDay holiday p.payDay)

/-- § 112.052(c): the state's counterclaim: taxes "imposed under the same statute
and during the same period", "filed not later than the 30th day before the date
set for trial". **A choice:** a day counted back from trial stays where it falls,
on a weekend too (`CaseLaw.counterclaimDayOnWeekend`). It asks for no assessment
and no date of limitations: see the next two. -/
def s052_c (sameStatute samePeriod : Bool) (filed trial : Day) : Bool :=
  sameStatute && samePeriod && decide (filed ≤ trial.minus 30)

/-- § 112.052(c): "The state is not required to make an assessment of the taxes
subject to the counterclaim under any other statute". -/
def s052_c_assessmentRequired : Bool := false

/-- § 112.052(c): "the period of limitation applicable to an assessment of the
taxes does not apply to a counterclaim brought under this subsection". -/
def s052_c_assessmentLimitationApplies : Bool := false

/-- § 112.053(a): brought against "the public official charged with the duty of
collecting the tax, the comptroller, and the attorney general". -/
def s053_a (official comptroller attorneyGeneral : Bool) : Bool :=
  official && comptroller && attorneyGeneral

/-- § 112.053(b): an issue may be determined only if it arises "from the reasons
expressed in the written protest as originally filed". -/
def s053_b (protestReasons : List String) (issueArisesFrom : String) : Bool :=
  protestReasons.contains issueArisesFrom

/-- § 112.053(c): the original protest attached "to the original petition ... and
to the copies of the original petition served". -/
def s053_c (attachedToOriginal attachedToServedCopies : Bool) : Bool :=
  attachedToOriginal && attachedToServedCopies

/-- § 112.053(e): "A person may not intervene in a suit under this subchapter." -/
def s053_e_mayIntervene : Bool := false

/-- Franchise tax due by Friday 15 May 2020, paid under protest on `day`. -/
def protestPaid (day : Day) : Protest :=
  { tax := .imposedByTitle, contends := .taxUnlawful, claimedByState := 9_000_00, paid := 9_000_00,
    payDay := day, protestWithPayment := true, inWriting := true, everyReasonInDetail := true,
    period := { printedPaymentDay := date 2020 5 15 } }

#guard s051 (protestPaid (date 2024 5 16)) && !s051 (protestPaid (date 2024 5 17))
#guard !s051_a_covers { protestPaid (date 2021 1 4) with contends := .neither }
#guard !s051_b { protestPaid (date 2021 1 4) with everyReasonInDetail := false }
#guard !s051 { protestPaid (date 2021 1 4) with paid := 8_999_99 }
#guard s051_d_subchapterFalls false true && !s051_d_subchapterFalls false false
-- paid Monday 4 January 2021: day 90 is Sunday 4 April, so Monday 5 April
#guard s052_b_lastDay noHolidays (date 2021 1 4) == date 2021 4 5
#guard s052 noHolidays (protestPaid (date 2021 1 4)) (date 2021 4 5)
#guard !s052 noHolidays (protestPaid (date 2021 1 4)) (date 2021 4 6)
#guard s052_c true true (date 2026 5 1) (date 2026 5 31) && !s052_c true true (date 2026 5 2) (date 2026 5 31)
#guard !s052_c_assessmentRequired && !s052_c_assessmentLimitationApplies
#guard s053_a true true true && !s053_a true true false
#guard s053_b ["cost of goods sold"] "cost of goods sold" && !s053_b ["cost of goods sold"] "tax rate"
#guard s053_c true true && !s053_c true false
#guard !s053_e_mayIntervene

/-! ## 4. § 321.203 with § 321.002(a)(3): where a sale is consummated -/

/-! ### "Place of business of the retailer" -/

inductive OutletKind where
  | warehouse | storageYard | manufacturingPlant
  | other
  deriving DecidableEq, Repr

/-- (a)(3)(B): what the comptroller may determine about a processing location. -/
inductive Determination where
  /-- "functions ... to avoid the tax legally due" -/
  | functionsToAvoid
  /-- "exists to avoid the tax legally due" -/
  | existsToAvoid
  /-- "exists solely to rebate a portion of the tax" to the contracting business -/
  | existsSolelyToRebate
  deriving DecidableEq, Repr

structure Outlet where
  kind : OutletKind := .other
  /-- "operated by the retailer or the retailer's agent or employee" -/
  operatedByRetailer : Bool := true
  /-- "established ... for the purpose of receiving orders for taxable items" -/
  establishedForOrders : Bool
  /-- Orders the retailer received there in the calendar year. -/
  ordersInYear : Nat
  /-- (C)(i)–(iii): "a small stand-alone area or structure" used solely to display
  or to submit orders, located entirely within another retailer's place of
  business, with no items for immediate delivery. -/
  smallStandAlone : Bool := false
  onlyDisplaysOrSubmits : Bool := false
  insideAnotherRetailer : Bool := false
  immediateDelivery : Bool := true
  /-- (B): "contracts with a retail or commercial business to process for that
  business invoices, purchase orders, bills of lading, or other equivalent records" -/
  processesForBusiness : Bool := false
  determination : Option Determination := none
  /-- "significant business services, beyond processing invoices" -/
  significantServices : Bool := false
  deriving DecidableEq, Repr

/-- (a)(3)(C): a "kiosk". -/
def isKiosk (o : Outlet) : Bool :=
  o.smallStandAlone && o.onlyDisplaysOrSubmits && o.insideAnotherRetailer && !o.immediateDelivery

/-- (a)(3)(B): a processing location the comptroller's determination takes out.
**A choice:** significant services answer only the two "exist" findings, which
are the ones the second sentence names (`CaseLaw.functionsToAvoid`). -/
def takenOutByB (o : Outlet) : Bool :=
  o.processesForBusiness && match o.determination with
    | none => false
    | some .functionsToAvoid => true
    | some _ => !o.significantServices

/-- (a)(3): "an established outlet, office, or location operated by the retailer
... for the purpose of receiving orders ... and includes any location at which
three or more orders are received by the retailer during a calendar year. A
warehouse, storage yard, or manufacturing plant is not" one "unless at least three
orders are received". A kiosk is not one. The two routes are alternatives
(`CaseLaw.threeOrdersAlone_ruling`). **A choice:** the three-order route does not
also ask who operates the location (`CaseLaw.threeOrdersOperator`). -/
def isPlaceOfBusiness (o : Outlet) : Bool :=
  !isKiosk o && !takenOutByB o && match o.kind with
    | .other => (o.operatedByRetailer && o.establishedForOrders) || decide (3 ≤ o.ordersInYear)
    | _ => decide (3 ≤ o.ordersInYear)

#guard isPlaceOfBusiness { establishedForOrders := true, ordersInYear := 0 }
#guard isPlaceOfBusiness { establishedForOrders := false, ordersInYear := 3 }
#guard !isPlaceOfBusiness { establishedForOrders := false, ordersInYear := 2 }
#guard !isPlaceOfBusiness { kind := .warehouse, establishedForOrders := true, ordersInYear := 2 }
#guard isPlaceOfBusiness { kind := .warehouse, establishedForOrders := false, ordersInYear := 3 }
#guard !isPlaceOfBusiness {
    establishedForOrders := true, ordersInYear := 500, smallStandAlone := true,
    onlyDisplaysOrSubmits := true, insideAnotherRetailer := true, immediateDelivery := false }
#guard !isPlaceOfBusiness {
    establishedForOrders := true, ordersInYear := 9, processesForBusiness := true,
    determination := some .existsToAvoid }
#guard isPlaceOfBusiness {
    establishedForOrders := true, ordersInYear := 9, processesForBusiness := true,
    determination := some .existsToAvoid, significantServices := true }

/-! ### The sale -/

/-- A location, and the municipality it is in, if any. -/
structure Loc where
  name : String
  municipality : Option String := none
  inState : Bool := true
  deriving DecidableEq, Repr

/-- What § 321.203 asks about a sale of goods or of a service with no rule of its
own. "Place" below is a place of business of the retailer (`isPlaceOfBusiness`). -/
structure Goods where
  /-- The retailer's places of business in this state. -/
  placesInState : Nat
  /-- (b): the only one, when there is one. -/
  onlyPlace : Option Loc := none
  /-- (c): the place in this state where the retailer first receives the order,
  when the purchaser or lessee placed it there "in person". -/
  orderedInPersonAt : Option Loc := none
  /-- (c-1)(1): the place in this state "from which the retailer ships or delivers
  the item ... to a point designated by the purchaser or lessee". -/
  shippedFrom : Option Loc := none
  /-- (c-1)(2): the place "where the purchaser or lessee takes possession of and
  removes the item". -/
  pickedUpAt : Option Loc := none
  /-- (d)(1): the place in this state where the order is received. -/
  receivedAt : Option Loc := none
  /-- (d)(2): the place from which the agent or employee who took the order operates. -/
  agentOperatesFrom : Option Loc := none
  /-- Where the item is shipped or delivered, or the customer takes possession. -/
  destination : Option Loc := none
  /-- (e): possession transfers at, or shipment originates from, a location in this
  state other than a place of business. -/
  fromElsewhere : Bool := false
  /-- (e)(1): "an itinerant vendor" -/
  itinerantVendor : Bool := false
  /-- (e)(2): the place where the order is initially received, or from which the
  agent who took it operates, "is outside this state". -/
  orderPlaceOutOfState : Bool := false
  /-- (e)(3): the order goes "directly with the retailer's supplier" and the
  supplier ships "directly to the purchaser". -/
  supplierShipsDirect : Bool := false
  /-- (e-1): "by a marketplace seller through a marketplace" (§ 151.0242). -/
  throughMarketplace : Bool := false
  /-- (m): there is no place of business because the comptroller made that
  determination; this is the place of the retailer from whom the location bought
  the item. -/
  shamSupplierPlace : Option Loc := none
  deriving DecidableEq, Repr

inductive Subject where
  | goods (g : Goods)
  /-- (f) -/
  | naturalGasOrElectricity (deliveredTo : Loc)
  /-- (g), through § 151.061: the customer's place of primary use. -/
  | mobileTelecom (primaryUse : Loc)
  /-- (g-1): priced by individual calls. -/
  | telecomPerCall (originates terminates serviceAddress : Loc)
  /-- (g-2): on a basis other than call by call. -/
  | telecomOther (primaryUse : Loc)
  /-- (g-3) -/
  | postPaidCalling (origination : Loc)
  /-- (h) -/
  | amusement (performedAt : Loc)
  /-- (i): use of an item bought on a resale certificate that § 151.154 taxes. -/
  | resaleUse (keptAt : Loc)
  /-- (j) -/
  | cableService (deliveredTo : Loc)
  /-- (k) -/
  | garbageCollection (locationWhenCollectionBegins : Loc)
  /-- (n): "to remodel, repair, or restore nonresidential real property". -/
  | nonresidentialRepair (jobSite : Loc)
  deriving DecidableEq, Repr

/-- (e)(1)–(3) and its lead-in: the location in this state the sale goes to, when
(e) applies. -/
def s203_e (g : Goods) : Option Loc :=
  if g.fromElsewhere && ((g.itinerantVendor && g.placesInState == 0) || g.orderPlaceOutOfState
      || g.supplierShipsDirect) then g.destination.filter Loc.inState else none

/-- (c)–(d), for a retailer with "more than one place of business in this state":
in person, then shipped from or picked up at a place, then where the order is
received, then the agent's place. -/
def s203_cd (g : Goods) : Option Loc :=
  g.orderedInPersonAt <|> g.shippedFrom <|> g.pickedUpAt <|> g.receivedAt <|> g.agentOperatesFrom

/-- (b)–(e-1), (m). `none`: the text names no place. **Choices:** (e-1) governs a
marketplace sale even for a seller with one place (`CaseLaw.marketplaceOnePlace`);
(e) governs over (d) as it does over (b) (`CaseLaw.eAgainstD`). -/
def s203_goods (g : Goods) : Option Loc :=
  if g.placesInState == 0 && g.shamSupplierPlace.isSome then g.shamSupplierPlace
  else if g.throughMarketplace then g.destination.filter Loc.inState
  else match s203_e g with
    | some l => some l
    | none =>
      if g.placesInState == 1 then g.onlyPlace
      else if 2 ≤ g.placesInState then s203_cd g
      else none

/-- § 321.203(b)–(n): where the sale is consummated. **A choice:** the rule for a
particular service, fuel or use ((f)–(k), (n)) governs over the general rules of
(b)–(d) (`CaseLaw.particularRules`). -/
def consummatedAt : Subject → Option Loc
  | .goods g => s203_goods g
  | .naturalGasOrElectricity l => some l
  | .mobileTelecom l => some l
  | .telecomPerCall o t s =>
    -- "where the call originates and terminates or ... either originates or
    -- terminates and at which the service address is also located"
    if o = t then some o else if s = o then some o else if s = t then some t else none
  | .telecomOther l => some l
  | .postPaidCalling l => some l
  | .amusement l => some l
  | .resaleUse l => some l
  | .cableService l => some l
  | .garbageCollection l => some l
  | .nonresidentialRepair l => some l

/-- § 321.203(a): "A sale of a taxable item occurs within the municipality in which
the sale is consummated ... regardless of the place where transfer of title or
possession occurs." `none`: no place named, or a place in no municipality. -/
def s203_a (s : Subject) : Option String := (consummatedAt s).bind Loc.municipality

def austin : Loc := { name := "Austin store", municipality := some "Austin" }
def waco : Loc := { name := "Waco warehouse", municipality := some "Waco" }
def plano : Loc := { name := "customer's house", municipality := some "Plano" }
def rural : Loc := { name := "third-party depot" }

#guard s203_a (.goods {
    placesInState := 1, onlyPlace := some austin, shippedFrom := some austin,
    destination := some plano }) == some "Austin"
#guard s203_a (.goods {
    placesInState := 2, orderedInPersonAt := some austin, shippedFrom := some waco,
    destination := some plano }) == some "Austin"
#guard s203_a (.goods {
    placesInState := 2, shippedFrom := some waco, receivedAt := some austin,
    destination := some plano }) == some "Waco"
#guard s203_a (.goods { placesInState := 2, pickedUpAt := some waco, receivedAt := some austin }) == some "Waco"
#guard s203_a (.goods {
    placesInState := 2, receivedAt := some austin, fromElsewhere := true,
    destination := some plano }) == some "Austin"
#guard s203_a (.goods {
    placesInState := 2, agentOperatesFrom := some waco, fromElsewhere := true,
    destination := some plano }) == some "Waco"
#guard s203_a (.goods {
    placesInState := 2, supplierShipsDirect := true, fromElsewhere := true,
    agentOperatesFrom := some waco, destination := some plano }) == some "Plano"
#guard s203_a (.goods {
    placesInState := 1, onlyPlace := some austin, orderPlaceOutOfState := true,
    fromElsewhere := true, destination := some plano }) == some "Plano"
#guard s203_a (.goods {
    placesInState := 0, itinerantVendor := true, fromElsewhere := true,
    destination := some plano }) == some "Plano"
#guard s203_a (.goods { placesInState := 0, shamSupplierPlace := some waco }) == some "Waco"
#guard s203_a (.goods {
    placesInState := 3, throughMarketplace := true, receivedAt := some austin,
    destination := some plano }) == some "Plano"
#guard s203_a (.naturalGasOrElectricity plano) == some "Plano"
#guard s203_a (.mobileTelecom plano) == some "Plano" && s203_a (.telecomOther austin) == some "Austin"
#guard s203_a (.telecomPerCall austin waco waco) == some "Waco"
#guard s203_a (.telecomPerCall austin austin plano) == some "Austin"
#guard s203_a (.postPaidCalling waco) == some "Waco" && s203_a (.amusement rural) == none
#guard s203_a (.resaleUse waco) == some "Waco" && s203_a (.cableService plano) == some "Plano"
#guard s203_a (.garbageCollection plano) == some "Plano" && s203_a (.nonresidentialRepair waco) == some "Waco"

/-! ## 5. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.TX, "1.06"), (.TX, "11.13"), (.TX, "26.012"), (.TX, "26.07"), (.TX, "32.06"),
   (.TX, "32.065"), (.TX, "33.06"), (.TX, "34.21"), (.TX, "111.104"), (.TX, "111.107"),
   (.TX, "112.051"), (.TX, "112.052"), (.TX, "112.053"), (.TX, "151.0047"), (.TX, "151.0242"),
   (.TX, "151.061"), (.TX, "151.154"), (.TX, "321.002"), (.TX, "321.203"), (.EL, "41.001"),
   (.FI, "351.051"), (.FI, "351.054"), (.FI, "351.0021"), (.GV, "311.014"), (.LG, "214.001")]

#guard citesExist cites

/-! ### § 26.07 -/

/-- A school district is never put to an election by this section. -/
theorem no_election_for_school (mo : Rate) (r : Rates) :
    s07_b { kind := .schoolDistrict, proposedMO := mo } r = false := rfl

/-- **A rate at or below the voter-approval rate needs no election**, for any unit. -/
theorem no_election_at_voterApproval (u : TaxingUnit) (r : Rates) (h : r.adopted ≤ r.voterApproval) :
    s07_b u r = false := by
  have : ¬ r.voterApproval < r.adopted := Nat.not_lt.mpr h
  simp [s07_b, s07_b_first, s07_b_second, this]

/-- **The year's rate is the adopted rate or the voter-approval rate**, never another. -/
theorem rate_is_one_of_two (u : TaxingUnit) (r : Rates) (v : Votes) :
    s07_e_rate u r v = r.adopted ∨ s07_e_rate u r v = r.voterApproval := by
  unfold s07_e_rate; split
  · exact Or.inr rfl
  · exact Or.inl rfl

/-- **Losing an election never raises the rate** above what was adopted. -/
theorem rate_never_above_adopted (u : TaxingUnit) (r : Rates) (v : Votes) :
    s07_e_rate u r v ≤ r.adopted := by
  unfold s07_e_rate
  split
  · rename_i h
    simp only [Bool.and_eq_true] at h
    rcases Nat.lt_or_ge r.voterApproval r.adopted with hlt | hge
    · exact Nat.le_of_lt hlt
    · rw [no_election_at_voterApproval u r hge] at h; exact absurd h.1 (by decide)
  · exact Nat.le_refl _

/-- Reading (b) as either of its parts differs from `s07_b` only for a small city
that is a special taxing unit. -/
theorem readings_agree_elsewhere (u : TaxingUnit) (r : Rates) (h : smallSpecialCity u = false) :
    s07_b u r = s07_b_either u r := by
  simp [s07_b, s07_b_either, h]

/-- **For that city they do differ.** A city of 29,999 with a 2.5-cent M&O rate
adopts 50 cents against a voter-approval rate of 45 and a de minimis rate of 90:
the first part of (b) names it (a special taxing unit over its voter-approval
rate); the second does not (under the de minimis rate). -/
theorem small_special_city_two_answers :
    s07_b_first smallCity (countyRates 500_000) = true ∧
    s07_b smallCity (countyRates 500_000) = false ∧
    s07_b_either smallCity (countyRates 500_000) = true := by decide

/-- **The large city that is not a special unit is also named twice.** At 50 cents
the first part of (b) calls an election and the second, were it the one that
governed, would not. -/
theorem large_city_two_answers :
    largeOrdinaryCity bigCity = true ∧
    s07_b_first bigCity (countyRates 500_000) = true ∧
    s07_b_second bigCity (countyRates 500_000) = false ∧
    s07_b bigCity (countyRates 500_000) = true := by decide

/-! ### § 32.06 -/

/-- **A barred owner, barred property or taxes not yet due stop the transfer**,
whatever the authorization says. -/
theorem no_transfer (t : Transferee) (a : Authorization) (o : Owner) (p : Property) (s : TaxStatus)
    (h : s06_a3 o = true ∨ s06_a8 p = true ∨ s = .notYetDue) : s06_mayTransfer t a o p s = false := by
  rcases h with h | h | h
  · simp [s06_mayTransfer, h]
  · simp [s06_mayTransfer, h]
  · simp [s06_mayTransfer, s06_a2_taxes, h]

/-- **No lien is certified as transferred where it may not be**, however much was
paid. -/
theorem no_certificate (t : Transferee) (a : Authorization) (o : Owner) (p : Property) (s : TaxStatus)
    (paid imposed : Cents) (h : s06_mayTransfer t a o p s = false) :
    s06_b_certify t a o p s paid imposed = false := by
  simp [s06_b_certify, h]

/-- **(a-2) and (a-7) look at different times.** Taxes not yet due when the owner
signs but delinquent when paid: (a-2) would let the lien pass, and (a-7) makes the
contract void. -/
theorem transfer_possible_contract_void :
    s06_mayTransfer lender goodAuthorization ⟨40, false⟩ {} .delinquent = true ∧
    s06_a7_void .notYetDue goodAuthorization = true := by decide

/-- **(i) and (j) leave no gap and no overlap**: without a contract term, judicial
foreclosure opens the day after the first anniversary of the last recording, on
the choice `s06_i` records about weekends. -/
theorem foreclosure_opens (r filed : Day) :
    s06_i (some r) none filed = decide ((plusYears r 1).plus 1 ≤ filed) := by
  simp only [s06_i, Option.any_some, LawCore.Day.lt_def, LawCore.Day.le_def, LawCore.Day.plus,
    Nat.lt_iff_add_one_le]

/-- **(j) loses no money**: what is paid out and what goes to the former owner add
up to the proceeds. -/
theorem proceeds_all_accounted (money : Cents) (claims : List Cents) :
    (payInOrder money claims).1.sum + (payInOrder money claims).2 = money := by
  induction claims generalizing money with
  | nil => simp [payInOrder]
  | cons c rest ih =>
    have := ih (money - min money c)
    have hm : min money c ≤ money := Nat.min_le_left _ _
    simp only [payInOrder, List.sum_cons, Nat.add_assoc, this]
    exact Nat.add_sub_cancel' hm

/-- **Property other than homestead, agricultural land or minerals never pays 150
percent**: its 180 days, even carried past a month of holidays, end inside the
first year. -/
theorem other_property_pays_125 (holiday : Holidays) (s : Sold) (filed redeem : Day)
    (hs : s06_k1_twoYear s = false) (h : s06_k_timely holiday s filed redeem = true) :
    s06_k_percent filed redeem = 125 := by
  simp only [s06_k_timely, s06_k1_lastDay, hs, Bool.and_eq_true, decide_eq_true_eq] at h
  have hr : lastDay holiday (filed.plus 180) ≤ (filed.plus 180).plus 31 := Day.rollPast_le _ _ _
  have hy := (plusMonths_bounds filed).2.2.2.1.1
  have hle : redeem ≤ plusMonths filed 12 := by
    have h2 : redeem.n ≤ (lastDay holiday (filed.plus 180)).n := by simpa [LawCore.Day.le_def] using h.2
    simp only [LawCore.Day.le_def, LawCore.Day.plus] at *
    omega
  simp [s06_k_percent, hle]

/-! ### §§ 112.051–112.052 -/

/-- **The time to pay under protest is the time to claim a refund.** -/
theorem protest_within_refund_period (p : Protest) (h : s051 p = true) :
    s104_c_3 p.period p.payDay = true := by
  simp only [s051, s051_c, Bool.and_eq_true] at h
  exact h.2

/-- **No suit without a proper protest payment.** -/
theorem no_suit_without_protest (holiday : Holidays) (p : Protest) (filed : Day) (h : s051 p = false) :
    s052 holiday p filed = false := by
  simp [s052, h]

/-! ### § 321.203 -/

/-- **An in-person order settles it** for a retailer with several places, wherever
the item ships from or goes, unless (e) or (e-1) takes the sale. -/
theorem in_person_governs (g : Goods) (l : Loc) (hp : 2 ≤ g.placesInState)
    (hm : g.throughMarketplace = false) (he : s203_e g = none) (ho : g.orderedInPersonAt = some l) :
    s203_goods g = some l := by
  have h0 : (g.placesInState == 0) = false := beq_eq_false_iff_ne.mpr (by omega)
  have h1 : (g.placesInState == 1) = false := beq_eq_false_iff_ne.mpr (by omega)
  simp [s203_goods, s203_cd, h0, h1, hm, he, ho, hp]

/-- **The text can name no place.** A retailer with two stores takes an order on a
website (no place, no agent) and ships from a third party's depot: (b) is not for
it, (c) and (c-1) do not apply, (d) names neither, and (e)(1)–(3) are not met. -/
theorem website_order_gap :
    consummatedAt (.goods { placesInState := 2, fromElsewhere := true, destination := some plano })
      = none := by decide

/-- (g-1) names no place for a call from Austin to Waco billed to an address in
neither. -/
theorem per_call_gap : consummatedAt (.telecomPerCall austin waco plano) = none := by decide

/-- **(b) and (e-1) give two places** for a marketplace sale by a seller with one
store: (b) says "all" its retail sales are consummated there "except as provided
by Subsection (e)"; (e-1) says the destination. -/
theorem marketplace_two_answers :
    consummatedAt (.goods { placesInState := 1, onlyPlace := some austin, destination := some plano })
      = some austin ∧
    consummatedAt (.goods {
      placesInState := 1, onlyPlace := some austin, destination := some plano,
      throughMarketplace := true }) = some plano := by decide

namespace CaseLaw

/-- `s07_b`, `small_special_city_two_answers`. -/
def smallSpecialCity : OpenQuestion where
  sections := [(.TX, "26.07"), (.TX, "26.012")]
  question := "Must a municipality of under 30,000 that is a special taxing unit hold an \
    election under § 26.07(b) for a rate above its voter-approval rate but not above its de \
    minimis rate? The first part of (b) names special taxing units; the second names such a \
    municipality 'regardless of whether it is a special taxing unit'."
  assumed := "No: the second part governs it, so the de minimis rate shields it."

/-- `s07_b`, `large_city_two_answers`. -/
def largeOrdinaryCity : OpenQuestion where
  sections := [(.TX, "26.07")]
  question := "A municipality of 30,000 or more that is not a special taxing unit is named by both \
    parts of § 26.07(b), the second as 'a taxing unit other than a special taxing unit'. Does a \
    rate above its voter-approval rate but not above its de minimis rate call for an election?"
  assumed := "Yes: the first part, which names it by population, governs."

/-- `s07_c_orderTimely`. -/
def orderDayOnHoliday : OpenQuestion where
  sections := [(.TX, "26.07"), (.TX, "1.06")]
  question := "When the 71st day before the November election is a legal holiday, may the order \
    calling a § 26.07 election issue on the next business day?"
  assumed := "Yes: § 1.06 reaches the last day to issue the order."

/-- `s06_b_deliveredInTime`. -/
def thirtyDaysFromWhat : OpenQuestion where
  sections := [(.TX, "32.06")]
  question := "From what day does the collector have 'within 30 days' under § 32.06(b) to deliver \
    the receipt and certified statement to the transferee?"
  assumed := "From the day the transferee pays."

/-- `s06_release`. -/
def releaseWithoutNotice : OpenQuestion where
  sections := [(.TX, "32.06")]
  question := "May the holder of a recorded preexisting lien obtain a release of a transferred tax \
    lien under § 32.06(f) or (f-1) before any notice of delinquency is sent, when the right is one to \
    obtain it 'within six months after the date on which the notice is sent'?"
  assumed := "No: without a notice there is no period and no right to a release."

/-- `s06_e2_default`. -/
def graceDayOnWeekend : OpenQuestion where
  sections := [(.TX, "32.06"), (.TX, "1.06"), (.GV, "311.014")]
  question := "When the 10th day after an installment is due is a weekend or holiday, may default \
    interest be charged under § 32.06(e-2) on an installment paid on the next business day?"
  assumed := "Yes: the 10th day is not carried forward."

/-- `s06_i`. -/
def foreclosureBarOnWeekend : OpenQuestion where
  sections := [(.TX, "32.06"), (.GV, "311.014")]
  question := "When the year of § 32.06(i) ends on a weekend or holiday, does Gov't Code \
    § 311.014(b) keep a judicial foreclosure barred through the next business day?"
  assumed := "No: suit may be filed on any day after the first anniversary."

/-- `s06_f_noticeDeadline`. -/
def firstDayOfDelinquency : OpenQuestion where
  sections := [(.TX, "32.06")]
  question := "Is the first day a transferred tax lien loan is delinquent the first 'day of \
    delinquency' in counting the 120th under § 32.06(f)?"
  assumed := "Yes: the 120th day is 119 days after it."

/-- `s06_k_percent`. -/
def firstYearOnWeekend : OpenQuestion where
  sections := [(.TX, "32.06"), (.TX, "1.06")]
  question := "When the first anniversary of the purchaser's deed is a weekend or holiday, does a \
    redemption on the next business day under § 32.06(k) cost 125 percent (the first year carried \
    forward) or 150 percent of the purchase price?"
  assumed := "150 percent: the weekend rule moves the last day to redeem, not the end of the first \
    year."

/-- `s052_b_lastDay`. -/
def suitDayOnWeekend : OpenQuestion where
  sections := [(.TX, "112.052"), (.GV, "311.014")]
  question := "When the 90th day after a protest payment is a weekend or holiday, is a § 112.052 \
    suit filed on the next business day in time?"
  assumed := "Yes: Gov't Code § 311.014(b) extends the period."

/-- `s052_c`. -/
def counterclaimDayOnWeekend : OpenQuestion where
  sections := [(.TX, "112.052"), (.GV, "311.014")]
  question := "When the 30th day before trial is a weekend or holiday, may the state file a \
    § 112.052(c) counterclaim on the next business day?"
  assumed := "No: a day counted back from trial stays where it falls."

/-- `isPlaceOfBusiness`: the two routes of § 321.002(a)(3). -/
def threeOrdersAlone : OpenQuestion where
  sections := [(.TX, "321.002")]
  question := "Must a location at which the retailer receives three or more orders in a calendar \
    year also have been established 'for the purpose of receiving orders' to be a place of \
    business under § 321.002(a)(3)?"
  assumed := "No: the purpose and the three orders are alternative routes."

/-- `isPlaceOfBusiness`: who operates. Combs v. City of Webster (n.7) left it open. -/
def threeOrdersOperator : OpenQuestion where
  sections := [(.TX, "321.002")]
  question := "Must a location that receives three or more orders in a calendar year also be \
    'operated by the retailer or the retailer's agent or employee' to be a place of business?"
  assumed := "No: 'includes any location at which three or more orders are received' asks nothing \
    else."

/-- `takenOutByB`. -/
def functionsToAvoid : OpenQuestion where
  sections := [(.TX, "321.002")]
  question := "Do significant business services save a processing location that the comptroller \
    determines 'functions' to avoid the tax, when § 321.002(a)(3)(B)'s saving sentence speaks only \
    of whether it 'exist[s]' to avoid or to rebate?"
  assumed := "No: they answer only the two findings about why it exists."

/-- `marketplace_two_answers`. -/
def marketplaceOnePlace : OpenQuestion where
  sections := [(.TX, "321.203")]
  question := "Is a marketplace sale by a seller with one place of business in Texas consummated \
    at that place (§ 321.203(b)) or at the destination (§ 321.203(e-1))?"
  assumed := "At the destination: (e-1) governs."

/-- `s203_goods`. -/
def eAgainstD : OpenQuestion where
  sections := [(.TX, "321.203")]
  question := "When a retailer with several places of business meets § 321.203(e) and (c-1) or (d) \
    also names a place, which governs? Only (b) says 'except as provided by Subsection (e)'."
  assumed := "(e) governs."

/-- `website_order_gap`. -/
def orderWithNoPlace : OpenQuestion where
  sections := [(.TX, "321.203")]
  question := "Where is a sale consummated when a retailer with several places of business receives \
    the order at none of them, no agent took it, the item ships from a location that is not one, \
    and § 321.203(e)(1)-(3) are not met?"
  assumed := "§ 321.203 names no place."

/-- `consummatedAt`. -/
def particularRules : OpenQuestion where
  sections := [(.TX, "321.203")]
  question := "Do the rules of § 321.203(f)-(k) and (n) for particular sales govern over (b), which \
    says 'all' of a one-place retailer's retail sales are consummated there 'except as provided by \
    Subsection (e)'?"
  assumed := "Yes: the rule for the particular sale governs."

def smallSpecialCity_statute : StatuteAnswer smallSpecialCity where
  citation := "Tex. Tax Code § 26.07(b)"
  code := .TX
  sect := "26.07"
  words := "or a municipality with a population of less than 30,000 regardless of whether it is a \
    special taxing unit adopts a tax rate that exceeds the greater of the taxing unit's \
    voter-approval tax rate or de minimis rate"
  holding := "No election is required. The words put a municipality under 30,000 under the greater-of \
    test whether or not it is a special taxing unit. If the first clause also caught such a \
    city at the voter-approval rate, 'regardless of whether it is a special taxing unit' would \
    do nothing."
  changed := false

theorem largeOrdinaryCity_settled : Settled largeOrdinaryCity := sorry
theorem releaseWithoutNotice_settled : Settled releaseWithoutNotice := sorry
theorem graceDayOnWeekend_settled : Settled graceDayOnWeekend := sorry
theorem foreclosureBarOnWeekend_settled : Settled foreclosureBarOnWeekend := sorry
theorem orderDayOnHoliday_settled : Settled orderDayOnHoliday := sorry
theorem thirtyDaysFromWhat_settled : Settled thirtyDaysFromWhat := sorry
theorem firstDayOfDelinquency_settled : Settled firstDayOfDelinquency := sorry
theorem firstYearOnWeekend_settled : Settled firstYearOnWeekend := sorry

def suitDayOnWeekend_statute : StatuteAnswer suitDayOnWeekend where
  citation := "Tex. Gov't Code § 311.014(b)"
  code := .GV
  sect := "311.014"
  words := "If the last day of any period is a Saturday, Sunday, or legal holiday, the period is \
    extended to include the next day that is not a Saturday, Sunday, or legal holiday."
  holding := "Yes. § 112.052(b) requires suit before the 91st day, so the 90th day is the last day of \
    the period and is extended. Chapter 311 applies to Title 2 through Tax Code § 101.002(a)."
  changed := false

theorem counterclaimDayOnWeekend_settled : Settled counterclaimDayOnWeekend := sorry

def threeOrdersAlone_ruling : Ruling threeOrdersAlone where
  citation := "Combs v. City of Webster, 311 S.W.3d 85, 96 (Tex. App.—Austin 2009, pet. denied)"
  opinion := 2106391
  court := .appeals
  words := "We hold that the Comptroller's interpreting tax code section 321.002(a)(3), such that a \
    location at which a retailer receives three or more orders during a calendar year can be a place \
    of business even without separate evidence that it is a location established \"for the purpose \
    of\" receiving orders for taxable items, is a reasonable interpretation."
  holding := "Three or more orders received in a calendar year can make a location a place of \
    business without separate proof that it was established to receive orders."
  changed := false
  currency := "The two sentences of the definition the opinion quotes are in the current \
    § 321.002(a)(3)(A) in the same words; (B) on processing locations and (C) on kiosks do not bear \
    on the question."

theorem threeOrdersOperator_settled : Settled threeOrdersOperator := sorry
theorem functionsToAvoid_settled : Settled functionsToAvoid := sorry

def marketplaceOnePlace_statute : StatuteAnswer marketplaceOnePlace where
  citation := "Tex. Tax Code § 321.203(e-1)"
  code := .TX
  sect := "321.203"
  words := "Except as otherwise provided by Subsection (f), (g), (g-1), (g-2), (g-3), (h), (i), (j), \
    (k), (m), or (n), a sale of a taxable item made by a marketplace seller through a \
    marketplace as provided by Section 151.0242 is consummated at the location in this state \
    to which the item is shipped or delivered"
  holding := "At the destination. (e-1) lists its own exceptions, and the one-place rule of (b) is not \
    among them. Applying (b) would defeat (e-1) for every one-place marketplace seller."
  changed := false

theorem eAgainstD_settled : Settled eAgainstD := sorry
theorem orderWithNoPlace_settled : Settled orderWithNoPlace := sorry
theorem particularRules_settled : Settled particularRules := sorry

end CaseLaw

end TxLaw.Rules.TX.ProtestSuitsLiensAndLocalRates
