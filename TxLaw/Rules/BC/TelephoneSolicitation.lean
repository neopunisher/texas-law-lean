import TxLaw.Rules.Core
import TxLaw.Invalid

/-!
# Business & Commerce Code chs. 301–305: telephone and fax solicitation

Written from the official text as downloaded (current through 2025), with the
amendments of S.B. 140 (89th Leg., in force 1 September 2025) included and
dated. Five statutes with five different scopes, kept apart:

* **ch. 301** – how a "consumer telephone call" must be made, and card charges;
* **ch. 302** – registration of telephone sellers, with its exemptions;
* **ch. 303** – calls soliciting for law enforcement-related charities;
* **ch. 304** – the Texas no-call list, fax notices, caller ID;
* **ch. 305** – calls to mobile phones that charge the person called, faxes, and
  the private action under 47 U.S.C. § 227.

Times of day are minutes after midnight (`9 * 60` is 9 a.m.). Money is in cents.

**Dated rules.** S.B. 140 § 6 applies its changes "only to conduct that occurs on
or after the effective date": texts and image messages became ch. 302
"telephone solicitations" and violations of chs. 304 and 305 became deceptive
trade practices on 1 September 2025.

Not modelled: the contents of a ch. 302 registration statement (§§ 302.102,
302.151–.153) and in-call disclosures (§ 302.202); ch. 303's registration form
and books; the Public Utility Commission's list rules (§§ 304.055–.062,
including the isolated-call rule of § 304.058); federal law, which also governs
these calls; S.B. 140's rule that having recovered more than once may not limit
a later recovery (§§ 302.003(b), 304.005(b) and the new § 305.055), since no
definition here takes prior recoveries. Time zones are not stated by the
statutes and are not modelled.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.BC.TelephoneSolicitation

def cites : List (Code × String) :=
  [(.BC, "301.001"), (.BC, "301.051"), (.BC, "301.052"), (.BC, "301.103"), (.BC, "301.104"),
   (.BC, "302.001"), (.BC, "302.052"), (.BC, "302.053"), (.BC, "302.054"), (.BC, "302.055"),
   (.BC, "302.056"), (.BC, "302.057"), (.BC, "302.058"), (.BC, "302.059"), (.BC, "302.060"),
   (.BC, "302.061"), (.BC, "302.101"), (.BC, "302.104"), (.BC, "302.106"), (.BC, "302.107"),
   (.BC, "302.251"), (.BC, "302.252"), (.BC, "302.253"), (.BC, "302.302"), (.BC, "303.053"),
   (.BC, "303.054"), (.BC, "303.103"), (.BC, "303.104"), (.BC, "303.153"), (.BC, "304.002"),
   (.BC, "304.004"), (.BC, "304.052"), (.BC, "304.053"), (.BC, "304.101"), (.BC, "304.102"),
   (.BC, "304.151"), (.BC, "304.252"), (.BC, "304.257"), (.BC, "304.258"), (.BC, "304.2581"),
   (.BC, "305.001"), (.BC, "305.002"), (.BC, "305.003"), (.BC, "305.052"), (.BC, "305.053"),
   (.BC, "305.054"), (.GV, "311.014")]
#guard citesExist cites

/-- S.B. 140's effective date. -/
def sb140 : Day := date 2025 9 1

/-! ## 1. Types -/

/-- A call as ch. 301 sees it. -/
structure ConsumerCall where
  day : Day
  /-- Minutes after midnight when the call is made. -/
  minute : Nat
  /-- § 301.001(4): "unsolicited". -/
  unsolicited : Bool := true
  /-- (4): "to a residential telephone number". -/
  toResidentialNumber : Bool := true
  /-- (4)(A)–(C): to sell, to extend credit, or to get information for that,
  in each case for a "consumer good or service". -/
  toSellOrGatherLeads : Bool := true
  /-- § 301.051(a)(1) -/
  atConsumersExpressRequest : Bool := false
  /-- (a)(2): "primarily in connection with an existing debt or contract" not yet completed. -/
  aboutExistingDebtOrContract : Bool := false
  /-- (a)(3): "a prior or existing business relationship". -/
  priorBusinessRelationship : Bool := false
  /-- (b)(1)(A)–(C), said "immediately after making contact". -/
  saysCallerName : Bool := true
  saysBusiness : Bool := true
  saysPurpose : Bool := true
  /-- (b)(3): an automated dial announcing device is used. -/
  usesDialAnnouncingDevice : Bool := false
  /-- (b)(3): it disconnects within the period of Utilities Code § 55.126. -/
  deviceDisconnectsInTime : Bool := true
  deriving DecidableEq, Repr

/-- The four ways a card charge is allowed. § 301.052 -/
structure CardSale where
  /-- (1)(A): full refund on notice within this many days of receipt, if offered. -/
  refundNoticeDays : Option Nat := none
  /-- (1)(B): refunds are processed within this many days. -/
  refundProcessedDays : Option Nat := none
  /-- (2): the consumer received a full written contract and returned a signed copy. -/
  signedContract : Bool := false
  /-- (3): a 501(c)(3) organization with its IRS exemption. -/
  exempt501c3 : Bool := false
  deriving DecidableEq, Repr

/-- What the message is. § 302.001(6-a), (7) -/
inductive Medium where
  | voiceCall | textOrImage
  deriving DecidableEq, Repr

/-- A communication as ch. 302 sees it. § 302.001(7) -/
structure Solicitation where
  day : Day
  medium : Medium := .voiceCall
  /-- "initiated by a seller or salesperson". -/
  initiatedBySeller : Bool := true
  /-- "a telephone call a purchaser makes in response to a solicitation sent by mail or ... other means". -/
  purchaserCallsInResponse : Bool := false
  /-- "to induce a person to purchase, rent, claim, or receive an item". -/
  toInduce : Bool := true
  deriving DecidableEq, Repr

/-- What §§ 302.053–.061 ask about a seller. -/
structure Seller where
  /-- § 302.053(1) -/
  securitiesOffering : Bool := false
  /-- (2): a publicly traded corporation registered with the SEC or State
  Securities Board, or its subsidiary or agent. -/
  publiclyTraded : Bool := false
  /-- (3): an Insurance Code licensee, the transaction being governed by that code. -/
  insuranceTransaction : Bool := false
  /-- (4), § 302.001(6): a supervised financial institution or its parent, subsidiary or affiliate. -/
  supervisedFinancial : Bool := false
  /-- (5): regulated by the Public Utility Commission, or an affiliate. -/
  pucRegulated : Bool := false
  /-- (5): the exemption does not reach its automated dial announcing devices. -/
  usingDialAnnouncingDevice : Bool := false
  /-- (6) -/
  fccLicensed : Bool := false
  /-- (7) -/
  negativeOptionPlan : Bool := false
  /-- (8): filing requirements under Occupations Code ch. 1803. -/
  occupations1803 : Bool := false
  /-- (9): a CFTC-regulated transaction by a current registrant. -/
  cftcRegistered : Bool := false
  /-- § 302.054(1): newspaper, magazine or cable subscriptions. -/
  subscriptions : Bool := false
  /-- (2): periodic shipments the consumer consented to in advance. -/
  periodicShipments : Bool := false
  /-- (3)(A): catalogs with descriptions and prices. -/
  catalogWithPrices : Bool := false
  /-- (3)(B): pages of the catalog. -/
  catalogPages : Nat := 0
  /-- (3)(C): states it is distributed in. -/
  catalogStates : Nat := 0
  /-- (3)(D): annual circulation, in customers. -/
  catalogCirculation : Nat := 0
  /-- § 302.055: an educational institution or a 501(c)(3). -/
  educationalOrCharity : Bool := false
  /-- § 302.056: the purchaser is a business buying to resell, recycle or manufacture. -/
  salesToBusinessForResaleOrReuse : Bool := false
  /-- § 302.057 -/
  sellsFood : Bool := false
  /-- § 302.058(1): a contract to maintain or repair an item bought from this seller. -/
  serviceOnPriorPurchase : Bool := false
  /-- (2)(A): "soliciting business from a former or current customer". -/
  solicitsOwnCustomers : Bool := false
  /-- Whole years operated under the same business name. (2)(B), § 302.059(2) -/
  yearsUnderName : Nat := 0
  /-- § 302.059(1)(A): no sale completed or provisionally accepted on the call. -/
  noSaleOnCall : Bool := false
  /-- (1)(B): the major presentation is face-to-face, later. -/
  faceToFaceLater : Bool := false
  /-- (1)(C): nobody is sent to collect or deliver directly after the call. -/
  noCourierAfterCall : Bool := false
  /-- (2): runs a retail establishment with goods continuously on display, where
  a majority of its business is done. -/
  majorityRetail : Bool := false
  /-- § 302.061: "an isolated transaction" outside "a pattern of repeated transactions". -/
  isolatedTransaction : Bool := false
  deriving DecidableEq, Repr

/-- A relationship between a telemarketer and a consumer. § 304.002(4), § 304.004(2) -/
structure Relationship where
  /-- (4)(A): "a voluntary two-way communication". -/
  twoWayCommunication : Bool := true
  /-- (4)(B): about a consumer good or service the person offers. -/
  aboutItsGoods : Bool := true
  /-- (4)(C), (2)(B): the day either party terminated it, if one has. -/
  terminatedOn : Option Day := none
  deriving DecidableEq, Repr

/-- A consumer's number on the Texas no-call list. §§ 304.051–.053 -/
structure Listing where
  /-- The date the number first appears on a published list. -/
  firstPublished : Day
  /-- § 304.053(a): how many times the entry has been renewed, each time for one
  further three-year period. -/
  renewals : Nat := 0
  deriving DecidableEq, Repr

/-- A call as ch. 304 sees it. -/
structure TelemarketingCall where
  day : Day
  /-- § 304.002(9): unsolicited, to sell, extend credit or gather leads. -/
  telemarketing : Bool := true
  /-- The number called, if it is on the Texas no-call list. -/
  listing : Option Listing := none
  /-- § 304.004(1)(A): the consumer placed the call after a solicitation. -/
  consumerCalledAfterSolicitation : Bool := false
  /-- (1)(B): or in response to advertising by direct mail making all required disclosures. -/
  consumerCalledAfterProperMailer : Bool := false
  /-- (2): the relationship, if any. -/
  relationship : Option Relationship := none
  /-- (3): the call is to a business. -/
  toBusiness : Bool := false
  /-- (3): by fax. -/
  byFax : Bool := false
  /-- (3), (5)(C): the person called has said it does not wish to be called. -/
  toldNotToCall : Bool := false
  /-- (4) -/
  toCollectDebt : Bool := false
  /-- (5): the caller is a state licensee. -/
  stateLicensee : Bool := false
  /-- (5)(A) -/
  usesAutodialer : Bool := false
  /-- (5)(B): no sale or payment until after a face-to-face presentation. -/
  faceToFaceBeforePayment : Bool := false
  deriving DecidableEq, Repr

/-- A fax solicitation's required statement. § 304.101 -/
structure FaxNotice where
  completeName : Bool := true
  streetAddress : Bool := true
  /-- (2): a toll-free or local number. -/
  telephoneNumber : Bool := true
  /-- (2)(A): answered by a capable person 9 to 5 on weekdays. -/
  answeredBusinessHours : Bool := true
  /-- (2)(B): or automatically deletes the recipient's number. -/
  autoDeletes : Bool := false
  points : Nat := 12
  deriving DecidableEq, Repr

/-- Caller identification conduct on a telemarketing call. § 304.151 -/
structure CallerId where
  /-- (a): the number is blocked to evade caller identification. -/
  blocksToEvade : Bool := false
  /-- (b)(1): interferes with or circumvents the recipient's service. -/
  interferes : Bool := false
  /-- (b)(2): fails to provide information though capable of it. -/
  withholdsThoughCapable : Bool := false
  /-- (b)(3): transmits misleading information or misrepresents the origin. -/
  misleading : Bool := false
  /-- (c): what is shown is the name and number of the person the call is made for. -/
  showsPrincipal : Bool := false
  deriving DecidableEq, Repr

/-- A call or fax as ch. 305 sees it. -/
structure ChargedMessage where
  /-- § 305.001: a call or automatic dial announcing device, "for the purpose of making a sale". -/
  forSale : Bool := true
  /-- (1): the caller knows or should know it is a mobile phone charged for this call. -/
  knownChargedMobile : Bool := false
  /-- §§ 305.002–.003: a transmission to a fax "for the purpose of a solicitation or sale". -/
  isFax : Bool := false
  /-- § 305.002: the recipient is charged for the transmission. -/
  recipientCharged : Bool := false
  /-- The called person consented beforehand. -/
  consented : Bool := false
  /-- Minutes after midnight. § 305.003 -/
  minute : Nat := 12 * 60
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Chapter 301 -/

/-- § 301.001(4): a "consumer telephone call". -/
def consumerTelephoneCall (c : ConsumerCall) : Bool :=
  c.unsolicited && c.toResidentialNumber && c.toSellOrGatherLeads

/-- § 301.051(a): the section does not apply. -/
def excepted301 (c : ConsumerCall) : Bool :=
  c.atConsumersExpressRequest || c.aboutExistingDebtOrContract || c.priorBusinessRelationship

/-- § 301.051(b)(2): "after 12 noon and before 9 p.m. on a Sunday or after 9
a.m. and before 9 p.m. on a weekday or a Saturday". -/
def permittedHour (d : Day) (minute : Nat) : Bool :=
  (if d.weekday == 6 then 12 * 60 < minute else 9 * 60 < minute) && minute < 21 * 60

/-- § 301.051(b): the call breaks the section. -/
def violates301 (c : ConsumerCall) : Bool :=
  consumerTelephoneCall c && !excepted301 c &&
    !(c.saysCallerName && c.saysBusiness && c.saysPurpose && permittedHour c.day c.minute
      && (!c.usesDialAnnouncingDevice || c.deviceDisconnectsInTime))

/-- § 301.052: may the seller charge the consumer's card? The refund terms must
give the consumer until "the seventh day" and process "not later than the 30th day". -/
def mayChargeCard (s : CardSale) : Bool :=
  (match s.refundNoticeDays, s.refundProcessedDays with
   | some n, some p => 7 ≤ n && p ≤ 30
   | _, _ => false)
  || s.signedContract || s.exempt501c3

/-- § 301.103(a): "not more than $10,000 for each violation", for knowing ones. -/
def maxPenalty301 (knowingViolations : Nat) : Cents := knowingViolations * 10_000_00

/-- § 301.104: damages "may not be less than the amount the consumer paid",
before attorney's fees and costs. -/
def minDamages301 (amountPaid : Cents) : Cents := amountPaid

/-! ### Chapter 302 -/

/-- § 302.001(7): a "telephone solicitation". Before 1 September 2025 the
definition spoke only of "a telephone call a seller or salesperson initiates". -/
def telephoneSolicitation (s : Solicitation) : Bool :=
  s.toInduce &&
    (s.purchaserCallsInResponse
      || (s.initiatedBySeller && (s.medium == .voiceCall || decide (sb140 ≤ s.day))))

/-- § 302.054(3): the catalog exemption, all four requirements. -/
def catalogExempt (s : Seller) : Bool :=
  s.catalogWithPrices && 24 ≤ s.catalogPages && 2 ≤ s.catalogStates
    && 250_000 ≤ s.catalogCirculation

/-- §§ 302.053–.059, 302.061: the seller is outside ch. 302. -/
def exempt302 (s : Seller) : Bool :=
  s.securitiesOffering || s.publiclyTraded || s.insuranceTransaction || s.supervisedFinancial
    || (s.pucRegulated && !s.usingDialAnnouncingDevice) || s.fccLicensed || s.negativeOptionPlan
    || s.occupations1803 || s.cftcRegistered || s.subscriptions || s.periodicShipments
    || catalogExempt s || s.educationalOrCharity || s.salesToBusinessForResaleOrReuse
    || s.sellsFood || s.serviceOnPriorPurchase || (s.solicitsOwnCustomers && 2 ≤ s.yearsUnderName)
    || (s.noSaleOnCall && s.faceToFaceLater && s.noCourierAfterCall)
    || (s.majorityRetail && 2 ≤ s.yearsUnderName) || s.isolatedTransaction

/-- § 302.060: a telemarketing service firm working under contract to a seller
is exempt after three years under one name with at least 75 percent of its
contracts for exempt persons. The text says persons exempt "under this
section", that is, other such firms; it is read here as persons exempt under
the chapter (`CaseLaw.serviceFirmExemptFor`). -/
def serviceFirmExempt (contractsForSeller : Bool) (yearsUnderName exemptContractPercent : Nat) : Bool :=
  contractsForSeller && 3 ≤ yearsUnderName && 75 ≤ exemptContractPercent

/-- § 302.101(a): the seller needs a registration certificate for the location. -/
def mustRegister (s : Seller) (m : Solicitation) (fromOrToTexas : Bool := true) : Bool :=
  telephoneSolicitation m && fromOrToTexas && !exempt302 s

/-- § 302.106: the filing fee. -/
def filingFee : Cents := 200_00
/-- § 302.107(1): the security that must accompany the statement. -/
def security : Cents := 10_000_00

/-- § 302.252: knowingly acting "as a salesperson on behalf of a seller who
violates the registration requirements". -/
def salespersonOffense (knowingly sellerViolatesRegistration : Bool) : Option Grade :=
  if knowingly && sellerViolatesRegistration then some .classA else none

/-- § 302.251: a knowing violation of the named sections is a Class A misdemeanor. -/
def offense302 (section_ : String) (knowingly : Bool) : Option Grade :=
  if knowingly && ["302.101", "302.105", "302.201", "302.202", "302.203"].contains section_
  then some .classA else none

/-- § 302.253: knowingly implying a free item and asking for a card or checking
account number to charge as a condition of receiving it. -/
def freeItemCardOffense (knowingly impliesFree requiresAccountCharge : Bool) : Option Grade :=
  if knowingly && impliesFree && requiresAccountCharge then some .classA else none

/-- § 302.302(a): "not more than $5,000 for each violation". -/
def maxPenalty302 (violations : Nat) : Cents := violations * 5_000_00

/-- § 302.302(b): for violating an injunction, $25,000 each and $50,000 in all. -/
def maxInjunctionPenalty302 (violations : Nat) : Cents := min (violations * 25_000_00) 50_000_00

/-! ### Chapter 303 -/

/-- § 303.104: "after 9 a.m. and before 7 p.m., Monday through Friday". -/
def permittedHourPoliceCharity (d : Day) (minute : Nat) : Bool :=
  d.weekday < 5 && 9 * 60 < minute && minute < 19 * 60

/-- § 303.053: the first registration is filed "before the 10th working day
before the date the organization begins telephone solicitation", so more than
ten working days ahead. -/
def initialRegistrationTimely (filedWorkingDaysBeforeStart : Nat) : Bool :=
  10 < filedWorkingDaysBeforeStart

/-- § 303.103(a): if less than 90 percent reaches the organization, "the
commercial telephone solicitor" must give both percentages before accepting a
contribution. The words put the duty on no one else: an organization calling
with its own staff is not named. -/
def mustDiscloseSplit (collected paidToOrganization : Cents)
    (commercialSolicitorCalls : Bool := true) : Bool :=
  commercialSolicitorCalls && paidToOrganization * 100 < collected * 90

/-- § 303.054(a): the registration expires "on the 15th day of the fifth month
after the last day of the organization's fiscal year". -/
def registrationExpires (fiscalYearEnd : Day) : Day :=
  let (y, m, _) := fiscalYearEnd.ymd
  if m + 5 ≤ 12 then date y (m + 5) 15 else date (y + 1) (m + 5 - 12) 15

/-- § 303.153(a)(4): "not more than $25,000 for each violation". -/
def maxPenalty303 (violations : Nat) : Cents := violations * 25_000_00
/-- § 303.153(b): violating an injunction: "not less than $100,000". -/
def minInjunctionPenalty303 : Cents := 100_000_00

/-! ### Chapter 304 -/

/-- § 304.053(a): an entry expires on the third anniversary of first publication,
and "may be renewed for successive three-year periods": each renewal adds one,
counted from first publication. **A choice**, here and in § 304.004(2): an anniversary is Core's
`plusYears`, 12 months a year (Gov't Code § 311.005(12)) ending as § 311.014(c)
ends a count of months, which § 311.002 applies to this code. So the anniversary
of 29 February is 28 February in a year without a 29th. -/
def onList (l : Listing) (d : Day) : Bool :=
  decide (l.firstPublished ≤ d) && decide (d < plusYears l.firstPublished (3 * (l.renewals + 1)))

/-- One renewal of an entry first published 1 January 2015 lasts to 1 January 2021. -/
example : onList { firstPublished := date 2015 1 1, renewals := 1 } (date 2020 12 31) = true ∧
    onList { firstPublished := date 2015 1 1, renewals := 1 } (date 2021 1 1) = false := by decide

/-- § 304.004(2): the call is in connection with an established business
relationship (§ 304.002(4)), or a terminated one before the later of the first
list with the number and the first anniversary of termination. For a
terminated relationship (2)(B) says only "a business relationship"; the tests
of § 304.002(4)(A)–(B) are applied to it too. -/
def relationshipExcepts (r : Relationship) (l : Option Listing) (d : Day) : Bool :=
  r.twoWayCommunication && r.aboutItsGoods &&
    match r.terminatedOn with
    | none => true
    | some t =>
        decide (d < plusYears t 1)
          || (match l with | some l => decide (d < l.firstPublished) | none => false)

/-- § 304.004(1)–(5): ch. 304 does not apply to the call. -/
def excluded304 (c : TelemarketingCall) : Bool :=
  c.consumerCalledAfterSolicitation || c.consumerCalledAfterProperMailer
    || (match c.relationship with
        | some r => relationshipExcepts r c.listing c.day
        | none => false)
    || (c.toBusiness && !c.byFax && !c.toldNotToCall)
    || c.toCollectDebt
    || (c.stateLicensee && !c.usesAutodialer && c.faceToFaceBeforePayment && !c.toldNotToCall)

/-- § 304.052: a call "more than 60 days after the date the telephone number
appears on the current list", read as the date it first appeared
(`CaseLaw.whichAppearanceStartsSixtyDays`). -/
def violatesNoCall (c : TelemarketingCall) : Bool :=
  c.telemarketing && !excluded304 c &&
    match c.listing with
    | some l => onList l c.day && decide (l.firstPublished.n + 60 < c.day.n)
    | none => false

/-- § 304.101: the fax solicitation carries the statement. -/
def faxNoticeComplies (n : FaxNotice) : Bool :=
  n.completeName && n.streetAddress && n.telephoneNumber
    && (n.answeredBusinessHours || n.autoDeletes) && 12 ≤ n.points

/-- § 304.102: after a stop request: acknowledge in writing within 24 hours, and
send nothing to the named numbers "other than a single transmission" to
acknowledge (which `laterTransmissions` does not count). -/
def stopRequestHonored (hoursToAcknowledge laterTransmissions : Nat) : Bool :=
  hoursToAcknowledge ≤ 24 && laterTransmissions == 0

/-- § 304.151(a)–(c). -/
def violatesCallerId (i : CallerId) : Bool :=
  i.blocksToEvade || i.interferes || i.withholdsThoughCapable || (i.misleading && !i.showsPrincipal)

/-- § 304.252(a)–(b): the attorney general's civil penalty ceiling. -/
def maxPenalty304 (violations : Nat) (wilfulOrKnowing : Bool) : Cents :=
  violations * (if wilfulOrKnowing then 3_000_00 else 1_000_00)

/-- § 304.257(a): may a consumer on the list sue? The suit is "based on the
second or a subsequent violation", after notice to the telemarketer, a verified
complaint filed within 30 days of the call, and no agency action "before the
121st day after the date the complaint is filed" — so not before that day.
`daysFromCallToComplaint` is held to the 30 the section names; where the 30th day
is a weekend or holiday use `mayBringNoCallActionOn`. -/
def mayBringNoCallAction (violations : Nat) (onNoCallList notifiedTelemarketer : Bool)
    (daysFromCallToComplaint daysSinceComplaint : Nat)
    (agencyActedBefore121stDay : Bool) : Bool :=
  onNoCallList && 2 ≤ violations && notifiedTelemarketer && daysFromCallToComplaint ≤ 30
    && 121 ≤ daysSinceComplaint && !agencyActedBefore121stDay

/-- § 304.257(a)(2): the last day to file the verified complaint, "the 30th day
after the date of the call", carried past a Saturday, Sunday or legal holiday
(Gov't Code § 311.014(b)). -/
def complaintLastDay (holiday : Holidays) (call : Day) : Day :=
  (call.plus 30).rollPast fun d => isWeekend d || holiday d

/-- `mayBringNoCallAction` from the days of the call and the complaint, with
§ 311.014(b) on the filing. A complaint filed before the call cannot state "the
relevant facts surrounding the violation". The wait of (a)(3) is counted as
there. -/
def mayBringNoCallActionOn (holiday : Holidays) (violations : Nat)
    (onNoCallList notifiedTelemarketer : Bool) (call complaint : Day)
    (daysSinceComplaint : Nat) (agencyActedBefore121stDay : Bool) : Bool :=
  onNoCallList && 2 ≤ violations && notifiedTelemarketer
    && decide (call ≤ complaint) && decide (complaint ≤ complaintLastDay holiday call)
    && 121 ≤ daysSinceComplaint && !agencyActedBefore121stDay

/-- The 30th day after Friday 7 March 2025 is a Sunday: Monday 7 April is in time,
Tuesday the 8th is not, and neither is a complaint dated before the call. -/
example :
    mayBringNoCallActionOn noHolidays 2 true true (date 2025 3 7) (date 2025 4 7) 121 false
      = true ∧
    mayBringNoCallActionOn noHolidays 2 true true (date 2025 3 7) (date 2025 4 8) 121 false
      = false ∧
    mayBringNoCallActionOn noHolidays 2 true true (date 2025 3 7) (date 2025 3 6) 121 false
      = false := by decide

/-- § 304.257(b): "not to exceed $500 for each violation" of § 304.052, only if
wilful or knowing. -/
def maxNoCallDamages (violations : Nat) (wilfulOrKnowing : Bool) : Cents :=
  if wilfulOrKnowing then violations * 500_00 else 0

/-- § 304.258(a)(1), (b): fax damages: the greater of actual loss or $500 a
violation, up to three times that if wilful or knowing. -/
def faxDamages (actual : Cents) (violations : Nat) : Cents := max actual (violations * 500_00)

/-- § 304.258(b): the most a court may increase them to. -/
def faxDamagesMax (actual : Cents) (violations : Nat) (wilfulOrKnowing : Bool) : Cents :=
  if wilfulOrKnowing then 3 * faxDamages actual violations else faxDamages actual violations

/-! ### Chapter 305 -/

/-- § 305.001: a sales call to a mobile phone that is charged for it, without consent. -/
def violates305_001 (m : ChargedMessage) : Bool :=
  !m.isFax && m.forSale && m.knownChargedMobile && !m.consented

/-- § 305.002: a solicitation fax the recipient pays for, without prior consent. -/
def violates305_002 (m : ChargedMessage) : Bool := m.isFax && m.recipientCharged && !m.consented

/-- § 305.003: a solicitation fax "after 11 p.m. and before 7 a.m." -/
def violates305_003 (m : ChargedMessage) : Bool :=
  m.isFax && (23 * 60 < m.minute || m.minute < 7 * 60)

/-- § 305.052: each is a Class C misdemeanor. -/
def offense305 (m : ChargedMessage) : Option Grade :=
  if violates305_001 m || violates305_002 m || violates305_003 m then some .classC else none

/-- § 305.053(a): the private action lies for a violation of 47 U.S.C. § 227, its
regulations, or Subchapter A of this chapter, by a person who receives the
communication "against the person who originates" it. -/
def mayBring305053 (violatesFederal227 : Bool) (m : ChargedMessage) : Bool :=
  violatesFederal227 || violates305_001 m || violates305_002 m || violates305_003 m

/-- The private action for these violations first existed on 1 September 1999
(as § 35.47(f); re-enacted as § 305.053 effective 1 April 2009). The Supreme
Court of Texas held faxes sent earlier not actionable (Chair King, Inc. v. GTE
Mobilnet of Houston, Inc., 184 S.W.3d 707 (Tex. 2006)). -/
def privateActionFrom : Day := date 1999 9 1

/-- § 305.053(a) for a communication made on `d`. -/
def privateActionFor (d : Day) (violatesFederal227 : Bool) (m : ChargedMessage) : Bool :=
  decide (privateActionFrom ≤ d) && mayBring305053 violatesFederal227 m

/-- What **the words** of § 305.053(a) count: "A person who receives a
communication". -/
def countableByWords (received : Nat) : Nat := received

/-- The Dallas court of appeals: a limit to calls "received" would be narrower
than the federal statute's calls made, and preempted. Decided on the same words
in former § 35.47(f). -/
def receivedLimitPreempted : Invalidation where
  target := (.BC, "305.053")
  provision := "(a)"
  citation := "First National Collection Bureau, Inc. v. Walker, No. 05-10-00129-CV (Tex. App.—Dallas, July 14, 2011)"
  court := .appeals
  decided := date 2011 7 14
  facial := false
  words := "Accordingly, assuming without deciding Texas law was intended to create a right of action only for calls “received,” such law is preempted by the TCPA."
  holding := "for a violation of 47 U.S.C. § 227, calls made to the person count even if not shown to have been received"

/-- The calls that count in a suit, with that holding applied: every call made,
for a federal violation; those received, for a Subchapter A violation. -/
def countableCalls (violatesFederal227 : Bool) (made received : Nat) : Nat :=
  if violatesFederal227 then made else countableByWords received

/-- § 305.053(b): "the greater of" $500 a violation or actual damages. -/
def damages305 (violations : Nat) (actual : Cents) : Cents := max (violations * 500_00) actual

/-- § 305.053(c): the most for a knowing or intentional violation: the greater of
$1,500 a violation or three times actual damages. -/
def maxDamages305 (violations : Nat) (actual : Cents) (knowing : Bool) : Cents :=
  if knowing then max (violations * 1_500_00) (3 * actual) else damages305 violations actual

/-- §§ 302.303, 304.2581, 305.054: is a violation of the chapter a deceptive
trade practice when the conduct occurs on `d`? Chapters 301 and 303 have no such
section. -/
def deceptiveTradePractice (chapter : Nat) (d : Day) : Bool :=
  chapter == 302 || ((chapter == 304 || chapter == 305) && decide (sb140 ≤ d))

/-! ## 3. Statements and proofs -/

/-- Noon on a Sunday is too early and 9 p.m. is too late: "after" and "before"
are strict. 6 April 2025 was a Sunday. -/
theorem hour_boundaries :
    permittedHour (date 2025 4 6) (12 * 60) = false ∧
    permittedHour (date 2025 4 6) (12 * 60 + 1) = true ∧
    permittedHour (date 2025 4 7) (9 * 60 + 1) = true ∧
    permittedHour (date 2025 4 7) (21 * 60) = false := by decide

/-- **Two calling windows.** 8 p.m. on a Monday is a lawful hour for a sales call
(§ 301.051) and not for a police-charity call (§ 303.104); Saturdays are barred
for the charity and open to the salesman. -/
theorem police_charity_hours_are_narrower :
    permittedHour (date 2025 4 7) (20 * 60) = true ∧
    permittedHourPoliceCharity (date 2025 4 7) (20 * 60) = false ∧
    permittedHour (date 2025 4 5) (10 * 60) = true ∧
    permittedHourPoliceCharity (date 2025 4 5) (10 * 60) = false := by decide

/-- A sales text was not a ch. 302 "telephone solicitation" the day before
S.B. 140 and is one from that day. -/
theorem sb140_reaches_texts :
    telephoneSolicitation { day := date 2025 8 31, medium := .textOrImage } = false ∧
    telephoneSolicitation { day := date 2025 9 1, medium := .textOrImage } = true := by decide

/-- A two-year-old business calling its own former customers need not register;
a one-year-old one must. -/
theorem former_customer_exemption :
    let m : Solicitation := { day := date 2025 4 7 }
    mustRegister { solicitsOwnCustomers := true, yearsUnderName := 2 } m = false ∧
    mustRegister { solicitsOwnCustomers := true, yearsUnderName := 1 } m = true := by decide

/-- A number first published 1 January 2025 may still be called on 2 March, the
60th day after; a call on 3 March breaks § 304.052. -/
theorem sixty_day_grace :
    let l : Listing := { firstPublished := date 2025 1 1 }
    violatesNoCall { day := date 2025 3 2, listing := some l } = false ∧
    violatesNoCall { day := date 2025 3 3, listing := some l } = true := by decide

/-- A lawsuit on a no-call violation cannot be filed until the agency has had
its 120 days. (The last clause counts 31 days against the 30 named; for a 30th
day on a weekend or holiday see `mayBringNoCallActionOn`.) -/
theorem no_call_suit_waits :
    mayBringNoCallAction 2 true true 30 120 false = false ∧
    mayBringNoCallAction 2 true true 30 121 false = true ∧
    mayBringNoCallAction 2 false true 30 121 false = false ∧
    mayBringNoCallAction 2 true true 31 121 false = false := by decide

/-- A customer who left stays callable for a year, list or no list. -/
theorem terminated_customer :
    let l : Listing := { firstPublished := date 2024 1 1 }
    let r : Relationship := { terminatedOn := some (date 2024 6 1) }
    violatesNoCall { day := date 2025 5 31, listing := some l, relationship := some r } = false ∧
    violatesNoCall { day := date 2025 6 1, listing := some l, relationship := some r } = true := by
  decide

/-- The edges: 11:00 p.m. and 7:00 a.m. exactly are both lawful fax times. -/
theorem fax_hour_edges :
    violates305_003 { isFax := true, minute := 23 * 60 } = false ∧
    violates305_003 { isFax := true, minute := 7 * 60 } = false ∧
    violates305_003 { isFax := true, minute := 23 * 60 + 1 } = true := by decide

/-- A free call to the recipient's phone is not a § 305.001 violation, whatever
the consent. -/
theorem unmetered_mobile_outside_305001 :
    violates305_001 { knownChargedMobile := false, consented := false } = false := by decide

/-- Since S.B. 140 a no-call violation is a deceptive trade practice; before, it
was not made one by these chapters. -/
theorem dtpa_reach :
    deceptiveTradePractice 304 (date 2025 8 31) = false ∧
    deceptiveTradePractice 304 (date 2025 9 1) = true ∧
    deceptiveTradePractice 301 (date 2025 9 1) = false := by decide

/-- **Words and holding part.** Ninety-eight calls made, four shown received:
$2,000 on the words, $49,000 as the Dallas court applies the federal act. -/
theorem made_versus_received :
    damages305 (countableByWords 4) 0 = 2_000_00 ∧
    damages305 (countableCalls true 98 4) 0 = 49_000_00 ∧
    maxDamages305 (countableCalls true 98 4) 0 true = 147_000_00 := by decide

/-! ### Questions for case law -/

namespace CaseLaw

/-- `violatesNoCall`, `sixty_day_grace`. -/
def whichAppearanceStartsSixtyDays : OpenQuestion where
  sections := [(.BC, "304.052"), (.BC, "304.051")]
  question := "The list is republished each quarter. Do the 60 days of § 304.052 run from the \
    number's first appearance, or afresh from each \"current list\" it appears on?"
  assumed := "From the first appearance."

/-- `telephoneSolicitation`, `sb140_reaches_texts`. -/
def textsBeforeSb140 : OpenQuestion where
  sections := [(.BC, "302.001")]
  question := "Before 1 September 2025, was a sales text message \"a telephone call a seller or \
    salesperson initiates\"?"
  assumed := "No."

/-- `deceptiveTradePractice`, `mayBringNoCallAction`. -/
def dtpaAroundNoCallPreconditions : OpenQuestion where
  sections := [(.BC, "304.2581"), (.BC, "304.257")]
  question := "May a consumer use the DTPA remedy of § 304.2581 for a no-call violation without \
    meeting § 304.257(a)'s notice, complaint and waiting conditions?"
  assumed := "Not decided by the definitions: each route is computed separately."

/-- `mayBringNoCallAction`, `maxNoCallDamages`. -/
def firstViolationCounted : OpenQuestion where
  sections := [(.BC, "304.257")]
  question := "The suit is \"based on the second or a subsequent violation\". Do the damages of \
    § 304.257(b), \"for each violation\", include the first call?"
  assumed := "The caller of `maxNoCallDamages` supplies the number counted."

/-- `serviceFirmExempt`. -/
def serviceFirmExemptFor : OpenQuestion where
  sections := [(.BC, "302.060")]
  question := "Must 75 percent of the firm's contracts be for persons exempt \"under this \
    section\" (other service firms), as written, or exempt under the chapter?"
  assumed := "Exempt under the chapter."

/-- `violates305_001`. -/
def whatIsChargedForThatCall : OpenQuestion where
  sections := [(.BC, "305.001")]
  question := "Under a plan with unlimited or bucketed minutes, is a called person \"charged for \
    that specific call\"?"
  assumed := "The charge is a fact the case supplies (`knownChargedMobile`)."

theorem whichAppearanceStartsSixtyDays_settled : Settled whichAppearanceStartsSixtyDays := sorry
theorem textsBeforeSb140_settled : Settled textsBeforeSb140 := sorry
theorem dtpaAroundNoCallPreconditions_settled : Settled dtpaAroundNoCallPreconditions := sorry
theorem whatIsChargedForThatCall_settled : Settled whatIsChargedForThatCall := sorry
theorem firstViolationCounted_settled : Settled firstViolationCounted := sorry
theorem serviceFirmExemptFor_settled : Settled serviceFirmExemptFor := sorry

end CaseLaw

/-- The sections whose 2025 amendments the dated rules account for. -/
def versioned : List (Code × String) :=
  [(.BC, "302.001"), (.BC, "304.2581"), (.BC, "305.054")]

#guard versioned.all cites.contains

end TxLaw.Rules.BC.TelephoneSolicitation
