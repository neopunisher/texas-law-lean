import TxLaw.Rules.Core

/-!
# Election Code §§ 172.024–172.025: primary filing fees and petitions in lieu

A candidate for a place on the general primary ballot must file an application
"accompanied by the appropriate filing fee or a petition in lieu of the filing
fee" (§ 172.021(b)). § 172.024(a) is the fee schedule; § 172.025 sets the
minimum number of signatures on the petition in lieu.

Modelled:
* § 172.024(a)(1)–(17), one definition per subdivision, money in cents.
* § 172.025(1)–(2), the minimum in hundredths of a signature, so that "two
  percent" and "20 percent" are exact; and the whole number of signatures
  that meets it.
* § 172.021(e), because it changes § 172.025's number: for the offices in
  § 172.024(a)(8), (10), (12), and a justice of the peace in a county of more
  than 1.5 million, the petition in lieu needs 250 more signatures, and a
  candidate who pays the fee must also file a 250-signature petition.
* The Fifteenth Court of Appeals, apart from the other courts of appeals: its
  district is all the counties of the state (Government Code § 22.201(p)), so
  its justices are voted on statewide and hold a "statewide office"
  (§ 1.005(19)) for § 172.025(1).

Not modelled: § 172.024(b) (a fee replaced after a court judgment);
§ 172.021(g) (50 signatures from each court of appeals district for Supreme
Court and Court of Criminal Appeals candidates who pay the fee); whether a
signature is valid (§ 141.062 and the rest of Chapter 141); party offices
(§ 172.021(b) forbids a fee for county or precinct chair); the presidential
primary; how the gubernatorial vote is counted for a district drawn after
that election; the combined county offices of § 52.092(e), such as "district
and county clerk" (7) and "sheriff and tax assessor-collector" (10), which have
no constructor of their own (whether they fall under (a)(14) or (a)(17) is not
decided here).

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.EL.PrimaryFilingFeeAndPetition

/-! ## 1. Types -/

/-- The offices the fee schedule of § 172.024(a) names, in its order:
(1) U.S. senator; (2) "office elected statewide, except United States
senator"; (3)–(6) U.S. representative, state senator, state representative,
State Board of Education; (7)–(8) chief justice or justice, court of appeals
(the Fifteenth Court of Appeals has its own constructor, because of
§ 172.025); (9)–(10) district, criminal district and family district judges (§ 52.092(d)(6)–(8));
(11)–(12) statutory county court judge; (13) district attorney, criminal
district attorney, "county attorney performing the duties of a district
attorney"; (14) the seven county offices named there, the last being "judge,
constitutional county court"; (15) justice of the peace, constable; (16)
county surveyor; (17) any other "office of the county government", e.g. a
county attorney who does not perform the duties of a district attorney. -/
inductive Office where
  | usSenator | otherStatewide
  | usRepresentative | stateSenator | stateRepresentative | sboeMember
  /-- A chief justice or justice of any court of appeals but the Fifteenth. -/
  | courtOfAppealsJustice
  /-- A chief justice or justice of the Fifteenth Court of Appeals. -/
  | fifteenthCourtOfAppealsJustice
  | districtJudge | criminalDistrictJudge | familyDistrictJudge
  | statutoryCountyCourtJudge
  | districtAttorney | criminalDistrictAttorney | countyAttorneyActingAsDA
  | countyCommissioner | districtClerk | countyClerk | sheriff | taxAssessorCollector
  | countyTreasurer | constitutionalCountyJudge
  | justiceOfThePeace | constable
  | countySurveyor
  | otherCountyOffice
  deriving DecidableEq, Repr

/-- The two kinds of office § 172.025 distinguishes. -/
inductive Level where
  /-- § 172.025(1): "a statewide office" (§ 1.005(19)). -/
  | statewide
  /-- § 172.025(2): "a district, county, or precinct office" (§ 1.005(3)–(4)). -/
  | districtCountyPrecinct
  deriving DecidableEq, Repr

/-- "'Statewide office' means an office of the federal or state government
that is voted on statewide" (§ 1.005(19)): the offices of (a)(1) and (a)(2),
and a justice of the Fifteenth Court of Appeals, whose district "is composed of
all counties in this state" (Government Code § 22.201(p)) although the fee is
in (a)(8). § 52.092(d) lists court of appeals justices among district offices,
but only for the order of the ballot; § 1.005(4) defines a district office as
one "not voted on statewide". Every other office in the schedule is a district,
county or precinct office. -/
def Office.level : Office → Level
  | .usSenator | .otherStatewide | .fifteenthCourtOfAppealsJustice => .statewide
  | _ => .districtCountyPrecinct

/-- What the fee schedule asks about besides the office. -/
structure Facts where
  /-- The office sought. -/
  office : Office
  /-- Population of the county: the county the office serves for (a)(11),
  (a)(12), (a)(14), (a)(15) and § 172.021(e); for (a)(10), the county that
  contains the judicial district. -/
  countyPopulation : Nat := 0
  /-- (a)(10): the judicial district is "wholly contained in" that county. -/
  districtWhollyInCounty : Bool := false
  /-- (a)(8): population of the most populous county "wholly or partly
  situated" in the court of appeals district. For the Fifteenth Court of
  Appeals, whose district is every county, the most populous county in the
  state. -/
  largestCountyInAppealsDistrict : Nat := 0
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause

### § 172.024(a): the fee schedule

Each definition gives `some fee` when its subdivision applies, else `none`.
`$1,250` is `1_250_00`. -/

/-- (a)(1): "United States senator ... $5,000" -/
def a1 (f : Facts) : Option Cents := if f.office = .usSenator then some 5_000_00 else none

/-- (a)(2): "office elected statewide, except United States senator ... 3,750".
**A choice:** a justice of the Fifteenth Court of Appeals is elected statewide
and is also a "justice of a court of appeals" under (a)(7)–(8). (7)–(8), which
name the office, are read as governing over the general words of (2)
(Government Code § 311.026(b), applied by § 1.003(a)), so (2) takes only the
other statewide offices. `a2Literal` is the other reading. -/
def a2 (f : Facts) : Option Cents := if f.office = .otherStatewide then some 3_750_00 else none

/-- (a)(3): "United States representative ... 3,125" -/
def a3 (f : Facts) : Option Cents := if f.office = .usRepresentative then some 3_125_00 else none

/-- (a)(4): "state senator ... 1,250" -/
def a4 (f : Facts) : Option Cents := if f.office = .stateSenator then some 1_250_00 else none

/-- (a)(5): "state representative ... 750" -/
def a5 (f : Facts) : Option Cents := if f.office = .stateRepresentative then some 750_00 else none

/-- (a)(6): "member, State Board of Education ... 300" -/
def a6 (f : Facts) : Option Cents := if f.office = .sboeMember then some 300_00 else none

/-- (a)(8)'s condition: "a county with a population of more than 1.2
million is wholly or partly situated" in the court of appeals district. -/
def bigAppealsDistrict (f : Facts) : Bool := 1_200_000 < f.largestCountyInAppealsDistrict

/-- "chief justice or justice, court of appeals": (a)(7)–(8) reach every court
of appeals, the Fifteenth included. -/
def isAppealsJustice (o : Office) : Bool :=
  o == .courtOfAppealsJustice || o == .fifteenthCourtOfAppealsJustice

/-- (a)(7): "chief justice or justice, court of appeals, other than a justice
specified by Subdivision (8) ... 1,875" -/
def a7 (f : Facts) : Option Cents :=
  if isAppealsJustice f.office ∧ !bigAppealsDistrict f then some 1_875_00 else none

/-- (a)(8): a court of appeals in whose district a county of more than 1.2
million is wholly or partly situated "... 2,500" -/
def a8 (f : Facts) : Option Cents :=
  if isAppealsJustice f.office ∧ bigAppealsDistrict f then some 2_500_00 else none

/-- (a)(10)'s condition: "a judicial district wholly contained in a county
with a population of more than 1.5 million". -/
def bigWhollyContained (f : Facts) : Bool :=
  f.districtWhollyInCounty && 1_500_000 < f.countyPopulation

/-- (a)(10): "district or criminal district judge of a court in a judicial
district wholly contained in a county with a population of more than 1.5
million ... 2,500". A family district judge is not covered: (10) names
"criminal district judge" beside "district judge", so "district judge" alone
does not take in other kinds, and § 52.092(d)(6)–(8), cited by (a)(9), lists
district, criminal district and family district judge as three offices. The
broad reading `a10Broad` is a disfavoured alternative this wording rules out. -/
def a10 (f : Facts) : Option Cents :=
  if (f.office = .districtJudge ∨ f.office = .criminalDistrictJudge) ∧ bigWhollyContained f
  then some 2_500_00 else none

/-- (a)(9): "district judge or judge specified by Section 52.092(d) for which
this schedule does not otherwise prescribe a fee ... 1,500". **A choice:** the
closing "for which this schedule does not otherwise prescribe a fee" qualifies
"district judge" too, so (9) yields to (10). Read with the last-antecedent
rule it would not (`a9LastAntecedent`); (10) is the specific provision and
would govern anyway, so this records a reading, not a conflict. Of the judges
in § 52.092(d), the court of appeals justices have (7)–(8); what is left is
district, criminal district and family district judges. -/
def a9 (f : Facts) : Option Cents :=
  if (f.office = .districtJudge ∨ f.office = .criminalDistrictJudge
        ∨ f.office = .familyDistrictJudge) ∧ (a10 f).isNone
  then some 1_500_00 else none

/-- (a)(12)'s condition: "a county with a population of more than 1.5 million". -/
def bigCounty (f : Facts) : Bool := 1_500_000 < f.countyPopulation

/-- (a)(11): "judge, statutory county court, other than a judge specified by
Subdivision (12) ... 1,500" -/
def a11 (f : Facts) : Option Cents :=
  if f.office = .statutoryCountyCourtJudge ∧ !bigCounty f then some 1_500_00 else none

/-- (a)(12): "judge of a statutory county court in a county with a population
of more than 1.5 million ... 2,500" -/
def a12 (f : Facts) : Option Cents :=
  if f.office = .statutoryCountyCourtJudge ∧ bigCounty f then some 2_500_00 else none

/-- (a)(13): "district attorney, criminal district attorney, or county attorney
performing the duties of a district attorney ... 1,250" -/
def a13 (f : Facts) : Option Cents :=
  if f.office = .districtAttorney ∨ f.office = .criminalDistrictAttorney
      ∨ f.office = .countyAttorneyActingAsDA then some 1_250_00 else none

/-- The offices named in (a)(14). -/
def in14 : Office → Bool
  | .countyCommissioner | .districtClerk | .countyClerk | .sheriff
  | .taxAssessorCollector | .countyTreasurer | .constitutionalCountyJudge => true
  | _ => false

/-- (a)(14)(A): "county with a population of 200,000 or more ... 1,250" -/
def a14A (f : Facts) : Option Cents :=
  if in14 f.office ∧ 200_000 ≤ f.countyPopulation then some 1_250_00 else none

/-- (a)(14)(B): "county with a population of under 200,000 ... 750" -/
def a14B (f : Facts) : Option Cents :=
  if in14 f.office ∧ f.countyPopulation < 200_000 then some 750_00 else none

/-- The offices named in (a)(15): "justice of the peace or constable". -/
def in15 (o : Office) : Bool := o == .justiceOfThePeace || o == .constable

/-- (a)(15)(A): "county with a population of 200,000 or more ... 1,000" -/
def a15A (f : Facts) : Option Cents :=
  if in15 f.office ∧ 200_000 ≤ f.countyPopulation then some 1_000_00 else none

/-- (a)(15)(B): "county with a population of under 200,000 ... 375" -/
def a15B (f : Facts) : Option Cents :=
  if in15 f.office ∧ f.countyPopulation < 200_000 then some 375_00 else none

/-- (a)(16): "county surveyor ... 75" -/
def a16 (f : Facts) : Option Cents := if f.office = .countySurveyor then some 75_00 else none

/-- (a)(17): "office of the county government for which this schedule does
not otherwise prescribe a fee ... 750". The proviso is not tested here: it is
enforced by the caller choosing `otherCountyOffice` only for an office that
(1)–(16) do not name. -/
def a17 (f : Facts) : Option Cents := if f.office = .otherCountyOffice then some 750_00 else none

/-- Every fee the schedule prescribes for these facts. -/
def applicable (f : Facts) : List Cents :=
  [a1 f, a2 f, a3 f, a4 f, a5 f, a6 f, a7 f, a8 f, a9 f, a10 f, a11 f, a12 f, a13 f,
   a14A f, a14B f, a15A f, a15B f, a16 f, a17 f].filterMap id

/-- The filing fee. `fee_exactly_one` shows the schedule gives exactly one
fee for every office, so taking the first is no choice. -/
def fee (f : Facts) : Cents := (applicable f).headD 0

/-- The other reading of (a)(2), kept for comparison: "office elected
statewide" takes in the Fifteenth Court of Appeals too. -/
def a2Literal (f : Facts) : Option Cents :=
  if f.office = .fifteenthCourtOfAppealsJustice then some 3_750_00 else a2 f

/-- The other reading of (a)(9): "district judge" stands alone and only
"judge specified by Section 52.092(d)" carries the "does not otherwise
prescribe" proviso. -/
def a9LastAntecedent (f : Facts) : Option Cents :=
  if f.office = .districtJudge then some 1_500_00 else a9 f

/-- A disfavoured reading of (a)(10), kept only for comparison: a family
district judge is a "district judge". The separate naming of "criminal
district judge" in (10) and § 52.092(d)(6)–(8) rule it out. -/
def a10Broad (f : Facts) : Option Cents :=
  if (f.office = .districtJudge ∨ f.office = .criminalDistrictJudge
        ∨ f.office = .familyDistrictJudge) ∧ bigWhollyContained f
  then some 2_500_00 else none

/-! ### § 172.025: signatures on a petition in lieu of the fee

`V` is "the total vote received in the district, county, or precinct, as
applicable, by all the candidates for governor in the most recent
gubernatorial general election". Minimums are in **hundredths of a
signature**, so two percent of `V` is exactly `2 * V`. -/

/-- (1): "5,000, for a statewide office" -/
def s1 : Nat := 5_000 * 100

/-- (2)(A): "500" -/
def s2A : Nat := 500 * 100

/-- (2)(B): "two percent of the total vote" -/
def s2B (V : Nat) : Nat := 2 * V

/-- (2)(B)(i): "50" -/
def s2Bi : Nat := 50 * 100

/-- (2)(B)(ii): "20 percent of that total vote" -/
def s2Bii (V : Nat) : Nat := 20 * V

/-- (2)(B), the proviso: "unless that number is under 50". **A choice:**
"that number" is two percent of the vote. `that_number_readings_agree` shows
the candidate antecedent "the lesser of (A) and (B)" gives the same test. A
third grammatical candidate, "the total vote" itself, is rejected: if the
proviso applied only when fewer than 50 voted, 20 percent of the vote would be
under 10 and (i) "50" would never operate (`total_vote_reading_idles_i`); and
(ii) says "that total vote" where it means the vote, setting it apart from
"that number". That reading would also give different answers
(`total_vote_reading_differs`). -/
def under50 (V : Nat) : Bool := s2B V < s2Bi

/-- (2): "the lesser of (A) 500; or (B) two percent ..., unless that number is
under 50, in which case ... the lesser of (i) 50; or (ii) 20 percent". -/
def s2 (V : Nat) : Nat :=
  if under50 V then min s2Bi (s2Bii V) else min s2A (s2B V)

/-- The minimum for an office, in hundredths of a signature. -/
def minimumHundredths (o : Office) (V : Nat) : Nat :=
  match o.level with
  | .statewide => s1
  | .districtCountyPrecinct => s2 V

/-- A petition with `count` valid signatures has "the minimum number": it is
at least the minimum, compared exactly. **A choice:** the fractional minimum
(two or 20 percent of the vote) is compared exactly and not rounded first, to
nearest or down, because the text gives no rounding rule. So 2,501 votes
need 51 signatures (`fifty_is_short_at_2501`); `meets_iff_required` gives the
whole-signature form. -/
def meets (o : Office) (V count : Nat) : Bool := minimumHundredths o V ≤ 100 * count

/-- The fewest whole signatures that meet the minimum: the minimum rounded up. -/
def required (o : Office) (V : Nat) : Nat := (minimumHundredths o V + 99) / 100

/-- The rejected reading of the proviso, kept for comparison: "that number" is
the total vote. -/
def s2TotalVote (V : Nat) : Nat :=
  if V < 50 then min s2Bi (s2Bii V) else min s2A (s2B V)

/-! ### § 172.021(e): the extra 250 signatures for some judicial offices -/

/-- § 172.021(e): "an office specified by Section 172.024(a)(8), (10), or (12),
or ... justice of the peace in a county with a population of more than 1.5
million". -/
def e021 (f : Facts) : Bool :=
  (a8 f).isSome || (a10 f).isSome || (a12 f).isSome
    || (f.office == .justiceOfThePeace && 1_500_000 < f.countyPopulation)

/-- § 172.021(e): a candidate covered by (e) who files the petition in lieu of
the fee needs "the minimum number of signatures ... increased by 250". -/
def requiredInLieu (f : Facts) (V : Nat) : Nat :=
  required f.office V + (if e021 f then 250 else 0)

/-- § 172.021(e): a covered candidate "who chooses to pay the filing fee must
also" file a petition with at least 250 signatures. -/
def requiredWithFee (f : Facts) : Nat := if e021 f then 250 else 0

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.EL, "172.024"), (.EL, "172.025"), (.EL, "172.021"), (.EL, "141.062"),
   (.EL, "52.092"), (.EL, "1.005"), (.EL, "1.003"), (.GV, "22.201"), (.GV, "311.026")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The fee schedule -/

-- The schedule's definitions unfold by `simp` in the proofs below.
attribute [local simp] fee applicable a1 a2 a3 a4 a5 a6 a7 a8 a9 a10 a11 a12 a13 a14A a14B
  a15A a15B a16 a17 in14 in15 isAppealsJustice bigAppealsDistrict bigWhollyContained bigCounty

/-- **The schedule leaves no gap and does not overlap**, under the choices
recorded at (a)(2), (a)(9) and (a)(10): every office and population gets
exactly one fee. The population pairs (7)/(8), (11)/(12), (14)(A)/(B) and
(15)(A)/(B) meet exactly at their thresholds. -/
theorem fee_exactly_one (f : Facts) : (applicable f).length = 1 := by
  rcases f with ⟨o, p, w, l⟩
  cases o <;> cases w <;>
    simp <;>
    (repeat' split) <;> simp_all <;> omega

/-- The 200,000 line of (a)(14) and (a)(15): a sheriff's fee goes from $750 to
$1,250 and a constable's from $375 to $1,000 at exactly 200,000. -/
theorem threshold_200k :
    fee { office := .sheriff, countyPopulation := 199_999 } = 750_00 ∧
    fee { office := .sheriff, countyPopulation := 200_000 } = 1_250_00 ∧
    fee { office := .constable, countyPopulation := 199_999 } = 375_00 ∧
    fee { office := .constable, countyPopulation := 200_000 } = 1_000_00 := by
  simp

/-- A larger county never means a lower fee, for any office, everything else
held fixed. -/
theorem fee_monotone_in_population (f : Facts) (p q : Nat) (h : p ≤ q) :
    fee { f with countyPopulation := p } ≤ fee { f with countyPopulation := q } := by
  rcases f with ⟨o, _, w, l⟩
  cases o <;> cases w <;>
    simp <;>
    (repeat' split) <;> simp_all <;> omega

/-- (a)(8) says "wholly or partly situated"; (a)(10) says "wholly contained".
In a two-county district that includes a county of 2 million, a court of
appeals justice pays $2,500 under (8), but a district judge pays $1,500 under
(9), because the judicial district is not wholly in that county. -/
theorem wholly_or_partly_vs_wholly :
    fee { office := .courtOfAppealsJustice, largestCountyInAppealsDistrict := 2_000_000 }
      = 2_500_00 ∧
    fee { office := .districtJudge, countyPopulation := 2_000_000,
          districtWhollyInCounty := false } = 1_500_00 := by
  simp

/-- **Two readings of (a)(9).** Read with the last-antecedent rule, (9) gives
every district judge $1,500 while (10) gives a district judge in a large
wholly-contained district $2,500, so two fees would apply. The reading in
`a9` (the proviso governs the whole phrase), or specific-over-general, gives
$2,500 alone. -/
theorem a9_last_antecedent_overlaps :
    ∃ f : Facts, a9LastAntecedent f = some 1_500_00 ∧ a10 f = some 2_500_00 ∧ a9 f = none :=
  ⟨{ office := .districtJudge, countyPopulation := 2_000_000, districtWhollyInCounty := true },
   by simp [a9LastAntecedent]⟩

/-- What the disfavoured broad reading of (a)(10) would change. A family
district judge whose district is wholly within a county of 2 million pays
$1,500 under (9); the text settles this (see `a10`: (10)'s separate naming of
"criminal district judge" and § 52.092(d)(6)–(8)). Only under `a10Broad`,
which that wording rules out, would the fee be $2,500. Not a gap in the text. -/
theorem family_district_judge_broad_reading_differs :
    ∃ f : Facts, fee f = 1_500_00 ∧ a10Broad f = some 2_500_00 :=
  ⟨{ office := .familyDistrictJudge, countyPopulation := 2_000_000,
     districtWhollyInCounty := true },
   by simp [a10Broad]⟩

/-- **The Fifteenth Court of Appeals.** Its justices are voted on statewide, so
both the words of (a)(2) and (a)(8) reach them; `fee` takes (a)(8). The office
is statewide for § 172.025(1) either way: 5,000 signatures, plus the 250 of
§ 172.021(e) because the office is one "specified by Section 172.024(a)(8)". -/
theorem fifteenth_court_two_fees :
    let f : Facts := { office := .fifteenthCourtOfAppealsJustice,
                       largestCountyInAppealsDistrict := 4_700_000 }
    a2Literal f = some 3_750_00 ∧ a8 f = some 2_500_00 ∧ fee f = 2_500_00 ∧
      requiredInLieu f 8_000_000 = 5_250 ∧ requiredWithFee f = 250 := by
  decide

/-! ### The petition in lieu -/

/-- A whole number of signatures meets the exact minimum exactly when it is at
least `required`: the minimum computed two ways agrees. -/
theorem meets_iff_required (o : Office) (V count : Nat) :
    meets o V count = true ↔ required o V ≤ count := by
  simp only [meets, required, decide_eq_true_eq]
  omega

/-- A statewide office always needs 5,000. -/
theorem statewide_needs_5000 (o : Office) (h : o.level = .statewide) (V : Nat) :
    required o V = 5_000 := by
  simp [required, minimumHundredths, h, s1]

/-- The two branches of (2), as arithmetic (a helper for the proofs below). -/
theorem s2_cases (V : Nat) :
    (2 * V < 5_000 ∧ s2 V = min 5_000 (20 * V)) ∨ (5_000 ≤ 2 * V ∧ s2 V = min 50_000 (2 * V)) := by
  by_cases hv : 2 * V < 5_000
  · left; simp [s2, under50, s2B, s2Bi, s2Bii, hv]
  · right; simp [s2, under50, s2A, s2B, s2Bi, hv]; omega

/-- **For a district, county or precinct office the requirement never exceeds
500**, however large the gubernatorial vote. -/
theorem local_at_most_500 (o : Office) (h : o.level = .districtCountyPrecinct) (V : Nat) :
    required o V ≤ 500 := by
  simp only [required, minimumHundredths, h]
  rcases s2_cases V with ⟨_, e⟩ | ⟨_, e⟩ <;> rw [e] <;> omega

/-- More votes for governor never lower the requirement. -/
theorem required_monotone (o : Office) (V W : Nat) (h : V ≤ W) :
    required o V ≤ required o W := by
  simp only [required, minimumHundredths]
  cases o.level
  · exact Nat.le_refl _
  · show (s2 V + 99) / 100 ≤ (s2 W + 99) / 100
    rcases s2_cases V with ⟨_, e⟩ | ⟨_, e⟩ <;> rcases s2_cases W with ⟨_, e'⟩ | ⟨_, e'⟩ <;>
      rw [e, e'] <;> omega

/-- "Unless that number is under 50": whether "that number" is two percent of
the vote or the lesser of 500 and two percent, the test comes out the same,
since 500 is not under 50. -/
theorem that_number_readings_agree (V : Nat) :
    under50 V = decide (min s2A (s2B V) < s2Bi) := by
  simp only [under50, s2A, s2B, s2Bi]
  by_cases h : 2 * V < 50 * 100
  · have : min (500 * 100) (2 * V) < 50 * 100 := by omega
    simp [h, this]
  · have : ¬ min (500 * 100) (2 * V) < 50 * 100 := by omega
    simp [h, this]

/-- Why "that number" is not "the total vote": under that reading the proviso
applies only below 50 votes, where 20 percent of the vote (under 10) is always
less than 50, so (i) "50" would have no effect. -/
theorem total_vote_reading_idles_i (V : Nat) (h : V < 50) :
    s2TotalVote V = s2Bii V := by
  simp only [s2TotalVote, s2Bi, s2Bii, h, ite_true]
  omega

/-- The rejected "total vote" reading would change answers: at 1,000 votes it
needs 20 signatures (two percent, no floor), the reading taken needs 50. -/
theorem total_vote_reading_differs :
    s2TotalVote 1_000 = 20 * 100 ∧ s2 1_000 = 50 * 100 := by
  simp [s2TotalVote, s2, under50, s2A, s2B, s2Bi, s2Bii]

/-- The proviso of (2)(B) never lowers the number (2)(A)–(B) alone would
give: below 2,500 votes the "floor" of the lesser of 50 and 20 percent is at
least two percent. -/
theorem proviso_never_lowers (V : Nat) : min s2A (s2B V) ≤ s2 V := by
  simp only [s2A, s2B]
  rcases s2_cases V with ⟨_, e⟩ | ⟨_, e⟩ <;> rw [e] <;> omega

/-- The floor band: from 250 to 2,499 gubernatorial votes, a district, county
or precinct office needs exactly 50 signatures, though two percent of the
vote is below 50. -/
theorem floor_band (o : Office) (h : o.level = .districtCountyPrecinct) (V : Nat)
    (h₁ : 250 ≤ V) (h₂ : V < 2_500) : required o V = 50 := by
  simp only [required, minimumHundredths, h]
  rcases s2_cases V with ⟨_, e⟩ | ⟨_, e⟩ <;> rw [e] <;> omega

/-- Boundary witnesses near the 50 floor, for a county office.
* 245 votes: 20 percent is 49, so 49 signatures.
* 249 votes: 20 percent is 49.8, so 50 whole signatures.
* 2,499 votes: two percent is 49.98, under 50, so the lesser of 50 and 499.8: 50.
* 2,500 votes: two percent is exactly 50, not under 50: 50.
* 2,501 votes: two percent is 50.02, so 51 whole signatures.
* 25,000 and 25,001 votes: the 500 cap. -/
theorem boundary_witnesses :
    required .sheriff 245 = 49 ∧ required .sheriff 249 = 50 ∧
    required .sheriff 2_499 = 50 ∧ required .sheriff 2_500 = 50 ∧
    required .sheriff 2_501 = 51 ∧ required .sheriff 25_000 = 500 ∧
    required .sheriff 25_001 = 500 := by
  decide

/-- At 2,501 votes, a petition with 50 signatures falls short of "two percent"
(50.02) and one with 51 meets it. -/
theorem fifty_is_short_at_2501 :
    meets .sheriff 2_501 50 = false ∧ meets .sheriff 2_501 51 = true := by decide

/-- Read literally, where no one voted for governor the § 172.025(2) minimum
is the lesser of 50 and 20 percent of zero: no signatures at all. -/
theorem zero_vote_zero_signatures (o : Office) (h : o.level = .districtCountyPrecinct) :
    required o 0 = 0 := by
  simp [required, minimumHundredths, h, s2, under50, s2B, s2Bi, s2Bii]

/-! ### § 172.021(e) on top of § 172.025 -/

/-- The 500 ceiling is § 172.025's alone. § 172.021(e) expressly adds 250 for
some judicial offices, so a district judge in a large single-county district
needs 750 signatures in lieu of the fee. Not a conflict: (e) says the
§ 172.025 number "is increased by 250". -/
theorem in_lieu_can_reach_750 :
    requiredInLieu { office := .districtJudge, countyPopulation := 2_000_000,
                     districtWhollyInCounty := true } 30_000 = 750 := by
  simp [requiredInLieu, e021, required, minimumHundredths, Office.level, s2, under50, s2A,
    s2B, s2Bi]

/-- With § 172.021(e), a district, county or precinct office never needs more
than 750 signatures in lieu of the fee. -/
theorem in_lieu_at_most_750 (f : Facts) (h : f.office.level = .districtCountyPrecinct)
    (V : Nat) : requiredInLieu f V ≤ 750 := by
  have := local_at_most_500 f.office h V
  simp only [requiredInLieu]
  split <;> omega

/-- The two population lines for a justice of the peace differ: the fee rises
at 200,000 (§ 172.024(a)(15)), the extra petition starts above 1.5 million
(§ 172.021(e)). At exactly 1.5 million the fee is $1,000 and no petition is
needed with it; one more resident adds a 250-signature petition. -/
theorem jp_two_thresholds :
    fee { office := .justiceOfThePeace, countyPopulation := 1_500_000 } = 1_000_00 ∧
    requiredWithFee { office := .justiceOfThePeace, countyPopulation := 1_500_000 } = 0 ∧
    fee { office := .justiceOfThePeace, countyPopulation := 1_500_001 } = 1_000_00 ∧
    requiredWithFee { office := .justiceOfThePeace, countyPopulation := 1_500_001 } = 250 := by
  simp [requiredWithFee, e021]

/-! ### Worked cases -/

-- A U.S. Senate candidate: $5,000, or 5,000 signatures.
example : fee { office := .usSenator } = 5_000_00 := by simp
example : required .usSenator 8_000_000 = 5_000 := by decide
-- A court of appeals justice in a district with no county over 1.2 million: $1,875.
example : fee { office := .courtOfAppealsJustice, largestCountyInAppealsDistrict := 1_200_000 }
    = 1_875_00 := by simp
-- A Fifteenth Court of Appeals justice: statewide, so 5,000 signatures and not 500.
#guard required .fifteenthCourtOfAppealsJustice 8_000_000 = 5_000
#guard requiredInLieu { office := .fifteenthCourtOfAppealsJustice,
                        largestCountyInAppealsDistrict := 4_700_000 } 8_000_000 = 5_250
-- A county surveyor in a county where 10,000 voted for governor: $75, or 200 signatures.
example : fee { office := .countySurveyor } = 75_00 := by simp
example : required .countySurveyor 10_000 = 200 := by decide

namespace CaseLaw

/-- `a9` and so `fee` for a district judge in a large single-county district;
compare `a9LastAntecedent`. -/
def a9ProvisoScope : OpenQuestion where
  sections := [(.EL, "172.024")]
  question := "In § 172.024(a)(9), does \"for which this schedule does not otherwise \
    prescribe a fee\" qualify \"district judge\" as well as \"judge specified by Section \
    52.092(d)\", so that a district judge covered by (a)(10) pays only the (a)(10) fee?"
  assumed := "Yes: the proviso qualifies both, so (a)(9) yields to (a)(10) (`a9`, `fee`); \
    specific-over-general would give the same fee under the last-antecedent reading \
    (`a9LastAntecedent`)."

/-- `a2`, and so `fee` for the Fifteenth Court of Appeals; compare `a2Literal`. -/
def fifteenthCourtFee : OpenQuestion where
  sections := [(.EL, "172.024"), (.GV, "22.201"), (.GV, "311.026")]
  question := "Is the filing fee for a justice of the Fifteenth Court of Appeals, who is \
    elected statewide, the $3,750 of § 172.024(a)(2) for an office elected statewide or \
    the court of appeals fee of § 172.024(a)(7)-(8)?"
  assumed := "The court of appeals fee (`a8`, `fee`): the specific words govern the \
    general ones (GV 311.026(b)); (a)(2) read literally is `a2Literal`."

/-- `under50` and `s2`; compare `s2TotalVote`. -/
def thatNumberAntecedent : OpenQuestion where
  sections := [(.EL, "172.025")]
  question := "In § 172.025(2)(B), what does \"unless that number is under 50\" refer to: \
    two percent of the total gubernatorial vote, or the total vote itself?"
  assumed := "Two percent of the total vote (`under50`, `s2`); reading it as the total vote \
    (`s2TotalVote`) would leave (i) \"50\" without effect."

/-- `meets` and `required`. -/
def fractionalMinimum : OpenQuestion where
  sections := [(.EL, "172.025")]
  question := "When two percent or 20 percent of the vote under § 172.025(2)(B) is not a \
    whole number, is the minimum number of signatures rounded (up, down or to nearest) \
    before comparison?"
  assumed := "No rounding: the petition must have at least the exact fractional minimum, \
    so the required whole number is that minimum rounded up (`meets`, `required`)."

theorem fifteenthCourtFee_settled : Settled fifteenthCourtFee := sorry
theorem a9ProvisoScope_settled : Settled a9ProvisoScope := sorry

def thatNumberAntecedent_statute : StatuteAnswer thatNumberAntecedent where
  citation := "Tex. Elec. Code § 172.025(2)(B)"
  code := .EL
  sect := "172.025"
  words := "unless that number is under 50, in which case the required number of signatures is the \
    lesser of: (i) 50; or (ii) 20 percent of that total vote."
  holding := "It refers to the two percent figure. The same sentence calls the vote 'that total vote', \
    so 'that number' is something else. If it meant the total vote, 20 percent of a vote under \
    50 would always be under 10 and clause (i) '50' could never operate."
  changed := false

def fractionalMinimum_statute : StatuteAnswer fractionalMinimum where
  citation := "Tex. Elec. Code § 172.025"
  code := .EL
  sect := "172.025"
  words := "The minimum number of signatures that must appear on the petition authorized by Section \
    172.021(b) is:"
  holding := "No rounding down or to the nearest whole. The section fixes a minimum number of signatures \
    that must appear and gives no authority to drop a fraction, so a count below two percent \
    (or 20 percent) of the vote is below the minimum. The fewest signatures that suffice is \
    the figure rounded up."
  changed := false

end CaseLaw

end TxLaw.Rules.EL.PrimaryFilingFeeAndPetition
