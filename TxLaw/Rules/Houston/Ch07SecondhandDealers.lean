import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 7: antique dealers, metal recyclers, precious metals dealers, common markets and secondhand resellers

Written from the printed code (Supplement No. 92; Chapter 7 as amended through
Ord. No. 2024-218), in three passes:

1. **Types** – a business (what it buys and sells), a seller (age, papers), a
   moment counted in hours from a Monday midnight with a list of holidays, days
   and business days for deadlines, licenses by article.
2. **The text, clause by clause** – Article I (the § 7-3 penalty, § 7-4
   retention, §§ 7-5 and 7-6, and the revocation process printed inside § 7-6 as
   "Sec 7-7"); Article II (antique, resale media and clothing dealers: license,
   records, the 72-hour hold, minors, revocation, § 7-26); Article III (metal
   recyclers: definitions, fixed location, licenses and their two-year term,
   payment and cash transaction cards, records, the 72-business-hour hold, minors,
   holds for suspected stolen property, catalytic converters, marked property,
   yards and hours, revocation, variances and their 20-year term); Article IV
   (crafted precious metals dealers: definitions, temporary licenses, deadlines,
   the 11-day hold, police holds, minors, revocation); Article V (common markets:
   definition, records, fee tiers, § 7-117); Article VI (secondhand resellers).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **Metal recycler and secondhand reseller define each other away.** § 7-51
  says a metal recycler "does not include secondhand reseller as defined in
  chapter 7, article VI"; § 7-121 says a secondhand reseller "does not include
  metal recycler as defined in chapter 7, article III". A business that buys
  scrap metal and resells used goods satisfies both definitions as either one
  and not the other, and the text does not say which
  (`circular_definitions`).
* **"Article III" still means the old secondhand article.** §§ 7-16 and 7-17
  accept a license "as a secondhand reseller pursuant to article III of this
  chapter", and § 7-117 frees common-market sellers from "articles II or III";
  since Ord. No. 2016-964 Article III is metal recyclers and secondhand resellers
  are Article VI (`stale_article_three`). Read literally, a common-market seller
  of used goods is freed from the metal recycler article, which rarely reaches a
  seller, and not from Article VI. § 7-108(b) exempts a market's vendors from
  "separate permits for that common market"; that is read here as permits to
  sell at the market, not as freeing them from Article VI (`cmPermitsNeeded`, an
  open question below).
* **An antique dealer that sells is a secondhand reseller.** § 7-121 reaches
  anyone who "offers or exposes for sale" or "possesses with intent to sell" "any
  item that was previously used"; an antique dealer deals in "used items".
  § 7-17 accepts a secondhand reseller's license for Article II, but § 7-122
  accepts nothing but its own (and § 7-2 the state pawnbroker); so, read
  literally, an Article II license alone never suffices
  (`article_two_license_never_suffices`). § 7-121 applies "except where the
  context clearly indicates a different meaning", and a court could read
  Article II's separate scheme as such a context.
* **The § 7-61 parental-consent exception cannot be used.** § 7-61(a)(1) lets a
  metal recycler buy from a minor accompanied by a consenting parent, but
  § 7-58(a)(4) requires the record of every public transaction other than
  aluminum cans to hold "Evidence that the person transferring, selling or
  otherwise giving the items is at least 18 years of age"
  (`minor_exception_unusable`). Only the aluminum-can exception survives, unless
  the consenting parent may be recorded as the person transferring (an open
  question below).
* **The § 7-90(b) exceptions cannot shorten (a).** § 7-90(a) forbids disposal
  "for 11 days after receipt", without exception; (b)'s three exceptions relax
  only (b)'s own ban, "before the 11th day after the required report is filed".
  A dealer within an exception is still bound by (a)
  (`hold_exceptions_swallowed`). § 7-88(d) requires the report "by the close of
  business on each day on which the dealer is open", so in the ordinary case
  the report is filed the day of receipt; then (a) runs a day longer than (b)
  (`hold_a_longer_than_b`) and the exceptions change nothing
  (`exceptions_idle_on_same_day_report`). They matter only for a report filed
  late (`exceptions_matter_on_late_report`).
* **A police hold of "not to exceed 60 days" lasts until released.** § 7-90(c)
  limits a hold to 60 days; (d) forbids disposal "until the hold is released in
  writing ... or by court order". On day 61 with no release the two disagree
  (`police_hold_two_readings`).
* **"Five percent or more than the scrap value".** § 7-81 excludes "scrap or a
  broken item selling at five percent or more than the scrap value"; an intact
  item is not excluded by its price (`intact_never_excluded_by_price`; a choice,
  since the "Dealer" definition says "items"). The state
  definition (Occ. Code § 1956.051(3)(D)) says of any item "105 percent or more
  of the scrap value"; read as "five percent of", the city's words exclude all
  scrap and broken items bought at melt value (`five_percent_readings`).
* **A state exception that could swallow the holds.** § 7-82(c) adopts the
  exceptions of Occ. Code ch. 1956, subch. B. One, § 1956.059(2), excepts metal
  "reported by a dealer" to a municipal agency under "a municipal ordinance".
  Every purchase is reported under § 7-88, so read to reach that report the
  exception would leave § 7-90 nothing to hold (`own_report_two_readings`).
* **The precious metals penalty points both ways.** §§ 7-88(d) and 7-90(e)
  punish "as provided by section 1-6" (a fine to $500, no floor), but § 7-3
  punishes "any person who shall violate any portion of this chapter" $100 to
  $500; § 1-6 applies only where "no specific penalty is provided"
  (`precious_metals_penalty_floor`). Both were enacted by Ord. No. 2013-111;
  the specific reference in §§ 7-88(d) and 7-90(e) would ordinarily control the
  general § 7-3, which leaves only the $100 floor in doubt; the highest fine is
  the same.
* **A variance renewal may be decided after the variance lapses.** § 7-75 lets
  a 20-year variance be renewed by an application "not more than 30 days prior
  to the expiration", with no latest day; § 7-72(c) gives the director ten
  business days to decide. An application made the day before expiry may be
  decided, on time, after the variance has lapsed (`variance_renewal_gap`).
  § 7-55(f), by contrast, requires license renewals "at least 30 ... but not
  more than 60" days ahead. A lapse the applicant can avoid by applying earlier,
  not a contradiction.
* **One year is both temporary and permanent.** § 7-81: a temporary dealer
  does business "for a period of time not to exceed one year"; a permanent
  registered location is one used "for one year or longer". Exactly one year is
  both (`one_year_is_both`).

Choices, each marked "**A choice:**" where made: time is whole hours, the week
starting Monday; "72 hours ..., excluding weekends and holidays" counts only
hours falling on business days, while the aluminum-can "24 hours" is clock
hours; "within N days" includes day N; "for 11 days after receipt" runs through
the eleventh day after the day of receipt. A year is a calendar year, as § 1-2
says, counted with Core's `plusYears`.

Not modelled: the contents of applications (§§ 7-18(a), 7-55(a), 7-83, 7-103,
7-123(a)) beyond what a denial turns on; what "reasonable diligence" or
"reasonable belief" requires (§§ 7-6, 7-63, 7-129), each a Bool input; the
administrative rules (§§ 7-53, 7-93); inspections (§ 7-69(a)–(b)); the § 28-34
open-storage rules and the Fire and Construction Codes adopted by § 7-70; the
conditions of each Occupations Code exception § 7-82(c) adopts, and the effect
of those exceptions beyond the § 7-90(a)–(b) holds (`pmHoldForbids`: the police
hold, report, record, minor and license definitions of Article IV take no
exception); the common-market revocation hearing (§§ 7-112 to 7-116); the fees,
which are in the city fee schedule. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch07SecondhandDealers

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- State sections the chapter cites: the metal recycling and precious metals
statute (Occ. Code ch. 1956), unsworn declarations, and tampering with
evidence or records (revocation grounds, § 7-25). -/
def cites : List (Code × String) :=
  [(.OC, "1956.001"), (.OC, "1956.037"), (.OC, "1956.038"), (.OC, "1956.051"),
   (.OC, "1956.055"), (.OC, "1956.056"), (.OC, "1956.057"), (.OC, "1956.058"),
   (.OC, "1956.059"), (.OC, "1956.060"), (.OC, "1956.063"), (.OC, "1956.123"), (.CP, "132.001"),
   (.PE, "37.09"), (.PE, "37.10"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out (full or partial). -/
def houstonCites : List String :=
  ["7-1", "7-2", "7-3", "7-4", "7-5", "7-6",
   "7-16", "7-17", "7-18", "7-19", "7-20", "7-21", "7-22", "7-23", "7-24", "7-25", "7-26",
   "7-51", "7-52", "7-54", "7-55", "7-56", "7-57", "7-58", "7-59", "7-60", "7-61", "7-62",
   "7-63", "7-63.1", "7-64", "7-65", "7-66", "7-67", "7-68", "7-69", "7-70", "7-71", "7-72",
   "7-73", "7-75", "7-76",
   "7-81", "7-82", "7-84", "7-85", "7-86", "7-87", "7-88", "7-89", "7-90", "7-91", "7-92",
   "7-101", "7-102", "7-104", "7-105", "7-106", "7-107", "7-108", "7-109", "7-110", "7-111",
   "7-117",
   "7-121", "7-122", "7-123", "7-124", "7-125", "7-126", "7-127", "7-128", "7-129", "7-130",
   "7-131"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Article I: general provisions -/

/-- § 7-1 "Minor means any person under 18 years of age." -/
def isMinor (age : Nat) : Bool := age < 18

/-- § 7-2 "This chapter shall not apply to pawnbrokers licensed by the State of
Texas." § 7-3: whoever "owns or operates any business governed by this chapter
but does not have a valid license therefor or any person who shall violate any
portion of this chapter shall be guilty of a misdemeanor". -/
def chapterOffense (statePawnbroker licensed violatesOther : Bool) : Bool :=
  !statePawnbroker && (!licensed || violatesOther)

/-- § 7-3: "a fine of not less than $100.00 nor more than $500.00. Each day ...
shall constitute a separate offense." (lowest, highest) for `days` days. -/
def chapterFine (days : Nat) : Cents × Cents := (perDay (dollars 100) days, perDay (dollars 500) days)

/-- § 1-6(a): "a fine of not exceeding $500.00", no floor; each day separate. -/
def generalPenalty (days : Nat) : Cents × Cents := (0, generalMaxFine days)

/- § 7-4: where the chapter's and state law's retention periods conflict, "the
longer retention requirements shall apply": `Common.controllingFloor`, in months. -/

/-- § 7-5: a business whose facilities need a certificate of occupancy "must
obtain said certificate of occupancy prior to a license being issued". -/
def coSatisfied (needsCO hasCO : Bool) : Bool := !needsCO || hasCO

/-- § 7-6(b): no licensee may buy property marked "Property of the City of
Houston" unless (1) the seller is a city employee with a director's written
authorization, or (2) presents a valid receipt from the city's sale. -/
def cityPropertyOffense (markedCity authorizedEmployee cityReceipt : Bool) : Bool :=
  markedCity && !(authorizedEmployee || cityReceipt)

/-- § 7-6(a), § 7-63(a), § 7-129(a): a duty "to immediately report" an
offer of property known, or that "by reasonable diligence should" be known, to be
stolen. The knowledge is a Bool input. -/
def reportOffense (offeredStolen knewOrShouldKnow reported : Bool) : Bool :=
  offeredStolen && knewOrShouldKnow && !reported

/-- § 7-6(a), § 7-63(a), § 7-129(b): the licensee "shall also report any property
acquired" that it "subsequently determine[s] or reasonably suspect[s] to be
stolen property", whatever it knew when the property was offered. -/
def acquiredReportOffense (acquired laterDeterminedOrSuspected reported : Bool) : Bool :=
  acquired && laterDeterminedOrSuspected && !reported

/-- Bought without suspicion, suspected a week later and not reported. -/
example : reportOffense true false false = false ∧
    acquiredReportOffense true true false = true := by decide

/-! ### The revocation process printed in § 7-6 as "Sec 7-7"

The parsed Code has no § 7-7: its text is printed at the end of § 7-6. §§ 7-25,
7-71, 7-85(e), 7-92 and 7-131 send revocations (and § 7-85(e) denials) to it.
Days here are business-day numbers. -/

/-- "Sec 7-7"(c): "the request must be made in writing and provided to the
director within ten business days of the date of the director's notice". A
request made on the date of the notice itself is within them. -/
def hearingRequestTimely (noticeBizDay requestBizDay : Nat) : Bool :=
  noticeBizDay ≤ requestBizDay && requestBizDay ≤ noticeBizDay + 10

#guard hearingRequestTimely 5 5 && hearingRequestTimely 5 15 && !hearingRequestTimely 5 16

/-- "Sec 7-7"(c): without a request, "the revocation is effective on the 11th
business day after the date of the director's revocation notice". -/
def revocationEffectiveDay (noticeBizDay : Nat) : Nat := noticeBizDay + 11

/-- "Sec 7-7"(c): "The hearing shall be conducted within 20 business days of
the director's receipt of the request"; (e) findings "in no event more than 30
days thereafter" (calendar days, as § 7-55(e)(3) says). -/
def hearingTimely (receiptBizDay hearingBizDay : Nat) : Bool := hearingBizDay ≤ receiptBizDay + 20
def findingsTimely (hearingDay findingsDay : Nat) : Bool := findingsDay ≤ hearingDay + 30

/-! ## 2. Who is what: definitions across the articles -/

/-- The facts about a business that decide which article governs it. -/
structure Business where
  /-- § 7-1: deals in used items whose value is enhanced by age, design, rarity... -/
  antiqueDealer : Bool
  /-- § 7-16: deals exclusively in used books, sound recordings or non-fur clothing -/
  resaleMediaClothing : Bool
  /-- § 7-17: is "in the business of buying, trading, or otherwise receiving"
  used books, magazines and other printed documents, or used clothing not made
  from fur, whether or not it deals in other things too -/
  receivesBooksOrClothing : Bool := false
  /-- § 7-51(1)–(3): buys or processes scrap or keeps used metal for shipment -/
  metalBase : Bool
  /-- § 7-121: offers for sale or otherwise disposes commercially of a previously used item -/
  sellsUsedItems : Bool
  /-- § 7-52: a chapter 8 automotive dealer or a pawnshop -/
  autoDealerOrPawnshop : Bool
  deriving DecidableEq, Repr

/-- § 7-51 "Metal recycler ... The term does not include secondhand reseller as
defined in chapter 7, article VI"; § 7-121 "Secondhand reseller ... The term does
not include metal recycler as defined in chapter 7, article III". A pair
(isMR, isSR) satisfies both definitions when each holds exactly when its base
holds and the other does not. -/
def classificationConsistent (b : Business) (isMR isSR : Bool) : Bool :=
  isMR == (b.metalBase && !isSR) && isSR == (b.sellsUsedItems && !isMR)

/-- § 7-52: "This article shall not apply to businesses licensed as automotive
dealers under chapter 8, article II of this Code, pawnshops as defined by state
law, or secondhand resellers as defined in chapter 7, article VI". Article III
reaches a business only if it is a metal recycler and none of these. -/
def articleIIIApplies (b : Business) (isMR isSR : Bool) : Bool :=
  isMR && !isSR && !b.autoDealerOrPawnshop

/-- An antique dealer deals in "used items" (§ 7-1); one that sells, or holds
for sale, is within § 7-121's "offers or exposes for sale". -/
def Business.sanity (b : Business) : Bool := !b.antiqueDealer || b.sellsUsedItems

/-- Licenses held. -/
structure Licenses where
  articleII : Bool
  secondhandReseller : Bool
  metalRecycler : Bool
  statePawnbroker : Bool
  deriving DecidableEq, Repr

/-- § 7-17: an antique or resale media and clothing dealer, and anyone in the
business of receiving used books, printed documents or non-fur clothing, needs a
license "pursuant to this article", or "as a secondhand reseller pursuant to
article III", or "as a pawnbroker pursuant to state law", or must be "acting in
the employment of one licensed under one of the above-listed laws". -/
def articleIIOk (b : Business) (l : Licenses) (employedByLicensee : Bool := false) : Bool :=
  !(b.antiqueDealer || b.resaleMediaClothing || b.receivesBooksOrClothing) || l.articleII ||
  l.secondhandReseller || l.statePawnbroker || employedByLicensee

/-- A store that takes in used clothing and used furniture, neither an antique
dealer nor dealing exclusively, needs a license; a clerk of a licensee does not. -/
example :
    let store : Business :=
      { antiqueDealer := false, resaleMediaClothing := false,
        receivesBooksOrClothing := true, metalBase := false, sellsUsedItems := true,
        autoDealerOrPawnshop := false }
    let unlicensed : Licenses := ⟨false, false, false, false⟩
    articleIIOk store unlicensed = false ∧ articleIIOk store unlicensed true = true := by decide

/-- § 7-122(b): "No person shall operate as a secondhand reseller ... without a
valid secondhand reseller's license" (§ 7-2 excludes state pawnbrokers). -/
def articleVIOk (isSR : Bool) (l : Licenses) : Bool :=
  !isSR || l.secondhandReseller || l.statePawnbroker

/-! ## 3. Article II: antique, resale media and clothing dealers -/

/-- § 7-17: "A separate license shall be required for each permanent location";
§ 7-19(a) the license "shall be valid for one year from the date of issuance";
(b) a dealer without a permanent place of business in the city needs a license
"for each location" of a show. -/
def articleIILicensesNeeded (permanentLocations showsWithoutPermanentPlace : Nat) : Nat :=
  permanentLocations + showsWithoutPermanentPlace

/-- § 7-18(b): the director "shall issue a license" if no listed person "had a
license revoked" under this chapter or a preceding ordinance – at any time. -/
def articleIIMustIssue (anyRevocationEver feePaid : Bool) : Bool := !anyRevocationEver && feePaid

/-- § 7-20(c): receipts "retained for a period of not less than two years". -/
def antiqueReceiptMonths : Nat := 24

/-- § 7-22: "No antique dealer or resale media and clothing dealer shall sell,
dismantle, deface or in any manner alter or dispose of any item ... for 72 hours
after receipt." Hours, counted on the clock. -/
def antiqueHoldOver (receiptHour t : Nat) : Bool := receiptHour + 72 ≤ t

/-- § 7-23: "No antique dealer shall purchase or otherwise receive" an item from
a minor "unless the minor's parent or guardian shall state in writing" consent;
§ 7-26 (second of that number): § 7-23 does not apply to used books and printed
documents, sound recordings, or non-fur clothing. -/
def antiqueMinorOffense (sellerAge : Nat) (writtenConsent mediaOrClothing : Bool) : Bool :=
  isMinor sellerAge && !writtenConsent && !mediaOrClothing

/-- §§ 7-24, 7-86(a): on moving, the licensee "shall immediately give written
notice to the director and have the change noted on his license". -/
def moveOffense (moved noticeGiven : Bool) : Bool := moved && !noticeGiven

/-- § 7-25: grounds "(1) ... materially false or incorrect; (2) ... issued as a
result of error; or (3) ... violated the provisions of this chapter or any ...
statute involving the criminal offense of theft, or Texas Penal Code section
37.09 or 37.10". -/
def articleIIRevocable (falseInfo error violation : Bool) : Bool := falseInfo || error || violation

/-- §§ 7-59, 7-126 (metal recyclers, secondhand resellers): "The stock or
inventory" (§ 7-126: "and all records") "shall be accessible for examination"
during ordinary business hours; refusing violates the chapter (§ 7-3). -/
def examinationOffense (requestedDuringHours refused : Bool) : Bool :=
  requestedDuringHours && refused

/-- §§ 7-21, 7-89 (Article II and precious metals dealers): only the stock "that
is openly displayed and available to the public" must be accessible; "Failure to
permit an examination when requested shall be a misdemeanor". -/
def displayedStockExaminationOffense
    (openlyDisplayed availableToPublic requestedDuringHours refused : Bool) : Bool :=
  openlyDisplayed && availableToPublic && examinationOffense requestedDuringHours refused

/-- Refusing a look at stock in a closed back room is no offense under § 7-21 or
§ 7-89. -/
example : displayedStockExaminationOffense false false true true = false ∧
    displayedStockExaminationOffense true true true true = true := by decide

/-! ## 4. Article III: metal recyclers -/

/-- § 7-54(a)–(b): a metal recycler must operate "from a fixed location" (one
with a certificate of occupancy) and hold "a valid metal recycler's license";
(c) a separate license per business type and per fixed location; (d) a separate
storage lot needs none. -/
def mrLicensesNeeded (fixedLocations storageOnlyLots : Nat) : Nat :=
  fixedLocations + 0 * storageOnlyLots

/-- § 7-55(f): "Each license ... shall expire two years from the date of
issuance"; a renewal "at least 30 calendar days, but not more than 60 calendar
days, prior to the expiration". Two calendar years (§ 1-2 "Year, month"). -/
def mrExpiry (issued : Day) : Day := plusYears issued 2

#guard mrExpiry (date 2027 3 1) = date 2029 3 1

def mrRenewalTimely (expiryDay applicationDay : Nat) : Bool :=
  applicationDay + 30 ≤ expiryDay && expiryDay ≤ applicationDay + 60

/-- § 7-55(a)(8): the applicant and each on-site representative "at least 18
years of age"; (d)(2) denial if "The requirements of this article and any
applicable rules and regulations have not been met"; (d)(3)b. if a listed person
"Is not in compliance with the applicable criminal history provisions of
subsections (b) and (c) of section 1-10"; (d)(3)a. denial if any listed person
"has been denied a license ... or has had such license revoked within the
preceding 24 months"; (d)(4) the state registration number "within three
business days" unless business to business only. Months since the denial or
revocation, if any. -/
def mrMustDeny (ages : List Nat) (monthsSinceDenialOrRevocation : Option Nat)
    (incompleteOrFalse b2bOnly : Bool) (bizDaysToRegistration : Option Nat)
    (unmet : Bool := false) (criminalHistory : Bool := false) : Bool :=
  incompleteOrFalse || unmet || criminalHistory || ages.any (fun a => a < 18) ||
  (match monthsSinceDenialOrRevocation with | some m => m < 24 | none => false) ||
  (!b2bOnly && match bizDaysToRegistration with | some d => 3 < d | none => true)

/-- A disqualifying conviction, or an unmet requirement, is enough by itself. -/
example : mrMustDeny [30] none false false (some 1) = false ∧
    mrMustDeny [30] none false false (some 1) (criminalHistory := true) = true ∧
    mrMustDeny [30] none false false (some 1) (unmet := true) = true := by decide

/-- § 7-55(a)(7)a.–b.: residences in the preceding five years and convictions
"within ten years immediately preceding the filing of the application" are
listed; traffic offenses "punishable by fine only" are not. § 1-2: calendar
years. `applied` is the day of the application. **A choice:** a conviction is
listed through its tenth anniversary (28 February for one of 29 February, as
`plusYears` counts). `Ch01GeneralProvisions.within` reads the like words of
§ 1-10 the other way, with the anniversary outside
(`CaseLaw.tenthAnniversary`). -/
def convictionListed (convicted applied : Day) (fineOnlyTraffic : Bool) : Bool :=
  decide (applied ≤ plusYears convicted 10) && !fineOnlyTraffic

/- The ten years from 1 March 2027 take in three leap days. -/
example : convictionListed (date 2027 3 1) (date 2037 3 1) false = true ∧
    convictionListed (date 2027 3 1) (date 2037 3 2) false = false ∧
    convictionListed (date 2028 2 29) (date 2038 3 1) false = false := by decide

/-- § 7-56(a): how a metal recycler may pay for regulated material. -/
inductive Payment where
  | cash | debit | check | moneyOrder | eft
  deriving DecidableEq, Repr

/-- § 7-56(a)(1)–(5), § 7-57(a): cash or debit only with a cash transaction card
(or for a business to business transaction); cash also not where Occ. Code
§ 1956.038(b) forbids it. -/
def paymentAllowed (p : Payment) (hasCard b2b stateBarsCash : Bool) : Bool :=
  match p with
  | .cash => (hasCard && !stateBarsCash) || b2b
  | .debit => hasCard || b2b
  | _ => true

/-- § 7-57(d)(5): the card's "expiration date ..., which may not be later than
two years from the date the card was issued or renewed"; (h) applications and
copies kept "until the second anniversary". Two calendar years (§ 1-2). -/
def cardExpiryValid (issued expiry : Day) : Bool := expiry ≤ plusYears issued 2

/-- Exactly two years, across 29 February 2028. -/
example : cardExpiryValid (date 2027 3 1) (date 2029 3 1) = true ∧
    cardExpiryValid (date 2027 3 1) (date 2029 3 2) = false := by decide

/-- § 7-58(f): a written designation of authorized personnel "is valid for a
12-month period after the date provided on the designation unless, prior to the
expiration of the 12-month period, the company designates new authorized
personnel and submits that change in writing to the metal recycler"; (g) a
transaction not under a valid designation is a public transaction. Calendar
months (§ 1-2): `designated` is "the date provided on the designation", and the
period runs through the same date twelve months on. `replaced`: such a change
was submitted before this transaction. -/
def designationValid (designated txn : Day) (replaced : Bool := false) : Bool :=
  decide (designated ≤ txn) && decide (txn ≤ plusMonths designated 12) && !replaced

/-- A designation replaced before a sale no longer covers it. -/
example : designationValid (date 2027 1 1) (date 2027 7 1) = true ∧
    designationValid (date 2027 1 1) (date 2027 7 1) true = false := by decide

/-- § 7-58(e): receipts "not less than three years"; (a)(3) thumbprints "not
less than two years"; (f)(4) designations three years. Months. -/
def mrReceiptMonths : Nat := 36
def mrThumbprintMonths : Nat := 24

/-- § 7-60(a) runs in hours, so it is counted in hours since the midnight that
begins Core's day 0: `hourOf d h` is hour `h` of day `d`. -/
def hourOf (d : Day) (h : Nat) : Nat := d.n * 24 + h

/-- The day hour `h` falls on. -/
def dayOfHour (h : Nat) : Day := ⟨h / 24⟩

/-- Hours from `start` to `stop` that fall on business days (Core's `isBusinessDay`). -/
-- counts hours, not days, so not Core's businessDaysBetween
def bizHours (holiday : Holidays) (start stop : Nat) : Nat :=
  ((List.range (stop - start)).filter fun i => isBusinessDay holiday (dayOfHour (start + i))).length

/-- § 7-60(a): no disposal "for 72 hours after receipt, excluding weekends and
holidays, provided that the metal recycler shall not be required to keep
aluminum cans for more than 24 hours" (**A choice:** clock hours, the proviso
being a cap); (b) no hold for a recorded business to
business transaction, a seller with a metal recycler or construction-trade
license or permit, or "tin or household appliances". -/
def mrHoldOver (holiday : Holidays) (receipt t : Nat) (cans exempt : Bool) : Bool :=
  exempt || (if cans then receipt + 24 ≤ t else 72 ≤ bizHours holiday receipt t)

/-- A public transaction, for §§ 7-58(a)(4) and 7-61. -/
structure Sale where
  sellerAge : Nat
  onlyAluminumCans : Bool
  parentAccompaniesAndConsentsInWriting : Bool
  deriving DecidableEq, Repr

/-- § 7-61(a): no purchase from a minor unless "(1) The minor is accompanied by his
parent or guardian, who shall state in writing" consent, "or (2) The only items
offered for sale by the minor are aluminum cans". -/
def sec761Permits (s : Sale) : Bool :=
  !isMinor s.sellerAge || s.parentAccompaniesAndConsentsInWriting || s.onlyAluminumCans

/-- § 7-58(a): "With the exception of the sale or transfer of aluminum cans", the
record must hold "(4) Evidence that the person transferring, selling or otherwise
giving the items is at least 18 years of age". The record can be made only if the
seller is 18. -/
def recordCanBeMade (s : Sale) : Bool := s.onlyAluminumCans || 18 ≤ s.sellerAge

/-- A public transaction is lawful when § 7-61 permits it and the § 7-58 record
can be made. -/
def publicSaleLawful (s : Sale) : Bool := sec761Permits s && recordCanBeMade s

/-- § 7-62(a), (b), (d): notice of a change of name or of business-to-business
status "within ten calendar days", and on a change of structure or of 50 percent
ownership a new application and fee "within ten calendar days" or the license is
"null and void". -/
def changeTimely (changeDay actDay : Nat) : Bool := actDay ≤ changeDay + 10

/-- § 7-62(b): the ownership share that counts: "holders of 50 percent or more". -/
def controllingShare (percent : Nat) : Bool := 50 ≤ percent

/-- §§ 7-63(b)–(c), 7-129(c)–(d): suspected stolen property held "for 60 days upon
request by a peace officer", not removed "before the 60th day" unless released
to an officer, the hold is released, or a court orders it; a written request may
extend the hold "up to 24 months". Days since the request; months of extension.
`extended`: a written extension still runs (`extensionRuns`), "During this
extended holding period" the property may not be processed or removed. -/
def stolenHoldBinding (daysSinceRequest : Nat) (released : Bool)
    (extended : Bool := false) : Bool :=
  (daysSinceRequest < 60 || extended) && !released

def extensionAllowed (months : Nat) : Bool := months ≤ 24

/-- §§ 7-63(c), 7-129(d): an allowed extension "for up to 24 months from the date
the request is received" still runs. Whole months since that receipt. -/
def extensionRuns (months monthsSinceReceipt : Nat) : Bool :=
  extensionAllowed months && monthsSinceReceipt < months

/-- Extended in writing to 12 months: still held on day 90 unless released. -/
example : stolenHoldBinding 90 false (extensionRuns 12 2) = true ∧
    stolenHoldBinding 90 true (extensionRuns 12 2) = false ∧
    stolenHoldBinding 400 false (extensionRuns 12 13) = false := by decide

/-- § 7-63.1(a): unlawful for anyone other than a metal recycler or a person
described by Occ. Code § 1956.123 "to possess a used catalytic converter that
was cut from its original vehicle, rather than unbolted", without the (b) papers;
"Each catalytic converter ... shall constitute a separate offense". -/
def converterOffenses (exemptPerson : Bool) (cutConvertersWithoutPapers : Nat) : Nat :=
  if exemptPerson then 0 else cutConvertersWithoutPapers

/-- §§ 7-64 to 7-68: property a metal recycler may not take without papers.
Each case pairs what triggers the rule with the papers that cure it. -/
inductive Marked where
  /-- § 7-64(a): marked "City of Houston" -/
  | city (authorizedEmployee cityPurchaseDocs : Bool)
  /-- § 7-64(b): marked with a governmental agency's name -/
  | government (authorizedEmployee agencyPurchaseDocs : Bool)
  /-- § 7-64(c): a public utility's -/
  | utility (utilityAuthorization : Bool)
  /-- § 7-65: in original packaging -/
  | packaged (receipt : Bool)
  /-- § 7-66: a private company's name or initials -/
  | company (ownershipStatement : Bool)
  /-- § 7-67: delivered in a marked shopping cart -/
  | shoppingCart (cartDocs : Bool)
  /-- § 7-68(a): central air-conditioning parts -/
  | centralAC (hvacPermit purchaseReceipt replacementReceipt : Bool)
  /-- § 7-68(b): insulated wire burned to strip it -/
  | burnedWire (fireSalvageDocs : Bool)
  /-- § 7-68(c): window units are outside the section -/
  | windowAC
  deriving DecidableEq, Repr

def markedOffense : Marked → Bool
  | .city e d | .government e d => !(e || d)
  | .utility a => !a
  | .packaged r => !r
  | .company s => !s
  | .shoppingCart c => !c
  | .centralAC p r q => !(p || r || q)
  | .burnedWire f => !f
  | .windowAC => false

/-- § 7-69(c): the fee buys "an initial inspection ... and, if necessary, one
reinspection"; a second reinspection costs more, and "Failure to pass the second
reinspection is grounds for the denial". Inspections failed so far. -/
def inspectionsIncluded : Nat := 2

def denialGroundFromInspections (failed : Nat) : Bool := 3 ≤ failed

/-- § 7-70: a yard lot. Feet and inches. -/
structure Yard where
  fenceHeightIn : Nat
  fenceGapToGroundIn : Nat
  /-- tallest stack within ten feet of the fence -/
  stackNearFenceIn : Nat
  vegetationIn : Nat
  /-- days since the last vector and rodent control -/
  daysSinceVectorControl : Nat
  deriving DecidableEq, Repr

/-- § 7-70(c)(1) fence "at least six feet in height"; (d)(3) "within three inches
of the ground"; (h) "No materials shall be stored at a height greater than six
feet within ten feet of the fence"; (i) vegetation not "more than nine inches";
(k) vector control "at least once within a 90-day period". -/
def Yard.compliant (y : Yard) : Bool :=
  72 ≤ y.fenceHeightIn && y.fenceGapToGroundIn ≤ 3 && y.stackNearFenceIn ≤ 72 &&
  y.vegetationIn ≤ 9 && y.daysSinceVectorControl ≤ 90

/-- § 7-70(l): purchases from the general public "on Monday through Saturday
between the hours of 6:00 a.m. and 7:00 p.m." Minutes of the day. **A choice:**
"between" includes both ends. -/
def publicPurchaseHours (d : Day) (minute : Nat) : Bool :=
  !isSunday d && inWindow (hm 6 0) (hm 19 0) minute

/-- § 7-71(a): grounds for revoking a metal recycler license; (b) on suspension
of the state registration, public purchases of regulated material stop and the
director is told "within three days". -/
def mrRevocable (noncompliance fraud denialGround newConviction : Bool)
    (error : Bool := false) : Bool :=
  noncompliance || fraud || denialGround || newConviction || error

/-- (a)(3): "or the license was otherwise obtained or issued in error". -/
example : mrRevocable false false false false = false ∧
    mrRevocable false false false false (error := true) = true := by decide

def stateSuspensionNoticeTimely (suspensionDay noticeDay : Nat) : Bool :=
  noticeDay ≤ suspensionDay + 3

/-- § 7-72(c): a variance decision "within ten business days of receipt". -/
def varianceDecisionTimely (receiptBizDay decisionBizDay : Nat) : Bool :=
  decisionBizDay ≤ receiptBizDay + 10

/-- § 7-73: the variance standards; (3) "At least 75% of the surrounding
properties in a 1500 foot radius ... are used for commercial or industrial
purposes"; (4) "No more than 25% ... are designated ... as residential". Counts of
properties within 1,500 feet. -/
def varianceStandards (notSelfCreated intentAndSafety : Bool)
    (total commercial residential : Nat) : Bool :=
  notSelfCreated && intentAndSafety && 3 * total ≤ 4 * commercial && 4 * residential ≤ total

/-- § 7-75: "valid for 20 years from the date of issuance"; renewal "not more
than 30 days prior to the expiration". Calendar years (§ 1-2). -/
def varianceExpiry (issued : Day) : Day := plusYears issued 20

#guard varianceExpiry (date 2027 3 1) = date 2047 3 1

def varianceRenewalWindow (expiryDay applicationDay : Nat) : Bool :=
  applicationDay < expiryDay && expiryDay ≤ applicationDay + 30

/-- § 7-76(a)–(c): the same ten business days to ask for a hearing, effect on
the 11th business day, hearing in 20 business days, findings in 30 days. -/
def varianceHearingRequestTimely := hearingRequestTimely

/-! ## 5. Article IV: crafted precious metals dealers -/

/-- § 7-81: "Crafted precious metal" is jewelry and the like "other than a coin, a
bar, a commemorative medallion, or scrap or a broken item selling at five percent
or more than the scrap value of the item": whether the price takes an item out.
**A choice:** the price words take out only scrap or a broken item (qualifying
"scrap" as well as "a broken item"), never an intact one. The "Dealer" definition
words the exception without that limit ("items that the dealer purchases for five
percent or more"), and Occ. Code § 1956.051(3)(D) excludes any "item selling at
105 percent or more"; this follows the city's definition of the metal itself.
Reading A: 105 percent or more of scrap value (the state's figure). Reading B:
five percent or more of scrap value. Prices in cents. -/
def excludedReadingA (scrapOrBroken : Bool) (price scrap : Nat) : Bool :=
  scrapOrBroken && 105 * scrap ≤ 100 * price
def excludedReadingB (scrapOrBroken : Bool) (price scrap : Nat) : Bool :=
  scrapOrBroken && 5 * scrap ≤ 100 * price

/-- § 7-81: "Temporary dealer ... for a period of time not to exceed one year";
"Permanent registered location means a location where a crafted precious metals
dealer engages in the business of buying crafted precious metal for one year or
longer". Months. -/
def temporaryPeriod (months : Nat) : Bool := months ≤ 12
def permanentPeriod (months : Nat) : Bool := 12 ≤ months

/-- § 7-82(a): licensed under this article or as a state pawnbroker, or employed
by one; a separate license for each permanent location; (b) city and state
license numbers on "all forms of advertisement". -/
def pmLicenseOffense (licensedHere pawnbrokerOrEmployee numbersOnAds : Bool) : Bool :=
  !(licensedHere || pawnbrokerOrEmployee) || (licensedHere && !numbersOnAds)

/-- § 7-82(c): "Exceptions to the applicability of this article are as provided in
the Texas Occupations Code, Chapter 1956, Subchapter B": the exceptions there, by
how the metal was acquired. Whether an exception's own conditions (notices,
statements, records) are met is a finding. -/
inductive StateException where
  /-- § 1956.055: another dealer's stock-in-trade, already reported -/
  | reportedStock
  /-- § 1956.056: a dissolution, liquidation, bulk or household sale -/
  | liquidationSale
  /-- § 1956.057: a judicial sale, or one on process issued by a court -/
  | judicialSale
  /-- § 1956.058: payment for other crafted precious metal, to a seller of new metal -/
  | tradeIn
  /-- § 1956.059: government surplus, or metal reported to an agency under a law
  other than this article -/
  | government
  /-- § 1956.060: acquired by a Finance Code ch. 371 pawnshop licensee or affiliate -/
  | pawnshopAct
  deriving DecidableEq, Repr

/-- The article reaches an acquisition only outside every exception. **A choice:**
§ 1956.059(2) excepts metal "reported by a dealer as an acquisition or a
purchase" to an agency "under another law of this state or a municipal
ordinance". The report § 7-88 requires is not such a report here: if it were,
every reported item would leave the article, and § 7-90(b), which runs from "the
required report", would bind nothing. So `.government` is not the case of an item
reported only under this article. -/
def pmArticleApplies (exc : Option StateException) : Bool := exc.isNone

/-- § 7-84: a temporary license application "not later than 30 business days
prior to the desired effective date". Business-day numbers. -/
def tempApplicationTimely (applicationBizDay effectiveBizDay : Nat) : Bool :=
  applicationBizDay + 30 ≤ effectiveBizDay

/-- § 7-85(b)–(c): notice of an incomplete application within 30 days (ten
business days for temporary licenses), and the application is "considered
withdrawn" if the applicant does not respond within the same period. -/
def incompleteWindow (temporary : Bool) : Nat := if temporary then 10 else 30

def withdrawn (temporary : Bool) (noticeDay : Nat) (responseDay : Option Nat) : Bool :=
  match responseDay with
  | some r => noticeDay + incompleteWindow temporary < r
  | none => true

/-- § 7-85(d): a license "shall" issue unless (1) false information, (2) a
violation of the chapter, (3) the § 1-10 criminal history provisions, or (4) a
revocation "within the last five years"; § 7-92(b) no reapplication "for five
years from the date of revocation". Years since revocation, if any. -/
def pmMustIssue (falseInfo violation criminalHistory : Bool) (yearsSinceRevocation : Option Nat) :
    Bool :=
  !falseInfo && !violation && !criminalHistory &&
  (match yearsSinceRevocation with | some y => 5 ≤ y | none => true)

/-- § 7-85(f): the license is "valid for one year from the date of issuance";
§ 7-87 a permanent licensee may use it at shows and other locations in the city. -/
def pmLicenseMonths : Nat := 12

/-- § 7-88(c), (e): the scrap value estimate and receipts kept "not less than
three years"; § 7-91 consent statements "for a period of three years". Months. -/
def pmRecordMonths : Nat := 36

/-- § 7-88(d): records submitted "by the close of business on each day on which
the dealer is open". -/
def pmReportTimely (purchaseDay reportDay : Nat) : Bool := reportDay == purchaseDay

/-- § 7-90(a): "No dealer shall sell, dismantle, deface, melt, or in any manner
alter or dispose of any item ... for 11 days after receipt." **A choice:** the
eleven days after the day of receipt; disposal is lawful from the twelfth. -/
def holdA (receiptDay day : Nat) : Bool := day ≤ receiptDay + 11

/-- § 7-90(b): no disposal "before the 11th day after the required report is
filed unless" (1) an officer authorizes it, (2) the dealer records the buyer, or
(3) a pawnbroker's pledge is redeemed. -/
def holdB (reportDay day : Nat) (excepted : Bool) : Bool := day < reportDay + 11 && !excepted

/-- Disposal on `day` is forbidden by § 7-90(a) or (b). -/
def pmDisposalForbidden (receiptDay reportDay day : Nat) (excepted : Bool) : Bool :=
  holdA receiptDay day || holdB reportDay day excepted

/-- §§ 7-82(c), 7-90: the holds bind only metal the article applies to;
`pmDisposalForbidden` is the § 7-90 rule for such metal. -/
def pmHoldForbids (exc : Option StateException) (receiptDay reportDay day : Nat)
    (excepted : Bool) : Bool :=
  pmArticleApplies exc && pmDisposalForbidden receiptDay reportDay day excepted

/-- Silverware bought at a sale on execution of court process, sold 3 days later. -/
example : pmHoldForbids none 0 0 3 false = true ∧
    pmHoldForbids (some .judicialSale) 0 0 3 false = false := by decide

/-- § 7-90(c): a police hold "for a period not to exceed 60 days"; (d) no disposal
"until the hold is released in writing ... or by court order". Days since the
hold notice. -/
def policeHoldC (daysSinceNotice : Nat) : Bool := daysSinceNotice ≤ 60
def policeHoldD (releasedInWritingOrByCourt : Bool) : Bool := !releasedInWritingOrByCourt

/-- § 7-91: no purchase from a minor without a parent's or guardian's written
consent (no accompaniment needed); § 7-127 for secondhand resellers: the minor
"accompanied by his parent or guardian" and consenting (no writing needed). -/
def pmMinorOffense (sellerAge : Nat) (writtenConsent : Bool) : Bool :=
  isMinor sellerAge && !writtenConsent

def srMinorOffense (sellerAge : Nat) (accompaniedWithConsent : Bool) : Bool :=
  isMinor sellerAge && !accompaniedWithConsent

/-- § 7-92(a): grounds to revoke a precious metals dealer license. -/
def pmRevocable (falseInfo error noncompliance violation : Bool)
    (criminalHistory : Bool := false) : Bool :=
  falseInfo || error || noncompliance || violation || criminalHistory

/-- (a)(4): "or is not in compliance with the criminal history provisions of
section 1-10". -/
example : pmRevocable false false false false = false ∧
    pmRevocable false false false false (criminalHistory := true) = true := by decide

/-- §§ 7-88(d), 7-90(e): violations "punished as provided by section 1-6". -/
def pmPenaltyBy16 (days : Nat) : Cents × Cents := generalPenalty days

/-! ## 6. Article V: common markets -/

/-- § 7-101: what a space is let to sell, "used goods or handicrafts, artisan
products and original works of art, including the activities conducted at
'certified farmer's markets,'"; `other` is anything else. -/
inductive SpaceUse where
  | usedGoods | handicrafts | artisanProducts | originalArt | certifiedFarmersMarket | other
  deriving DecidableEq, Repr

/-- § 7-101: "any tract of land ... on which three or more spaces, booths and/or
rooms are rented or let for a period not to exceed eight consecutive days, for
the purpose of selling" one of those. Each space: days let, and what is sold from
it. -/
def commonMarket (spaces : List (Nat × SpaceUse)) : Bool :=
  3 ≤ (spaces.filter fun s => s.1 ≤ 8 && s.2 != .other).length

/-- Three one-day stalls of a certified farmer's market are a common market. -/
example : commonMarket [(1, .certifiedFarmersMarket), (1, .certifiedFarmersMarket),
    (1, .certifiedFarmersMarket)] = true := by decide

/-- § 7-102: a license for each location; owner and operator "co-licensees". -/
def cmLicenseesNeeded (ownerIsOperator : Bool) : Nat := if ownerIsOperator then 1 else 2

/-- § 7-105: no license if "(1) Any statement made in the application was
incomplete or false" or "(2) Any person required to be listed ... has had a license
revoked under this article" (at any time); § 7-104 otherwise it issues on payment,
and no part of the fee is refunded on a § 7-105 rejection. -/
def cmMustIssue (incompleteOrFalse anyRevocation feePaid : Bool) : Bool :=
  !incompleteOrFalse && !anyRevocation && feePaid

/-- § 7-107: "shall expire one year from the date of issuance". One calendar year
(§ 1-2). -/
def cmExpiry (issued : Day) : Day := plusYears issued 1

#guard cmExpiry (date 2027 6 1) = date 2028 6 1

/-- § 7-106: "personal to the applicant and is neither transferable, nor
alienable". -/
def cmLicenseCovers (licensee actor : Nat) : Bool := licensee == actor

/-- § 7-108(a): one fee for "0 to ten vendors or booths", another for "11 to
20", another for "more than 20". -/
inductive FeeTier where
  | upTo10 | from11to20 | over20
  deriving DecidableEq, Repr

def feeTier (booths : Nat) : FeeTier :=
  if booths ≤ 10 then .upTo10 else if booths ≤ 20 then .from11to20 else .over20

/-- § 7-108(b): "The operator of the common market must obtain the common market
license; said license will cover all vendors within that market and said vendors
are exempt from obtaining separate permits for that common market": one license,
however many vendors. **A choice:** the "separate permits" are permits to sell at
that market, not dealer licenses: § 7-117 still holds a five-day seller to "all
applicable requirements" of "articles II or III". So `articleVIOk` still asks a
secondhand reseller there for its own license. The other reading has most force
for a seller under five days, whom § 7-117 excuses from those two articles but,
as now numbered, not from Article VI (`vendorPermits`). -/
def cmPermitsNeeded (vendors : Nat) : Nat := 1 + 0 * vendors

#guard cmPermitsNeeded 25 = 1

/-- § 7-109(a): a record of each letting "unless such space ... is rented or let
for 30 consecutive days or more and ... will be open for business not less than
five days per week"; (b) kept "for six months"; (a)(5) ID for persons "16 years
of age or older". -/
def cmRecordRequired (daysLet openDaysPerWeek : Nat) : Bool :=
  !(30 ≤ daysLet && 5 ≤ openDaysPerWeek)

def cmRecordMonths : Nat := 6

/-- § 7-109(c): no one may sell from a recorded space "unless such person is
listed"; § 7-110(b) written notice of police examination before letting. -/
def cmSellerOffense (recordRequired listed : Bool) : Bool := recordRequired && !listed

/-- § 7-110(b): "Prior to renting or letting any space ... for which a record must
be kept under section 7-109", the licensee "shall give written notice" that the
goods are open to police examination (§ 7-110(a)). -/
def cmNoticeOffense (recordRequired lets writtenNoticeGiven : Bool) : Bool :=
  recordRequired && lets && !writtenNoticeGiven

/-- § 7-111: grounds to revoke a common market license. -/
def cmRevocable (violation theftOrFraudSince knownFalse : Bool) : Bool :=
  violation || theftOrFraudSince || knownFalse

/-- § 7-117: a common-market seller must comply with Articles II or III if he
sells used goods "on five or more days, whether such days are consecutive or not,
in any two consecutive month period". Days sold, month by month. -/
def mustComply (daysByMonth : List Nat) : Bool :=
  match daysByMonth with
  | [] => false
  | [m] => 5 ≤ m
  | _ => (daysByMonth.zip daysByMonth.tail).any fun (a, b) => 5 ≤ a + b

/-- Which article § 7-117 names, by its number, and which article governs the
businesses it meant when written (Ord. No. 78-1884): secondhand dealers, now
Article VI. -/
def articleNamedIn7_117 : List Nat := [2, 3]
def articleNowGoverningSecondhand : Nat := 6
def articleNowNumberedThree : String := "METAL RECYCLERS"

/-! ## 7. Article VI: secondhand resellers -/

/-- § 7-122: a fixed location, a license, and the license displayed. -/
def srOffense (fixedLocation licensed displayed : Bool) : Bool :=
  !fixedLocation || !licensed || !displayed

/-- § 7-123(c)(3): denial if a listed person was denied or revoked "within the
preceding 12 months". Months since. -/
def srMustDeny (incompleteOrFalse unmet : Bool) (monthsSince : Option Nat) : Bool :=
  incompleteOrFalse || unmet || (match monthsSince with | some m => m < 12 | none => false)

/-- § 7-123(e): "shall expire one year from the date of issuance"; renewal "not
more than 30 days prior to the expiration". One calendar year (§ 1-2). -/
def srExpiry (issued : Day) : Day := plusYears issued 1

#guard srExpiry (date 2027 6 1) = date 2028 6 1

/-- § 7-123(e): the application is "prior to the expiration", and "not more than
30 days prior". Day numbers; the window of `varianceRenewalWindow`. -/
def srRenewalTimely (expiryDay applicationDay : Nat) : Bool :=
  applicationDay < expiryDay && expiryDay ≤ applicationDay + 30

#guard srRenewalTimely 100 70 && !srRenewalTimely 100 69 && !srRenewalTimely 100 200

/-- § 7-124(c): a reseller without a permanent place of business in the city
needs a license "for each location at a show"; (b) one with a permanent place
uses that license at shows. -/
def srShowLicensesNeeded (permanentPlace : Bool) (shows : Nat) : Nat :=
  if permanentPlace then 0 else shows

/-- § 7-125(a)–(b): record the date of receipt and a transaction number, and
give a consecutively numbered, dated receipt; (c) catalytic converters only if
Occ. Code § 1956.123 allows. -/
def srRecordOk (dateRecorded numberRecorded receiptGiven : Bool) : Bool :=
  dateRecorded && numberRecorded && receiptGiven

/-- § 7-128: a change of name or location makes the license "null and void". -/
def srLicenseSurvives (nameChanged moved : Bool) : Bool := !nameChanged && !moved

/-- § 7-130: no purchase of property "in its original packaging or with the
original retail tag still attached" without a receipt, except samples and floor
models; § 7-65 for metal recyclers has no tag clause. -/
def srPackagedOffense (packagedOrTagged sampleOrFloorModel receipt : Bool) : Bool :=
  packagedOrTagged && !sampleOrFloorModel && !receipt

/-- § 7-131(a): grounds to revoke a secondhand reseller license. -/
def srRevocable (noncompliance fraud : Bool) : Bool := noncompliance || fraud

/-! ## 8. Statements and proofs -/

/-- A scrap buyer that also resells used goods. -/
def scrapAndResale : Business :=
  { antiqueDealer := false, resaleMediaClothing := false, metalBase := true,
    sellsUsedItems := true, autoDealerOrPawnshop := false }

/-- §§ 7-51 and 7-121 are satisfied by "metal recycler, not reseller" and by
"reseller, not metal recycler", and by nothing else: the definitions do not say
which. -/
theorem circular_definitions :
    classificationConsistent scrapAndResale true false = true ∧
    classificationConsistent scrapAndResale false true = true ∧
    classificationConsistent scrapAndResale true true = false ∧
    classificationConsistent scrapAndResale false false = false := by decide

/-- Where only one base holds, the classification is fixed. -/
theorem one_base_decides (b : Business) (mr sr : Bool) (h : b.metalBase = true)
    (h' : b.sellsUsedItems = false) (hc : classificationConsistent b mr sr = true) :
    mr = true ∧ sr = false := by
  cases mr <;> cases sr <;> simp_all [classificationConsistent]

/-- "Article III" in §§ 7-16, 7-17 and 7-117 is the metal recycler article;
the secondhand resellers are in Article VI. -/
theorem stale_article_three :
    3 ∈ articleNamedIn7_117 ∧ articleNowGoverningSecondhand ∉ articleNamedIn7_117 := by decide

#guard TxLaw.Houston.Gen.code.any fun ch =>
  ch.sections.any fun s => s.label == "7-51" && s.heading == "Definitions"

/-- An antique dealer that sells. -/
def antiqueShop : Business :=
  { antiqueDealer := true, resaleMediaClothing := false, metalBase := false,
    sellsUsedItems := true, autoDealerOrPawnshop := false }

/-- An antique dealer with only an Article II license satisfies § 7-17 and
breaks § 7-122; with only a secondhand reseller license it satisfies both. -/
theorem article_two_license_never_suffices :
    let onlyII : Licenses := ⟨true, false, false, false⟩
    let onlySR : Licenses := ⟨false, true, false, false⟩
    articleIIOk antiqueShop onlyII = true ∧ articleVIOk true onlyII = false ∧
    articleIIOk antiqueShop onlySR = true ∧ articleVIOk true onlySR = true := by decide

/-- In general: whoever is a secondhand reseller is satisfied by a reseller's
license under both articles, and never by the Article II license alone. -/
theorem sr_license_dominates (b : Business) (l : Licenses) (hsr : l.secondhandReseller = true) :
    articleIIOk b l = true ∧ articleVIOk true l = true := by
  simp [articleIIOk, articleVIOk, hsr]

theorem article_two_alone_fails (l : Licenses) (h1 : l.secondhandReseller = false)
    (h2 : l.statePawnbroker = false) : articleVIOk true l = false := by
  simp [articleVIOk, h1, h2]

/-- A 16-year-old with a parent present and written consent, selling copper: § 7-61
permits it, § 7-58(a)(4) bars the record. The same minor with aluminum cans may
sell. -/
theorem minor_exception_unusable :
    let s : Sale := ⟨16, false, true⟩
    sec761Permits s = true ∧ recordCanBeMade s = false ∧ publicSaleLawful s = false ∧
    publicSaleLawful ⟨16, true, false⟩ = true := by decide

/-- No minor can lawfully sell anything but aluminum cans to a metal recycler in a
public transaction: the § 7-61(a)(1) exception adds nothing. -/
theorem consent_adds_nothing (s : Sale) (h : isMinor s.sellerAge = true)
    (hc : s.onlyAluminumCans = false) : publicSaleLawful s = false := by
  simp only [publicSaleLawful, recordCanBeMade, hc, Bool.false_or, isMinor] at *
  simp at h
  simp [show ¬ (18 ≤ s.sellerAge) by omega]

/-- § 7-90: a dealer within a (b) exception is still bound by (a) – the exceptions
never permit disposal that (a) forbids. -/
theorem hold_exceptions_swallowed (r f d : Nat) :
    pmDisposalForbidden r f d true = holdA r d := by
  simp [pmDisposalForbidden, holdB]

/-- When the report is filed the day of receipt, (b) would allow disposal on the
eleventh day after; (a) forbids it. -/
theorem hold_a_longer_than_b (r : Nat) :
    holdB r (r + 11) false = false ∧ holdA r (r + 11) = true ∧ holdA r (r + 12) = false := by
  simp [holdB, holdA]

/-- When the report is filed the day of receipt (as § 7-88(d) requires), the
(b) exceptions change nothing: what is forbidden with them equals what is
forbidden without them. -/
theorem exceptions_idle_on_same_day_report (r d : Nat) :
    pmDisposalForbidden r r d true = pmDisposalForbidden r r d false := by
  simp only [pmDisposalForbidden, holdA, holdB]
  by_cases h : d ≤ r + 11 <;> simp [h] <;> omega

/-- A report filed five days late: on day 14 after receipt (a) has run out, (b)
binds, and an exception frees the item. -/
theorem exceptions_matter_on_late_report :
    pmDisposalForbidden 0 5 14 false = true ∧ pmDisposalForbidden 0 5 14 true = false := by
  decide

/-- An item received and reported the same day: free that day if the § 7-88
report counted under § 1956.059(2), held if it does not. -/
theorem own_report_two_readings (r : Nat) :
    pmHoldForbids (some .government) r r r false = false ∧
      pmHoldForbids none r r r false = true := by
  simp [pmHoldForbids, pmArticleApplies, pmDisposalForbidden, holdA]

/-- A police hold on day 61 with no written release: over under (c), binding
under (d). -/
theorem police_hold_two_readings : policeHoldC 61 = false ∧ policeHoldD false = true := by decide

/-- A broken item bought at its melt value: crafted precious metal under reading A
(105 percent, as the state says), outside the article under reading B. -/
theorem five_percent_readings :
    excludedReadingA true 10000 10000 = false ∧ excludedReadingB true 10000 10000 = true ∧
    excludedReadingA true 10500 10000 = true := by decide

/-- An intact item is never excluded by its price, under either reading. -/
theorem intact_never_excluded_by_price (p s : Nat) :
    excludedReadingA false p s = false ∧ excludedReadingB false p s = false := by
  simp [excludedReadingA, excludedReadingB]

/-- Reading B excludes whatever reading A does. -/
theorem reading_b_wider (b : Bool) (p s : Nat) (h : excludedReadingA b p s = true) :
    excludedReadingB b p s = true := by
  simp [excludedReadingA, excludedReadingB] at *
  exact ⟨h.1, by omega⟩

/-- § 7-3 sets a $100 floor for any violation of the chapter; § 1-6, named by
§§ 7-88(d) and 7-90(e), has none. One day of an unfiled precious metals report:
$100 to $500, or $0 to $500. -/
theorem precious_metals_penalty_floor :
    chapterFine 1 = (dollars 100, dollars 500) ∧ pmPenaltyBy16 1 = (0, dollars 500) ∧
    (chapterFine 1).2 = (pmPenaltyBy16 1).2 := by decide

/-- Both stay within the Local Government Code § 54.001(b) cap of $500. -/
theorem chapter_fines_within_state_cap (days : Nat) :
    (chapterFine days).2 ≤ perDay (stateCap .ordinary) days ∧
      (pmPenaltyBy16 days).2 ≤ perDay (stateCap .ordinary) days :=
  ⟨Nat.le_refl _, Nat.le_refl _⟩

/-- A variance expiring on day 7300 and renewed the day before: the application
is in the window, and a decision on the tenth day after is still timely under
§ 7-72(c), though the variance has lapsed (day numbers here are business days). -/
theorem variance_renewal_gap :
    varianceRenewalWindow 7300 7299 = true ∧ varianceDecisionTimely 7299 7309 = true ∧
    7300 < 7309 := by decide

/-- The § 7-55(f) license window, by contrast, always leaves at least 30 days. -/
theorem mr_renewal_leaves_thirty (e a : Nat) (h : mrRenewalTimely e a = true) : a + 30 ≤ e := by
  simp [mrRenewalTimely] at h; omega

/-- Exactly twelve months of business is both a temporary dealer's period and a
permanent registered location's; eleven is only temporary, thirteen only permanent. -/
theorem one_year_is_both :
    temporaryPeriod 12 = true ∧ permanentPeriod 12 = true ∧
    (temporaryPeriod 11 && !permanentPeriod 11) = true ∧
    (permanentPeriod 13 && !temporaryPeriod 13) = true := by decide

/-- "Sec 7-7"(c): the request window and the effective date meet with no gap
and no overlap: every business day from the notice on is either in time for a
request or on or after the day revocation takes effect. -/
theorem request_window_meets_effect (n b : Nat) (h : n ≤ b) :
    (hearingRequestTimely n b = true ∧ b < revocationEffectiveDay n) ∨
    (hearingRequestTimely n b = false ∧ revocationEffectiveDay n ≤ b) := by
  simp only [hearingRequestTimely, revocationEffectiveDay]
  by_cases hb : b ≤ n + 10
  · left; simp [h, hb]; omega
  · right; simp [hb]; omega

/-- The § 7-60 hold. Receipt Friday, March 6, 2026, 5 p.m.: Friday gives 7
business hours, Monday and Tuesday 48, Wednesday 17; the hold ends Wednesday,
March 11, 5 p.m., not before. The § 7-22 antique hold ends Monday 5 p.m. -/
theorem friday_receipt :
    let received := hourOf (date 2026 3 6) 17
    mrHoldOver noHolidays received (hourOf (date 2026 3 11) 16) false false = false ∧
    mrHoldOver noHolidays received (hourOf (date 2026 3 11) 17) false false = true ∧
    antiqueHoldOver received (hourOf (date 2026 3 9) 17) = true := by decide +kernel

/-- A Monday holiday (March 9) pushes the end to Thursday, March 12, 5 p.m. -/
example :
    let hol : Holidays := (· == date 2026 3 9)
    let received := hourOf (date 2026 3 6) 17
    mrHoldOver hol received (hourOf (date 2026 3 12) 16) false false = false ∧
    mrHoldOver hol received (hourOf (date 2026 3 12) 17) false false = true := by
  decide +kernel

/-- Aluminum cans received Monday, March 2, 9 a.m. may go Tuesday 9 a.m.; tin at once. -/
example :
    let received := hourOf (date 2026 3 2) 9
    mrHoldOver noHolidays received (hourOf (date 2026 3 3) 8) true false = false ∧
    mrHoldOver noHolidays received (hourOf (date 2026 3 3) 9) true false = true ∧
    mrHoldOver noHolidays received received false true = true := by decide +kernel

/-- The metal hold never ends before the antique hold: business hours never
exceed clock hours. -/
theorem bizHours_le (hol : Holidays) (a b : Nat) : bizHours hol a b ≤ b - a := by
  unfold bizHours
  have := List.length_filter_le (fun i => isBusinessDay hol (dayOfHour (a + i))) (List.range (b - a))
  simpa using this

theorem metal_hold_at_least_antique (hol : Holidays) (r t : Nat)
    (h : mrHoldOver hol r t false false = true) : antiqueHoldOver r t = true := by
  have hb := bizHours_le hol r t
  simp [mrHoldOver, antiqueHoldOver] at *
  omega

/-- Who may be licensed 18 months after a revocation: a secondhand reseller (12
months), not a metal recycler (24 months), not a precious metals dealer (five
years); an Article II dealer or common market, never. -/
theorem lookbacks_differ :
    srMustDeny false false (some 18) = false ∧
    mrMustDeny [30] (some 18) false true none = true ∧
    pmMustIssue false false false (some 1) = false ∧
    articleIIMustIssue true true = false ∧ cmMustIssue false true true = false := by decide

/-- The precious metals five years and the § 7-92(b) bar on reapplying agree. -/
theorem five_years_agree : pmMustIssue false false false (some 4) = false ∧
    pmMustIssue false false false (some 5) = true := by decide

/-- § 7-109's record exception (30 days or more) never reaches a space that counts
toward a common market (eight days or less). -/
theorem record_exception_outside_market (d w : Nat) (h : d ≤ 8) :
    cmRecordRequired d w = true := by
  simp [cmRecordRequired]; omega

/-- Three craft stalls let for a weekend make a common market; a stall let for
nine days, or selling something else, does not count. -/
example : commonMarket [(2, .handicrafts), (2, .handicrafts), (2, .usedGoods)] = true ∧
    commonMarket [(2, .handicrafts), (2, .handicrafts), (9, .handicrafts)] = false ∧
    commonMarket [(2, .handicrafts), (2, .handicrafts), (2, .other)] = false := by decide

/-- The § 7-108 tiers cover every count of booths, at their edges. -/
example : feeTier 0 = .upTo10 ∧ feeTier 10 = .upTo10 ∧ feeTier 11 = .from11to20 ∧
    feeTier 20 = .from11to20 ∧ feeTier 21 = .over20 := by decide

/-- § 7-117: four days in January and one in February is five in two consecutive
months; two a month never reaches it. -/
example : mustComply [4, 1, 0] = true ∧ mustComply [2, 2, 2, 2] = false := by decide

/-- Retention: § 7-4 takes the longer of the city's and the state's periods. -/
theorem retention_longer (c s : Nat) : c ≤ controllingFloor c s ∧ s ≤ controllingFloor c s := by
  simp [controllingFloor]; omega

/-- The record periods: Article II receipts 24 months, metal recycler receipts 36,
precious metals records 36, common market 6. -/
example : antiqueReceiptMonths = 24 ∧ mrReceiptMonths = 36 ∧ pmRecordMonths = 36 ∧
    cmRecordMonths = 6 := by decide

/-- Payments: cash with a card, unless the state bars cash; a check always. -/
example : paymentAllowed .cash true false false = true ∧
    paymentAllowed .cash true false true = false ∧
    paymentAllowed .cash false true true = true ∧
    paymentAllowed .debit false false false = false ∧
    paymentAllowed .check false false true = true := by decide

/-- The twelve months from 1 March 2027, 366 days: the day after them is a
public transaction. -/
example : designationValid (date 2027 3 1) (date 2028 3 1) = true ∧
    designationValid (date 2027 3 1) (date 2028 3 2) = false := by decide

/-- A compliant yard, and one whose stacks pass six feet by the fence. -/
example : Yard.compliant ⟨72, 3, 72, 9, 90⟩ = true ∧
    Yard.compliant ⟨72, 3, 73, 9, 90⟩ = false := by decide

/-- Buying from the public at 6:00 a.m. on Saturday, March 7, 2026 is lawful;
7:01 p.m. or Sunday is not. -/
example : publicPurchaseHours (date 2026 3 7) 360 = true ∧
    publicPurchaseHours (date 2026 3 7) 1141 = false ∧
    publicPurchaseHours (date 2026 3 8) 600 = false := by decide

/-- § 7-73: 75 of 100 properties commercial and 25 residential meets (3) and (4);
74 commercial does not. -/
example : varianceStandards true true 100 75 25 = true ∧
    varianceStandards true true 100 74 25 = false := by decide

/-- Where every property is either commercial or residential, (3) implies (4). -/
theorem standard_three_implies_four (t c r : Nat) (hsum : c + r = t) (h3 : 3 * t ≤ 4 * c) :
    4 * r ≤ t := by omega

/-- Two cut catalytic converters without papers: two offenses. -/
example : converterOffenses false 2 = 2 ∧ converterOffenses true 2 = 0 := by decide

/-- Marked property: a city sign with a city purchase receipt may be taken; burned
wire without fire papers may not; a window unit always may. -/
example : markedOffense (.city false true) = false ∧ markedOffense (.burnedWire false) = true ∧
    markedOffense .windowAC = false := by decide

/-- Stolen-property holds end on day 60 unless extended in writing (to 24 months). -/
example : stolenHoldBinding 59 false = true ∧ stolenHoldBinding 60 false = false ∧
    extensionAllowed 24 = true ∧ extensionAllowed 25 = false := by decide

/-- A temporary precious metals license applied for 30 business days ahead is in
time; 29 is not. -/
example : tempApplicationTimely 10 40 = true ∧ tempApplicationTimely 11 40 = false := by decide

/-- An incomplete temporary application answered on the eleventh business day is
withdrawn; a permanent one has thirty days. -/
example : withdrawn true 0 (some 11) = true ∧ withdrawn false 0 (some 11) = false := by decide

/-- Minors: the antique rule needs only writing; the reseller rule only presence and
consent; a book is outside § 7-23 entirely. -/
example : antiqueMinorOffense 17 false false = true ∧ antiqueMinorOffense 17 false true = false ∧
    srMinorOffense 17 true = false ∧ pmMinorOffense 17 false = true := by decide

/-- Three failed inspections are a ground for denial; two are within the fee. -/
example : denialGroundFromInspections 2 = false ∧ denialGroundFromInspections 3 = true := by
  decide

/-! ### Questions for case law -/

namespace CaseLaw

def circularDefinitions : OpenQuestion where
  sections := [(.OC, "1956.001")]
  question := "Houston Code §§ 7-51 and 7-121: each of 'metal recycler' and 'secondhand \
    reseller' excludes the other. Which article governs a business that both buys scrap \
    metal and resells used goods?"
  assumed := "Not decided; both classifications are shown consistent \
    (`circular_definitions`)."

def staleArticleThree : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 7-16, 7-17, 7-117: is 'article III' read as the current \
    Article III (metal recyclers) or as Article VI (secondhand resellers), which took over \
    the old Article III's secondhand dealers in 2016?"
  assumed := "The numbers are modelled as written (`stale_article_three`)."

def minorSellers : OpenQuestion where
  sections := [(.OC, "1956.001")]
  question := "Houston Code §§ 7-58(a)(4), 7-61(a)(1): when a minor sells to a metal \
    recycler with a parent present and consenting in writing, may the parent be recorded \
    as the person transferring the items?"
  assumed := "No; the record must show the seller is 18, so only aluminum cans may be \
    bought from a minor (`minor_exception_unusable`)."

def fivePercent : OpenQuestion where
  sections := [(.OC, "1956.051")]
  question := "Houston Code § 7-81: does 'five percent or more than the scrap value' mean \
    105 percent of scrap value, as Occupations Code § 1956.051(3)(D) says, or five percent \
    of it? Do the words qualify 'scrap' as well as 'a broken item', and is an intact item \
    ever excluded by its price, as the words of the 'Dealer' definition suggest?"
  assumed := "Both percentages are modelled (`excludedReadingA`, `excludedReadingB`); the \
    price excludes only scrap or a broken item."

def ownReport : OpenQuestion where
  sections := [(.OC, "1956.059")]
  question := "Houston Code § 7-82(c): does the Occupations Code § 1956.059(2) exception for \
    metal reported to a municipal agency under a municipal ordinance reach metal reported \
    under Houston Code § 7-88 itself, taking it out of the § 7-90 holds?"
  assumed := "No; it reaches only a report under some other law (`StateException.government`)."

def policeHold : OpenQuestion where
  sections := [(.OC, "1956.037")]
  question := "Houston Code § 7-90(c)–(d): does a peace officer's hold on crafted precious \
    metal end after 60 days without a written release?"
  assumed := "Both readings are modelled (`policeHoldC`, `policeHoldD`)."

def penaltyFloor : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 7-3, 7-88(d), 7-90(e): is a violation of §§ 7-88 or 7-90 \
    fined under § 7-3 ($100 to $500) or under § 1-6 (up to $500)?"
  assumed := "Both are modelled (`chapterFine`, `pmPenaltyBy16`); the highest fine is the \
    same."

def vendorPermits : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 7-108(b): does the exemption of a common market's vendors from \
    'separate permits for that common market' also free a vendor from the secondhand reseller \
    license of § 7-122?"
  assumed := "No; it reaches only permits to sell at that market (`cmPermitsNeeded`)."

theorem vendorPermits_settled : Settled vendorPermits := sorry
theorem circularDefinitions_settled : Settled circularDefinitions := sorry
theorem staleArticleThree_settled : Settled staleArticleThree := sorry
theorem minorSellers_settled : Settled minorSellers := sorry
theorem fivePercent_settled : Settled fivePercent := sorry
theorem policeHold_settled : Settled policeHold := sorry
theorem ownReport_settled : Settled ownReport := sorry
theorem penaltyFloor_settled : Settled penaltyFloor := sorry

def tenthAnniversary : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 7-55(a)(7)b.: is a conviction exactly ten years before the \
    filing 'within ten years immediately preceding the filing of the application'?"
  assumed := "Yes, through the tenth anniversary (`convictionListed`); \
    `Ch01GeneralProvisions.within` assumes the opposite for § 1-10."

theorem tenthAnniversary_settled : Settled tenthAnniversary := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch07SecondhandDealers
