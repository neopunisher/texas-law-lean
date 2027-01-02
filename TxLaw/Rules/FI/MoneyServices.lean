import TxLaw.Rules.Core

/-!
# Finance Code §§ 152.001–152.412: money services (money transmission and currency exchange)

The Money Services Modernization Act: who needs a license, who is exempt, what
a licensee must hold, how fast it must act, and what happens without one.
From the official text as downloaded (current through the 89th Legislature,
2nd Called Session, 2025). Chapter 152 took effect on 1 September 2023 and
repealed chapter 151 (S.B. 895, §§ 3.01, 5.01). Chapter 151 is **not**
modelled: a dated rule answers `none` for an earlier day.

**Two readings of "money".** A definition takes `money : Asset → Bool`.

* `isMoney` is the words of § 152.003(19): currency, a claim convertible into
  currency, and stablecoin that is pegged, "fully backed by assets held in
  reserve" and redeemable.
* `isMoneyAsDepartment` is the Texas Department of Banking's published position
  (Supervisory Memorandum 1037, rev. 28 January 2025): a redeemable pegged
  stablecoin stays within the Act even if the issuer "does not in fact hold
  sufficient sovereign currency in reserve". An agency position, not a holding.

**"Money transmission services" is not defined** in chapter 152. The file takes
the Department's reading (memorandum 1037, note 5, carried over from former
§ 151.301(b)(4)): money is received and there is a reciprocal promise to make
money or monetary value available at a later time or a different location.

**What the text does not do**, stated as theorems rather than filled in:
* holding or trading only bitcoin and the like is not money transmission
  (`bitcoin_only_custody_needs_no_license`);
* exchanging cryptocurrency for dollars is not "currency exchange"
  (`crypto_for_dollars_is_not_currency_exchange`);
* § 152.302(b)(3), read alone, excuses a refund that § 152.302(c) requires on one
  reading of (c) and not on another (`refund_b3_and_c_disagree`, `qRefund`);
* "in this state" turns on the address given for an online request, not on
  where the person is (`online_location_is_the_address`);
* an unlicensed person who corrects a first violation in time, with no pattern
  and no wilful disregard, faces no administrative penalty
  (`first_corrected_violation_has_no_fine`).

Money is in cents. There is no chapter on cryptocurrency kiosks in the corpus:
two bills were filed in the 89th Legislature and neither was enacted
(Department testimony, 2026); a kiosk is judged by what it does with money.

Not modelled: the application, investigation and approval procedure and the
yearly fee and license expiry (§§ 152.103–152.109, 152.151–152.153 except the
control percentages and key-individual deadlines); examination and
confidentiality; liability of the licensee and its delegate contracts
(§§ 152.251, 152.252); name and address disclosure (§ 152.253); timely
transmission (§ 152.301); Bank Secrecy Act reports (§ 152.206); the form of the
security (§ 152.354); injunctions, cease and desist, consent, suspension,
removal and emergency orders and hearing procedure (§§ 152.401–152.406,
152.409–152.413, 152.451) except mandatory revocation (§ 152.403(a));
commission rules in 7 Tex. Admin. Code ch. 33; Finance Code ch. 278; the
aggregation of relatives' shares (§ 152.061(c)); federal law, including the
Bank Secrecy Act, FinCEN registration, the GENIUS Act and any preemption
(§ 152.059), which is out of scope. Also not reached: a business that takes a
token that is not money and hands back or forwards a stablecoin
(`receivesForTransmission` looks only at what is received; see
`qStoredValue`). The weekend and holiday rule of Gov't Code § 311.014(b) is not
applied to the 30 days of § 152.407(a)(1), which are given as a count of days
since the notice. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.FI.MoneyServices

def cites : List (Code × String) :=
  [(.FI, "152.003"), (.FI, "152.004"), (.FI, "152.061"), (.FI, "152.101"), (.FI, "152.102"),
   (.FI, "152.153"), (.FI, "152.201"), (.FI, "152.203"), (.FI, "152.204"), (.FI, "152.205"),
   (.FI, "152.207"), (.FI, "152.254"), (.FI, "152.302"), (.FI, "152.303"), (.FI, "152.305"),
   (.FI, "152.351"), (.FI, "152.352"), (.FI, "152.353"), (.FI, "152.355"), (.FI, "152.356"),
   (.FI, "152.403"), (.FI, "152.407"), (.FI, "152.408"), (.GV, "311.005"), (.GV, "311.014"),
   (.FI, "1.002")]

#guard citesExist cites

/-! ## 1. Types: assets, customers, dealings, people -/

/-- What a digital token is like, as § 152.003(19) asks. The default, every
field false, is a token such as bitcoin or ether. -/
structure Token where
  /-- (19)(A): "is pegged to a sovereign currency" -/
  pegged : Bool := false
  /-- (19)(B): "is fully backed by assets held in reserve" -/
  fullyBacked : Bool := false
  /-- (19)(C): the holder has "the right to redeem the stablecoin for sovereign
  currency from the issuer" -/
  redeemable : Bool := false
  deriving DecidableEq, Repr

/-- What is received from or given to a customer. -/
inductive Asset where
  /-- § 152.003(9): coin and paper money of a government, designated as legal tender. -/
  | currency
  /-- § 152.003(19): "a claim that can be converted into currency through a
  financial institution, electronic payments network, or other formal or
  informal payment system", such as a bank transfer or card funds. -/
  | claim
  /-- A digital token. -/
  | token (t : Token)
  deriving DecidableEq, Repr

def bitcoin : Asset := .token {}
def stablecoin : Asset := .token { pegged := true, fullyBacked := true, redeemable := true }
/-- A pegged, redeemable stablecoin whose reserve falls short. -/
def underReserved : Asset := .token { pegged := true, redeemable := true }

/-- § 152.003(19), the words. "The term includes stablecoin that ..." is a term
of enlargement (Gov't Code § 311.005(13)); the file assumes no other token is a
"claim that can be converted into currency" (`qOtherTokens`). -/
def isMoney : Asset → Bool
  | .currency => true
  | .claim => true
  | .token t => t.pegged && t.fullyBacked && t.redeemable

/-- The Department's reading (memorandum 1037): a shortfall in the reserve does
not take a pegged, redeemable stablecoin out of the Act. -/
def isMoneyAsDepartment : Asset → Bool
  | .currency => true
  | .claim => true
  | .token t => t.pegged && t.redeemable

/-- Where the person who asks for the transaction is (§ 152.003(16)). -/
structure Customer where
  /-- The transaction is requested in person. -/
  inPerson : Bool := false
  /-- (16)(A): "a physical location within this state". -/
  atTexasLocation : Bool := false
  /-- (16)(B)(i): the residential address (individual) or principal place of
  business or other address (entity) the person gave is in Texas. -/
  givenAddressInTexas : Bool := false
  /-- (16)(B)(ii): records the provider has, such as an account address, place
  the person in Texas. -/
  recordsPointToTexas : Bool := false
  deriving DecidableEq, Repr

/-- § 152.003(16), "in this state". For an online or phone request the text says
the determination is "based on" the information given and "any records"; the
file counts either one pointing to Texas (`qLocation`). -/
def inThisState (c : Customer) : Bool :=
  if c.inPerson then c.atTexasLocation else c.givenAddressInTexas || c.recordsPointToTexas

/-- One kind of dealing between a business and a customer. -/
structure Dealing where
  customer : Customer := { givenAddressInTexas := true }
  /-- What the business receives from the customer. -/
  receives : Option Asset := none
  /-- § 152.003(33): "receiving money or monetary value in the United States".
  The services themselves may occur outside it. -/
  receivedInUnitedStates : Bool := true
  /-- It keeps a balance the customer can later withdraw or spend. -/
  holdsForCustomer : Bool := false
  /-- It sends what it received, or its value, to another person or place for
  the customer: a payee, another user, or a third-party exchange. -/
  passesOn : Bool := false
  /-- What it gives the customer from its own stock, later or somewhere else
  (for example into the customer's wallet). -/
  sendsBack : Option Asset := none
  /-- § 152.003(22)(A)(i): sells or issues payment instruments. -/
  sellsPaymentInstrument : Bool := false
  /-- § 152.003(22)(A)(ii): sells or issues stored value. -/
  sellsStoredValue : Bool := false
  /-- § 152.003(5), (30)(A): redeemable only for the issuer's (or affiliate's or
  franchisee's) goods or services. -/
  closedLoop : Bool := false
  /-- § 152.003(30)(B), (34): not sold to the public; a loyalty, rewards or
  promotional program. -/
  loyaltyOnly : Bool := false
  /-- § 152.003(31): receives money under contract to deliver wages, payroll
  taxes, benefit plan payments or authorized deductions (not an employer's own
  payroll, not a professional employer organization). -/
  payrollProcessing : Bool := false
  /-- § 152.003(22)(C): provides "solely ... online or telecommunications
  services or network access". -/
  onlyNetworkAccess : Bool := false
  /-- § 152.101(b), § 152.102(b): a fee. -/
  fee : Bool := false
  /-- A spread or markup in the price. -/
  spread : Bool := false
  /-- Any other compensation it receives or expects, directly or indirectly
  (interest on balances, referral payments). -/
  indirectCompensation : Bool := false
  /-- § 152.101(a): advertises, solicits or holds itself out as transmitting money. -/
  holdsOutTransmission : Bool := false
  /-- § 152.102(a): advertises, solicits or holds itself out as exchanging currency. -/
  holdsOutExchange : Bool := false
  /-- § 152.003(10)(B): receives a negotiable instrument (Bus. & Com. Code § 3.104). -/
  receivesNegotiableInstrument : Bool := false
  /-- § 152.003(10): gives in return coin or paper money of another government. -/
  paysOtherGovernmentsCurrency : Bool := false
  /-- § 152.408(a)(2): the person knows it is engaging in the activity unlicensed. -/
  knowing : Bool := false
  deriving DecidableEq, Repr

/-- § 152.004(2): a payee's agent. -/
structure PayeeAgency where
  /-- The payment is for goods or services, "other than money transmission services". -/
  forGoodsOrServices : Bool
  /-- (A) -/
  writtenAgreement : Bool
  /-- (B) -/
  payeeHoldsAgentOut : Bool
  /-- (C): receipt by the agent is receipt by the payee. -/
  payorDischarged : Bool
  /-- (C): "no risk of loss to the payor if the agent fails to remit". -/
  noRiskToPayor : Bool
  /-- This dealing is the agent collecting and processing such a payment for the
  payee. § 152.101(c)(2) and § 152.102(c)(3) reach no further than the exemption. -/
  dealingIsCollection : Bool := false
  deriving DecidableEq, Repr

/-- § 152.004(3): an intermediary for an entity that owes the sender. -/
structure Intermediary where
  /-- (A) -/
  principalLicensedOrExempt : Bool
  /-- (B): the receipt names the principal as the transmitter. -/
  receiptNamesPrincipal : Bool
  /-- (C): the principal bears sole responsibility to the sender. -/
  principalBearsSoleRisk : Bool
  /-- This dealing is the intermediary "processing payments between" that
  principal and the sender's designated recipient. -/
  dealingIsThatProcessing : Bool := false
  deriving DecidableEq, Repr

/-- § 152.004(15): a service provider or agent of an entity exempt under (7). -/
structure BankAgent where
  /-- (A): written agreement naming the functions. -/
  writtenAgreement : Bool
  /-- (B): the exempt entity takes all risk of loss on receipt. -/
  bankBearsAllRisk : Bool
  /-- "solely to the extent that": in this dealing it acts "on behalf of" the
  exempt entity, under that agreement. -/
  dealingOnBehalfOfBank : Bool := false
  deriving DecidableEq, Repr

/-- The business, its licenses, and what § 152.004 asks about it. -/
structure Business where
  moneyTransmissionLicense : Bool := false
  currencyExchangeLicense : Bool := false
  /-- § 152.101(c)(1): authorized delegate under a written contract with a licensee. -/
  delegateContract : Bool := false
  /-- The dealing is within the authority that contract confers. -/
  withinDelegation : Bool := true
  /-- (1): operates a payment system processing, clearing or settling between
  exempt persons or licensees, and the dealing is that service. -/
  paymentSystemBetweenExempt : Bool := false
  payeeAgency : Option PayeeAgency := none
  intermediary : Option Intermediary := none
  /-- (4), (6): the United States or a department, agency or instrumentality of
  it, or a state or local government, or an agent of one. -/
  government : Bool := false
  /-- (5): the United States Postal Service or its agent, and the dealing is
  "money transmission services". A choice: (5), which names the Postal Service,
  governs it rather than the general words of (4) (`qPostal`). -/
  postalService : Bool := false
  /-- (7): a federally insured depository institution, bank holding company, or
  another listed bank entity. -/
  insuredDepository : Bool := false
  /-- (8): a Texas trust company (§ 187.001). -/
  texasTrustCompany : Bool := false
  /-- (9): an attorney or title company that, "in connection with a real property
  transaction receives and disburses domestic currency or issues an escrow or
  trust fund check only on behalf of a party to the transaction", and the
  dealing is that. -/
  realPropertyAttorneyOrTitle : Bool := false
  /-- (10): a contractor making an "electronic funds transfer of governmental
  benefits" for a government, and the dealing is that transfer. -/
  benefitsContractor : Bool := false
  /-- (11): a designated contract market, or one who clears and settles for a
  board of trade. -/
  boardOfTrade : Bool := false
  /-- (12): a registered futures commission merchant. -/
  futuresMerchant : Bool := false
  /-- (13): registered as a securities broker-dealer. -/
  brokerDealer : Bool := false
  /-- (11)–(13): the dealing is part of that operation ("to the extent of"). -/
  withinThatOperation : Bool := false
  /-- (14): an individual employee of a licensee, delegate or exempt person,
  not an independent contractor, and the dealing is within the scope of that
  employment and under supervision. -/
  supervisedEmployee : Bool := false
  bankAgent : Option BankAgent := none
  /-- (16): a regulation or order of the commissioner exempts it, and the dealing
  is within that exemption. -/
  exemptByRuleOrOrder : Bool := false
  /-- § 152.101(e): the commissioner exempted it as an incidental transmitter. -/
  transmissionExemption : Bool := false
  /-- § 152.102(e): the commissioner exempted it as a retailer, wholesaler or
  service provider taking foreign currency. -/
  exchangeExemption : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. Licensing (§§ 152.003, 152.004, 152.101, 152.102) -/

/-- "Money transmission services", as the Department reads it: the reciprocal
promise to make money or monetary value available later or somewhere else. -/
def reciprocalPromise (money : Asset → Bool) (x : Dealing) : Bool :=
  x.holdsForCustomer || x.passesOn ||
    (match x.sendsBack with | some a => money a | none => false)

/-- § 152.003(22)(A)(i)–(ii): selling payment instruments or stored value. -/
def sellsInstrumentOrValue (x : Dealing) : Bool :=
  (x.sellsPaymentInstrument || x.sellsStoredValue) && !x.closedLoop && !x.loyaltyOnly

/-- § 152.003(22)(A)(iii), with (33): receiving money, in the United States,
for money transmission services. Only what is received is asked whether it is
money. -/
def receivesForTransmission (money : Asset → Bool) (x : Dealing) : Bool :=
  x.receivedInUnitedStates &&
    (match x.receives with | some a => money a | none => false) && reciprocalPromise money x

/-- § 152.003(22): "money transmission", to or from a person in this state. -/
def isTransmission (x : Dealing) (money : Asset → Bool := isMoney) : Bool :=
  inThisState x.customer && !x.onlyNetworkAccess &&
    (sellsInstrumentOrValue x || receivesForTransmission money x || x.payrollProcessing)

/-- § 152.101(b), § 152.102(b): "receives compensation or expects to receive
compensation, directly or indirectly". -/
def compensated (x : Dealing) : Bool := x.fee || x.spread || x.indirectCompensation

/-- The subdivisions of § 152.004 that take this business, for this dealing,
out of the chapter. -/
def exemptions (p : Business) : List Nat :=
  (if p.paymentSystemBetweenExempt then [1] else []) ++
  (match p.payeeAgency with
    | some a => if a.forGoodsOrServices && a.writtenAgreement && a.payeeHoldsAgentOut &&
        a.payorDischarged && a.noRiskToPayor && a.dealingIsCollection then [2] else []
    | none => []) ++
  (match p.intermediary with
    | some i => if i.principalLicensedOrExempt && i.receiptNamesPrincipal &&
        i.principalBearsSoleRisk && i.dealingIsThatProcessing then [3] else []
    | none => []) ++
  (if p.government then [4] else []) ++
  (if p.postalService then [5] else []) ++
  (if p.insuredDepository then [7] else []) ++
  (if p.texasTrustCompany then [8] else []) ++
  (if p.realPropertyAttorneyOrTitle then [9] else []) ++
  (if p.benefitsContractor then [10] else []) ++
  (if p.boardOfTrade && p.withinThatOperation then [11] else []) ++
  (if p.futuresMerchant && p.withinThatOperation then [12] else []) ++
  (if p.brokerDealer && p.withinThatOperation then [13] else []) ++
  (if p.supervisedEmployee then [14] else []) ++
  (match p.bankAgent with
    | some a => if a.writtenAgreement && a.bankBearsAllRisk && a.dealingOnBehalfOfBank then [15]
      else []
    | none => []) ++
  (if p.exemptByRuleOrOrder then [16] else [])

def exempt (p : Business) : Bool := !(exemptions p).isEmpty

/-- An authorized delegate within its contract, or an exempt person dealing
within its exemption (§ 152.101(c)(1)–(2)). -/
def delegateOrExempt (p : Business) : Bool :=
  (p.delegateContract && p.withinDelegation) || exempt p

/-- § 152.101(c): excused from the money transmission license. -/
def excusedTransmission (p : Business) : Bool := delegateOrExempt p || p.transmissionExemption

/-- § 152.102(c)(2)–(4): excused from the currency exchange license (a money
transmission licensee, (c)(1), is handled in `needsExchangeLicense`).
Four subdivisions of § 152.004 cannot cover an exchange: (5) and (15) reach
only "money transmission services", (9) only a business that "receives and
disburses domestic currency" or issues a check, and (10) only a funds transfer. -/
def excusedExchange (p : Business) : Bool :=
  (p.delegateContract && p.withinDelegation) ||
    (exemptions p).any (fun n => !([5, 9, 10, 15].contains n)) || p.exchangeExemption

/-- § 152.101(a), (c): must this business hold a money transmission license for
this dealing? Holding out is enough, with or without pay. -/
def needsTransmissionLicense (p : Business) (x : Dealing)
    (money : Asset → Bool := isMoney) : Bool :=
  ((isTransmission x money && compensated x) || x.holdsOutTransmission) && !excusedTransmission p

/-- § 152.003(10): "currency exchange". Only coin and paper money, or a
negotiable instrument, exchanged for another government's currency. -/
def isCurrencyExchange (x : Dealing) : Bool :=
  (x.receives == some .currency || x.receivesNegotiableInstrument) &&
    x.paysOtherGovernmentsCurrency

/-- § 152.102(a)–(c): must it hold a currency exchange license? A money
transmission licensee need not (c)(1). The section has no "in this state" test
of its own. -/
def needsExchangeLicense (p : Business) (x : Dealing) : Bool :=
  ((isCurrencyExchange x && compensated x) || x.holdsOutExchange) &&
    !p.moneyTransmissionLicense && !excusedExchange p

/-- A license the dealing requires and the business does not hold. -/
def unlicensed (p : Business) (x : Dealing) (money : Asset → Bool := isMoney) : Bool :=
  (needsTransmissionLicense p x money && !p.moneyTransmissionLicense) ||
  (needsExchangeLicense p x && !p.currencyExchangeLicense)

/-- § 152.101(e): facts the commissioner must find before exempting an
incidental transmitter. -/
structure Incidental where
  /-- (1): transmits only as reasonable and necessary to an unrelated primary business. -/
  incidentalOnly : Bool
  /-- (2): advertises it only as needed to advertise the primary business. -/
  noSeparateAdvertising : Bool
  /-- (3): transmits without a fee, to induce customers. -/
  noFee : Bool
  deriving DecidableEq, Repr

/-- § 152.101(e): the commissioner "may" exempt; this is whether he may. -/
def incidentalExemptionAvailable (i : Incidental) : Bool :=
  i.incidentalOnly && i.noSeparateAdvertising && i.noFee

/-- § 152.102(e): a retailer, wholesaler or service provider taking foreign
currency as payment. -/
structure Retailer where
  /-- Value bought in the single transaction, in cents. -/
  purchase : Cents
  /-- Change given, in cents. -/
  change : Cents
  /-- (3) -/
  structuring : Bool := false
  /-- (4): cashes checks for consideration and is not otherwise exempt. -/
  cashesChecks : Bool := false
  /-- (5) -/
  wouldNotQualifyForLicense : Bool := false
  deriving DecidableEq, Repr

/-- § 152.102(e)(1)–(5): may the commissioner exempt this retailer? -/
def retailerExemptionAvailable (r : Retailer) : Bool :=
  !(decide (10_000_00 < r.purchase)) && !(decide (100_00 < r.change)) &&
    !r.structuring && !r.cashesChecks && !r.wouldNotQualifyForLicense

/-- § 152.254: one who transmits "on behalf of a person not licensed under this
chapter or not exempt" is jointly and severally liable with that person. "Or" is
read as neither licensed nor exempt: word for word it would reach every agent of
an exempt bank, which holds no license. -/
def jointlyLiable (principal : Business) (actsOnItsBehalf : Bool := true) : Bool :=
  actsOnItsBehalf && !principal.moneyTransmissionLicense && !exempt principal

/- An exemption excuses only the dealing it covers. -/
#guard needsTransmissionLicense
  { payeeAgency := some ⟨true, true, true, true, true, false⟩ }
  { receives := some .currency, passesOn := true, fee := true }
#guard !needsTransmissionLicense
  { payeeAgency := some ⟨true, true, true, true, true, true⟩ }
  { receives := some .currency, passesOn := true, fee := true }
#guard needsTransmissionLicense { intermediary := some ⟨true, true, true, false⟩ }
  { receives := some .claim, passesOn := true, fee := true }
#guard needsTransmissionLicense { bankAgent := some ⟨true, true, false⟩ }
  { receives := some .claim, passesOn := true, fee := true }
#guard !needsTransmissionLicense { bankAgent := some ⟨true, true, true⟩ }
  { receives := some .claim, passesOn := true, fee := true }
/- A bank's agent is not excused from the exchange license. -/
#guard needsExchangeLicense { bankAgent := some ⟨true, true, true⟩ }
  { receives := some .currency, paysOtherGovernmentsCurrency := true, fee := true }
#guard needsExchangeLicense { benefitsContractor := true }
  { receives := some .currency, paysOtherGovernmentsCurrency := true, fee := true }
#guard !needsExchangeLicense { insuredDepository := true }
  { receives := some .currency, paysOtherGovernmentsCurrency := true, fee := true }
/- Nor is the Postal Service's agent, or an attorney holding out as a changer. -/
#guard !needsTransmissionLicense { postalService := true }
  { receives := some .claim, passesOn := true, fee := true }
#guard needsExchangeLicense { postalService := true }
  { receives := some .currency, paysOtherGovernmentsCurrency := true, fee := true }
#guard needsExchangeLicense { realPropertyAttorneyOrTitle := true } { holdsOutExchange := true }

/-! ## 3. Penalties (§§ 152.407, 152.408) -/

/-- § 152.408(a)(2): knowingly doing what needs a license without one is a
third degree felony. -/
def unlicensedOffense (p : Business) (x : Dealing) : Option Grade :=
  if unlicensed p x && x.knowing then some .third else none

/-- § 152.408(a)(1): intentionally false statement, entry or omission in an
application or required record. -/
def falseFilingOffense (intentionallyFalse : Bool) : Option Grade :=
  if intentionallyFalse then some .third else none

/-- What § 152.407 asks before an administrative penalty. -/
structure Enforcement where
  licensee : Bool := false
  /-- Days since the department's written notice of the violation; 0 if none sent. -/
  daysSinceNotice : Nat := 0
  /-- Days after that notice when it was corrected, if it was. -/
  correctedAfterDays : Option Nat := none
  /-- (a)(2): conduct described by § 152.403. -/
  conduct403 : Bool := false
  /-- (a)(3) -/
  pattern : Bool := false
  /-- (a)(4) -/
  wilfulDisregard : Bool := false
  /-- (c): transactions in violation. -/
  transactions : Nat := 1
  /-- (c): days a continuing violation continued. -/
  continuingDays : Nat := 0
  deriving DecidableEq, Repr

/-- § 152.407(a)(1): not corrected by the 30th day after written notice. -/
def uncorrected (e : Enforcement) : Bool :=
  match e.correctedAfterDays with
  | some n => decide (30 < n)
  | none => decide (30 < e.daysSinceNotice)

/-- § 152.407(a): is any ground for an administrative penalty present? -/
def penaltyGround (e : Enforcement) : Bool :=
  uncorrected e || (e.licensee && e.conduct403) || e.pattern || e.wilfulDisregard

/-- § 152.407(c): the most that may be assessed: $5,000 for each violation,
counting "each transaction in violation ... and each day that a violation
continues" (`qCount`). -/
def maxAdminPenalty (e : Enforcement) : Cents :=
  if penaltyGround e then 5_000_00 * (e.transactions + e.continuingDays) else 0

/-! ## 4. What a licensee must hold (§§ 152.351–152.356, 152.403) -/

/-- A money transmission licensee's figures, in cents. -/
structure Balance where
  totalAssets : Cents
  /-- § 152.003(35): assets less intangibles, less liabilities (GAAP). -/
  tangibleNetWorth : Cents
  /-- § 152.003(3): average daily transmission liability in Texas, last quarter. -/
  texasDailyLiability : Cents := 0
  /-- § 152.351(c): the floor the commissioner set for good cause (`some 0` if
  wholly exempted); `none` if there is no order. -/
  commissionerFloor : Option Cents := none
  deriving DecidableEq, Repr

/-- § 152.351(a): one thousand times the least tangible net worth, in cents, so
that the percentages stay exact. -/
def netWorthFloor1000 (totalAssets : Cents) : Nat :=
  if totalAssets ≤ 100_000_000_00 then
    max (1000 * 100_000_00) (30 * totalAssets)                                   -- (a)(1)
  else if totalAssets ≤ 1_000_000_000_00 then
    1000 * 3_000_000_00 + 20 * (totalAssets - 100_000_000_00)                    -- (a)(2)
  else
    1000 * 21_000_000_00 + 5 * (totalAssets - 1_000_000_000_00)                  -- (a)(3)

/-- § 152.351(a): the least tangible net worth, rounded up to a cent. -/
def minNetWorth (b : Balance) : Cents := (netWorthFloor1000 b.totalAssets + 999) / 1000

/-- § 152.351(a), or the lower floor of an order under (c). -/
def netWorthMet (b : Balance) : Bool :=
  decide (netWorthFloor1000 b.totalAssets ≤ 1000 * b.tangibleNetWorth) ||
    (match b.commissionerFloor with
     | some f => decide (f ≤ b.tangibleNetWorth)
     | none => false)

/-- § 152.352(b): the bond or deposit of a money transmission licensee. -/
def transmissionBond (b : Balance) : Cents :=
  if 10 * b.tangibleNetWorth ≤ b.totalAssets then
    max 100_000_00 (min b.texasDailyLiability 500_000_00)   -- (b)(1)
  else 100_000_00                                          -- (b)(2)

/-- What § 152.353 asks about a currency exchange licensee. -/
structure ExchangeVolume where
  /-- (b): deals with persons in Texas only in person, contemporaneously. -/
  inPersonOnly : Bool
  /-- (c)(2): total dollar volume of exchange business in Texas last year. -/
  priorYearTexasVolume : Cents := 0
  deriving DecidableEq, Repr

/-- § 152.353(b)–(e). One percent is rounded up to a cent. -/
def exchangeBond (v : ExchangeVolume) : Cents :=
  if v.inPersonOnly then 2_500_00
  else min (max 2_500_00 ((v.priorYearTexasVolume + 99) / 100)) 1_000_000_00

/-- A money transmission licensee's investments at market value, in cents
(§ 152.356). -/
structure Portfolio where
  /-- (a)(1): cash, demand and savings deposits, items in transit, "AAA" money funds. -/
  cash : Cents := 0
  /-- (a)(2) -/
  bankCertificates : Cents := 0
  /-- (a)(3): obligations of the United States or a state. -/
  governmentObligations : Cents := 0
  /-- (a)(4): standby letter of credit to the commissioner. -/
  letterOfCredit : Cents := 0
  /-- (a)(5): the § 152.352 bond or deposit. -/
  securityPosted : Cents := 0
  /-- (a)(5): average daily liability in Texas, which the bond must exceed to count. -/
  texasDailyLiability : Cents := 0
  /-- (a)(6): stablecoin held. -/
  stablecoinHeld : Cents := 0
  /-- (a)(6): outstanding obligations received in that same kind of stablecoin. -/
  owedInThatStablecoin : Cents := 0
  /-- (a-1): held by the licensee or a qualified custodian. -/
  stablecoinInQualifiedCustody : Bool := true
  /-- (b)(1)–(2): receivables under seven days old, one figure for each
  authorized delegate. -/
  delegateReceivables : List Cents := []
  /-- (b)(3)(A)–(F), each rated class. -/
  shortTerm : Cents := 0
  commercialPaper : Cents := 0
  notes : Cents := 0
  triPartyRepo : Cents := 0
  lowerRatedMoneyFunds : Cents := 0
  investmentFunds : Cents := 0
  /-- (b)(4): cash at a foreign depository. -/
  foreignCash : Cents := 0
  /-- (b)(4)(A)–(B): rating, FATCA, sanctions and FATF conditions, and a
  satisfactory examination. -/
  foreignCashConditions : Bool := false
  /-- § 152.355(h): another type of investment the commissioner has allowed. -/
  otherAllowed : Cents := 0
  /-- § 152.356(b): the commissioner permits the licensee to exceed the limits. -/
  mayExceedLimits : Bool := false
  /-- Anything else, such as bitcoin or other virtual currency the commissioner
  has not allowed. Does not count. -/
  other : Cents := 0
  deriving DecidableEq, Repr

/-- § 152.356(a)(5): the part of the bond or deposit above the liability. -/
def Portfolio.excessSecurity (p : Portfolio) : Cents := p.securityPosted - p.texasDailyLiability

/-- § 152.356(a)(6), and (a-1) when `custodyRequired`. -/
def Portfolio.countedStablecoin (p : Portfolio) (custodyRequired : Bool := true) : Cents :=
  if !custodyRequired || p.stablecoinInQualifiedCustody then
    min p.stablecoinHeld p.owedInThatStablecoin else 0

/-- The base of the percentages in § 152.356(b): everything permissible under
(a), the (b) classes before their percentage limits, and anything allowed under
§ 152.355(h) (`qCapBase`). Foreign cash that fails the (b)(4) conditions is not
permissible and is left out. -/
def Portfolio.base (p : Portfolio) (custodyRequired : Bool := true) : Cents :=
  p.cash + p.bankCertificates + p.governmentObligations + p.letterOfCredit +
  p.excessSecurity + p.countedStablecoin custodyRequired + p.delegateReceivables.sum +
  p.shortTerm + p.commercialPaper + p.notes + p.triPartyRepo + p.lowerRatedMoneyFunds +
  p.investmentFunds + (if p.foreignCashConditions then p.foreignCash else 0) + p.otherAllowed

/-- § 152.356: what counts. `custodyRequired` is (a-1), in force from
1 September 2025. -/
def countable (p : Portfolio) (custodyRequired : Bool := true) : Cents :=
  let t := p.base custodyRequired
  let cap (pct x : Cents) := if p.mayExceedLimits then x else min x (pct * t / 100)
  p.cash + p.bankCertificates + p.governmentObligations + p.letterOfCredit +
  p.excessSecurity + p.countedStablecoin custodyRequired +
  cap 50 (p.delegateReceivables.map (cap 10)).sum +
  cap 50 (cap 20 p.shortTerm + cap 20 p.commercialPaper + cap 20 p.notes +
    cap 20 p.triPartyRepo + cap 20 p.lowerRatedMoneyFunds + cap 20 p.investmentFunds) +
  (if p.foreignCashConditions then cap 10 p.foreignCash else 0) + p.otherAllowed

/-- § 152.355(a): permissible investments not less than all outstanding money
transmission obligations (in every state, § 152.003(27)). -/
def investmentsSuffice (p : Portfolio) (outstanding : Cents) : Bool :=
  decide (outstanding ≤ countable p)

/-- § 152.403(a): the commissioner "shall revoke" for missing security or short
net worth. -/
def mustRevokeTransmitter (b : Balance) (securityHeld : Cents) : Bool :=
  decide (securityHeld < transmissionBond b) || !netWorthMet b

/-! ## 5. Duties toward customers and the department -/

/-- One transfer, as § 152.303(a) sorts it. -/
structure Transfer where
  /-- Subject to 12 C.F.R. Part 1005, Subpart B (remittance transfers). -/
  federalRemittance : Bool := false
  /-- "primarily for personal, family, or household purposes" -/
  personal : Bool := true
  /-- Under a written agreement with a payee to process payments for its goods or services. -/
  payeeProcessing : Bool := false
  payroll : Bool := false
  deriving DecidableEq, Repr

/-- § 152.303(a), (d): must the sender get a receipt? -/
def receiptRequired (t : Transfer) : Bool :=
  !t.federalRemittance && t.personal && !t.payeeProcessing && !t.payroll

/-- A sender's written request for a refund (§ 152.302). Days are day numbers. -/
structure RefundRequest where
  received : Nat
  requested : Nat
  forwarded : Option Nat := none
  /-- (b)(2): instructions committing an equivalent amount to the recipient. -/
  committed : Option Nat := none
  /-- (b)(3): the day an agreement says to forward the money. -/
  agreedForwardDay : Option Nat := none
  federalRemittance : Bool := false
  payeeProcessing : Bool := false
  /-- (b)(4): not completed on a reasonable belief of a crime or violation. -/
  suspectedViolation : Bool := false
  /-- (b)(5): the request identifies the sender and the transaction. -/
  identifiable : Bool := true
  deriving DecidableEq, Repr

/-- Gov't Code § 311.014(b), which Fin. Code § 1.002 applies to this code: when
the last day of a period is a Saturday, Sunday or legal holiday, the period runs
to the next day that is none of these. `due` and the result are `Day` numbers. -/
def lastTimelyDay (holiday : Holidays) (due : Nat) : Nat :=
  ((⟨due⟩ : Day).rollPast fun d => isWeekend d || holiday d).n

/-- § 152.302(b)(1)–(2): done "not later than the 10th day after" receipt.
A choice: these ten days are a period that § 311.014(b) extends
(`qForwardingWeekend`). -/
private def byTenth (holiday : Holidays) (r : RefundRequest) : Option Nat → Bool
  | some d => decide (d ≤ lastTimelyDay holiday (r.received + 10))
  | none => false

/-- Had the money been forwarded when the sender asked? -/
private def forwardedByRequest (r : RefundRequest) : Bool :=
  match r.forwarded with
  | some d => decide (d ≤ r.requested)
  | none => false

/-- § 152.302(a)–(b), read without subsection (c). -/
def refundOwedByB (r : RefundRequest) (holiday : Holidays := noHolidays) : Bool :=
  !(r.federalRemittance || r.payeeProcessing || byTenth holiday r r.forwarded ||
    byTenth holiday r r.committed ||
    (match r.agreedForwardDay with | some d => decide (r.received + 10 < d) | none => false) ||
    r.suspectedViolation || !r.identifiable)

/-- § 152.302 with (c): money not yet forwarded under a later-date agreement is
refunded "in accordance with the other provisions", so (b)(3) does not excuse
it. The file takes this reading (`qRefund`); `refundOwedIfCMeansDefault` is the
other. A choice: "not yet been forwarded" is asked as of the day of the request,
so forwarding after it does not take the refund away. -/
def refundOwed (r : RefundRequest) (holiday : Holidays := noHolidays) : Bool :=
  !(r.federalRemittance || r.payeeProcessing || byTenth holiday r r.forwarded ||
    byTenth holiday r r.committed ||
    (forwardedByRequest r &&
      match r.agreedForwardDay with | some d => decide (r.received + 10 < d) | none => false) ||
    r.suspectedViolation || !r.identifiable)

/-- The other reading of (c): funds "not yet ... forwarded in accordance with
the terms of an agreement" are funds the licensee should already have sent. Then
(b)(3) excuses the refund until the agreed day has passed with the money still
in hand. -/
def refundOwedIfCMeansDefault (r : RefundRequest) (holiday : Holidays := noHolidays) : Bool :=
  !(r.federalRemittance || r.payeeProcessing || byTenth holiday r r.forwarded ||
    byTenth holiday r r.committed ||
    (match r.agreedForwardDay with
     | some d => decide (r.received + 10 < d) && (forwardedByRequest r || decide (r.requested ≤ d))
     | none => false) ||
    r.suspectedViolation || !r.identifiable)

/- Money still in hand at the request is not "forwarded" by being sent later. -/
#guard refundOwed { received := 0, requested := 2, forwarded := some 30, agreedForwardDay := some 30 }
#guard !refundOwed { received := 0, requested := 40, forwarded := some 30, agreedForwardDay := some 30 }
#guard refundOwedIfCMeansDefault
  { received := 0, requested := 40, forwarded := some 50, agreedForwardDay := some 30 }
/- Received Wednesday 16 December 2026: the tenth day is Saturday the 26th, so
forwarding on Monday the 28th is in time and Tuesday the 29th is not. -/
#guard !refundOwed { received := (date 2026 12 16).n, requested := (date 2026 12 29).n,
                     forwarded := some (date 2026 12 28).n }
#guard refundOwed { received := (date 2026 12 16).n, requested := (date 2026 12 29).n,
                    forwarded := some (date 2026 12 29).n }

/-- § 152.302(b): "not later than the 10th day after" the request is received.
This and the four deadlines below give the day the statute counts to;
`lastTimelyDay` carries it past a weekend or holiday. -/
def refundDeadline (r : RefundRequest) : Nat := r.requested + 10

/-- § 152.305(c): a licensee whose terms of service fine a customer owes the
state three times the fine. S.B. 512 (2025) § 3 reaches only agreements entered
into after 1 September 2025. -/
def termsFineCivilPenalty (agreement : Day) (imposed : Cents) : Cents :=
  if date 2025 9 1 < agreement then 3 * imposed else 0

/-- § 152.201(a), § 152.204(a): quarterly condition and delegate reports, the
45th day after the quarter ends. -/
def quarterlyReportDue (quarterEnd : Nat) : Nat := quarterEnd + 45

/-- § 152.203(a): financial statements, the 90th day after the fiscal year ends. -/
def financialStatementsDue (fiscalYearEnd : Nat) : Nat := fiscalYearEnd + 90

/-- § 152.153(a): notice of a new key individual, then the information. -/
def keyIndividualNoticeDue (appointed : Nat) : Nat := appointed + 15
def keyIndividualInfoDue (appointed : Nat) : Nat := appointed + 45

/- The quarter ending 30 September 2026: day 45 is Saturday 14 November, so the
report is timely on Monday the 16th, or the 17th if the 16th is a holiday. -/
#guard lastTimelyDay noHolidays (quarterlyReportDue (date 2026 9 30).n) = (date 2026 11 16).n
#guard lastTimelyDay (· == date 2026 11 16) (quarterlyReportDue (date 2026 9 30).n)
  = (date 2026 11 17).n

/-- § 152.205: business days to report a bankruptcy, receivership or license
proceeding (a), and a felony charge or conviction (b). -/
def businessDaysToReportInsolvency : Nat := 1
def businessDaysToReportFelony : Nat := 3

/-- § 152.207(a): years records are kept. -/
def recordYears : Nat := 5

/-- A voting interest in a licensee. -/
structure Interest where
  votingPercent : Nat
  /-- § 152.003(28): a passive investor. -/
  passive : Bool := false
  deriving DecidableEq, Repr

/-- § 152.003(8)(A), § 152.061(a)–(b): control by vote. 25 percent is control;
10 percent is presumed control unless rebutted as passive. Acquiring control
needs the commissioner's prior written approval (§ 152.151(a)), with the
exceptions of § 152.151(l), which are not modelled. -/
def presumedControl (i : Interest) : Bool :=
  decide (25 ≤ i.votingPercent) || (decide (10 ≤ i.votingPercent) && !i.passive)

/-! ## 6. Dated rules

Chapter 152 applies from 1 September 2023. Before it, chapter 151 governed (and
Gov't Code § 311.031 keeps its penalties for violations then committed); these
answer `none`. A chapter 151 license in force on that day became a chapter 152
license, and its holder had until 1 September 2024 to satisfy chapter 152's
minimum requirements (S.B. 895 § 4.01(a)). -/

def inForceOn (d : Day) : Bool := decide (date 2023 9 1 ≤ d)

def needsTransmissionLicenseOn (d : Day) (p : Business) (x : Dealing)
    (money : Asset → Bool := isMoney) : Option Bool :=
  if inForceOn d then some (needsTransmissionLicense p x money) else none

def needsExchangeLicenseOn (d : Day) (p : Business) (x : Dealing) : Option Bool :=
  if inForceOn d then some (needsExchangeLicense p x) else none

def unlicensedOffenseOn (d : Day) (p : Business) (x : Dealing) : Option (Option Grade) :=
  if inForceOn d then some (unlicensedOffense p x) else none

def maxAdminPenaltyOn (d : Day) (e : Enforcement) : Option Cents :=
  if inForceOn d then some (maxAdminPenalty e) else none

/-- Are chapter 152's minimums (net worth, security, investments) required of
this licensee on `d`? S.B. 895 § 4.01(a) gave holders of a chapter 151 license
until 1 September 2024. -/
def minimumsRequiredOn (d : Day) (heldChapter151License : Bool) : Bool :=
  inForceOn d && (!heldChapter151License || decide (date 2024 9 1 ≤ d))

/-- § 152.355 with the text of § 152.356 in force on `d`: the custody condition
of (a-1) was added by H.B. 3833 from 1 September 2025. `none` when the minimum
is not yet required. -/
def investmentsSufficeOn (d : Day) (p : Portfolio) (outstanding : Cents)
    (heldChapter151License : Bool := false) : Option Bool :=
  if minimumsRequiredOn d heldChapter151License then
    some (decide (outstanding ≤ countable p (decide (date 2025 9 1 ≤ d))))
  else none

/-- What the dated rules account for, so a dated claim is not stale:
H.B. 3833 (2025) amended §§ 152.203, 152.351(b), 152.353(a) and 152.403(b)
(wording; no amount or ground computed here changed) and § 152.356 (custody,
dated in `investmentsSufficeOn`; and "held in a federally insured depository
financial institution" added to (a)(1)(A) and (B), which `cash` takes as given);
S.B. 512 added § 152.305 (dated by the day of
the agreement). -/
def versioned : List (Code × String) := cites

/-! ## 7. What follows from the text -/

/-- A business that receives only bitcoin and gives back only bitcoin, holding
or forwarding it, does not transmit money. -/
theorem bitcoin_only_custody_needs_no_license (c : Customer) (h pass : Bool) :
    needsTransmissionLicense {}
      { customer := c, receives := some bitcoin, holdsForCustomer := h, passesOn := pass,
        sendsBack := some bitcoin, fee := true } = false := by
  cases h <;> cases pass <;>
    simp [needsTransmissionLicense, isTransmission, compensated, sellsInstrumentOrValue,
      receivesForTransmission, isMoney, bitcoin]

/-- Money received outside the United States is not "receiving money for money
transmission" (§ 152.003(33)). -/
theorem receipt_abroad_is_not_receipt :
    isTransmission { receives := some .claim, passesOn := true } = true ∧
    isTransmission { receives := some .claim, passesOn := true,
                     receivedInUnitedStates := false } = false := by decide

/-- An incidental-transmitter exemption does not excuse a currency exchange
license, nor the retailer exemption a transmission license. -/
theorem commissioner_exemptions_do_not_cross :
    needsExchangeLicense { transmissionExemption := true }
      { receives := some .currency, paysOtherGovernmentsCurrency := true, fee := true } = true ∧
    needsTransmissionLicense { exchangeExemption := true }
      { receives := some .claim, passesOn := true, fee := true } = true := by decide

/-- Selling bitcoin for cash from the operator's own stock into the customer's
wallet is a two-party sale: no license. -/
theorem two_party_bitcoin_sale_needs_no_license :
    needsTransmissionLicense {}
      { receives := some .currency, sendsBack := some bitcoin, spread := true } = false := by decide

/-- The same sale of a stablecoin needs one, and so does forwarding the cash to
a third-party exchange. -/
theorem stablecoin_sale_and_forwarding_need_license :
    needsTransmissionLicense {}
      { receives := some .currency, sendsBack := some stablecoin, spread := true } = true ∧
    needsTransmissionLicense {}
      { receives := some .currency, passesOn := true, sendsBack := some bitcoin,
        fee := true } = true := by decide

/-- Keeping customers' dollars in an account is transmission. -/
theorem holding_dollars_needs_license :
    needsTransmissionLicense {}
      { receives := some .claim, holdsForCustomer := true, fee := true } = true := by decide

/-- Cryptocurrency for dollars is not currency exchange: a token is neither coin
nor paper money of a government. -/
theorem crypto_for_dollars_is_not_currency_exchange (t : Token) :
    isCurrencyExchange { receives := some (.token t), paysOtherGovernmentsCurrency := true }
      = false := by
  simp [isCurrencyExchange]

/-- The words and the Department part on a stablecoin short of reserves. -/
theorem under_reserved_stablecoin_divides :
    isMoney underReserved = false ∧ isMoneyAsDepartment underReserved = true ∧
    needsTransmissionLicense {}
      { receives := some underReserved, passesOn := true, fee := true } = false ∧
    needsTransmissionLicense {}
      { receives := some underReserved, passesOn := true, fee := true }
      isMoneyAsDepartment = true := by decide

/-- Free transmission with nothing expected is not "the business", unless the
person holds itself out. -/
theorem free_transmission_is_not_the_business :
    isTransmission { receives := some .claim, passesOn := true } = true ∧
    needsTransmissionLicense {} { receives := some .claim, passesOn := true } = false ∧
    needsTransmissionLicense {} { holdsOutTransmission := true } = true := by decide

/-- Online, the address counts, not where the person sits: a Texas resident
abroad is "in this state"; a visitor with an out-of-state address and no Texas
record is not. -/
theorem online_location_is_the_address :
    inThisState { givenAddressInTexas := true } = true ∧
    inThisState { atTexasLocation := true } = false := by decide

/-- A money transmission licensee never needs a second license to exchange. -/
theorem transmitter_needs_no_exchange_license (x : Dealing) (p : Business)
    (h : p.moneyTransmissionLicense = true) : needsExchangeLicense p x = false := by
  simp [needsExchangeLicense, h]

/-- § 152.302: an agreement to forward after the tenth day, a request before that
day, and the money still in hand. (b)(3) alone excuses the refund; (c) as the
file reads it requires it; (c) read as reaching only a default does not. -/
theorem refund_b3_and_c_disagree :
    refundOwedByB { received := 0, requested := 2, agreedForwardDay := some 30 } = false ∧
    refundOwed { received := 0, requested := 2, agreedForwardDay := some 30 } = true ∧
    refundOwedIfCMeansDefault { received := 0, requested := 2, agreedForwardDay := some 30 }
      = false ∧
    refundOwedIfCMeansDefault { received := 0, requested := 40, agreedForwardDay := some 30 }
      = true := by decide

/-- A first violation by an unlicensed person, corrected within 30 days, with no
pattern or wilful disregard: no administrative penalty. (It may still be a
felony if done knowingly, § 152.408.) -/
theorem first_corrected_violation_has_no_fine :
    maxAdminPenalty
      { daysSinceNotice := 40, correctedAfterDays := some 20, transactions := 500 } = 0 := by decide

/-- § 152.351's tiers meet: $3 million at $100 million of assets and $21 million
at $1 billion. -/
theorem net_worth_tiers_meet :
    minNetWorth { totalAssets := 100_000_000_00, tangibleNetWorth := 0 } = 3_000_000_00 ∧
    minNetWorth { totalAssets := 1_000_000_000_00, tangibleNetWorth := 0 } = 21_000_000_00 ∧
    minNetWorth { totalAssets := 1_000_000_00, tangibleNetWorth := 0 } = 100_000_00 := by decide

/-- The transmission bond is always between $100,000 and $500,000. -/
theorem transmissionBond_range (b : Balance) :
    100_000_00 ≤ transmissionBond b ∧ transmissionBond b ≤ 500_000_00 := by
  unfold transmissionBond
  split
  · exact ⟨Nat.le_max_left _ _, Nat.max_le.mpr ⟨by decide, Nat.min_le_right _ _⟩⟩
  · exact ⟨Nat.le_refl _, by decide⟩

/-- One cent of net worth moves the bond from $500,000 to $100,000. -/
theorem bond_cliff :
    transmissionBond
      { totalAssets := 10_000_000_00, tangibleNetWorth := 1_000_000_00,
        texasDailyLiability := 900_000_00 } = 500_000_00 ∧
    transmissionBond
      { totalAssets := 10_000_000_00, tangibleNetWorth := 1_000_000_01,
        texasDailyLiability := 900_000_00 } = 100_000_00 := by decide

/-- The currency exchange bond is between $2,500 and $1 million. -/
theorem exchangeBond_range (v : ExchangeVolume) :
    2_500_00 ≤ exchangeBond v ∧ exchangeBond v ≤ 1_000_000_00 := by
  unfold exchangeBond
  split
  · exact ⟨Nat.le_refl _, by decide⟩
  · exact ⟨Nat.le_min.mpr ⟨Nat.le_max_left _ _, by decide⟩, Nat.min_le_right _ _⟩

/-- § 152.356(b)(2) limits each delegate separately: two receivables of $20
against $60 of cash count $10 each. -/
theorem each_delegate_is_capped :
    countable { cash := 60_00, delegateReceivables := [20_00, 20_00] } = 80_00 := by decide

/-- Bitcoin held against dollar obligations counts for nothing unless the
commissioner allows it (§ 152.355(h)). -/
theorem bitcoin_reserves_do_not_count :
    investmentsSuffice { other := 1_000_000_00 } 1_00 = false := by decide

/-! ## Questions for case law -/

def qServices : OpenQuestion where
  sections := [(.FI, "152.003")]
  question := "Chapter 152 does not define \"money transmission services\". What makes receiving \
    money one of them?"
  assumed := "A reciprocal promise to make money or monetary value available at a later time or a \
    different location (the Department, from former § 151.301(b)(4))."

def qOtherTokens : OpenQuestion where
  sections := [(.FI, "152.003"), (.GV, "311.005")]
  question := "\"Includes\" is a term of enlargement. Can a token that is not the described \
    stablecoin, such as bitcoin, be a \"claim that can be converted into currency\" through an \
    informal payment system, and so money?"
  assumed := "No (`isMoney`); the Department says it is not a claim (memorandum 1037)."

def qUnderReserved : OpenQuestion where
  sections := [(.FI, "152.003")]
  question := "Is a pegged, redeemable stablecoin that is not in fact fully backed money?"
  assumed := "No: § 152.003(19)(B) says \"is fully backed\" (`isMoney`). The Department says it \
    stays within the Act (`isMoneyAsDepartment`)."

def qLocation : OpenQuestion where
  sections := [(.FI, "152.003")]
  question := "For an online request, what if the address given and the provider's records \
    point to different states?"
  assumed := "Either one pointing to Texas puts the person in this state."

def qRefund : OpenQuestion where
  sections := [(.FI, "152.302")]
  question := "§ 152.302(b)(3) excuses a refund when an agreement sets forwarding after the 10th \
    day, and (c) says money \"not yet been forwarded in accordance with the terms of an \
    agreement\" under (b)(3) is refunded under the other provisions. Is the refund owed before \
    the agreed day?"
  assumed := "Yes, if the money had not been forwarded when the request arrived; forwarding it \
    afterwards does not take the refund away (`refundOwed`). `refundOwedIfCMeansDefault` \
    computes the other reading, that (c) reaches only a licensee that has missed the agreed day."

def qForwardingWeekend : OpenQuestion where
  sections := [(.FI, "152.302"), (.GV, "311.014"), (.FI, "1.002")]
  question := "If the 10th day after money is received is a Saturday, Sunday or legal holiday, \
    does forwarding or committing it on the next business day still excuse a refund under \
    § 152.302(b)(1)-(2)?"
  assumed := "Yes: the ten days are a period under Gov't Code § 311.014(b) (`refundOwed`)."

def qPostal : OpenQuestion where
  sections := [(.FI, "152.004")]
  question := "§ 152.004(5) exempts only money transmission services by the Postal Service or its \
    agent. Is the Postal Service also an instrumentality of the United States under (4), so that \
    it is exempt for a currency exchange too?"
  assumed := "No: (5) governs the Postal Service (`excusedExchange`)."

def qCapBase : OpenQuestion where
  sections := [(.FI, "152.356")]
  question := "Are the percentage limits of § 152.356(b) taken of everything listed as \
    permissible, or only of what counts after the limits?"
  assumed := "Of everything permissible before the percentage limits (`Portfolio.base`)."

def qCount : OpenQuestion where
  sections := [(.FI, "152.407")]
  question := "Are a day's transactions and the day itself separate violations, so that the \
    counts add?"
  assumed := "Yes: transactions plus continuing days (`maxAdminPenalty`)."

def qStoredValue : OpenQuestion where
  sections := [(.FI, "152.003")]
  question := "Is a redeemable stablecoin \"stored value\" (§ 152.003(34): a claim against the \
    issuer evidenced by an electronic record), so that selling it, even for bitcoin, is money \
    transmission under § 152.003(22)(A)(ii)?"
  assumed := "Left to the facts: `sellsStoredValue` is the caller's to set, and the cases here \
    treat a stablecoin as money (§ 152.003(19)), not as stored value."

namespace CaseLaw

theorem qServices_settled : Settled qServices := sorry

theorem qOtherTokens_settled : Settled qOtherTokens := sorry

theorem qUnderReserved_settled : Settled qUnderReserved := sorry

theorem qLocation_settled : Settled qLocation := sorry

theorem qRefund_settled : Settled qRefund := sorry

def qForwardingWeekend_statute : StatuteAnswer qForwardingWeekend where
  citation := "Tex. Gov't Code § 311.014(b); Tex. Fin. Code §§ 1.002, 152.302(b)(1)-(2)"
  code := .GV
  sect := "311.014"
  words := "If the last day of any period is a Saturday, Sunday, or legal holiday, the period is \
    extended to include the next day that is not a Saturday, Sunday, or legal holiday."
  holding := "Yes. Forwarding or committing 'not later than the 10th day after' receipt is a ten-day \
    period whose last day is the 10th, so a closed 10th day extends it to the next open day. \
    Fin. Code § 1.002 applies ch. 311, and § 152.302 states no other computation rule."
  changed := false

theorem qPostal_settled : Settled qPostal := sorry

theorem qCapBase_settled : Settled qCapBase := sorry

theorem qCount_settled : Settled qCount := sorry

theorem qStoredValue_settled : Settled qStoredValue := sorry

end CaseLaw

end TxLaw.Rules.FI.MoneyServices
