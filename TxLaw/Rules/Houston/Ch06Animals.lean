import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 6: animals and fowl

Written from the printed code (Supplement No. 92; Chapter 6 as adopted by
Ord. No. 2022-44 and amended by Ord. No. 2026-0389), in three passes:

1. **Types** – a fine range, a day count, a few small records of facts (an
   animal outside, a catch, a keeping of fowl, a dog's tags, a registration's
   history).
2. **The text, clause by clause** – Article I (at large, catching, care,
   livestock, rabies quarantine, feeding strays, the BARC Foundation board),
   Article II (fowl, rabbits and guinea pigs), Article III (wild animals),
   Article IV (dogs and cats: numbers, microchips, registration, vaccination,
   impoundment, breeders, sales, commercial pet service facilities, the
   shelter advisory committee), Article V (redemption and disposition) and
   Article VI (dangerous, aggressive and public nuisance dogs).
3. **Statements and proofs**, each next to the rule it is about.

Judgment standards ("adequate shelter", "humane manner", "substantially
interferes", "reasonably believes") are Bool inputs: the sections that turn on
them are covered in part.

What the text leaves open, each stated as a theorem:

* **"Running at large" reaches the owner's own yard.** § 6-1 defines it as
  being "on public or private property without its owner or a person having
  direct physical control", and § 6-4 forbids an owner to permit "any animal"
  to run at large. § 6-101(a) lets a dog be at large on property without
  street access. Read literally, a dog alone in its fenced back yard breaks
  § 6-4 and not § 6-101 (`fenced_yard_readings`); reading "private property"
  as another's property closes it, and for dogs the specific § 6-101(a) would
  likely control the general § 6-4 (the specific-over-general canon; cf.
  Gov't Code § 311.026, which § 1-2 does not adopt). § 6-101(a) itself
  speaks of a dog "at large" on its own property, which supports the literal
  definition.
* **Fowl larger than a macaw are "wild animals".** § 6-51's list includes
  "fowl larger than a macaw"; turkeys, geese and pea-fowl are, and Article II
  regulates keeping them. Read literally they are also barred by § 6-52
  (`turkey_is_wild_on_the_list`); read through the lead-in "wild by nature",
  they are not.
* **Guineas and roosters for show.** § 6-34 allows guineas (and chickens) for
  public showing "notwithstanding anything in this article", "provided the
  conditions set forth in this article are observed"; § 6-37 bans guineas and
  § 6-38 roosters outright (`guinea_show_readings`).
* **Exactly 100 feet.** §§ 6-31 and 6-32 forbid keeping fowl "within 100
  feet", and § 6-35 caps those kept "at least 100 feet" away; if "within"
  includes 100, both reach a pen at exactly 100 feet (`hundred_feet_both`).
  This is a harmless overlap, not a conflict: the cap authorizes nothing, so
  the ban governs; read "within" as strictly less and the two meet exactly.
* **Commercial keepers near homes escape the 30-bird cap.** § 6-35's first
  sentence (30 per keeper) reaches only keepers at least 100 feet away; a
  commercial keeper inside 100 feet, lawful under § 6-33, is held only to the
  40-per-lot cap of the second sentence, which is not so limited, while the
  same keeper at 150 feet is held to 30 (`commercial_near_home_uncapped`).
* **The horse-stable sizes do not nest.** § 6-7(2)a. requires 100 square feet
  for horses "up to 1,000 pounds" but only walls one and a half times the
  horse's length above that, which a horse over 1,000 pounds shorter than 80
  inches meets with less than 100 square feet (`heavier_horse_smaller_stable`).
  Mostly theoretical: horses that heavy are usually about eight feet long
  (144-inch walls), and § 6-7(1)'s "adequate space" still applies.
* **The film defense overlaps the production permit.** § 6-58(b) needs five
  days' notice and no insurance; the § 6-54 permit for the same production
  needs 20 days and $100,000 of insurance (`film_defense_overlaps_permit`);
  § 6-58(c) keeps § 6-52 for the time the animal is not on set.
* **The § 6-76 "combination" clause adds nothing.** Four dogs or four cats
  are already barred; a combination "exceeding three adult dogs and three
  adult cats" can only be one of those (`combination_clause_vacuous`).
* **An unvaccinated puppy's registration may never expire.** § 6-90(a)
  issues registrations "subject to" § 6-94's defenses, one being age under four
  months; § 6-89(a)(1) ends a registration when "the current rabies
  vaccination that was evidenced" expires, and there is none
  (`puppy_registration_never_expires`). This assumes that Health and Safety Code
  § 826.021(c), which bars registering "an animal that has not been vaccinated
  in accordance with this section", does not reach a puppy not yet due.
* **"Fails to obtain both".** § 6-89(a)(6) puts a late fee on an applicant
  who "fails to obtain both" a vaccination and a renewal: missing both, or
  missing either (`late_fee_readings_differ`). It is also listed as an
  expiration "event" though it is a fee.
* **§ 6-87(a)(3) repeats (a)(1).** Seniors "shall obtain a sterilized pet
  registration ... for an initial registration fee and the regular payment of a
  renewal fee", which is what (a)(1) asks of everyone (`senior_clause_same`).
* **Two holding periods for one dog, and notice after title passes.**
  § 6-102(b) holds a chipped or tagged dog six days; § 6-102(c) holds a dog
  "with a city license tag more than one year past the expiration date" 48
  hours; a dog with both gets both (`holding_periods_overlap`). A dog with
  only a current city license tag must be notified under (b) yet is held 48
  hours under (c), while mailed notice is deemed received up to three days
  after mailing (`mailed_notice_after_title_passes`). Reading a city license
  tag as an "identification tag" would close this, but (b) lists the two
  separately.
* **Broken cross-references.** § 6-137(c)(4) sends an ill animal to
  "subsection (g)", which forbids sale to dealers; the illness procedure is
  (f) (`ill_animal_reference_broken`). § 6-155(f) appeals "the order ... issued
  under subsection (f)", itself; and (d)(4) and (e) cite an appeal "under
  subsection (h)", which does not exist (`dangerous_dog_appeal_references`).
* **Mandatory destruction where the state says "may".** § 6-153(g) says the
  court "shall order the dog to be humanely destroyed" on a finding of death
  or serious bodily injury; Health and Safety Code § 822.003(e), which
  § 6-153(a) says the section complies with, makes destruction for serious
  bodily injury discretionary (`destruction_mandatory_vs_state`).
* **Two penalties for a dangerous dog at large.** § 6-101(c) fines $500 to
  $2,000 a day; § 6-161 makes a violation of Health and Safety Code chapter
  822, subchapter D (which requires restraint) a Class C misdemeanor, at most
  $500 (`dangerous_dog_at_large_two_penalties`). § 6-1(c) says a violation
  that is also a state offense "shall be punishable as provided thereunder",
  and Health and Safety Code § 822.045 makes the failure (and any breach of a
  municipal dangerous-dog regulation) a Class C misdemeanor (Class B on a
  repeat), so § 6-1(c) would displace § 6-101(c)'s own $500 floor.
* **A hearing clock that starts elsewhere.** § 6-170(b) has the appeal of a
  removal order filed "with municipal court", but the hearing is due "within
  ten calendar days of the director's receipt of the notice of appeal"
  (`removal_hearing_clock`).
* **An appeal period that runs from mailing.** § 6-116 allows ten calendar
  days "after the first date of mailing"; mail that takes that long leaves no
  time (`breeder_appeal_from_mailing`).

Choices, each marked "**A choice:**" where made: "within N feet" includes N;
"over 18 years of age" is 19 or older; business days are Monday to Friday,
holidays not counted; a registration's day counts are whole days; "having direct
physical control" qualifies the owner too; § 6-33's daily cleaning is a duty of
its own; § 6-96 overrides only the registration exception to sterilization; a
revoked licensee is still barred on the first anniversary, and a breeder's permit
has expired on it; § 6-58's two defenses need no lawful possession; § 6-33 does not
by itself require a commercial keeper far from homes to keep birds inside buildings.
A year is a calendar year (§ 1-2).

Not modelled: the director's rules and the city fee schedule's amounts
(§§ 6-2.1, 6-56, 6-87(b), 6-123); the BARC Foundation's purposes and finances
(§§ 6-26, 6-28, 6-30, 6-30.1); the fractions of an inch in § 6-7(2)d., which
the printed text lost; hearings with no deadline; what counts as "humane",
"adequate" or "sanitary". A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch06Animals

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections Chapter 6 cites and builds on. -/
def cites : List (Code × String) :=
  [(.HS, "826.021"), (.HS, "822.001"), (.HS, "822.003"), (.HS, "822.041"),
   (.HS, "822.042"), (.HS, "822.0421"), (.HS, "822.0424"), (.HS, "822.045"),
   (.HS, "823.001"), (.HS, "823.005"), (.HS, "829.001"), (.AG, "142.001"),
   (.BC, "71.002"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["6-1", "6-3", "6-4", "6-6", "6-7", "6-9", "6-10", "6-11", "6-12", "6-13", "6-14",
   "6-15", "6-16", "6-17", "6-18", "6-18.1", "6-19", "6-23", "6-24", "6-25", "6-27",
   "6-29", "6-31", "6-32", "6-33", "6-34", "6-35", "6-36", "6-37", "6-38", "6-39",
   "6-51", "6-52", "6-53", "6-54", "6-55", "6-57", "6-58",
   "6-76", "6-85", "6-86", "6-87", "6-89", "6-90", "6-94", "6-95", "6-96",
   "6-101", "6-102", "6-111", "6-112", "6-113", "6-114", "6-115", "6-116", "6-117",
   "6-118", "6-119", "6-121", "6-122", "6-124", "6-126", "6-132", "6-133", "6-136",
   "6-137", "6-138", "6-140", "6-141", "6-151", "6-153", "6-154", "6-155", "6-158",
   "6-160", "6-161", "6-165", "6-166", "6-167", "6-168", "6-169", "6-170"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types and common rules -/

/-- § 6-1(c) "The violation of any provision of this chapter is hereby declared to
be unlawful"; with no penalty of its own, § 1-6(a) applies: "a fine of not
exceeding $500.00 ... Each day any violation ... shall continue shall constitute a
separate offense." -/
def generalPenalty : FineRange := ⟨0, generalFineCap⟩

/-- § 1-6(b): where the fine can exceed $500 and the provision states no culpable
mental state, the offender must have acted "with knowledge". `dispensed`: the
provision itself says it applies "without regard to" a mental state, as § 6-3 does
for running at large. `Common.knowledgeRequired` plus that dispensation. -/
def knowledgeRequiredUnlessDispensed (maxFine : Cents) (mentalStateStated dispensed : Bool) : Bool :=
  knowledgeRequired maxFine mentalStateStated && !dispensed

/- Business days are Monday to Friday (`Common.isBusinessDay`). **A choice:** city
holidays are not counted (`noHolidays`), so the `k`-th business day after `d` is
`plusBusinessDays noHolidays d k`, and `d` plus `k` calendar days is `d.plus k`. -/

/-- The tenth business day after Friday 11 December 2026 is Friday 25 December
(holidays not counted). -/
example : plusBusinessDays noHolidays (date 2026 12 11) 10 = date 2026 12 25 := by decide

/-! ## 2. Article I: in general -/

/-! ### §§ 6-1, 6-3, 6-4, 6-101: running at large -/

/-- Where an animal is, for "running at large". -/
structure Outing where
  /-- someone, the owner or another, has "direct physical control" of it: "the use
  of a tether or other bodily restraint by a person capable of controlling the
  animal" (§ 6-1). The owner's presence alone is not control. **A choice:** in
  § 6-1's "without its owner or a person having direct physical control",
  "having ..." qualifies the owner too, as § 6-101(a) says outright -/
  directControl : Bool
  /-- it is on its owner's property -/
  onOwnersProperty : Bool
  /-- it is on, or the property it is on gives it access to, a sidewalk, street,
  or common area (§ 6-101(a)) -/
  reachesStreet : Bool
  /-- § 6-4(b)(1), § 6-101(b): a dog in an off-leash site under § 32-11 -/
  offLeashSite : Bool
  /-- § 6-4(b)(2): a feral cat in a trap, neuter, and return program -/
  tnrCat : Bool
  /-- § 6-1: "staked, tied or hobbled in any manner as to allow the animal to
  access public streets or sidewalks" -/
  stakedToStreet : Bool := false
  /-- § 6-1: a community cat, "any unowned, socialized, or feral free-roaming
  domestic cat"; community cats "shall not be subject to provisions of this
  chapter that are directed at owned animals" -/
  communityCat : Bool := false
  deriving DecidableEq, Repr

/-- § 6-1, as written: "an animal that is allowed to go on public or private
property without its owner or a person having direct physical control over the
animal; the terms include any animal that is staked, tied or hobbled in any manner
as to allow the animal to access public streets or sidewalks". -/
def atLargeLiteral (o : Outing) : Bool := !o.directControl || o.stakedToStreet

/-- § 6-1, reading "private property" as another's property: an animal on its
owner's own property, with no way to the street, is not at large. -/
def atLargeNarrow (o : Outing) : Bool :=
  (!o.directControl && (!o.onOwnersProperty || o.reachesStreet)) || o.stakedToStreet

/-- § 6-4(a) "It is unlawful for an owner to permit any animal or fowl to run at
large", less the (b) defenses. § 6-3: the owner is liable "without regard to
whether the person was acting with a culpable mental state", so no knowledge input.
It is directed at owners, so § 6-1 takes community cats out of it. -/
def section6_4 (atLarge : Outing → Bool) (o : Outing) : Bool :=
  atLarge o && !o.offLeashSite && !o.tnrCat && !o.communityCat

/-- § 6-101(a): it is unlawful "to allow the dog to be at large without the owner or
person in charge having direct physical control"; but the dog may be at large "on
property that does not provide the animal with access to a sidewalk, street, or
common areas". (b): the off-leash defense. -/
def section6_101a (o : Outing) : Bool :=
  !o.directControl && (o.reachesStreet || o.stakedToStreet) && !o.offLeashSite

/-- A dog alone in its owner's fenced back yard. -/
def fencedYard : Outing :=
  { directControl := false, onOwnersProperty := true, reachesStreet := false,
    offLeashSite := false, tnrCat := false }

/-- Finding: read literally, § 6-4 forbids what § 6-101(a) allows: the dog in its
fenced yard is "running at large". Reading "private property" as another's
property, the two agree. -/
theorem fenced_yard_readings :
    section6_4 atLargeLiteral fencedYard = true ∧
    section6_101a fencedYard = false ∧
    section6_4 atLargeNarrow fencedYard = false := by decide

/-- A dog walked on a leash on a public sidewalk is not at large on either reading;
the same dog walking unleashed beside its owner is. -/
example :
    let walk : Outing :=
      { directControl := true, onOwnersProperty := false, reachesStreet := true,
        offLeashSite := false, tnrCat := false }
    section6_4 atLargeLiteral walk = false ∧ section6_4 atLargeNarrow walk = false ∧
    section6_101a walk = false ∧
    section6_101a { walk with directControl := false } = true ∧
    section6_4 atLargeLiteral { walk with stakedToStreet := true } = true := by decide

/-- A roaming community cat is outside § 6-4. -/
example : section6_4 atLargeLiteral
    { directControl := false, onOwnersProperty := false, reachesStreet := true,
      offLeashSite := false, tnrCat := false, communityCat := true } = false := by decide

/-- Under the narrow reading, whenever § 6-4 does not reach a dog, neither does
§ 6-101(a). (For dogs, the specific § 6-101(a) would likely control the general § 6-4
anyway, by the specific-over-general canon.) -/
theorem narrow_reading_consistent (o : Outing) (h : section6_4 atLargeNarrow o = false)
    (hc : o.tnrCat = false) (hcc : o.communityCat = false) : section6_101a o = false := by
  obtain ⟨d, own, street, off, tnr, staked, cc⟩ := o
  cases d <;> cases own <;> cases street <;> cases off <;> cases staked <;>
    simp_all [section6_4, atLargeNarrow, section6_101a]

/-- § 6-101(c)–(e): allowing a dangerous, aggressive or public nuisance dog to be
at large, a fine for each day. -/
def dangerousAtLargeFine : FineRange := ⟨dollars 500, dollars 2_000⟩
/-- § 6-101(d). -/
def aggressiveAtLargeFine : FineRange := ⟨dollars 250, dollars 1_000⟩
/-- § 6-101(e). -/
def nuisanceAtLargeFine : FineRange := ⟨dollars 200, dollars 1_000⟩

/-- Every range runs low to high, and the three are ordered by their floors. -/
theorem at_large_fines_ordered :
    nuisanceAtLargeFine.lo < aggressiveAtLargeFine.lo ∧
    aggressiveAtLargeFine.lo < dangerousAtLargeFine.lo ∧
    nuisanceAtLargeFine.hi = aggressiveAtLargeFine.hi ∧
    aggressiveAtLargeFine.hi < dangerousAtLargeFine.hi := by decide

/-- A dangerous dog at large for three days: $1,500 to $6,000. -/
example : dangerousAtLargeFine.times 3 = ⟨dollars 1_500, dollars 6_000⟩ := by decide

/-- § 6-3 dispenses with a mental state for running at large, so § 1-6(b)'s
knowledge requirement does not reach § 6-101(c) despite its $2,000 maximum; it does
reach § 6-17(b)(6), which states none. -/
example : knowledgeRequiredUnlessDispensed (dollars 2_000) false true = false := by decide
example : knowledgeRequiredUnlessDispensed (dollars 2_000) false false = true := by decide

/-! ### § 6-6: catching animals -/

/-- Who catches. -/
inductive Catcher where
  | police | animalEnforcement | humaneOrg | pestControl | other
  deriving DecidableEq, Repr

/-- § 6-6(a): "a police officer, an animal enforcement officer, a member or employee
of a humane organization approved by the director, or a licensed employee of a
licensed pest control service". -/
def Catcher.authorized : Catcher → Bool
  | .other => false
  | _ => true

/-- § 6-1 "Extreme weather conditions": "below 32 degrees Fahrenheit or above 90
degrees Fahrenheit, or a ... warning has been issued". -/
def extremeWeather (tempF : Int) (warning : Bool) : Bool :=
  decide (tempF < 32) || decide (90 < tempF) || warning

structure CatchFacts where
  catcher : Catcher
  /-- (b)(1) unlawfully at large on property the catcher possesses or controls -/
  atLargeOnCatchersProperty : Bool
  /-- (b)(2) "caught and held in a humane manner" -/
  humane : Bool
  /-- (b)(3) "promptly reported to BARC animal services" -/
  reported : Bool
  domestic : Bool
  /-- (b)(3) proviso: a domestic animal "was brought to BARC animal services" -/
  broughtToBarc : Bool
  /-- (c) an estray under Agriculture Code § 142.001 -/
  estray : Bool
  usedTrap : Bool
  tempF : Int
  warning : Bool
  deriving DecidableEq, Repr

/-- § 6-6(b): all three conditions. -/
def catchDefense (f : CatchFacts) : Bool :=
  f.atLargeOnCatchersProperty && f.humane && f.reported && (!f.domestic || f.broughtToBarc)

/-- § 6-6(a)–(c). -/
def catchOffense (f : CatchFacts) : Bool :=
  !f.estray && !f.catcher.authorized && !catchDefense f

/-- § 6-6(d): "Notwithstanding anything to the contrary in this section", trapping
by anyone else in extreme weather; neither the (b) defenses nor, on its words, the
(c) estray exclusion apply. -/
def trapOffense (f : CatchFacts) : Bool :=
  !f.catcher.authorized && f.usedTrap && extremeWeather f.tempF f.warning

/-- A homeowner who traps a stray dog in the yard, humanely, reports it and brings it
to BARC: a defense at 80 °F, none at 91 °F. 32 and 90 themselves are not extreme. -/
example :
    let f : CatchFacts :=
      { catcher := .other, atLargeOnCatchersProperty := true,
        humane := true, reported := true, domestic := true, broughtToBarc := true,
        estray := false, usedTrap := true, tempF := 80, warning := false }
    catchOffense f = false ∧ trapOffense f = false ∧
    trapOffense { f with tempF := 91 } = true ∧
    trapOffense { f with tempF := 90 } = false ∧
    trapOffense { f with tempF := 32 } = false ∧
    trapOffense { f with tempF := 31 } = true := by decide

/-! ### § 6-7: care of animals -/

/-- § 6-7(14): a tether may not be "less than ten feet in length or five times the
length of the dog measured from nose to the base of the tail, whichever is longer";
nor, by its weight or construction, cause "injury or visible discomfort to the
dog", nor be unattached to a fitted collar or harness, nor "a chain". Lengths in
inches. -/
def tetherOk (tetherIn dogIn : Nat) (causesInjury fittedCollar isChain : Bool)
    (visibleDiscomfort : Bool := false) : Bool :=
  decide (max 120 (5 * dogIn) ≤ tetherIn) && !causesInjury && !visibleDiscomfort &&
  fittedCollar && !isChain

/-- A 12-foot tether that visibly distresses a 24-inch dog is not allowed. -/
example : tetherOk 144 24 false true false = true ∧
    tetherOk 144 24 false true false (visibleDiscomfort := true) = false := by decide

/-- For a dog 24 inches or longer, the five-times rule governs; shorter, ten feet. -/
theorem tether_minimum (dogIn : Nat) :
    max 120 (5 * dogIn) = if 24 ≤ dogIn then 5 * dogIn else 120 := by
  split <;> omega

/-- § 6-7(13): a dog left outside on a tether needs (a) adequate shelter, (b) an
area to avoid standing water, and (c) clean water. The adequacy of each is a judgment. -/
def tetheredOutsideOk (shelterAdequate avoidsWater cleanWater : Bool) : Bool :=
  shelterAdequate && avoidsWater && cleanWater

/-- § 6-7(2) horse stable. Lengths in inches, area in square inches.
a. "at least 100 square feet for horses weighing up to 1,000 pounds; stables for
horses weighing over 1,000 pounds shall have a wall length of at least one and a half
times the horse's length". **A choice:** every wall, so the shortest. -/
def stableSizeOk (weightLb horseLenIn shortestWallIn areaSqIn : Nat) : Bool :=
  if weightLb ≤ 1000 then decide (14_400 ≤ areaSqIn)
  else decide (3 * horseLenIn ≤ 2 * shortestWallIn)

/-- § 6-7(2)d.: what stands above the walls or partitions. -/
inductive Grille where
  | solid
  | bars (gapIn : Nat) (toCeiling : Bool)
  | mesh (openingIn : Nat) (toCeiling : Bool)
  deriving DecidableEq, Repr

/-- § 6-7(2)d.: "metal bars or heavygauge wire mesh extending to the ceiling to allow
the horses to see each other"; bars "no more than three inches apart", mesh "openings
of no more than two inches". -/
def Grille.ok : Grille → Bool
  | .solid => false
  | .bars gap toCeiling => toCeiling && decide (gap ≤ 3)
  | .mesh opening toCeiling => toCeiling && decide (opening ≤ 2)

/-- § 6-7(2)b., d., e.: ceiling "at least ten feet, with a minimum clearance of three
feet and six inches above the horse's head"; walls "at least eight feet tall"; "For
stables containing multiple horses", bars or mesh to the ceiling (`Grille.ok`); doors
"at least seven feet in height and 45 inches wide". -/
def stableBuildOk (ceilingIn headIn wallIn : Nat) (multipleHorses : Bool) (grille : Grille)
    (doorHIn doorWIn : Nat) : Bool :=
  decide (120 ≤ ceilingIn) && decide (headIn + 42 ≤ ceilingIn) && decide (96 ≤ wallIn) &&
  (!multipleHorses || grille.ok) && decide (84 ≤ doorHIn) && decide (45 ≤ doorWIn)

/-- Solid partitions fail a multiple-horse barn; a single-horse stall needs no bars
or mesh, so the size of a window's mesh does not matter there. -/
example : stableBuildOk 120 60 96 true .solid 84 45 = false ∧
    stableBuildOk 120 60 96 true (.bars 3 true) 84 45 = true ∧
    stableBuildOk 120 60 96 false (.mesh 4 false) 84 45 = true := by decide

/-- Finding: a 1,001-pound horse 78 inches long may have a 117-by-117-inch stall,
95 square feet; a 1,000-pound horse needs 100. The gap needs a horse over 1,000 pounds
shorter than 80 inches (1.5 × 80 = 120 inches, 100 square feet), which is rare; and
§ 6-7(1)'s "adequate space ... relative to the animal's ... size" still applies. -/
theorem heavier_horse_smaller_stable :
    stableSizeOk 1001 78 117 (117 * 117) = true ∧
    stableSizeOk 1000 78 117 (117 * 117) = false ∧
    117 * 117 < 14_400 := by decide

/-- § 6-7(9): "No person shall drive an animal drawing a wagon or other loaded vehicle
faster than at a walk." -/
def wagonPaceOk (atWalkOrSlower : Bool) : Bool := atWalkOrSlower

/-! ### § 6-9: wild birds -/

/-- § 6-9(a) shooting or catching "any wild bird"; (b) the affirmative defenses reach
only "the person ensnaring or catching", a permitted rehabilitator or a government
employee testing for zoonotic disease. Shooting has no defense. -/
def wildBirdOffense (shoots catches rehabilitator govTesting : Bool) : Bool :=
  shoots || (catches && !(rehabilitator || govTesting))

example : wildBirdOffense true false true true = true := by decide

/-! ### §§ 6-10 to 6-16: livestock -/

/-- § 6-10: breeding livestock is lawful only "within the confines of an enclosure",
a barn or building. -/
def breedingOffense (inEnclosure : Bool) : Bool := !inEnclosure

/-- § 6-11: driving cattle, horses, mules, hogs, sheep or goats over the streets
needs "prior written permission from the chief of police", who "shall grant
permission unless" it would burden traffic or endanger the public (a judgment). -/
def droveOffense (writtenPermission : Bool) : Bool := !writtenPermission
def chiefMustGrant (burdenOrDanger : Bool) : Bool := !burdenOrDanger

/-- § 6-12(a) staking on another's property without "written consent by way of a
sworn or unsworn declaration"; (b) obstructing a street or sidewalk, or staking so the
animal can reach one; (c) tying to a tree in a street or public place, or to another's
fence or lamppost without such consent. **A choice:** consent saves only the fence or
lamppost, since a street tree is not "the property of another" person who could consent. -/
def stakingOffense (onOthersLand consent reachesStreet streetTree othersFence : Bool) : Bool :=
  (onOthersLand && !consent) || reachesStreet || streetTree || (othersFence && !consent)

/-- § 6-15: the exemptions from §§ 6-13 and 6-14. -/
structure LivestockExemption where
  /-- (1) temporary keeping by a slaughterhouse, veterinary hospital, fair, show or circus -/
  temporaryUse : Bool
  /-- (2) teaching or research at a medical or veterinary school, licensed hospital,
  nonprofit degree-granting college, or a high school agricultural facility -/
  teachingResearch : Bool
  /-- (2) a high school facility must be on public-school-district or private-school property -/
  highSchoolFacility : Bool
  onSchoolProperty : Bool
  /-- (3) city goats managing vegetation on city property -/
  cityGoats : Bool
  deriving DecidableEq, Repr

def LivestockExemption.applies (e : LivestockExemption) : Bool :=
  e.temporaryUse || (e.teachingResearch && (!e.highSchoolFacility || e.onSchoolProperty)) ||
  e.cityGoats

/-- § 6-13: "It is unlawful for any person to keep or maintain one or more hogs, swine,
pigs, potbellied pigs, or goats", unless § 6-15 exempts. -/
def swineGoatOffense (count : Nat) (e : LivestockExemption) : Bool :=
  decide (1 ≤ count) && !e.applies

/-- § 6-14(a): "a minimum area of 5,000 square feet for the first animal and 2,500
additional square feet for each additional animal". -/
def livestockArea (n : Nat) : Nat := if n = 0 then 0 else 5_000 + 2_500 * (n - 1)

/-- Equivalently, 2,500 square feet for each animal plus one more share. -/
theorem livestock_area_formula (n : Nat) (h : 1 ≤ n) : livestockArea n = 2_500 * (n + 1) := by
  simp only [livestockArea]; split <;> omega

/-- Two horses need 7,500 square feet; four need 12,500. -/
example : livestockArea 2 = 7_500 ∧ livestockArea 4 = 12_500 := by decide

/-- § 6-14(a), (b), with § 6-15. (a) applies to "any uncovered parcel of land"; (b)
"within 100 feet of any actual residence or building used for human habitation (other
than that of the owner ...), or any restaurant ..., or any church, school or
hospital". **A choice:** "within 100 feet" includes 100. -/
def livestockOffense (n areaSqFt : Nat) (uncovered : Bool) (nearestFt : Nat)
    (e : LivestockExemption) : Bool :=
  decide (1 ≤ n) && !e.applies &&
  ((uncovered && decide (areaSqFt < livestockArea n)) || decide (nearestFt ≤ 100))

/-- § 6-14(c): the § 6-7(2) stable standards do not apply to structures "with a valid
building permit in existence on or before March 26, 2014", unless altered, or the
permit is suspended or revoked. -/
def stableStandardsApply (permitDate : Option Day) (altered permitRevoked : Bool) : Bool :=
  match permitDate with
  | some d => decide (date 2014 3 26 < d) || altered || permitRevoked
  | none => true

example : stableStandardsApply (some (date 2014 3 26)) false false = false := by decide
example : stableStandardsApply (some (date 2014 3 27)) false false = true := by decide

/-- § 6-16(b): manure "removed from their premises at least twice in each week". -/
def manureOk (removalsThisWeek : Nat) (covered screened : Bool) : Bool :=
  decide (2 ≤ removalsThisWeek) && covered && screened

/-! ### §§ 6-17 to 6-19: disease control -/

/-- Where a biting animal is quarantined under § 6-17(b)(2). -/
inductive QuarantinePlace where
  | barcShelter | approvedFacility | ownersPremises
  deriving DecidableEq, Repr

/-- § 6-17(b)(2)b. "240 hours from the date and time of the incident"; (b)(4) the same
on the owner's premises. Hours from the incident. -/
def quarantineHours : Nat := 240

/-- § 6-17(b)(1): surrender "for observation for a period lasting not more than 10 days
after the date of the incident". An incident at hour `h` (below 24) of day 0 ends its
240 hours by the end of the tenth day after: the two measures agree. -/
theorem quarantine_fits_ten_days (h : Nat) (hh : h < 24) : h + quarantineHours ≤ 11 * 24 := by
  simp only [quarantineHours]; omega

/-- § 6-17(b)(4): "The following dogs and cats may be quarantined" at home: with the
director's approval, "a current rabies vaccination at the time of the incident", and
one of: confined in a building or secure enclosure; restrained without access to
sidewalks, streets and common areas; under the owner's direct physical control. -/
def homeQuarantineEligible (dogOrCat approved vaccinated confined restrained direct : Bool) :
    Bool :=
  dogOrCat && approved && vaccinated && (confined || restrained || direct)

/-- A vaccinated ferret confined indoors may not be quarantined at home. -/
example : homeQuarantineEligible false true true true false false = false := by decide

/-- § 6-17(b)(5): a private veterinarian's report "within 24 hours after the
examination". -/
def vetReportOnTime (hoursAfterExam : Nat) : Bool := decide (hoursAfterExam ≤ 24)

/-- § 6-17(b)(6): "fined not less than $100.00 nor more than $2,000.00". -/
def quarantineFine : FineRange := ⟨dollars 100, dollars 2_000⟩

/-- § 6-18.1: "any dog or cat that is quarantined at the BARC animal shelter ... shall
be sterilized"; one quarantined at home or at an approved private facility is exempt.
§ 6-18: a dog may not be released until microchipped and registered. -/
def mustSterilize (dogOrCat : Bool) : QuarantinePlace → Bool
  | .barcShelter => dogOrCat
  | _ => false

example : mustSterilize true .barcShelter = true ∧ mustSterilize false .barcShelter = false := by
  decide

def mayRelease (microchipped registered : Bool) : Bool := microchipped && registered

/-- § 6-19: a veterinarian reports a communicable disease "within 24 hours". -/
def diseaseReportOnTime (hours : Nat) : Bool := decide (hours ≤ 24)

/-! ### §§ 6-23 to 6-25: strays -/

/-- § 6-23(a): "any three or more dogs or cats" that come and go of their own volition
and are not in a community cat or trap, neuter, and return program. -/
def congregation (freeRoamingNotInProgram : Nat) : Bool := decide (3 ≤ freeRoamingNotInProgram)

/-- § 6-23(c): fed "solely for the purpose of apprehending" them for the shelter, a
humane organization, sterilization, or to assume ownership. -/
def feedingOffense (intentional : Bool) (animals : Nat) (solelyToApprehend : Bool) : Bool :=
  intentional && congregation animals && !solelyToApprehend

/-- § 6-24: remove feces promptly and carry materials; the owner of the premises (or
agent) has a defense. (d) "not less than $75.00 or more than $500.00. Each act ... is a
separate offense." -/
def feces (removed carriesMaterials premisesOwner : Bool) : Bool :=
  (!removed || !carriesMaterials) && !premisesOwner

def fecesFine : FineRange := ⟨dollars 75, dollars 500⟩

/-- § 6-25: a person who has fed or cared for a domestic animal "for longer than three
consecutive days", outside an approved community cat program, "shall be considered to
be the owner". -/
def deemedOwner (consecutiveDays : Nat) (inCcp has6_23Defense : Bool) : Bool :=
  decide (3 < consecutiveDays) && !inCcp && !has6_23Defense

example : deemedOwner 3 false false = false ∧ deemedOwner 4 false false = true := by decide

/-! ### §§ 6-27, 6-29: the BARC Foundation board -/

/-- § 6-27(b): "Odd-numbered positions shall have terms that expire June 30 of
odd-numbered years. Even-numbered positions ... of even-numbered years." Terms are two
years. -/
def termExpires (position year : Nat) : Bool := position % 2 == year % 2

/-- Of the 15 positions, eight expire in odd years and seven in even years. -/
theorem board_staggering :
    ((List.range 15).map (· + 1)).countP (termExpires · 2027) = 8 ∧
    ((List.range 15).map (· + 1)).countP (termExpires · 2028) = 7 := by decide

/-- § 6-29(d): "A majority of the members of the board shall constitute a quorum;
however, in the event of a vacancy on the board, a majority of the remaining members". -/
def quorum (seated : Nat) : Nat := seated / 2 + 1

example : quorum 15 = 8 ∧ quorum 12 = 7 := by decide

/-- § 6-29(c): "at least four times a year"; § 6-27(h): a $10,000 bond for each member. -/
def foundationMeetingsOk (n : Nat) : Bool := decide (4 ≤ n)
def boardBond (members : Nat) : Cents := dollars 10_000 * members

/-! ## 3. Article II: fowl, rabbits and guinea pigs -/

/-- The animals Article II names. -/
inductive Kind where
  | chicken | turkey | goose | duck | peafowl | guinea | rabbit | guineaPig
  /-- parakeets, canaries, parrots, cockatoos, macaws "or similar birds" -/
  | cageBird
  /-- § 6-31(a) "any other bird or fowl" (pigeons, quail and the like) -/
  | otherBird
  deriving DecidableEq, Repr

def Kind.isFowl : Kind → Bool
  | .rabbit | .guineaPig => false
  | _ => true

/-- Facts about one keeping. -/
structure Keeping where
  kind : Kind
  /-- a rooster ("roosters or male chickens", § 6-38) -/
  male : Bool
  /-- straight-line feet from the pen to the nearest other residence, church, school or
  hospital -/
  distanceFt : Nat
  /-- § 6-33: kept for sale "in batteries or coops arranged inside of buildings" -/
  commercialInBuildings : Bool
  /-- § 6-33: those buildings, batteries or coops are "in a sanitary condition" -/
  commercialSanitary : Bool := true
  /-- § 6-34: "for purely public exhibition" -/
  publicShow : Bool
  /-- § 6-32(b): rabbits or guinea pigs "kept inside the residence ... at all times",
  sanitary -/
  indoorsSanitary : Bool
  deriving DecidableEq, Repr

/-- "within 100 feet". **A choice:** includes 100. -/
def within100 (ft : Nat) : Bool := decide (ft ≤ 100)

/-- §§ 6-31(a), 6-32(a): keeping fowl (other than cage birds), rabbits or guinea pigs
within 100 feet, "except as provided in sections 6-33 and 6-34" (for rabbits, 6-33 only,
but § 6-34 applies "notwithstanding anything in this article"); § 6-32(b) indoors.
§ 6-34 does not name "any other bird or fowl", so showing does not excuse one. -/
def locationOffense (k : Keeping) : Bool :=
  k.kind != .cageBird && within100 k.distanceFt &&
  !(k.commercialInBuildings && k.commercialSanitary) &&
  !(k.publicShow && k.kind != .otherBird) && !(!k.kind.isFowl && k.indoorsSanitary)

/-- Pigeons penned 20 feet from a neighbor are banned, shown or not; so are chickens
there, kept for sale in unsanitary coops. -/
example :
    let k : Keeping :=
      { kind := .otherBird, male := false, distanceFt := 20,
        commercialInBuildings := false, publicShow := false, indoorsSanitary := false }
    locationOffense k = true ∧ locationOffense { k with publicShow := true } = true ∧
    locationOffense { k with kind := .chicken, commercialInBuildings := true,
                             commercialSanitary := false } = true := by decide

/-- § 6-33: a commercial keeper of domestic fowl, rabbits or guinea pigs may not "allow
the fowl or animals to roam in open pens on the ground", at any distance, and "shall
remove all droppings" and "disinfect and deodorize" the buildings, batteries or coops
"at least once each day". **A choice:** the daily cleaning is a duty of its own ("and he
shall"), not a further condition of the § 6-31 exception. **A choice:** keeping "in
batteries or coops arranged inside of buildings" is read only as the condition of that
exception (`locationOffense`), so closed outdoor coops far from homes are not an offense
here, though "may keep ... provided" can be read to require buildings everywhere
(`CaseLaw.commercialOutdoorCoops`). -/
def commercialOffense (commercial roamsOpenPens droppingsRemovedDaily disinfectedDaily : Bool) :
    Bool :=
  commercial && (roamsOpenPens || !droppingsRemovedDaily || !disinfectedDaily)

/-- Chickens for sale loose in open ground pens, far from any home. -/
example : commercialOffense true true true true = true ∧
    commercialOffense true false true true = false ∧
    commercialOffense false true false false = false := by decide

/-- § 6-35: applies to those keeping "at least 100 feet from" homes and the like. -/
def capApplies (k : Keeping) : Bool := decide (100 ≤ k.distanceFt)

/-- Finding: if "within 100 feet" includes 100, a pen at exactly 100 feet is under both
the § 6-31 ban and the § 6-35 cap. The cap permits nothing, so the ban governs and the
overlap is harmless; with "within" read as strictly less, the two meet exactly. -/
theorem hundred_feet_both :
    let k : Keeping :=
      { kind := .chicken, male := false, distanceFt := 100,
        commercialInBuildings := false, publicShow := false, indoorsSanitary := false }
    locationOffense k = true ∧ capApplies k = true := by decide

/-- § 6-35: the base lot, "65 by 125 feet". -/
def baseLot : Nat := 65 * 125

/-- § 6-35: "no more than 30", and on a lot of the base size or less "no more than 40 of
any combination"; in "a larger enclosure, the number ... may be increased only in the
ratio that the above figures of 30 and 40 bear to the increase in the square footage".
Read as proportional scaling. -/
def keeperCap (areaSqFt : Nat) : Nat := 30 * max areaSqFt baseLot / baseLot
def lotCap (areaSqFt : Nat) : Nat := 40 * max areaSqFt baseLot / baseLot

example : keeperCap 8_125 = 30 ∧ lotCap 8_125 = 40 ∧ keeperCap 16_250 = 60 ∧
    lotCap 16_250 = 80 ∧ lotCap 1_000 = 40 := by decide

/-- § 6-35 lists "chickens, turkeys, geese, ducks, pea-fowls, rabbits, or guinea
pigs": no cage birds, guineas or other birds. -/
def Kind.capped : Kind → Bool
  | .guinea | .cageBird | .otherBird => false
  | _ => true

/-- A keeping over the § 6-35 caps; `count` of this keeper, `lotCount` on the lot, both
counting only the listed animals. The first sentence (30) reaches only keepers "at least
100 feet" away; the second ("Additionally, no more than 40 ... shall be kept upon any
lot") is not so limited. -/
def overCap (k : Keeping) (count lotCount areaSqFt : Nat) : Bool :=
  k.kind.capped &&
  ((capApplies k && decide (keeperCap areaSqFt < count)) || decide (lotCap areaSqFt < lotCount))

/-- Fifty canaries are not limited by § 6-35. -/
example : overCap
    { kind := .cageBird, male := false, distanceFt := 200,
      commercialInBuildings := false, publicShow := false, indoorsSanitary := false }
    50 50 8_125 = false := by decide

/-- Finding: a commercial keeper 50 feet from a home, lawful under § 6-33, may keep 40
birds on a base lot; at 150 feet, the same keeper is held to 30. Both are held to the
40-per-lot cap. -/
theorem commercial_near_home_uncapped :
    let near : Keeping :=
      { kind := .chicken, male := false, distanceFt := 50,
        commercialInBuildings := true, publicShow := false, indoorsSanitary := false }
    locationOffense near = false ∧ overCap near 40 40 8_125 = false ∧
    overCap { near with distanceFt := 150 } 40 40 8_125 = true ∧
    overCap near 41 41 8_125 = true := by decide

/-- § 6-36: clean and disinfect daily, "lime the premises every two days", haul litter
"at intervals not to exceed seven calendar days"; § 6-33 for commercial keeping: droppings
removed and buildings disinfected "at least once each day". Gaps in days. -/
def upkeepOk (cleanGap limeGap haulGap : Nat) : Bool :=
  decide (cleanGap ≤ 1) && decide (limeGap ≤ 2) && decide (haulGap ≤ 7)

/-- § 6-37 "It is unlawful to keep or maintain any guinea fowl"; § 6-38(a) roosters.
§ 6-34 allows "chickens, ..., guineas, ..." for public showing "notwithstanding
anything in this article ... provided the conditions set forth in this article are
observed". Reading 1: § 6-34 prevails. -/
def banOffenseShowWins (k : Keeping) (govOrInstitution : Bool) : Bool :=
  !k.publicShow &&
  ((k.kind == .guinea) || (k.kind == .chicken && k.male && !govOrInstitution))

/-- Reading 2: the bans are "conditions set forth in this article", so they prevail. -/
def banOffenseBanWins (k : Keeping) (govOrInstitution : Bool) : Bool :=
  (k.kind == .guinea) || (k.kind == .chicken && k.male && !govOrInstitution)

/-- Finding: a guinea kept for a public show is lawful on the first reading and
unlawful on the second, which leaves § 6-34's mention of guineas with nothing to do. -/
theorem guinea_show_readings :
    let k : Keeping :=
      { kind := .guinea, male := false, distanceFt := 200,
        commercialInBuildings := false, publicShow := true, indoorsSanitary := false }
    banOffenseShowWins k false = false ∧ banOffenseBanWins k false = true := by decide

/-- On the second reading a guinea is unlawful whatever the facts. -/
theorem guinea_always_banned (k : Keeping) (h : k.kind = .guinea) (g : Bool) :
    banOffenseBanWins k g = true := by
  simp [banOffenseBanWins, h]

/-- § 6-38(d)–(e): an impounded rooster may be redeemed "within 24 hours"; one "not
claimed within 24 hours" passes to BARC. Hours since impoundment. -/
def roosterRedeemable (h : Nat) : Bool := decide (h ≤ 24)
def roosterForfeited (h : Nat) : Bool := decide (24 < h)

/-- The two meet: at every hour exactly one applies. -/
theorem rooster_windows_meet (h : Nat) : roosterRedeemable h = !roosterForfeited h := by
  simp only [roosterRedeemable, roosterForfeited]
  by_cases hh : h ≤ 24 <;> simp [hh] <;> omega

/-- § 6-39: dyeing a chick, duckling, gosling or rabbit, unless for a purpose "not
related to its being furnished or kept as a pet". -/
def dyeOffense (dyed petPurpose : Bool) : Bool := dyed && petPurpose

/-! ## 4. Article III: wild animals -/

/-- The classes in § 6-51's opening sentence, and everything else (arachnids, fish,
insects). -/
inductive AnimalClass where
  | mammal | amphibian | reptile | fowl | other
  deriving DecidableEq, Repr

/-- Facts that decide whether § 6-51 makes an animal "wild". -/
structure Creature where
  /-- "any mammal, amphibian, reptile or fowl" -/
  animalClass : AnimalClass
  /-- named in § 6-51's list (lions, tigers, bears, wolves, raccoons, ...) -/
  named : Bool
  /-- a monkey species' average adult weight, pounds -/
  monkeyLb : Option Nat
  /-- a snake's grown length, inches -/
  snakeIn : Option Nat
  venomousReptile : Bool
  /-- generation of a wild cat–domestic cat hybrid -/
  catHybridGen : Option Nat
  /-- a fowl, and its size against a macaw -/
  fowlLargerThanMacaw : Bool
  endangeredOrMigratory : Bool
  /-- "gerbils, hamsters, guinea pigs, mice and domesticated rabbits" -/
  excluded : Bool
  /-- "wild by nature and ... dangerous to human beings" (a judgment) -/
  wildByNature : Bool
  deriving DecidableEq, Repr

/-- § 6-51, its list read as written: "monkeys of a species whose average adult weight
is 20 pounds or more", "any snake that will grow to a length greater than eight feet",
"hybrids up to the third generation", "fowl larger than a macaw". -/
def wildLiteral (c : Creature) : Bool :=
  !c.excluded &&
  ((c.wildByNature && c.animalClass != .other) || c.named ||
   (c.monkeyLb.map fun x => decide (20 ≤ x)).getD false ||
   (c.snakeIn.map fun x => decide (96 < x)).getD false || c.venomousReptile ||
   (c.catHybridGen.map fun x => decide (x ≤ 3)).getD false || c.fowlLargerThanMacaw ||
   c.endangeredOrMigratory)

/-- § 6-51, its list read through the lead-in "a species that is wild by nature". The
lead-in does not limit the separate sentence "The term shall also include any animal
listed as an 'endangered species' ... or any fowl protected by the Federal Migratory
Bird Treaty Act". -/
def wildLeadIn (c : Creature) : Bool :=
  wildLiteral c && (c.wildByNature || c.endangeredOrMigratory)

/-- A domestic turkey. -/
def turkey : Creature :=
  { animalClass := .fowl, named := false, monkeyLb := none, snakeIn := none,
    venomousReptile := false,
    catHybridGen := none, fowlLargerThanMacaw := true, endangeredOrMigratory := false,
    excluded := false, wildByNature := false }

/-- Finding: on the list as written a domestic turkey is a wild animal, which § 6-52
forbids, though Article II regulates keeping it; through the lead-in it is not. -/
theorem turkey_is_wild_on_the_list : wildLiteral turkey = true ∧ wildLeadIn turkey = false := by
  decide

/-- A dangerous scorpion is outside the definition; a protected songbird is inside it
on either reading. -/
example : wildLiteral { turkey with animalClass := .other, fowlLargerThanMacaw := false,
                                    wildByNature := true } = false ∧
    wildLeadIn { turkey with fowlLargerThanMacaw := false,
                             endangeredOrMigratory := true } = true := by decide

/-- An eight-foot snake is not on the list; 97 inches is. -/
example : wildLiteral { turkey with fowlLargerThanMacaw := false, snakeIn := some 96 } = false ∧
    wildLiteral { turkey with fowlLargerThanMacaw := false, snakeIn := some 97 } = true := by decide

/-- The affirmative defenses to § 6-52: those of § 6-52(d), each requiring possession
"in accordance with all applicable state and federal laws", and those of § 6-58(a) and
(b). -/
structure WildDefense where
  lawfulUnderStateFederal : Bool
  vetHospital : Bool
  accreditedZoo : Bool
  humaneShelterForTransfer : Bool
  researchTeaching : Bool
  /-- (5) in a carrier's hands, caged against escape -/
  carrierCaged : Bool
  /-- (6) a § 6-54 permit or registration -/
  productionPermit : Bool
  /-- (7), and § 6-58(b) on its own: the production-site defense (`filmDefense`) -/
  film6_58 : Bool
  /-- § 6-58(a): the vehicle-transport defense (`vehicleDefense`) -/
  vehicle6_58a : Bool := false
  deriving DecidableEq, Repr

/-- The § 6-52(d) defenses need lawful possession. Those of § 6-58(a) and (b) are each
stated as "an affirmative defense to prosecution under section 6-52" with no such
condition. **A choice:** they stand on their own words, although § 6-52(d)(7) also lists
transport "for use in film making and other productions, under section 6-58" among the
defenses that need lawful possession, which can be read to carry that condition, and the
production purpose, into § 6-58. -/
def WildDefense.applies (d : WildDefense) : Bool :=
  (d.lawfulUnderStateFederal &&
   (d.vetHospital || d.accreditedZoo || d.humaneShelterForTransfer || d.researchTeaching ||
    d.carrierCaged || d.productionPermit)) || d.film6_58 || d.vehicle6_58a

/-- § 6-52(a). -/
def wildOffense (isWild : Bool) (d : WildDefense) : Bool := isWild && !d.applies

/-- § 6-52(b): the owner or person in control of property may not "knowingly permit any
other person to be in possession of a wild animal" on it. `d`: the defenses open to the
person cited. -/
def permitOffense (controlsPremises knowinglyPermits otherPossessesWild : Bool)
    (d : WildDefense) : Bool :=
  controlsPremises && knowinglyPermits && otherPossessesWild && !d.applies

/-- § 6-58(a): transported "by vehicle upon the public streets" and so secured that it
could not escape, could not touch "any person who was not also within or upon the
vehicle", nor the driver while the vehicle was in motion. -/
def vehicleDefense (onPublicStreets noEscape noOutsideContact noDriverContact : Bool) : Bool :=
  onPublicStreets && noEscape && noOutsideContact && noDriverContact

/-- With no § 6-52(d) ground: a landlord who knowingly lets a tenant keep a cougar
offends, and a caged tiger driven through the city has the § 6-58(a) defense. -/
example :
    let d : WildDefense :=
      { lawfulUnderStateFederal := false, vetHospital := false, accreditedZoo := false,
        humaneShelterForTransfer := false, researchTeaching := false, carrierCaged := false,
        productionPermit := false, film6_58 := false }
    permitOffense true true true d = true ∧ permitOffense true false true d = false ∧
    wildOffense true d = true ∧
    wildOffense true { d with vehicle6_58a := vehicleDefense true true true true } = false ∧
    wildOffense true { d with film6_58 := true } = false := by decide

/-- § 6-53: "not less than $500.00, nor more than $2,000.00. Each wild animal ... and
each day ... shall constitute ... a separate offense." -/
def wildFine (animals days : Nat) : FineRange := (⟨dollars 500, dollars 2_000⟩ : FineRange).times (animals * days)

/-- Two tigers for three days: $3,000 to $12,000. -/
example : wildFine 2 3 = ⟨dollars 3_000, dollars 12_000⟩ := by decide

/-- § 6-54(c): fee brackets "for five or fewer wild animals, for six to ten wild animals
or for 11 or more". -/
inductive Bracket where
  | upTo5 | sixTo10 | elevenUp
  deriving DecidableEq, Repr

def bracket (n : Nat) : Bracket := if n ≤ 5 then .upTo5 else if n ≤ 10 then .sixTo10 else .elevenUp

/-- The brackets meet without gap or overlap. -/
example : bracket 5 = .upTo5 ∧ bracket 6 = .sixTo10 ∧ bracket 10 = .sixTo10 ∧
    bracket 11 = .elevenUp := by decide

/-- § 6-54(b)–(c): a production permit "for a period of not more than 30 calendar days",
applied for "at least 20 calendar days before the commencement", with insurance "not
less than $100,000.00, per occurrence", and the (b)(1)–(4), (6) showings (judgments). -/
def productionPermitOk (permitDays daysNotice : Nat) (insurance : Cents) (showings : Bool) : Bool :=
  decide (permitDays ≤ 30) && decide (20 ≤ daysNotice) && decide (dollars 100_000 ≤ insurance) &&
    showings

/-- § 6-54(g): a federal exhibitor or chapter 2152 licensee only registers, "at least 20
calendar days prior"; registering later costs a late fee. -/
def registrationLate (daysNotice : Nat) : Bool := decide (daysNotice < 20)

/-- § 6-58(b): on set for a motion picture or television production, scripted, with the
site owner's written permission, a trained handler with "no fewer than four additional
persons over 18 years of age", and "five calendar days' prior written notice".
**A choice:** "over 18" is 19 or older. -/
def filmDefense (scripted permission trainedHandler : Bool) (assistantAges : List Nat)
    (daysNotice : Nat) : Bool :=
  scripted && permission && trainedHandler &&
  decide (4 ≤ assistantAges.countP (18 < ·)) && decide (5 ≤ daysNotice)

/-- Finding: a film shoot with six days' notice and no insurance cannot get a § 6-54
permit but has the § 6-58(b) defense while on set. -/
theorem film_defense_overlaps_permit :
    productionPermitOk 3 6 0 true = false ∧ filmDefense true true true [19, 25, 30, 40] 6 = true := by
  decide

/-- Four eighteen-year-olds are not "over 18 years of age" on this reading. -/
example : filmDefense true true true [18, 18, 18, 18] 6 = false := by decide

/-- § 6-54(g) exempts holders of "a current and valid circus, carnival or zoo operators
license issued under chapter 2152 of the Texas Occupations Code". Finding: no section of
Occupations Code chapter 2152 is in the corpus, so the cited license cannot be checked. -/
def chapter2152Cited : List (Code × String) := [(.OC, "2152.001"), (.OC, "2152.002")]

#guard !(citesExist chapter2152Cited)

/-- § 6-55(c)–(d): a first-impounded wild animal may be redeemed "within seven calendar
days" with a license, no disease, and an affidavit; otherwise, or on a second
impoundment, it is placed, and destroyed only if placement fails "within 30 calendar
days". -/
def wildRedeemable (impoundments days : Nat) (licensed healthy affidavit : Bool) : Bool :=
  impoundments == 1 && decide (days ≤ 7) && licensed && healthy && affidavit

def mayDestroyWild (daysSinceImpound : Nat) (placementPracticable : Bool)
    (destructionProhibited : Bool := false) : Bool :=
  !placementPracticable && decide (30 < daysSinceImpound) && !destructionProhibited

/-- "if destruction is not prohibited by state or federal law". -/
example : mayDestroyWild 31 false = true ∧
    mayDestroyWild 31 false (destructionProhibited := true) = false := by decide

example : wildRedeemable 2 1 true true true = false := by decide

/-- § 6-57(b)–(d): no live rabies vaccine on a wild animal, and no keeping one so
vaccinated, except research by a medical school, licensed hospital or nonprofit
university. -/
def liveVaccineOffense (liveVaccine research : Bool) : Bool := liveVaccine && !research

/-! ## 5. Article IV: dogs and cats -/

/-- § 6-76: "four or more adult dogs, four or more adult cats, or any combination
thereof exceeding three adult dogs and three adult cats on residential property within
100 feet of any other building used for human habitation". Two readings of the
combination: more than three of either, or more than six in all. -/
def combinationEach (dogs cats : Nat) : Bool := decide (3 < dogs) || decide (3 < cats)
def combinationTotal (dogs cats : Nat) : Bool := decide (6 < dogs + cats)

def tooManyPets (dogs cats : Nat) (residential : Bool) (nearestFt : Nat)
    (combination : Nat → Nat → Bool) : Bool :=
  residential && within100 nearestFt &&
  (decide (4 ≤ dogs) || decide (4 ≤ cats) || combination dogs cats)

/-- Finding: on either reading, the combination clause never reaches a household the
first two clauses do not; three dogs and three cats are lawful. -/
theorem combination_clause_vacuous (dogs cats : Nat) (hd : dogs < 4) (hc : cats < 4) :
    combinationEach dogs cats = false ∧ combinationTotal dogs cats = false := by
  simp only [combinationEach, combinationTotal]
  constructor
  · simp; omega
  · simp; omega

example : tooManyPets 3 3 true 50 combinationTotal = false := by decide

/-- § 6-85 microchip and § 6-94(a) rabies vaccination: required from "four months of
age or older". § 6-94(b): the defendant may show the animal is under four months,
vaccinated, or that vaccination is "medically inadvisable". Age in months. Both reach
those who "own, possess or have control", so not a community cat (§ 6-1). -/
def microchipOffense (ageMonths : Nat) (chipped : Bool) (communityCat : Bool := false) : Bool :=
  decide (4 ≤ ageMonths) && !chipped && !communityCat

def vaccinationOffense (ageMonths : Nat) (current inadvisable : Bool)
    (communityCat : Bool := false) : Bool :=
  decide (4 ≤ ageMonths) && !current && !inadvisable && !communityCat

/-- The facts § 6-86(b)'s three defenses turn on. -/
structure Registrant where
  resident : Bool
  /-- days a nonresident has been "keeping the subject animal in the city" -/
  daysKeptInCity : Nat
  /-- days the owner has been "a resident of this city" -/
  daysResident : Nat
  /-- "the animal had been abandoned or lost" and the holder is its temporary owner -/
  abandonedOrLost : Bool
  /-- days the temporary owner "has had the dog or cat" -/
  daysHeld : Nat
  deriving DecidableEq, Repr

/-- § 6-86(b)(1)–(3). -/
def registrationDefense (r : Registrant) : Bool :=
  (!r.resident && decide (r.daysKeptInCity < 30)) ||
  (r.resident && decide (r.daysResident < 30)) ||
  (r.abandonedOrLost && decide (r.daysHeld < 30))

/-- § 6-86(a): register "before the animal attains four months of age"; update contact
or ownership "within 30 days"; (b) the defenses. It reaches the "owner or custodian", so
not a community cat (§ 6-1). -/
def registrationOffense (ageMonths : Nat) (registered : Bool) (r : Registrant)
    (communityCat : Bool := false) : Bool :=
  decide (4 ≤ ageMonths) && !registered && !registrationDefense r && !communityCat

/-- A ten-year resident who brought a new dog home 10 days ago has no defense; a
newcomer of 10 days does. -/
example :
    let r : Registrant :=
      { resident := true, daysKeptInCity := 10, daysResident := 3_650,
        abandonedOrLost := false, daysHeld := 10 }
    registrationOffense 5 false r = true ∧
    registrationOffense 5 false { r with daysResident := 10 } = false ∧
    registrationOffense 5 false { r with abandonedOrLost := true } = false := by decide

/-- A community cat needs no chip, vaccination or registration from its caretaker. -/
example : microchipOffense 24 false (communityCat := true) = false ∧
    vaccinationOffense 24 false false (communityCat := true) = false ∧
    registrationOffense 24 false
      { resident := true, daysKeptInCity := 400, daysResident := 400,
        abandonedOrLost := false, daysHeld := 400 } (communityCat := true) = false := by decide

/-- § 6-87(a): which registration, and whether the initial fee is waived. (a)(3)
seniors "60 years of age or older shall obtain a sterilized pet registration for each
sterilized dog or cat for an initial registration fee and the regular payment of a
renewal fee"; (a)(4) a sterilized service animal pays only renewals. -/
def registrationKind (sterilized senior serviceAnimal : Bool) : Bool × Bool :=
  let _ := senior
  (sterilized, sterilized && serviceAnimal)

/-- Finding: § 6-87(a)(3) adds nothing to (a)(1); being a senior changes neither the
kind of registration nor the fee rule (the fee schedule may still distinguish). -/
theorem senior_clause_same (s v : Bool) : registrationKind s true v = registrationKind s false v := rfl

/-- § 6-89(a): what a registration's history holds, as day numbers. -/
structure RegHistory where
  /-- "(1) The expiration of the current rabies vaccination that was evidenced"; none if none -/
  vaccinationExpires : Option Nat
  death : Option Nat
  /-- (3) a change of ownership, and whether the registration was amended in time -/
  ownerChange : Option Nat
  ownerAmended : Bool
  /-- (4) a change of the owner's address -/
  addressChange : Option Nat
  addressAmended : Bool
  /-- (5) issuance day (`Day.n`), if vaccination is "medically inadvisable" -/
  inadvisableIssued : Option Nat
  deriving DecidableEq, Repr

def optMin : Option Nat → Option Nat → Option Nat
  | some a, some b => some (min a b)
  | some a, none => some a
  | none, b => b

/-- § 6-89(a): a registration expires "upon the first occurrence" of the events; (3)
and (4) on "the 30th calendar day following" a change, "unless ... amended"; (5) on
"the anniversary of the issuance", a calendar year later. -/
def expiry (r : RegHistory) : Option Nat :=
  [r.vaccinationExpires, r.death,
   if r.ownerAmended then none else r.ownerChange.map (· + 30),
   if r.addressAmended then none else r.addressChange.map (· + 30),
   r.inadvisableIssued.map fun x => (anniversary ⟨x⟩ 1).n].foldl optMin none

/-- § 6-90(a): a registration issues on a vaccination certificate, "subject to the
affirmative defenses provided in section 6-94", one of which is age under four months. -/
def mayIssue (ageMonths : Nat) (certificate inadvisable : Bool) : Bool :=
  certificate || inadvisable || decide (ageMonths < 4)

/-- A registration with no vaccination evidenced and nothing yet happened. -/
def noEvents : RegHistory :=
  { vaccinationExpires := none, death := none, ownerChange := none, ownerAmended := false,
    addressChange := none, addressAmended := false, inadvisableIssued := none }

/-- Finding: a three-month-old puppy may be registered with no vaccination evidenced,
and with no death or change its registration has no expiry date. **A choice:** Health
and Safety Code § 826.021(c) ("may not register ... an animal that has not been
vaccinated in accordance with this section") is read not to reach a puppy that
§ 826.021(a) does not yet require to be vaccinated. -/
theorem puppy_registration_never_expires :
    mayIssue 3 false false = true ∧ expiry noEvents = none := by decide

/-- A vaccinated dog's registration ends with its vaccination, unless a move comes
first and is not amended. -/
example : expiry { noEvents with vaccinationExpires := some 400, addressChange := some 100 } =
    some 130 := by decide

/-- Issued 1 June 2027 with vaccination inadvisable: expires 1 June 2028, although 29
February falls between. -/
example : expiry { noEvents with inadvisableIssued := some (date 2027 6 1).n } =
    some (date 2028 6 1).n := by decide

/-- § 6-89(a)(6): a late fee "if the applicant fails to obtain both a current rabies
vaccination and a renewed registration". Reading 1: fails at both. Reading 2: fails to
have both, that is misses either. -/
def lateFeeBothMissed (vaccinated renewed : Bool) : Bool := !vaccinated && !renewed
def lateFeeEitherMissed (vaccinated renewed : Bool) : Bool := !vaccinated || !renewed

/-- Finding: an owner who renews the vaccination but not the registration owes the fee
on one reading and not the other. -/
theorem late_fee_readings_differ :
    lateFeeBothMissed true false = false ∧ lateFeeEitherMissed true false = true := by decide

/-- § 6-89(b): amend "within 30 calendar days following the date of the change"; "No
fee shall be imposed for an amendment". -/
def amendmentTimely (days : Nat) : Bool := decide (days ≤ 30)

/-- § 6-95(d): a veterinarian furnishes the vaccination record "on or before the 30th
calendar day following the administration"; vaccinations run "one or three years". -/
def vetRecordTimely (days : Nat) : Bool := decide (days ≤ 30)

/-- § 6-96: an unsterilized-registration animal "impounded for running at large ... two
or more times" loses the registration and is sterilized before redemption. -/
def revokeUnsterilized (atLargeImpounds : Nat) : Bool := decide (2 ≤ atLargeImpounds)

/-- A dog's identification at the shelter, § 6-102. -/
structure Tags where
  microchip : Bool
  idTag : Bool
  vetTagCurrent : Bool
  /-- a city license tag's expiration date (one still to come: current); none: no tag -/
  cityTagExpires : Option Day
  /-- age in months -/
  ageMonths : Nat := 12
  deriving DecidableEq, Repr

/-- "a city license tag more than one year past the expiration date", a calendar year
(§ 1-2): `today` is after the first anniversary of the expiration. -/
def cityTagStale (t : Tags) (today : Day) : Bool :=
  (t.cityTagExpires.map fun e => decide ((anniversary e 1).n < today.n)).getD false

/-- § 6-102(b): the owner is notified if the dog "has a microchip or is wearing a city
license tag not more than one year past the expiration date, a current local
veterinarian's vaccination tag, or an identification tag". -/
def noticeRequired (t : Tags) (today : Day) : Bool :=
  t.microchip || t.idTag || t.vetTagCurrent || (t.cityTagExpires.isSome && !cityTagStale t today)

/-- § 6-138(6): "Notwithstanding any other provisions of this chapter", an animal
"under four months of age" surrendered or picked up becomes BARC's property "upon
delivery". -/
def immediateTitle (ageMonths : Nat) : Bool := decide (ageMonths < 4)

/-- § 6-102(b): a microchip, identification tag or current veterinarian's tag. -/
def identified (t : Tags) : Bool := t.microchip || t.idTag || t.vetTagCurrent

/-- § 6-102(b): chipped or tagged dogs "shall be held ... for six calendar days", unless
title has already passed under § 6-138(6). -/
def sixDayHold (t : Tags) : Bool := !immediateTitle t.ageMonths && identified t

/-- § 6-102(c): "Except as provided in section 6-138(6) of this Code, any dog without
an identification tag, a microchip, or a current local veterinarian's vaccination tag, or
any dog with a city license tag more than one year past the expiration date shall be held
... for a period of 48 hours". -/
def fortyEightHourHold (t : Tags) (today : Day) : Bool :=
  !immediateTitle t.ageMonths && (!identified t || cityTagStale t today)

/-- Finding: a chipped dog wearing a two-year-stale city tag falls under both holds. -/
theorem holding_periods_overlap :
    let t : Tags :=
      { microchip := true, idTag := false, vetTagCurrent := false,
        cityTagExpires := some (date 2024 12 23) }
    sixDayHold t = true ∧ fortyEightHourHold t (date 2026 12 23) = true := by decide

/-- A tag that expired 1 June 2027 is not yet "more than one year past" on 1 June 2028,
366 days later. -/
example :
    let t : Tags :=
      { microchip := true, idTag := false, vetTagCurrent := false,
        cityTagExpires := some (date 2027 6 1) }
    fortyEightHourHold t (date 2028 6 1) = false ∧
    fortyEightHourHold t (date 2028 6 2) = true := by decide

/-- Every dog four months old or older falls under at least one hold. -/
theorem every_dog_held (t : Tags) (today : Day) (h : immediateTitle t.ageMonths = false) :
    sixDayHold t || fortyEightHourHold t today := by
  rcases t with ⟨m, i, v, c, a⟩
  cases m <;> cases i <;> cases v <;> simp_all [sixDayHold, fortyEightHourHold, identified]

/-- A dog under four months old falls under neither. -/
theorem puppy_not_held (t : Tags) (today : Day) (h : immediateTitle t.ageMonths = true) :
    sixDayHold t = false ∧ fortyEightHourHold t today = false := by
  simp [sixDayHold, fortyEightHourHold, h]

/-- § 6-102(b): mailed notice is "deemed to be received on the earlier of the date it is
actually received, or the third day following the date upon which the notice was
deposited". Day numbers. -/
def deemedReceived (mailed actual : Nat) : Nat := min actual (mailed + 3)

/-- § 6-102(b): held six days from notice; "On the seventh calendar day following
notice, title ... transfers". -/
def titlePasses (noticeDay : Nat) : Nat := noticeDay + 7

/-- Finding: a dog with only a current city license tag must be notified under (b) but
is held only 48 hours under (c), while a notice mailed on impoundment may be deemed
received three days later. Reading the city license tag as an "identification tag"
would give it the six-day hold, but (b) names the two separately. -/
theorem mailed_notice_after_title_passes :
    let t : Tags :=
      { microchip := false, idTag := false, vetTagCurrent := false,
        cityTagExpires := some (date 2027 6 1) }
    noticeRequired t (date 2026 12 23) = true ∧ sixDayHold t = false ∧
    fortyEightHourHold t (date 2026 12 23) = true ∧ 2 < deemedReceived 0 10 := by decide

/-! ### Division 4: breeders and sales -/

inductive Breeder where
  | commercial | hobby | nonCommercial
  deriving DecidableEq, Repr

/-- § 6-111: a breeder of any kind needs "a valid breeder's permit". § 6-114: it
"shall expire one year from the date of issuance", a calendar year (§ 1-2). `issued`:
the permit's date of issuance, if any. **A choice:** the permit has expired on the first
anniversary itself (`CaseLaw.firstAnniversary`). -/
def breederOffense (isBreeder : Bool) (issued : Option Day) (today : Day) : Bool :=
  isBreeder && !((issued.map fun i => decide (today.n < (anniversary i 1).n)).getD false)

/-- A permit of 1 June 2027 is still good on 31 May 2028, 365 days later. -/
example : breederOffense true (some (date 2027 6 1)) (date 2028 5 31) = false ∧
    breederOffense true (some (date 2027 6 1)) (date 2028 6 1) = true := by decide

/-- § 6-112(d): the director "shall deny" a permit if the applicant fails to complete
the application, restrain or care for the animals, meet the permit's requirements, or pay;
§ 6-113: the same failures require revocation. -/
def breederPermitDenied (complete restrains cares meets paid : Bool) : Bool :=
  !(complete && restrains && cares && meets && paid)

/-- § 6-115: written notice of denial or revocation "not later than the tenth business
day after his determination". -/
def denialNoticeDue (determination : Day) : Day := plusBusinessDays noHolidays determination 10

/-- § 6-116: appeal "not more than ten calendar days after the first date of mailing". -/
def breederAppealDue (mailed : Day) : Day := Day.plus mailed 10

/-- Days left to appeal once the notice arrives, if the mail takes `transit` days. -/
def appealDaysAfterReceipt (mailed : Day) (transit : Nat) : Nat :=
  (breederAppealDue mailed).n - (Day.plus mailed transit).n

/-- Finding: the appeal clock runs from mailing; certified mail that takes ten days or
more leaves no day to appeal after receipt. -/
theorem breeder_appeal_from_mailing (mailed : Day) (transit : Nat) (h : 10 ≤ transit) :
    appealDaysAfterReceipt mailed transit = 0 ∧ appealDaysAfterReceipt mailed 3 = 7 := by
  simp only [appealDaysAfterReceipt, breederAppealDue, Day.plus]; omega

/-- § 6-117(a)(2): the hearing "not later than the tenth business day after the date the
notice was sent", unless continued on the applicant's request. -/
def breederHearingDue (noticeSent : Day) : Day := plusBusinessDays noHolidays noticeSent 10

/-- § 6-118(a)–(b): selling or displaying a live animal on a roadside, right-of-way,
commercial parking lot, flea market or like event, unless a licensed pet facility's
agent, a livestock event, or a humane nonprofit. -/
def roadsideSaleOffense (badVenue licensedFacility livestockEvent humaneNonprofit : Bool) : Bool :=
  badVenue && !licensedFacility && !livestockEvent && !humaneNonprofit

/-- § 6-118(c)(2): the grandfather defense for stores sourcing from breeders, "from
January 19, 2022 until January 19, 2023"; "commencing on January 20, 2023, this
affirmative defense shall no longer apply". -/
def storeDefenseOpen (d : Day) : Bool := decide (date 2022 1 19 ≤ d) && decide (d ≤ date 2023 1 19)
def storeDefenseClosed (d : Day) : Bool := decide (date 2023 1 20 ≤ d)

/-- The two dates meet: no day after January 19, 2022 is in both or in neither. -/
theorem store_defense_dates_meet (d : Day) (h : date 2022 1 19 ≤ d) :
    storeDefenseOpen d = !storeDefenseClosed d := by
  have e1 : (date 2023 1 20).n = (date 2023 1 19).n + 1 := by decide
  have h' : (date 2022 1 19).n ≤ d.n := h
  simp only [storeDefenseOpen, storeDefenseClosed]
  show (decide ((date 2022 1 19).n ≤ d.n) && decide (d.n ≤ (date 2023 1 19).n)) =
    !decide ((date 2023 1 20).n ≤ d.n)
  rw [e1]
  by_cases hd : d.n ≤ (date 2023 1 19).n
  · simp [h', hd]; omega
  · simp [h', hd]; omega

/-- § 6-118(c): no pet store, feed store "or other related retail establishment" may
"sell or offer for sale" any canine or feline "not sourced from a municipal or county
animal shelter, or a humane organization". (c)(2) the defense for a store "fully
permitted under this division and in operation prior to January 19, 2022", lost if its
permit lapses or it no longer complies with § 6-111. -/
def retailSourcingOffense (retail canineOrFeline fromShelterOrHumane : Bool)
    (permittedAndOperatingBefore lapsedOrNoncompliant : Bool) (sold : Day) : Bool :=
  retail && canineOrFeline && !fromShelterOrHumane &&
  !(permittedAndOperatingBefore && !lapsedOrNoncompliant && storeDefenseOpen sold)

/-- A breeder's puppy offered by a pet store today; in 2022 an established store had
the defense. -/
example : retailSourcingOffense true true false true false (date 2026 12 23) = true ∧
    retailSourcingOffense true true false true false (date 2022 6 1) = false ∧
    retailSourcingOffense true true true false false (date 2026 12 23) = false := by decide

/-- § 6-118(c)(1): sourcing records kept "for a minimum of one year from the date of
the sale". -/
def recordsKept (sold discarded : Day) : Bool := decide ((anniversary sold 1).n ≤ discarded.n)

example : recordsKept (date 2027 6 1) (date 2028 5 31) = false ∧
    recordsKept (date 2027 6 1) (date 2028 6 1) = true := by decide

/-- § 6-119: "A violation of this division shall constitute a Class C misdemeanor." -/
def breederPenalty : FineRange := ⟨0, dollars (maxFine .classC)⟩

example : breederPenalty = generalPenalty := by decide

/-! ### Division 5: commercial pet service facilities -/

/-- § 6-121(b): the fee is "for the calendar year or any part thereof", due "on or
before January first of each year"; (c) a humane organization's shelter pays no fee but
needs the license. No proration: a facility opened December 31 pays the full year. -/
def facilityFeeDue (operatesThisYear humaneShelter : Bool) : Bool :=
  operatesThisYear && !humaneShelter

/-- § 6-124(b): notice "within ten calendar days" of a change in name, address,
management, or "ten percent or more of the outstanding shares". -/
def changeNoticeNeeded (otherChange : Bool) (sharesPctChanged : Nat) : Bool :=
  otherChange || decide (10 ≤ sharesPctChanged)

def changeNoticeTimely (days : Nat) : Bool := decide (days ≤ 10)

/-- § 6-126(a)(4): suspension on "three or more convictions" under § 30-3 "in a 12-month
period"; (a)(1)–(3) are judgments. -/
def suspensionGround (deprived cruel unsanitary : Bool) (noiseConvictions12mo : Nat) : Bool :=
  deprived || cruel || unsanitary || decide (3 ≤ noiseConvictions12mo)

/-- § 6-126(g): revocation grounds; (4) conditions "on two or more occasions" after
warning; (5) "suspended two or more times"; (6)–(7) cruelty. -/
def revocationGround (deprived cruel unsanitary : Bool) (warnedOccasions suspensions : Nat)
    (cruelty employsCruel : Bool) : Bool :=
  deprived || cruel || unsanitary || decide (2 ≤ warnedOccasions) || decide (2 ≤ suspensions) ||
  cruelty || employsCruel

/-- § 6-126(i): the hearing officer may suspend or warn instead of revoking only if the
city sought revocation under (g)(1)–(3) and no (g)(4)–(7) ground exists. -/
def mayDowngrade (warnedOccasions suspensions : Nat) (cruelty employsCruel : Bool) : Bool :=
  !(decide (2 ≤ warnedOccasions) || decide (2 ≤ suspensions) || cruelty || employsCruel)

/-- § 6-126 deadlines in days: hearing "not later than seven business days" after notice;
(e), (j) animals removed "no later than ten calendar days after receipt by the
licensee, his agent or his employee" of the order; reinspection "no event later than three
business days"; (l) no new license "within one year of the date a license has been
revoked". **A choice:** the first anniversary is still "within one year"
(`CaseLaw.firstAnniversary`). -/
def suspensionHearingDue (notice : Day) : Day := plusBusinessDays noHolidays notice 7
def removalDue (received : Day) : Day := Day.plus received 10
def reinspectionDue (request : Day) : Day := plusBusinessDays noHolidays request 3
def relicenseBarred (revoked today : Day) : Bool := decide (today.n ≤ (anniversary revoked 1).n)

/-- An order received 8 June allows until 18 June. -/
example : removalDue (received := date 2027 6 8) = date 2027 6 18 := by decide

/-- A license revoked 1 June 2027 is still within one year on 31 May 2028. -/
example : relicenseBarred (date 2027 6 1) (date 2028 5 31) = true ∧
    relicenseBarred (date 2027 6 1) (date 2028 6 2) = false := by decide

/-- The facts § 6-126(l) asks about when a license has been revoked. -/
structure PriorRevocation where
  /-- the applicant is "the same licensee" -/
  sameLicensee : Bool
  /-- "convicted of any offense involving cruelty to animals" -/
  crueltyConviction : Bool
  revoked : Day
  today : Day
  sameLocation : Bool
  /-- "adequate precautions have been taken" -/
  precautionsShown : Bool
  deriving DecidableEq, Repr

/-- § 6-126(l): "no license shall be issued to the same licensee" after a cruelty
conviction or within one year of revocation, "and no license shall be issued for the same
location unless" precautions are shown. -/
def PriorRevocation.bars (p : PriorRevocation) : Bool :=
  (p.sameLicensee && (p.crueltyConviction || relicenseBarred p.revoked p.today)) ||
  (p.sameLocation && !p.precautionsShown)

/-- § 6-122(b): "Upon submission of a complete application and payment of the license
fee, an applicant shall be entitled to receive a license", subject to § 6-126(l). -/
def entitledToLicense (complete paid : Bool) (prior : Option PriorRevocation := none) : Bool :=
  complete && paid && !((prior.map PriorRevocation.bars).getD false)

/-- A former licensee convicted of cruelty pays for a complete application in vain. -/
example : entitledToLicense true true = true ∧
    entitledToLicense true true (some
      { sameLicensee := true, crueltyConviction := true, revoked := date 2020 1 1,
        today := date 2026 12 23, sameLocation := false, precautionsShown := false }) = false := by
  decide

/-- A third noise conviction in twelve months is a ground; two are not. -/
example : suspensionGround false false false 2 = false ∧
    suspensionGround false false false 3 = true := by decide

/-! ### Division 6: the shelter advisory committee -/

/-- § 6-132(a): six members; (b) terms "commencing on the first day of each even-numbered
calendar year and ending on the last day of each odd-numbered calendar year". -/
def committeeTermStarts (year : Nat) : Bool := year % 2 == 0

/-- § 6-133: meets "not less than three times per calendar year"; "A majority of the
members ... shall constitute a quorum": four of six. -/
def committeeMeetingsOk (n : Nat) : Bool := decide (3 ≤ n)

example : quorum 6 = 4 := by decide

/-! ## 6. Article V: disposition of impounded animals -/

/-- § 6-136: Article V reaches all animals but estrays (Agriculture Code chapter 142) and
Article III wild animals. -/
def articleVApplies (estray wild : Bool) : Bool := !estray && !wild

/-- § 6-137(a)(1)d.: "Records from a veterinarian showing vaccinations administered within
the previous 12 months" prove ownership: 12 calendar months (§ 1-2). -/
def vetRecordProvesOwnership (vaccinated today : Day) : Bool :=
  decide (today.n ≤ (plusMonths vaccinated 12).n)

/-- 1 June 2027 to 1 June 2028 is 366 days and still 12 months. -/
example : vetRecordProvesOwnership (date 2027 6 1) (date 2028 6 1) = true ∧
    vetRecordProvesOwnership (date 2027 6 1) (date 2028 6 2) = false := by decide

/-- § 6-137(a)(4), (6): an animal "implanted with a registered microchip" pays no
impoundment fee and no boarding "for the first six days"; and for a claim "on the first
business day after a holiday", "no boarding fee shall be charged for the immediately
preceding holiday unless the holiday was within the period of quarantine". `holidayDay`:
which day of boarding (1 the first) that holiday was, when the claim is so made. Days
boarded and the days charged. -/
def boardingDaysCharged (registeredChip : Bool) (days : Nat)
    (holidayDay : Option Nat := none) (holidayInQuarantine : Bool := false) : Nat :=
  let charged := if registeredChip then days - 6 else days
  let free := if registeredChip then 6 else 0
  let waived := (holidayDay.map fun k => decide (free < k) && decide (k ≤ days)).getD false
  if waived && !holidayInQuarantine then charged - 1 else charged

/-- An unchipped dog boarded three days, one a holiday, is charged two. A holiday within
a chipped dog's six free days takes nothing more off. -/
example : boardingDaysCharged false 3 (holidayDay := some 3) = 2 ∧
    boardingDaysCharged false 3 (holidayDay := some 3) (holidayInQuarantine := true) = 3 ∧
    boardingDaysCharged true 9 (holidayDay := some 4) = 3 := by decide

example : boardingDaysCharged true 6 = 0 ∧ boardingDaysCharged true 9 = 3 ∧
    boardingDaysCharged false 9 = 9 := by decide

/-- § 6-137(a)(5): an unsterilized dog or cat is sterilized before redemption unless it has
a valid unsterilized registration, is found sterilized, is too young, or a veterinarian
certifies sterilization or a serious medical condition. § 6-96 revokes that registration
of an animal impounded at large "two or more times" (`atLargeImpounds`, this one counted)
and requires sterilization. **A choice:** § 6-96 removes only the registration exception;
those for age and medical condition stay. -/
def sterilizeOnRedemption (sterilized unsterilizedReg tooYoung certificate : Bool)
    (atLargeImpounds : Nat := 0) : Bool :=
  !sterilized && !(unsterilizedReg && !revokeUnsterilized atLargeImpounds) && !tooYoung &&
  !certificate

/-- A registered, unsterilized dog is spared on its first at-large impoundment, not on its
second. -/
example : sterilizeOnRedemption false true false false 1 = false ∧
    sterilizeOnRedemption false true false false 2 = true := by decide

/-- The subsections of § 6-137. -/
inductive Sub6_137 where
  | a | b | c | d | e | f | g
  deriving DecidableEq, Repr

/-- What each subsection of § 6-137 is about. -/
def Sub6_137.illnessProcedure : Sub6_137 → Bool
  | .f => true
  | _ => false

/-- § 6-137(c)(4): an animal that "cannot be inoculated for rabies due to illness, in
which case, the owner must comply with subsection (g)". -/
def illnessReferenceAsPrinted : Sub6_137 := .g

/-- Finding: the reference points at (g), the ban on sales to dealers; the illness
procedure is (f). -/
theorem ill_animal_reference_broken :
    illnessReferenceAsPrinted.illnessProcedure = false ∧ Sub6_137.f.illnessProcedure = true := by
  decide

/-- § 6-137(c): no redemption or adoption without rabies vaccination, unless proof of an
unexpired vaccination, age "less than four months", a certificate that vaccination is
"medically inadvisable", or illness. -/
def mayLeaveUnvaccinated (proof : Bool) (ageMonths : Nat) (inadvisable ill : Bool) : Bool :=
  proof || decide (ageMonths < 4) || inadvisable || ill

/-- § 6-140(b): failing the terms of a sterilization agreement, including proof "within
the timeframe specified". -/
def sterilizationAgreementOffense (sterilizedOnTime : Bool) : Bool := !sterilizedOnTime

/-- § 6-141(a)–(b): "any person of at least 18 years of age" may apply to adopt or
foster; "No person who has been convicted of animal cruelty" may. -/
def mayApplyToAdopt (age : Nat) (crueltyConviction : Bool) : Bool :=
  decide (18 ≤ age) && !crueltyConviction

/-- § 6-141(b) deadlines: appeal "not later than the fifth business day after" receipt;
hearing "within ten business days" of the appeal's receipt; the order "in no event more
than 30 calendar days" after the hearing. -/
def adoptionAppealDue (received : Day) : Day := plusBusinessDays noHolidays received 5
def adoptionHearingDue (appealReceived : Day) : Day := plusBusinessDays noHolidays appealReceived 10
def adoptionOrderDue (hearing : Day) : Day := Day.plus hearing 30

/-- An eighteen-year-old may apply; a seventeen-year-old may not (contrast § 6-58's
"over 18"). -/
example : mayApplyToAdopt 18 false = true ∧ mayApplyToAdopt 17 false = false := by decide

/-! ## 7. Article VI: dangerous, aggressive and public nuisance dogs -/

/-- § 6-151 "Secure enclosure": "(1) At least six feet in height with secure sides and a
secure top; if the enclosure does not have a floor that is secured to its sides, the
sides shall be embedded at least two feet into the ground"; locked, escape-proof,
marked; "(7) Located no less than five feet from another property line or fence".
Inches. -/
def secureEnclosure (heightIn : Nat) (top floorSecured : Bool) (embedIn setbackIn : Nat)
    (roomy locked keepsOut escapeProof marked : Bool) : Bool :=
  decide (72 ≤ heightIn) && top && (floorSecured || decide (24 ≤ embedIn)) &&
  decide (60 ≤ setbackIn) && roomy && locked && keepsOut && escapeProof && marked

/-- § 6-151 "Public nuisance dog" (2): documented "running at large three or more times
in a 12-month period"; § 6-167(b): a member of the public's documentation must be a
time-stamped photograph clearly identifying the dog. (1) and (3) are judgments. -/
def publicNuisance (interferes : Bool) (officialReports photoReports : Nat) (dangerousPack : Bool) :
    Bool :=
  interferes || decide (3 ≤ officialReports + photoReports) || dangerousPack

/-- § 6-151 "Unprovoked": not in response to torment or assault, pain or injury,
self-protection, or a trespass or crime on the owner's property. -/
def unprovoked (tormented pain selfDefense trespass : Bool) : Bool :=
  !(tormented || pain || selfDefense || trespass)

/-- § 6-151 "Aggressive dog": (1) unprovoked serious bodily injury to an invited person on
the owner's property; (2) bodily injury to domestic animals; (3) fear-inducing behind an
insufficient enclosure; (4) interfering with movement in a right-of-way. -/
def aggressive (sbiToInvitee unprov injuresAnimals fearInsufficient blocksWay : Bool) : Bool :=
  (sbiToInvitee && unprov) || injuresAnimals || fearInsufficient || blocksWay

/-- § 6-153(e): the hearing "not later than the 10th day after the date on which the
warrant is issued". -/
def biteHearingDue (warrant : Day) : Day := Day.plus warrant 10

/-- What the court found at a § 6-153 hearing. -/
inductive BiteFinding where
  | death | seriousInjury | neither
  deriving DecidableEq, Repr

/-- The court's options. -/
inductive Order where
  | mustDestroy | mayDestroy | mayNotDestroy | release
  deriving DecidableEq, Repr

/-- § 6-153(g)–(i): "The court shall order the dog to be humanely destroyed if the court
finds that the dog caused the death of or serious bodily injury"; (h) otherwise release;
(i) "The court may not order the dog destroyed if the court finds that the dog caused
serious bodily injury ... and" one of five circumstances. -/
def houstonOrder (f : BiteFinding) (exception : Bool) : Order :=
  match f with
  | .death => .mustDestroy
  | .seriousInjury => if exception then .mayNotDestroy else .mustDestroy
  | .neither => .release

/-- Health and Safety Code § 822.003(d)–(f): the court "shall order the dog destroyed" for
a death, "may order" it for serious bodily injury, and "may not" in the (f) cases. -/
def stateOrder (f : BiteFinding) (exception : Bool) : Order :=
  match f with
  | .death => .mustDestroy
  | .seriousInjury => if exception then .mayNotDestroy else .mayDestroy
  | .neither => .release

/-- Finding: for serious bodily injury outside the exceptions, § 6-153(g) leaves the court
no choice where the state statute it says it complies with gives one. Elsewhere they agree. -/
theorem destruction_mandatory_vs_state :
    houstonOrder .seriousInjury false = .mustDestroy ∧
    stateOrder .seriousInjury false = .mayDestroy ∧
    (∀ f e, f ≠ .seriousInjury ∨ e = true → houstonOrder f e = stateOrder f e) := by
  refine ⟨rfl, rfl, ?_⟩
  intro f e h
  cases f <;> cases e <;> simp_all [houstonOrder, stateOrder]

/-- § 6-153(i): the five circumstances. Ages in years. -/
def biteException (protectionDog inEnclosure enclosureSound noticePosted trespassing : Bool)
    (victimAge : Nat) (policeDog defending childProof : Bool) : Bool :=
  (protectionDog && inEnclosure && enclosureSound && noticePosted && decide (8 ≤ victimAge) &&
    trespassing) ||
  (!protectionDog && inEnclosure && decide (8 ≤ victimAge) && trespassing) ||
  policeDog || defending ||
  (decide (victimAge < 8) && inEnclosure && childProof)

/-- (i)(1) asks more of a protection dog's keeper than (i)(2) asks of anyone else's: the
same trespass into an unposted, flimsy pen excuses a pet but not a guard dog. -/
example : biteException false true false false true 10 false false false = true ∧
    biteException true true false false true 10 false false false = false := by decide

/-- § 6-154(a): by "the 30th calendar day" the owner of a dangerous dog must chip, license
and tag it; (4) "at any time the dog is not in a secure enclosure", muzzle it and restrain
it on a leash "no longer than six feet", "of sufficient strength to control the dog", and
"in the direct physical control of a person capable of controlling the dog"; (6) sterilize
it; (7) insure "at least $100,000.00". (b) or deliver the dog by the same day.
`inEnclosure`: the dog is now in a `secureEnclosure`; the leash facts count only if not. -/
def dangerousDogCompliant (chipped licensed inEnclosure muzzled : Bool) (leashIn : Nat)
    (leashStrong inDirectControl sterilized : Bool) (insurance : Cents) : Bool :=
  chipped && licensed &&
  (inEnclosure || (muzzled && decide (leashIn ≤ 72) && leashStrong && inDirectControl)) &&
  sterilized && decide (dollars 100_000 ≤ insurance)

/-- A muzzled dog tied to a post on a six-foot leash, nobody holding it, is not
compliant. -/
example : dangerousDogCompliant true true false true 72 true false true (dollars 100_000) = false ∧
    dangerousDogCompliant true true false true 72 true true true (dollars 100_000) = true ∧
    dangerousDogCompliant true true true false 0 false false true (dollars 100_000) = true := by
  decide

def dangerousDogDeadline (learned : Day) : Day := Day.plus learned 30

/-- § 6-155(b): the hearing "within 10 calendar days after the date on which the dog was to
be delivered ... or within ten calendar days after the date of the application, whichever
is later". -/
def complianceHearingDue (deliveryDue application : Day) : Day :=
  Day.plus ⟨max deliveryDue.n application.n⟩ 10

/-- § 6-155(d)(2)–(3): comply "within 11 calendar days after the date the court issues the
order"; an owner not located "after the 15th calendar day" may lose the dog. (f) appeal
"Not later than the 10th calendar day after the date the municipal court order is
issued". -/
def cureDue (order : Day) : Day := Day.plus order 11
def dangerousAppealDue (order : Day) : Day := Day.plus order 10

/-- The subsections of § 6-155. -/
inductive Sub6_155 where
  | a | b | c | d | e | f
  deriving DecidableEq, Repr

/-- § 6-155's own subsections, as printed. -/
def sub6_155 : List Sub6_155 := [.a, .b, .c, .d, .e, .f]

/-- Finding: (f) appeals "the order of the municipal court issued under subsection (f)",
itself; the order is issued under (d). (d)(4) and (e) cite "subsection (h)", which the
section does not have. -/
theorem dangerous_dog_appeal_references :
    (Sub6_155.f ≠ Sub6_155.d) ∧ sub6_155.length = 6 ∧ sub6_155.getLast? = some .f := by decide

/-- § 6-158: appeal of a determination "not later than the 15th calendar day after the
date the licensee or owner received notice"; Health and Safety Code § 822.0421(b) gives the
same 15 days. -/
def dangerousDeterminationAppealDue (notice : Day) : Day := Day.plus notice 15

/-- § 6-160: if the owner of a dangerous dog "is a minor, the parent or guardian ... shall
be liable" for an unprovoked attack. -/
def parentLiable (ownerAge : Nat) (unprov : Bool) : Bool := decide (ownerAge < 18) && unprov

/-- § 6-161(a)–(b): "an offense ... each day or part of a day"; "a Class C misdemeanor". -/
def articleVIFine (daysOrParts : Nat) : FineRange := (⟨0, dollars (maxFine .classC)⟩ : FineRange).times daysOrParts

/-- Finding: a dangerous dog at large for a day breaks § 6-101(c) ($500 to $2,000) and,
since Health and Safety Code § 822.042(a)(2) requires restraint, § 6-161 (up to $500);
the floor of one is the ceiling of the other. § 6-1(c) ("any violation of this chapter
that constitutes an offense under ... other applicable state laws shall be punishable
as provided thereunder") and Health and Safety Code § 822.045 (Class C; Class B on a
repeat) point to the state penalty, which would displace § 6-101(c)'s $500 floor. -/
theorem dangerous_dog_at_large_two_penalties :
    dangerousAtLargeFine = ⟨dollars 500, dollars 2_000⟩ ∧ articleVIFine 1 = ⟨0, dollars 500⟩ ∧
    dangerousAtLargeFine.lo = (articleVIFine 1).hi := by decide

/-- § 6-165(a)(4): "a fenced area or a structure" that is a. "At least six feet in
height"; b. large enough "to allow the dog to move freely"; c. "Locked"; d., e. able to
keep the public out and the dog in; f. "Clearly marked as containing an aggressive dog". -/
def aggressiveEnclosure (heightIn : Nat) (roomy locked keepsOut escapeProof marked : Bool) :
    Bool :=
  decide (72 ≤ heightIn) && roomy && locked && keepsOut && escapeProof && marked

/-- § 6-165(a): by "the 30th calendar day", an aggressive dog is chipped, licensed and
tagged, and sterilized; (3) "at any time the dog is not in" such an area or structure
(`inEnclosure`: it is now in one meeting `aggressiveEnclosure`), it is on a leash "of
sufficient strength to control the dog, no longer than six feet in length and in the
immediate control of a person capable of controlling the dog". -/
def aggressiveDogCompliant (chipped licensed inEnclosure : Bool) (leashIn : Nat)
    (leashStrong inImmediateControl sterilized : Bool) : Bool :=
  chipped && licensed &&
  (inEnclosure || (decide (leashIn ≤ 72) && leashStrong && inImmediateControl)) && sterilized

/-- A six-foot fence that is unlocked and unmarked does not do. -/
example : aggressiveDogCompliant true true (aggressiveEnclosure 72 true false true true false)
      0 false false true = false ∧
    aggressiveDogCompliant true true (aggressiveEnclosure 72 true true true true true)
      0 false false true = true := by decide

/-- §§ 6-166, 6-169: appeal "not later than five calendar days after the date the
registrant or owner receives an order"; hearing "within ten calendar days" of the appeal's
receipt; the hearing officer's order "in no event more than five business days" after. -/
def aggressiveAppealDue (received : Day) : Day := Day.plus received 5
def aggressiveHearingDue (appeal : Day) : Day := Day.plus appeal 10
def aggressiveOrderDue (hearing : Day) : Day := plusBusinessDays noHolidays hearing 5

/-- An order dated 1 June and received 5 June may be appealed until 10 June. -/
example : aggressiveAppealDue (received := date 2027 6 5) = date 2027 6 10 := by decide

/-- § 6-168: abate the nuisance "Not later than the 30th calendar day". -/
def nuisanceAbateDue (learned : Day) : Day := Day.plus learned 30

/-- § 6-170(a): removal from the city after, within 12 months, one conviction under
§ 6-101(d) or (e), or two under §§ 6-165 or 6-168. -/
def removalAllowed (atLargeAggressive atLargeNuisance requirementConvictions : Nat) : Bool :=
  decide (1 ≤ atLargeAggressive) || decide (1 ≤ atLargeNuisance) ||
  decide (2 ≤ requirementConvictions)

/-- Where a § 6-170(b) appeal is filed and whose receipt starts the hearing clock. -/
inductive Office where
  | municipalCourt | director
  deriving DecidableEq, Repr

/-- § 6-170(b): "files a written appeal with municipal court"; "A municipal court judge
shall hold the hearing within ten calendar days of the director's receipt of the notice of
appeal". -/
def removalAppealFiledWith : Office := .municipalCourt
def removalClockStartsAt : Office := .director

/-- § 6-170(b): the removal is final unless appealed "not later than five calendar days
after the date the licensee, registrant or owner received notice"; the judge's written
order goes out "in no event more than five business days" after the hearing. -/
def removalAppealDue (received : Day) : Day := Day.plus received 5
def removalOrderDue (hearing : Day) : Day := plusBusinessDays noHolidays hearing 5

/-- Notice received 1 June: an appeal filed 20 June is late. -/
example : removalAppealDue (date 2027 6 1) = date 2027 6 6 ∧
    (removalAppealDue (date 2027 6 1)).n < (date 2027 6 20).n := by decide

/-- Finding: the clock starts with an office that the appeal is not filed with. -/
theorem removal_hearing_clock : removalAppealFiledWith ≠ removalClockStartsAt := by decide

/-- Since each day is a separate offense (§ 6-165(b)), two days' failure to leash an
aggressive dog can be the two convictions that allow removal. -/
example : removalAllowed 0 0 2 = true ∧ removalAllowed 0 0 1 = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def atLargeOwnYard : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 6-1, 6-4: is an animal alone on its owner's own enclosed \
    property 'running at large' ('on public or private property without its owner or a \
    person having direct physical control')?"
  assumed := "Both readings are modelled (`atLargeLiteral`, `atLargeNarrow`); neither is \
    taken as the law."

def fowlLargerThanMacaw : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 6-51: are domestic turkeys, geese and pea-fowl 'wild animals' \
    because the list includes 'fowl larger than a macaw', or does the lead-in 'wild by \
    nature' limit the list?"
  assumed := "Both readings are modelled (`wildLiteral`, `wildLeadIn`)."

def showVersusBans : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 6-34, 6-37, 6-38: may guineas and roosters be kept for \
    public showing, § 6-34 applying 'notwithstanding anything in this article'?"
  assumed := "Both readings are modelled (`banOffenseShowWins`, `banOffenseBanWins`)."

def lateFeeBoth : OpenQuestion where
  sections := [(.HS, "826.021")]
  question := "Houston Code § 6-89(a)(6): does 'fails to obtain both a current rabies \
    vaccination and a renewed registration' mean missing both, or missing either?"
  assumed := "Both readings are modelled (`lateFeeBothMissed`, `lateFeeEitherMissed`)."

def seriousInjuryDestruction : OpenQuestion where
  sections := [(.HS, "822.003")]
  question := "Houston Code § 6-153(g): may a municipal court decline to order destruction \
    of a dog that caused serious bodily injury, as Health and Safety Code § 822.003(e) \
    allows, despite the ordinance's 'shall'?"
  assumed := "Both rules are modelled (`houstonOrder`, `stateOrder`); the state rule \
    likely controls under § 6-153(a)."

def overEighteen : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 6-58(b)(3): does 'over 18 years of age' include a person \
    who is 18?"
  assumed := "No: 19 or older (`filmDefense`)."

def atLargeOwnerPresent : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 6-1: is an animal that its owner accompanies without any \
    bodily restraint 'running at large' ('without its owner or a person having direct \
    physical control over the animal')?"
  assumed := "Yes: 'having direct physical control' qualifies the owner too \
    (`Outing.directControl`)."

def commercialCleaningCondition : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 6-31, 6-33: does a commercial keeper who skips the daily \
    cleaning lose the exception from the 100-foot rule?"
  assumed := "No: the cleaning is a separate duty (`commercialOffense`); only keeping \
    inside buildings in a sanitary condition conditions the exception (`locationOffense`)."

def revocationSterilizationExceptions : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 6-96, 6-137(a)(5): after a second at-large impoundment, do \
    the age and medical exceptions to sterilization before redemption still apply?"
  assumed := "Yes: § 6-96 removes only the registration exception (`sterilizeOnRedemption`)."

def unvaccinatedPuppyRegistration : OpenQuestion where
  sections := [(.HS, "826.021")]
  question := "Health and Safety Code § 826.021(c): may Houston register a puppy under \
    four months old that has had no rabies vaccination (Houston Code §§ 6-90(a), 6-94)?"
  assumed := "Yes: a puppy not yet due is not one 'not vaccinated in accordance with this \
    section' (`mayIssue`)."

def commercialOutdoorCoops : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 6-33: may a commercial keeper at least 100 feet from homes keep \
    fowl, rabbits or guinea pigs in closed coops outdoors, or must they be 'inside of \
    buildings'?"
  assumed := "He may: the offense stated is letting them 'roam in open pens on the ground' \
    (`commercialOffense`)."

def wildTransportDefenses : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 6-52(d)(7), 6-58(a), (b): do the transport and production-site \
    defenses of § 6-58 also need possession 'in accordance with all applicable state and \
    federal laws', and is § 6-58(a) limited to transport for a production?"
  assumed := "No to both: each is stated as its own affirmative defense to § 6-52 \
    (`WildDefense.applies`)."

def firstAnniversary : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 6-114, 6-126(l): on the first anniversary itself, is a revoked \
    licensee still 'within one year of the date a license has been revoked', and has a \
    breeder's permit that expires 'one year from the date of issuance' already expired?"
  assumed := "Yes to both (`relicenseBarred`, `breederOffense`)."

theorem atLargeOwnYard_settled : Settled atLargeOwnYard := sorry
theorem commercialOutdoorCoops_settled : Settled commercialOutdoorCoops := sorry
theorem wildTransportDefenses_settled : Settled wildTransportDefenses := sorry
theorem firstAnniversary_settled : Settled firstAnniversary := sorry
theorem atLargeOwnerPresent_settled : Settled atLargeOwnerPresent := sorry
theorem commercialCleaningCondition_settled : Settled commercialCleaningCondition := sorry
theorem revocationSterilizationExceptions_settled :
    Settled revocationSterilizationExceptions := sorry
theorem unvaccinatedPuppyRegistration_settled : Settled unvaccinatedPuppyRegistration := sorry
theorem fowlLargerThanMacaw_settled : Settled fowlLargerThanMacaw := sorry
theorem showVersusBans_settled : Settled showVersusBans := sorry
theorem lateFeeBoth_settled : Settled lateFeeBoth := sorry
theorem seriousInjuryDestruction_settled : Settled seriousInjuryDestruction := sorry
theorem overEighteen_settled : Settled overEighteen := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch06Animals
