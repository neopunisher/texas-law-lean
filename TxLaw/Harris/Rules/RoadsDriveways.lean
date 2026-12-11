import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 41, Subchapter 41C: driveways and culverts in county rights-of-way

The *Regulations of Harris County, Texas, for the Construction of Driveways and
Culvert in County Easements and Rights-of-Way* (Order of 9-27-2005), §§ 1–10,
written from the text in `data/derived/harris/text.jsonl`:

1. **Types** – kinds of work, street types, land uses, dates.
2. **The text, clause by clause** – the order's effective and implementation
   dates; the § 2 definitions; the § 3 permit requirement, application data,
   width, island, spacing and culvert rules, the permit term and the refund
   rules, and the exemptions; the § 4 inspection sequence; the § 5 remedies and
   contempt notice; the § 6 appeal deadlines; § 7 records; § 8 effective date;
   § 10 fees (a parameter).
3. **Statements and proofs**.

**Units.** Lengths in feet unless a name says inches; days are whole days;
dates are `Nat` written `yyyymmdd` (so `2005_09_27`), which order correctly.
Money in cents.

The four detail drawings that follow § 10 in the code (wheel chair ramp
details; driveways on 4 x 12 monolithic curbed streets, residential; sidewalks
and driveways on curbed streets, residential; driveway on curbed concrete or
asphalt streets, commercial) are only links to PDFs and are not in the data;
§ 3 incorporates "Harris County Engineering Department Drawings" by reference,
modelled here as an opaque `meetsDrawings` flag.

Findings stated as theorems: § 3 refers to "Section 3D", which the published
§ 3 does not have (`section3D_missing`); § 3 says permit fees "shall not be
refundable" in one sentence and lets inspection fees be refunded in the next
(`refund_sentences_conflict`); the island clause's "or no closer than six feet"
read literally forbids every island on a ditch street that is *not* too close
(`island_double_negative`); § 5(c)'s removal order does not reach unpermitted
*repair* or sidewalks, though § 5(a) does (`removal_order_narrower`); and the
sidewalk-repair exemption's cut-off (November 1, 2005) is two weeks before the
implementation date (November 15, 2005) (`sidewalk_cutoff_before_implementation`).

Not modelled: the content of the Engineering Department drawings, what counts
as "hazardous to traffic safety", and the Texas Architectural Barriers Act
(Gov't Code ch. 469) ramp standards. This is a reading aid, not legal or
engineering advice.
-/

namespace TxLaw.Harris.Rules.RoadsDriveways

open TxLaw.Rules

/-! ## 1. Types -/

/-- What is built (§ 3 first paragraph). -/
inductive Work where
  | driveway | sidewalk | culvert
  deriving DecidableEq, Repr

/-- The street a driveway connects to. -/
inductive Street where
  /-- Concrete curb and gutter. -/
  | curbGutter
  /-- Roadside ditches (asphalt or other roadway without curbs). -/
  | ditch
  deriving DecidableEq, Repr

/-- Land use served (§ 3, culvert length table and width limits). -/
inductive LandUse where
  | singleFamily | agricultural | commercial | other
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### The order (Subchapter 41C heading) -/

/-- Subchapter 41C heading, the adopting order: "adopted effective September
27, 2005, with a November 15, 2005 implementation date". -/
def orderEffective : Nat := 2005_09_27
/-- Subchapter 41C heading: implementation date. -/
def orderImplementation : Nat := 2005_11_15

/-- § 8: "These revised Regulations shall become effective upon adoption by
Commissioners Court." The order was adopted on September 27, 2005. -/
def adoptionDate : Nat := 2005_09_27
/-- § 8: effective date = adoption date. -/
def sec8Effective : Nat := adoptionDate

/-! ### § 2 Definitions -/

/-- § 2 "County or public easements or rights-of-way": land interest acquired,
claimed or maintained by Harris County "for road and road drainage". -/
def isCountyRightOfWay (countyInterest forRoadOrDrainage : Bool) : Bool :=
  countyInterest && forRoadOrDrainage

/-- § 2 "Start of Construction": grading, excavation, removal of concrete curb,
or setting of culvert pipe on a county right-of-way. -/
inductive Activity where
  | grading | excavation | curbRemoval | settingCulvertPipe | other
  deriving DecidableEq, Repr

/-- § 2: does this activity on the right-of-way start construction? -/
def startsConstruction : Activity → Bool
  | .other => false
  | _ => true

/-- § 2 "Culvert": "a hollow structure of concrete". -/
def isCulvert (hollow concrete forDrainage : Bool) : Bool := hollow && concrete && forDrainage

/-! ### § 3 General provisions: the permit requirement -/

/-- § 3 opening and ¶ "Permits ... must be obtained from the County Engineer
prior to the start of construction. Permits are not required for": repairs of
driveways on curb-and-gutter streets built before May 10, 1988; work on
culverts on roads not on the County's Road and Bridge Units and Sections Log;
repair of sidewalks built before November 1, 2005. -/
structure Job where
  work : Work
  /-- New construction or replacement (`false`) versus repair (`true`). -/
  repair : Bool := false
  street : Street := .curbGutter
  /-- Date the existing item was built, `yyyymmdd`. -/
  builtOn : Nat := 0
  /-- The road is on the County's Road and Bridge Units and Sections Log. -/
  onCountyLog : Bool := true
  deriving DecidableEq, Repr

/-- § 3: the three exemptions from the permit requirement. -/
def exempt (j : Job) : Bool :=
  (j.work == .driveway && j.repair && j.street == .curbGutter && j.builtOn < 1988_05_10) ||
  (j.work == .culvert && !j.onCountyLog) ||
  (j.work == .sidewalk && j.repair && j.builtOn < 2005_11_01)

/-- § 3: a permit from the County Engineer is required before construction,
replacement (and repair not exempted) of a driveway, sidewalk or culvert on a
county right-of-way. -/
def permitRequired (onCountyRow : Bool) (j : Job) : Bool := onCountyRow && !exempt j

/-- § 3: applications are made to the County Engineer. -/
inductive Official where
  | countyEngineer | commissionersCourt | countyAttorney | precinctSuperintendent
  deriving DecidableEq, Repr

/-- § 3: who receives permit applications. -/
def applicationsTo : Official := .countyEngineer

/-! ### § 3: driveway application data -/

/-- What the County Engineer determines on a driveway application (§ 3, the
driveway list). Widths in feet. -/
structure DrivewayApp where
  street : Street
  use : LandUse
  /-- Driveway width (ft). -/
  width : Nat
  /-- Width including return radii (ft), for the island rule. -/
  widthWithReturns : Nat := 0
  /-- Proposed island width (ft), if any. -/
  island : Option Nat := none
  /-- The island lies inside the curb line (curb-and-gutter street). -/
  islandInsideCurb : Bool := false
  /-- Distance from the island to the edge of pavement (ditch street, ft). -/
  islandToPavement : Nat := 0
  /-- The street is a residential street. -/
  residentialStreet : Bool := false
  /-- On a corner lot, the driveway lies in a public street curb radius. -/
  inCurbRadius : Bool := false
  /-- Distance to the nearest other driveway on the same property (ft), if any. -/
  separation : Option Nat := none
  /-- Location of physical and man-made objects in the driveway area provided. -/
  objectsLocated : Bool := true
  /-- Design meets the Engineering Department Drawings (curb streets) or at least
  their geometric requirements (ditch culverts). Incorporated by reference. -/
  meetsDrawings : Bool := true
  /-- Location hazardous to traffic safety and no special design supplied. -/
  hazardousWithoutSpecialDesign : Bool := false
  deriving DecidableEq, Repr

/-- § 3: "the maximum width of a driveway serving a single family dwelling or
an agricultural property and connected to a County street or road with roadside
ditches shall not exceed 36 feet"; "the maximum width of a commercial driveway
over a roadside ditch shall not exceed 96 feet". No width limit is stated for
curb-and-gutter streets (left to the drawings) or for "other" uses on ditches. -/
def maxWidth : Street → LandUse → Option Nat
  | .ditch, .singleFamily | .ditch, .agricultural => some 36
  | .ditch, .commercial => some 96
  | _, _ => none

/-- § 3: the width check. -/
def widthOk (a : DrivewayApp) : Bool :=
  match maxWidth a.street a.use with
  | some m => a.width ≤ m
  | none => true

/-- § 3: an island in a commercial driveway on a curb and gutter street has "a
maximum width of two times the total width of the driveway, including the return
radii, divided by eight", i.e. a quarter of that width. -/
def islandMax (widthWithReturns : Nat) : Nat := 2 * widthWithReturns / 8

/-- § 3, the island sentences. "No island shall be placed inside the curb line
on a concrete curb and gutter street or no closer than six feet to the edge of
pavement on a street with roadside ditches" is read as intended: no island
*closer* than six feet. "No island shall be allowed within the right-of-way of
a residential street." -/
def islandOk (a : DrivewayApp) : Bool :=
  match a.island with
  | none => true
  | some w =>
    !a.residentialStreet &&
    match a.street with
    | .curbGutter => !a.islandInsideCurb && (a.use != .commercial || w ≤ islandMax a.widthWithReturns)
    | .ditch => 6 ≤ a.islandToPavement

/-- The island clause read word for word: on a ditch street an island may not
be placed "no closer than six feet", i.e. it is barred when it is six feet or
more from the pavement. -/
def islandDitchLiteral (toPavement : Nat) : Bool := !(6 ≤ toPavement)

/-- § 3: driveways on the same property "shall be separated by a minimum of 20 feet". -/
def separationOk (a : DrivewayApp) : Bool :=
  match a.separation with
  | none => true
  | some d => 20 ≤ d

/-- § 3, the whole driveway list. -/
def drivewayApproved (a : DrivewayApp) : Bool :=
  a.objectsLocated && a.meetsDrawings && widthOk a && islandOk a && !a.inCurbRadius &&
    !a.hazardousWithoutSpecialDesign && separationOk a

/-- § 3: a sidewalk on a corner lot needs a wheel chair ramp (Texas Architectural
Barriers Act, now Gov't Code ch. 469) unless one is already in place. -/
def rampRequired (sidewalk cornerLot rampInPlace : Bool) : Bool :=
  sidewalk && cornerLot && !rampInPlace

/-! ### § 3: culverts -/

/-- § 3 culvert type: "All culverts shall be constructed of reinforced concrete.
All pre-cast conduits or pipe shall be new, tongue and grove (bell ended pipe
shall not be used), reinforced Class III pipe." Used pipe only for residential
use and only after the Precinct Superintendent and County Engineer find it
equivalent to new. -/
structure Pipe where
  reinforcedConcrete : Bool
  isNew : Bool
  tongueAndGroove : Bool
  bellEnded : Bool
  classIII : Bool
  deriving DecidableEq, Repr

/-- § 3: the pipe rule, with the used-pipe exception. -/
def pipeOk (p : Pipe) (residential inspectedEquivalent : Bool) : Bool :=
  p.reinforcedConcrete && p.tongueAndGroove && !p.bellEnded && p.classIII &&
    (p.isNew || (residential && inspectedEquivalent))

/-- § 3 culvert length table, in feet: single family — driveway 16 to 40 (a
walkway at least one joint of pipe); all other driveways 16 to 100; new street
crossings set by the County Engineer (a parameter here). -/
inductive CulvertUse where
  | sfWalkway | sfDriveway | otherDriveway | streetCrossing
  deriving DecidableEq, Repr

/-- § 3 length check. `joint` is the length of one joint of pipe (ft);
`engineerLength` the length the County Engineer sets for a street crossing. -/
def lengthOk (u : CulvertUse) (len joint engineerLength : Nat) : Bool :=
  match u with
  | .sfWalkway => joint ≤ len
  | .sfDriveway => 16 ≤ len && len ≤ 40
  | .otherDriveway => 16 ≤ len && len ≤ 100
  | .streetCrossing => len == engineerLength

/-- § 3: "Inlets shall be spaced 50 feet or in the mid-point of any culvert
over 50 feet in length." Read as: a culvert over 50 feet needs inlets. -/
def inletsRequired (len : Nat) : Bool := 50 < len

/-- § 3: bedding and backfill with cement stabilized sand from six inches below
the culvert to one foot below the subgrade; temporary, agricultural and single
family culverts exempt. -/
def stabilizedSandRequired (temporary agricultural singleFamily : Bool) : Bool :=
  !(temporary || agricultural || singleFamily)

/-- § 3: "The minimum culvert diameter shall be 18 inches." -/
def minDiameterIn : Nat := 18

/-- § 3, County Engineer's determination: diameter and conformity. -/
def culvertApproved (diamIn : Nat) (conformsOtherwise : Bool) : Bool :=
  minDiameterIn ≤ diamIn && conformsOtherwise

/-- § 3: a driveway application's culvert "conforms to Section 3D of these
Regulations". The published § 3 has no subsection lettered D; the culvert rules
are in the "only a culvert" list. -/
def section3Subsections : List String := []

/-! ### § 3: permit term and refunds -/

/-- § 3: construction to commence within six months and be completed within
nine months from the date of the permit. Months counted from issue. -/
def withinTerm (monthsToStart monthsToFinish : Nat) : Bool :=
  monthsToStart ≤ 6 && monthsToFinish ≤ 9

/-- Fee kinds collected for a permit. -/
inductive Fee where
  | permit | inspection
  deriving DecidableEq, Repr

/-- § 3 first refund sentence: "fees collected for said permits shall not be
refundable" — every fee. -/
def refundableBySentence1 (_f : Fee) (_writtenRequest _courtApproval : Bool) : Bool := false

/-- § 3 second and third sentences: "Inspection fees may only be refunded upon
written request by the permittee and after approval by Commissioners Court.
Permit fees are not refundable." -/
def refundableBySentence2 (f : Fee) (writtenRequest courtApproval : Bool) : Bool :=
  f == .inspection && writtenRequest && courtApproval

/-- § 3: permits require conformance with the regulations and the drawings. -/
def permitConditions : List String :=
  ["conform to these Regulations", "conform to Engineering Department Drawings"]

/-- § 3: the County Engineer promulgates the forms. -/
def formsBy : Official := .countyEngineer

/-! ### § 4 Construction and inspection -/

/-- § 4 inspection points. -/
inductive Step where
  | gradeStakesProvided | culvertSet | gradeInspection | backfilled
  | backfillInspection | drivewayStarted
  | rebarPlaced | rebarInspection | concretePlaced | concreteInspection
  deriving DecidableEq, Repr

/-- `a` must happen before `b` in the list. -/
def before (s : List Step) (a b : Step) : Bool :=
  match s.idxOf? a, s.idxOf? b with
  | some i, some j => i < j
  | _, _ => true

/-- § 4 culvert procedure: not set until grade stakes are provided; not
backfilled until inspected for elevation and grade; inspected again after the
cement stabilized backfill and before driveway construction. -/
def culvertSequenceOk (s : List Step) : Bool :=
  s.contains .gradeStakesProvided && before s .gradeStakesProvided .culvertSet &&
  s.contains .gradeInspection && before s .culvertSet .gradeInspection &&
    before s .gradeInspection .backfilled &&
  s.contains .backfillInspection && before s .backfilled .backfillInspection &&
    before s .backfillInspection .drivewayStarted

/-- § 4: curb-and-gutter driveways are inspected after reinforcing steel and
before concrete, and again after concrete. -/
def curbDrivewaySequenceOk (s : List Step) : Bool :=
  s.contains .rebarInspection && before s .rebarPlaced .rebarInspection &&
    before s .rebarInspection .concretePlaced &&
  s.contains .concreteInspection && before s .concretePlaced .concreteInspection

/-- § 4: what is inspected, by work and street. Asphalt (ditch) driveways are
inspected once after placement of materials; special-design driveways for
conformance with drawings; sidewalks after concrete (thickness, location,
slope, obstructions, Architectural Barriers Act). -/
def inspectionsRequired : Work → Street → Bool → Nat
  | .driveway, .curbGutter, _ => 2
  | .driveway, .ditch, special => if special then 2 else 1
  | .sidewalk, _, _ => 1
  | .culvert, _, _ => 2

/-! ### § 5 Enforcement -/

/-- Facts of a violation (§ 5). -/
structure Violation where
  work : Work
  repair : Bool
  noPermit : Bool
  /-- Work done other than as the permit specifies. -/
  offPermit : Bool
  deriving DecidableEq, Repr

/-- § 5: remedies are open only after the County Engineer is unable to obtain
compliance within a reasonable time and reports to Commissioners Court. -/
def remediesOpen (complianceFailed reported : Bool) : Bool := complianceFailed && reported

/-- § 5(a)–(b): Commissioners Court may direct the County Attorney to sue to
enjoin construction or repair without a permit or off-permit, any work kind. -/
def injunctionAvailable (v : Violation) : Bool := v.noPermit || v.offPermit

/-- § 5(c): the court may order the landowner to remove or repair "the
driveway or culvert" at the landowner's expense if the person constructs
(not repairs) without a permit, or constructs or repairs off-permit a driveway
or culvert. -/
def removalOrderAvailable (v : Violation) : Bool :=
  (v.noPermit && !v.repair) ||
  (v.offPermit && (v.work == .driveway || v.work == .culvert))

/-- § 5: the editor's bracket on Loc. Gov't Code § 81.023 — contempt fine of at
most $25.00 (in cents) or 24 hours' imprisonment. -/
def contemptMaxFineCents : Nat := 25_00
/-- Hours of contempt imprisonment, at most. -/
def contemptMaxHours : Nat := 24

/-- § 5: permittees must certify compliance to Commissioners Court; violating
the certification is contempt. -/
def contempt (certified violatedPermit : Bool) : Bool := certified && violatedPermit

/-- § 5: the person "shall be given 10 days notice of said contempt proceeding
by certified or registered mail, return receipt requested". -/
def contemptNoticeOk (daysNotice : Nat) (certifiedOrRegistered returnReceipt : Bool) : Bool :=
  10 ≤ daysNotice && certifiedOrRegistered && returnReceipt

/-! ### § 6 Exceptions (appeals) -/

/-- § 6: appeal in writing to the County Engineer "within 10 days of the
denial", after good and sufficient cause is shown. -/
def appealTimely (daysAfterDenial : Nat) (inWriting : Bool) : Bool :=
  inWriting && daysAfterDenial ≤ 10

/-- § 6: the County Engineer reduces findings to writing and submits them to
Commissioners Court within 15 days of receipt; the applicant gets a copy and
may appear. -/
def engineerDeadline (receivedDay : Nat) : Nat := receivedDay + 15

/-! ### § 7 Records; § 10 Fees -/

/-- § 7: applications and permit file copies are kept by the County Engineer
"as part of the permanent records of his office" — never discarded. -/
def mayDiscard (_yearsKept : Nat) : Bool := false

/-- § 10: fees "in accordance with the fee schedule adopted by Commissioners
Court". The schedule is not in the text: a parameter, amounts in cents. -/
structure FeeSchedule where
  permitFee : Work → Nat
  inspectionFee : Work → Nat

/-- § 10: what a permit costs under a schedule. -/
def feeDue (s : FeeSchedule) (w : Work) : Nat := s.permitFee w + s.inspectionFee w

/-! ## 3. Statements and proofs -/

/-- The county provisions this block encodes. -/
def countyCites : List (Nat × String) :=
  [(41, "Subchapter_41C_-_Regulations_For_The_Construction_Off_Driveways_And/Or_Culverts_On_County_Easements_And_Rights-Of-Way"),
   (41, "Sec_2_Definitions_In_These_Driveway_Regulations"),
   (41, "Sec_3_General_Provisions"),
   (41, "Sec_4_Construction_And_Inspection"),
   (41, "Sec_5_Enforcement"),
   (41, "Sec_6_Exceptions"),
   (41, "Sec_7_Records"),
   (41, "Sec_8_Effective_Date"),
   (41, "Sec_10_Fees,_Driveways_And_Culverts")]

#guard countyCitesExist countyCites

/-- State law the text points to. -/
def cites : List (Code × String) := [(.LG, "81.023"), (.GV, "469.001")]

#guard citesExist cites

/-- § 8 and the adopting order agree: effective on adoption, September 27, 2005. -/
theorem effective_dates_agree : sec8Effective = orderEffective := rfl

/-- **Sidewalk cut-off two weeks before implementation.** A sidewalk built on
November 5, 2005 — after the order took effect but before its implementation
date — needs a permit to be repaired, while one built on October 31 does not. -/
theorem sidewalk_cutoff_before_implementation :
    2005_11_01 < orderImplementation ∧
    permitRequired true { work := .sidewalk, repair := true, builtOn := 2005_11_05 } = true ∧
    permitRequired true { work := .sidewalk, repair := true, builtOn := 2005_10_31 } = false := by
  decide

/-- Driveway repairs on ditch streets are never exempt, whatever their age:
the 1988 exemption is for curb-and-gutter streets only. -/
theorem ditch_repairs_need_permit (d : Nat) :
    permitRequired true { work := .driveway, repair := true, street := .ditch, builtOn := d } = true := by
  simp [permitRequired, exempt]

/-- **"Section 3D" does not exist.** § 3 requires culverts to conform to
"Section 3D of these Regulations"; § 3 as published has no lettered
subsections. -/
theorem section3D_missing : "3D" ∉ section3Subsections := by decide

/-- **The refund sentences of § 3 conflict.** With a written request and court
approval, the second rule refunds an inspection fee that the first sentence
("fees collected for said permits shall not be refundable") forbids. -/
theorem refund_sentences_conflict :
    refundableBySentence1 .inspection true true = false ∧
    refundableBySentence2 .inspection true true = true := by decide

/-- Both readings agree that permit fees are never refunded. -/
theorem permit_fee_never_refunded (w c : Bool) :
    refundableBySentence1 .permit w c = false ∧ refundableBySentence2 .permit w c = false := by
  simp [refundableBySentence1, refundableBySentence2]

/-- **The island double negative.** Read word for word, the ditch-street clause
bars an island six feet or more from the pavement and allows one closer; the
intended reading is the reverse. The two never agree. -/
theorem island_double_negative (d : Nat) :
    islandDitchLiteral d =
      !(islandOk { street := .ditch, use := .commercial, width := 40, island := some 4, islandToPavement := d }) := by
  simp [islandDitchLiteral, islandOk]

/-- The island maximum is a quarter of the width with returns: 2 × w / 8. -/
theorem islandMax_quarter (w : Nat) : islandMax w = w / 4 := by
  unfold islandMax; omega

/-- Single family and agricultural driveways on ditch streets are never wider
than 36 ft, and commercial ones never wider than 96 ft. -/
theorem width_caps (a : DrivewayApp) (h : drivewayApproved a = true) (hs : a.street = .ditch) :
    (a.use = .singleFamily → a.width ≤ 36) ∧ (a.use = .commercial → a.width ≤ 96) := by
  have hw : widthOk a = true := by
    simp only [drivewayApproved, Bool.and_eq_true] at h; exact h.1.1.1.1.2
  simp only [widthOk, hs] at hw
  constructor <;> intro hu <;> simp [hu, maxWidth] at hw <;> omega

/-- A single family driveway culvert is never longer than any other driveway
culvert may be (40 ≤ 100), and the minimums are the same 16 feet. -/
theorem sf_culvert_within_other (len j e : Nat) (h : lengthOk .sfDriveway len j e = true) :
    lengthOk .otherDriveway len j e = true := by
  simp [lengthOk] at *; omega

/-- A 50-foot culvert needs no inlet; a 51-foot one does. -/
example : inletsRequired 50 = false ∧ inletsRequired 51 = true := by decide

/-- Bell-ended pipe never passes, new or used. -/
theorem bell_end_fails (p : Pipe) (r i : Bool) (h : p.bellEnded = true) : pipeOk p r i = false := by
  simp [pipeOk, h]

/-- Used pipe is never allowed for non-residential use. -/
theorem used_pipe_residential_only (p : Pipe) (i : Bool) (h : p.isNew = false) :
    pipeOk p false i = false := by
  simp [pipeOk, h]

/-- **§ 5(c) is narrower than § 5(a).** Unpermitted repair of a culvert can be
enjoined but is not a ground for a removal order; nor is an unpermitted
sidewalk repair. -/
theorem removal_order_narrower :
    injunctionAvailable { work := .culvert, repair := true, noPermit := true, offPermit := false } = true ∧
    removalOrderAvailable { work := .culvert, repair := true, noPermit := true, offPermit := false } = false ∧
    injunctionAvailable { work := .sidewalk, repair := false, noPermit := false, offPermit := true } = true ∧
    removalOrderAvailable { work := .sidewalk, repair := false, noPermit := false, offPermit := true } = false := by
  decide

/-- Every removal-order case is also an injunction case. -/
theorem removal_implies_injunction (v : Violation) (h : removalOrderAvailable v = true) :
    injunctionAvailable v = true := by
  cases v with
  | mk w r n o => cases n <;> cases o <;> simp_all [removalOrderAvailable, injunctionAvailable]

/-- The culvert procedure: a valid sequence, and one that backfills before the
grade inspection fails. -/
example : culvertSequenceOk [.gradeStakesProvided, .culvertSet, .gradeInspection, .backfilled,
    .backfillInspection, .drivewayStarted] = true := by decide
example : culvertSequenceOk [.gradeStakesProvided, .culvertSet, .backfilled, .gradeInspection,
    .backfillInspection, .drivewayStarted] = false := by decide

/-- § 6: the County Engineer's findings are due at most 25 days after the denial
when the appeal is filed on the last day. -/
theorem appeal_timeline (d : Nat) (h : appealTimely d true = true) : engineerDeadline d ≤ 25 := by
  simp [appealTimely, engineerDeadline] at *; omega

/-- § 10: under any fee schedule the total is the permit fee plus the inspection fee. -/
theorem fee_split (s : FeeSchedule) (w : Work) : s.permitFee w ≤ feeDue s w := by
  simp [feeDue]

/-! ### Worked cases -/

-- A 36 ft single family driveway on a ditch street with a 25 ft neighbour: approved.
example : drivewayApproved { street := .ditch, use := .singleFamily, width := 36, separation := some 25 } = true := by
  decide
-- 37 ft fails; 19 ft separation fails.
example : drivewayApproved { street := .ditch, use := .singleFamily, width := 37 } = false ∧
    drivewayApproved { street := .ditch, use := .singleFamily, width := 30, separation := some 19 } = false := by
  decide
-- Commercial curb driveway, 48 ft with returns: island up to 12 ft.
example :
    islandOk { street := .curbGutter, use := .commercial, width := 40, widthWithReturns := 48, island := some 12 } = true ∧
    islandOk { street := .curbGutter, use := .commercial, width := 40, widthWithReturns := 48, island := some 13 } = false := by
  decide
-- An 18 in culvert passes, 15 in does not.
example : culvertApproved 18 true = true ∧ culvertApproved 15 true = false := by decide
-- Contempt notice: nine days is short.
example : contemptNoticeOk 9 true true = false ∧ contemptNoticeOk 10 true true = true := by decide

end TxLaw.Harris.Rules.RoadsDriveways
