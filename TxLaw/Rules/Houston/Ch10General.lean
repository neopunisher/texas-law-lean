import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 10, Articles I–II: permits, declarations, utility easements

Written from the printed code (Supplement No. 92), Chapter 10 ("Buildings and
Neighborhood Protection"), Article I (In General) and Article II (Buildings on
Utility Easements).

What is written out:

* § 10-2: the ten kinds of work that send a building permit to planning review,
  among them a fence "over eight feet high";
* §§ 10-3, 10-3.1: when a deed-restriction declaration is a prerequisite to a
  building permit or a certificate of occupancy, with the three exceptions;
* § 10-4: the stop work order, as a duty to stop;
* §§ 10-6, 10-7: air-conditioner spray and buildings liable to fire, with the
  "five days' notice" before each day becomes a separate offense;
* § 10-8: the access instrument for work "within three feet" of single-family
  property;
* §§ 10-32 to 10-37: the utility-easement permit, the application's contents, the
  grant standard and the ten-day appeal, the permit to maintain, the builder's
  assumption of risk and the tunneling cost.

Findings, each stated as a theorem:

* **Five days' grace or every day?** §§ 10-6 and 10-7 make "each day that such
  condition is allowed to continue after five days' notice" a separate offense,
  while § 1-6(a) makes "each day any violation ... shall continue" a separate
  offense. Read with § 1-6, a spray that runs for the ten days after notice is
  ten offenses (more if it ran before notice too); read as the specific rule
  displacing the general one, five
  (`grace_vs_general_count`). The specific rule is the likelier reading
  (`CaseLaw.graceDisplacesGeneral`).
* **"Solely" makes the exceptions narrow.** § 10-3(a) waives the declaration
  for a permit "solely" for demolition, like-kind repair or non-reclassifying
  interior remodeling; a permit that combines two waived kinds of work is not
  "solely" for either (`two_exempt_kinds_need_declaration`). The words admit
  that reading but do not force it: "solely for the following" reads at least as
  naturally as "for nothing but listed work", which waives the combination
  (`declarationRequiredLoose`). Both are modelled; the loose one is likelier.
* **Section 10-3's exceptions do not reach § 10-3.1.** A certificate of
  occupancy not required by a § 10-3 application always needs a declaration,
  even after a demolition-only permit (`certificate_has_no_exceptions`).
* **The easement permit is mandatory unless material interference**, so the
  "probable future uses" the official must "consider" in § 10-34(a) bind only
  through that one test (`grant_iff_no_interference`).

Choices, each marked "**A choice:**" where made: "within three feet" includes
three feet; "over eight feet" excludes eight feet; "within ten days after" counts
the tenth day.

Not modelled: § 10-1 (the Construction Code, adopted by reference); the
declaration forms of §§ 10-3(b), 10-3.1(b); the fee amount of § 10-2 (in the
city fee schedule, not the Code). Penalties: none of these sections names a
fine, so § 1-6(a) supplies "a fine of not exceeding $500.00". A reading aid,
not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch10General

open TxLaw TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state authority for enforcing municipal ordinances (Local Government
Code § 54.001), and the general-law power to adopt them (§ 51.001). -/
def cites : List (Code × String) := [(.LG, "54.001"), (.LG, "51.001")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["10-2", "10-3", "10-3.1", "10-4", "10-6", "10-7", "10-8",
   "10-32", "10-33", "10-34", "10-35", "10-36", "10-37"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## § 1-6: the general penalty these sections fall back on

§ 1-6(a)'s "fine of not exceeding $500.00" is Common's `generalFineCap`; its
per-day count, Common's `perDay`. -/

/-! ## § 10-2: code compliance review -/

/-- § 10-2(1)–(10): the kinds of work that send a permit application to the
planning director "to determine compliance with chapters 26, 33, and 42". -/
inductive Work where
  /-- (1) "The construction of any new structure or building" -/
  | newStructure
  /-- (2) "An addition to any structure or building" -/
  | addition
  /-- (3) "A change in occupancy designation" -/
  | occupancyChange
  /-- (4) "The construction of any driveway or curb cut" -/
  | driveway
  /-- (5) "The construction or expansion of any parking lot" -/
  | parkingLot
  /-- (6) "The construction of any fence", with its height in inches -/
  | fence (inches : Nat)
  /-- (7) "any retaining wall" -/
  | retainingWall
  /-- (8) "any masonry wall" -/
  | masonryWall
  /-- (9) a ground-floor façade modification; `onWalkable`: the tract is
  "adjacent to a walkable places street or transit-oriented development street" -/
  | facade (onWalkable : Bool)
  /-- (10) "The construction, removal, or alteration of a sidewalk" -/
  | sidewalk
  /-- anything else, such as interior work -/
  | other
  deriving DecidableEq, Repr

/-- § 10-2: one item of work triggers review. (6) "any fence over eight feet
high". **A choice:** "over" excludes exactly eight feet (96 inches). -/
def Work.reviewed : Work → Bool
  | .fence h => decide (96 < h)
  | .facade w => w
  | .other => false
  | _ => true

/-- § 10-2: review "if the scope of the work involves one or more of the following". -/
def needsReview (scope : List Work) : Bool := scope.any Work.reviewed

/-- An eight-foot fence is not reviewed; one inch more is. -/
theorem fence_boundary :
    needsReview [.fence 96] = false ∧ needsReview [.fence 97] = true := by decide

/-- Adding one reviewed item to any scope makes it reviewed. -/
theorem review_monotone (scope : List Work) (w : Work) (h : w.reviewed = true) :
    needsReview (w :: scope) = true := by
  simp [needsReview, h]

/-! ## §§ 10-3, 10-3.1: deed-restriction declarations -/

/-- The work a building permit is sought for, for § 10-3(a). -/
inductive PermitWork where
  /-- (1) "The demolition of a building" -/
  | demolition
  /-- (2) repair; `sameMaterials`: "materials and methods ... substantially the
  same as" the original construction (a judgment, taken as an input) -/
  | repair (sameMaterials : Bool)
  /-- (3) interior remodeling; `reclassifies`: it changes the "use and occupancy
  classification" under Chapter 3 of the Building Code -/
  | interiorRemodel (reclassifies : Bool)
  /-- construction, alteration or any other work -/
  | other
  deriving DecidableEq, Repr

/-- § 10-3(a)(1)–(3): this item of work is one of the waived kinds. -/
def PermitWork.waived : PermitWork → Bool
  | .demolition => true
  | .repair same => same
  | .interiorRemodel re => !re
  | .other => false

/-- The paragraph of § 10-3(a) an item of work falls under; `0` for none. -/
def PermitWork.paragraph : PermitWork → Nat
  | .demolition => 1
  | .repair _ => 2
  | .interiorRemodel _ => 3
  | .other => 0

/-- § 10-3(a): "no such declaration need be submitted to obtain a permit solely
for the following". Read narrowly, "solely for" one of (1)–(3): all the permit's
work is waived work of the same paragraph (two like-material repairs are still
solely for repair). -/
def declarationRequired (work : List PermitWork) : Bool :=
  match work with
  | [] => true
  | w :: rest => !(w.waived && rest.all fun x => x.waived && x.paragraph == w.paragraph)

/-- Two items of one waived kind need no declaration. -/
example : declarationRequired [.repair true, .repair true] = false ∧
    declarationRequired [.repair true, .repair false] = true := by decide

/-- A gentler reading: the permit is solely for waived work, of whatever kinds. -/
def declarationRequiredLoose (work : List PermitWork) : Bool :=
  !(work ≠ [] && work.all PermitWork.waived)

/-- Read narrowly, a permit to demolish a building and repair another with
like materials needs a declaration, though neither alone would; the loose
reading waives it. -/
theorem two_exempt_kinds_need_declaration :
    declarationRequired [.demolition, .repair true] = true ∧
    declarationRequiredLoose [.demolition, .repair true] = false ∧
    declarationRequired [.demolition] = false := by decide

/-- The two readings agree on every single-item permit. -/
theorem readings_agree_on_one (w : PermitWork) :
    declarationRequired [w] = declarationRequiredLoose [w] := by
  cases w <;> simp [declarationRequired, declarationRequiredLoose, PermitWork.waived]

/-- Remodeling that changes the occupancy classification needs a declaration. -/
example : declarationRequired [.interiorRemodel true] = true := by decide
/-- Repair with different materials needs one. -/
example : declarationRequired [.repair false] = true := by decide

/-- § 10-3.1(a): a certificate of occupancy or life safety compliance
certificate "that is not required by a building permit application made in
compliance with section 10-3" is issued only "upon a written application
including a declaration". `viaPermit`: the certificate is one a § 10-3 permit
application required. The § 10-3(a) exceptions are not repeated. -/
def certificateNeedsDeclaration (viaPermit : Bool) : Bool := !viaPermit

/-- A stand-alone certificate always needs a declaration, even where the only
permit was a demolition permit § 10-3 waived. -/
theorem certificate_has_no_exceptions :
    declarationRequired [.demolition] = false ∧ certificateNeedsDeclaration false = true := by
  decide

/-! ## § 10-4: stop work orders -/

/-- § 10-4: the building official "may order the work stopped" where it is
"contrary to the provisions of this Code, the Construction Code or the Fire
Code, or is being done in an unsafe or dangerous manner". `unsafe_` is a
judgment, taken as an input. -/
def mayStopWork (contrary unsafe_ : Bool) : Bool := contrary || unsafe_

/-- § 10-4: once served, the person "shall forthwith stop the work until
authorized to recommence it". Working is a violation while an order stands
and no authorization has been given. -/
def stopOrderViolated (orderServed authorized working : Bool) : Bool :=
  orderServed && !authorized && working

/-! ## §§ 10-6, 10-7: five days' notice -/

/-- §§ 10-6, 10-7: "Each day that such condition is allowed to continue after
five days' notice ... shall constitute a separate offense." Days the condition
continues, counted from the day notice is given (day 0); days 1 to 5 are the
grace. -/
def offensesAfterNotice (daysSinceNotice : Nat) : Nat := daysSinceNotice - 5

/-- § 1-6(a): "Each day any violation ... shall continue shall constitute a
separate offense", from the first day, with no grace: the days the violation had
already run when notice was given, and the days since. -/
def offensesGeneral (daysBeforeNotice daysSinceNotice : Nat) : Nat :=
  daysBeforeNotice + daysSinceNotice

/-- Spray from 20 days before notice to 10 days after: thirty offenses by § 1-6(a),
five by § 10-6. -/
example : offensesGeneral 20 10 = 30 ∧ offensesAfterNotice 10 = 5 ∧
    perDay generalFineCap (offensesGeneral 20 10) = dollars 15_000 := by decide

/-- § 10-6: the duty. `deposits`: foam or water spray from the equipment
"blows onto or is otherwise deposited on any other person's property". -/
def sprayViolation (operatesOrPermits deposits : Bool) : Bool := operatesOrPermits && deposits

/-- § 10-7: an owner or occupant who keeps a structure "especially liable to
fire" (a judgment, taken as an input) and either "so situated as to endanger
buildings or property of others" or "so occupied that fire would endanger other
persons or other property therein". -/
def fireLiableViolation (liable endangersNeighbors endangersOccupants : Bool) : Bool :=
  liable && (endangersNeighbors || endangersOccupants)

/-- A condition that runs for the ten days after notice, with none counted before:
five offenses by §§ 10-6, 10-7, ten by § 1-6(a); up to $2,500 or $5,000. -/
theorem grace_vs_general_count :
    offensesAfterNotice 10 = 5 ∧ offensesGeneral 0 10 = 10 ∧
    perDay generalFineCap (offensesAfterNotice 10) = dollars 2_500 ∧
    perDay generalFineCap (offensesGeneral 0 10) = dollars 5_000 := by decide

/-- Within the five days no day is an offense under the specific rule. -/
theorem no_offense_in_grace (d : Nat) (h : d ≤ 5) : offensesAfterNotice d = 0 := by
  simp only [offensesAfterNotice]; omega

/-- After the grace, the two counts differ by the five days and the days before
notice. -/
theorem counts_differ_by_five (b d : Nat) (h : 5 ≤ d) :
    offensesGeneral b d = offensesAfterNotice d + 5 + b := by
  simp only [offensesGeneral, offensesAfterNotice]; omega

/-! ## § 10-8: access rights -/

/-- § 10-8: no permit for a new building or addition "within three feet of
property used for or restricted to single-family residential use" unless the
owner has filed the access instrument. Distance in inches. **A choice:**
"within three feet" includes exactly 36 inches. -/
def permitBarred (newOrAddition : Bool) (inchesToSingleFamily : Nat) (instrumentFiled : Bool) :
    Bool :=
  newOrAddition && decide (inchesToSingleFamily ≤ 36) && !instrumentFiled

example : permitBarred true 36 false = true := by decide
example : permitBarred true 37 false = false := by decide
example : permitBarred true 0 true = false := by decide

/-! ## Article II: buildings on utility easements -/

/-- § 10-32: what lies under the proposed building. -/
inductive Under where
  /-- "any easement ... granted to the city for sanitary sewer, storm water,
  water main, or electric line conduit purposes" -/
  | cityEasement
  /-- a "privately constructed" sewer, main or conduit managed, supervised or
  controlled by the city, or connected with its systems; `notice`: the builder
  has "actual or constructive notice" of it (§ 10-31(1), (2)) -/
  | privateLine (notice : Bool)
  | nothing
  deriving DecidableEq, Repr

/-- § 10-32: "It shall be unlawful ... to build, erect, or construct ... any
building, structure or edifice ... without first procuring a written permit to
do so from the utility official." -/
def easementViolation (u : Under) (permit : Bool) : Bool :=
  match u with
  | .cityEasement => !permit
  | .privateLine notice => notice && !permit
  | .nothing => false

/-- Without notice of a private line, building over it is no § 10-32 offense. -/
theorem private_line_without_notice (permit : Bool) :
    easementViolation (.privateLine false) permit = false := by
  cases permit <;> rfl

/-- § 10-33(1)–(6): the six things the application "shall set forth". -/
structure Application where
  nameAndAddress : Bool
  /-- (2) "if any" -/
  contractor : Bool
  hasContractor : Bool
  nature : Bool
  use : Bool
  legalDescription : Bool
  /-- (6) whether the structure will be over an easement or private line -/
  overEasementStatement : Bool
  deriving DecidableEq, Repr

/-- § 10-33: the application is complete. Item (2) is needed only "if any"
contractor is employed. -/
def Application.complete (a : Application) : Bool :=
  a.nameAndAddress && (!a.hasContractor || a.contractor) && a.nature && a.use &&
  a.legalDescription && a.overEasementStatement

/-- § 10-34(a): "The permit shall be granted unless the utility official
determines that the proposed use will materially interfere" with the city's
easement rights. The interference finding is a judgment, taken as an input. -/
def grant (complete materialInterference : Bool) : Bool := complete && !materialInterference

/-- For a complete application, the grant turns on the one test alone. -/
theorem grant_iff_no_interference (mi : Bool) : grant true mi = !mi := by
  cases mi <;> rfl

/-- § 10-34(b): an appeal to council "in writing, within ten days after the
decision of the utility official is published". Days after publication.
**A choice:** the tenth day counts. -/
def appealTimely (daysAfterPublication : Nat) : Bool := daysAfterPublication ≤ 10

example : appealTimely 10 = true ∧ appealTimely 11 = false := by decide

/-- What a line or easement under a building serves. -/
inductive Utility where
  | sanitarySewer | stormSewer | waterMain | electricConduit
  deriving DecidableEq, Repr

/-- § 10-35: the official "is empowered to issue a permit to maintain" where a
building "has been constructed upon or across any sanitary sewer, storm sewer,
water main or easement granted for the purpose of constructing and maintaining such
utilities" (not, as § 10-32 does, electric line conduits) without a § 10-32 permit
"through inadvertence, mistake or ignorance", and "a permit would have been granted
in the initial instance". The last two are findings, taken as inputs. -/
def mayIssueMaintainPermit (across : List Utility)
    (builtWithoutPermit innocent wouldHaveGranted : Bool) : Bool :=
  across.any (· != .electricConduit) && builtWithoutPermit && innocent && wouldHaveGranted

/-- An electric-conduit easement alone is outside § 10-35. -/
example : mayIssueMaintainPermit [.electricConduit] true true true = false ∧
    mayIssueMaintainPermit [.electricConduit, .waterMain] true true true = true := by decide

/-- § 10-35: a knowing builder cannot get a permit to maintain, whatever the
merits. -/
theorem knowing_builder_cannot_maintain (u : List Utility) (w : Bool) :
    mayIssueMaintainPermit u true false w = false := by
  simp [mayIssueMaintainPermit]

/-- § 10-35 gives "the same right to appeal" as § 10-34, so the same ten days. -/
def maintainAppealTimely : Nat → Bool := appealTimely

/-- What occasioned damage to a building. -/
inductive DamageCause where
  /-- "the granting of permission to build or construct the same" -/
  | grantOfPermission
  /-- "the supervision, operation and maintenance" of a sewer, water main or
  electric line conduit -/
  | utilityOperation
  /-- any other of "the risks incident to such construction" (which risks are
  incident is a judgment) -/
  | incidentRisk
  | other
  deriving DecidableEq, Repr

/-- § 10-36: one who builds over the § 10-32 sewers, mains or lines "assumes all of
the risks incident to such construction, and the city shall never be liable for any
damage occasioned to any such building ... by reason of" either of the first two
causes, "Regardless of whether a permit has been issued". Whether § 10-36 bars the
city's liability; `false` leaves it to other law. -/
def cityLiabilityBarred (cause : DamageCause) (builtOverLine _permitIssued : Bool) : Bool :=
  builtOverLine && cause != .other

/-- A city truck backing into the building is neither a cause § 10-36 names nor a
risk of building over a line. -/
example : cityLiabilityBarred .other true false = false ∧
    cityLiabilityBarred .incidentRisk true false = true ∧
    cityLiabilityBarred .utilityOperation true false = true ∧
    cityLiabilityBarred .utilityOperation false false = false := by decide

/-- § 10-37: what the owner bears when the city tunnels or excavates under the
building: the damage to the building, and the city's "added cost", as the
utility official determines it, in cents. -/
def ownerBears (damageToBuilding cityAddedCost : Cents) : Cents := damageToBuilding + cityAddedCost

/-- A permit does not shift the cost: §§ 10-36, 10-37 apply "regardless of
whether a permit has been issued". -/
theorem permit_does_not_shift_risk (p : Bool) (d c : Cents) :
    cityLiabilityBarred .utilityOperation true p = true ∧ ownerBears d c = d + c := ⟨rfl, rfl⟩

/-! ### Questions for case law -/

namespace CaseLaw

def graceDisplacesGeneral : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 10-6, 10-7 and 1-6(a): is a continuing violation an \
    offense on each day from its start (§ 1-6(a)) or only on each day after five days' \
    notice (§§ 10-6, 10-7)?"
  assumed := "The specific rule governs: only days after the five days' notice count \
    (`offensesAfterNotice`); the general count is kept as `offensesGeneral`."

def solelyMeansOneKind : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 10-3(a): does a permit 'solely for' waived work include \
    a permit that combines two waived kinds (e.g., demolition and like-kind repair)?"
  assumed := "Both readings are modelled (`declarationRequired`, \
    `declarationRequiredLoose`); neither is taken as the law."

theorem graceDisplacesGeneral_settled : Settled graceDisplacesGeneral := sorry
theorem solelyMeansOneKind_settled : Settled solelyMeansOneKind := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch10General
