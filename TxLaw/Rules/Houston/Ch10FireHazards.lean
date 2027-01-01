import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 10, Article VIII: buildings constituting fire hazards

Written from the printed code (Supplement No. 92), Chapter 10, Article VIII
(§§ 10-296 to 10-311).

What is written out: who is an "owner" and what a "lodging house" is (§ 10-296);
the nine fire hazards, among them the combustible-fibre rule with its 100 cubic
feet and the two-story lodging house with its five conditions (§ 10-298); the
placards and their 2½-inch letters (§§ 10-299, 10-305); notice and the fire
marshal's time limit (§ 10-300); the owner's duty and the $250–$2,000 daily fine
(§ 10-301); rent after the time limit and new tenants after notice (§ 10-302);
cutting off electricity and gas (§§ 10-303, 10-304); the 48-hour vacate rule and
the 30-minute daylight visits (§ 10-306); reoccupying (§ 10-307); defacing
placards (§ 10-308); removal of placards (§ 10-309); and the nuisance and
immediate-abatement rule (§ 10-311).

Findings, each stated as a theorem:

* **Exactly 100 cubic feet.** § 10-298(6) makes a wooden building a hazard where
  fibre is stored "in quantities in excess of 100 cubic feet", or "of a quantity
  less than 100 cubic feet" other than in a metal-lined bin. Exactly 100 cubic
  feet, in an open pile, is neither (`exactly_100_is_no_hazard`); one cubic foot
  more or less and it is. Item (9)'s catch-all ("an extreme risk to human life"
  whose continuance "will, under all probabilities, result in a loss of human
  life") could still reach it, but only on that much higher showing.
* **A new tenant the day after notice.** § 10-302(a) punishes rent accepted only
  "after the expiration of such time limit"; § 10-302(b) punishes renting to a
  new tenant "thereafter" (after notice) "without abolishing the fire hazard",
  with no wait for the time limit. Renting to a new tenant on day 1 of a 30-day
  limit is an offense; taking rent from an existing one is not
  (`new_tenant_before_limit`).
* **"Short visits not exceeding 30 minutes in any one day".** § 10-306 can cap
  each visit at 30 minutes or all visits in a day at 30 minutes together. Two
  20-minute visits in a day are lawful on the first reading and unlawful on the
  second (`visits_two_readings`).
* **48 hours, both ways.** § 10-305's placard requires vacating "not later than
  forty-eight hours after" the posted hour, and § 10-306 makes occupancy unlawful
  "After 48 hours": the two meet exactly (`vacate_rules_meet`).
* **Knowledge.** §§ 10-301, 10-302(b), 10-307 and 10-308 punish up to $2,000 and
  name no mental state, so § 1-6(b) requires knowledge (`knowledge_required`).

Not modelled: the conditions that turn on other codes (§ 10-298(1)–(3): electrical,
gas and Fire Code compliance, each an input); the placard wording beyond its
letter height; § 10-297 (purpose) and § 10-310 (deputies). A reading aid, not
legal advice.
-/

namespace TxLaw.Rules.Houston.Ch10FireHazards

open TxLaw TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state authority for municipal ordinance enforcement and for regulating
substandard buildings (Local Government Code §§ 54.001, 214.001). -/
def cites : List (Code × String) := [(.LG, "54.001"), (.LG, "214.001")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["10-296", "10-298", "10-299", "10-300", "10-301", "10-302", "10-303", "10-304",
   "10-305", "10-306", "10-307", "10-308", "10-309", "10-311"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## § 10-296: definitions -/

/-- § 10-296(3): a lodging house includes any house "used and occupied, or
designed and constructed so that the same may be used and occupied ... for
living quarters for ten or more persons" (and hotels, boarding homes, lodging
facilities, rooming and tenement houses, each an input). -/
def isLodgingHouse (namedKind : Bool) (capacity : Nat) : Bool := namedKind || decide (10 ≤ capacity)

/-- § 10-296(4): who answers as owner. -/
inductive Holding where
  /-- a. co-owners: "each shall be responsible" -/
  | coOwned (owners : Nat)
  /-- b. a corporation: president, general agent, general manager, each director -/
  | corporate (directors : Nat) (hasAgent hasManager : Bool)
  /-- c. owned by one and leased to another: both -/
  | leased
  /-- d. estate, receivership or trust: the fiduciary -/
  | fiduciary
  deriving DecidableEq, Repr

/-- How many persons answer as "owner". "Owner" has its "customary and ordinary
meaning and, in addition thereto" items a.–d., so a corporate owner answers itself,
beside its president, general agent, general manager and directors. -/
def answerable : Holding → Nat
  | .coOwned n => n
  | .corporate d a m => 1 + 1 + (if a then 1 else 0) + (if m then 1 else 0) + d
  | .leased => 2
  | .fiduciary => 1

/-- A corporation with a general manager and five directors: the corporation, its
president, the manager and the directors. -/
example : answerable (.corporate 5 false true) = 8 := by decide

/-! ## § 10-298: fire hazards -/

/-- § 10-298(6): combustible fibre in a wooden frame building: "in excess of 100
cubic feet", or "less than 100 cubic feet ... other than in a metal-lined wooden
bin equipped with a self-closing metal cover". Fibre must be stored at all:
zero cubic feet is no storage. -/
def fibreHazard (wooden : Bool) (cubicFeet : Nat) (inMetalBin : Bool) : Bool :=
  wooden && (decide (100 < cubicFeet) || (decide (0 < cubicFeet) && decide (cubicFeet < 100) && !inMetalBin))

/-- Exactly 100 cubic feet in an open pile is not a § 10-298(6) hazard; 99 or 101
is. -/
theorem exactly_100_is_no_hazard :
    fibreHazard true 100 false = false ∧ fibreHazard true 99 false = true ∧
    fibreHazard true 101 false = true := by decide

/-- 100 cubic feet is the only stored quantity that escapes in an open pile. -/
theorem only_100_escapes (q : Nat) : fibreHazard true q false = false ↔ q = 0 ∨ q = 100 := by
  simp only [fibreHazard, Bool.true_and, Bool.not_false, Bool.and_true, Bool.or_eq_false_iff,
    Bool.and_eq_false_iff, decide_eq_false_iff_not]
  omega

/-- § 10-298(7): a lodging house in a two-story wooden building is a hazard
unless all of a.–e. hold. -/
structure LodgingSafeguards where
  /-- a. one-hour separation between the floors -/
  floorSeparation : Bool
  /-- b. one-hour walls between rooms, ceiling to floor -/
  roomWalls : Bool
  /-- c. stairways conforming to the Building Code -/
  stairs : Bool
  /-- d. floors, walls and frame structurally sound -/
  sound : Bool
  /-- e. no other § 10-298 hazard -/
  noOtherHazard : Bool
  deriving DecidableEq, Repr

def LodgingSafeguards.all (s : LodgingSafeguards) : Bool :=
  s.floorSeparation && s.roomWalls && s.stairs && s.sound && s.noOtherHazard

/-- Facts about a building, for § 10-298. -/
structure Building where
  wooden : Bool
  /-- (1) dangerous electrical wiring or appliances (including any not to code) -/
  badElectrical : Bool
  /-- (2) dangerous gas plumbing or appliances -/
  badGas : Bool
  /-- (3) flammable liquids against the Fire Code -/
  badLiquids : Bool
  /-- (4), (5) a cafe or restaurant, or an auto repair business, inside -/
  restaurantOrGarage : Bool
  /-- one-hour fire-resistive separation of that portion -/
  separated : Bool
  fibreCubicFeet : Nat
  fibreInMetalBin : Bool
  /-- (7) a lodging house, and the stories of the building -/
  lodging : Bool
  stories : Nat
  safeguards : LodgingSafeguards
  /-- (8) substantially dilapidated and rotten, occupancy "extremely hazardous" -/
  rotten : Bool
  /-- (9) any other "dangerous, defective and hazardous condition" making
  occupancy "an extreme risk to human life" -/
  extremeRisk : Bool
  /-- (9), also required: its "continued existence ... will, under all
  probabilities, result in a loss of human life" -/
  probableLossOfLife : Bool
  deriving DecidableEq, Repr

/-- § 10-298(1)–(9): the building is a fire hazard. -/
def isFireHazard (b : Building) : Bool :=
  b.badElectrical || b.badGas || b.badLiquids ||
  (b.wooden && b.restaurantOrGarage && !b.separated) ||
  fibreHazard b.wooden b.fibreCubicFeet b.fibreInMetalBin ||
  (b.wooden && b.lodging && b.stories == 2 && !b.safeguards.all) ||
  (b.wooden && b.rotten) ||
  (b.extremeRisk && b.probableLossOfLife)

/-- Item (9) needs both elements: extreme risk alone is not enough. -/
example :
    let b : Building := ⟨false, false, false, false, false, false, 0, false, false, 1,
      ⟨false, false, false, false, false⟩, false, true, false⟩
    isFireHazard b = false ∧ isFireHazard { b with probableLossOfLife := true } = true := by
  decide

/-- Item (7) names only two-story buildings: a three-story wooden lodging house
with none of the safeguards is not a hazard under (7), only if another item
applies. -/
theorem three_story_lodging_outside_item7 :
    let b : Building := ⟨true, false, false, false, false, false, 0, false, true, 3,
      ⟨false, false, false, false, false⟩, false, false, false⟩
    isFireHazard b = false ∧ isFireHazard { b with stories := 2 } = true := by decide

/-! ## §§ 10-299, 10-305: placards -/

/-- §§ 10-299(a), 10-305(a): the heading in red "in letters at least 2 1/2 inches
high". Eighths of an inch. -/
def placardLettersOk (eighths : Nat) (red : Bool) : Bool := decide (20 ≤ eighths) && red

/-! ## §§ 10-300, 10-301: notice and the duty to abolish -/

/-- § 10-300(a), (c): notice "normally ... in writing by mail or delivery", orally
"if the circumstances are urgent and delay would endanger life", or posted by the
placard if the owner cannot be found or reached. -/
inductive NoticeMode where
  | writing | oral | posted
  deriving DecidableEq, Repr

def noticeValid (m : NoticeMode) (urgent delayEndangersLife ownerUnreachable : Bool) : Bool :=
  match m with
  | .writing => true
  | .oral => urgent && delayEndangersLife
  | .posted => ownerUnreachable

/-- Urgency without danger to life from delay does not permit oral notice. -/
example : noticeValid .oral true false false = false ∧
    noticeValid .oral true true false = true := by decide

/-- § 10-301(a): the hazard is abolished either way: "correcting the physical
condition" or "causing the building to be vacated". -/
def abolished (corrected vacated : Bool) : Bool := corrected || vacated

/-- § 10-301(b): the number of offenses: "Each day such fire hazard continues to
exist after the expiration of the time limit". Days since notice, the marshal's
limit in days. -/
def offenses301 (daysSinceNotice limitDays : Nat) : Nat := daysSinceNotice - limitDays

/-- § 10-301(b): "not less than $250.00 nor more than $2,000.00", per offense. Cents. -/
def fineRange (offenses : Nat) : Cents × Cents :=
  (perDay (dollars 250) offenses, perDay (dollars 2_000) offenses)

example : offenses301 40 30 = 10 ∧ fineRange 10 = (dollars 2_500, dollars 20_000) := by decide

/-- § 1-6(b): a fine over $500 with no mental state named requires knowledge. -/
theorem knowledge_required : knowledgeRequired (fineRange 1).2 false = true := by decide

/-! ## § 10-302: rent and new tenants -/

/-- § 10-302(a): accepting rent "after the expiration of such time limit"; each
acceptance a separate offense. -/
def rentOffense (daysSinceNotice limitDays : Nat) (abolishedYet acceptedRent : Bool) : Bool :=
  decide (limitDays < daysSinceNotice) && !abolishedYet && acceptedRent

/-- § 10-302(b): renting "to some person not theretofore renting or occupying"
after notice, "without abolishing the fire hazard". No time limit. -/
def newTenantOffense (afterNotice abolishedYet newTenant : Bool) : Bool :=
  afterNotice && !abolishedYet && newTenant

/-- On day 1 of a 30-day limit, renting to a newcomer is an offense; taking rent
from an existing tenant is not. -/
theorem new_tenant_before_limit :
    newTenantOffense true false true = true ∧ rentOffense 1 30 false true = false := by decide

/-! ## §§ 10-303, 10-304: utilities -/

/-- §§ 10-303, 10-304: the marshal orders electric (gas) service cut when the
hazard continues after the time limit and the marshal finds "the danger to human
life is materially increased" by the wiring (gas plumbing). -/
def cutService (daysSinceNotice limitDays : Nat) (continues materiallyIncreased : Bool) : Bool :=
  decide (limitDays < daysSinceNotice) && continues && materiallyIncreased

/-! ## §§ 10-305, 10-306: second placard, vacating, visits -/

/-- § 10-305: occupants must vacate "not later than forty-eight hours after" the
posted hour. Hours since posting. -/
def mayStillOccupy305 (hours : Nat) : Bool := hours ≤ 48

/-- § 10-306: "After 48 hours from the stated hour" occupying is unlawful. -/
def occupancyUnlawful306 (hours : Nat) : Bool := 48 < hours

/-- The two rules meet exactly: at no hour are both or neither in force. -/
theorem vacate_rules_meet (h : Nat) : mayStillOccupy305 h = !occupancyUnlawful306 h := by
  unfold mayStillOccupy305 occupancyUnlawful306
  by_cases h48 : h ≤ 48
  · have : ¬ 48 < h := by omega
    simp [h48, this]
  · have : 48 < h := by omega
    simp [h48, this]

/-- § 10-306: a visit is lawful if in daylight, after notice to the marshal's
office, and "not exceeding 30 minutes in any one day". Read per visit. -/
def visitsOkEach (visits : List Nat) (daylight noticed : Bool) : Bool :=
  daylight && noticed && visits.all (· ≤ 30)

/-- Read as 30 minutes in all for the day. -/
def visitsOkTotal (visits : List Nat) (daylight noticed : Bool) : Bool :=
  daylight && noticed && decide (visits.sum ≤ 30)

theorem visits_two_readings :
    visitsOkEach [20, 20] true true = true ∧ visitsOkTotal [20, 20] true true = false := by decide

/-- The total reading is always the stricter. -/
theorem total_stricter (vs : List Nat) (d n : Bool) (h : visitsOkTotal vs d n = true) :
    visitsOkEach vs d n = true := by
  simp only [visitsOkTotal, visitsOkEach, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at *
  refine ⟨h.1, fun x hx => ?_⟩
  have : x ≤ vs.sum := by
    clear h
    induction vs with
    | nil => simp at hx
    | cons a t ih =>
      simp only [List.mem_cons] at hx
      simp only [List.sum_cons]
      rcases hx with rfl | h'
      · omega
      · have := ih h'; omega
  omega

/-- § 10-306: entry by repairers, "after first giving notice ... and subject to
his regulation", is allowed without the 30-minute limit. **A choice:** other visits
are measured each by itself (`visitsOkEach`), the narrower offense, though that
leaves "in any one day" little to do; the other reading is `visitsOkTotal`. -/
def entryLawful (hours : Nat) (living : Bool) (visits : List Nat) (daylight noticed repairer : Bool) :
    Bool :=
  !occupancyUnlawful306 hours || (!living && (repairer && noticed || visitsOkEach visits daylight noticed))

/-! ## §§ 10-307 to 10-311 -/

/-- § 10-307: an owner who abolished the hazard by vacating and "thereafter
reconstitutes the fire hazard by allowing or causing human occupancy to be resumed
without correcting the hazardous physical condition": an offense each day, "No
additional notice ... required". -/
def reoccupancyOffense (vacatedToAbolish reoccupied ownerAllowedOrCaused corrected : Bool) : Bool :=
  vacatedToAbolish && reoccupied && ownerAllowedOrCaused && !corrected

/-- Squatters the owner neither allowed nor caused make him no offender. -/
example : reoccupancyOffense true true false false = false ∧
    reoccupancyOffense true true true false = true := by decide

/-- § 10-308: tearing down or defacing a placard: $250–$2,000. -/
def placardOffense (toreOrDefaced : Bool) : Bool := toreOrDefaced

/-- § 10-309: once the marshal finds the conditions gone, "it shall be lawful to
occupy the building". -/
def occupancyLawful (marshalFindsRemedied : Bool) (hoursSincePlacard : Nat) : Bool :=
  marshalFindsRemedied || !occupancyUnlawful306 hoursSincePlacard

/-- § 10-311: every building with a § 10-298 hazard is "declared a public
nuisance"; and the marshal is "directed to proceed with immediate abatement action
pursuant to this article whenever he finds upon inspection thereof that the
continued occupancy of any building constitutes a substantial hazard to human life
from potential conflagration". **A choice:** "any building" is read as any of the
buildings the section has just declared nuisances: the inspection is "thereof", and
the action is "pursuant to this article", whose placards and duties (§§ 10-299,
10-301) reach only a fire hazard. -/
def immediateAbatement (b : Building) (substantialHazard : Bool) : Bool :=
  isFireHazard b && substantialHazard

/-- A building fitting none of items (1)–(9) is not reached, whatever the finding. -/
example :
    let b : Building := ⟨false, false, false, false, false, false, 0, false, false, 1,
      ⟨false, false, false, false, false⟩, false, false, false⟩
    immediateAbatement b true = false ∧
    immediateAbatement { b with badGas := true } true = true := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def thirtyMinutes : OpenQuestion where
  sections := [(.LG, "214.001")]
  question := "Houston Code § 10-306: do 'short visits not exceeding 30 minutes in any one \
    day' limit each visit to 30 minutes or all visits in a day to 30 minutes together?"
  assumed := "Both readings are modelled (`visitsOkEach`, `visitsOkTotal`); \
    `entryLawful` computes with the per-visit one."

def immediateAbatementScope : OpenQuestion where
  sections := [(.LG, "214.001")]
  question := "Houston Code § 10-311: does the duty of immediate abatement reach 'any \
    building' whose occupancy is a substantial conflagration hazard, or only one with \
    a § 10-298 condition?"
  assumed := "Only one with a § 10-298 condition (`immediateAbatement`)."

theorem thirtyMinutes_settled : Settled thirtyMinutes := sorry
theorem immediateAbatementScope_settled : Settled immediateAbatementScope := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch10FireHazards
