import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 16: mobility funds for flood control (Atlas 14 nexus)

The county's initial policy and procedure (Order of 12-14-2021) for using
toll-road mobility funds on Harris County and Flood Control District flood
projects, written from the county code text in `data/derived/harris/text.jsonl`,
in three passes as in `TxLaw.Rules.Theft`: 1. types, 2. the text clause by
clause, 3. statements and proofs, with the text's own worked figures checked.

What is modelled: the program's scope (toll-road mobility funds only, under
Transportation Code § 284.0031); the County Attorney's prior finding; the
review committee (six members by department); the Atlas 14 detention-deficit
table and the computation of the maximum mobility contribution for a
sub-watershed; the qualification test and its caution; the Area of Influence
road categories; the approval sequence (committee finding, memo, County
Attorney approval, then use) and the cap at the sub-watershed balance; and the
P500-04-00 sample data.

Units: acres in tenths of an acre; detention rates in hundredths of an
acre-foot per acre; detention volumes in thousandths of an acre-foot (tenths
of an acre times hundredths of an ac-ft/ac); money in cents; road lengths in
miles.

Findings, each a theorem:

* **The illustration uses the wrong deficit for 1984–2004.** The deficit table
  gives 0.65 − 0.50 = 0.15 ac-ft/ac for roads built 1984–2004, but both worked
  tables apply "0.2" (317 × 0.2 = 63.4 ac-ft). With the table's 0.15 the
  contribution is $18,528,750, not the $19,242,000 the text justifies, an
  overstatement of $713,250 (`deficit_table_consistent`,
  `illustration_uses_point_two`, `illustration_overstates`).
* **Boundary years fall in two rows.** "1984-2004", "2004-2019" and
  "2019-Present" share their end years, so a road built in 2004 or 2019 has
  two deficits (`boundary_years_ambiguous`); the sample's acreage table splits
  the years differently again ("2005-2019", "Post-2019").
* **Road miles do not add up.** The sample lists 118 miles of public roads by
  type but 61 + 35 + 24 = 120 miles by age, and the printed percentages
  (51 %, 29 %, 20 %) are shares of 120 (`road_miles_disagree`).
* The sub-watershed acreage rows add to 1,109.3 acres; the deficit table uses
  518 + 317 + 275 = 1,110 (`acreage_rounding`).
* The committee has six members, five of them technical (HCFCD, HCTRA, HCED);
  the text names no chair, quorum or tie rule (`committee_size`).
* The Initial Policy says the County Attorney makes a finding "substantiating
  the committee's finding", while the Technical Analysis has the committee find
  first and the County Attorney approve its memo; both orders end with County
  Attorney approval before any use (`no_use_without_county_attorney`).

Not modelled: the hydrology of the "Area of Influence" polygon and the STAR Map
data set; the bond-indenture analysis, which the text leaves to the County
Attorney's internal Analytical Framework (an input here). This is a reading
aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.InvestmentMobilityAtlas14

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Sources of "mobility" money. -/
inductive FundSource where
  /-- Surplus revenue of the County's toll road system (Transp. Code § 284.0031). -/
  | tollRoadSurplus
  /-- Houston METRO sales tax revenue. -/
  | metroSalesTax
  | other
  deriving DecidableEq, Repr

/-- Departments on the review committee. -/
inductive Dept where
  | hcfcd | hctra | hced | omb
  deriving DecidableEq, Repr

/-- Flood Control District project types listed in the text. -/
inductive ProjectType where
  | maintenanceOrRehabilitation | buyout | studyOrFeasibility | capital | countywide
  deriving DecidableEq, Repr

/-- Road categories analysed within an Area of Influence (Technical Analysis). -/
inductive RoadCategory where
  | freewayFrontage | tollway | accessRoad | majorThoroughfare | localStreet
  deriving DecidableEq, Repr

/-- A proposed flood control expenditure. -/
structure Expenditure where
  source : FundSource
  /-- "relates to a road, street, highway or other related facility" -/
  relatesToRoad : Bool
  /-- "decreases the flood risk for any public roadway system or improves
  flooding conditions related to a public roadway" -/
  helpsRoads : Bool
  /-- The County Attorney's Office finding that use is "permissible under
  existing statutes and current bond indentures" (an input: the Analytical
  Framework is internal and not in the text). -/
  countyAttorneyFinding : Bool
  /-- The committee's initial finding that use is appropriate. -/
  committeeFinding : Bool
  /-- The County Attorney's Office "formal approval of the committee's memo". -/
  memoApproved : Bool
  /-- Amount requested, in cents. -/
  amount : Nat
  /-- The sub-watershed's remaining eligible mobility balance, in cents. -/
  balance : Nat
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Background -/

/-- *Background*: "the policy guidelines in this document apply specifically to
the toll road related mobility fund program and not mobility funding derived
from other sources, including Houston METRO sales tax revenue." -/
def inScope (s : FundSource) : Bool := s == .tollRoadSurplus

/-- *Background*, after Transp. Code § 284.0031: mobility funds "may be used only
for costs of roads, streets, highways and other related facilities that are
not part of the toll road system", so a flood expenditure needs a nexus to
mobility. -/
def statutoryNexus (e : Expenditure) : Bool := e.relatesToRoad

/-! ### Initial Policy; committee -/

/-- *Initial Policy*: the County Attorney's Office makes its finding "prior to
the use of mobility funds". -/
def initialPolicyMet (e : Expenditure) : Bool := e.countyAttorneyFinding

/-- *Development Of The Analytical Framework*: the committee, "comprised as
follows": HCFCD 2, HCTRA 2, Engineering 1, OMB 1. -/
def seats : Dept → Nat
  | .hcfcd => 2 | .hctra => 2 | .hced => 1 | .omb => 1

def committeeSize : Nat := seats .hcfcd + seats .hctra + seats .hced + seats .omb

/-- "The representatives from HCFCD, HCTRA, and HCED will each have a background
suitable for undertaking a technical analysis". -/
def technical : Dept → Bool
  | .omb => false
  | _ => true

def technicalSeats : Nat := seats .hcfcd + seats .hctra + seats .hced

/-! ### Qualification For Nexus To Mobility – Atlas 14 -/

/-- The County's minimum detention rate by year of road construction, in
hundredths of ac-ft/ac: none before 1984, 0.50 from 1984, 0.55 from 2004, 0.65
from 2019. The text's rows ("1984-2004", "2004-2019", "2019-Present") share end
years; this function uses the later row for a shared year (`boundary_years_ambiguous`
shows the other reading). -/
def criteriaAt (year : Nat) : Nat :=
  if year < 1984 then 0 else if year < 2004 then 50 else if year < 2019 then 55 else 65

/-- The present criterion, 0.65 ac-ft/ac (2019). -/
def presentCriterion : Nat := 65

/-- The table's "Deficit compared to Present Criteria": present minus the rate
at construction. -/
def deficitAt (year : Nat) : Nat := presentCriterion - criteriaAt year

/-- The rows of the deficit table as printed, (criteria, deficit). -/
def tableRows : List (Nat × Nat) := [(0, 65), (50, 15), (55, 10), (65, 0)]

/-- Rows a year falls in when the printed ranges are read inclusively. -/
def rowsForYear (year : Nat) : List Nat :=
  (if year < 1984 then [0] else []) ++ (if 1984 ≤ year && year ≤ 2004 then [1] else [])
    ++ (if 2004 ≤ year && year ≤ 2019 then [2] else []) ++ (if 2019 ≤ year then [3] else [])

/-- A sub-watershed's road right-of-way by construction era: acreage in tenths
of an acre and the deficit applied, hundredths of ac-ft/ac. -/
structure EraRow where
  acresTenths : Nat
  deficitHundredths : Nat
  deriving DecidableEq, Repr

/-- "Each of those acreages are then applied to the stormwater detention rate
deficit": detention volume in thousandths of an acre-foot. -/
def EraRow.volume (r : EraRow) : Nat := r.acresTenths * r.deficitHundredths

def totalVolume (rows : List EraRow) : Nat := (rows.map EraRow.volume).sum

/-- "That dollar amount becomes the maximum contribution of mobility funds
eligible for flood control projects benefitting that sub-watershed": volume
times the regional cost per acre-foot (cents), rounded down to the cent. The
cost is a parameter: "Using Flood Control District data for projects recently
completed in and/or near that sub-watershed". -/
def maxContribution (rows : List EraRow) (costPerAcFt : Nat) : Nat :=
  totalVolume rows * costPerAcFt / 1000

/-- "If a proposed Flood Control District project expenditure decreases the
flood risk for any public roadway system or improves flooding conditions
related to a public roadway, then that project likely qualifies ... subject,
however, to the Analytical Framework." -/
def likelyQualifies (e : Expenditure) : Bool := e.helpsRoads

/-- "Caution: mobility funds may not be used to pay flood mitigation costs in
general; the expenditure must relate to roads, streets, or highways." -/
def cautionMet (e : Expenditure) : Bool := e.relatesToRoad

/-- Drainage facilities ("roadway ditches, detention ponds, conduits, channels,
drains, outlets, and green space") "are generally acceptable ... so long as
there is a connection or nexus" to a road. -/
def drainageFacilityAcceptable (nexus : Bool) : Bool := nexus

/-! ### Standardization of Benefits -/

/-- *Standardization Of Benefits*: the benefits of decreased flooding risk that
count toward the road nexus. -/
inductive Benefit where
  | roadDrainage | emergencyAccess | residentAccess
  deriving DecidableEq, Repr

/-- Each listed benefit is a roadway benefit, so a project showing any of them
"improves flooding conditions related to a public roadway". -/
def benefitHelpsRoads : Benefit → Bool
  | _ => true

/-! ### Technical Analysis And Methodology -/

/-- Roads in the Area of Influence are analysed in five categories. -/
def categories : List RoadCategory :=
  [.freewayFrontage, .tollway, .accessRoad, .majorThoroughfare, .localStreet]

/-- "That amount would not exceed the balance of eligible mobility funds for the
sub-watershed": the committee may find an amount only up to the balance. -/
def amountWithinBalance (e : Expenditure) : Bool := e.amount ≤ e.balance

/-- "Following the County Attorney's Office formal approval of the committee's
memo, mobility funds may be utilized". All the conditions together. -/
def mayUse (e : Expenditure) : Bool :=
  inScope e.source && statutoryNexus e && initialPolicyMet e && e.committeeFinding
    && e.memoApproved && amountWithinBalance e

/-- "The Flood Control District will maintain a database documenting the amount
of mobility funds eligible for each sub-watershed": the balance after a use. -/
def balanceAfter (balance amount : Nat) : Nat := balance - amount

/-! ### The text's figures -/

/-- The worked tables as printed: 518, 317 and 275 acres at 0.65, 0.2, 0.1. -/
def printedRows : List EraRow := [⟨5180, 65⟩, ⟨3170, 20⟩, ⟨2750, 10⟩]

/-- The same acreage at the deficit table's own rates: 0.65, 0.15, 0.10. -/
def tableRateRows : List EraRow := [⟨5180, 65⟩, ⟨3170, 15⟩, ⟨2750, 10⟩]

/-- "Approximate regional cost / ac-ft of detention $45,000.00". -/
def sampleCost : Nat := 45_000_00

/-- Sample, P500-04-00: miles of public road by type (local, major thoroughfare,
freeway/frontage, tollway, ramps, access roads) and the printed total. -/
def milesByType : List Nat := [45, 22, 12, 12, 8, 19]
def printedTotalMiles : Nat := 118

/-- Miles by age (pre-1984, 1984–2004, post-2004) and the printed percentages. -/
def milesByAge : List Nat := [61, 35, 24]
def printedPercents : List Nat := [51, 29, 20]

/-- The nine sub-watershed rows (pre-1984, 1984–2004, 2005–2019, post-2019), in
tenths of an acre, with each printed row total. -/
def subwatersheds : List (List Nat × Nat) :=
  [([924, 569, 353, 0], 1846), ([1150, 915, 619, 0], 2684), ([445, 137, 176, 0], 758),
   ([251, 199, 93, 0], 543), ([335, 11, 134, 0], 480), ([600, 350, 642, 0], 1592),
   ([534, 365, 237, 0], 1136), ([550, 400, 339, 0], 1289), ([388, 223, 154, 0], 765)]

/-- Column `i` of the sub-watershed table. -/
def column (i : Nat) : Nat := (subwatersheds.map fun (r, _) => r.getD i 0).sum

/-! ## 3. Statements and proofs -/

def countyCites : List (Nat × String) :=
  [(16, "*Background"), (16, "Initial_Policy"),
   (16, "Development_Of_The_Analytical_Framework_For_A_Given_Project"),
   (16, "Qualification_For_Nexus_To_Mobility_-_Atlas_14"),
   (16, "Standardization_Of_Benefits"), (16, "Technical_Analysis_And_Methodology"),
   (16, "Sample_Project_Data_-_HCFCD_Project_P500-04-00")]

#guard countyCitesExist countyCites

def cites : List (Code × String) := [(.TN, "284.0031")]

#guard citesExist cites

/-- The deficit table is internally consistent: each deficit is 0.65 minus the
criterion. -/
theorem deficit_table_consistent :
    tableRows.all (fun (c, d) => c + d == presentCriterion) = true := by decide

/-- The deficit function agrees with the table for one year inside each era. -/
theorem deficits_by_era :
    deficitAt 1970 = 65 ∧ deficitAt 1990 = 15 ∧ deficitAt 2010 = 10 ∧ deficitAt 2020 = 0 := by
  decide

/-- **The illustration uses 0.2, not 0.15, for 1984–2004.** Its figures check out
with 0.2 (427.6 ac-ft, $19,242,000), and 0.2 is not a deficit in the table. -/
theorem illustration_uses_point_two :
    totalVolume printedRows = 427_600 ∧ maxContribution printedRows sampleCost = 19_242_000_00
    ∧ ¬ (tableRows.any fun (_, d) => d == 20) = true := by decide

/-- With the table's 0.15 the maximum contribution is $18,528,750: the printed
figure is $713,250 too high. -/
theorem illustration_overstates :
    maxContribution tableRateRows sampleCost = 18_528_750_00
    ∧ maxContribution printedRows sampleCost - maxContribution tableRateRows sampleCost
      = 713_250_00 := by decide

/-- A road built in 2004 or 2019 falls in two rows of the printed table. -/
theorem boundary_years_ambiguous :
    rowsForYear 2004 = [1, 2] ∧ rowsForYear 2019 = [2, 3] ∧ rowsForYear 2010 = [2] := by decide

/-- The maximum contribution never falls when the deficit is larger. -/
theorem contribution_monotone (a d₁ d₂ c : Nat) (h : d₁ ≤ d₂) :
    maxContribution [⟨a, d₁⟩] c ≤ maxContribution [⟨a, d₂⟩] c := by
  simp [maxContribution, totalVolume, EraRow.volume]
  exact Nat.div_le_div_right (Nat.mul_le_mul_right c (Nat.mul_le_mul_left a h))

/-- Roads built since 2019 earn nothing. -/
theorem current_roads_earn_nothing (y : Nat) (h : 2019 ≤ y) : deficitAt y = 0 := by
  simp [deficitAt, criteriaAt, presentCriterion]
  split <;> (try split) <;> (try split) <;> omega

/-- **Road miles disagree.** By type 118 miles; by age 120; the percentages are
of 120. -/
theorem road_miles_disagree :
    milesByType.sum = printedTotalMiles ∧ milesByAge.sum = 120
    ∧ (milesByAge.map fun m => (m * 100 + 60) / 120) = printedPercents
    ∧ (milesByAge.map fun m => (m * 100 + 59) / 118) ≠ printedPercents := by decide

/-- Each sub-watershed row adds to its printed total; the columns add to 517.7,
316.9 and 274.7 acres, 1,109.3 in all, against 1,110 in the deficit table. -/
theorem acreage_rounding :
    subwatersheds.all (fun (r, t) => r.sum == t) = true
    ∧ column 0 = 5177 ∧ column 1 = 3169 ∧ column 2 = 2747 ∧ column 3 = 0
    ∧ (subwatersheds.map (·.2)).sum = 11093 ∧ 5180 + 3170 + 2750 = 11100 := by decide

/-- The committee has six members, five technical; OMB alone is not technical. -/
theorem committee_size : committeeSize = 6 ∧ technicalSeats = 5 ∧ technical .omb = false := by
  decide

/-- No use without the County Attorney: neither the prior finding nor the memo
approval can be skipped. -/
theorem no_use_without_county_attorney (e : Expenditure)
    (h : e.countyAttorneyFinding = false ∨ e.memoApproved = false) : mayUse e = false := by
  rcases h with h | h <;> simp [mayUse, initialPolicyMet, h]

/-- METRO sales tax money is outside this policy whatever else holds. -/
theorem metro_out_of_scope (e : Expenditure) (h : e.source = .metroSalesTax) : mayUse e = false := by
  simp [mayUse, inScope, h]

/-- General flood mitigation with no road connection is never funded, even if it
"likely qualifies" by helping roads indirectly. -/
theorem caution (e : Expenditure) (h : e.relatesToRoad = false) : mayUse e = false := by
  simp [mayUse, statutoryNexus, h]

/-- A use never takes more than the sub-watershed balance. -/
theorem within_balance (e : Expenditure) (h : mayUse e = true) : e.amount ≤ e.balance := by
  simp [mayUse, amountWithinBalance] at h; exact h.2

/-- Every listed benefit is a roadway benefit. -/
theorem benefits_count (b : Benefit) : benefitHelpsRoads b = true := by cases b <;> rfl

example : categories.length = 5 := by decide

example : mayUse ⟨.tollRoadSurplus, true, true, true, true, true, 5_000_000_00, 19_242_000_00⟩
    = true := by decide

example : balanceAfter 19_242_000_00 5_000_000_00 = 14_242_000_00 := by decide

end TxLaw.Harris.Rules.InvestmentMobilityAtlas14
