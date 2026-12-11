import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 42, Subchapter 42E: placement of private water wells

The *Rules of Harris County for the Placement of Waterwells* (Order of
5-16-2006), adopted under Texas Local Government Code ch. 240, subch. C.
Written only from the text in `data/derived/harris/text.jsonl` (chapter 42,
Subchapter 42E Secs 1–10), in three passes:

1. **Types** – a proposed well and its site, a notice, the County Engineer's
   decision and acknowledgment.
2. **The text, clause by clause** – Sec 2 (jurisdiction), Sec 4 (construction
   of the rules), Sec 5 (definitions), Sec 6 (notice, 10-business-day review,
   acknowledgment), Sec 7 (exceptions), Sec 8 (prohibition, Class C offense,
   enforcement routes), Sec 9 (contempt).
3. **Statements and proofs**.

**Units.** Distances in whole feet; areas in hundredths of an acre
(`10_00` is 10 acres); deadlines in business days; money in cents; jail in
hours.

**Not modelled:** the TDLR well-construction rules under Occupations Code
chs. 1901–1902 (an input `tdlrOk`); the contamination maps (an input
`inContaminatedArea`); what a "business day" is (the text does not say; days
are counted as given). Sec 1 (enabling authority), Sec 3 (purpose) and
Sec 10 (severability) state no rule. This is a reading aid, not legal advice.

Findings stated as theorems or comments:
* **A disapproval still yields an "acknowledgment".** Sec 6 requires a
  written acknowledgment stating "whether the drilling of the well has been
  approved or disapproved", and Sec 8 makes it an offense to drill "without
  possessing a written acknowledgment" — it drops the statute's "approving
  the drilling of the well" (LGC § 240.047). Read literally, a driller
  holding an acknowledgment of *disapproval* commits no Sec 8 offense,
  though the drilling is still prohibited (`disapproval_ack_escapes_offense`).
* Sec 8 restates LGC § 240.046 as "complies with Subchapter C ... **or**
  these regulations"; the statute says "this subchapter **and** applicable
  rules". The county's "or" is weaker (`or_reading_weaker`).
* Sec 6 says the requirements of "the rules adopted under Subdivision (1)"
  have been satisfied; the county text has no Subdivision (1) (the words are
  copied from LGC § 240.042(b)(2)(C)(i)). Read as the notice requirements of
  Sec 6 itself.
* Sec 6 cites "Section 5E" for the contaminated areas; Sec 5 has no lettered
  parts. The fifth definition (Contaminated Groundwater Plume or Aquifer) is
  meant.
* Sec 6 names "the Texas Commission of Licensing and Regulation"; the agency
  is the Texas Department of Licensing and Regulation (whose commission
  adopts rules). Kept as an input either way.
* Sec 6 says when the County Engineer must *approve* but gives no ground for
  disapproval; the text lets the engineer disapprove a well that meets every
  condition (`disapproval_unrestricted`).
* Sec 7(1)(C) excepts subsidence districts "other than the Harris-Galveston
  Coastal Subsidence District"; LGC § 240.048(1)(C) names the
  "Harris-Galveston Subsidence District". Modelled as the same district.
* A well 10 acres or more is excepted (Sec 7); exactly 10 acres is
  excepted, 9.99 is not (`ten_acres_boundary`).
* Sec 9's contempt punishment is LGC § 81.023's (fine of not more than $25 or
  confinement of not more than 24 hours), far below the $500 Class C fine of
  Sec 8 (`contempt_cap_below_class_c`).
-/

namespace TxLaw.Harris.Rules.BuildingWaterWells

open TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- What a device is used for (Sec 5, "Water well"). -/
inductive WellUse where
  | supply
  /-- "temporary well points for construction" -/
  | constructionWellPoint
  /-- "wells used as part of a groundwater cleanup or monitoring process" -/
  | cleanupOrMonitoring
  deriving DecidableEq, Repr

/-- A subsidence district a well may lie in (Sec 7(1)(C)). -/
inductive Subsidence where
  | none
  | harrisGalveston
  | other
  deriving DecidableEq, Repr

/-- A proposed well and its site. -/
structure Well where
  /-- Extracts water from an underground aquifer (Sec 5). -/
  fromAquifer : Bool := true
  use : WellUse := .supply
  /-- A private well (Sec 2) — as opposed to a public water system. -/
  privateWell : Bool := true
  /-- A public water system permitted under TCEQ rules (Sec 7(2)). -/
  permittedPublicSystem : Bool := false
  /-- In the unincorporated area of Harris County (Sec 2). -/
  unincorporated : Bool := true
  /-- Parcel size in hundredths of an acre. -/
  parcelHundredthsAcre : Nat
  /-- Qualified open-space land, Tax Code § 23.51 (Sec 7(1)(A)(ii)). -/
  openSpace : Bool := false
  /-- Within a groundwater conservation district (Sec 7(1)(B)). -/
  inGCD : Bool := false
  subsidence : Subsidence := .none
  /-- Incident to oil, gas or mineral exploration or production (Sec 7(1)(D)). -/
  mineral : Bool := false
  /-- Would be drilled into or through an aquifer or plume confirmed
  contaminated by TCEQ or EPA (Secs 5, 6). -/
  intoContaminated : Bool := false
  /-- Placement does not violate the TDLR rules under Occ. Code chs. 1901–1902. -/
  tdlrOk : Bool := true
  deriving DecidableEq, Repr

/-- The notice Sec 6 requires. -/
structure Notice where
  /-- Given by "a person desiring to drill" or "the owner of the land". -/
  byDrillerOrOwner : Bool
  /-- Includes the diagram of the proposed location. -/
  diagram : Bool
  /-- Distances (feet) on the diagram to every OSSF within 100 feet; `none`
  for one that is within 100 feet but not shown. -/
  ossfDistancesShown : List (Option Nat)
  /-- In a form acceptable to the County Engineer. -/
  acceptableForm : Bool
  deriving DecidableEq, Repr

inductive Decision where
  | approve | disapprove
  deriving DecidableEq, Repr

/-- Sec 6's written acknowledgment. -/
structure Acknowledgment where
  /-- States the notice requirements have been satisfied. -/
  requirementsSatisfied : Bool
  decision : Decision
  /-- Sent to the person desiring to drill. -/
  toDriller : Bool
  /-- Sent to the landowner. -/
  toOwner : Bool
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Sec 5: definitions -/

/-- Sec 5, "Water well": "any device used for extraction of water from an
underground aquifer to be used for any purpose", less construction well
points and cleanup or monitoring wells. -/
def isWaterWell (w : Well) : Bool := w.fromAquifer && w.use == .supply

/-- Sec 5, "Contaminated Groundwater Plume or Aquifer": confirmed as
contaminated by TCEQ or EPA. Unconfirmed suspicion does not count. -/
def confirmedContaminated (byTCEQ byEPA : Bool) : Bool := byTCEQ || byEPA

/-- Sec 5, "Utility District": an MUD, WCID, FWSD "or other political
subdivision of the State" — so any political subdivision. -/
def isUtilityDistrict (politicalSubdivisionOfState : Bool) : Bool := politicalSubdivisionOfState

/-- Sec 5, "Person": any individual or legal entity of the listed kinds;
modelled as any legal entity. -/
def isPerson (individualOrLegalEntity : Bool) : Bool := individualOrLegalEntity

/-! ### Sec 4: construction -/

/-- Sec 4: the Code Construction Act applies "unless an alternative
instruction, definition, or application is contained herein": a definition
in these Rules wins over the Act's. -/
def meaning {α : Type} (inRules : Option α) (codeConstructionAct : α) : α :=
  inRules.getD codeConstructionAct

/-! ### Sec 2 and Sec 7: scope and exceptions -/

/-- Sec 2: the Rules apply to private water wells in the unincorporated area. -/
def inJurisdiction (w : Well) : Bool := isWaterWell w && w.privateWell && w.unincorporated

/-- Sec 7(1)(A)(i): "10 acres or more in size". -/
def tenAcres : Nat := 10_00

/-- Sec 7(1)(C): a subsidence district *other than* Harris-Galveston. -/
def otherSubsidence : Subsidence → Bool
  | .other => true
  | _ => false

/-- Sec 7: the regulations do not apply. -/
def excepted (w : Well) : Bool :=
  (w.privateWell &&
    ((tenAcres ≤ w.parcelHundredthsAcre || w.openSpace) || w.inGCD ||
      otherSubsidence w.subsidence || w.mineral)) ||
  w.permittedPublicSystem

/-- The Rules govern the well: in jurisdiction and not excepted. -/
def regulated (w : Well) : Bool := inJurisdiction w && !excepted w

/-! ### Sec 6: notice, review, acknowledgment -/

/-- Sec 6(1)(B): the diagram must show distances to OSSFs "within 100 feet". -/
def ossfRadiusFt : Nat := 100

/-- Sec 6(1): a complete notice. -/
def noticeOk (n : Notice) : Bool :=
  n.byDrillerOrOwner && n.diagram && n.acceptableForm && n.ossfDistancesShown.all (·.isSome)

/-- Sec 6(2)(B): decision "not later than the 10th business day after the
date the notice is received". -/
def decisionDeadline : Nat := 10

def decisionTimely (businessDaysAfterReceipt : Nat) : Bool :=
  businessDaysAfterReceipt ≤ decisionDeadline

/-- Sec 6(2)(B)(i): the conditions under which the engineer approves. -/
def approvable (w : Well) : Bool := !w.intoContaminated && w.tdlrOk

/-- Sec 6(2)(B): "approve ... if [conditions]; or disapprove". A decision is
permitted if it is a disapproval, or an approval with the conditions met.
Reading chosen: "approve ... if" also means *only* if (approval of a well
into a confirmed plume is not allowed); the text gives no ground for
disapproval. -/
def decisionPermitted (w : Well) : Decision → Bool
  | .approve => approvable w
  | .disapprove => true

/-- Sec 6(2)(C): a complete acknowledgment goes to both the person desiring
to drill and the landowner and states both things. -/
def ackOk (a : Acknowledgment) : Bool := a.requirementsSatisfied && a.toDriller && a.toOwner

/-! ### Sec 8: prohibition and offense -/

/-- Sec 8, first sentence (LGC § 240.046 as the county restates it): drilling
is lawful only if the placement "complies with Subchapter C ... or these
regulations and applicable rules and has been approved". -/
def mayDrillCounty (compliesSubchC compliesRules approved : Bool) : Bool :=
  (compliesSubchC || compliesRules) && approved

/-- LGC § 240.046 itself: "complies with this subchapter and applicable rules". -/
def mayDrillStatute (compliesSubchC compliesRules approved : Bool) : Bool :=
  compliesSubchC && compliesRules && approved

/-- Sec 8, second sentence: a Class C misdemeanor "to drill a private water
well in the unincorporated area ... without possessing a written
acknowledgment, or a copy". As worded, any acknowledgment will do. -/
def class_C_offense (w : Well) (ack : Option Acknowledgment) : Bool :=
  regulated w && ack.isNone

/-- LGC § 240.047(a)'s offense: no acknowledgment *approving* the drilling. -/
def statuteOffense (w : Well) (ack : Option Acknowledgment) : Bool :=
  regulated w && !(ack.any (·.decision == .approve))

/-- Penal Code § 12.23: a Class C misdemeanor is punished by a fine not to
exceed $500 (cents). -/
def classCFineCap : Nat := 500_00

/-- Sec 8: routes the County Engineer may take. -/
inductive Remedy where
  | prosecution | courtEnforcement | injunction | civilPenalty | contempt
  deriving DecidableEq, Repr

/-- Sec 8 (and Sec 9 for contempt): who pursues each remedy. -/
def pursuedBy : Remedy → String
  | .prosecution => "County Engineer seeks prosecution"
  | .courtEnforcement => "County Engineer, in the appropriate court"
  | .injunction => "County Attorney, on referral by the County Engineer"
  | .civilPenalty => "County Attorney, on referral by the County Engineer"
  | .contempt => "Commissioners Court"

/-! ### Sec 9: contempt -/

/-- Sec 9's limits come from LGC § 81.023 "as amended"; kept as a parameter
because the county text does not state them. -/
structure ContemptCaps where
  /-- Maximum fine, cents. -/
  fineCap : Nat
  /-- Maximum confinement, hours. -/
  confinementHours : Nat
  deriving DecidableEq, Repr

/-- LGC § 81.023 in the corpus: a fine of not more than $25 or confinement of
not more than 24 hours. -/
def lgc81_023 : ContemptCaps := { fineCap := 25_00, confinementHours := 24 }

/-- Sec 9: "Any person found violating these Rules commits contempt"; also a
person authorized by the County Engineer to work on facilities who breaks
the representation to comply. -/
def contempt (violatedRules brokeRepresentation : Bool) : Bool :=
  violatedRules || brokeRepresentation

/-- Sec 9: punishment "by fine or imprisonment" — one or the other, within
the caps. -/
def punishmentOk (c : ContemptCaps) (fine hours : Nat) : Bool :=
  (fine ≤ c.fineCap && hours = 0) || (fine = 0 && hours ≤ c.confinementHours)

/-! ## 3. Statements and proofs -/

def countyCites : List (Nat × String) :=
  [(42, "Sec_2_Jurisdiction_Water_Well_Regulations"),
   (42, "Sec_4_Construction_Of_Water_Well_Regulations"),
   (42, "Sec_5_Definitions,_Water_Well_Regulations"), (42, "Sec_6_Administration"),
   (42, "Sec_7_Exceptions"), (42, "Sec_8_Enforcement"),
   (42, "Sec_9_Contempt_Of_Commissioners_Court")]

#guard countyCitesExist countyCites

/-- The state sections the Rules restate or rely on. -/
def cites : List (Code × String) :=
  [(.LG, "240.042"), (.LG, "240.046"), (.LG, "240.047"), (.LG, "240.048"), (.LG, "81.023"),
   (.PE, "12.23")]

#guard citesExist cites

/-- A one-acre domestic well in unincorporated Harris County. -/
def homeWell : Well := { parcelHundredthsAcre := 1_00 }

theorem homeWell_regulated : regulated homeWell = true := by decide

/-- Construction well points and monitoring wells are outside the Rules. -/
theorem wellpoints_outside (w : Well) (h : w.use ≠ .supply) : regulated w = false := by
  simp [regulated, inJurisdiction, isWaterWell]
  intro _ h'; exact absurd h' (by cases hu : w.use <;> simp_all)

/-- Exactly 10 acres is excepted; 9.99 acres is not. -/
theorem ten_acres_boundary :
    excepted { parcelHundredthsAcre := 10_00 } = true ∧
    excepted { parcelHundredthsAcre := 9_99 } = false := by decide

/-- A well in the Harris-Galveston district (and no other district) is still
regulated; one in another subsidence district is not. -/
theorem harris_galveston_not_excepted :
    regulated { homeWell with subsidence := .harrisGalveston } = true ∧
    regulated { homeWell with subsidence := .other } = false := by decide

/-- A notice that leaves off an OSSF within 100 feet is incomplete. -/
theorem missing_ossf_incomplete :
    noticeOk { byDrillerOrOwner := true, diagram := true, ossfDistancesShown := [some 60, none],
               acceptableForm := true } = false := by decide

/-- Day 10 is on time; day 11 is late. -/
theorem decision_day10 : decisionTimely 10 = true ∧ decisionTimely 11 = false := by decide

/-- Approval of a well into a confirmed plume is not permitted. -/
theorem no_approval_into_plume (w : Well) (h : w.intoContaminated = true) :
    decisionPermitted w .approve = false := by
  simp [decisionPermitted, approvable, h]

/-- **Disapproval is unrestricted.** Even a well meeting every condition may
be disapproved under the text. -/
theorem disapproval_unrestricted (w : Well) : decisionPermitted w .disapprove = true := rfl

/-- **A disapproval acknowledgment escapes Sec 8's offense.** Holding an
acknowledgment that the drilling was *disapproved*, a driller commits no
offense as Sec 8 words it, but does under LGC § 240.047; and drilling is
still not permitted by Sec 8's first sentence. -/
theorem disapproval_ack_escapes_offense :
    let a : Acknowledgment := { requirementsSatisfied := true, decision := .disapprove,
                                toDriller := true, toOwner := true }
    class_C_offense homeWell (some a) = false ∧ statuteOffense homeWell (some a) = true ∧
    mayDrillCounty true true false = false := by decide

/-- With no acknowledgment at all, both versions of the offense apply. -/
theorem no_ack_offense : class_C_offense homeWell none = true ∧ statuteOffense homeWell none = true := by
  decide

/-- The two offense versions agree whenever the acknowledgment approves. -/
theorem offenses_agree_on_approval (w : Well) (a : Acknowledgment) (h : a.decision = .approve) :
    class_C_offense w (some a) = statuteOffense w (some a) := by
  simp [class_C_offense, statuteOffense, h]

/-- An excepted well is never the subject of the offense. -/
theorem excepted_no_offense (w : Well) (h : excepted w = true) (ack : Option Acknowledgment) :
    class_C_offense w ack = false := by
  simp [class_C_offense, regulated, h]

/-- **"Or" is weaker than "and".** Whatever the statute permits, the county's
wording permits; complying with Subchapter C alone satisfies the county
wording but not the statute. -/
theorem or_reading_weaker :
    (∀ a b c : Bool, mayDrillStatute a b c = true → mayDrillCounty a b c = true) ∧
    mayDrillCounty true false true = true ∧ mayDrillStatute true false true = false := by
  decide

/-- Without approval no one may drill, under either wording. -/
theorem approval_required (a b : Bool) :
    mayDrillCounty a b false = false ∧ mayDrillStatute a b false = false := by
  cases a <;> cases b <;> decide

/-- Contempt under LGC § 81.023 is capped well below the Class C fine. -/
theorem contempt_cap_below_class_c : lgc81_023.fineCap * 20 = classCFineCap := by decide

/-- Sec 9 never allows both a fine and confinement for one contempt, for any
caps. -/
theorem not_both (c : ContemptCaps) (f h : Nat) (hf : 0 < f) (hh : 0 < h) :
    punishmentOk c f h = false := by
  simp [punishmentOk]; omega

/-- A Rules definition overrides the Code Construction Act's (Sec 4). -/
theorem rules_definition_wins {α : Type} (a b : α) : meaning (some a) b = a := rfl

/-- Sec 5: suspicion is not confirmation. -/
theorem unconfirmed_not_contaminated : confirmedContaminated false false = false := rfl

/-! ### Worked cases -/

-- A 2-acre lot in a groundwater conservation district: excepted.
example : regulated { parcelHundredthsAcre := 2_00, inGCD := true } = false := by decide
-- Qualified open-space land of 3 acres: excepted.
example : regulated { parcelHundredthsAcre := 3_00, openSpace := true } = false := by decide
-- A permitted public water system: excepted.
example : excepted { parcelHundredthsAcre := 1_00, privateWell := false,
                     permittedPublicSystem := true } = true := by decide
-- A complete notice; approval on business day 7 for a clean site.
example : noticeOk { byDrillerOrOwner := true, diagram := true, ossfDistancesShown := [some 80],
                     acceptableForm := true } = true ∧
    decisionTimely 7 = true ∧ decisionPermitted homeWell .approve = true := by decide
-- Contempt: $25 fine, or 24 hours, but not $26.
example : punishmentOk lgc81_023 25_00 0 = true ∧ punishmentOk lgc81_023 0 24 = true ∧
    punishmentOk lgc81_023 26_00 0 = false := by decide

end TxLaw.Harris.Rules.BuildingWaterWells
