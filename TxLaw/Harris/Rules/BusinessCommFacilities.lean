import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 28, Subchapter 28B: communication facility structures

The county's regulations of communication facility structures (towers,
antennas, cell enhancers; Order of 1-12-2010), adopted under Local Government
Code ch. 240, subch. E: who is covered (§§ 1.02, 2, 4.02), what an application
holds (§ 4.03), when the County Engineer must grant a permit (§ 5.01), the
variance test and sign (§ 4.04), posting (§ 5.02), the $50 fee (§ 8.01) and
enforcement (§ 6.01). Written from `data/derived/harris/text.jsonl` in the
three passes of `TxLaw.Rules.Theft`: types, the text clause by clause,
statements and proofs.

Distances and heights in feet, sign sizes in inches, money in cents, days as
plain `Nat`.

Findings stated rather than settled silently:
* § 4.01 is headed "Permit Required", but its text is a verbatim copy of
  § 3.02 (the County Engineer's responsibility for decisions); no sentence
  anywhere in the subchapter actually requires a permit. § 6.01 punishes a
  person who "violates these Regulations", so building without a permit is an
  offense only if a duty to hold one is read into the heading
  (`no_permit_duty_in_text`, `s4_01_duplicates_s3_02`).
* § 5.01 tells the Engineer when he "shall grant" a permit, but says nothing
  about structures within the setback: the text never says such a permit is
  denied, and the only route stated for one is a § 4.04 variance
  (`setback_silent`).
* § 4.04's list numbers jump from unnumbered (1)–(2) to "(3)" and "(4)", and
  (4) speaks of a variance "under this ," with the referent missing.
* § 4.02 mixes "a.", "b." and "(c)"; the three exceptions copy LG § 240.082(b).
* The setback in § 5.01 is the greater of 300 feet and the structure's height,
  as LG § 240.084 allows (`setback_at_least_300`, `tall_tower_setback_is_height`).
* § 6.01(b) makes a violation a Class C misdemeanor by pointing to LG
  § 240.087; that statute reaches only an order that "defines the violation as
  an offense", which § 6.01(a) does.

Not modelled: the content of the County Engineer's forms (§ 7.01) and of the
other County and Flood Control District reviews § 5.01 requires (inputs here).
A reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BusinessCommFacilities

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- What a communication facility structure is, § 2 (three kinds). -/
inductive StructureKind where
  /-- Antenna support structures, whip or panel antennas, microwave dishes,
  receive-only satellite dishes. -/
  | antennaSupport
  /-- Cell enhancers and related wireless transmission equipment. -/
  | cellEnhancer
  /-- A monopole, steel lattice or other communication tower. -/
  | tower
  deriving DecidableEq, Repr

/-- The facts §§ 1.02, 2 and 4.02 ask about a project. -/
structure Project where
  /-- In Harris County outside any city and outside 2,500 feet of the Houston
  Ship Channel centerline (§ 2, "Unincorporated Area"). -/
  inCity : Bool := false
  shipChannelFeet : Nat := 10000
  kind : StructureKind := .tower
  /-- § 4.02(a): colocation on an existing facility or structure. -/
  colocation : Bool := false
  /-- § 4.02(a): height increase in feet. -/
  heightIncrease : Nat := 0
  /-- § 4.02(b): built to replace an existing structure. -/
  replacement : Bool := false
  /-- § 4.02(b)(1): distance from the existing structure, feet. -/
  replacementDistance : Nat := 0
  /-- § 4.02(b)(2): no higher than, and for the same purpose as, the old one. -/
  noHigherSamePurpose : Bool := true
  /-- § 4.02(b)(3): days after the replacement began operating that the old one
  was removed (`none`: not yet removed). -/
  oldRemovedDay : Option Nat := none
  /-- § 4.02(c): in a residential area, used by an amateur radio operator
  exclusively for amateur radio or public safety. -/
  amateurRadio : Bool := false
  deriving DecidableEq, Repr

/-- A § 2 residential subdivision test. -/
structure Subdivision where
  platRecorded : Bool
  /-- lots in the subdivision -/
  lots : Nat
  /-- lots deed-restricted to residential use -/
  restrictedLots : Nat
  /-- lots with existing residential structures -/
  builtLots : Nat
  deriving DecidableEq, Repr

/-- What § 4.03 requires in an application. -/
structure Application where
  feePaid : Bool
  onPrescribedForm : Bool
  /-- (1) statement of proposed construction with a start date -/
  constructionStatement : Bool
  /-- (2) copies of any necessary FCC or FAA permits -/
  federalPermits : Bool
  /-- (3) surveyor's plat with the distance to the nearest residential subdivision -/
  surveyedPlat : Bool
  /-- (4) phone number and address of the entity responsible for construction -/
  contact : Bool
  deriving DecidableEq, Repr

/-- The § 4.04 variance facts. -/
structure Variance where
  /-- (1) literal application causes practical difficulty or unnecessary hardship -/
  hardship : Bool
  /-- (2)(i) substantial justice -/
  substantialJustice : Bool
  /-- (2)(ii) not contrary to the public interest -/
  publicInterest : Bool
  /-- (2)(iii) in accordance with the spirit of the Regulation -/
  spirit : Bool
  deriving DecidableEq, Repr

/-- The § 4.04(4) sign. -/
structure Sign where
  widthIn : Nat
  heightIn : Nat
  letteringIn : Nat
  english : Bool
  spanish : Bool
  /-- states the intended structure, the applicant's name and business address,
  and that a variance is being requested of Commissioners Court -/
  contentComplete : Bool
  /-- "placed in a location on the property most visible by the public" -/
  mostVisible : Bool
  /-- photograph and location drawing accompany the request -/
  photoAndDrawing : Bool
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 1.01: "may be amended at any time by a majority vote of Commissioners
Court" (five members: the County Judge and four Commissioners; read as a
majority of those voting). -/
def amendmentPasses (yes no : Nat) : Bool := no < yes

/-- § 2, "Unincorporated Area": not in a city and not within 2,500 feet of the
Houston Ship Channel centerline. -/
def unincorporated (p : Project) : Bool := !p.inCity && 2500 < p.shipChannelFeet

/-- § 2, "Residential subdivision": recorded plat, a majority of lots
deed-restricted to residential use, at least five lots with houses. -/
def Subdivision.residential (s : Subdivision) : Bool :=
  s.platRecorded && s.lots < 2 * s.restrictedLots && 5 ≤ s.builtLots

/-- § 4.02(a). -/
def exceptA (p : Project) : Bool := p.colocation && p.heightIncrease ≤ 10

/-- § 4.02(b): replacement within 50 feet, no higher, same purpose, old one
removed "not later than the 14th day" after the new one begins operating. -/
def exceptB (p : Project) : Bool :=
  p.replacement && p.replacementDistance ≤ 50 && p.noHigherSamePurpose &&
    match p.oldRemovedDay with
    | some d => d ≤ 14
    | none => false

/-- § 4.02(c). -/
def exceptC (p : Project) : Bool := p.amateurRadio

/-- §§ 1.02 and 4.02: do the Regulations apply to this project? -/
def applies (p : Project) : Bool :=
  unincorporated p && !exceptA p && !exceptB p && !exceptC p

/-- § 4.03: a complete application. -/
def Application.complete (a : Application) : Bool :=
  a.feePaid && a.onPrescribedForm && a.constructionStatement && a.federalPermits &&
    a.surveyedPlat && a.contact

/-- § 5.01: the setback, "300 feet, or the height of the structure, whichever
is greater". -/
def setback (heightFt : Nat) : Nat := max 300 heightFt

/-- § 5.01: the County Engineer "shall grant the Permit" when the application
is complete and the fee paid, the other County and Flood Control District
reviews are met (an input: those regulations are outside this subchapter),
and the structure is not within the setback of a residential subdivision.
`distanceFt` is to the nearest residential subdivision. -/
def mustGrant (a : Application) (otherReviewsMet : Bool) (heightFt distanceFt : Nat) : Bool :=
  a.complete && otherReviewsMet && setback heightFt < distanceFt

/-- § 4.04: Commissioners Court "may allow" a variance if all four findings
are made. -/
def mayGrantVariance (v : Variance) : Bool :=
  v.hardship && v.substantialJustice && v.publicInterest && v.spirit

/-- § 4.04(4): at least 24 by 36 inches (either orientation), letters at
least two inches, English and Spanish, full content, most visible location,
with a photograph and drawing. -/
def Sign.complies (s : Sign) : Bool :=
  ((24 ≤ s.widthIn && 36 ≤ s.heightIn) || (36 ≤ s.widthIn && 24 ≤ s.heightIn)) &&
    2 ≤ s.letteringIn && s.english && s.spanish && s.contentComplete && s.mostVisible &&
    s.photoAndDrawing

/-- § 4.04: a variance request may be made only after the sign is posted. -/
def mayRequestVariance (s : Sign) : Bool := s.complies

/-- § 4.04(3): Commissioners Court "may impose any reasonable conditions";
modelled as: a variance granted with conditions binds only if each is
reasonable (an input). -/
def conditionsValid (reasonable : List Bool) : Bool := reasonable.all id

/-- § 5.02: posted "on the site in a manner visible to the public". -/
def postingComplies (onSite visibleToPublic : Bool) : Bool := onSite && visibleToPublic

/-- § 8.01: "The fee for an application ... is $50.00." -/
def applicationFee : Nat := 50_00

/-- Who decides what, §§ 3.01, 3.02 and (by its copied text) 4.01. -/
inductive Official where
  | countyEngineer | commissionersCourt
  deriving DecidableEq, Repr

/-- The decisions the subchapter allocates. -/
inductive Decision where
  | administration | issuePermit | enforcement | records | forms | variance | amendment
  deriving DecidableEq, Repr

/-- §§ 3.01, 3.02, 4.01, 7.01: the County Engineer administers, issues,
enforces, keeps records and promulgates forms (and may enlist other county
officials); §§ 4.04, 1.01: Commissioners Court grants variances and amends. -/
def decides : Decision → Official
  | .variance | .amendment => .commissionersCourt
  | _ => .countyEngineer

/-- The duties the text of the subchapter actually states for a builder:
apply with fee and contents (§ 4.03, conditional on applying), post the
permit (§ 5.02), post the sign before a variance (§ 4.04(4)). No sentence
says "a permit is required". -/
inductive Duty where
  | applicationContents | postPermit | varianceSign
  deriving DecidableEq, Repr

/-- The duties stated, by provision. `4.01` states none of its own. -/
def dutiesStatedIn : String → List Duty
  | "4.03" => [.applicationContents]
  | "5.02" => [.postPermit]
  | "4.04" => [.varianceSign]
  | _ => []

/-- § 6.01(a)–(b): a violation is an offense, a Class C misdemeanor under LG
§ 240.087 (and any amended statutory punishment applies). -/
def offenseGrade : Grade := .classC

/-- § 6.01(c): the county attorney may sue in district court to enjoin a
violation or threatened violation. -/
def injunctionAvailable (violationOrThreat : Bool) : Bool := violationOrThreat

/-- § 1.03: a permit is not a determination of compliance with other
regulations or statutes; § 6.01(d): other remedies are not limited. -/
def permitShowsOtherCompliance (_permit : Bool) : Bool := false

/-! ## 3. Statements and proofs -/

/-- The setback is never less than 300 feet. -/
theorem setback_at_least_300 (h : Nat) : 300 ≤ setback h := Nat.le_max_left _ _

/-- For a tower taller than 300 feet, the setback is its height. -/
theorem tall_tower_setback_is_height (h : Nat) (hh : 300 ≤ h) : setback h = h := by
  simp [setback]; omega

/-- § 5.01 never obliges the Engineer to grant a permit for a structure within
the setback; nothing obliges him to deny it either (`setback_silent`): the
"shall grant" rule simply does not speak. -/
theorem setback_silent (a : Application) (r : Bool) (h d : Nat) (hd : d ≤ setback h) :
    mustGrant a r h d = false := by
  simp [mustGrant]; intros; omega

/-- A complete application with the reviews met and a site beyond the setback
must be granted. -/
theorem must_grant_far (a : Application) (h d : Nat) (ha : a.complete = true)
    (hd : setback h < d) : mustGrant a true h d = true := by
  simp [mustGrant, ha, hd]

/-- § 4.01 states no duty: the subchapter's text nowhere requires a permit
(`no_permit_duty_in_text`). -/
theorem no_permit_duty_in_text : dutiesStatedIn "4.01" = [] := rfl

/-- § 4.01's text gives the same allocation as § 3.02: every administrative
decision to the County Engineer (`s4_01_duplicates_s3_02`). -/
theorem s4_01_duplicates_s3_02 :
    decides .administration = .countyEngineer ∧ decides .issuePermit = .countyEngineer ∧
    decides .variance = .commissionersCourt := ⟨rfl, rfl, rfl⟩

/-- Inside a city the Regulations never apply. -/
theorem city_exempt (p : Project) (h : p.inCity = true) : applies p = false := by
  simp [applies, unincorporated, h]

/-- Colocation adding exactly 10 feet is excepted; 11 feet is not. -/
theorem colocation_ten_feet :
    exceptA { colocation := true, heightIncrease := 10 } = true ∧
    exceptA { colocation := true, heightIncrease := 11 } = false := by decide

/-- A replacement whose old tower is still standing is not (yet) excepted:
the exception turns on a removal that happens after construction. -/
theorem replacement_needs_removal :
    exceptB { replacement := true, replacementDistance := 40 } = false ∧
    exceptB { replacement := true, replacementDistance := 40, oldRemovedDay := some 14 } = true := by
  decide

/-- Four houses never make a residential subdivision. -/
theorem four_houses_not_subdivision (s : Subdivision) (h : s.builtLots = 4) :
    s.residential = false := by
  simp [Subdivision.residential, h]

/-- "The majority of the lots" is strict: exactly half is not enough. -/
theorem half_restricted_not_majority : (Subdivision.residential ⟨true, 10, 5, 6⟩) = false := by decide

/-- A variance needs all four findings: hardship alone is not enough. -/
theorem hardship_alone_insufficient : mayGrantVariance ⟨true, false, true, true⟩ = false := rfl

/-- A 24 by 36 inch sign in English only cannot support a variance request. -/
theorem english_only_sign : mayRequestVariance ⟨24, 36, 2, true, false, true, true, true⟩ = false := rfl

/-- The criminal penalty is a Class C misdemeanor: a fine of at most $500. -/
theorem class_c_fine : maxFine offenseGrade = 500 := rfl

/-- A permit never establishes compliance with other law (§ 1.03). -/
theorem permit_not_compliance : permitShowsOtherCompliance true = false := rfl

/-- Amendment by majority: 3–2 passes, 2–2 does not. -/
theorem amendment_votes : amendmentPasses 3 2 = true ∧ amendmentPasses 2 2 = false := by decide

-- A 400-foot tower 350 feet from a subdivision is within the setback.
example : setback 400 = 400 ∧ ¬ (setback 400 < 350) := by decide
-- The fee is $50.
example : applicationFee = 5000 := rfl
-- A complete project 3,000 feet from the Ship Channel, outside any city, is covered.
example : applies { shipChannelFeet := 3000 } = true := by decide
-- An amateur radio antenna is not.
example : applies { amateurRadio := true } = false := by decide

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(28, "1.01_Authority"),
   (28, "1.02_Area_Covered"),
   (28, "1.03_Purpose"),
   (28, "Sec_2_Definitions_Concerning_Communications_Facilities"),
   (28, "3.01_Administration,_Communications_Facilities"),
   (28, "3.02_Responsibilities,_Other_Officials"),
   (28, "4.01_Permit_Required,_Communications_Facilities"),
   (28, "4.02_Exceptions,_Communications_Facilities"),
   (28, "4.03_Application,_Communications_Facilities"),
   (28, "4.04_Request_For_Variance,_Communications_Facilities"),
   (28, "5.01_Issuance_Of_Permits,_Communications_Facilities"),
   (28, "5.02_Posting_Of_Permits,_Communications_Facilities"),
   (28, "6.01_Enforcement,_Communications_Facilities"),
   (28, "7.01_Forms"),
   (28, "8.01_Fees")]

#guard countyCitesExist countyCites

/-- State sections the regulations rest on or cite. -/
def cites : List (Code × String) :=
  [(.LG, "240.082"), (.LG, "240.084"), (.LG, "240.086"), (.LG, "240.087"), (.LG, "240.088")]

#guard citesExist cites

end TxLaw.Harris.Rules.BusinessCommFacilities
