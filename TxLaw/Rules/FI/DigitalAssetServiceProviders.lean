import TxLaw.Rules.Core

/-!
# Finance Code §§ 160.001–160.006 and Government Code §§ 403.701–403.708: digital assets

Three pieces of Texas law on virtual currency:

* Finance Code ch. 160 (H.B. 1666, 2023): what a digital asset service
  provider holding a money transmission license must do with customer funds;
* Business & Commerce Code §§ 12.001–12.004 and 9.1071 (H.B. 4474, 2021): what
  virtual currency is, who controls it, and who takes it free of other claims;
* Government Code §§ 403.701–403.708 (S.B. 21, 2025): the Texas Strategic
  Bitcoin Reserve.

The code has two sets of §§ 403.701–403.705: H.B. 103 of the same session
gave the same numbers to a bond and tax database. Every § 403.7xx here is the
one S.B. 21 added as Subchapter V.

From the official text as downloaded (current through the 89th Legislature,
2nd Called Session, 2025). Whether a business needs a money services license at
all is `TxLaw.Rules.FI.MoneyServices`.

**A reference to a repealed chapter.** § 160.003(a)(1) applies the chapter to a
provider that "holds a money transmission license under Subchapter D, Chapter
151". S.B. 895 of the same session repealed chapter 151 from the same day
chapter 160 took effect (1 September 2023). Read by the words alone, the chapter
reaches no one (`by_the_words_chapter_160_reaches_no_one`). The file reads the
reference as reaching a chapter 152 license: Gov't Code § 311.027 carries a
reference to "all reenactments, revisions, or amendments", and the Department of
Banking applies chapter 160 to chapter 152 licensees (memorandum 1037, 2025).
No court has decided it (`qCarry`).

Also stated rather than settled:
* a platform with no license is outside chapter 160 even if it should have one
  (`unlicensed_platform_is_outside`);
* § 160.005(a) puts a duty on an applicant, who holds no license yet and so is
  outside § 160.003 (`applicant_has_a_duty_outside_the_chapter`);
* § 160.004(g), read literally, lets a provider take back its own money only to
  the extent that money exceeds all customer deposits
  (`house_money_is_locked_by_the_words`).

Money is in cents. Not modelled: the definition of "digital asset"
(§ 160.001(4)); penalties under § 160.005(c), which borrows the penalty
subchapter of repealed chapter 151; confidentiality and examination
(§ 160.005(d)); digital assets in trusts (Prop. Code § 113.031) and virtual
currency as a political contribution (1 Tex. Admin. Code § 22.37);
commission rules (§ 160.006); perfection and priority of security interests in
virtual currency beyond § 9.1071 (§§ 9.310–9.314, 9.331); skimmers on "virtual
currency terminals" (B&CC ch. 607A); seizure and forfeiture (Code Crim. Proc.
ch. 59); fiduciary access to digital assets (Estates Code ch. 2001);
registration of large electric loads used for mining (Util. Code § 39.361);
money laundering (Penal Code ch. 34, another block); federal law, which is out
of scope. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.FI.DigitalAssetServiceProviders

def cites : List (Code × String) :=
  [(.FI, "160.001"), (.FI, "160.003"), (.FI, "160.004"), (.FI, "160.005"), (.FI, "160.006"),
   (.FI, "31.002"), (.BC, "12.001"), (.BC, "12.003"), (.BC, "12.004"), (.BC, "9.1071"),
   (.GV, "311.027"), (.GV, "311.014"), (.FI, "1.002"), (.GV, "403.701"), (.GV, "403.703"),
   (.GV, "403.704"), (.GV, "403.705"), (.GV, "403.706"), (.GV, "403.708")]

#guard citesExist cites

/-! ## 1. Who chapter 160 reaches (§§ 160.001, 160.003) -/

/-- A business, as §§ 160.001(6) and 160.003 ask about it. -/
structure Platform where
  /-- § 160.001(6): an electronic platform that "facilitates the trading of
  digital assets on behalf of a digital asset customer". -/
  tradesForCustomers : Bool
  /-- § 160.001(6): "and maintains custody of the customer's digital assets". -/
  holdsCustomerAssets : Bool
  /-- A money transmission license under chapter 152. -/
  moneyTransmissionLicense : Bool := false
  /-- Had a license under Subchapter D of chapter 151 before its repeal. -/
  licenseUnderChapter151 : Bool := false
  /-- § 160.003(a): "doing business in this state". -/
  doingBusinessInTexas : Bool := true
  /-- § 160.003(a)(2)(A): digital asset customers in Texas. -/
  texasCustomers : Nat := 0
  /-- § 160.003(a)(2)(B): customer funds (§ 160.001(2)), wherever the customers are. -/
  customerFunds : Cents := 0
  /-- § 160.003(b)(1): a state or national bank (§ 31.002). -/
  bank : Bool := false
  /-- § 160.003(b)(2): excluded by commission rule or commissioner's order. -/
  excludedByRuleOrOrder : Bool := false
  /-- § 160.005(a): applying for a new money transmission license. -/
  applyingForLicense : Bool := false
  deriving DecidableEq, Repr

/-- § 160.001(6): "digital asset service provider". Both halves are needed. -/
def isProvider (p : Platform) : Bool := p.tradesForCustomers && p.holdsCustomerAssets

/-- § 160.003(a)(2): more than 500 Texas customers, or at least $10 million. -/
def meetsSize (p : Platform) : Bool :=
  decide (500 < p.texasCustomers) || decide (10_000_000_00 ≤ p.customerFunds)

/-- § 160.003(b) -/
def excluded (p : Platform) : Bool := p.bank || p.excludedByRuleOrOrder

/-- § 160.003 with its license requirement read as a chapter 152 license (`qCarry`). -/
def applies (p : Platform) : Bool :=
  isProvider p && p.doingBusinessInTexas && p.moneyTransmissionLicense && meetsSize p &&
    !excluded p

/-- Chapter 160 took effect on 1 September 2023. -/
def inForceOn (d : Day) : Bool := decide (date 2023 9 1 ≤ d)

/-- § 160.003 on day `d`, the reference carried to chapter 152; `none` before
the chapter existed. -/
def appliesOn (d : Day) (p : Platform) : Option Bool :=
  if inForceOn d then some (applies p) else none

/-- § 160.003 by its words: the license must be one "under Subchapter D, Chapter
151", and from 1 September 2023 there is none (S.B. 895 § 3.01 repealed the
chapter; § 4.01(a) turned its licenses into chapter 152 licenses). -/
def appliesByTheWordsOn (d : Day) (p : Platform) : Bool :=
  inForceOn d && isProvider p && p.doingBusinessInTexas &&
    (p.licenseUnderChapter151 && decide (d < date 2023 9 1)) && meetsSize p && !excluded p

/-! ## 2. Customer funds (§ 160.004(a), (b), (g)) -/

/-- § 160.004(b): how customer funds are kept. -/
inductive Accounts where
  /-- (b)(1): separate accounts for obligations to each customer. -/
  | separate
  /-- (b)(2): an omnibus account holding only customers' digital assets. -/
  | omnibusCustomersOnly
  /-- Any other arrangement, such as one holding the provider's assets too. -/
  | other
  deriving DecidableEq, Repr

/-- How a provider keeps what customers deposit. -/
structure Custody where
  /-- The provider's own funds, assets or property kept with customer funds. -/
  ownFundsMixedIn : Cents := 0
  /-- § 160.004(g): put there "for the purpose of facilitating trade and
  operational needs". -/
  ownFundsForOperations : Bool := false
  /-- § 160.004(a)(2): customer funds secure or guarantee a transaction of
  someone other than the contributing customer. -/
  securesOthersTransactions : Bool := false
  /-- § 160.004(a)(3): kept so that a customer may be unable to withdraw fully. -/
  withdrawalMayFail : Bool := false
  accounts : Accounts := .separate
  deriving DecidableEq, Repr

/-- The subdivisions of § 160.004(a)–(b) this custody breaks. (b) speaks of
funds "not subject to the requirements of Chapter 151"; the model asks it of
all of them. -/
def custodyBreaches (c : Custody) : List String :=
  (if 0 < c.ownFundsMixedIn && !c.ownFundsForOperations then ["160.004(a)(1)"] else []) ++
  (if c.securesOthersTransactions then ["160.004(a)(2)"] else []) ++
  (if c.withdrawalMayFail then ["160.004(a)(3)"] else []) ++
  (if c.accounts = .other then ["160.004(b)"] else [])

/-- The breaches that count: only of a provider the chapter reaches. -/
def violations (p : Platform) (c : Custody) : List String :=
  if applies p then custodyBreaches c else []

/-- The provider's own money kept with customers' money under (g). -/
structure HouseFunds where
  /-- What the provider put in. -/
  added : Cents
  /-- What is in the combined pot now. -/
  balance : Cents
  /-- "the amount deposited with the digital asset service provider by or for
  digital asset customers" -/
  customerDeposits : Cents
  deriving DecidableEq, Repr

/-- § 160.004(g), literally: "may only withdraw or assert a claim on that
amount to the extent that amount exceeds the amount deposited ... by or for
digital asset customers", where "that amount" is the provider's own. -/
def houseWithdrawableByWords (h : HouseFunds) : Cents := h.added - h.customerDeposits

/-- The other reading: the provider may take what the pot holds beyond the
customers' deposits, up to what it put in (`qHouse`). -/
def houseWithdrawableAsSurplus (h : HouseFunds) : Cents :=
  min h.added (h.balance - h.customerDeposits)

/-! ## 3. Accounting, report and audit (§ 160.004(c)–(f), (h)) -/

/-- § 160.004(c): the plan. -/
structure Plan where
  /-- (1): months between the customer's chances to view; 0 if never. -/
  monthsBetweenViews : Nat
  /-- (1)(A) -/
  showsLiabilities : Bool
  /-- (1)(B) -/
  showsHoldings : Bool
  /-- (2): an auditor can view a pseudonymized version at any time. -/
  auditorAnyTime : Bool
  deriving DecidableEq, Repr

/-- § 160.004(f): an audit under the Sarbanes-Oxley Act of the provider, or of
a parent that includes the provider, stands in for (c)(2), (d)(1), (d)(2) and
(d)(4). -/
def planSufficient (p : Plan) (soxAudit : Bool := false) : Bool :=
  decide (0 < p.monthsBetweenViews) && decide (p.monthsBetweenViews ≤ 3) &&
    p.showsLiabilities && p.showsHoldings && (p.auditorAnyTime || soxAudit)

/-- § 160.004(e): who may attest. -/
structure Auditor where
  independent : Bool
  cpaLicensedInUS : Bool
  appliesAicpaStandards : Bool
  deriving DecidableEq, Repr

def auditorQualifies (a : Auditor) : Bool :=
  a.independent && a.cpaLicensedInUS && a.appliesAicpaStandards

/-- § 160.004(d): what the yearly report carries. -/
structure Report where
  /-- (1) -/
  liabilityAttestation : Bool := false
  /-- (2) -/
  assetEvidence : Bool := false
  /-- (3) -/
  planCopy : Bool := false
  /-- (4), by an auditor who meets (e). -/
  auditorAttestation : Bool := false
  /-- (f): a Sarbanes-Oxley audit is filed. -/
  soxAudit : Bool := false
  deriving DecidableEq, Repr

/-- § 160.004(d), (f). The copy of the plan is not excused by (f). -/
def reportComplete (r : Report) : Bool :=
  (r.soxAudit || (r.liabilityAttestation && r.assetEvidence && r.auditorAttestation)) &&
    r.planCopy

/-- § 160.004(d): "Not later than the 90th day after the end of each fiscal year".
The day the statute counts to; `reportLastTimelyDay` applies the weekend rule. -/
def reportDue (fiscalYearEnd : Nat) : Nat := fiscalYearEnd + 90

/-- Gov't Code § 311.014(b), which Fin. Code § 1.002 applies to this code: if the
90th day is a Saturday, Sunday or legal holiday, the report is timely on the next
day that is none of these. Arguments and result are `Day` numbers. -/
def reportLastTimelyDay (holiday : Holidays) (fiscalYearEnd : Nat) : Nat :=
  ((⟨reportDue fiscalYearEnd⟩ : Day).rollPast fun d => isWeekend d || holiday d).n

/- The fiscal year ending 30 June 2025: day 90 is Sunday 28 September. -/
#guard reportDue (date 2025 6 30).n = (date 2025 9 28).n
#guard reportLastTimelyDay noHolidays (date 2025 6 30).n = (date 2025 9 29).n

/-- § 160.005(a), second sentence: an applicant for a new license files the
§ 160.004(d) report. It speaks to a provider with no license yet. § 160.003(b)
still applies: "This chapter does not apply to" a bank or an excluded entity. -/
def applicantMustReport (p : Platform) : Bool :=
  isProvider p && p.applyingForLicense && !excluded p

#guard !applicantMustReport { tradesForCustomers := true, holdsCustomerAssets := true,
                              applyingForLicense := true, excludedByRuleOrOrder := true }
#guard !applicantMustReport { tradesForCustomers := true, holdsCustomerAssets := true,
                              applyingForLicense := true, bank := true }

/-- § 160.005(b): may the license be suspended or revoked for these custody
facts? § 160.004(h) lets the commissioner waive a requirement. -/
def maySuspendLicense (p : Platform) (c : Custody) (waived : Bool := false) : Bool :=
  !(violations p c).isEmpty && !waived

/-! ## 4. Virtual currency as property (B&CC §§ 12.001–12.004, 9.1071) -/

/-- A digital representation of value, as § 12.001 sorts it. -/
structure Value where
  /-- (1)(A): used as a medium of exchange, unit of account, or store of value. -/
  usedAsMoney : Bool
  /-- (1)(B): it is legal tender. -/
  legalTender : Bool := false
  /-- (2)(A): affinity or rewards value that cannot be taken or exchanged for
  legal tender, bank credit or virtual currency. -/
  closedRewards : Bool := false
  /-- (2)(B): issued by a game publisher and used solely within its games. -/
  inGameOnly : Bool := false
  deriving DecidableEq, Repr

/-- § 12.001: "virtual currency". -/
def isVirtualCurrency (v : Value) : Bool :=
  v.usedAsMoney && !v.legalTender && !v.closedRewards && !v.inGameOnly

/-- § 12.004(a): the powers that make up control. (b): a power may be exclusive
although the protocol limits it or the person agreed to share it. -/
structure Powers where
  /-- (1)(A) -/
  takesBenefit : Bool
  /-- (1)(B) -/
  exclusivelyPreventsOthers : Bool
  /-- (1)(C) -/
  exclusivelyTransfers : Bool
  /-- (2): can readily identify itself as having them (name, key, account number). -/
  canIdentifyItself : Bool
  deriving DecidableEq, Repr

/-- § 12.004; a secured party has control the same way (§ 9.1071). -/
def hasControl (p : Powers) : Bool :=
  p.takesBenefit && p.exclusivelyPreventsOthers && p.exclusivelyTransfers && p.canIdentifyItself

/-- One who takes virtual currency that someone else claims. -/
structure Purchase where
  forValue : Bool
  powers : Powers
  /-- § 12.003(g)(1) -/
  knowsOfClaim : Bool := false
  /-- § 12.003(g)(2): aware of facts showing a significant probability of a claim. -/
  awareOfRedFlags : Bool := false
  /-- § 12.003(g)(2): and deliberately avoids the information. -/
  avoidsFindingOut : Bool := false
  /-- § 12.003(h): a financing statement is on file. It is not notice. -/
  financingStatementFiled : Bool := false
  deriving DecidableEq, Repr

/-- § 12.003(g)–(h). -/
def hasNotice (p : Purchase) : Bool :=
  p.knowsOfClaim || (p.awareOfRedFlags && p.avoidsFindingOut)

/-- § 12.003(a)(2), (e), (f): a qualifying purchaser takes free of the adverse claim. -/
def takesFreeOfClaim (p : Purchase) : Bool := p.forValue && hasControl p.powers && !hasNotice p

/-! ## 5. The Texas Strategic Bitcoin Reserve (Gov't Code §§ 403.701–403.708) -/

/-- § 403.703(a)(3): how the reserve comes to have a coin. -/
inductive Source where
  | boughtWithReserveMoney
  | fork
  | airdrop
  deriving DecidableEq, Repr

/-- § 403.704: may the reserve take it? Only purchases must show an average
market capitalization of "at least $500 billion over the most recent 24-month
period" (whole dollars). -/
def reserveMayTake (s : Source) (averageCap24Months : Nat) : Bool :=
  match s with
  | .boughtWithReserveMoney => decide (500_000_000_000 ≤ averageCap24Months)
  | .fork | .airdrop => true

/-- The same, from 20 June 2025, when S.B. 21 took effect; `none` before. -/
def reserveMayTakeOn (d : Day) (s : Source) (averageCap24Months : Nat) : Option Bool :=
  if date 2025 6 20 ≤ d then some (reserveMayTake s averageCap24Months) else none

/-- § 403.705(b): a "qualified liquidity provider". -/
structure LiquidityProvider where
  /-- (1) -/
  licensedOrRegulated : Bool
  /-- (2) -/
  auditedStatements : Bool
  /-- (3) -/
  yearsTradingDigitalAssets : Nat
  /-- (4) -/
  texasOfficeAndPrincipal : Bool
  /-- (5) -/
  certified : Bool
  deriving DecidableEq, Repr

def qualifiedLiquidityProvider (p : LiquidityProvider) : Bool :=
  p.licensedOrRegulated && p.auditedStatements && decide (5 ≤ p.yearsTradingDigitalAssets) &&
    p.texasOfficeAndPrincipal && p.certified

/-- §§ 403.703(f), 403.706(a): may reserve money go to the state treasury? Only
if a law authorizes it, or temporarily for cash management under § 403.092. -/
def mayMoveToTreasury (authorizedByLaw temporaryCashManagement : Bool) : Bool :=
  authorizedByLaw || temporaryCashManagement

/-- § 403.708: the comptroller reports by December 31 of each even-numbered year. -/
def reserveReportYear (year : Nat) : Bool := year % 2 == 0

/-! ## 6. Dated rules

`appliesOn` and `reserveMayTakeOn` carry their own dates. Chapter 160 has not
been amended; ch. 12 dates from 2021; the reserve sections were added in 2025. -/

def versioned : List (Code × String) := cites

/-! ## 7. What follows from the text -/

theorem by_the_words_chapter_160_reaches_no_one (d : Day) (p : Platform) :
    appliesByTheWordsOn d p = false := by
  unfold appliesByTheWordsOn inForceOn
  by_cases h : date 2023 9 1 ≤ d
  · have h' : ¬ d < date 2023 9 1 := Nat.not_lt.mpr h
    simp [h']
  · simp [h]

/-- No license, no chapter 160, however large the platform. -/
theorem unlicensed_platform_is_outside (p : Platform)
    (h : p.moneyTransmissionLicense = false) : applies p = false := by
  simp [applies, h]

/-- 501 Texas customers are enough and 500 are not; $10 million in funds is
enough with no Texas customer counted. -/
theorem size_thresholds :
    meetsSize { tradesForCustomers := true, holdsCustomerAssets := true,
                texasCustomers := 500 } = false ∧
    meetsSize { tradesForCustomers := true, holdsCustomerAssets := true,
                texasCustomers := 501 } = true ∧
    meetsSize { tradesForCustomers := true, holdsCustomerAssets := true,
                customerFunds := 10_000_000_00 } = true := by decide

/-- A platform that trades but never holds the assets is not a provider. -/
theorem non_custodial_platform_is_not_a_provider (p : Platform)
    (h : p.holdsCustomerAssets = false) : applies p = false := by
  simp [applies, isProvider, h]

theorem applicant_has_a_duty_outside_the_chapter :
    let p : Platform := { tradesForCustomers := true, holdsCustomerAssets := true,
                          applyingForLicense := true }
    applicantMustReport p = true ∧ applies p = false := by decide

/-- While customers' deposits are at least what the provider added, the words
let it take nothing back, even with the whole amount to spare. -/
theorem house_money_is_locked_by_the_words :
    let h : HouseFunds := { added := 1_000_00, balance := 51_000_00, customerDeposits := 50_000_00 }
    houseWithdrawableByWords h = 0 ∧ houseWithdrawableAsSurplus h = 1_000_00 := by decide

/-- A financing statement on file does not stop a purchaser taking free. -/
theorem filing_is_not_notice (p : Purchase) :
    takesFreeOfClaim { p with financingStatementFiled := true } =
      takesFreeOfClaim { p with financingStatementFiled := false } := rfl

/-- Coins from a fork or airdrop need no market capitalization. -/
theorem forks_and_airdrops_have_no_floor (cap : Nat) :
    reserveMayTake .fork cap = true ∧ reserveMayTake .airdrop cap = true := ⟨rfl, rfl⟩

/-! ## Questions for case law -/

def qCarry : OpenQuestion where
  sections := [(.FI, "160.003"), (.FI, "160.005"), (.GV, "311.027")]
  question := "Do §§ 160.003 and 160.005, which speak of a license under chapter 151, apply to a \
    license under chapter 152, which replaced it?"
  assumed := "Yes (`applies`), by Gov't Code § 311.027 and the Department's practice."

def qApplicant : OpenQuestion where
  sections := [(.FI, "160.003"), (.FI, "160.005")]
  question := "Must an applicant file the § 160.004(d) report when § 160.003 applies the chapter \
    only to license holders of a certain size? Do the size thresholds limit § 160.005(a), whose \
    first sentence makes compliance a condition of obtaining any money transmission license?"
  assumed := "Every provider applying for a new license files it, whatever its size, unless \
    § 160.003(b) excludes it (`applicantMustReport`)."

def qHouse : OpenQuestion where
  sections := [(.FI, "160.004")]
  question := "In § 160.004(g), is \"that amount\", which must exceed customer deposits before \
    the provider may withdraw, its own contribution or the combined pot?"
  assumed := "Not decided by the file: `houseWithdrawableByWords` takes the words literally and \
    `houseWithdrawableAsSurplus` the combined pot."

def qOtherFunds : OpenQuestion where
  sections := [(.FI, "160.004")]
  question := "§ 160.004(b) governs customer funds \"not subject to the requirements of Chapter \
    151\". Which funds does that leave out now?"
  assumed := "The model asks (b) of all customer funds (`custodyBreaches`)."

namespace CaseLaw

theorem qCarry_settled : Settled qCarry := sorry

theorem qApplicant_settled : Settled qApplicant := sorry

theorem qHouse_settled : Settled qHouse := sorry

theorem qOtherFunds_settled : Settled qOtherFunds := sorry

end CaseLaw

end TxLaw.Rules.FI.DigitalAssetServiceProviders
