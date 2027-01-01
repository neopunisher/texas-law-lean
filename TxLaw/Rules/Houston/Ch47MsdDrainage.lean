import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 47, Articles XIII and XIV: municipal setting designations; the drainage utility

Written from the printed code (Supplement No. 92), Article XIII (§§ 47-761 to
47-800, municipal setting designations for contaminated groundwater) and
Article XIV (§§ 47-801 to 47-880, the municipal drainage utility), in three
passes:

1. **Types** – days, feet, square feet, dollars in cents.
2. **The text, clause by clause** – the public meeting and its notice
   (§ 47-764), the council committee's bars and the ordinance's depth limit
   (§ 47-765), reapplication (§ 47-766), deadlines after adoption (§ 47-768),
   offenses (§ 47-770); the drainage charge, its exemptions and rate freeze
   (§§ 47-802, 47-822, 47-823), verification, appeal and record review
   (§§ 47-824 to 47-826), billing (§§ 47-841 to 47-843), the W.A.T.E.R. Fund
   transfer (§ 47-844), and the oversight committee (§ 47-861).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **"And" joining four offenses.** § 47-770(a): "A person commits an offense if
  the person: (1) Uses designated groundwater ...; (2) Fails to provide ... the
  ... certificate ...; (3) Fails to provide ... the certificate of completion
  ...; and (4) Fails to notify". Read literally, (a) is broken only by a person
  doing all four (`offense_conjunctive_reading`). § 1-2 lets "and" be read
  "or" "if the sense requires it", and the list reading is used. § 47-770(b)
  also makes each violation of a requirement of the article (as § 47-768(c),
  (e)) a misdemeanor.
* **"Benefitted" defined in the wrong section.** § 47-824(a)(2) reviews "Whether
  the property is benefitted as defined in section 47-801"; § 47-801 is the
  council's findings; "Benefitted property" is defined in § 47-802
  (`benefitted_reference`).
* **Courthouses in both example lists.** § 47-802 makes county-exempt property
  include "courthouses, emergency management facilities, jails, libraries,
  ..."; the next sentence excludes property of self-sufficient county-wide
  entities "including, but not limited to, courthouses, emergency management
  facilities, jails, libraries, ..." (the list repeated); a third sentence
  repeats the exclusion with the Port of Houston Authority and Astrodome as
  examples (`courthouse_both_lists`). Not a contradiction: the test in both
  sentences is who owns and funds the property (general county tax revenue,
  or a self-sufficient fee-funded entity), so a courthouse falls on one side
  or the other by its funding (`county_exempt_by_funding`). The repeated list
  is surplus drafting. A last sentence deems public-purpose property of the
  Flood Control District, the Hospital District and toll road authorities
  county-exempt, whatever funds them.
* **Calendar days, then business days.** § 47-825(c): appeal "no later than 15
  days" after the notice; § 47-826(a): record review "no later than 15 business
  days". The same number counts differently (`appeal_units_differ`).
* **Two sections numbered 47-826.** § 47-826 "Record review", then "Secs.
  47-826—47-840. Reserved" (`duplicate_826`).
* **The rate freeze has run.** § 47-823: no increase "for a minimum of ten years
  from April 6, 2011"; after April 6, 2021 the remaining limit is the two-thirds
  vote (`rate_freeze_over`).

Choices, each marked "**A choice:**" where made.

Not modelled: definitions and findings (§§ 47-761, 47-801, 47-802 beyond what
rules use), application contents (§ 47-762), staff review (§ 47-763), the
effect of an ordinance (§ 47-767), director's powers (§§ 47-769, 47-805),
creation and assets of the utility (§§ 47-803, 47-804), no-liability clause
(§ 47-862), the dedicated fund (§ 47-821) and late charges (§ 47-842). A
reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch47MsdDrainage

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections: municipal setting designation eligibility and
certification (Health and Safety Code), the Municipal Drainage Utility Systems
Act, and the exemptions the city borrows. -/
def cites : List (Code × String) :=
  [(.HS, "361.803"), (.HS, "361.807"), (.HS, "361.808"), (.LG, "552.045"), (.LG, "552.049"),
   (.TX, "11.20"), (.ED, "61.003"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["47-764", "47-765", "47-766", "47-768", "47-770", "47-802", "47-822", "47-823", "47-824",
   "47-825", "47-826", "47-841", "47-843", "47-844", "47-861"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Municipal setting designations -/

/-- § 47-764(a): the public meeting "within 60 days after the application is
deemed complete"; (b)(2)–(4) published, mailed and displayed "at least 30 days
before". Days. -/
def meetingTimely (daysAfterComplete : Nat) : Bool := daysAfterComplete ≤ 60
def noticeTimely (daysBeforeMeeting : Nat) : Bool := 30 ≤ daysBeforeMeeting

/-- § 47-764(b)(3): who gets mailed notice, by distance from the boundary (feet):
owners within 2,500 feet; registered wells within five miles; municipalities
with limits within one-half mile, or with supply wells within five miles;
registered civic groups within one-half mile. -/
inductive Recipient where
  | owner | wellOwner | municipalityLimits | municipalitySupplyWell | civicGroup
  deriving DecidableEq, Repr

def mileFt : Nat := 5_280

def noticeRadiusFt : Recipient → Nat
  | .owner => 2_500
  | .wellOwner => 5 * mileFt
  | .municipalityLimits => mileFt / 2
  | .municipalitySupplyWell => 5 * mileFt
  | .civicGroup => mileFt / 2

def getsNotice (r : Recipient) (distanceFt : Nat) : Bool := distanceFt ≤ noticeRadiusFt r

/-- § 47-765(b): no further action if not eligible under HS § 361.803, adverse to
the city's water needs, or no public water system serving the property and
"property within one half mile". -/
def committeeMayProceed (eligible adverseToWater publicSupply : Bool) : Bool :=
  eligible && !adverseToWater && publicSupply

/-- § 47-765(c)(3): the designated groundwater's maximum depth "shall not exceed
200 feet below ground surface unless the applicant specifically so requests and
the ordinance specifically provides a greater depth". Feet. -/
def depthOk (depthFt : Nat) (requestedAndProvided : Bool) : Bool :=
  depthFt ≤ 200 || requestedAndProvided

/-- How an application ended, for § 47-766. -/
inductive Ending where
  | withdrawnBeforeHearing | withdrawnAfterHearing | deniedByCommittee | deniedByCouncil
  deriving DecidableEq, Repr

/-- § 47-766: "If the applicant withdraws the application after the public
hearing, or if the city council committee or the city council denies the
application, no further applications may be accepted for that property for one
year after the date of the withdrawal or denial." A calendar year (§ 1-2), its
last day included. -/
def reapplicationAllowed (how : Ending) (ended asOf : Day) : Bool :=
  how == .withdrawnBeforeHearing || decide (plusYears ended 1 < asOf)

example : reapplicationAllowed .withdrawnBeforeHearing (date 2027 3 1) (date 2027 3 11) = true ∧
    reapplicationAllowed .deniedByCouncil (date 2027 3 1) (date 2028 2 29) = false ∧
    reapplicationAllowed .deniedByCouncil (date 2027 3 1) (date 2028 3 1) = false ∧
    reapplicationAllowed .deniedByCouncil (date 2027 3 1) (date 2028 3 2) = true := by decide +kernel

/-- § 47-768(a)–(d): GIS files, the certified ordinance, the TCEQ certificate and
the deed filing, each "Within 30 days". -/
def postAdoptionTimely (days : Nat) : Bool := days ≤ 30

/-- § 47-768(f): a repeal may be recommended "after giving 30 days written notice
in advance": at least 30. -/
def repealNoticeOk (daysBefore : Nat) : Bool := 30 ≤ daysBefore

example : repealNoticeOk 45 = true ∧ repealNoticeOk 29 = false := by decide

/-- § 47-770(a), the four conduct elements. -/
structure Conduct where
  usesGroundwater : Bool
  noCertificateCopy : Bool
  noCompletionCopy : Bool
  noZoneNotice : Bool

/-- Read literally ("...; and (4)"): all four together. -/
def offenseConjunctive (c : Conduct) : Bool :=
  c.usesGroundwater && c.noCertificateCopy && c.noCompletionCopy && c.noZoneNotice

/-- Read as a list (§ 1-2, "and" as "or"): any one. The conduct only. -/
def offenseList (c : Conduct) : Bool :=
  c.usesGroundwater || c.noCertificateCopy || c.noCompletionCopy || c.noZoneNotice

/-- § 47-770 prescribes no culpable mental state and allows up to $2,000, so
under § 1-6(b) the person must have "acted with knowledge". -/
def offense (c : Conduct) (knowing : Bool) : Bool :=
  offenseList c && (!knowledgeRequired (dollars 2_000) false || knowing)

/-- Drinking from a well without knowing what it draws is not the offense. -/
example : offense ⟨true, false, false, false⟩ false = false ∧
    offense ⟨true, false, false, false⟩ true = true := by decide

/-- § 47-770(b): "not less than $500.00 nor more than $2,000.00", each day a
separate offense; but an offense "that also constitutes a violation of any state
penal law shall be punishable as provided in the applicable state law".
`stateLaw`: that law's range, where there is one. -/
def fineOk (fine : Cents) (stateLaw : Option FineRange := none) : Bool :=
  match stateLaw with
  | some r => r.contains fine
  | none => inRange (dollars 500) (dollars 2_000) fine

example : fineOk 4_000_00 (some ⟨0, 4_000_00⟩) = true ∧ fineOk 4_000_00 = false := by decide

/-! ## 2. The drainage charge -/

/-- § 47-802: "Residential property means any property upon which two or fewer
single family residential units have or had been constructed". -/
def residential (units : Nat) : Bool := units ≤ 2

/-- § 47-802: "Billing year means each 12-month period that begins on July 1st".
The billing year (by its starting calendar year) a date falls in. -/
def billingYear (d : Day) : Nat :=
  let (y, m, _) := d.ymd
  if 7 ≤ m then y else y - 1

/-- § 47-822(b)–(c), (e): the charge is the rate per square foot of impervious
surface times the area; residential rates depend on curb-and-gutter or open
ditch, chosen by the side the street address faces. Rates in hundredths of a
cent. -/
inductive Drainage where
  | curbAndGutter | openDitch
  deriving DecidableEq, Repr

def annualCharge (sqft rate : Nat) : Cents := sqft * rate / 100

/-- § 47-822(f): the exemptions. -/
inductive Owner where
  | agricultural | whollyPrivateSystem | stateAgency | higherEd
  | schoolDistrict | religious | countyExempt | other
  deriving DecidableEq, Repr

/-- (5) exempts surface "owned by a school district as of April 6, 2011"; (6)
surface "owned by a religious organization that is located on property exempt
from taxation pursuant to Section 11.20, Tax Code as of April 6, 2011".
**A choice:** in (6) the date governs both the ownership and the exemption. -/
def freezeDate : Day := date 2011 4 6

def exempt (o : Owner) (ownedOnFreezeDate taxExemptOnFreezeDate : Bool) : Bool :=
  match o with
  | .schoolDistrict => ownedOnFreezeDate
  | .religious => ownedOnFreezeDate && taxExemptOnFreezeDate
  | .other => false
  | _ => true

/-- § 47-802 county-exempt property: the inclusion examples and the exclusion
examples of the next sentence, as printed. -/
def countyExemptIncludes : List String :=
  ["courthouses", "emergency management facilities", "jails", "libraries",
   "offices for county officers", "parks", "transportation facilities", "flood control facilities"]

def countyExemptExcludesFirst : List String := countyExemptIncludes

def countyExemptExcludesSecond : List String :=
  ["Port of Houston Authority", "Harris County Astrodome and Reliant Stadium complex"]

/-- The entities the last sentence of the § 47-802 definition names. -/
inductive DeemedEntity where
  | floodControlDistrict | hospitalDistrict | tollRoadAuthority
  deriving DecidableEq, Repr

/-- § 47-802 county-exempt property: "owned by a county and administered or used
by that county for a public purpose that is primarily supported by general
county tax revenue"; not property of "county-wide entities that are largely
self-sufficient, are primarily supported by fees and charges or a separate tax".
The kind of building does not decide it. But property "owned and administered or
used for a public purpose by the Harris County Flood Control District, the Harris
County Hospital District, and toll road authorities shall be considered
county-exempt property" (`deemed`: the one that owns and uses it). -/
def countyExemptProperty (countyOwned publicPurpose generalTaxFunded selfSufficientEntity : Bool)
    (deemed : Option DeemedEntity := none) : Bool :=
  (deemed.isSome && publicPurpose) ||
    (countyOwned && publicPurpose && generalTaxFunded && !selfSufficientEntity)

/-- A toll road authority's property is exempt though fees support it. -/
example : countyExemptProperty false true false true (some .tollRoadAuthority) = true := by decide

/-- § 47-823: no increase "for a minimum of ten years from April 6, 2011"
(except one forced by state law), and then only by "2/3 of the members of city
council". Council of 17. -/
def rateIncreaseAllowed (today : Day) (stateLawForced : Bool) (votes members : Nat) : Bool :=
  stateLawForced || (decide (plusYears freezeDate 10 ≤ today) && 3 * votes ≥ 2 * members)

/-- § 47-824(b)(3): an impervious-surface request must support a correction "of
at least two percent or $3.00, whichever is greater". -/
def correctionEligible (annual correction : Cents) : Bool :=
  3_00 ≤ correction && annual * 2 ≤ correction * 100

/-- Two percent of $1,000.49 is a little over $20: $20.00 falls short. -/
example : correctionEligible 1_000_49 20_00 = false ∧ correctionEligible 1_000_49 20_01 = true := by
  decide

/-- § 47-824(d): an adjustment for changed surface is effective "the first day
of the month following the date of the user's request". -/
def adjustmentEffective (request : Day) : Day := firstOfNextMonth request

/-- § 47-825(c): appeal "no later than 15 days"; § 47-826(a): record review "no
later than 15 business days". Both in their own units. -/
inductive Unit_ where
  | calendarDays | businessDays
  deriving DecidableEq, Repr

def appealUnit : Unit_ := .calendarDays
def recordReviewUnit : Unit_ := .businessDays

def appealTimely (days : Nat) : Bool := days ≤ 15

/-- § 47-826(b): a three-member panel "shall not include the hearing examiner
who made the decision". -/
def panelOk (panel : List Nat) (examiner : Nat) : Bool :=
  panel.length == 3 && !panel.contains examiner

/-- § 47-841(c): each bill is the annual charge "divided by the user's number of
utility billing cycles per year". -/
def billAmount (annual : Cents) (cycles : Nat) : Cents := annual / cycles

/-- § 47-843(2): the owner may be designated where "within a 12-month period, a
rental property has changed tenants two or more times". -/
def ownerMayBeDesignated (tenantChanges12mo : Nat) : Bool := 2 ≤ tenantChanges12mo

/-- § 47-844: each August 1, collections over $125 million move to the
W.A.T.E.R. Fund, "up to, but no more than $500,000.00", and the fund's
drainage balance may not exceed $500,000. Cents. -/
def waterFundTransfer (collected balance : Cents) : Cents :=
  min (min (collected - dollars 125_000_000) (dollars 500_000)) (dollars 500_000 - balance)

/-- § 47-861: nine members, four by the mayor and five by council; a plan
"Within 12 months"; a "ten-year plan". -/
def mayorAppointees : Nat := 4
def councilAppointees : Nat := 5
def committeeSize : Nat := 9

/-! ## 3. Statements and proofs -/

/-- § 47-770(a) read literally, taken alone, is not broken by someone who drinks
designated groundwater but files every paper; the list reading, which § 1-2
permits, is. -/
theorem offense_conjunctive_reading :
    let c : Conduct := ⟨true, false, false, false⟩
    offenseConjunctive c = false ∧ offenseList c = true := by decide

/-- The conjunctive reading never catches anyone the list reading misses. -/
theorem conjunctive_narrower (c : Conduct) (h : offenseConjunctive c = true) : offenseList c = true := by
  cases c with
  | mk a b d e => cases a <;> simp_all [offenseConjunctive, offenseList]

/-- § 47-824(a)(2) points to § 47-801, whose heading is "Findings"; the
definitions are § 47-802. -/
theorem benefitted_reference :
    (TxLaw.Houston.Gen.c46.sections.any fun s => s.label == "47-801" && s.heading == "Findings") = true ∧
    (TxLaw.Houston.Gen.c46.sections.any fun s => s.label == "47-802" && s.heading == "Definitions") = true := by
  constructor <;> decide +kernel

/-- § 47-802: a courthouse is an example of both inclusion and exclusion. -/
theorem courthouse_both_lists :
    countyExemptIncludes.contains "courthouses" = true ∧
    countyExemptExcludesFirst.contains "courthouses" = true ∧
    countyExemptExcludesSecond.contains "courthouses" = false := by decide

/-- The funding test, not the example lists, decides: the same courthouse is in
when tax-funded and out when run by a self-sufficient entity (other than the
three the last sentence deems in). -/
theorem county_exempt_by_funding :
    countyExemptProperty true true true false = true ∧
    countyExemptProperty true true false true = false := by decide

/-- §§ 47-825, 47-826: the same "15" in different units. -/
theorem appeal_units_differ : appealUnit ≠ recordReviewUnit := by decide

/-- Chapter 47 prints two sections labelled 47-826. -/
theorem duplicate_826 :
    ((TxLaw.Houston.Gen.c46.sections.filter fun s => s.label == "47-826").length) = 2 := by
  decide +kernel

/-- § 47-823: before April 6, 2021 no ordinary increase; now 12 of 17 votes
suffice and 11 do not. -/
theorem rate_freeze_over :
    rateIncreaseAllowed (date 2021 4 5) false 17 17 = false ∧
    rateIncreaseAllowed (date 2026 12 11) false 12 17 = true ∧
    rateIncreaseAllowed (date 2026 12 11) false 11 17 = false := by decide +kernel

/-- § 47-764: an owner 2,500 feet away is noticed, 2,501 is not; a well four
miles away is. -/
example : getsNotice .owner 2_500 = true ∧ getsNotice .owner 2_501 = false ∧
    getsNotice .wellOwner (4 * mileFt) = true := by decide

/-- § 47-765(c)(3): 250 feet needs the applicant's request. -/
example : depthOk 200 false = true ∧ depthOk 250 false = false ∧ depthOk 250 true = true := by decide

/-- § 47-824(b)(3): on a $100 annual charge the floor is $3; on $1,000 it is $20. -/
example : correctionEligible 100_00 3_00 = true ∧ correctionEligible 1_000_00 19_99 = false ∧
    correctionEligible 1_000_00 20_00 = true := by decide

/-- § 47-824(d): a December 15 request takes effect January 1. -/
example : adjustmentEffective (date 2026 12 15) = date 2027 1 1 ∧
    adjustmentEffective (date 2026 3 31) = date 2026 4 1 := by decide +kernel

/-- § 47-802: June 30, 2026 is in the 2025 billing year; July 1 starts 2026. -/
example : billingYear (date 2026 6 30) = 2025 ∧ billingYear (date 2026 7 1) = 2026 := by decide +kernel

/-- § 47-822(f): a church lot bought in 2015 is not exempt; one held and
tax-exempt on April 6, 2011 is; a rental lot held then but taxable is not. -/
example : exempt .religious false false = false ∧ exempt .religious true true = true ∧
    exempt .religious true false = false ∧ exempt .stateAgency false false = true := by decide

/-- § 47-841(c): a $240 annual charge billed monthly is $20 a month. -/
example : billAmount 240_00 12 = 20_00 := by decide

/-- § 47-844: the transfer never exceeds $500,000 nor fills the fund past it. -/
theorem water_fund_capped (c b : Cents) :
    waterFundTransfer c b ≤ dollars 500_000 ∧ b ≤ dollars 500_000 →
      b + waterFundTransfer c b ≤ dollars 500_000 := by
  intro ⟨_, hb⟩
  have h1 : (b : Nat) ≤ 500_000_00 := hb
  have h2 : (waterFundTransfer c b : Nat) ≤ 500_000_00 - b := Nat.min_le_right _ _
  have key : ∀ x y : Nat, x ≤ 500_000_00 → y ≤ 500_000_00 - x → x + y ≤ 500_000_00 := by
    intro x y; omega
  exact key _ _ h1 h2

example : waterFundTransfer (dollars 126_000_000) 0 = dollars 500_000 ∧
    waterFundTransfer (dollars 125_200_000) 0 = dollars 200_000 ∧
    waterFundTransfer (dollars 130_000_000) (dollars 400_000) = dollars 100_000 := by decide

/-- § 47-861: the appointments add to nine. -/
theorem committee_adds_up : mayorAppointees + councilAppointees = committeeSize := rfl

/-- § 47-826(b): the deciding examiner may not sit on the panel. -/
example : panelOk [1, 2, 3] 4 = true ∧ panelOk [1, 2, 4] 4 = false := by decide

/-- § 47-770(b): the floor is $500, the general LG § 54.001 ceiling; the
ceiling $2,000 is the health and sanitation cap. -/
example : fineOk 500_00 = true ∧ fineOk 499_99 = false ∧ fineOk 2_000_01 = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def conjunctiveOffense : OpenQuestion where
  sections := [(.HS, "361.807")]
  question := "Houston Code § 47-770(a): is each of items (1)–(4), joined by 'and', a \
    separate offense, or must all four occur?"
  assumed := "Each is one (`offenseList`): § 1-2 lets 'and' be read 'or'."

def religiousDate : OpenQuestion where
  sections := [(.TX, "11.20")]
  question := "Houston Code § 47-822(f)(6): must a religious organization's property have \
    been tax-exempt under Tax Code § 11.20 on April 6, 2011, or only owned by it then?"
  assumed := "Both owned and tax-exempt on that date (`exempt`)."

theorem conjunctiveOffense_settled : Settled conjunctiveOffense := sorry
theorem religiousDate_settled : Settled religiousDate := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch47MsdDrainage
