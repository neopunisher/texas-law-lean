import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 44, Articles I to III: ad valorem taxes, coin-operated machines, hotel occupancy tax

Written from the printed code (Supplement No. 92; Chapter 44 as amended through
Ord. No. 2024-146), in three passes:

1. **Types** – money in cents (`Cents`),
   years, calendar days (`Day` from `TxLaw.Rules.Core`), quarters.
2. **The text, clause by clause** – Article I: the homestead and over-65
   exemptions (§§ 44-4, 44-22), the historic site exemption (§ 44-5), the
   pre-1982 delinquency penalty (§ 44-11), no extensions and no officers in
   arrears (§ 44-13), partial payments (§§ 44-9, 44-15, 44-16), assignment of
   judgments and purchase of struck-off property (§§ 44-17, 44-18), refunds
   (§ 44-19), the five percent revenue limit (§§ 44-24 to 44-28), significant
   historic structures (§ 44-29), child-care facilities (§ 44-30), refusal of
   entry (§ 44-7), invalid assessments (§ 44-8); Article II: which machines are
   taxed, the tax and its quarterly proration, decals, sealing, hearings and
   penalties (§§ 44-82 to 44-90); Article III: the hotel occupancy tax, its
   reports, records, penalties and earmarks (§§ 44-101 to 44-107).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **§ 44-11's penalty schedule is spent for anything accruing since 1982.** (c)
  turns (a) and (b) off for "the calculation of penalty and interest from and
  after January 1, 1982". Read as a cut-off on the period of accrual (not on the
  day the sum is worked out), the schedule still prices penalty and interest that
  accrued before 1982 on an old delinquency (which § 44-1 also saves), but no
  penalty or interest accruing since then (`penalty_schedule_is_dead`). It is not
  wholly void, only historical.
* **Two cross-references to the wrong section.** § 44-83(a) exempts machines
  "exempt under section 44-89"; § 44-89 is the property owner's offense, and the
  exemptions are § 44-90. § 44-85(b) speaks of "a game room permit issued under
  this article"; Article II issues no permit of any kind
  (`machine_cross_references_broken`).
* **§ 44-29's recapture can exceed the relief.** It equals "the amount of the
  tax payable for the preceding fifteen years had the property not been granted
  tax relief". Read literally, a structure exempt for two years at $10,000 a
  year repays $150,000, not $20,000; § 44-5(k) by contrast recaptures "the
  total amount of tax relief granted" (`recapture_29_can_exceed_relief`).
* **§ 44-29's lettering skips (d)** and (e)(4) refers to "section (a) of this
  ordinance"; neither changes the rule.
* **Two homestead percentages for 1987 agree.** §§ 44-4(b) and 44-22(a) both
  grant 30 percent for 1987 (`homestead_1987_agrees`).
* **The controller can report a breach where there is none.** § 44-28 leaves
  annexed property out of "the calculation described in section 44-25", and says
  nothing of § 44-26's verification (`verification_can_disagree_with_limit`).
  This takes § 44-28 at its words; read as one scheme with § 44-25, the
  verification would leave annexed property out too (a choice, see
  `withinLimit`). Without annexed revenue the two are exact complements
  (`verification_is_complement`).

Checked and found consistent: the coin machine proration
never exceeds the annual tax (`proration_le_annual`); the partial-payment rule of
§ 44-16 applies every cent to the oldest year first and loses none
(`oldest_first_conserves`); the hotel tax earmark of at least one percent of the
cost of occupancy is within the seven percent collected on any consideration of
15 cents or more (`earmark_within_tax`).

Choices, each marked "**A choice:**" where made: percentages of money in whole
cents, rounded down unless the text says up (or "at least"); "within three years after the
date of the payment" ends on the same calendar date three years later.

Not modelled: the lists and forms of §§ 44-8, 44-9 beyond their conditions;
paving lien releases (§§ 44-20, 44-21); the state occupation tax amount (an
input to § 44-83); what the director's rules say (§ 44-105). A reading aid, not
legal advice.
-/

namespace TxLaw.Rules.Houston.Ch44Taxation

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- § 44-86 sets the release fee at "the maximum amount permitted under
§ 2153.453 of the Texas Occupations Code"; §§ 44-4(b) and 44-22(b) administer
the homestead exemption under the Property Tax Code, whose residence homestead
section is Tax Code § 11.13; § 44-30 takes qualifying child-care facilities "as
defined under Chapter 11 of the Texas Tax Code", now Tax Code § 11.37. -/
def cites : List (Code × String) := [(.OC, "2153.453"), (.TX, "11.13"), (.TX, "11.37")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["44-2", "44-4", "44-5", "44-7", "44-8", "44-9", "44-11", "44-13", "44-15", "44-16", "44-17",
   "44-18", "44-19", "44-22", "44-24", "44-25", "44-26", "44-27", "44-28", "44-29", "44-30",
   "44-82", "44-83", "44-85", "44-86", "44-87", "44-88", "44-89", "44-90",
   "44-101", "44-102", "44-103", "44-103.1", "44-104", "44-106", "44-107"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Article I: ad valorem taxes -/

/-- § 44-2: if council does not pass a tax ordinance for a year, "the tax
ordinance last passed will be considered in force". Rates by year passed
(`none`: no ordinance that year); the rate in force for `y`. -/
def rateInForce (passed : Nat → Option Nat) : Nat → Option Nat
  | 0 => passed 0
  | y + 1 => match passed (y + 1) with
    | some r => some r
    | none => rateInForce passed y

/-- § 44-4(a): the over-65 or disabled homestead exemption, "$260,000.00 for the
tax year 2022 and for each year thereafter" (cents). Earlier amounts are
not in the current text. -/
def over65Exemption (year : Nat) : Option Cents := if 2022 ≤ year then some (dollars 260_000) else none

/-- § 44-4(b): the general homestead exemption, percent of market value: "40
percent ... for the years 1982 through 1984, 30 percent for the years 1985
through 1987, and 20 percent in 1988 and each subsequent year". -/
def homesteadPercent (year : Nat) : Nat :=
  if 1982 ≤ year ∧ year ≤ 1984 then 40
  else if 1985 ≤ year ∧ year ≤ 1987 then 30
  else if 1988 ≤ year then 20 else 0

/-- § 44-22(a): "30 percent of the market value ... for the year 1987". -/
def homesteadPercent44_22 (year : Nat) : Option Nat := if year = 1987 then some 30 else none

/-- § 44-4(b) "shall be administered in a manner consistent with the applicable
provisions of the state Property Tax Code", read with Tax Code § 11.13(n): a
percentage exemption that comes to less than $5,000 is $5,000. Cents. -/
def homesteadExemption (year : Nat) (market : Cents) : Cents :=
  let p := market * homesteadPercent year / 100
  if 0 < homesteadPercent year then max p (dollars 5_000) else 0

/-! ### § 44-5: historic sites -/

/-- § 44-5(b): eligible work costs "at least 25 percent of the 'base value'", is
"performed not earlier than five years before the application", and under a
certificate of appropriateness; (l): a site "for which an exemption has expired
or has been withdrawn, revoked, or terminated may not requalify". Cents; the
days of the work and of the application. -/
def historicEligible (baseValue eligibleCost : Cents) (performedOn appliedOn : Day)
    (underCOA priorExemptionEnded : Bool) : Bool :=
  decide (baseValue ≤ 4 * eligibleCost ∧ minusYears appliedOn 5 ≤ performedOn) && underCOA &&
    !priorExemptionEnded

/-- § 44-5(h) "qualifying census tract": poverty rate "at least 20 percent" or
median family income not over "80 percent of the metropolitan area median". -/
def qualifyingTract (povertyPct tractMFI areaMFI : Nat) : Bool :=
  20 ≤ povertyPct || 100 * tractMFI ≤ 80 * areaMFI

/-- § 44-5(h): the yearly exemption. (1) expenditures from 25 to under 100
percent of base value: the expenditures; (2) 100 percent or more: a. for a
single-family home outside a qualifying tract, the expenditures; b. otherwise
"100 percent of the assessed value" of the structure; all capped at "the
assessed value of the historic structure in the year following" completion. -/
def historicExemption (baseValue expend assessed cap : Cents) (singleFamily qct : Bool) : Cents :=
  let raw := if expend < baseValue then expend
    else if singleFamily && !qct then expend else assessed
  min raw cap

/-- § 44-5(i): "15 years if the restoration project receives no financial
incentive from the city funded by municipal hotel occupancy taxes, or ten years
if" it does. -/
def historicTerm (hotFunded : Bool) : Nat := if hotFunded then 10 else 15

/-- § 44-5(j): the recorded ordinance must reach the director "within 90 days of
the date of passage", or the exemption expires. -/
def recordedInTime (days : Nat) : Bool := days ≤ 90

/-- §§ 44-5(k), 44-29(f) "Force majeure means: fires, floods, ... and the acts of
superior governmental or military authority, and which the affected party is
unable to prevent by the exercise of reasonable diligence." -/
def forceMajeure (listedEvent unableToPrevent : Bool) : Bool := listedEvent && unableToPrevent

/-- § 44-5(k): "The additional tax shall be equal to the total amount of tax
relief granted under this section over the life of the structure." "An
obligation to pay recaptured taxes is extinguished by operation of force
majeure." -/
def recapture44_5 (reliefByYear : List Cents) (byForceMajeure : Bool := false) : Cents :=
  if byForceMajeure then 0 else reliefByYear.sum

/-- § 44-5(m): "a structure that has been designated as a landmark or as a
contributing structure in a historic district ... and that is owned by the State
of Texas or a political subdivision thereof is entitled to an exemption equal to
100 percent". -/
def publicStructureExempt (landmark contributing publiclyOwned : Bool) : Bool :=
  (landmark || contributing) && publiclyOwned

/-- § 44-5(m): the exemption of such a structure (landmark or contributing) runs
from January 1 of the year granted if granted before the rate is adopted, else
from January 1 of the next year. -/
def publicLandmarkStartYear (grantYear : Nat) (beforeRateAdopted : Bool) : Nat :=
  if beforeRateAdopted then grantYear else grantYear + 1

/-! ### §§ 44-7, 44-8, 44-9: entry, invalid assessments, partial payment on reassessment -/

/-- § 44-7: "It shall be unlawful for any person to refuse to allow the tax
assessor-collector ... to enter upon and into the premises ... after demand";
no penalty is stated, so § 1-6(a) gives up to $500 a day. -/
def refusalUnlawful (demandMade refused : Bool) : Bool := demandMade && refused

/-- § 44-8(b), (c): the kinds of invalid assessment. (c)(1) "Grossly excessive,
for example, the assessment of property at 100 percent or more above its fair
market value" (the example taken as the test). -/
inductive Invalid where
  | outsideJurisdiction | exempt | double | grosslyExcessive | discriminatory | illegal
  deriving DecidableEq, Repr

def grosslyExcessive (assessed marketValue : Cents) : Bool := 2 * marketValue ≤ assessed

/-- § 44-8(c): a (c) list must be "accompanied by affidavits and an opinion from
the city attorney"; a (b) list need not. -/
def needsAttorneyOpinion : Invalid → Bool
  | .grosslyExcessive | .discriminatory | .illegal => true
  | _ => false

/-- § 44-9(a)(1)–(4): partial payment on a proposed reassessment. -/
def mayAcceptOnReassessment (invalidProved recommended infoComplete : Bool)
    (payment reassessedTax : Cents) : Bool :=
  invalidProved && recommended && infoComplete && payment == reassessedTax

/-! ### § 44-11: the pre-1982 delinquency penalty -/

/-- § 44-11(a): penalty percent by the month of payment after delinquency
(1 = January): 2, 4, 6, 8, 9, then 10 "if paid thereafter". -/
def penaltyPct (month : Nat) : Nat :=
  if month = 0 then 0 else if month ≤ 4 then 2 * month else if month = 5 then 9 else 10

/-- § 44-11(c): (a) and (b) "shall not apply to the calculation of penalty and
interest from and after January 1, 1982". **A choice:** "from and after" marks
the period over which penalty and interest accrue, so the test is the day of
accrual, not the day the calculation is made. -/
def scheduleApplies (accruesOn : Day) : Bool := decide (accruesOn < date 1982 1 1)

/-! ### § 44-13: no extensions; no officers in arrears -/

/-- § 44-13: no officer may "extend the time for the payment", "remit, discount
or compromise any taxes legally due". -/
def extensionAllowed (_byWhom : String) : Bool := false

/-- § 44-13: no person may be elected mayor or council member, or "hold any
position, office or employment" with the city, "who is in arrears, or due and
owing to the city any sum of money for taxes or otherwise". -/
def mayHoldCityPosition (owesCity : Cents) : Bool := owesCity == 0

/-! ### §§ 44-15, 44-16: partial payments -/

/-- § 44-15(a): partial payment on a homestead or veteran's property when "(1)
The taxpayer claims a partial homestead or veteran's exemption after the
assessment roll has been approved; and (2)" a proper claim document is furnished. -/
def mayAcceptHomesteadPartial (claimedAfterRoll documented : Bool) : Bool :=
  claimedAfterRoll && documented

/-- § 44-16: "each partial payment shall be credited against the oldest
delinquent tax year or years". Amounts due by year, oldest first; what is left
due after a payment. -/
def applyOldestFirst : Cents → List Cents → List Cents
  | _, [] => []
  | pay, d :: ds => if pay ≤ d then (d - pay) :: ds else 0 :: applyOldestFirst (pay - d) ds

/-! ### §§ 44-17, 44-18: judgments and struck-off property -/

/-- § 44-17: a tax judgment may be assigned to a payer of "all taxes, penalties,
interest and costs", but "not ... except by consent of the delinquent taxpayer". -/
def mayAssignJudgment (paid due : Cents) (taxpayerConsents : Bool) : Bool :=
  decide (due ≤ paid) && taxpayerConsents

/-- § 44-18(a): a buyer of property struck off to the city must "first pay ...
the entire amount of taxes, penalties, interest and costs". -/
def mayBuyStruckOff (paid due : Cents) : Bool := due ≤ paid

/-! ### § 44-19: refunds -/

/-- A refund claim. -/
structure RefundClaim where
  amount : Cents
  paidOn : Day
  receivedOn : Day
  /-- (b) an affidavit with "a valid tax receipt or other acceptable proof" -/
  affidavitWithProof : Bool
  /-- (a) the treasurer "determines that the payment was erroneous or excessive" -/
  treasurerFinds : Bool
  /-- (c) delinquent in any tax or "otherwise owes any sum of money" -/
  owesCity : Bool
  /-- (d) approved in writing by the legal department -/
  legalApproved : Bool
  /-- (e) council's determination and approval -/
  councilApproved : Bool

/-- § 44-19(f): "within three years after the date of the payment". **A
choice:** the same calendar date three years on. Unlike `Common.plusYears`, a 29 February
payment runs to 1 March, not 28 February. -/
def withinThreeYears (paid received : Day) : Bool :=
  decide (received ≤ anniversary paid 3)

/-- § 44-19(a)–(f), (g). (e): "If the amount of the refund exceeds $500.00",
council must also approve. -/
def refundAllowed (c : RefundClaim) : Bool :=
  withinThreeYears c.paidOn c.receivedOn && c.affidavitWithProof && c.treasurerFinds &&
  !c.owesCity && c.legalApproved && (decide (c.amount ≤ dollars 500) || c.councilApproved)

/-! ### §§ 44-24 to 44-28: the five percent revenue limit -/

/-- § 44-25: without a two-thirds ordinance, council may not levy "at a rate
expected to increase the city's ad valorem property tax revenues ... in an amount
greater than five percent more than" the preceding year's; § 44-28 leaves out
revenue from property annexed that year. Cents. -/
def exceedsLimit (prevRevenue expectedRevenue annexedRevenue : Cents) : Bool :=
  100 * (expectedRevenue - annexedRevenue) > 105 * prevRevenue

/-- § 44-26: the controller verifies "whether the ... rate proposed is expected to
produce ... no more than five percent more than the ... revenues collected" the
year before. **A choice:** annexed property is counted, since § 44-28 excludes
it only from "the calculation described in section 44-25". The other reading,
that the controller verifies that same calculation and so leaves annexed property
out too, is open (`CaseLaw.verificationAnnexed`). -/
def withinLimit (prevRevenue expectedRevenue : Cents) : Bool :=
  100 * expectedRevenue ≤ 105 * prevRevenue

/-- § 44-25: "two-thirds of the full city council": votes needed of `n` members. -/
def twoThirdsOfFull (n : Nat) : Nat := (2 * n + 2) / 3

/-- § 44-27(2): the hearing is held "not earlier than seven days before the date
of passage". -/
def hearingTimely (daysBeforePassage : Nat) : Bool := daysBeforePassage ≤ 7

/-- § 44-27(1): "Have published in the major Houston newspaper an analysis of
anticipated increased revenues in any form required by the Texas Tax Code, if
applicable". **A choice:** "if applicable", set off by a comma, is read to reach
the whole publication step, so none is needed where it does not apply
(`applicable`). Read to reach only the form, the analysis would always be
required (`CaseLaw.analysisIfApplicable`). -/
def analysisOk (applicable published : Bool) : Bool := !applicable || published

/-- May council levy at this rate with these votes of `n` members? Within
§ 44-25's limit, or by two-thirds after both steps of § 44-27. -/
def mayLevy (prev expected annexed : Cents) (votes n : Nat) (hearingDaysBefore : Nat)
    (analysisApplicable analysisPublished : Bool) : Bool :=
  !exceedsLimit prev expected annexed ||
    (decide (twoThirdsOfFull n ≤ votes) && analysisOk analysisApplicable analysisPublished &&
      hearingTimely hearingDaysBefore)

/-! ### § 44-29: significant historic structures -/

/-- § 44-29(g): what a structure must not have been "acquired or improved in whole
or in part by". -/
inductive Assistance where
  /-- "a city funded economic development grant or loan" -/
  | cityGrantOrLoan
  /-- "tax increment reinvestment zone financing or funding" -/
  | reinvestmentZone
  /-- "tax abatement agreement" -/
  | taxAbatement
  /-- "as the subrecipient of a federally funded economic development grant or
  loan agreement" -/
  | federalSubrecipient
  deriving DecidableEq, Repr

/-- § 44-29(a): at least 50 years old; a residence only if built and used for
non-residential purposes and now with "more than four residential units"; a
protected landmark; and a state, national or survey listing. (g): not if
acquired or improved with any `Assistance`. -/
def significantHistoric (age : Nat) (residence originallyNonRes : Bool) (units : Nat)
    (protectedLandmark listed : Bool) (assisted : Option Assistance) : Bool :=
  decide (50 ≤ age) && (!residence || (originallyNonRes && decide (4 < units))) &&
  protectedLandmark && listed && assisted.isNone

/-- § 44-29(b): "a 75 percent approval of the members of the Houston
Archeological and Historical Commission present". -/
def hahcApproves (yes present : Nat) : Bool := 3 * present ≤ 4 * yes

/-- § 44-29(c): "Under no circumstances may the exemption for any one structure
result in a tax reduction of greater than $30,000.00 for any tax year", unless
council exempts the property from the limit. Cents. -/
def reduction44_29 (fullTax : Cents) (councilLifted : Bool) : Cents :=
  if councilLifted then fullTax else min fullTax (dollars 30_000)

/-- § 44-29(e): the director "shall give a 90-day notice ... prior to any
revocation". -/
def revocationNoticeOk (daysNotice : Nat) : Bool := 90 ≤ daysNotice

/-- § 44-29(f), literally: "the amount of the tax payable for the preceding
fifteen years had the property not been granted tax relief" — the full tax of
the last fifteen years (newest first). Nothing if force majeure extinguishes the
obligation (`forceMajeure`). -/
def recapture44_29Literal (fullTaxNewestFirst : List Cents) (byForceMajeure : Bool := false) :
    Cents :=
  if byForceMajeure then 0 else (fullTaxNewestFirst.take 15).sum

/-- Read as the relief actually given in those fifteen years. -/
def recapture44_29Relief (reliefNewestFirst : List Cents) (byForceMajeure : Bool := false) :
    Cents :=
  if byForceMajeure then 0 else (reliefNewestFirst.take 15).sum

/-- Tax Code § 11.37(a), which § 44-30 adopts: a licensed child-care facility whose
owner or operator participates in the Texas Rising Star Program for it, and at
which "at least 20 percent of the total number of children enrolled" receive
subsidized child-care services. -/
def qualifyingChildCare (licensed risingStar : Bool) (enrolled subsidized : Nat) : Bool :=
  licensed && risingStar && decide (20 * enrolled ≤ 100 * subsidized)

/-- § 44-30: "qualifying child-care facilities", "100 percent of the appraised
value ... for the tax year 2024 and for each year thereafter". Percent. -/
def childCarePercent (year : Nat) (qualifying : Bool) : Nat :=
  if qualifying && decide (2024 ≤ year) then 100 else 0

/-! ## 2. Article II, Division 2: coin-operated machines -/

/-- § 44-82: the kinds of machine. -/
inductive Kind where
  | merchandise | music | skillOrPleasure | service
  deriving DecidableEq, Repr

/-- § 44-82: a machine that affords games is skill or pleasure even if it also
vends or plays music ("Every machine ... which dispenses or vends merchandise
... or plays music in connection with or in addition to such games ... shall be
considered a skill or pleasure coin-operated machine"); one that does anything
other than merchandise, music or service "exclusively" is too. -/
def classify (games merch music service : Bool) : Kind :=
  if games then .skillOrPleasure
  else if merch && !music && !service then .merchandise
  else if music && !merch && !service then .music
  else if service && !merch && !music then .service
  else .skillOrPleasure

/-- A machine, for §§ 44-83 and 44-90. -/
structure Machine where
  kind : Kind
  /-- gas meter or cigarette vending machine already under another tax -/
  otherTaxed : Bool
  childrenOnly : Bool
  /-- remanufactured not to accept coins -/
  noCoins : Bool
  feeOperated : Bool
  /-- "operated solely in a private residence" -/
  privateResidence : Bool
  commercialDisplay : Bool
  /-- "available to the general public" -/
  availableToPublic : Bool
  deriving DecidableEq, Repr

/-- § 44-90(a)–(c): exempt machines. -/
def exempt44_90 (m : Machine) : Bool :=
  m.kind == .service || m.kind == .merchandise || m.otherTaxed || m.childrenOnly ||
  (m.noCoins && !m.feeOperated) || (m.privateResidence && !m.availableToPublic)

/-- § 44-83(a), (b): the tax is due on a machine "exhibited or displayed for
commercial use within the city", unless exempt. -/
def taxable (m : Machine) : Bool := m.commercialDisplay && !exempt44_90 m

/-- § 44-83(b): first displayed in quarter `q` (1–4), the tax is the annual tax
times (5 − q)/4, "rounded to the next higher full cent". Cents. -/
def prorated (annual : Cents) (q : Nat) : Cents := (annual * (5 - q) + 3) / 4

/-- § 44-83(a): the annual tax is "one-fourth of the current state occupation
tax". **A choice:** rounded up to the cent, as (b) rounds. -/
def annualTax (stateTax : Cents) : Cents := (stateTax + 3) / 4

/-- What § 44-83(a) and § 44-85(b) cite, and what is there. -/
def machineRefs : List (String × String × String) :=
  [ ("44-83(a) exemptions", "44-89", "Offense by property owner; notice"),
    ("44-85(b) game room permit", "Art. II", "no permit is issued in Article II") ]

/-- § 44-85(b): renewal is paid "During the period commencing on October 1 and
ending on December 31". Month 1–12. -/
def renewalMonth (month : Nat) : Bool := 10 ≤ month && month ≤ 12

/-- § 44-85(b): "no more than five decals may be issued for" random generator
machines "at one location unless" the place "meets the requirements of this
article and has a game room permit". May one more be issued where `atLocation`
already are? -/
def decalsAllowed (atLocation : Nat) (meetsRequirements gameRoomPermit : Bool) : Bool :=
  (meetsRequirements && gameRoomPermit) || atLocation + 1 ≤ 5

/-- § 44-85(d): unlawful to display "for commercial use any coin-operated machine
which" has no properly attached "decal evidencing payment of the applicable
occupation tax", is elsewhere than its listed location, or bears another
machine's decal. **A choice:** a machine on which no tax is due (`taxDue`, see
`taxable`) has no "applicable" tax, so lacking a decal is not unlawful. -/
def displayUnlawful (commercialUse taxDue decalProper atListedLocation decalMatches : Bool) : Bool :=
  commercialUse && ((taxDue && !decalProper) || !atListedLocation || !decalMatches)

/-- § 44-85(e): the owner "shall forfeit to the city as a penalty the sum of
$100", per machine. Cents. -/
def civilPenalty (machines : Nat) : Cents := dollars 100 * machines

/-- § 44-86(1): a hearing request "must be in writing and delivered ... within
ten days of the sealing". -/
def hearingRequestTimely (daysAfterSealing : Nat) : Bool := daysAfterSealing ≤ 10

/-- § 44-86: the seal is removed on proof of the tax, the § 44-85 penalty and the
release fee (the Occupations Code § 2153.453 maximum, an input). -/
def releaseCost (tax penalty releaseFee : Cents) : Cents := tax + penalty + releaseFee

/-- §§ 44-87, 44-88: removing a sealed machine, breaking a seal, or displaying or
removing a machine whose seal is broken: "a fine of not less than $100.00 nor
more than $500.00". -/
def sealFineRange : Cents × Cents := (dollars 100, dollars 500)

/-- § 44-89(a), (c): a property owner offends by "knowingly" permitting
noncomplying machines; knowledge "is presumed" after written notice by a law
enforcement officer. -/
def ownerKnowledge (actualKnowledge writtenNotice : Bool) : Bool := actualKnowledge || writtenNotice

/-! ## 3. Article III: hotel occupancy tax -/

/-- § 44-101 "Occupancy" covers use of a room "if the room is one ordinarily used
for sleeping" and "for a period of less than 30 days" ("Consideration" too is the
cost of such a room only, without food or unrelated personal services); a
"Hotel" excludes hospitals, sanitariums, nursing homes, boarding homes and
lodging facilities. § 44-102: "a tax ... where such cost of occupancy is at the
rate of $2.00 or more per day, such tax to be equal to seven percent of the
consideration". Cents. -/
def hotelTax (isHotel sleepingRoom : Bool) (stayDays : Nat) (ratePerDay consideration : Cents) :
    Cents :=
  if isHotel && sleepingRoom && stayDays < 30 && 2_00 ≤ ratePerDay then consideration * 7 / 100
  else 0

/-- § 44-103: "Every person owning, operating, managing or controlling any hotel
shall collect the tax imposed by section 44-102". -/
def mustCollect (ownsOperatesManagesOrControls : Bool) (tax : Cents) : Bool :=
  ownsOperatesManagesOrControls && 0 < tax

/-- § 44-104: the report is filed "On the last day of the month following each
quarterly period": the month (1–12) in which the quarter's report is due. -/
def reportMonth (quarter : Nat) : Nat := if quarter = 4 then 1 else 3 * quarter + 1

/-- § 44-103.1(c): records kept "for a minimum of four years from the date of
transaction". -/
def recordsYears : Nat := 4

/-- § 44-106(a): one "who fails to file a report ... or fails to pay ... when said
report or payment is due" is liable for "interest on the principal amount due at
the rate of ten percent per annum, and a civil penalty equal to 15 percent of the
total amount of the tax owed". Cents; days the payment is late, and whether the
report was. (Interest, penalty). **A choice:** "the total amount of the tax
owed" is the whole tax for the period, so a late report draws the penalty even
when the tax was paid on time. -/
def latePenalty (tax : Cents) (daysLate : Nat) (reportLate : Bool := false) : Cents × Cents :=
  (tax * 10 * daysLate / (100 * 365),
   if 0 < daysLate || reportLate then tax * 15 / 100 else 0)

/-- § 44-106(b): a fine "not less than $100.00 nor more than $500.00", each day a
separate offense (§ 1-6(a)'s per-day count, `perDay`). Cents over `days`. -/
def recordsFineRange (days : Nat) : Cents × Cents := (perDay (dollars 100) days, perDay (dollars 500) days)

/-- § 44-107: "at least one percent of the cost of occupancy" is reserved for
advertising and solicitation: the least whole cents that is at least one
percent. -/
def earmark (consideration : Cents) : Cents := (consideration + 99) / 100

/-- One percent of $1.99 is 1.99 cents: one cent would be less than the floor. -/
example : earmark 199 = 2 ∧ earmark 200 = 2 ∧ earmark 201 = 3 := by decide

/-! ## 4. Statements and proofs -/

/-- With no ordinance passed in 2025, the 2024 rate stays in force. -/
example : rateInForce (fun y => if y = 2024 then some 51 else none) 2025 = some 51 := by decide

/-- §§ 44-4(b) and 44-22(a) give the same 30 percent for 1987. -/
theorem homestead_1987_agrees : homesteadPercent44_22 1987 = some (homesteadPercent 1987) := by
  decide

/-- From 1988 on the percentage is 20, every year. -/
theorem homestead_20_after_1988 (y : Nat) (h : 1988 ≤ y) : homesteadPercent y = 20 := by
  unfold homesteadPercent
  split
  · omega
  · split
    · omega
    · rfl

/-- A $20,000 home gets the $5,000 floor; a $300,000 home, $60,000. -/
example : homesteadExemption 2026 (dollars 20_000) = dollars 5_000 ∧
    homesteadExemption 2026 (dollars 300_000) = dollars 60_000 := by decide

/-- The over-65 exemption is $260,000 from 2022. -/
example : over65Exemption 2026 = some (dollars 260_000) ∧ over65Exemption 2021 = none := by decide

/-- For a single-family home outside a qualifying tract, rules (h)(1) and
(h)(2)a. give the same formula; the 100 percent line matters only for other
property or a qualifying tract. -/
theorem single_family_same_formula (b e a c : Cents) :
    historicExemption b e a c true false = min e c := by
  unfold historicExemption; split <;> simp

/-- Spending 24 percent of base value is not enough; 25 is. -/
example : historicEligible (dollars 100_000) (dollars 24_000) (date 2025 6 1) (date 2026 6 1) true false
      = false ∧
    historicEligible (dollars 100_000) (dollars 25_000) (date 2025 6 1) (date 2026 6 1) true false
      = true := by decide

/-- Work five years and a day before the application is too old; and a site
whose exemption was revoked may not requalify. -/
example : historicEligible (dollars 100_000) (dollars 25_000) (date 2021 6 1) (date 2026 6 1) true false
      = true ∧
    historicEligible (dollars 100_000) (dollars 25_000) (date 2021 5 31) (date 2026 6 1) true false
      = false ∧
    historicEligible (dollars 100_000) (dollars 25_000) (date 2025 6 1) (date 2026 6 1) true true
      = false := by decide

/-- A hurricane the owner could not prevent extinguishes the recapture. -/
example : recapture44_5 [dollars 10_000, dollars 10_000] (forceMajeure true true) = 0 ∧
    recapture44_29Literal [dollars 10_000] (forceMajeure true true) = 0 ∧
    recapture44_29Relief [dollars 10_000] (forceMajeure true false) = dollars 10_000 := by decide

/-- A state-owned contributing structure that is not a landmark is within (m). -/
example : publicStructureExempt false true true = true ∧
    publicStructureExempt true false false = false := by decide

/-- A commercial landmark spending 150 percent of base value is exempt on its
full assessed value up to the cap. -/
example : historicExemption (dollars 100_000) (dollars 150_000) (dollars 120_000) (dollars 110_000)
    false false = dollars 110_000 := by decide

/-- A tract with 21 percent poverty qualifies; one at 85 percent of area income does not. -/
example : qualifyingTract 21 90 100 = true ∧ qualifyingTract 10 85 100 = false := by decide

/-- § 44-11 prices no penalty or interest accruing on or after January 1, 1982;
it still prices what accrued in 1981. -/
theorem penalty_schedule_is_dead :
    scheduleApplies (date 1982 1 1) = false ∧ scheduleApplies (date 2026 12 11) = false ∧
    scheduleApplies (date 1981 12 31) = true := by decide

/-- The penalty schedule never goes down month to month. -/
theorem penalty_monotone (m : Nat) : penaltyPct m ≤ penaltyPct (m + 1) := by
  unfold penaltyPct
  split <;> split <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;> omega

/-- January 2 percent, May 9, June on 10. -/
example : [1, 2, 3, 4, 5, 6, 12].map penaltyPct = [2, 4, 6, 8, 9, 10, 10] := by decide

/-- No officer may grant an extension, whoever asks. -/
theorem no_extension (s : String) : extensionAllowed s = false := rfl

/-- Owing the city a dollar bars a person from city employment. -/
example : mayHoldCityPosition 1_00 = false ∧ mayHoldCityPosition 0 = true := by decide

/-- § 44-16 applies every cent: what is left due is the old total less the
payment (or nothing). -/
theorem oldest_first_conserves (pay : Cents) (ds : List Cents) :
    (applyOldestFirst pay ds).sum = ds.sum - pay := by
  induction ds generalizing pay with
  | nil => simp [applyOldestFirst]
  | cons d ds ih =>
    simp only [applyOldestFirst]
    split
    · simp; (try unfold Cents at *); omega
    · simp [ih]; (try unfold Cents at *); omega

/-- $300 against three years owing $200 each clears the oldest and half the next. -/
example : applyOldestFirst 300_00 [200_00, 200_00, 200_00] = [0, 100_00, 200_00] := by decide

/-- A judgment cannot be assigned without the taxpayer's consent, whatever is paid. -/
theorem assignment_needs_consent (p d : Cents) : mayAssignJudgment p d false = false := by
  simp [mayAssignJudgment]

/-- A $600 refund approved by the legal department but not council is refused;
$500, allowed. Filed three years and a day after payment, refused. -/
example :
    let c : RefundClaim := ⟨600_00, date 2024 3 1, date 2025 3 1, true, true, false, true, false⟩
    refundAllowed c = false ∧ refundAllowed { c with amount := 500_00 } = true ∧
    refundAllowed { c with amount := 500_00, receivedOn := date 2027 3 2 } = false := by decide

/-- With no annexed revenue, § 44-26's verification is the exact complement of
§ 44-25's limit. -/
theorem verification_is_complement (p e : Cents) :
    withinLimit p e = !exceedsLimit p e 0 := by
  rw [Bool.eq_iff_iff]
  simp only [withinLimit, exceedsLimit, Bool.not_eq_true', decide_eq_true_eq, decide_eq_false_iff_not]
  (try unfold Cents at *); omega

/-- A passing verification means the rate is within the limit, whatever was
annexed. -/
theorem verified_within_limit (p e a : Cents) (h : withinLimit p e = true) :
    exceedsLimit p e a = false := by
  simp only [withinLimit, exceedsLimit, decide_eq_true_eq, decide_eq_false_iff_not] at *
  (try unfold Cents at *); omega

/-- **Finding.** $1,000 last year, $1,100 expected, $60 of it from annexed
property: within § 44-25's limit, but not "no more than five percent more" as
§ 44-26 asks. -/
theorem verification_can_disagree_with_limit :
    exceedsLimit (dollars 1_000) (dollars 1_100) (dollars 60) = false ∧
    withinLimit (dollars 1_000) (dollars 1_100) = false := by decide

/-- Revenue of $1,000 last year: $1,050 is within the limit, $1,051 is not; $60 of
newly annexed revenue brings $1,100 back within it. -/
example : exceedsLimit (dollars 1_000) (dollars 1_050) 0 = false ∧
    exceedsLimit (dollars 1_000) (dollars 1_051) 0 = true ∧
    exceedsLimit (dollars 1_000) (dollars 1_100) (dollars 60) = false := by decide

/-- Two-thirds of seventeen is twelve votes; of sixteen, eleven. -/
example : twoThirdsOfFull 17 = 12 ∧ twoThirdsOfFull 16 = 11 := by decide

/-- A 7 percent increase with 11 of 17 votes cannot pass; with 12 and a hearing
three days before, it can; with the hearing ten days before, or a required
newspaper analysis unpublished, it cannot. -/
example : mayLevy (dollars 1_000) (dollars 1_070) 0 11 17 3 true true = false ∧
    mayLevy (dollars 1_000) (dollars 1_070) 0 12 17 3 true true = true ∧
    mayLevy (dollars 1_000) (dollars 1_070) 0 12 17 10 true true = false ∧
    mayLevy (dollars 1_000) (dollars 1_070) 0 12 17 3 true false = false ∧
    mayLevy (dollars 1_000) (dollars 1_070) 0 12 17 3 false false = true := by decide

/-- A 60-year-old former warehouse with 20 apartments qualifies; with four units, not. -/
example : significantHistoric 60 true true 20 true true none = true ∧
    significantHistoric 60 true true 4 true true none = false ∧
    significantHistoric 60 true true 20 true true (some .taxAbatement) = false ∧
    significantHistoric 60 true true 20 true true (some .reinvestmentZone) = false := by decide

/-- Six of eight present is 75 percent; five of eight is not. -/
example : hahcApproves 6 8 = true ∧ hahcApproves 5 8 = false := by decide

/-- The yearly reduction is capped at $30,000 unless council lifts it. -/
example : reduction44_29 (dollars 45_000) false = dollars 30_000 ∧
    reduction44_29 (dollars 45_000) true = dollars 45_000 := by decide

/-- Two years of relief at $10,000 on a structure taxed $10,000 a year for
fifteen years: the literal recapture is $150,000, seven and a half times the
$20,000 relief, which is what the relief reading and § 44-5(k) would take. -/
theorem recapture_29_can_exceed_relief :
    recapture44_29Literal (List.replicate 15 (dollars 10_000)) = dollars 150_000 ∧
    recapture44_29Relief ([dollars 10_000, dollars 10_000] ++ List.replicate 13 0) = dollars 20_000 ∧
    recapture44_5 [dollars 10_000, dollars 10_000] = dollars 20_000 := by decide

/-- Two lists of yearly amounts, the first at most the second year by year. -/
inductive YearByYearLe : List Cents → List Cents → Prop
  | nil : YearByYearLe [] []
  | cons {x y : Cents} {xs ys : List Cents} : x ≤ y → YearByYearLe xs ys → YearByYearLe (x :: xs) (y :: ys)

/-- Year by year, relief never above tax: the taken sums keep that order. -/
theorem take_sum_le (r t : List Cents) (h : YearByYearLe r t) (n : Nat) :
    (r.take n).sum ≤ (t.take n).sum := by
  induction h generalizing n with
  | nil => simp
  | cons hxy _ ih =>
    cases n with
    | zero => simp
    | succ n => simp only [List.take_succ_cons, List.sum_cons]; have := ih n; (try unfold Cents at *); omega

/-- The relief reading never exceeds the literal one when each year's relief is
at most that year's tax. -/
theorem relief_le_literal (r t : List Cents) (h : YearByYearLe r t) (fm : Bool) :
    recapture44_29Relief r fm ≤ recapture44_29Literal t fm := by
  cases fm
  · exact take_sum_le r t h 15
  · exact Nat.le_refl 0

/-- Qualifying child-care facilities are fully exempt from 2024; a licensed one
not in Texas Rising Star, or with under 20 percent subsidized, is not. -/
example : childCarePercent 2024 true = 100 ∧ childCarePercent 2023 true = 0 ∧
    childCarePercent 2026 (qualifyingChildCare true false 50 20) = 0 ∧
    childCarePercent 2026 (qualifyingChildCare true true 50 9) = 0 ∧
    childCarePercent 2026 (qualifyingChildCare true true 50 10) = 100 := by decide

/-- A pinball machine that also plays music is skill or pleasure, so taxed; a
candy machine is merchandise, so exempt. -/
example : classify true false true false = .skillOrPleasure ∧
    classify false true false false = .merchandise := by decide

/-- A jukebox in a bar is taxable; the same jukebox in a private home is not,
unless it is available to the public there. -/
example :
    let j : Machine := ⟨.music, false, false, false, false, false, true, true⟩
    taxable j = true ∧
      taxable { j with privateResidence := true, availableToPublic := false } = false ∧
      taxable { j with privateResidence := true } = true := by decide

/-- The prorated tax never exceeds the annual tax, and the first quarter pays it all. -/
theorem proration_le_annual (a : Cents) (q : Nat) (hq : 1 ≤ q) : prorated a q ≤ a ∧ prorated a 1 = a := by
  constructor
  · unfold prorated
    have : a * (5 - q) ≤ a * 4 := Nat.mul_le_mul_left a (by omega)
    (try unfold Cents at *); omega
  · unfold prorated; (try unfold Cents at *); omega

/-- A machine first displayed in August on a $15.01 annual tax: half, $7.51 (rounded up). -/
example : prorated 15_01 3 = 7_51 := by decide

/-- The two broken machine references. -/
theorem machine_cross_references_broken :
    machineRefs.map (·.2.1) = ["44-89", "Art. II"] := rfl

/-- A sixth random generator machine at one location needs a game room permit and
premises that meet the article's requirements. -/
example : decalsAllowed 5 true false = false ∧ decalsAllowed 4 false false = true ∧
    decalsAllowed 5 true true = true ∧ decalsAllowed 5 false true = false := by decide

/-- A taxed machine without a decal is unlawfully displayed; one on which no tax
is due, or one not displayed for commercial use, is not. -/
example : displayUnlawful true true false true true = true ∧
    displayUnlawful true false false true true = false ∧
    displayUnlawful false true false true true = false := by decide

/-- Three untaxed machines: $300 forfeited. -/
example : civilPenalty 3 = dollars 300 := by decide

/-- A hearing asked for on day 11 after sealing is waived. -/
example : hearingRequestTimely 11 = false := by decide

/-- A $150 night for 3 nights: $31.50 tax; a 30-night stay, none; a $1.99 room,
none; a ballroom let for a day, none. -/
example : hotelTax true true 3 150_00 450_00 = 31_50 ∧ hotelTax true true 30 150_00 4_500_00 = 0 ∧
    hotelTax true true 1 1_99 1_99 = 0 ∧ hotelTax true false 1 500_00 500_00 = 0 := by decide

/-- Reports are due in April, July, October and January. -/
example : [1, 2, 3, 4].map reportMonth = [4, 7, 10, 1] := by decide

/-- $10,000 of tax a year late: $1,000 interest and $1,500 penalty. Paid and
reported on time: neither. Paid on time, reported late: the penalty. -/
example : latePenalty 10_000_00 365 = (1_000_00, 1_500_00) ∧ latePenalty 10_000_00 0 = (0, 0) ∧
    latePenalty 10_000_00 0 true = (0, 1_500_00) := by decide

/-- The penalty is the same 15 percent one day late as a year late. -/
theorem penalty_is_flat (t : Cents) : (latePenalty t 1).2 = (latePenalty t 365).2 := rfl

/-- The earmark of at least one percent never exceeds the seven percent tax on a
taxable stay whose consideration is 15 cents or more. -/
theorem earmark_within_tax (r c : Cents) (s : Nat) (hs : s < 30) (hr : 2_00 ≤ r) (hc : 15 ≤ c) :
    earmark c ≤ hotelTax true true s r c := by
  simp only [earmark, hotelTax, hs, hr, decide_true, Bool.and_self, ↓reduceIte]
  by_cases h : c ≤ 16
  · have : c = 15 ∨ c = 16 := by (try unfold Cents at *); omega
    rcases this with rfl | rfl <;> decide
  · exact Nat.div_le_div_right (by (try unfold Cents at *); omega)

/-! ### Questions for case law -/

namespace CaseLaw

def recapture29 : OpenQuestion where
  sections := [(.TX, "11.13")]
  question := "Houston Code § 44-29(f): is the recaptured 'tax payable for the preceding \
    fifteen years had the property not been granted tax relief' the full tax of those \
    years, or only the tax relieved?"
  assumed := "Both readings are modelled (`recapture44_29Literal`, `recapture44_29Relief`)."

def homesteadFloor : OpenQuestion where
  sections := [(.TX, "11.13")]
  question := "Houston Code § 44-4(b): does the $5,000 floor of Tax Code § 11.13(n) apply \
    to the city's 20 percent homestead exemption by way of 'administered in a manner \
    consistent with' the Property Tax Code?"
  assumed := "Yes (`homesteadExemption`)."

def verificationAnnexed : OpenQuestion where
  sections := [(.TX, "26.05")]
  question := "Houston Code §§ 44-26, 44-28: does the controller's verification leave out \
    revenue from annexed property, as § 44-28 does for 'the calculation described in section \
    44-25'?"
  assumed := "No: § 44-28 names only § 44-25 (`withinLimit`)."

def analysisIfApplicable : OpenQuestion where
  sections := [(.TX, "26.06")]
  question := "Houston Code § 44-27(1): does 'if applicable' excuse the newspaper analysis \
    altogether, or only the form 'required by the Texas Tax Code'?"
  assumed := "The whole step: no analysis is needed where it does not apply (`analysisOk`)."

def exemptMachineDecal : OpenQuestion where
  sections := [(.OC, "2153.453")]
  question := "Houston Code § 44-85(d)(1): is it unlawful to display for commercial use a \
    machine exempt from the tax that has no decal?"
  assumed := "No: it has no 'applicable occupation tax' (`displayUnlawful`)."

def lateReportPenalty : OpenQuestion where
  sections := [(.TX, "351.004")]
  question := "Houston Code § 44-106(a): does one who paid the hotel tax when due but filed \
    the report late owe the penalty of 15 percent of 'the total amount of the tax owed'?"
  assumed := "Yes: the tax owed is the whole tax for the period (`latePenalty`)."

theorem recapture29_settled : Settled recapture29 := sorry
theorem homesteadFloor_settled : Settled homesteadFloor := sorry
theorem verificationAnnexed_settled : Settled verificationAnnexed := sorry
theorem analysisIfApplicable_settled : Settled analysisIfApplicable := sorry
theorem exemptMachineDecal_settled : Settled exemptMachineDecal := sorry
theorem lateReportPenalty_settled : Settled lateReportPenalty := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch44Taxation
