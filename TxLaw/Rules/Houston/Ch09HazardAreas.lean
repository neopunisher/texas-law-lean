import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 9, Article VII: airport hazard areas

Written from the printed code (Supplement No. 92; Chapter 9, Article VII as set
out by Ord. No. 09-1301, effective March 1, 2010), in three passes:

1. **Types** – a structure or tree: distance from the nearest runway, height
   above ground, the surfaces it reaches, the FAA's determination.
2. **The text, clause by clause** – the § 9-702 notification surfaces (a 100 to
   1 slope for 20,000 feet, 200 feet above ground, and the one-engine-inoperative
   surface), the § 9-706 hazard areas, § 9-709 emissions and visual effects,
   § 9-710 trees and its defense, both sections' duty to act on written notice,
   the § 1-6(b) knowledge element, the
   nonconforming rules of §§ 9-711 to 9-713, the § 9-751 permit, the § 9-754
   completeness deadlines, the § 9-755 FAA determinations, § 9-756 expiration,
   the § 9-757 and § 9-781 appeal windows, the § 9-782 variance limits, the § 9-733
   board votes, the § 9-785 notices, the § 9-801(c) stop-work order and the § 9-802
   penalty.
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **The defense swallows the planting offense.** § 9-710 makes it unlawful "to
  plant or permit to grow any object of natural growth whose typical height at
  maturity will penetrate any airport hazard notification surface", and makes it
  "an affirmative defense ... that the object of natural growth does not
  penetrate" a surface. A sapling planted today does not yet penetrate, so the
  planting is always excused; only a grown tree can be prosecuted
  (`tree_defense_swallows_planting`).
* **The two notification surfaces meet.** The primary surface rises 1 foot in
  100 for 20,000 feet, reaching exactly 200 feet; the secondary is 200 feet above
  ground everywhere. They join without a step (`surfaces_meet_at_20000`), so,
  absent a lower TERPS or one-engine-inoperative surface, the lower of the two is
  the governing height everywhere.
* **§ 9-709 reaches the whole city.** It applies "in an airport hazard area",
  and § 9-706(a)(4) makes "any area within the city on which an object or
  activity described in section 9-709 ... exists or is proposed" an airport
  hazard area; so any such object anywhere in the city is in one
  (`section_709_citywide`).
* **"Air hazard area".** The secondary surface is defined by reference to
  structures "within the city or in an air hazard area", a term the article does
  not define; read as "airport hazard area".

Not a defect, though it looks like one: four members are a quorum and four must
concur (§ 9-733(c)), so with four present a single dissent defeats any variance
(`one_dissent_defeats_with_four`); the four-vote rule is Local Government Code
§ 241.032(d)'s, which the article follows.

Choices, each marked "**A choice:**" where made: "penetrate" means rising
above a sloped or FAA surface, while the secondary surface is penetrated at 200
feet, as its definition says; distances and heights in whole feet; the primary
slope's height at a distance is rounded down and compared with height above
ground at the site (the article does not say whether the slope starts at runway
elevation); the secondary surface's "within the city or in an air hazard area"
is not checked (200 feet applies wherever the article reaches). "Two years"
(§ 9-756) is two calendar years (§ 1-2 "Year, month").

Not modelled: where the TERPS and one-engine-inoperative surfaces lie, which the
FAA defines (inputs: their heights at the site); the Part 77 study (input: its
determination); the maps (§ 9-707); the
airport commission and the director's office (§§ 9-731, 9-732); interlocal
agreements (§ 9-704). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch09HazardAreas

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- Local Government Code ch. 241 (airport zoning; the board of adjustment and
its four-vote rule, § 241.032) and Government Code ch. 791 (§ 9-704 interlocal
agreements). -/
def cites : List (Code × String) :=
  [(.LG, "241.001"), (.LG, "241.011"), (.LG, "241.032"), (.GV, "791.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["9-702", "9-706", "9-708", "9-709", "9-710", "9-711", "9-712", "9-713", "9-733",
   "9-751", "9-752", "9-754", "9-755", "9-756", "9-757", "9-781", "9-782", "9-785", "9-801",
   "9-802"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. The surfaces (§ 9-702) -/

/-- § 9-702 "Primary notification surface, which is a slope of 100 feet
horizontal to one foot vertical for a distance of 20,000 feet from the nearest
point of each runway". Height in feet at a distance; `none` beyond 20,000 feet. -/
def primaryHeight (feetFromRunway : Nat) : Option Nat :=
  if feetFromRunway ≤ 20_000 then some (feetFromRunway / 100) else none

/-- § 9-702 "Secondary notification surface, which is a surface that would be
penetrated by a structure ... that is 200 feet above ground level at any given
location within the city". -/
def secondaryHeight : Nat := 200

/-- The governing notification height: the lowest surface that applies. The
height at the site of a lower TERPS surface, which the primary surface includes,
and of the third surface, the "Special one engine inoperative surface ... that is
lower at any point than any other surface", are inputs. -/
def notificationHeight (feetFromRunway : Nat) (terps : Option Nat)
    (oei : Option Nat := none) : Nat :=
  let p := match primaryHeight feetFromRunway with
    | some h => min h secondaryHeight
    | none => secondaryHeight
  let q := match terps with
    | some t => min p t
    | none => p
  match oei with
  | some o => min q o
  | none => q

/-- **A choice:** a structure "penetrates" a sloped or FAA surface if it rises
above it. The secondary surface is by definition penetrated by a structure "that
is 200 feet above ground level" (and § 9-706(a)(3) says "at or above 200
feet"). -/
def penetrates (heightAgl feetFromRunway : Nat) (terps : Option Nat)
    (oei : Option Nat := none) : Bool :=
  notificationHeight feetFromRunway terps oei < heightAgl || secondaryHeight ≤ heightAgl

/-! ## 2. The text -/

/-- § 9-706(a): the hazard areas: (1)–(2) within the composite perimeters; (3)
"Airspace at or above 200 feet above ground level within the city"; (4) "Any area
within the city on which an object or activity described in section 9-709 ...
exists or is proposed". -/
def hazardArea (inPerimeter inCity : Bool) (heightAgl : Nat) (has709Object : Bool) : Bool :=
  inPerimeter || (inCity && 200 ≤ heightAgl) || (inCity && has709Object)

/-- § 1-6(b): § 9-802 allows "up to $2,000.00" and §§ 9-709, 9-710, 9-713 and
9-751 state no mental state, so a person offends only if "he acted with knowledge"
(`Common.knowledgeRequired`). -/
def knowledgeOk (knowing : Bool) : Bool := !knowledgeRequired (dollars 2_000) false || knowing

/-- § 9-709: unlawful "to create or maintain any electronic emission, visual effect
or other object or activity in an airport hazard area that adversely affects the
operation of aircraft". -/
def section709Offense (inHazardArea adverselyAffects knowing : Bool) : Bool :=
  inHazardArea && adverselyAffects && knowledgeOk knowing

/-- § 9-709, second sentence: on the director's "written notice of violation", the
source's owner "shall immediately cease the emission, alter or remove the visual
effect or other object or cease the activity". -/
def cessationViolation (noticeReceived actedImmediately knowing : Bool) : Bool :=
  noticeReceived && !actedImmediately && knowledgeOk knowing

/-- § 9-710: unlawful "to plant or permit to grow" a tree whose "typical height
at maturity will penetrate"; affirmative defense that it "does not penetrate". -/
def treeOffense (matureHeight currentHeight feetFromRunway : Nat) (terps : Option Nat)
    (knowing : Bool) (oei : Option Nat := none) : Bool :=
  penetrates matureHeight feetFromRunway terps oei &&
    penetrates currentHeight feetFromRunway terps oei && knowledgeOk knowing

/-- § 9-710, second sentence: "The owner of any object of natural growth shall
immediately remove [it] upon receipt of a written notice of violation of this
section from the director." The defense that it "does not penetrate" covers any
"prosecution under this article". -/
def treeRemovalViolation (noticeReceived removedImmediately : Bool)
    (currentHeight feetFromRunway : Nat) (terps : Option Nat) (knowing : Bool)
    (oei : Option Nat := none) : Bool :=
  noticeReceived && !removedImmediately &&
    penetrates currentHeight feetFromRunway terps oei && knowledgeOk knowing

/-- § 9-711: a nonconformity (a hazard that legally existed on March 1, 2010)
"may be continued ... but may not be enlarged or expanded unless in compliance". -/
def nonconformityMay (enlarging compliant : Bool) : Bool := !enlarging || compliant

/-- § 9-712: restoration of a nonconforming structure "destroyed to the extent of
not more than 51 percent of its appraised market value". -/
def mayRestore (percentDestroyed : Nat) : Bool := percentDestroyed ≤ 51

/-- § 9-713: the owner "shall allow" markers and lights, and the lowering or
removal of a penetrating tree; knowingly (§ 1-6(b)). -/
def mitigationViolation (refusedMarkers refusedTreeWork knowing : Bool) : Bool :=
  (refusedMarkers || refusedTreeWork) && knowledgeOk knowing

/-- § 9-708: a plat of land in a hazard area carries the notice; before a
permit on land not platted under the article, the owner executes the affidavit. -/
def affidavitRequired (inHazardArea prePlattedOrNoPlat : Bool) : Bool :=
  inHazardArea && prePlattedOrNoPlat

/-! ### §§ 9-751 to 9-757: the AHA permit -/

/-- § 9-751(a)–(b), § 9-752: a structure that "would ... penetrate any airport
hazard notification surface" is a potential airport hazard and needs an AHA
permit. -/
def permitRequired (heightAgl feetFromRunway : Nat) (terps : Option Nat)
    (oei : Option Nat := none) : Bool :=
  penetrates heightAgl feetFromRunway terps oei

/-- § 9-751(b): unlawful to build or alter into a potential airport hazard
"without an AHA permit"; knowingly (§ 1-6(b)). -/
def section751Offense (heightAgl feetFromRunway : Nat) (terps : Option Nat)
    (hasPermit knowing : Bool) (oei : Option Nat := none) : Bool :=
  permitRequired heightAgl feetFromRunway terps oei && !hasPermit && knowledgeOk knowing

/-- The FAA's determination under Part 77. -/
inductive FaaDetermination where
  | noHazard | doesNotExceed | exceedsButOkay | hazard | presumedHazard
  deriving DecidableEq, Repr

/-- § 9-755(b)–(c): approve only on "No Hazard to Air Navigation", "Does Not
Exceed", or "Exceeds But Okay"; deny a structure that "will penetrate a special
one engine inoperative surface". -/
def approvable (d : FaaDetermination) (penetratesOei : Bool) : Bool :=
  !penetratesOei && match d with
    | .noHazard | .doesNotExceed | .exceedsButOkay => true
    | _ => false

/-- § 9-754(c): completeness "no later than the tenth business day"; expiry "on
or after 45 days from the date of the director's determination". -/
def completenessTimely (businessDays : Nat) : Bool := businessDays ≤ 10
def expiryDateOk (days : Nat) : Bool := 45 ≤ days

/-- § 9-756: expires "if construction has not commenced within two years of the
approval ... or upon completion ..., whichever occurs first". Two calendar years
(§ 1-2). `today` is the day asked about; `commenced` the day construction began,
if it has. -/
def permitLive (approved today : Day) (commenced : Option Day) (completed : Bool) : Bool :=
  !completed && match commenced with
    | some c => c.n ≤ (plusYears approved 2).n
    | none => today.n ≤ (plusYears approved 2).n

/-- § 9-757(g): appeal to council "within ten days from the date the written order
is signed". -/
def revocationAppealTimely (days : Nat) : Bool := days ≤ 10

/-! ### §§ 9-733, 9-781 to 9-785: the board -/

/-- § 9-733(c): quorum of four; "concurring vote of four members" to reverse,
decide for an applicant, or vary, as Local Government Code § 241.032(d) requires. -/
def boardActs (present concurring : Nat) : Bool := 4 ≤ present && 4 ≤ concurring && concurring ≤ present

/-- § 9-781(2): appeal "within seven business days of the director's decision or
prior to commencement of construction, whichever occurs first". -/
def boardAppealTimely (filedBusinessDay : Nat) (constructionBusinessDay : Option Nat) : Bool :=
  filedBusinessDay ≤ 7 && match constructionBusinessDay with
    | some c => filedBusinessDay < c
    | none => true

/-- § 9-781(5): the board "may not issue a decision that would result in the
issuance of an AHA permit that would allow the creation of an airport hazard";
§ 9-782(a)(2): a variance needs hardship, the public-interest tests, the minimum
variance, and no hazard; (b)(1) none at all where the FAA has ruled a hazard; (b)(2)
none to enlarge a nonconformity, and a request "regarding a nonconforming
structure or object of natural growth may be considered only to determine" whether
it is a legal nonconformity, so no variance for one at all. -/
def varianceAllowed (hardship publicTests minimum createsHazard faaHazard regardsNonconforming : Bool) :
    Bool :=
  hardship && publicTests && minimum && !createsHazard && !faaHazard && !regardsNonconforming

/-- § 9-782(a)(5): decision "not to exceed 30 days from the date of the close of
the hearing". -/
def varianceDecisionTimely (days : Nat) : Bool := days ≤ 30

/-- § 9-785: (a)(1)a. letters "not less than the seventh day before" the first
meeting to owners "within 250 feet" (one of two ways, `ownerNoticeOk`); a sign "before the tenth business day before" it, at
least four by eight feet, "no more than 15 feet from the public right-of-way";
one sign facing each right-of-way, alternatives above four signs. -/
def mailedNoticeOk (daysBefore : Nat) : Bool := 7 ≤ daysBefore
/-- § 9-785(a)(1): "Either: a. Mailing a letter ...; or b. By causing the
information to be readily available to the public in an electronic format".
`mailedDaysBefore` is `none` if no letters were mailed. -/
def ownerNoticeOk (mailedDaysBefore : Option Nat) (availableElectronically : Bool) : Bool :=
  availableElectronically || mailedDaysBefore.any mailedNoticeOk
def signsRequired (rightsOfWay : Nat) : Nat := max 1 rightsOfWay
def alternativeSignsAvailable (rightsOfWay : Nat) : Bool := 4 < signsRequired rightsOfWay

/-! ### §§ 9-801, 9-802: enforcement -/

/-- § 9-801(c)(2): a stop-work order "shall remain in effect pending any hearing
that has been requested unless the stop work order is withdrawn by the director". -/
def stopWorkInEffect (issued _hearingPending withdrawn : Bool) : Bool :=
  issued && !withdrawn

/-- § 9-802: "up to $2,000.00 for each day of violation". -/
def maxFine (days : Nat) : Cents := perDay (dollars 2_000) days

/-! ## 3. Statements and proofs -/

/-- At 20,000 feet the primary slope stands at 200 feet, the secondary height. -/
theorem surfaces_meet_at_20000 : primaryHeight 20_000 = some secondaryHeight := by decide

/-- Within 20,000 feet, absent a lower TERPS or one-engine-inoperative surface,
the slope governs. -/
theorem slope_governs_inside (d : Nat) (h : d ≤ 20_000) :
    notificationHeight d none = d / 100 := by
  have hp : primaryHeight d = some (d / 100) := by simp [primaryHeight, h]
  have hm : min (d / 100) 200 = d / 100 := Nat.min_eq_left (by omega)
  simp [notificationHeight, hp, secondaryHeight, hm]

/-- Beyond 20,000 feet it is 200 feet. -/
theorem flat_beyond (d : Nat) (h : 20_000 < d) : notificationHeight d none = 200 := by
  have : ¬ d ≤ 20_000 := by omega
  simp [notificationHeight, primaryHeight, this, secondaryHeight]

/-- The governing height never decreases with distance: the surfaces have no step. -/
theorem notification_monotone (a b : Nat) (h : a ≤ b) :
    notificationHeight a none ≤ notificationHeight b none := by
  by_cases ha : a ≤ 20_000 <;> by_cases hb : b ≤ 20_000
  · rw [slope_governs_inside a ha, slope_governs_inside b hb]; exact Nat.div_le_div_right h
  · rw [slope_governs_inside a ha, flat_beyond b (by omega)]; omega
  · omega
  · rw [flat_beyond a (by omega), flat_beyond b (by omega)]; exact Nat.le_refl _

/-- A 60-foot building 5,000 feet from a runway penetrates (50 feet allowed); a
150-foot tower 20 miles away does not; a 200-foot crane anywhere does, and one of
199 feet does not. -/
example : permitRequired 60 5_000 none = true ∧ permitRequired 150 105_600 none = false ∧
    permitRequired 200 105_600 none = true ∧ permitRequired 199 105_600 none = false := by decide

/-- Where the one-engine-inoperative surface is at 35 feet, a 40-foot structure
needs a permit. -/
example : permitRequired 40 5_000 none (some 35) = true ∧
    permitRequired 40 5_000 none = false := by decide

/-- A sapling planted 3,000 feet from a runway that will reach 60 feet (above the
30-foot surface) is not an offense while it is 5 feet tall. -/
theorem tree_defense_swallows_planting :
    penetrates 60 3_000 none = true ∧ treeOffense 60 5 3_000 none true = false := by decide

/-- In general, nothing that does not yet penetrate is an offense under § 9-710. -/
theorem tree_offense_needs_present_penetration (m c d : Nat) (t o : Option Nat) (k : Bool)
    (h : penetrates c d t o = false) : treeOffense m c d t k o = false := by
  simp [treeOffense, h]

/-- After the director's notice, a penetrating tree left standing is a violation;
one that does not yet penetrate is not. -/
example : treeRemovalViolation true false 40 3_000 none true = true ∧
    treeRemovalViolation true false 5 3_000 none true = false ∧
    cessationViolation true false true = true := by decide

/-- Without knowledge none of the offenses is committed (§ 1-6(b)). -/
theorem offenses_need_knowledge (h d m : Nat) (t o : Option Nat) (a b : Bool) :
    section709Offense a b false = false ∧ cessationViolation a b false = false ∧
    section751Offense h d t a false o = false ∧ treeOffense m h d t false o = false ∧
    treeRemovalViolation a b h d t false o = false ∧ mitigationViolation a b false = false := by
  have hk : knowledgeOk false = false := by decide
  simp [section709Offense, cessationViolation, section751Offense, treeOffense,
    treeRemovalViolation, mitigationViolation, hk]

/-- Any § 9-709 object in the city is in a hazard area. -/
theorem section_709_citywide (p : Bool) (h : Nat) :
    hazardArea p true h true = true := by
  simp [hazardArea]

/-- Airspace at 200 feet above ground in the city is a hazard area; at 199 feet,
outside the perimeters, it is not. -/
example : hazardArea false true 200 false = true ∧ hazardArea false true 199 false = false := by
  decide

/-- "Exceeds But Okay" is approvable; a presumed hazard is not; nothing that
penetrates the one-engine-inoperative surface is. -/
example : approvable .exceedsButOkay false = true ∧ approvable .presumedHazard false = false ∧
    approvable .noHazard true = false := by decide

/-- With four members present, one dissent defeats a variance (the state rule,
not a defect). -/
theorem one_dissent_defeats_with_four : boardActs 4 3 = false ∧ boardActs 5 4 = true := by decide

/-- The board can never vary to allow a structure the FAA has ruled a hazard. -/
theorem no_variance_over_faa_hazard (a b c d e : Bool) :
    varianceAllowed a b c d true e = false := by simp [varianceAllowed]

/-- Nor any variance regarding a nonconforming structure or tree, enlarging or
not. -/
theorem no_variance_for_nonconforming (a b c d e : Bool) :
    varianceAllowed a b c d e true = false := by simp [varianceAllowed]

/-- A permit unused for two years and a day has expired; a start within the two
years lasts to completion; a later start revives nothing. -/
example : permitLive (date 2026 6 1) (date 2028 6 2) none false = false ∧
    permitLive (date 2026 6 1) (date 2028 6 1) none false = true ∧
    permitLive (date 2026 6 1) (date 2032 1 1) (some (date 2028 6 1)) false = true ∧
    permitLive (date 2026 6 1) (date 2028 12 1) (some (date 2028 9 1)) false = false := by decide

/-- A site bordered by five streets may ask for fewer signs. -/
example : alternativeSignsAvailable 5 = true ∧ alternativeSignsAvailable 4 = false := by decide

/-- A crane knowingly put up without a permit for 3 days: up to $6,000. -/
example : section751Offense 250 50_000 none false true = true ∧ maxFine 3 = dollars 6_000 := by
  decide

/-- Electronic posting satisfies § 9-785(a)(1) with no letters mailed. -/
example : ownerNoticeOk none true = true ∧ ownerNoticeOk (some 6) false = false ∧
    ownerNoticeOk (some 7) false = true := by decide

/-- 51 percent destroyed may be restored; 52 may not. -/
example : mayRestore 51 = true ∧ mayRestore 52 = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def treePlanting : OpenQuestion where
  sections := [(.LG, "241.001")]
  question := "Houston Code § 9-710: does the affirmative defense that a tree 'does not \
    penetrate' a notification surface excuse planting a tree whose mature height will \
    penetrate, so that only a grown tree can be prosecuted?"
  assumed := "Yes, as written (`tree_defense_swallows_planting`)."

def airHazardArea : OpenQuestion where
  sections := [(.LG, "241.001")]
  question := "Houston Code § 9-702: is 'air hazard area' in the definition of the \
    secondary notification surface read as 'airport hazard area'?"
  assumed := "Yes; the secondary surface is 200 feet above ground in the city or any \
    airport hazard area (`secondaryHeight`)."

theorem treePlanting_settled : Settled treePlanting := sorry
theorem airHazardArea_settled : Settled airHazardArea := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch09HazardAreas
