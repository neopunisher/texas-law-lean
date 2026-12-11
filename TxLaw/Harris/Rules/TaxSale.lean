import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 44, Subchapter 44C: Online Tax Sale

The rules of the monthly online Harris County Tax Sale (Order of 3-30-2021),
written from the county code text in `data/derived/harris/text.jsonl`, in three
passes as in `TxLaw.Rules.Theft`: 1. types, 2. the text clause by clause,
3. statements and proofs, with worked cases.

What is modelled: the schedule (first Tuesday, 10 a.m.–4 p.m. Central, holiday
roll-over, eight simultaneous precinct auctions); bidder qualification and the
registration deadline; the yearly Registration Processing Fee (amount a
parameter, as the text prints "$TBD"); the First Sale minimum bid; Resale and
its transaction fee; the MaxBid proxy-bidding rule with its tie breaker; no
overtime; the 48-hour balance-owed rule; receipt and deed timing; no refunds;
the redemption periods; deemed acceptance of the Terms and Conditions; the
"as is" sale and warranty disclaimer; and the COVID-19 disaster policy.

Units: money in cents; times of day in minutes after midnight (Central Time);
dates as day numbers; periods in days or hours as named.

Findings, each a theorem or named in a comment:

* The text is an unfinished template: the fee is "$TBD", the ACH payee is
  missing ("paid via an electronic debit (ACH debit) to" and then nothing),
  the fee window starts "00/00/0000", the deadline is "on , 2021", and the
  calendar rows read "Month, Day, Year". The fee is therefore a parameter
  (`Schedule.registrationFee`), and every result here holds for any fee.
* The registration deadline is "4:00 pm on the Monday of the week prior" to
  the auction, which is 8 days before the first-Tuesday sale
  (`registration_deadline_eight_days`).
* "This Fee amount is included in the minimum bid" (Format) and the minimum bid
  includes a "Transaction Fee" (First Sale Price), but at Resale "the
  transaction fee will be added to the winning bid amount". At First Sale the
  fee is inside the price; at Resale it is on top (`resale_fee_on_top`).
* The MaxBid example ($100,000 high bid, $105,000 MaxBid, competitor $102,000,
  increment $1,000, answer $103,000) and the tie example both check out
  (`maxbid_example`, `tie_example`). A proxy never bids above its MaxBid
  (`proxy_within_max`).
* Redemption: the text gives two years for "a residence homestead" and 180
  days otherwise; Tax Code § 34.21(a) also gives two years to land designated
  for agricultural use and to mineral interests, which the county text puts in
  the 180-day class (`county_redemption_shorter_for_ag_land`).
* The deed is issued "within 4-6 weeks", which as a window is 28 to 42 days
  (`deed_window`).
* The disaster policy speaks of a declaration "for the duration"; whether one
  is still in force is an input, not settled here.

Not modelled: the website addresses and the hyperlink disclaimer (no rule),
how a defendant redeems (the text lists options, "must/should"), and Rule 652
remedies beyond naming them. This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.TaxSale

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Values the text leaves blank ("$TBD", "00/00/0000", "on , 2021"). -/
structure Schedule where
  /-- The non-refundable Registration Processing Fee, in cents. The text prints
  "$TBD"; the amount is set outside the code. -/
  registrationFee : Nat
  /-- The bid increment, in cents. The text uses $1,000 only "assuming" it. -/
  increment : Nat
  deriving DecidableEq, Repr

/-- A bidder at the moment of an auction. -/
structure Bidder where
  registered : Bool
  /-- Fee paid and registration received by the deadline (the Monday of the
  week before, 4:00 p.m.). -/
  paidByDeadline : Bool
  /-- Days since registration was last paid or renewed. -/
  daysSinceRegistration : Nat
  validGovernmentId : Bool
  /-- Has delinquent taxes due on any property owned in Harris County. -/
  delinquentInCounty : Bool
  /-- Acknowledged the no-delinquency statement on the application. -/
  acknowledgedStatement : Bool
  deriving DecidableEq, Repr

/-- The items "due in the judgment" that make up the minimum bid, in cents. -/
structure Judgment where
  tax : Nat
  penalty : Nat
  interest : Nat
  attorneyFees : Nat
  courtCosts : Nat
  titleSearch : Nat
  constableFees : Nat
  sellingCosts : Nat
  transactionFee : Nat
  postingPublication : Nat
  deriving DecidableEq, Repr

/-- Kinds of property for the redemption period. -/
inductive PropertyUse where
  | residenceHomestead | agriculturalLand | mineralInterest | other
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Introduction -/

/-- "commencing at 10:00 a.m. and ending at 4:00 p.m. Central Time". -/
def opens : Nat := 10 * 60
def closes : Nat := 16 * 60

/-- Bidding is open from 10:00 a.m. to the close at 4:00 p.m.; "the Delinquent
Tax Sale must end at 4:00 p.m.", so 4:00 p.m. itself is closed. -/
def biddingOpen (minute : Nat) : Bool := opens ≤ minute && minute < closes

/-- "The HCTS takes place on the first Tuesday of each month ... If the first
Tuesday falls on a holiday, the auction automatically moves to the following
business day." `nextBusinessDay` is the calendar's (a parameter). -/
def saleDay (firstTuesday : Nat) (holiday : Nat → Bool) (nextBusinessDay : Nat → Nat) : Nat :=
  if holiday firstTuesday then nextBusinessDay firstTuesday else firstTuesday

/-- "Each of the eight Harris County Constable Precincts conducts its own
independent auction ... The constable auctions occur simultaneously". -/
def precincts : Nat := 8

/-- "The HCTS is offered through an online auction format only." -/
def onlineOnly : Bool := true

/-! ### Online Tax Sale Format -/

/-- "by 4:00 pm on the Monday of the week prior the First Tuesday Auction":
the Monday before the first Tuesday is 1 day before it, and the week prior
moves it 7 days more. Day number of the deadline, given the first Tuesday. -/
def registrationDeadlineDay (firstTuesday : Nat) : Nat := firstTuesday - 8

/-- Registration is good "for one year"; renewal is annual. Choice: a year is
365 days. -/
def registrationCurrent (b : Bidder) : Bool := b.registered && b.daysSinceRegistration < 365

/-- Requirements: registered and paid by the deadline, valid ID, no delinquent
county taxes, and the statement acknowledged. -/
def qualifiedToBid (b : Bidder) : Bool :=
  registrationCurrent b && b.paidByDeadline && b.validGovernmentId
    && !b.delinquentInCounty && b.acknowledgedStatement

/-- "The non-refundable Registration Processing Fee will allow a Bidder to bid
on any number of properties for one year." The fee owed for bidding on `n`
properties in one registration year. -/
def feeForProperties (s : Schedule) (_n : Nat) : Nat := s.registrationFee

/-- "Non-Refundable": refund on any outcome. -/
def registrationRefund (_s : Schedule) : Nat := 0

/-! ### First Sale Price and Resale -/

/-- First Sale Price: "the total of all amounts due in the judgment". -/
def Judgment.minimumBid (j : Judgment) : Nat :=
  j.tax + j.penalty + j.interest + j.attorneyFees + j.courtCosts + j.titleSearch
    + j.constableFees + j.sellingCosts + j.transactionFee + j.postingPublication

/-- A First Sale bid must be "at least" the minimum bid. -/
def firstSaleBidValid (j : Judgment) (bid : Nat) : Bool := j.minimumBid ≤ bid

/-- The First Sale purchaser's cost: the bid plus "post-judgment taxes", for
which "the tax sale purchaser is also responsible". -/
def firstSaleCost (bid postJudgmentTaxes : Nat) : Nat := bid + postJudgmentTaxes

/-- Resale: "When a First Sale property does not receive at least a bid equal
to the Minimum Bid, the property can be posted for Resale". -/
def mayPostForResale (j : Judgment) (highestBid : Option Nat) : Bool :=
  match highestBid with
  | none => true
  | some b => b < j.minimumBid

/-- Resale: "the transaction fee will be added to the winning bid amount and
will be included in the total purchase price". -/
def resalePrice (winningBid transactionFee : Nat) : Nat := winningBid + transactionFee

/-! ### Bidding Process -/

/-- MaxBid: the system "will automatically bid on their behalf to the next
highest bid increment above a competing bidder, but will not exceed the highest
bid amount entered". Given the proxy's MaxBid `max`, a competing bid `c` and
the increment `inc`, the proxy's answering bid, or `none` if `c` is at or above
`max` (then the proxy can no longer lead by bidding; see `tieWinner`). -/
def proxyResponse (max c inc : Nat) : Option Nat :=
  if c < max then some (Nat.min max (c + inc)) else none

/-- The tie breaker: when another bid exactly matches a MaxBid, "The original
high Bidder, who was first to set a ... MaxBid, will win". `firstAt` and
`secondAt` are the times the two amounts were set; the earlier wins at the
matched amount. Returns `true` if the first (original) bidder wins. Choice: at
the same instant, the original high bidder wins. -/
def tieWinner (firstAt secondAt : Nat) : Bool := firstAt ≤ secondAt

/-- "Per Texas Statute, the Delinquent Tax Sale must end at 4:00 p.m. ...
extended bidding or overtime is not implemented": the close never moves. -/
def closeAfterLateBid (_lastBidMinute : Nat) : Nat := closes

/-- "The properties offered ... shall be sold to the highest bidder." -/
def winner (bids : List Nat) : Option Nat := bids.max?

/-- Balance-Owed: "The winning Bidder for each property shall pay in full within
48 hours from the close of the auction." Hours since the close. -/
def balancePaidOnTime (hoursAfterClose : Nat) : Bool := hoursAfterClose ≤ 48

/-- On failing the balance-owed deadline, "the taxing units may pursue their
remedies pursuant to Rule 652 of the Texas Rules of Civil Procedure". -/
def rule652Available (paidInFull : Bool) (hoursAfterClose : Nat) : Bool :=
  !(paidInFull && balancePaidOnTime hoursAfterClose)

/-! ### Post-Auction -/

/-- "A receipt ... is issued on the day of the sale": days after the sale. -/
def receiptDay : Nat := 0

/-- "a Deed ... is issued within 4-6 weeks of the auction date": days after the
auction, as the window 28–42. -/
def deedOnTime (days : Nat) : Bool := 28 ≤ days && days ≤ 42

/-- "The name indicated on the Bidder Registration application will be the name
appearing on the new Deed." -/
def deedName (registrationName : String) : String := registrationName

/-- "All Sales Are Final ... NO REFUNDS ... due to a winning Bidder's error,
Bidder's remorse, or Bidder's inability to perform due diligence." -/
def saleRefund (_reason : String) : Nat := 0

/-- Redemption Period, county text: "two years for a residence homestead and
180 days for non-homestead properties". In days; a year taken as 365. -/
def countyRedemptionDays : PropertyUse → Nat
  | .residenceHomestead => 2 * 365
  | _ => 180

/-- Tax Code § 34.21(a)–(e), for comparison: two years for a residence
homestead, land designated for agricultural use, or a mineral interest;
180 days for other property. -/
def statuteRedemptionDays : PropertyUse → Nat
  | .residenceHomestead | .agriculturalLand | .mineralInterest => 2 * 365
  | .other => 180

/-! ### Due diligence, terms, disclaimer, disaster policy -/

/-- "Delinquent tax properties are sold on an 'As Is' basis, with all faults",
and "Neither the Harris County Tax Office, nor the taxing jurisdictions ...
make any warranties about the condition of the properties, title, completeness
of the property listing, or the accuracy of the information." -/
def warrantyGiven : Bool := false

/-- Terms and Conditions: each Bidder, "upon registration ... shall be deemed to
have read, acknowledged, and agreed to be bound". -/
def boundByTerms (b : Bidder) : Bool := b.registered

/-- Harris County Disaster Policy: during the COVID-19 state and local disaster
declaration (Gov't Code §§ 418.014, 418.108), the County does "not ... list for
sale occupied residential properties where Harris County is the lead plaintiff". -/
def mayList (covidDeclarationInForce occupiedResidential countyLeadPlaintiff : Bool) : Bool :=
  !(covidDeclarationInForce && occupiedResidential && countyLeadPlaintiff)

/-- In future declarations, "The Commissioners Court ... reserves the right to
direct ... whether certain properties will not be posted": the Court's
direction is an input. -/
def mayListFuture (courtDirectsNotPosted : Bool) : Bool := !courtDirectsNotPosted

/-! ## 3. Statements and proofs -/

def countyCites : List (Nat × String) :=
  [(44, "Introduction,_Online_Tax_Sale"), (44, "Online_Tax_Sale_Format"),
   (44, "Buyer_Should_Perform_Due_Diligence"), (44, "First_Sale_Price"),
   (44, "Resale"), (44, "Bidding_Process"), (44, "Post-Auction"),
   (44, "Terms_And_Conditions"), (44, "Liability_And_Warranty_Disclaimer")]

#guard countyCitesExist countyCites

def cites : List (Code × String) :=
  [(.TX, "34.01"), (.TX, "34.05"), (.TX, "34.21"), (.GV, "418.014"), (.GV, "418.108")]

#guard citesExist cites

/-- The registration deadline is 8 days before the first Tuesday. -/
theorem registration_deadline_eight_days (t : Nat) (h : 8 ≤ t) :
    registrationDeadlineDay t + 8 = t := by
  simp [registrationDeadlineDay]; omega

/-- Bidding lasts six hours, and never goes past 4:00 p.m. whatever happens late. -/
theorem six_hours : closes - opens = 360 := by decide

theorem no_overtime (m : Nat) : closeAfterLateBid m = closes ∧ biddingOpen closes = false :=
  ⟨rfl, by decide⟩

/-- The fee does not depend on how many properties are bid on. -/
theorem fee_flat (s : Schedule) (m n : Nat) : feeForProperties s m = feeForProperties s n := rfl

/-- A bidder with delinquent county taxes is never qualified, whatever else. -/
theorem delinquent_never_qualifies (b : Bidder) (h : b.delinquentInCounty = true) :
    qualifiedToBid b = false := by simp [qualifiedToBid, h]

/-- A registration older than a year does not qualify. -/
theorem stale_registration (b : Bidder) (h : 365 ≤ b.daysSinceRegistration) :
    qualifiedToBid b = false := by
  simp [qualifiedToBid, registrationCurrent]; intro _; omega

/-- **The transaction fee sits differently.** At First Sale it is one of the
judgment items inside the minimum bid; at Resale it is added on top of the
winning bid. -/
theorem resale_fee_on_top (j : Judgment) (bid : Nat) :
    j.transactionFee ≤ j.minimumBid ∧ resalePrice bid j.transactionFee = bid + j.transactionFee := by
  constructor
  · simp [Judgment.minimumBid]; omega
  · rfl

/-- A property bid up to the minimum at First Sale cannot be posted for Resale. -/
theorem met_minimum_no_resale (j : Judgment) (b : Nat) (h : firstSaleBidValid j b = true) :
    mayPostForResale j (some b) = false := by
  simp [firstSaleBidValid, mayPostForResale] at *; omega

/-- A proxy never bids above its MaxBid, and always beats the competing bid. -/
theorem proxy_within_max (m c i r : Nat) (hi : 0 < i) (h : proxyResponse m c i = some r) :
    r ≤ m ∧ c < r := by
  unfold proxyResponse at h
  split at h
  · cases h; constructor
    · exact Nat.min_le_left _ _
    · simp [Nat.min_def]; split <;> omega
  · cases h

/-- The text's example: $105,000 MaxBid against $102,000 with a $1,000
increment bids $103,000. -/
theorem maxbid_example : proxyResponse 105_000_00 102_000_00 1_000_00 = some 103_000_00 := by
  decide

/-- The tie example: a competitor matching the $120,000 MaxBid gets no proxy
answer, and the original (earlier) bidder wins the tie. -/
theorem tie_example (t₁ t₂ : Nat) (h : t₁ < t₂) :
    proxyResponse 120_000_00 120_000_00 1_000_00 = none ∧ tieWinner t₁ t₂ = true := by
  refine ⟨by decide, ?_⟩; simp [tieWinner]; omega

/-- Paying in full within 48 hours shuts off Rule 652; paying at hour 49 does not. -/
theorem balance_boundary :
    rule652Available true 48 = false ∧ rule652Available true 49 = true := by decide

/-- The deed window is 28 to 42 days. -/
theorem deed_window : deedOnTime 27 = false ∧ deedOnTime 28 = true ∧ deedOnTime 42 = true
    ∧ deedOnTime 43 = false := by decide

/-- **Redemption.** The county text gives agricultural land and mineral
interests 180 days; Tax Code § 34.21 gives them two years. The two agree on
homesteads and other property. -/
theorem county_redemption_shorter_for_ag_land :
    countyRedemptionDays .agriculturalLand < statuteRedemptionDays .agriculturalLand
    ∧ countyRedemptionDays .mineralInterest < statuteRedemptionDays .mineralInterest
    ∧ countyRedemptionDays .residenceHomestead = statuteRedemptionDays .residenceHomestead
    ∧ countyRedemptionDays .other = statuteRedemptionDays .other := by decide

/-- The county period is never longer than the statute's. -/
theorem county_redemption_le (u : PropertyUse) :
    countyRedemptionDays u ≤ statuteRedemptionDays u := by cases u <;> decide

/-- Registration binds a bidder to the Terms and Conditions; no refunds and no
warranties, whatever the reason. -/
theorem registered_bound (b : Bidder) (h : b.registered = true) :
    boundByTerms b = true ∧ saleRefund "remorse" = 0 ∧ warrantyGiven = false := by
  simp [boundByTerms, h, saleRefund, warrantyGiven]

/-- During the COVID-19 declaration an occupied residence in a County-led suit is
not listed; outside it, or with another lead plaintiff, the policy does not bar listing. -/
theorem disaster_policy :
    mayList true true true = false ∧ mayList false true true = true
    ∧ mayList true true false = true := by decide

/-- A holiday first Tuesday moves the sale to the next business day. -/
example : saleDay 1 (fun d => d == 1) (· + 1) = 2 := by decide

example : qualifiedToBid ⟨true, true, 30, true, false, true⟩ = true := by decide

example : (⟨100, 0, 10, 50, 20, 30, 40, 25, 15, 10⟩ : Judgment).minimumBid = 300 := by decide

end TxLaw.Harris.Rules.TaxSale
