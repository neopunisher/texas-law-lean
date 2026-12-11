import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 42, Subchapter 42D: Houston sign code, Secs 4613–4619

The tail of the City of Houston sign code reproduced in chapter 42:

* **Sec 4613** – signs in the extraterritorial jurisdiction (ETJ) brought in by
  Ordinance 85-799 (effective May 31, 1985): the operating permit schedule and
  when each kind of existing sign must conform.
* **Sec 4614** – Building Code and Fire Code provisions, as incorporated, apply
  to signs in the ETJ as in the city.
* **Sec 4615** – penal provisions apply in the ETJ; municipal court jurisdiction.
* **Sec 4616** – the Municipal Board on Sign Control: residence, quorum, term,
  pay, and the amortization policy under the 1985 Act (LG ch. 216).
* **Sec 4617** – special permits to alter or relocate an off-premise sign for a
  public transportation project: eligibility, site priority, waivers, spacing,
  ten-year term, bonds, casualty replacement and operating permit extensions.
* **Sec 4618** – the staggered 1989/1991 operating permit renewals.
* **Section 4619** – all off-premise signs declared nonconforming and removed by
  amortization, with its exclusions.

Written from the text in `data/derived/harris/text.jsonl` as in
`TxLaw.Rules.Theft`: 1. types, 2. the text clause by clause, 3. statements and
proofs. Money in cents; lengths in feet; periods in days or years as each
clause states them. Fees "provided in Chapter 59" of the Building Code are not
in the data and are a parameter.

Findings stated as theorems rather than settled silently:
* Sec 4616(c) pays $15 an hour prorated "to the nearest quarter hour"; a
  meeting of 7½ minutes past the quarter is a tie the text does not resolve
  (`quarter_hour_tie`). The board's size is not given; the quorum of three is
  a majority only if it has at most five members (`quorum_majority_iff`).
* Sec 4616(f) replaces every removal-by-a-date provision with amortization for
  lawfully erected signs; Secs 4610/4612(e) (six years after designation),
  4612(h) (30 days after notice) and 4611(e) (six months after revocation) are
  all such provisions (`fixed_deadlines_superseded`).
* Sec 4617(8)(a) lists 300 ft and 100 ft for the same class ("nonfreeway
  primary system within the city limits"); the second was probably meant to
  be "without" (`duplicate_city_limits_class`). Sec 4617(8)(b) refers to
  "Section 4617(c) or (c) or (d)", read as (4)(c) or (4)(d).
* Sec 4617(4)(d) sends a sign to "any location as described in Section
  4617(1)", i.e. anywhere on the federal primary system; Sec 4617(5) requires
  the landowner waiver only under (4)(a) and (4)(c), not (4)(b) or (4)(d)
  (`no_landowner_waiver_on_abutting`).
* Sec 4617(15): three-year operating permit extensions under a ten-year special
  permit; the fourth extension would run to year twelve and is cut at ten
  (`fourth_extension_capped`).
* Sec 4617(11): the bond options differ fivefold – $10,000 surety, $5,000
  deposit, $2,000 nonrefundable cash (`bond_options_ordered`).
* Sec 4617(1) cites "Art. 4477-a" where the rest of the code says 4477-9a.
* Sec 4618 gives the third group a "two year" extension for 4/3 of the fee,
  but its last paragraph speaks of "two, three and four year categories". As
  printed, the third group pays twice the yearly rate of the others; read as
  four years, all three pay the same (`third_group_rate`).
* Section 4619(b) declares *all* off-premise signs nonconforming, including the
  real estate signs Sec 4612(b) still permits for a three-year term
  (`real_estate_sign_permitted_and_nonconforming`); Section 4619(a) gives it
  precedence. Section 4619(d) contains an incomplete sentence ("Any
  determination of the law in effect at the time of the proposed removal ...")
  with no verb; it is not encoded beyond the surrounding rules.
* Sec 4613(b)'s "Section 4608(a) through (1)" is read as (a) through (l).
* Sec 4613(a): a sign on Interstate Highway 10 itself, or (south of I-10)
  on State Highway 288 itself, is in no region of the schedule
  (`on_the_line_gap`).

Not modelled: the content of Article 1 of the 1985 Act (Board duties, appeals,
Section 6 amortization periods), the City attorney's approval of forms, and
Building/Fire Code provisions themselves. This is a reading aid, not legal
advice.
-/

namespace TxLaw.Harris.Rules.SignsHouston5

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Where an ETJ sign of Sec 4613(a) stands relative to Interstate 10 and
State Highway 288. -/
inductive Region where
  | southWest | southEast | north
  /-- On the I-10 line, or south of it on the SH 288 line: the text names no region. -/
  | onLine
  deriving DecidableEq, Repr

/-- Kinds of existing ETJ signs in Sec 4613(b). -/
inductive ExistingKind where
  | portable | spectacular | onPremise | other
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Sec 4613: signs brought in by Ordinance 85-799 -/

/-- Sec 4613(a): days after May 31, 1985 by which an operating permit must be
received; `none` where the text gives no date. -/
def permitDeadline (k : ExistingKind) (r : Region) : Option Nat :=
  if k == .portable then some 180 else
  match r with
  | .southWest => some 180
  | .southEast => some 270
  | .north => some 360
  | .onLine => none

/-- When a requirement must be met under Sec 4613(b). -/
inductive When where
  /-- When the operating permit is issued. -/
  | atPermit
  /-- When an operating permit is issued following six years after May 31, 1985. -/
  | afterSixYears
  /-- Not required. -/
  | never
  deriving DecidableEq, Repr

/-- Sec 4613(b): conformity with Sec 4607 and Sec 4608(a)–(l) is required of
every such sign when its operating permit is issued. -/
def basicConformity : When := .atPermit

/-- Sec 4613(b)(1)–(4): conformity with the remainder of the chapter.
`legal` = legally and properly permitted or exempt before May 31, 1985.
For spectacular signs the Sec 4608(m) part is due at permit; the rest at six
years (returned here). For "other" legal signs, only height, location and size
limits apply at six years; otherwise they need not conform. -/
def remainderConformity (k : ExistingKind) (legal : Bool) : When :=
  match k with
  | .portable => .atPermit
  | .spectacular => .afterSixYears
  | .onPremise => if legal then .afterSixYears else .atPermit
  | .other => if legal then .afterSixYears else .atPermit

/-- Sec 4613(b)(4): which limits a legal "other" sign must meet after six years. -/
def otherLegalLimits : List String := ["height", "location", "size"]

/-! ### Secs 4614–4615: the extraterritorial jurisdiction -/

inductive Place where
  | cityLimits | etj
  deriving DecidableEq, Repr

/-- Sec 4614: a Building or Fire Code provision applies to a sign if, and to
the extent that, it is incorporated by reference in the sign code, in the ETJ
"with the same force and effect" as in the city. -/
def codeProvisionApplies (_ : Place) (incorporated : Bool) : Bool := incorporated

/-- Sources of penal provisions in Sec 4615(a). -/
inductive PenalSource where
  | signCode
  | buildingCode (signRelated incorporated : Bool)
  | fireCode (signRelated incorporated : Bool)
  deriving DecidableEq, Repr

/-- Sec 4615: which penal provisions apply in the ETJ. -/
def penalAppliesInEtj : PenalSource → Bool
  | .signCode => true
  | .buildingCode s i => s && i
  | .fireCode s i => s && i

/-- Sec 4615, last sentence: the Houston municipal courts have jurisdiction
over criminal cases under those provisions in the ETJ as in the city. -/
def municipalCourtJurisdiction (p : Place) (src : PenalSource) : Bool :=
  match p with
  | .cityLimits => true
  | .etj => penalAppliesInEtj src

/-! ### Sec 4616: Municipal Board on Sign Control -/

/-- A board member, Sec 4616(b)–(c). -/
structure Member where
  residesInCity : Bool
  residesInEtj : Bool
  /-- The member employed by the State Department of Highways and Public Transportation. -/
  stateHighwayEmployee : Bool
  deriving DecidableEq, Repr

/-- Sec 4616(b): residence in the city or ETJ, except the state highway employee. -/
def residenceOk (m : Member) : Bool := m.stateHighwayEmployee || m.residesInCity || m.residesInEtj

/-- Sec 4616(b): three members at a meeting are a quorum. -/
def quorum : Nat := 3

/-- Sec 4616(b): term in years. -/
def termYears : Nat := 2

/-- Sec 4616(c): $15.00 an hour, in cents. -/
def hourlyRate : Nat := 15_00

/-- Sec 4616(c): minutes attended rounded to the nearest quarter hour.
`tieUp` chooses how a tie (7½ minutes, which whole minutes never hit, but
seconds do) is settled; here time is in seconds. Returns quarter hours. -/
def quarters (seconds : Nat) (tieUp : Bool) : Nat :=
  let q := seconds / 900
  let r := seconds % 900
  if r > 450 then q + 1 else if r == 450 then (if tieUp then q + 1 else q) else q

/-- Sec 4616(c): pay in cents for a meeting; none if no quorum or for the state
highway employee. -/
def meetingPay (m : Member) (present seconds : Nat) (tieUp : Bool) : Nat :=
  if m.stateHighwayEmployee || present < quorum then 0
  else quarters seconds tieUp * hourlyRate / 4

/-- Sec 4616(f)–(h): how a sign that a provision requires to be relocated,
reconstructed or removed is dealt with. -/
inductive Regime where
  /-- No compensation: the sign was erected unlawfully. -/
  | noCompensation
  /-- Amortized under Article 1, Section 6 of the Act, for the minimum time,
  crediting time already under amortization. -/
  | amortization
  /-- The Council by ordinance elected another lawful manner. -/
  | otherByOrdinance
  /-- Off-premise sign on the Interstate and Federal Primary System where the
  Texas or federal act prohibits this compensation (Sec 4616(i)). -/
  | outsideSection
  deriving DecidableEq, Repr

def removalRegime (lawfullyErected councilElectedOther protectedPrimary : Bool) : Regime :=
  if protectedPrimary then .outsideSection
  else if !lawfullyErected then .noCompensation
  else if councilElectedOther then .otherByOrdinance
  else .amortization

/-- Sec 4616(f): a provision setting a date or period for relocation or
removal "shall no longer be effective" for lawfully erected signs. -/
def fixedDeadlineEffective (lawfullyErected : Bool) : Bool := !lawfullyErected

/-- Sec 4616(g): amortization runs for the minimum time allowed by the Act,
less time already under amortization. `minYears` is the Act's minimum
(LG ch. 216 / Art. 1 Sec 6, a parameter). -/
def amortizationRemaining (minYears alreadyYears : Nat) : Nat := minYears - alreadyYears

/-! ### Sec 4617: special permits for transportation projects -/

/-- Sec 4617(4): where the sign goes, in order of priority. -/
inductive Site where
  /-- (a) the remainder of the same tract. -/
  | remainder
  /-- (b) property abutting the highway at the original location, or abutting the remainder. -/
  | abutting
  /-- (c) another tract of the same owner. -/
  | sameOwnerTract
  /-- (d) any location described in Sec 4617(1). -/
  | anyPrimary
  deriving DecidableEq, Repr

def Site.rank : Site → Nat
  | .remainder => 0 | .abutting => 1 | .sameOwnerTract => 2 | .anyPrimary => 3

/-- Which priority sites were available (sufficient size and configuration). -/
structure Availability where
  remainder : Bool
  abutting : Bool
  sameOwnerTract : Bool
  deriving DecidableEq, Repr

/-- Sec 4617(4): the site chosen respects the priority: no higher-priority site was available. -/
def priorityOk (a : Availability) (s : Site) : Bool :=
  match s with
  | .remainder => a.remainder
  | .abutting => !a.remainder && a.abutting
  | .sameOwnerTract => !a.remainder && !a.abutting && a.sameOwnerTract
  | .anyPrimary => !a.remainder && !a.abutting && !a.sameOwnerTract

/-- Sec 4617(5): the landowner waiver is needed under (4)(a) or (4)(c). -/
def landownerWaiverNeeded : Site → Bool
  | .remainder | .sameOwnerTract => true
  | _ => false

/-- Highway classes used in Sec 4617(8). -/
inductive Highway where
  | interstateFreeway | nonfreewayInCity | nonfreewayOutCity
  deriving DecidableEq, Repr

/-- Sec 4617(8)(a): spacing near the original position. The text gives 300 ft
and 100 ft, both "within the city limits"; the 100 ft clause is read as the
outside-the-city case (a choice). -/
def nearSpacing : Highway → Nat
  | .interstateFreeway => 500
  | .nonfreewayInCity => 300
  | .nonfreewayOutCity => 100

/-- The literal reading: both 300 and 100 ft apply to the in-city class; a sign
must meet both, so 300 governs. -/
def nearSpacingLiteral : Highway → Option Nat
  | .interstateFreeway => some 500
  | .nonfreewayInCity => some (max 300 100)
  | .nonfreewayOutCity => none

/-- Sec 4617(8): the location test after relocation. `near` = under (4)(a)/(b)
and within 1500 ft either side of the original perpendicular placement in the
same relative line of sight. `stateOk` = meets the then current state criteria.
"(i) ... or (ii) ..., whichever is more restrictive": the more restrictive of
two alternatives is met only when both are, so both are required (a reading). -/
def locationOk (s : Site) (withinFifteenHundred : Bool) (h : Highway)
    (commercialWithin800 : Nat) (nearestSameSide : Nat) (stateOk : Bool) : Bool :=
  let near := (s == .remainder || s == .abutting) && withinFifteenHundred
  let cityOk :=
    if near then commercialWithin800 ≥ 1 && nearestSameSide ≥ nearSpacing h
    else commercialWithin800 ≥ 2 && nearestSameSide ≥ 1500
  cityOk && stateOk

/-- Sec 4617(7): the more restrictive of city and state rules, except height,
where the less restrictive (higher) limit governs. -/
def governingLimit (isHeight : Bool) (city state : Nat) : Nat :=
  if isHeight then max city state else min city state

/-- The eligibility conditions of Sec 4617(1)–(3), (5), (6), (9), (13), (14). -/
structure Application where
  onFederalPrimaryBeforeAfter : Bool
  subjectToSec403 : Bool
  publicProjectRequires : Bool
  governmentOffered : Bool
  lawfullyBuiltWithLandownerConsent : Bool
  landownerWaiver : Bool
  signOwnerWaiverForAgreedSum : Bool
  scenicOrEasementArea : Bool
  txdotCertifies : Bool
  signedByBothOwners : Bool
  governmentConsent : Bool
  removalAgreementAndEntry : Bool
  deriving DecidableEq, Repr

def specialPermitIssues (a : Application) (av : Availability) (s : Site)
    (locOk : Bool) (bondOk : Bool) : Bool :=
  a.onFederalPrimaryBeforeAfter && a.subjectToSec403 && a.publicProjectRequires &&
  a.governmentOffered && a.lawfullyBuiltWithLandownerConsent &&
  priorityOk av s && (!landownerWaiverNeeded s || a.landownerWaiver) &&
  a.signOwnerWaiverForAgreedSum && locOk && !a.scenicOrEasementArea &&
  a.removalAgreementAndEntry && bondOk && a.txdotCertifies && a.signedByBothOwners &&
  a.governmentConsent

/-- Sec 4617(10): ten years, nonrenewable. -/
def specialPermitYears : Nat := 10

/-- Sec 4617(11): the bond forms (cents). -/
inductive Bond where
  | surety (amount : Nat)
  | deposit (principal : Nat)
  | cash (amount : Nat)
  deriving DecidableEq, Repr

def bondOk : Bond → Bool
  | .surety a => a == 10_000_00
  | .deposit p => p ≥ 5_000_00
  | .cash a => a == 2_000_00

/-- Sec 4617(11): what comes back to a sign owner who removes on time. Cash
bonds are nonrefundable; a deposit is restored; the surety is discharged (0
returned here, nothing having been paid to the city). -/
def refundOnTimelyRemoval : Bond → Nat
  | .surety _ => 0
  | .deposit p => p
  | .cash _ => 0

/-- Sec 4617(11)(b): on failure to remove, the city uses what removal costs and
restores the balance. -/
def depositBalanceAfterCityRemoval (principal cost : Nat) : Nat := principal - cost

/-- Sec 4617(12): casualty replacement within the ten years at the same
location, height, size, dimensions, materials and configuration. -/
def casualtyReplacementOk (yearsSinceIssue : Nat) (identical : Bool) : Bool :=
  yearsSinceIssue < specialPermitYears && identical

/-- Sec 4617(15): the end (in years from the special permit) of the `n`th
three-year operating permit extension, capped at ten years. -/
def extensionEnd (n : Nat) : Nat := min (3 * n) specialPermitYears

/-- Sec 4617(15): fees "as otherwise provided in Chapter 59" – a parameter. -/
def specialPermitFee (chapter59Fee : Nat) : Nat := chapter59Fee

/-! ### Sec 4618: staggered renewals -/

/-- Sec 4618(b): the three groups. -/
inductive Group where
  | first | second | third
  deriving DecidableEq, Repr

/-- Fee as printed, in thirds of the current Chapter 59 fee. -/
def feeThirds : Group → Nat
  | .first => 2 | .second => 3 | .third => 4

/-- Extension length as printed ("two year", "three-year", "two year"). -/
def yearsPrinted : Group → Nat
  | .first => 2 | .second => 3 | .third => 2

/-- Extension length as Sec 4618(c) names the categories ("two, three and four year"). -/
def yearsCategories : Group → Nat
  | .first => 2 | .second => 3 | .third => 4

/-- Fee charged, in cents times three (to avoid rounding), for current fee `f` (cents). -/
def feeTimesThree (g : Group) (f : Nat) : Nat := feeThirds g * f

/-- Sec 4618(a): the renewals covered: city signs due May 1989, ETJ signs due May 1991. -/
def covered (p : Place) (expiryYear : Nat) : Bool :=
  match p with
  | .cityLimits => expiryYear == 1989
  | .etj => expiryYear == 1991

/-- Sec 4618(c): reallocation on the owner's written request. -/
def mustReallocate (writtenRequest unevenSpread : Bool) : Bool := writtenRequest && unevenSpread

/-! ### Section 4619: declared nonconformity -/

/-- Section 4619(c): a structure used exclusively and at all times (or blank)
for non-commercial messages is not a sign under this chapter. -/
def isSign (everCommercial : Bool) : Bool := everCommercial

/-- Section 4619(b), (d), (e): must an off-premise structure be removed by
amortization under this section? -/
def mustRemoveByAmortization (offPremise everCommercial removalWouldContraveneLaw : Bool) : Bool :=
  offPremise && isSign everCommercial && !removalWouldContraveneLaw

/-- Section 4619(b): every off-premise sign is nonconforming. -/
def declaredNonconforming (offPremise everCommercial : Bool) : Bool :=
  offPremise && isSign everCommercial

/-- Section 4619(d): the city may buy a protected sign if funds are available. -/
def cityMayPurchase (protectedSign fundsAvailable : Bool) : Bool := protectedSign && fundsAvailable

/-- Section 4619(a): in a conflict, the outcome is what this section says,
whatever the other provision says. -/
def precedence (sec4619Says _otherSays : Bool) : Bool := sec4619Says

/-! ## 3. Statements and proofs -/

/-- Sec 4613(a): the deadlines grow from 180 to 360 days, and portable signs are
always due at 180 whatever the region. -/
theorem deadlines_ordered :
    permitDeadline .other .southWest = some 180 ∧ permitDeadline .other .southEast = some 270 ∧
    permitDeadline .other .north = some 360 := by decide

theorem portable_always_180 (r : Region) : permitDeadline .portable r = some 180 := by
  simp [permitDeadline]

/-- Sec 4613(a): a non-portable sign on the I-10 line has no deadline. -/
theorem on_the_line_gap : permitDeadline .other .onLine = none := by decide

/-- Sec 4613(b): an illegal existing sign must conform at permit, whatever kind. -/
theorem illegal_conforms_at_permit (k : ExistingKind) (h : k ≠ .spectacular) :
    remainderConformity k false = .atPermit := by
  cases k <;> simp_all [remainderConformity]

/-- Sec 4614: the ETJ and the city are treated alike. -/
theorem etj_same_as_city (i : Bool) : codeProvisionApplies .etj i = codeProvisionApplies .cityLimits i := rfl

/-- Sec 4615: a Building Code penal provision not about signs does not reach the ETJ. -/
theorem non_sign_building_code_not_in_etj (i : Bool) :
    penalAppliesInEtj (.buildingCode false i) = false := by simp [penalAppliesInEtj]

/-- Sec 4616(b): a quorum of three is a majority of the board only if it has at most five members. -/
theorem quorum_majority_iff (n : Nat) : 2 * quorum > n ↔ n ≤ 5 := by
  simp [quorum]; omega

/-- Sec 4616(c): the state highway employee is never paid. -/
theorem state_member_unpaid (m : Member) (h : m.stateHighwayEmployee = true) (p s : Nat) (t : Bool) :
    meetingPay m p s t = 0 := by simp [meetingPay, h]

/-- Sec 4616(c): two members alone earn nothing. -/
theorem no_quorum_no_pay (m : Member) (s : Nat) (t : Bool) : meetingPay m 2 s t = 0 := by
  simp [meetingPay, quorum]

/-- Sec 4616(c): a 1 h 7 min 30 s meeting is $18.75 or $15.00 depending on how a tie is rounded. -/
theorem quarter_hour_tie :
    meetingPay ⟨true, false, false⟩ 3 4050 true = 18_75 ∧
    meetingPay ⟨true, false, false⟩ 3 4050 false = 15_00 := by decide

/-- Sec 4616(c): a two-hour meeting with a quorum pays $30. -/
example : meetingPay ⟨true, false, false⟩ 4 7200 true = 30_00 := by decide

/-- Sec 4616(f): for lawfully erected signs, the fixed removal deadlines of
Sec 4610/4612(e) (six years), 4612(h) (30 days) and 4611(e) (six months) no
longer have effect; amortization governs unless the Council elects otherwise
or the sign is protected. -/
theorem fixed_deadlines_superseded :
    fixedDeadlineEffective true = false ∧ removalRegime true false false = .amortization := by decide

/-- Sec 4616(f): an unlawfully erected sign gets no compensation. -/
theorem unlawful_no_comp (c : Bool) : removalRegime false c false = .noCompensation := by
  simp [removalRegime]

/-- Sec 4617(4): exactly one site respects the priority, given availability. -/
theorem priority_unique (a : Availability) (s t : Site)
    (hs : priorityOk a s = true) (ht : priorityOk a t = true) : s = t := by
  cases a with
  | mk r b c => cases s <;> cases t <;> cases r <;> cases b <;> cases c <;> simp_all [priorityOk]

/-- Sec 4617(5): the abutting site (4)(b) needs no landowner waiver though the
same tract (4)(a) does. -/
theorem no_landowner_waiver_on_abutting :
    landownerWaiverNeeded .abutting = false ∧ landownerWaiverNeeded .remainder = true := by decide

/-- Sec 4617(8)(a): literally read, the 100-ft clause adds nothing to the in-city
class and the out-of-city class has no figure. -/
theorem duplicate_city_limits_class :
    nearSpacingLiteral .nonfreewayInCity = some 300 ∧ nearSpacingLiteral .nonfreewayOutCity = none := by
  decide

/-- Sec 4617(8)(b): far from the original spot, 1500 ft from any other sign is
needed whatever the highway class. -/
theorem far_needs_1500 (h : Highway) (c : Nat) :
    locationOk .anyPrimary true h c 1499 true = false := by
  simp [locationOk]

/-- Sec 4617(7): height follows the less restrictive rule, others the more restrictive. -/
theorem height_less_restrictive (c s : Nat) :
    governingLimit true c s ≥ governingLimit false c s := by
  simp [governingLimit]; omega

/-- Sec 4617(15): the fourth three-year extension is cut from twelve years to ten. -/
theorem fourth_extension_capped : extensionEnd 3 = 9 ∧ extensionEnd 4 = 10 := by decide

/-- No extension ever runs past ten years. -/
theorem extension_never_past_ten (n : Nat) : extensionEnd n ≤ 10 := by
  simp [extensionEnd, specialPermitYears]; omega

/-- Sec 4617(11): cash < deposit < surety. -/
theorem bond_options_ordered :
    bondOk (.cash 2_000_00) = true ∧ bondOk (.deposit 5_000_00) = true ∧
    bondOk (.surety 10_000_00) = true ∧ bondOk (.deposit 4_999_99) = false := by decide

/-- Sec 4617(11)(c): a cash bond is never refunded, even on timely removal. -/
theorem cash_never_refunded (a : Nat) : refundOnTimelyRemoval (.cash a) = 0 := rfl

/-- Sec 4617(12): no casualty rebuild in year ten or later. -/
theorem no_rebuild_after_ten (y : Nat) (h : y ≥ 10) (i : Bool) : casualtyReplacementOk y i = false := by
  have : ¬ y < 10 := by omega
  simp [casualtyReplacementOk, specialPermitYears, this]

/-- Sec 4618(b): as printed, the third group pays twice the yearly rate
(4/3 for two years); read as the "four year" category of Sec 4618(c), all three
groups pay one third of the fee per year. -/
theorem third_group_rate :
    feeThirds .third * yearsPrinted .first = 2 * (feeThirds .first * yearsPrinted .third) ∧
    (∀ g, feeThirds g = yearsCategories g) := by
  refine ⟨by decide, ?_⟩
  intro g; cases g <;> rfl

/-- Sec 4618(b): with a current fee of $300 the three groups pay $200, $300, $400. -/
example : feeTimesThree .first 300_00 = 3 * 200_00 ∧ feeTimesThree .second 300_00 = 3 * 300_00 ∧
    feeTimesThree .third 300_00 = 3 * 400_00 := by decide

/-- Section 4619(c): a structure carrying only non-commercial messages need not
be removed, whatever else. -/
theorem noncommercial_exempt (o l : Bool) : mustRemoveByAmortization o false l = false := by
  simp [mustRemoveByAmortization, isSign]

/-- Section 4619(b) vs Sec 4612(b): a ≤ 40 sq ft real estate sign is still
permitted for a three-year term (Sec 4612(b)) and is declared nonconforming by
Section 4619(b), which prevails under Section 4619(a). -/
theorem real_estate_sign_permitted_and_nonconforming :
    declaredNonconforming true true = true ∧ precedence true false = true := by decide

/-- Section 4619(d): protection by law stops removal under this section. -/
theorem protected_not_removed (o c : Bool) : mustRemoveByAmortization o c true = false := by
  simp [mustRemoveByAmortization]

/-! ### Examples -/

/-- A special permit for a sign moved onto the remainder of its tract, with the
landowner's waiver, near spacing met on an Interstate, and a $2,000 cash bond. -/
example :
    specialPermitIssues ⟨true, true, true, true, true, true, true, false, true, true, true, true⟩
      ⟨true, true, true⟩ .remainder (locationOk .remainder true .interstateFreeway 1 600 true)
      (bondOk (.cash 2_000_00)) = true := by decide

/-- The same without the landowner's waiver fails. -/
example :
    specialPermitIssues ⟨true, true, true, true, true, false, true, false, true, true, true, true⟩
      ⟨true, true, true⟩ .remainder true true = false := by decide

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [(42, "Sec_4613"), (42, "Sec_4614"), (42, "Sec_4615"), (42, "Sec_4616"),
   (42, "Sec_4617"), (42, "Sec_4618"), (42, "Section_4619")]

#guard countyCitesExist countyCites

/-- The ETJ definition (LG § 42.021) and the 1985 Act as codified (LG ch. 216). -/
def cites : List (Code × String) := [(.LG, "42.021"), (.LG, "216.003")]

#guard citesExist cites

end TxLaw.Harris.Rules.SignsHouston5
