import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 40, Articles II–IV: private street work,
# sidewalks, driveways, curbs and gutters, and street oiling

Written from the printed code (Supplement No. 92), §§ 40-41 to 40-115. Written out:
what private street work is and what is exempt (§§ 40-41, 40-42); the offenses
and their per-day counting (§§ 40-44 to 40-46, 40-48); the application, bond,
cash deposit and fee rules for a private street work permit (§§ 40-56 to 40-62);
issuance, appeal and the effect of a permit (§§ 40-63 to 40-68); the council's
sidewalk orders, notice and the city's remedy (§§ 40-83 to 40-85, 40-90, 40-94,
40-96, 40-97); the driveway permit (§§ 40-86, 40-87); the sidewalk, curb and
gutter permit and its fee exemption (§ 40-88); the cement specifications that
carry numbers (§ 40-92); the contractor's yearly bond (§ 40-95); the offenses of
§ 40-99; and the street oiling permit (§§ 40-110 to 40-115).

What the text leaves open, each stated as a theorem:

* **§ 40-55 states an offense and no penalty.** § 40-46(c) distinguishes its
  offense from "the offense defined in section 40-55 ... of having done the work
  in the first instance without a permit", and § 40-344 requires a permit "as
  provided in section 40-55 et seq." § 40-55: "It shall be unlawful for any
  person to do or cause to be done any private street work for which a permit
  has not been issued by the director", each day a separate offense
  (`unpermittedWorkOffenses`). The scan of the Supplement prints its heading as
  "See. 40-55. Required."; `tools/houston.py` reads that as "Sec." and the parsed
  Code has the section (`sec_40_55_in_data`).
* **A December oiling permit outlives its bond.** A street oiling bond
  "shall terminate at midnight on December thirty-first of the same year in which
  it shall have been executed" (§ 40-112), but a permit runs "90 days after the
  date of issuance" (§ 40-114). A permit issued with a bond executed in December
  runs into the next year with no bond in force (`oiling_permit_outlives_bond`);
  only bonds executed on or before 2 October cover the whole permit
  (`oiling_bond_covers_iff`).
* **The deleterious-substance limits add to more than their own sum cap.** The
  five limits of § 40-92(3) add to 10.5 percent, against a cap on the sum of 5
  (`deleterious_limits_exceed_cap`). Not a contradiction: an overall cap tighter
  than the sum of item limits is ordinary in a specification, and each item limit
  still binds alone (shale at 0.3 percent fails though the sum is within 5); but
  the limits on soft fragments and friable pieces (3 percent each) can never
  both be reached.
* **"Before ... not more than ten minutes".** § 40-92(8)c. and (9)c. say topping
  "must be applied before the concrete has been in place not more than ten
  minutes", a double negative. Read for its purpose, topping is due within ten
  minutes (`topping_readings`).
* **The layers add up.** Sidewalk: 4¼ inches of concrete and ¼ inch of topping
  "making a total of 4½"; driveway: 5¾ and ¼ "making a total of six"
  (`sidewalk_thickness_adds_up`, `driveway_thickness_adds_up`).

Choices, each marked "**A choice:**" where made: "within N days" includes day N.

Not modelled: the director's specifications adopted by reference (§ 40-43); the
style of applications (§ 40-58); the city's non-liability (§§ 40-69, 40-70);
records (§ 40-71); the council's order (§ 40-82); the duty to fix lines and grades
(§§ 40-89, 40-93); the aggregate gradings of § 40-92 that the extraction garbled.
Judgment standards ("reasonable access", "extraordinary traffic hazard",
"inadequate or unsuitable", "suitable and sufficient drainage") are Bool inputs.
A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch40StreetWork

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The articles cite no state section; the city enforces them under Local
Government Code § 54.001, and § 40-59(f)'s surety is licensed by the state's
insurance authority. -/
def cites : List (Code × String) := [(.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["40-41", "40-42", "40-44", "40-45", "40-46", "40-47", "40-48", "40-55", "40-56", "40-57",
   "40-59", "40-60", "40-61", "40-62", "40-63", "40-64", "40-65", "40-66", "40-67",
   "40-68", "40-83", "40-84", "40-85", "40-86", "40-87", "40-88", "40-90", "40-91",
   "40-92", "40-94", "40-95", "40-96", "40-97", "40-98", "40-99", "40-110", "40-111",
   "40-112", "40-113", "40-114", "40-115"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-- § 1-6(a): at most $500 an offense where no other penalty is provided, each
day a separate offense: `Common.generalMaxFine`, in cents. -/
example : generalMaxFine 1 = dollars 500 := rfl

/-! ## 1. Article II, Division 1: scope, exemptions, offenses -/

/-- § 40-41: the work the article governs: "Any paving, or the construction of
any curb or gutter (including driveway construction incident to curb or gutter
construction)". § 40-42(a): excluded from it. -/
inductive Work where
  | paving | curbOrGutter | incidentalDriveway
  | sidewalk
  deriving DecidableEq, Repr

/-- § 40-42(a): who does the work, for the exemptions. -/
structure WorkFacts where
  work : Work
  /-- (1) city forces or the city's contractors -/
  byCity : Bool := false
  /-- (3) a utility repairing its own cut -/
  utilityRepairOwnCut : Bool := false
  /-- (3) railway repair, and its distance outside the rails in inches -/
  railwayRepair : Bool := false
  inchesOutsideRails : Nat := 0
  /-- (4) work the director ordered -/
  ordered : Bool := false
  deriving Repr

/-- § 40-41 and § 40-42: the work is "private street work" needing a permit. -/
def isPrivateStreetWork (f : WorkFacts) : Bool :=
  f.work != .sidewalk && !f.byCity && !f.utilityRepairOwnCut &&
    !(f.railwayRepair && f.inchesOutsideRails ≤ 24) && !f.ordered

/-- § 40-44(a): each day of work after a stop-work order (other than the remedy)
is a separate offense; § 40-45: each day beyond the permit's scope; § 40-46(b):
"Each calendar day after the expiration of the time provided" in a removal order. -/
def offensesAfterDeadline (deadlineDay today : Nat) : Nat := today - deadlineDay

/-- § 40-44(a)–(b): a day of work after a stop order is an offense unless the
work remedies the default or the director authorized resumption in writing
(a matter "to be shown in defense"). -/
def stopOrderOffense (afterStopOrder remedialOnly resumptionAuthorized : Bool) : Bool :=
  afterStopOrder && !remedialOnly && !resumptionAuthorized

/-- § 40-48: who is guilty of a violation by an entity or a contractor. -/
inductive Role where
  | partnerOrMember | corporateOfficerOrDirector | contractor | owner
  /-- (c) a laborer, mechanic or craftsman paid wages, with no other connection -/
  | wageWorker
  deriving DecidableEq, Repr

def roleGuilty : Role → Bool
  | .wageWorker => false
  | _ => true

/-! ## 2. Article II, Division 2: the permit -/

/-- § 40-55 (its heading extracted as "See. 40-55. Required."): "It shall be
unlawful for any person to do or cause to be done any private street work for
which a permit has not been issued by the director. Each day on which any such
work is done without a permit therefor having been so issued shall constitute a
separate offense." Offenses for `daysWorked` days of work. The section states
no penalty, so § 1-6(a) applies (`Common.generalMaxFine`). -/
def unpermittedWorkOffenses (f : WorkFacts) (permitIssued : Bool) (daysWorked : Nat) : Nat :=
  if isPrivateStreetWork f && !permitIssued then daysWorked else 0

/-- Three days of paving without a permit: three offenses, up to $1,500. With a
permit, or for a sidewalk (not private street work), none. -/
example :
    unpermittedWorkOffenses { work := .paving } false 3 = 3 ∧
    generalMaxFine (unpermittedWorkOffenses { work := .paving } false 3) = dollars 1_500 ∧
    unpermittedWorkOffenses { work := .paving } true 3 = 0 ∧
    unpermittedWorkOffenses { work := .sidewalk } false 3 = 0 := by decide

/-- § 40-56(b): a supervising engineer who leaves the project certifies it
"within 48 hours after the termination of his connection". -/
def engineerNoticeTimely (hoursAfter : Nat) : Bool := hoursAfter ≤ 48

/-- § 40-57: an application for curb and gutter work only needs no plans, and no
engineer if the work is done by a licensed and bonded contractor. -/
def curbOnlyNeedsEngineer (licensedBondedContractor : Bool) : Bool := !licensedBondedContractor

/-- § 40-59(a)–(b): a bond is required for work in the part of an existing
street "actually being used by the public", in "a penal sum equal to the total
estimated cost ... plus an additional ten percent"; none for improving an
alley for private access under § 40-346. Cents. -/
def bondRequired (inUsedStreet privateAlley : Bool) : Bool := inUsedStreet && !privateAlley

def bondPenalSum (estimatedCost : Cents) : Cents := estimatedCost + estimatedCost / 10

/-- § 40-59(e): the principal, "but not the surety", owes $150 a day of delay
beyond the time allowed. Cents. -/
def delayCharge (daysLate : Nat) : Cents := perDay (dollars 150) daysLate

/-- § 40-59(g): a surety not on the Treasury list files a state certificate
"bearing date no more than ten days prior to the date of the bond". -/
def suretyCertificateOk (onTreasuryList : Bool) (certDay bondDay : Nat) : Bool :=
  onTreasuryList || (certDay ≤ bondDay && bondDay ≤ certDay + 10)

/-- § 40-60: cash "equal to the required penal sum of the bond" may replace it. -/
def cashInLieuOk (estimatedCost deposit : Cents) : Bool := bondPenalSum estimatedCost ≤ deposit

/-- § 40-61: for curb and gutter work only, "no separate bond" if a licensed and
bonded contractor does the work; otherwise the amount the director sets. -/
def curbBondRequired (licensedBondedContractor : Bool) : Bool := !licensedBondedContractor

/-- § 40-62: the fees, as rates from the city fee schedule. Lengths in feet,
excluding intersections. -/
structure FeeSchedule where
  perFootCurbGutter : Cents
  perFootPavement : Cents
  minimum : Cents
  deriving Repr

/-- § 40-62(a)–(b): no fee for pavement "which includes a reinforced concrete
base"; otherwise pavement per running foot plus curb and gutter per lineal foot,
"excluding ... the intersection of any two streets", and not below the minimum. -/
def permitFee (s : FeeSchedule) (reinforcedBase : Bool)
    (paveFeet paveIntersection curbFeet curbIntersection : Nat) : Cents :=
  if reinforcedBase then 0 else
    max s.minimum (s.perFootPavement * (paveFeet - paveIntersection) +
      s.perFootCurbGutter * (curbFeet - curbIntersection))

/-- § 40-63(c): no permit for pavement with curb "unless suitable and
sufficient drainage" exists or is planned, nor for pavement the director finds
"inadequate or unsuitable", though it meet the minimum standards. -/
def mayIssue (plansSufficient withCurb drainageProvided suitable : Bool) : Bool :=
  plansSufficient && (!withCurb || drainageProvided) && suitable

/-- § 40-65(a): appeal to council "within 30 days after such refusal is
communicated"; § 40-47: the same appeal from any order of the director. -/
def appealTimely (daysAfterCommunicated : Nat) : Bool := daysAfterCommunicated ≤ 30

/-- § 40-65(b): council may not order a permit for work "not adequate and
suitable for the place". -/
def councilMayOrder (adequateAndSuitable : Bool) : Bool := adequateAndSuitable

/-- § 40-66: a permit for work in a traveled thoroughfare that would
inconvenience the public sets the completion time the applicant stated. -/
def completionLimitStated (inTraveledThoroughfare inconvenient : Bool) : Bool :=
  inTraveledThoroughfare && inconvenient

/-- § 40-67: street work in an unplatted area done without a permit blocks plat
approval until the director certifies it meets the minimum standards. -/
def platMayBeApproved (workDone hadPermit directorCertificate : Bool) : Bool :=
  !workDone || hadPermit || directorCertificate

/-- § 40-68(a): acceptance of a permit "shall be conclusively presumed if, after
the permit is issued, he does any of the work". -/
def acceptedPermit (expressAcceptance didAnyWork : Bool) : Bool := expressAcceptance || didAnyWork

/-! ## 3. Article III: sidewalks, driveways, curbs and gutters -/

/-- § 40-83: notice by publication must appear "at least 30 days before the
improvement is required to be completed". -/
inductive NoticeMode where
  | delivered | posted | mailed | published (daysBeforeDeadline : Nat)
  deriving DecidableEq, Repr

def noticeSufficient : NoticeMode → Bool
  | .published d => 30 ≤ d
  | _ => true

/-- § 40-84: after the time in the notice, the city may build and recover "the
cost and expense ... with ten percent additional for attorneys' fees". Cents. -/
def recoverable (cost : Cents) : Cents := cost + cost / 10

/-- § 40-84: the city may act only after the time in the notice has run. -/
def cityMayBuild (noticeDeadline today : Nat) (ownerBuilt : Bool) : Bool :=
  !ownerBuilt && noticeDeadline < today

/-- § 40-85: a contract for work at owners' request runs "during a stipulated
time, not to exceed one year". Days. -/
def ownerWorkContractOk (days : Nat) : Bool := days ≤ 365

/-- § 40-86(c)–(5): a driveway permit's rules. -/
structure DrivewayRequest where
  openings : Nat
  /-- the minimum number of openings needed for reasonable access -/
  minNeeded : Nat
  /-- widths requested and the minimum needed, feet -/
  width : Nat
  minWidth : Nat
  /-- separation between openings, feet -/
  separation : Nat
  /-- an upright curb along the separation -/
  uprightCurb : Bool
  /-- (3) an extraordinary hazard or excessive interference -/
  hazard : Bool
  deriving Repr

/-- § 40-86(c): (1) none unless necessary; (2) no more openings than the
minimum necessary; (3) none if hazardous; (4) width "no greater than the minimum
necessary"; (5) openings "separated ... by a distance of not less than 20 feet"
with an upright curb. -/
def drivewayGrantable (r : DrivewayRequest) : Bool :=
  1 ≤ r.minNeeded && r.openings ≤ r.minNeeded && !r.hazard && r.width ≤ r.minWidth &&
    (r.openings ≤ 1 || (20 ≤ r.separation && r.uprightCurb))

/-- § 40-87: a city street contract may replace an existing driveway without a
permit if its specifications say so; any other opening needs one. -/
def contractDrivewayNeedsPermit (replacementAuthorizedBySpecs : Bool) : Bool :=
  !replacementAuthorizedBySpecs

/-- § 40-88(a): the permit "shall be kept conspicuously displayed within 20 feet
of the work". -/
def permitDisplayOk (feet : Nat) : Bool := feet ≤ 20

/-- § 40-88(e): no fee for the owner of a single-family home repairing the
sidewalk abutting it (not the driveway), with notices of repair and completion. -/
def sidewalkFeeExempt (singleFamilyOwner onlyAbuttingSidewalk notDriveway
    noticeOfRepair noticeOfCompletion : Bool) : Bool :=
  singleFamilyOwner && onlyAbuttingSidewalk && notDriveway && noticeOfRepair &&
    noticeOfCompletion

/-- § 40-90: when the city changes a grade, a sound sidewalk is broken back and
rebuilt "at the cost of such abutting owner". -/
def ownerPaysRegrade (goodCondition : Bool) : Bool := goodCondition

/-- § 40-91: "No driveways, curbs or gutters shall be built of other material
than cement or concrete"; sidewalks may also be asphalt or other designated material. -/
inductive Material where
  | cement | concrete | asphalt | other
  deriving DecidableEq, Repr

def materialOk (isSidewalk designated : Bool) : Material → Bool
  | .cement | .concrete => true
  | .asphalt => isSidewalk
  | .other => isSidewalk && designated

/-- § 40-94: no contract may "provide a longer time for the completion ... than
the time fixed by the city council". -/
def contractTimeOk (contractDays councilDays : Nat) : Bool := contractDays ≤ councilDays

/-- § 40-95(a): a contractor's "yearly bond in the sum of $2,000.00", with "two or
more sureties, or with a corporate surety"; (c): not for those exempt under § 40-88(e).
`amount` in cents. -/
def contractorBondOk (exempt : Bool) (amount : Cents) (individualSureties : Nat) (corporate : Bool) : Bool :=
  exempt || (dollars 2_000 ≤ amount && (2 ≤ individualSureties || corporate))

/-- § 40-97: the city may refuse to pave until the abutting owners lay curbs and sidewalks. -/
def cityMayRefusePaving (curbsAndSidewalksLaid : Bool) : Bool := !curbsAndSidewalksLaid

/-- § 40-98: the article governs this work also when done with a new building. -/
def articleIIIApplies (sidewalkDrivewayCurbGutter _withBuilding : Bool) : Bool :=
  sidewalkDrivewayCurbGutter

/-- § 40-99: the five ways to commit the misdemeanor, and § 40-96's deviation from
a council order ("(5) violates any other provision"). -/
structure ArtIIIFacts where
  permit : Bool
  lineAndGradeObtained : Bool
  bondGiven : Bool
  feeExempt : Bool
  onGivenLineAndGrade : Bool
  failedAfterNotice : Bool := false
  deviatesFromOrder : Bool := false
  /-- § 40-88(a), § 40-95(a): laying permanent pavement under contract with the city -/
  cityPavingContractor : Bool := false
  deriving Repr

def artIIIOffense (f : ArtIIIFacts) : Bool :=
  (!f.cityPavingContractor && (!f.permit || !f.lineAndGradeObtained)) ||   -- (1)
  (!f.cityPavingContractor && !f.bondGiven && !f.feeExempt) ||              -- (2)
  !f.onGivenLineAndGrade ||                                                 -- (3)
  f.failedAfterNotice ||                                                    -- (4)
  f.deviatesFromOrder                                                       -- (5), § 40-96

/-! ### § 40-92: the cement specifications that carry numbers -/

/-- § 40-92(4): cement and water for the concrete body. Sacks per cubic yard,
tenths of a gallon of water per sack. -/
inductive Coarse where
  | gravel | oysterShell
  deriving DecidableEq, Repr

def mixOk : Coarse → Nat → Nat → Bool
  | .gravel, sacks, waterTenths => 4 ≤ sacks && waterTenths ≤ 80
  | .oysterShell, sacks, waterTenths => 5 ≤ sacks && waterTenths ≤ 85

/-- § 40-92(3): deleterious substances in coarse aggregate, hundredths of a
percent by weight: decantation 4, shale 0.25, clay lumps 0.25, soft fragments 3,
friable pieces 3; "The sum ... shall not exceed 5%". -/
def deleteriousLimits : List Nat := [400, 25, 25, 300, 300]

def deleteriousOk (xs : List Nat) : Bool :=
  xs.length == 5 && (List.zip xs deleteriousLimits).all (fun p => p.1 ≤ p.2) &&
    xs.foldl (· + ·) 0 ≤ 500

/-- § 40-92(3): wear "shall not exceed" 7 percent (crushed stone), 17 (gravel). -/
def wearOk (crushedStone : Bool) (pct : Nat) : Bool := if crushedStone then pct ≤ 7 else pct ≤ 17

/-- § 40-92(8)a., (9)a.: thicknesses, quarter inches. -/
def sidewalkConcrete : Nat := 17   -- 4¼ in
def sidewalkTopping : Nat := 1     -- ¼ in
def sidewalkTotal : Nat := 18      -- 4½ in
def drivewayConcrete : Nat := 23   -- 5¾ in
def drivewayTopping : Nat := 1
def drivewayTotal : Nat := 24      -- 6 in

/-- § 40-92(8)b.: sidewalk expansion joints "at intervals of not more than 36 feet". -/
def jointSpacingOk (feet : Nat) : Bool := feet ≤ 36

/-- § 40-92(10): new work kept free of traffic "for at least five days" and
"sprinkled daily for at least two days". -/
def protectionOk (daysNoTraffic daysSprinkled : Nat) : Bool := 5 ≤ daysNoTraffic && 2 ≤ daysSprinkled

/-- § 40-92(8)c.: topping "must be applied before the concrete has been in place
not more than ten minutes". Read literally, topping is applied at a time when the
concrete has been in place no more than ten minutes, which is the purposive
reading "within ten minutes" as well. Read as "before ... more than ten minutes"
the double negative is dropped; both give the same set. -/
def toppingTimely (minutesInPlace : Nat) : Bool := minutesInPlace ≤ 10

/-! ## 4. Article IV: street oiling -/

/-- § 40-113: "used lubricating oil" only, "at least two applications evenly
distributed, totaling a minimum of three-fourths of one gallon per square yard".
Hundredths of a gallon per square yard. -/
def oilingMethodOk (usedLubeOil : Bool) (applications hundredthsGalPerSqYd : Nat) : Bool :=
  usedLubeOil && 2 ≤ applications && 75 ≤ hundredthsGalPerSqYd

/-- § 40-113: the other grounds for denial. -/
def oilingPermitIssuable (usedLubeOil : Bool) (applications rate : Nat)
    (interferesWithCity infoTruthful bondOk : Bool) : Bool :=
  oilingMethodOk usedLubeOil applications rate && !interferesWithCity && infoTruthful && bondOk

/-- § 40-112: a $10,000 bond with one corporate surety. -/
def oilingBondOk (amount : Cents) (corporateSurety : Bool) : Bool :=
  dollars 10_000 ≤ amount && corporateSurety

/-- § 40-114: a permit expires "at the end of 90 days after the date of issuance".
Is the permit in force on `day`, given the issue day? -/
def permitInForce (issueDay day : Day) : Bool := issueDay ≤ day && day ≤ issueDay.plus 90

/-- § 40-112: the bond ends "at midnight on December thirty-first of the same
year in which it shall have been executed". `year` is the year `execDay` is in. -/
def bondInForce (year : Nat) (execDay day : Day) : Bool :=
  execDay ≤ day && day ≤ date year 12 31

/-- § 40-115: "Each day in which this article is violated shall be considered a
separate offense", punished under § 1-6. -/
def oilingMaxFine (days : Nat) : Cents := generalMaxFine days

/-! ## 5. Statements and proofs -/

/-- § 40-42(3): railway repair within two feet of the rails is exempt; at 25
inches it is private street work. Sidewalks are never within the article. -/
example : isPrivateStreetWork { work := .paving, railwayRepair := true, inchesOutsideRails := 24 } = false := by decide
example : isPrivateStreetWork { work := .paving, railwayRepair := true, inchesOutsideRails := 25 } = true := by decide
example : isPrivateStreetWork { work := .sidewalk } = false := by decide

/-- § 40-48(c): only the wage worker escapes. -/
theorem only_wage_worker_escapes (r : Role) : roleGuilty r = false ↔ r = .wageWorker := by
  cases r <;> decide

/-- § 40-46(b): an order due day 10, work still undone on day 17: seven offenses,
up to $3,500. -/
example : offensesAfterDeadline 10 17 = 7 ∧ generalMaxFine 7 = dollars 3_500 := by decide

/-- § 40-44: remedial work after a stop order is no offense; other work is. -/
example : stopOrderOffense true true false = false ∧ stopOrderOffense true false false = true := by decide

/-- § 40-59(b): a $200,000 project needs a $220,000 bond; § 40-60 lets $220,000
in cash stand in for it, and $219,999.99 does not. -/
example : bondPenalSum 200_000_00 = 220_000_00 := by decide
example : cashInLieuOk 200_000_00 220_000_00 = true ∧ cashInLieuOk 200_000_00 219_999_99 = false := by
  decide

/-- The bond always covers the estimated cost. -/
theorem bond_covers_cost (c : Nat) : c ≤ bondPenalSum c := by
  show c ≤ c + c / 10
  omega

/-- § 40-59(e): 12 days late costs the principal $1,800. -/
example : delayCharge 12 = dollars 1_800 := by decide

/-- § 40-59(g): a certificate dated 10 days before the bond is good; 11 is stale. -/
example : suretyCertificateOk false 100 110 = true ∧ suretyCertificateOk false 100 111 = false := by
  decide

/-- § 40-62: reinforced concrete pavement pays nothing whatever its length;
otherwise the intersection is left out of the count. -/
theorem reinforced_is_free (s : FeeSchedule) (a b c d : Nat) :
    permitFee s true a b c d = 0 := by simp [permitFee]

example : permitFee ⟨1_00, 2_00, 50_00⟩ false 500 60 400 40 = 1_240_00 := by decide
/-- A short job pays the minimum. -/
example : permitFee ⟨1_00, 2_00, 50_00⟩ false 10 0 0 0 = 50_00 := by decide

/-- § 40-63(c): plans meeting every standard still fail without drainage for a curb. -/
example : mayIssue true true false true = false := by decide

/-- § 40-65(a): 30 days to appeal; day 31 is late. -/
example : appealTimely 30 = true ∧ appealTimely 31 = false := by decide

/-- § 40-67: a subdivider who built streets without a permit can still get the
plat approved, once the director certifies them. -/
example : platMayBeApproved true false false = false ∧ platMayBeApproved true false true = true := by
  decide

/-- § 40-83: publication 29 days before the deadline is not enough notice. -/
example : noticeSufficient (.published 29) = false ∧ noticeSufficient (.published 30) = true := by
  decide

/-- § 40-84: a $5,000 job by the city is $5,500 against the owner. -/
example : recoverable 5_000_00 = 5_500_00 := by decide

/-- § 40-86(c)(5): two openings 19 feet apart cannot be permitted; 20 feet with
an upright curb can. -/
example : drivewayGrantable ⟨2, 2, 24, 24, 19, true, false⟩ = false := by decide
example : drivewayGrantable ⟨2, 2, 24, 24, 20, true, false⟩ = true := by decide
/-- More openings than needed, or a wider one, fail. -/
example : drivewayGrantable ⟨2, 1, 24, 24, 30, true, false⟩ = false := by decide
example : drivewayGrantable ⟨1, 1, 30, 24, 0, false, false⟩ = false := by decide

/-- § 40-88(a): a permit posted 21 feet from the work is out of place. -/
example : permitDisplayOk 20 = true ∧ permitDisplayOk 21 = false := by decide

/-- § 40-91: an asphalt driveway is never allowed; an asphalt sidewalk is. -/
example : materialOk false true .asphalt = false ∧ materialOk true false .asphalt = true := by decide

/-- § 40-95: $2,000 with one personal surety is not enough; with a corporate one it is. -/
example : contractorBondOk false (dollars 2_000) 1 false = false ∧
    contractorBondOk false (dollars 2_000) 0 true = true := by
  decide

/-- § 40-99(2): a homeowner exempt from the fee under § 40-88(e) needs no
contractor's bond, but still needs the permit. -/
example : artIIIOffense ⟨true, true, false, true, true, false, false, false⟩ = false := by decide
example : artIIIOffense ⟨false, true, false, true, true, false, false, false⟩ = true := by decide

/-- § 40-92: the layers add up to the stated totals. -/
theorem sidewalk_thickness_adds_up : sidewalkConcrete + sidewalkTopping = sidewalkTotal := by decide
theorem driveway_thickness_adds_up : drivewayConcrete + drivewayTopping = drivewayTotal := by decide

/-- § 40-92(3): the five limits add to 10.5 percent, more than twice the 5
percent cap on their sum; both the cap and each item limit bind. -/
theorem deleterious_limits_exceed_cap :
    deleteriousLimits.foldl (· + ·) 0 = 1050 ∧ deleteriousOk [400, 25, 25, 50, 0] = true ∧
    deleteriousOk [0, 0, 0, 300, 300] = false ∧ deleteriousOk [0, 30, 0, 0, 0] = false := by
  decide

/-- § 40-92(4): gravel concrete at 4 sacks and 8 gallons passes; oyster shell
needs 5 sacks and may take 8½ gallons. -/
example : mixOk .gravel 4 80 = true ∧ mixOk .oysterShell 4 80 = false ∧
    mixOk .oysterShell 5 85 = true ∧ mixOk .gravel 5 85 = false := by decide

/-- § 40-92(8)c.: the double negative and its purposive reading agree. -/
theorem topping_readings : toppingTimely 10 = true ∧ toppingTimely 11 = false := by decide

/-- § 40-113: two coats totaling 0.75 gallon per square yard pass; one coat of
a gallon does not. -/
example : oilingMethodOk true 2 75 = true ∧ oilingMethodOk true 1 100 = false ∧
    oilingMethodOk false 2 100 = false := by decide

/-- § 40-112 with § 40-114: a bond executed on 1 December and a permit issued the
same day; on 15 January next year the permit is in force and the bond is not. -/
theorem oiling_permit_outlives_bond :
    permitInForce (date 2026 12 1) (date 2027 1 15) = true ∧
    bondInForce 2026 (date 2026 12 1) (date 2027 1 15) = false := by decide

/-- A bond executed on the permit's issue day covers the whole 90-day permit
exactly when the issue day is no later than 2 October, in every year. -/
theorem oiling_bond_covers_iff (y : Nat) (d : Day) :
    (∀ x, permitInForce d x = true → bondInForce y d x = true) ↔ d ≤ date y 10 2 := by
  have e : (date y 12 31).n = (date y 10 2).n + 90 := by
    simp [Date.date_n]
  simp only [permitInForce, bondInForce, Bool.and_eq_true, decide_eq_true_eq]
  constructor
  · intro hall
    have h1 : d.n + 90 ≤ (date y 12 31).n :=
      (hall (d.plus 90) ⟨Nat.le_add_right _ _, Nat.le_refl _⟩).2
    show d.n ≤ (date y 10 2).n
    omega
  · intro hd x hx
    have h1 : d.n ≤ (date y 10 2).n := hd
    have h2 : x.n ≤ d.n + 90 := hx.2
    refine ⟨hx.1, ?_⟩
    show x.n ≤ (date y 12 31).n
    omega

/-- § 40-115: five days of unpermitted oiling, up to $2,500. -/
example : oilingMaxFine 5 = dollars 2_500 := by decide

set_option maxRecDepth 100000 in
/-- § 40-55 is a section of the parsed Code. Its heading is printed in the scan
as "See. 40-55. Required.", which the parser reads as "Sec."; its words are
written out above (`unpermittedWorkOffenses`). -/
theorem sec_40_55_in_data :
    (TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == "40-55") = true := by
  decide

/-! ### Questions for case law -/

namespace CaseLaw

def sec4055Text : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 40-55 ('Required') makes private street work without a \
    permit unlawful, each day a separate offense, and states no penalty: is its violation \
    punished under § 1-6?"
  assumed := "Yes: § 1-6(a)'s general penalty, up to $500 for each day."

theorem sec4055Text_settled : Settled sec4055Text := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch40StreetWork
