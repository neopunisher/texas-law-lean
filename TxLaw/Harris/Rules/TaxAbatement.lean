import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 44, Subchapter 44A: tax abatement guidelines

A rules block for the county's "Guidelines and Criteria for Granting Tax
Abatement in a Reinvestment Zone", written from the county code text as
downloaded (`data/derived/harris/text.jsonl`). Three passes, as in
`TxLaw.Rules.Theft`: 1. types, 2. the text clause by clause, 3. statements and
proofs, then worked cases.

What is modelled:

* § 1, definitions with numbers in them: "Base Year Value", "Competitive Market
  Wage", "Employee", the regional facilities' 100-mile test, "Qualified Census
  Tract".
* § 2, Abatement Authorized: authorized facilities (a), ineligible property
  (d), the cap and the 50 % / 10-year limits (f), the basic qualifications (g),
  the yearly computation and cap reduction (h), the LEED abatement (i), and the
  two Qualified Census Tract incentives (j), (k); variances (l).
* § 3 timeliness, § 4 hearing notice and vote, § 5 and § 7 deadlines.
* § 6, Recapture: discontinuance, default and its cure period, interest and
  the 100 % penalty.
* § 10, the sunset dates.

Units: money in cents (`$1 million` is `1_000_000_00`); rates in basis points
(`10_000` is 100 %, so the LEED table's 2.5 % is `250`); periods in days, terms
in years.

**Section letters.** The text cross-refers to "Section 2(g)", "see h. 4." and
"see f. 1.", but the downloaded text prints no letters. Counting § 2's headings
from (a) Authorized Facility gives (f) Value and Term, (g) Basic
Qualifications, (h) Taxability, which makes all three references fit; this file
uses those letters.

Findings, each stated as a theorem or named in a comment:

* The cap is "$1 million per job" but "shall not exceed the increased value
  requirement", so with 25 jobs and the $1 million minimum the job formula
  ($25 million) never binds (`minimum_project_cap`).
* The LEED investment figures ($1 million Platinum, $10 million Basic) are
  exactly where the imputed increment reaches the $100,000 minimum; the text
  does not give Silver ($4 million) or Gold ($2 million), which follow
  (`leed_thresholds`).
* The base rate is "up to 50 %", but the census-tract incentives add "up to
  10 %" and up to "20 % increase" with no overall ceiling (`incentives_can_pass_fifty`);
  and "2 % increase in tax abatement" can mean 2 points or 2 % of the rate
  (`increase_readings_differ`).
* Default costs at least twice the abatement if not paid on time; a 180-day
  shutdown costs only that year's (`default_unpaid_doubles`,
  `discontinuance_costs_less`).
* § 2(a) lists a "Brownfield Site"; § 1 defines a "Brownfield Facility". Read
  here as the same thing.
* § 2(h)(5)(b) makes the "Current Amount Eligible for Abatement" conditional on
  its being "greater than or equal to the value of Eligible property", and
  does not say what follows if it is not. Not modelled.
* § 10: the guidelines "will remain in effect until April 24, 2025"; the
  downloaded code still carries them (`sunset`).

* § 8 makes indebtedness an absolute bar, yet consent "shall not be
  unreasonably withheld"; the two meet only because an indebted party is
  never a case of unreasonable withholding (`indebted_never_assigned`).
  § 9 bars an abatement only if *every* competing county has agreed to forgo
  incentives; one county outside such an agreement lifts the bar
  (`one_free_county_lifts_bar`).

Not modelled: the application's contents (§ 3 list), environmental and
worker-safety consideration (§ 2, discretionary). This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.TaxAbatement

open TxLaw.Rules
open TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The kinds of facility named in § 1 and § 2(a), plus anything else. -/
inductive FacilityKind where
  | convergenceTechnology | greenIndustries | manufacturing | brownfield | research
  | regionalDistribution | regionalService | regionalEntertainment
  | researchAndDevelopment | otherBasicIndustry
  | other
  deriving DecidableEq, Repr

/-- Kinds of property, for § 2(c)–(d). -/
inductive PropertyKind where
  -- § 2(c), eligible
  | building | structure | fixedMachinery | siteImprovement | officeSpace | pollutionControl
  -- § 2(d), ineligible
  | land | inventory | supplies | tools | furnishings | movablePersonal | vehicle | vessel
  | aircraft | housing | hotel | deferredMaintenance | rentedOut | governmentOwned | exempt
  deriving DecidableEq, Repr

/-- A worker, for the § 1 definition of "Employee". -/
structure Worker where
  permanent : Bool := true
  fullTime : Bool := true
  /-- Works for the Owner or a contract provider to the Owner. -/
  forOwnerOrContractProvider : Bool := true
  /-- Hours worked per year exclusively within the reinvestment zone. -/
  hoursInZone : Nat
  industryBenefits : Bool := true
  inTWCReport : Bool := true
  /-- A "direct contract (seasonal, part-time, and full-time equivalent)" worker. -/
  directContract : Bool := false
  deriving DecidableEq, Repr

/-- What § 2(g) asks about a planned improvement. -/
structure Project where
  /-- Increase in appraised value on completion of construction, in cents. -/
  valueIncrease : Cents
  /-- Permanent full-time jobs created or kept from loss, in the zone. -/
  jobs : Nat
  newHires : Nat := 0
  /-- New hires at the project location who are Harris County residents. -/
  countyResidentNewHires : Nat := 0
  competitiveMarketWage : Bool := true
  workersComp : Bool := true
  mwbeGoodFaith : Bool := true
  /-- A contractor with an outstanding wage-theft complaint or OSHA investigation. -/
  contractorOutstanding : Bool := false
  /-- Years since a contractor's most recent wage-theft or OSHA violation, if any. -/
  contractorViolationYearsAgo : Option Nat := none
  hrBenefitsAndWorkforcePolicy : Bool := true
  eeoPolicyWithFairChance : Bool := true
  competitivelySited : Bool := true
  /-- Solely or primarily moves jobs from one part of the County to another. -/
  primarilyTransfersEmployment : Bool := false
  oshaTraining : Bool := true
  prohibitsRetaliation : Bool := true
  deriving DecidableEq, Repr

/-- LEED (or equivalent GBCI) certification levels, § 2(i). -/
inductive LeedLevel where
  | certified | silver | gold | platinum
  deriving DecidableEq, Repr

/-- A calendar date, compared year, then month, then day. -/
structure Date where
  year : Nat
  month : Nat
  day : Nat
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause

### § 1, definitions -/

/-- "Base Year Value": the January 1 appraised value plus the agreed value of
eligible improvements made since, "or the sales price if the property was
conveyed subsequent to January 1, whichever is greater". -/
def baseYearValue (appraisedJan1 improvements : Cents) (salePrice : Option Cents) : Cents :=
  match salePrice with
  | some p => max (appraisedJan1 + improvements) p
  | none => appraisedJan1 + improvements

/-- "Competitive Market Wage": the greatest of (a) the market wage, (b) $15.00
an hour, (c) the County's own minimum hourly wage. Cents per hour. -/
def competitiveMarketWage (market countyMinimum : Cents) : Cents :=
  max market (max 15_00 countyMinimum)

/-- "Employee": permanent and full-time, for the Owner or its contract
provider, "a minimum of 1,750 hours per year exclusively within the
reinvestment zone", with industry-standard benefits, in the TWC quarterly
report, and not a direct contract worker. -/
def isEmployee (w : Worker) : Bool :=
  w.permanent && w.fullTime && w.forOwnerOrContractProvider && 1750 ≤ w.hoursInZone
    && w.industryBenefits && w.inTWCReport && !w.directContract

/-- The regional facilities: a majority of goods distributed to, of users
residing, or of goods originating "at least 100 miles from any part of the
County boundaries". -/
def regionalTest (milesFromCounty : Nat) : Bool := 100 ≤ milesFromCounty

/-- "Qualified Census Tract": a poverty rate "at least 25 percent", or "at
least 50 percent or more" of households below 60 % of AMGI. Basis points. -/
def qualifiedCensusTract (povertyBp lowIncomeHouseholdsBp : Nat) : Bool :=
  2500 ≤ povertyBp || 5000 ≤ lowIncomeHouseholdsBp

/-! ### § 2(a)–(d): what may be abated -/

/-- § 2(a), Authorized Facility. "Brownfield Site" in (a) is read as the
"Brownfield Facility" of § 1. -/
def s2a_authorized : FacilityKind → Bool
  | .other => false
  | _ => true

/-- § 2(c)–(d): property is eligible if it is of an eligible kind and its
economic life is not "less than 15 years". -/
def s2d_minEconomicLife : Nat := 15

def eligibleKind : PropertyKind → Bool
  | .building | .structure | .fixedMachinery | .siteImprovement | .officeSpace
  | .pollutionControl => true
  | _ => false

def s2cd_eligible (k : PropertyKind) (economicLifeYears : Nat) : Bool :=
  eligibleKind k && s2d_minEconomicLife ≤ economicLifeYears

/-! ### § 2(f): value and term -/

/-- § 2(f)(1): the abatement cap, "$1 million per job created/retained times
the number of such jobs as required in a tax abatement agreement", which "shall
not exceed the increased value requirement". -/
def s2f_cap (jobsRequired : Nat) (increasedValueRequirement : Cents) : Cents :=
  min (1_000_000_00 * jobsRequired) increasedValueRequirement

/-- § 2(f)(1): the Adjusted Cap "multiplied by up to 50%". -/
def s2f_maxRateBp : Nat := 5000

/-- § 2(f)(1): "Under no circumstance ... for more than 10 years." -/
def s2f_maxYears : Nat := 10

/-- § 2(f)(1)–(3) and § 5(g): is there an abatement in year `year` (1 is the
first)? Only within 10 years, and not in a year the facility misses the
minimum value or the jobs requirement, or the owner fails to file its annual
report ("Failure to submit will result in the ineligibility to receive an
abatement"). -/
def s2f_yearAbated (year : Nat) (meetsValue meetsJobs reportFiled : Bool) : Bool :=
  1 ≤ year && year ≤ s2f_maxYears && meetsValue && meetsJobs && reportFiled

/-! ### § 2(g): basic qualifications, one by one -/

/-- (g)(1): increase the appraised value "at least $1 million". -/
def g1 (p : Project) : Bool := 1_000_000_00 ≤ p.valueIncrease

/-- (g)(2): create or keep "permanent full-time employment for at least 25 people". -/
def g2 (p : Project) : Bool := 25 ≤ p.jobs

/-- (g)(3): a Competitive Market Wage, with Workers' Compensation Insurance. -/
def g3 (p : Project) : Bool := p.competitiveMarketWage && p.workersComp

/-- (g)(4): "hire at least 50% of its new employees at the project location
from residents of the County". -/
def g4 (p : Project) : Bool := p.newHires ≤ 2 * p.countyResidentNewHires

/-- (g)(5): a good faith MWBE effort. The 30 % figure is an "aspirational
goal", not a condition. -/
def g5 (p : Project) : Bool := p.mwbeGoodFaith

/-- (g)(6): no contractor with an outstanding complaint or investigation, or a
violation "in the last three years". **A choice:** a violation exactly three
years ago is outside "the last three years". -/
def g6 (p : Project) : Bool :=
  !p.contractorOutstanding &&
    match p.contractorViolationYearsAgo with
    | some y => 3 ≤ y
    | none => true

/-- (g)(7)–(8): benefits and workforce policy; an EEO policy with fair chance hiring. -/
def g7_8 (p : Project) : Bool := p.hrBenefitsAndWorkforcePolicy && p.eeoPolicyWithFairChance

/-- (g)(9): "must be competitively-sited". -/
def g9 (p : Project) : Bool := p.competitivelySited

/-- (g)(10): not solely or primarily a transfer of jobs within the County. -/
def g10 (p : Project) : Bool := !p.primarilyTransfersEmployment

/-- (g)(11)–(12): OSHA-10/OSHA-30 training; no retaliation for safety reports. -/
def g11_12 (p : Project) : Bool := p.oshaTraining && p.prohibitsRetaliation

/-- § 2(g): all the basic qualifications. -/
def basicQualifications (p : Project) : Bool :=
  g1 p && g2 p && g3 p && g4 p && g5 p && g6 p && g7_8 p && g9 p && g10 p && g11_12 p

/-! ### § 2(h): the yearly computation -/

/-- (h)(4): if the Base Year Value falls during the term, the Cap "will be
reduced each year at the same rate". -/
def s2h_capAfterBaseChange (cap oldBase newBase : Cents) : Cents :=
  if newBase < oldBase then cap * newBase / oldBase else cap

/-- (h)(5)(b): Current Property Value less Base Year Value, which "in no case
may ... exceed the lower of the Cap ... or the Adjusted Cap". -/
def s2h_amountEligible (current base cap adjustedCap : Cents) : Cents :=
  min (current - base) (min cap adjustedCap)

/-- (h)(5)(c): the amount eligible "multiplied by up to 50%". A rate above
50 % is cut to 50 %. -/
def s2h_exemption (amountEligible : Cents) (rateBp : Nat) : Cents :=
  amountEligible * min rateBp s2f_maxRateBp / 10_000

/-- The sum of `f 1 + ... + f n`. -/
def sumYears : Nat → (Nat → Nat) → Nat
  | 0, _ => 0
  | n + 1, f => sumYears n f + f (n + 1)

/-- Everything abated over the term: at most 10 years. -/
def totalAbated (perYear : Nat → Cents) : Cents := sumYears s2f_maxYears perYear

/-! ### § 2(i): the LEED abatement -/

/-- The "Imputed LEED-Related Value Increment", in basis points. -/
def leedRateBp : LeedLevel → Nat
  | .certified => 100 | .silver => 250 | .gold => 500 | .platinum => 1000

/-- The increment on an investment. -/
def leedIncrement (l : LeedLevel) (investment : Cents) : Cents :=
  investment * leedRateBp l / 10_000

/-- "The minimum value increase requirement ... is $100,000." -/
def leedMinIncrement : Cents := 100_000_00

/-- LEED eligibility: registered with USGBC before applying, applied before
construction began, and an increment of at least $100,000. A LEED-only
application needs "no job creation target or competitive siting". -/
def s2i_leedEligible (l : LeedLevel) (investment : Cents) (registeredFirst appliedBeforeConstruction : Bool) : Bool :=
  registeredFirst && appliedBeforeConstruction && leedMinIncrement ≤ leedIncrement l investment

/-- The LEED application fee, and the most the County may add in the final year. -/
def s2i_leedFee : Cents := 1_000_00
def s2i_finalYearBonusMax : Cents := 1_000_00

/-! ### § 2(j)–(k): the census-tract incentives -/

/-- (j): building in a Qualified Census Tract, "an additional tax abatement up to 10%". -/
def s2j_siteBonusMaxBp : Nat := 1000

/-- (k): the jobs table, as four bands. -/
def k10 (jobs : Nat) : Bool := 10 ≤ jobs && jobs < 25   -- "10 jobs (up to 24)"
def k25 (jobs : Nat) : Bool := 25 ≤ jobs && jobs < 50   -- "25 jobs (up to 49)"
def k50 (jobs : Nat) : Bool := 50 ≤ jobs && jobs < 100  -- "50 jobs (up to 99)"
def k100 (jobs : Nat) : Bool := 100 ≤ jobs

/-- (k): the increase for jobs created for census-tract residents. Fewer than
10 jobs earn nothing. -/
def s2k_jobsBonusBp (jobs : Nat) : Nat :=
  if k100 jobs then 2000 else if k50 jobs then 1000 else if k25 jobs then 500
  else if k10 jobs then 200 else 0

/-- The rate with both incentives, reading "2% increase" as 2 percentage
points added to the base rate. **A choice**; nothing caps the sum. -/
def rateWithIncentivesPoints (baseBp siteBp jobs : Nat) : Nat :=
  min baseBp s2f_maxRateBp + min siteBp s2j_siteBonusMaxBp + s2k_jobsBonusBp jobs

/-- The other reading of (k): the jobs increase is a percentage of the rate. -/
def rateWithJobsRelative (baseBp jobs : Nat) : Nat :=
  baseBp + baseBp * s2k_jobsBonusBp jobs / 10_000

/-! ### §§ 2(l), 3, 4, 5, 7: procedure -/

/-- § 2(l), § 4: a variance needs "a vote of at least three-fourths of the
Commissioners Court". The text does not say how many members the court has. -/
def threeFourths (votes members : Nat) : Bool := 3 * members ≤ 4 * votes

/-- § 3: "The County shall not ... enter into a tax abatement agreement if ...
an Application was received after a project commenced construction." An
application on the day construction starts is not "after". -/
def s3_timely (applicationDay constructionStartDay : Nat) : Bool :=
  applicationDay ≤ constructionStartDay

/-- § 3: the non-refundable application fee. -/
def s3_fee : Cents := 1_000_00

/-- § 4: notice on the agenda "at least 13 days prior to the public hearing". -/
def s4_noticeOk (noticeDay hearingDay : Nat) : Bool := noticeDay + 13 ≤ hearingDay

/-- § 5: the Agreement "normally shall be executed within 60 days"; § 5(h)(2):
a TCEQ permit application for grandfathered units "within three years". -/
def s5_executeDays : Nat := 60
def s5_tceqYears : Nat := 3

/-- § 7: inspections "only after giving 24 hours prior notice". -/
def s7_inspectionNoticeHours : Nat := 24

/-! ### § 6: recapture -/

/-- § 6 ¶1: a completed facility that stops producing "for a period of 180
days", or "one year in the event of a natural disaster", ends the Agreement.
**A choice:** one year is 365 days. -/
def s6_discontinuanceEnds (daysStopped : Nat) (naturalDisaster : Bool) : Bool :=
  if naturalDisaster then 365 ≤ daysStopped else 180 ≤ daysStopped

/-- § 6 ¶1: what a discontinuance costs: "the taxes otherwise abated for that
calendar year", paid within 60 days. If the owner also failed to give notice
within 10 days, "all taxes previously abated ... may be recaptured". -/
def s6_discontinuanceOwed (abatedThisYear abatedAllYears : Cents) (noticeGiven : Bool) : Cents :=
  if noticeGiven then abatedThisYear else abatedAllYears

/-- § 6 ¶1–2: notice within 10 days. -/
def s6_noticeDays : Nat := 10

/-- § 6 ¶2: cure "within 60 days from the date of the default (Cure Period)". -/
def s6_cureDays : Nat := 60

/-- § 6 ¶2: may the County terminate for a default? Yes if notice was late or
the default was not cured within the Cure Period. -/
def s6_defaultTerminable (noticeDay cureDay : Option Nat) : Bool :=
  (match noticeDay with | some d => s6_noticeDays < d | none => true) ||
  (match cureDay with | some d => s6_cureDays < d | none => true)

/-- § 6 ¶2: "interest at 10% per annum calculated from the effective date of
the Agreement". **A choice:** simple interest on the whole amount, 365-day
year; the text says neither. -/
def s6_interest (abated : Cents) (daysSinceEffective : Nat) : Cents :=
  abated * 10 * daysSinceEffective / (100 * 365)

/-- § 6 ¶2: the recapture on default: all abated taxes, interest, and "a
penalty ... equal to 100% of the total amount abated" if not paid within 60 days. -/
def s6_defaultOwed (abated : Cents) (daysSinceEffective : Nat) (paidWithin60 : Bool) : Cents :=
  abated + s6_interest abated daysSinceEffective + (if paidWithin60 then 0 else abated)

/-! ### § 10: sunset -/

/-! ### § 8, Assignment; § 9, Non-Compete Agreements -/

/-- What § 8 asks about a proposed assignment of an Agreement. -/
structure Assignment where
  /-- "with the written consent of the Commissioners Court" -/
  writtenConsent : Bool
  /-- The assignee "shall irrevocably and unconditionally assume all the duties
  and obligations of the assignor upon the same terms and conditions". -/
  assumesAll : Bool
  /-- The assignee "continues the same improvements or repairs to the property
  except to the extent such improvements or repairs have been completed". -/
  continuesImprovements : Bool
  /-- ... "and continues the same use of the facility as stated in the
  original Agreement". -/
  continuesUse : Bool
  /-- "the assignor or the assignee is indebted to the County for past due ad
  valorem taxes or other obligations" -/
  partyIndebted : Bool
  deriving DecidableEq, Repr

/-- § 8: "No assignment shall be approved if the assignor or the assignee is
indebted to the County". The Court may consent only when this is clear. -/
def s8_mayApprove (a : Assignment) : Bool := !a.partyIndebted

/-- § 8: consent "shall not be unreasonably withheld". The text does not say
what is reasonable; this reading treats withholding as reasonable only when an
express § 8 condition fails (the assignment would not assume all duties, would
not continue the improvements or use, or a party is indebted). Choice named. -/
def s8_mustConsent (a : Assignment) : Bool :=
  a.assumesAll && a.continuesImprovements && a.continuesUse && !a.partyIndebted

/-- § 8: a valid assignment. -/
def s8_valid (a : Assignment) : Bool :=
  a.writtenConsent && a.assumesAll && a.continuesImprovements && a.continuesUse
    && !a.partyIndebted

/-- § 9: "A tax abatement shall not be granted for projects whose competitive
siting consists only of counties that have agreed with the County to forego
the use of tax incentives". `siting` lists, for each alternative county,
whether it has such an agreement with the County. Choice: an empty list (no
competing county at all) is not "consists only of" such counties; § 2(g)'s
competitive-siting qualification deals with that case. -/
def s9_barred (siting : List Bool) : Bool := !siting.isEmpty && siting.all id

/-- Lexicographic order on dates. -/
def Date.le (a b : Date) : Bool :=
  a.year < b.year || (a.year == b.year && (a.month < b.month || (a.month == b.month && a.day ≤ b.day)))

/-- § 10: "effective April 25, 2023, and will remain in effect until April 24, 2025". -/
def s10_from : Date := ⟨2023, 4, 25⟩
def s10_until : Date := ⟨2025, 4, 24⟩

def s10_inEffect (d : Date) : Bool := s10_from.le d && d.le s10_until

/-! ## 3. Statements and proofs -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(44, "Subchapter_44A_-_Tax_Abatement"), (44, "Sec_1_Definitions_Tax_Abatement"),
   (44, "Sec_2_Abatement_Authorized"), (44, "Sec_3_Application"),
   (44, "Sec_4_Public_Hearing_And_Approval"), (44, "Sec_5_Agreement"),
   (44, "Sec_6_Recapture"), (44, "Sec_7_Administration"),
   (44, "Sec_8_Assignment"), (44, "Sec_9_Non-Compete_Agreements"),
   (44, "Sec_10_Sunset_Provision,_Tax_Abatements")]

-- Executable check: every provision cited above is in the county code.
#guard countyCitesExist countyCites

/-- **The job formula never binds at the minimum.** A project with the minimum
25 jobs and the minimum $1 million increase has a cap of $1 million, not $25
million, and at most $500,000 a year is exempt. -/
theorem minimum_project_cap :
    s2f_cap 25 1_000_000_00 = 1_000_000_00 ∧ s2h_exemption 1_000_000_00 5000 = 500_000_00 := by
  decide

/-- The cap is never more than the value requirement, nor than $1 million a job. -/
theorem cap_bounded (j v : Nat) : s2f_cap j v ≤ v ∧ s2f_cap j v ≤ 1_000_000_00 * j := by
  show min (1_000_000_00 * j) v ≤ v ∧ min (1_000_000_00 * j) v ≤ 1_000_000_00 * j
  omega

/-- A yearly exemption is at most half of the amount eligible, whatever rate
the Agreement names. -/
theorem exemption_at_most_half (a r : Nat) : s2h_exemption a r ≤ a * 5000 / 10_000 := by
  show a * min r 5000 / 10_000 ≤ a * 5000 / 10_000
  exact Nat.div_le_div_right (Nat.mul_le_mul_left a (Nat.min_le_right r 5000))

theorem sumYears_le (n : Nat) (f : Nat → Nat) (b : Nat) (h : ∀ y, f y ≤ b) :
    sumYears n f ≤ n * b := by
  induction n with
  | zero => simp [sumYears]
  | succ n ih =>
    simp only [sumYears, Nat.succ_mul]
    exact Nat.add_le_add ih (h _)

/-- Over the whole term, an abatement under § 2(f) is at most ten half-caps:
five times the cap. -/
theorem total_at_most_five_caps (cap : Nat) (amount rate : Nat → Nat)
    (h : ∀ y, amount y ≤ cap) :
    totalAbated (fun y => s2h_exemption (amount y) (rate y)) ≤ 10 * (cap * 5000 / 10_000) := by
  apply sumYears_le
  intro y
  exact Nat.le_trans (exemption_at_most_half _ _)
    (Nat.div_le_div_right (Nat.mul_le_mul_right 5000 (h y)))

/-- No abatement after the tenth year, and none in a year the jobs requirement is missed. -/
theorem no_eleventh_year (v j r : Bool) :
    s2f_yearAbated 11 v j r = false ∧ s2f_yearAbated 3 v false r = false := by
  cases v <;> cases j <;> cases r <;> decide

/-- A fall in Base Year Value never raises the cap. -/
theorem cap_reduction_never_raises (cap o n : Nat) : s2h_capAfterBaseChange cap o n ≤ cap := by
  unfold s2h_capAfterBaseChange
  split
  · rename_i h
    have ho : 0 < o := Nat.lt_of_le_of_lt (Nat.zero_le _) h
    calc cap * n / o ≤ cap * o / o := Nat.div_le_div_right (Nat.mul_le_mul_left cap (Nat.le_of_lt h))
      _ = cap := Nat.mul_div_cancel cap ho
  · exact Nat.le_refl _

/-- **The LEED thresholds.** The minimum investment is where the increment
reaches $100,000: $10 million for Basic and $1 million for Platinum, as the
text says, and $4 million for Silver and $2 million for Gold, which it does not. -/
theorem leed_thresholds (i : Nat) :
    (leedMinIncrement ≤ leedIncrement .certified i ↔ 10_000_000_00 ≤ i) ∧
    (leedMinIncrement ≤ leedIncrement .silver i ↔ 4_000_000_00 ≤ i) ∧
    (leedMinIncrement ≤ leedIncrement .gold i ↔ 2_000_000_00 ≤ i) ∧
    (leedMinIncrement ≤ leedIncrement .platinum i ↔ 1_000_000_00 ≤ i) := by
  dsimp only [leedMinIncrement, leedIncrement, leedRateBp, Cents]
  omega

/-- The jobs table of § 2(k) has no gap and no overlap: from 10 jobs up,
exactly one band applies; below 10, none. -/
theorem jobs_table_exactly_one (j : Nat) :
    [k10 j, k25 j, k50 j, k100 j].count true = if 10 ≤ j then 1 else 0 := by
  -- Five regions; in each, every comparison in the bands is settled by omega.
  by_cases r1 : j < 10
  · have : ¬ 10 ≤ j := by omega
    have : ¬ 25 ≤ j := by omega
    have : ¬ 50 ≤ j := by omega
    have : ¬ 100 ≤ j := by omega
    simp [k10, k25, k50, k100, *]
  by_cases r2 : j < 25
  · have : 10 ≤ j := by omega
    have : ¬ 25 ≤ j := by omega
    have : j < 50 := by omega
    have : ¬ 50 ≤ j := by omega
    have : j < 100 := by omega
    have : ¬ 100 ≤ j := by omega
    simp [k10, k25, k50, k100, *]
  by_cases r3 : j < 50
  · have : 10 ≤ j := by omega
    have : 25 ≤ j := by omega
    have : ¬ 50 ≤ j := by omega
    have : j < 100 := by omega
    have : ¬ 100 ≤ j := by omega
    simp [k10, k25, k50, k100, *]
  by_cases r4 : j < 100
  · have : 10 ≤ j := by omega
    have : 25 ≤ j := by omega
    have : 50 ≤ j := by omega
    have : ¬ 100 ≤ j := by omega
    simp [k10, k25, k50, k100, *]
  have : 10 ≤ j := by omega
  have : 25 ≤ j := by omega
  have : 50 ≤ j := by omega
  have : 100 ≤ j := by omega
  simp [k10, k25, k50, k100, *]

/-- More census-tract jobs never earn a smaller increase. -/
theorem jobs_bonus_monotone (i j : Nat) (h : i ≤ j) : s2k_jobsBonusBp i ≤ s2k_jobsBonusBp j := by
  simp only [s2k_jobsBonusBp, k10, k25, k50, k100, Bool.and_eq_true, decide_eq_true_eq]
  repeat' split
  all_goals omega

/-- **The incentives can carry the rate past 50 %.** 50 %, plus 10 % for the
site, plus 20 % for 100 census-tract jobs, is 80 %; § 2 caps the term at 10
years but says nothing of the combined rate. -/
theorem incentives_can_pass_fifty :
    rateWithIncentivesPoints 5000 1000 100 = 8000 ∧ s2f_maxRateBp < 8000 := by decide

/-- **"2% increase in tax abatement" read two ways.** On a 50 % abatement with
10 census-tract jobs: 52 % if it is points, 51 % if it is a share of the rate. -/
theorem increase_readings_differ :
    rateWithIncentivesPoints 5000 0 10 = 5200 ∧ rateWithJobsRelative 5000 10 = 5100 := by decide

/-- Every § 2(g) qualification is needed: a project with 24 jobs fails,
whatever else is true. -/
theorem jobs_needed (p : Project) (h : p.jobs < 25) : basicQualifications p = false := by
  have : ¬ 25 ≤ p.jobs := by omega
  simp [basicQualifications, g2, this]

/-- A natural disaster gives the facility longer before a shutdown ends the
Agreement: 200 days ends it ordinarily, not after a disaster. -/
theorem disaster_allows_longer :
    s6_discontinuanceEnds 200 false = true ∧ s6_discontinuanceEnds 200 true = false := by decide

/-- **Default left unpaid costs at least twice the abatement.** -/
theorem default_unpaid_doubles (a d : Nat) : 2 * a ≤ s6_defaultOwed a d false := by
  show 2 * a ≤ a + s6_interest a d + a
  omega

/-- A noticed discontinuance never costs more than an unpaid default, given
that one year's abatement is part of the total. -/
theorem discontinuance_costs_less (thisYear total d : Nat) (h : thisYear ≤ total) (pd : Bool) :
    s6_discontinuanceOwed thisYear total true ≤ s6_defaultOwed total d pd := by
  show thisYear ≤ total + s6_interest total d + (if pd then 0 else total)
  split <;> omega

/-- A default noticed on day 10 and cured on day 60 does not let the County
terminate; a cure on day 61 does. -/
theorem cure_period_boundary :
    s6_defaultTerminable (some 10) (some 60) = false ∧
    s6_defaultTerminable (some 10) (some 61) = true := by decide

/-- **§ 10: the guidelines lapse on their own terms.** In effect on their first
and last days; not the day after. -/
theorem sunset :
    s10_inEffect ⟨2023, 4, 25⟩ = true ∧ s10_inEffect ⟨2025, 4, 24⟩ = true ∧
    s10_inEffect ⟨2025, 4, 25⟩ = false ∧ s10_inEffect ⟨2023, 4, 24⟩ = false := by decide

/-- The variance vote: on a court of `m` members, three-fourths of the
members is enough and one fewer is not, when `m` is a multiple of 4. -/
theorem threeFourths_exact (k : Nat) (hk : 0 < k) :
    threeFourths (3 * k) (4 * k) = true ∧ threeFourths (3 * k - 1) (4 * k) = false := by
  simp [threeFourths]
  omega

/-! ### Worked cases -/

-- A $30 million plant with 40 jobs, an agreement requiring $30 million: the cap
-- is $30 million (not $40 million). In a year the property is $26 million over
-- base, at 50 %: $13 million exempt.
example : s2f_cap 40 30_000_000_00 = 30_000_000_00 := by decide
example : s2h_exemption (s2h_amountEligible 126_000_000_00 100_000_000_00 30_000_000_00
    30_000_000_00) 5000 = 13_000_000_00 := by decide

-- Base Year Value: appraised at $5 million on January 1, $1 million of work
-- since, sold in March for $7 million: $7 million.
example : baseYearValue 5_000_000_00 1_000_000_00 (some 7_000_000_00) = 7_000_000_00 := by decide

-- A market wage of $14.00 with a County minimum of $20.00: the wage is $20.00.
example : competitiveMarketWage 14_00 20_00 = 20_00 := by decide

-- 1,700 hours in the zone is not an Employee; 1,750 is.
example : isEmployee { hoursInZone := 1700 } = false ∧ isEmployee { hoursInZone := 1750 } = true := by
  decide

-- A tract with 22 % poverty but 55 % low-income households qualifies.
example : qualifiedCensusTract 2200 5500 = true := by decide

-- Machinery with a 12-year economic life is ineligible; with 20 years, eligible.
example : s2cd_eligible .fixedMachinery 12 = false ∧ s2cd_eligible .fixedMachinery 20 = true := by
  decide

-- A qualifying project: $2 million, 30 jobs, 20 of 30 new hires from the County.
example : basicQualifications { valueIncrease := 2_000_000_00, jobs := 30, newHires := 30,
                                countyResidentNewHires := 20 } = true := by decide
-- The same with only 14 of 30 county hires fails (g)(4).
example : basicQualifications { valueIncrease := 2_000_000_00, jobs := 30, newHires := 30,
                                countyResidentNewHires := 14 } = false := by decide

-- A Gold LEED building costing $3 million: increment $150,000, eligible.
example : leedIncrement .gold 3_000_000_00 = 150_000_00 ∧
    s2i_leedEligible .gold 3_000_000_00 true true = true := by decide

-- 60 census-tract jobs: a 10 % increase.
example : s2k_jobsBonusBp 60 = 1000 := by decide

-- Default on $2 million abated, two years (730 days) after the effective date,
-- paid on time: $2 million + $400,000 interest. Unpaid: $4.4 million.
example : s6_defaultOwed 2_000_000_00 730 true = 2_400_000_00 ∧
    s6_defaultOwed 2_000_000_00 730 false = 4_400_000_00 := by decide

-- Notice posted 14 days before the hearing is enough; 12 is not.
example : s4_noticeOk 1 15 = true ∧ s4_noticeOk 3 15 = false := by decide

-- On a five-member court (an assumption for this example only), 4 votes carry
-- a variance and 3 do not.
example : threeFourths 4 5 = true ∧ threeFourths 3 5 = false := by decide

/-- § 8: an indebted assignor or assignee blocks the assignment, whatever else
is true, and is never a case where consent must be given. -/
theorem indebted_never_assigned (a : Assignment) (h : a.partyIndebted = true) :
    s8_valid a = false ∧ s8_mayApprove a = false ∧ s8_mustConsent a = false := by
  simp [s8_valid, s8_mayApprove, s8_mustConsent, h]

/-- § 8: whenever consent must be given, approval is permitted. -/
theorem mustConsent_mayApprove (a : Assignment) (h : s8_mustConsent a = true) :
    s8_mayApprove a = true := by
  simp [s8_mustConsent, s8_mayApprove] at *; exact h.2

/-- § 8: a valid assignment carries written consent. -/
theorem valid_needs_consent (a : Assignment) (h : s8_valid a = true) : a.writtenConsent = true := by
  simp [s8_valid] at h; exact h.1.1.1.1

/-- § 9: one competing county outside a non-compete agreement lifts the bar. -/
theorem one_free_county_lifts_bar (l : List Bool) : s9_barred (false :: l) = false := by
  simp [s9_barred]

example : s9_barred [true, true] = true := by decide
example : s9_barred [] = false := by decide

end TxLaw.Harris.Rules.TaxAbatement
