import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 40, Articles V–VII: excavation in the public
# way, hauling earth materials, and inspection permits for subsurface structures

Written from the printed code (Supplement No. 92), §§ 40-121 to 40-199. Written out:
what an excavation is (§ 40-121); the excavation offenses, the emergency defense
and the 24-hour rule (§§ 40-122, 40-139); the per-day penalty (§ 40-124); the
rule-making notice periods (§ 40-128); who applies, and the emergency statement
(§§ 40-136, 40-137); when a permit lapses (§§ 40-138(d), 40-141, 40-147(b)); the
warranty and its repair deadlines (§§ 40-140, 40-159, 40-160); the business-plan
calendar and the five-year moratorium on new streets (§§ 40-144, 40-145);
defaults and debarment (§ 40-146); insurance (§ 40-147); extensions (§ 40-148);
hydrants, crossings, steel plates, damage, as-built drawings (§§ 40-156 to 40-158,
40-162, 40-163); the earth-hauling permit, its display, term, suspension, appeal
and fine (§§ 40-168 to 40-181); and the inspection permit for basements, vaults and
tunnels under the street, with its notice periods and insurance (§§ 40-193 to 40-199).

What the text leaves open, each stated as a theorem:

* **A two-year warranty with a one-year repair clause.** § 40-160 makes each
  permittee warrant an excavation "for a period of two years after final
  completion", and § 40-140 says the same; but the notice-and-repair procedure
  runs only "Whenever within the one year period" a repair is needed. A defect
  found in the second year is under warranty with no stated way to compel the
  repair (`second_year_defect_has_no_procedure`). Read with § 40-140, "the one
  year period" is likely a leftover from an earlier one-year warranty; the
  warranty itself still binds (enforceable as a contract term, and § 40-146(a)
  bars new permits to one in breach of it).
* **§ 40-163 is live and repealed.** An editor's note printed in § 40-169 says
  Ord. No. 2006-595 "repealed Division 4, §§ 40-163—40-167"; yet § 40-163
  (as-built drawings) is printed with text in Division 3 (`sec_40_163_printed`).
  The likely reading is that the note's range should begin at § 40-164; the
  as-built rule is written out here as live.
* **An emergency permit can come days late.** The emergency excavator applies
  "within 24 hours after the initiation" or, if city offices are closed, within
  24 hours after they "are first opened". Begun at 6 p.m. Friday before a Monday
  holiday, the application is due at 8 a.m. Wednesday, 110 hours after the
  digging began (`emergency_weekend_window`). Not a gap, but the defense of
  § 40-122(e) covers the whole of that time.
* **Thirty days' suspension, or revocation.** An earth-hauling permit may be
  suspended "for any period of time not to exceed 30 days or" revoked (§ 40-181);
  after a revocation upheld by council, no new permit for six months; after a
  revocation not appealed, the text sets no waiting period (`unappealed_revocation_no_bar`).

Choices, each marked "**A choice:**" where made: "within N days" includes day N.
Years and months are calendar years and months (§ 1-2), counted by Core's
`plusYears` and `plusMonths`.

For pipelines permitted under Article IX, § 40-234(j) displaces the § 40-147
insurance rules and makes §§ 40-143 and 40-145 inapplicable (the `pipeline`
arguments).

Not modelled: the contents of applications and permits beyond the rules above
(§§ 40-136(b), 40-138(c), 40-195); cumulative effect of other laws (§ 40-123);
no private rights (§ 40-125); hearings (§ 40-126); inspections (§ 40-161); fee
schedules (§§ 40-149, 40-178, 40-192); the council's findings and intent
(§§ 40-192, 40-198). Judgment standards ("emergency", "good cause", "diligently
prosecute", "dangerous or hazardous") are Bool inputs. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch40Excavation

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- § 40-136(b)(8) defers to Local Government Code § 283.057 for indemnity by
certificated telecommunications providers; the city enforces under § 54.001. -/
def cites : List (Code × String) := [(.LG, "283.057"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["40-121", "40-122", "40-124", "40-127", "40-128", "40-136", "40-137", "40-138",
   "40-139", "40-140", "40-141", "40-142", "40-143", "40-144", "40-145", "40-146",
   "40-147", "40-148", "40-156", "40-157", "40-158", "40-159", "40-160", "40-162",
   "40-163", "40-168", "40-169", "40-170", "40-177", "40-180", "40-181", "40-193",
   "40-194", "40-196", "40-197", "40-199", "40-234"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! § 1-6(a), at most $500 an offense where no other penalty is provided, each
day a separate offense: Common's `generalMaxFine`. -/

/-! ## 1. Article V: excavation in the public way -/

/-- § 40-121 "Excavation": an activity that "cuts, penetrates, or bores under any
portion of the public way that has been improved with a paved surface"; not a
"transportation improvement", and not work "within already existing structures
... provided that any access ... is obtained through manholes" without cutting. -/
structure DigFacts where
  cutsPavedPublicWay : Bool
  transportationImprovement : Bool := false
  withinExistingViaManhole : Bool := false
  deriving Repr

def isExcavation (d : DigFacts) : Bool :=
  d.cutsPavedPublicWay && !d.transportationImprovement && !d.withinExistingViaManhole

/-- § 40-139(2): the hour by which an emergency excavator must apply. Hours are
counted from a common origin; `nextOpening` is the first hour city offices open
at or after the start (equal to `start` if they are open). -/
def emergencyDeadline (start nextOpening : Nat) (officesOpen : Bool) : Nat :=
  if officesOpen then start + 24 else nextOpening + 24

/-- § 40-122(e): "an affirmative defense to prosecution under subsections (a)
and (c)" that the excavation began in an emergency, with the § 40-139 phone
notice and a timely application. -/
def emergencyDefense (emergency phoned : Bool) (applied deadline : Nat) : Bool :=
  emergency && phoned && applied ≤ deadline

/-- § 40-122: the four offenses. -/
inductive DigOffense where
  /-- (a) excavating without a permit -/
  | noPermit
  /-- (b) violating a term of the permit -/
  | permitTerm
  /-- (c) failing to exhibit the permit on request (§ 40-142) -/
  | notExhibited
  /-- (d) failing to restore the public way -/
  | notRestored
  deriving DecidableEq, Repr

/-- § 40-122(e): the defense reaches (a) and (c) only. -/
def defenseReaches : DigOffense → Bool
  | .noPermit | .notExhibited => true
  | _ => false

def digGuilty (o : DigOffense) (defense : Bool) : Bool := !(defenseReaches o && defense)

/-- § 40-122(c): "In any prosecution under this article, it shall be presumed that
there is no permit if the permit is not properly exhibited." A presumption, not
a conclusive finding. -/
def presumedNoPermit (properlyExhibited : Bool) : Bool := !properlyExhibited

example : presumedNoPermit false = true ∧ presumedNoPermit true = false := by decide

/-- § 40-124: "Each and every day that any violation continues shall constitute a
separate offense", punished under § 1-6. -/
def digMaxFine (days : Nat) : Cents := generalMaxFine days

/-- § 40-127: the city engineer may waive insurance and like requirements only
for excavations made by the city. -/
def insuranceWaivable (byCity : Bool) : Bool := byCity

/-- § 40-128(a)–(b): the committee hearing is "not less than ten days following
the publication", and affected persons have "a ten-day period" to comment. -/
def rulesHearingOk (publicationDay hearingDay : Nat) : Bool := publicationDay + 10 ≤ hearingDay

/-- § 40-136(a): the owner applies, and the contractor "shall join with the owner"
if the owner's own personnel will not dig. -/
def applicantsOk (ownerApplied ownPersonnel contractorJoined : Bool) : Bool :=
  ownerApplied && (ownPersonnel || contractorJoined)

/-- § 40-136(c), § 40-137(c): an emergency application adds a written statement,
and may begin without drawings. -/
def drawingsNeededBeforeStart (emergency : Bool) : Bool := !emergency

/-- § 40-138(d): a permit "shall no longer be valid" upon a material change: of
scope or method so the drawings no longer depict the work, or extending beyond
the permit's area. -/
def permitStillValid (materialChange outsideArea : Bool) : Bool := !materialChange && !outsideArea

/-- § 40-160: warranty "for a period of two years after final completion";
§ 40-140(2): "for two years". -/
def underWarranty (completion day : Day) : Bool := completion ≤ day && day ≤ plusYears completion 2

/-- § 40-160: the notice-and-repair procedure "Whenever within the one year period". -/
def repairProcedureApplies (completion day : Day) : Bool :=
  completion ≤ day && day ≤ plusYears completion 1

/-- § 40-160: repairs due "within five days after service of the notice"; then
the city repairs, and the permittee pays "within 30 days following receipt". -/
def cityMayRepair (servedDay today : Nat) (repaired : Bool) : Bool :=
  !repaired && servedDay + 5 < today

def costPaymentTimely (receiptDay payDay : Nat) : Bool := payDay ≤ receiptDay + 30

/-- § 40-159(b): the city may take over a stalled excavation after "five days'
written notice and opportunity to cure", unless a hazard calls for less. -/
def cityMayTakeOver (noticeDay today : Nat) (cured hazardShortNotice : Bool) : Bool :=
  !cured && (hazardShortNotice || noticeDay + 5 ≤ today)

/-- § 40-141(c): a permit "shall become void if the excavation is not commenced
within 60 days from the date of its issuance", unless extended. -/
def permitVoid (issueDay today : Nat) (commenced extended : Bool) : Bool :=
  !commenced && !extended && issueDay + 60 < today

/-- § 40-141(a)–(b): personal and site-bound. -/
def permitCovers (sameHolder sameLocation : Bool) : Bool := sameHolder && sameLocation

/-- § 40-142(a): at the site "at all times", shown "immediately on demand";
(b) notices posted with name, telephone and permit number. -/
def siteRecordOk (permitOnSite exhibited noticePosted : Bool) : Bool :=
  permitOnSite && exhibited && noticePosted

/-- § 40-143: a permittee instructed to move a facility "in order to accommodate
the construction, repair, or relocation of city infrastructure facilities" must,
"and failure to do so shall be unlawful". Not for an Article IX pipeline
(§ 40-234(j)). -/
def relocationOffense (instructed forCityInfrastructure moved : Bool) (pipeline : Bool := false) :
    Bool :=
  !pipeline && instructed && forCityInfrastructure && !moved

#guard relocationOffense true true false
#guard !relocationOffense true false false
#guard !relocationOffense true true false (pipeline := true)

/-- § 40-144(a): "On or before June 1 of each year", a plan for "the five-year
period commencing on July 1 of that year". -/
def businessPlanTimely (year : Nat) (filed : Day) : Bool := filed ≤ date year 6 1

/-- The years a plan filed in year `y` covers: 1 July `y` to 30 June `y + 5`. -/
def planYears (y : Nat) : Nat × Nat := (y, y + 5)

/-- § 40-145(a): no permit for a way "constructed, reconstructed, repaved, or
resurfaced in the preceding period of five years", save by (b) variance for
repairs, emergencies, or service with no other reasonable means. Measured "from
the date of acceptance". Not for an Article IX pipeline (§ 40-234(j)). -/
def newStreetBars (accepted application : Day) (variance : Bool) (pipeline : Bool := false) : Bool :=
  !pipeline && application < plusYears accepted 5 && !variance

/-- § 40-146: no permit to one in default under a prior permit or warranty, nor
to one debarred for unpermitted digging. -/
def mayGetPermit (inDefault debarred : Bool) : Bool := !inDefault && !debarred

/-- § 40-147(a): "not less than $150,000.00 for property damage, per occurrence,
and of not less than $150,000.00, per person, and $500,000.00, per occurrence,
for bodily injury or death"; ten days' notice of cancellation. -/
structure Insurance where
  propertyPerOccurrence : Cents
  injuryPerPerson : Cents
  injuryPerOccurrence : Cents
  cancellationNoticeDays : Nat
  deriving Repr

/-- Whether § 40-147(a) is satisfied or stands aside: for an Article IX pipeline,
§ 40-234(j) says § 40-234's insurance provisions "shall pre-empt" it (those are
(p), `Ch40PipelinesPaving.pipelineInsuranceOk`). -/
def insuranceOk (i : Insurance) (pipeline : Bool := false) : Bool :=
  pipeline ||
    (dollars 150_000 ≤ i.propertyPerOccurrence && dollars 150_000 ≤ i.injuryPerPerson &&
      dollars 500_000 ≤ i.injuryPerOccurrence && 10 ≤ i.cancellationNoticeDays)

/-- § 40-147(b): lapsed coverage makes the permit invalid; no work while proof
is not on file. Pre-empted for an Article IX pipeline (§ 40-234(j)). -/
def mayWork (coverageMaintained proofOnFile : Bool) (pipeline : Bool := false) : Bool :=
  pipeline || (coverageMaintained && proofOnFile)

#guard mayWork false false (pipeline := true)

/-- § 40-148: an extension only "For good cause not relating to any fault of the permittee". -/
def extensionGrantable (goodCause permitteeFault : Bool) : Bool := goodCause && !permitteeFault

/-- §§ 40-156 to 40-158, 40-162: duties at the site. -/
structure SiteFacts where
  /-- § 40-156 obstructs a hydrant or water valve -/
  blocksHydrant : Bool := false
  /-- § 40-157 safe crossing and traffic control provided -/
  trafficControl : Bool := true
  /-- § 40-158 a steel plate: permitted, marked with the owner's name, and days
  past the time the permit allows -/
  plate : Bool := false
  platePermitted : Bool := true
  plateMarked : Bool := true
  plateDaysOver : Nat := 0
  /-- § 40-162 damaged another's facility, and notified -/
  damagedFacility : Bool := false
  notifiedDamage : Bool := true
  deriving Repr

def siteViolation (s : SiteFacts) : Bool :=
  s.blocksHydrant || !s.trafficControl ||
    (s.plate && (!s.platePermitted || !s.plateMarked || 0 < s.plateDaysOver)) ||
    (s.damagedFacility && !s.notifiedDamage)

/-- § 40-163: as-built drawings, or a written statement that the work matched the
permit drawings. -/
def asBuiltOk (drawingsFiled matchedAndSaidSo : Bool) : Bool := drawingsFiled || matchedAndSaidSo

/-! ## 2. Article VI: transporting earth materials -/

/-- § 40-168: "Earth materials shall mean dirt, sand, gravel, shell, clay, and any
other materials of a similar nature." -/
inductive Load where
  | dirt | sand | gravel | shell | clay | similar | other
  deriving DecidableEq, Repr

def isEarth : Load → Bool
  | .other => false
  | _ => true

/-- § 40-177: the vehicle's owner holds a permit, "only one permit ... regardless
of the number of vehicles"; § 40-169: the owner's name and permit number shown
"on each side". Both reach only a vehicle hauling earth materials "on the public
streets and alleys of the city". -/
def haulingLawful (load : Load) (onPublicStreets ownerPermit nameAndNumberBothSides : Bool) : Bool :=
  !isEarth load || !onPublicStreets || (ownerPermit && nameAndNumberBothSides)

/-- Permits an owner of `n` vehicles needs. -/
def permitsNeeded (vehicles : Nat) : Nat := if vehicles = 0 then 0 else 1

/-- § 40-180: "valid for one year from the date of issuance". -/
def haulingPermitValid (issued day : Day) : Bool := issued ≤ day && day < plusYears issued 1

/-- § 40-181(a): suspension "not to exceed 30 days" or revocation. -/
inductive Sanction where
  | suspension (days : Nat) | revocation
  deriving DecidableEq, Repr

/-- § 40-181(a): either sanction only "upon the finding pursuant to a public
hearing conducted by the director that the permittee or any of his agents or
employees has failed to comply with applicable state laws on transportation of
loose materials", after prior notice of the hearing. -/
def sanctionOk (looseMaterialsViolation hearingAfterNotice : Bool) (s : Sanction) : Bool :=
  looseMaterialsViolation && hearingAfterNotice &&
    match s with
    | .suspension d => d ≤ 30
    | .revocation => true

#guard !sanctionOk false true .revocation
#guard !sanctionOk true false .revocation

/-- § 40-181(b): appeal "within ten days after he receives notice"; after council
upholds a revocation, no permit "until six months have passed". -/
def haulingAppealTimely (receivedDay appealDay : Nat) : Bool := appealDay ≤ receivedDay + 10

def newPermitBarred (revoked today : Day) (upheldByCouncil : Bool) : Bool :=
  upheldByCouncil && today < plusMonths revoked 6

/-- § 40-170: "not less than $50.00 nor more than $500.00 for each offense", and
each day a separate offense. -/
def haulingFineRange (days : Nat) : Cents × Cents := (perDay (dollars 50) days, perDay (dollars 500) days)

/-! ## 3. Article VII: inspection permits for subsurface structures -/

/-- § 40-194(a)–(b): an owner or lessee of abutting land with, or wanting, a
structure in the subsurface of the right-of-way needs an inspection permit;
§ 40-193: "permittee" includes the holder's agents. -/
def inspectionPermitRequired (abutting subsurfaceStructure : Bool) : Bool :=
  abutting && subsurfaceStructure

/-- § 40-196(5): "public liability insurance ... not less than $200,000.00 and
insurance for property damage ... not less than $100,000.00". -/
def subsurfaceInsuranceOk (liability property : Cents) : Bool :=
  dollars 200_000 ≤ liability && dollars 100_000 ≤ property

/-- § 40-196(4): replaced sidewalks and streets "maintained in a good and useable
condition for one year"; the city may act if work is not begun "within 30 days
after receiving written notice". -/
def cityMayReplace (noticeDay today : Nat) (proceeding : Bool) : Bool :=
  !proceeding && noticeDay + 30 < today

/-- § 40-197(1)–(2): either side may end the use "upon 180 days written notice". -/
def takingEffective (noticeDay today : Nat) : Bool := noticeDay + 180 ≤ today

/-- § 40-197(2): the fee is recalculated "on the basis of the new cubic footage". -/
def inspectionFee (ratePerCubicFoot : Cents) (cubicFeet : Nat) : Cents := ratePerCubicFoot * cubicFeet

/-- § 40-197(3): restoration "within 90 days after such termination", or the
city does it at the permittee's cost. -/
def cityMayRestore (terminationDay today : Nat) (restored : Bool) : Bool :=
  !restored && terminationDay + 90 < today

/-- § 40-197(9): cancellation "upon 20 days written notice", unless by then the
breach has ceased or is being remedied diligently. -/
def mayCancel (noticeDay today : Nat) (ceased remedying : Bool) : Bool :=
  noticeDay + 20 ≤ today && !ceased && !remedying

/-- § 40-197(8): a transfer takes effect only after both the notice and the
transferee's written assumption. -/
def transferEffective (noticeGiven assumptionFiled : Bool) : Bool := noticeGiven && assumptionFiled

/-- § 40-194(d), § 40-199: refusing an inspection is prosecutable; each day a
separate offense under § 1-6. -/
def subsurfaceMaxFine (days : Nat) : Cents := generalMaxFine days

/-! ## 4. Statements and proofs -/

/-- A cut in a paved street is an excavation; work reached through a manhole is not. -/
example : isExcavation ⟨true, false, false⟩ = true ∧ isExcavation ⟨true, false, true⟩ = false := by
  decide

/-- § 40-139: with offices open, 24 hours. -/
example : emergencyDeadline 100 100 true = 124 := by decide

/-- § 40-139(2): an emergency at 6 p.m. Friday (hour 18) before a Monday holiday;
offices open at 8 a.m. Tuesday (hour 4·24 + 8 = 104). The application is due at
hour 128, 110 hours after the digging began. -/
theorem emergency_weekend_window :
    emergencyDeadline 18 104 false = 128 ∧ emergencyDeadline 18 104 false - 18 = 110 := by decide

/-- § 40-122(e): the emergency defense does not excuse failing to restore the way. -/
theorem defense_does_not_reach_restoration :
    digGuilty .noPermit true = false ∧ digGuilty .notRestored true = true := by decide

/-- § 40-128: a hearing ten days after publication is in time; nine is early. -/
example : rulesHearingOk 1 11 = true ∧ rulesHearingOk 1 10 = false := by decide

/-- § 40-160 against itself: a defect on day 500 after completion is under the
two-year warranty, but outside the one-year repair procedure. -/
theorem second_year_defect_has_no_procedure :
    underWarranty (date 2027 1 1) ((date 2027 1 1).plus 500) = true ∧
    repairProcedureApplies (date 2027 1 1) ((date 2027 1 1).plus 500) = false := by decide

/-- Every day in the procedure's year is under warranty: the gap is only the second year. -/
theorem procedure_within_warranty (c d : Day) (h : repairProcedureApplies c d = true) :
    underWarranty c d = true := by
  simp only [repairProcedureApplies, underWarranty, Bool.and_eq_true, decide_eq_true_eq] at *
  have m : plusYears c 1 ≤ plusYears c 2 := plusYears_mono (by decide) (Nat.le_refl c.n)
  exact ⟨h.1, Nat.le_trans h.2 m⟩

/-- § 40-160: served on day 10, repairs undone on day 16 may be made by the city. -/
example : cityMayRepair 10 15 false = false ∧ cityMayRepair 10 16 false = true := by decide

/-- § 40-141(c): void on day 61 without a start. -/
example : permitVoid 0 60 false false = false ∧ permitVoid 0 61 false false = true := by decide

/-- § 40-144: a plan filed in 2026 covers mid-2026 to mid-2031. -/
example : planYears 2026 = (2026, 2031) := by decide

/-- § 40-145: within five calendar years of acceptance no permit issues without
a variance; an Article IX pipeline is outside the section. -/
example : newStreetBars (date 2027 1 1) (date 2031 12 31) false = true ∧
    newStreetBars (date 2027 1 1) (date 2032 1 1) false = false ∧
    newStreetBars (date 2027 1 1) (date 2027 1 11) true = false ∧
    newStreetBars (date 2027 1 1) (date 2029 1 1) false (pipeline := true) = false := by decide

/-- § 40-160, § 40-180: calendar years, across 29 February 2028. -/
example : underWarranty (date 2027 3 1) (date 2029 3 1) = true ∧
    repairProcedureApplies (date 2027 3 1) (date 2028 3 1) = true ∧
    haulingPermitValid (date 2027 3 1) (date 2028 2 29) = true ∧
    haulingPermitValid (date 2027 3 1) (date 2028 3 1) = false := by decide

/-- § 40-147: the per-occurrence injury limit is above the per-person limit. -/
example : insuranceOk ⟨dollars 150_000, dollars 150_000, dollars 500_000, 10⟩ = true := by decide
example : insuranceOk ⟨dollars 150_000, dollars 150_000, dollars 499_999, 10⟩ = false := by decide

/-- § 40-158: a marked, permitted plate left one day too long is a violation. -/
example : siteViolation { plate := true, plateDaysOver := 1 } = true := by decide
example : siteViolation { plate := true } = false := by decide

set_option maxRecDepth 100000 in
/-- § 40-163 is printed in the Code data with text, though a note in § 40-169
lists it among the repealed §§ 40-163–40-167; §§ 40-164 to 40-167 are not
printed. Its history line cites Ord. No. 06-595, § 16, the same ordinance whose
§ 19 the note says repealed it, which supports reading the note's range as
beginning at § 40-164. -/
theorem sec_40_163_printed :
    (TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == "40-163") = true ∧
    (TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == "40-164") = false ∧
    houstonCites.contains "40-163" = true := by decide

/-- § 40-177: one permit covers a fleet. -/
example : permitsNeeded 40 = 1 ∧ permitsNeeded 1 = 1 := by decide

/-- § 40-169: a dump truck of sand without its number on both sides is unlawful;
a truck of furniture is not under this article. -/
example : haulingLawful .sand true true false = false ∧
    haulingLawful .other true false false = true ∧
    haulingLawful .dirt false false false = true := by decide

/-- § 40-170: three days unmarked: $150 to $1,500. -/
example : haulingFineRange 3 = (dollars 150, dollars 1_500) := by decide

/-- § 40-170's range sits within § 1-6's ceiling. -/
theorem hauling_within_general (d : Nat) : (haulingFineRange d).2 = generalMaxFine d := rfl

/-- § 40-181: a 31-day suspension is beyond the power given. -/
example : sanctionOk true true (.suspension 30) = true ∧
    sanctionOk true true (.suspension 31) = false := by decide

/-- § 40-181(b): a revocation the holder does not appeal carries no six-month
bar; one the council upholds does. -/
theorem unappealed_revocation_no_bar :
    newPermitBarred (date 2027 3 1) (date 2027 3 31) false = false ∧
    newPermitBarred (date 2027 3 1) (date 2027 3 31) true = true ∧
    newPermitBarred (date 2027 3 1) (date 2027 8 31) true = true ∧
    newPermitBarred (date 2027 3 1) (date 2027 9 1) true = false := by decide

/-- § 40-197: 180 days' notice; § 40-197(3): 90 days to restore. -/
example : takingEffective 0 179 = false ∧ takingEffective 0 180 = true := by decide
example : cityMayRestore 0 90 false = false ∧ cityMayRestore 0 91 false = true := by decide

/-- § 40-197(9): a breach being cured diligently cannot ground cancellation. -/
example : mayCancel 0 25 false true = false ∧ mayCancel 0 25 false false = true := by decide

/-- § 40-197(2): relinquishing half of a 1,000 cubic-foot vault halves the fee. -/
example : inspectionFee 2_00 1_000 = 2 * inspectionFee 2_00 500 := by decide

/-- § 40-196(5): $200,000 and $100,000 are enough. -/
example : subsurfaceInsuranceOk (dollars 200_000) (dollars 100_000) = true ∧
    subsurfaceInsuranceOk (dollars 200_000) (dollars 99_999) = false := by
  decide

/-! ### Questions for case law -/

namespace CaseLaw

def warrantyRepairYear : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 40-160: may the city engineer use the five-day notice and \
    repair procedure for a defect found in the second year of the two-year warranty, \
    given the words 'within the one year period'?"
  assumed := "Both periods are modelled (`underWarranty`, `repairProcedureApplies`); \
    neither is taken as the law."

theorem warrantyRepairYear_settled : Settled warrantyRepairYear := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch40Excavation
