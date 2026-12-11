import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 41, Subchapter 41J: traffic fatality markers

The *Policy for Traffic Fatality Markers* (Order of 12-10-1991), written from
the text in `data/derived/harris/text.jsonl`:

1. **Types** – a request and the facts of the accident.
2. **The text, clause by clause** – the written request and its contents; the
   eligibility criteria; the precinct Commissioner's investigation and the
   Commissioners Court decision; roads of other governmental units; the name
   plate; placement; the 30-day purchase and installation duty; maintenance;
   the alcohol paragraph; supersession of the 1987 policy.
3. **Statements and proofs**.

**Units.** Name plate dimensions in quarter-inches (3¼ in = 13, 6 in = 24);
days.

Findings stated as theorems: an intoxicated pedestrian killed by a drunk
driver meets the eligibility criteria but is barred by the last paragraph
("No fatality marker will be placed ... if the victim was intoxicated")
(`intoxicated_victim_conflict`); and the last paragraph says a marker "will
be placed" when the victim was struck by a drunk driver, while earlier the
Court "will decide whether or not a marker should be placed"
(`placement_mandatory_vs_discretionary`).

Not modelled: the "standard marker of uniform size and shape" (encouraged,
not required, and no dimensions given). The state-law reference ("Harris
County Road Law Section 1-B") is not cited here. This is a reading aid, not
legal advice.
-/

namespace TxLaw.Harris.Rules.RoadsFatalityMarkers

open TxLaw.Rules

/-! ## 1. Types -/

/-- The written request (to the Commissioner of the precinct where the
fatality occurred). -/
structure Request where
  inWriting : Bool
  toPrecinctCommissioner : Bool
  victimName : Bool
  location : Bool
  date : Bool
  /-- Requester's name, address, phone number and relationship to the victim. -/
  requesterDetails : Bool
  deriving DecidableEq, Repr

/-- The accident. -/
structure Accident where
  /-- The victim was killed by a motor vehicle. -/
  killedByVehicle : Bool
  /-- That vehicle's operator was under the influence of alcohol. -/
  operatorImpaired : Bool
  /-- The victim was the operator of, or a passenger in, that vehicle. -/
  victimInThatVehicle : Bool
  /-- The victim was intoxicated. -/
  victimIntoxicated : Bool
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- The request must be in writing to the precinct Commissioner and state the
victim's name, the location and date of the accident, and the requester's
name, address, phone number and relationship. -/
def requestComplete (r : Request) : Bool :=
  r.inWriting && r.toPrecinctCommissioner && r.victimName && r.location && r.date && r.requesterDetails

/-- Eligibility: killed by a motor vehicle operated by a party under the
influence of alcohol, and not the operator of or a passenger in that vehicle.
(The text says these "must be considered"; read as requirements.) -/
def eligible (a : Accident) : Bool :=
  a.killedByVehicle && a.operatorImpaired && !a.victimInThatVehicle

/-- The last paragraph: "No fatality marker will be placed if the individual
was a passenger with an intoxicated driver or if the victim was intoxicated." -/
def barred (a : Accident) : Bool := a.victimInThatVehicle || a.victimIntoxicated

/-- The last paragraph: "a fatality marker will be placed at the requested
location if the victim was struck and killed by a drunk driver". -/
def mustPlace (a : Accident) : Bool := a.killedByVehicle && a.operatorImpaired && !a.victimInThatVehicle

/-- The Commissioner investigates and submits to Commissioners Court at a
regular meeting; the Court "will decide whether or not a marker should be
placed" and where. The Court's decision is an input. -/
def placed (r : Request) (a : Accident) (courtApproves : Bool) : Bool :=
  requestComplete r && eligible a && !barred a && courtApproves

/-- A fatality on another governmental unit's roadway needs that unit's
written permission for a county marker at the Commissioner's proposed site. -/
def permissionNeeded (otherGovernmentRoad : Bool) : Bool := otherGovernmentRoad

/-- The name plate (name, date of birth, date of death) is furnished by the
requester and "will not be larger than 3 1/4" x 6"" (quarter-inches). -/
def namePlateOk (wQ hQ : Nat) (furnishedByRequester : Bool) : Bool :=
  furnishedByRequester &&
    ((wQ ≤ 13 && hQ ≤ 24) || (wQ ≤ 24 && hQ ≤ 13))

/-- Encouraged marker materials. -/
inductive Material where
  | redwood | cedar | metal | other
  deriving DecidableEq, Repr

/-- "Each commissioner is encouraged to use a standard marker ... made of
redwood, cedar or metal": encouraged, so not a condition of placement. -/
def encouragedMaterial : Material → Bool
  | .other => false
  | _ => true

/-- The Court locates the marker so pedestrian and vehicular traffic is not
impeded or endangered and right-of-way maintenance is not impaired. -/
def siteOk (impedesTraffic endangers impairsMaintenance : Bool) : Bool :=
  !impedesTraffic && !endangers && !impairsMaintenance

/-- The Commissioner provides purchase and installation from precinct funds
"within 30 days after the above requirements have been met". -/
def installDeadline (requirementsMetDay : Nat) : Nat := requirementsMetDay + 30

/-- Who maintains the marker. -/
inductive Party where
  | requester | commissioner | county
  deriving DecidableEq, Repr

/-- "The maintenance of each marker will be the responsibility of the requester." -/
def maintainer : Party := .requester

/-- The policy supersedes the policy adopted July 14, 1987. -/
def supersedes : Nat := 1987_07_14

/-! ## 3. Statements and proofs -/

/-- The county provision this block encodes. -/
def countyCites : List (Nat × String) := [(41, "Subchapter_41J_-_Traffic_Fatality_Markers")]

#guard countyCitesExist countyCites

/-- **An intoxicated victim of a drunk driver.** An intoxicated pedestrian
killed by an impaired driver is eligible under the criteria, yet barred. -/
theorem intoxicated_victim_conflict :
    let a : Accident := ⟨true, true, false, true⟩
    eligible a = true ∧ barred a = true := by decide

/-- **"Will be placed" versus "will decide".** For a sober pedestrian killed by
a drunk driver the last paragraph requires placement, but under the procedure
the Court may still decline. -/
theorem placement_mandatory_vs_discretionary (r : Request) (h : requestComplete r = true) :
    let a : Accident := ⟨true, true, false, false⟩
    mustPlace a = true ∧ placed r a false = false ∧ placed r a true = true := by
  simp [mustPlace, placed, h, eligible, barred]

/-- Passengers of the impaired driver never get a marker. -/
theorem passenger_never (r : Request) (a : Accident) (c : Bool) (h : a.victimInThatVehicle = true) :
    placed r a c = false := by
  simp [placed, eligible, h]

/-- Without an impaired driver there is no marker. -/
theorem sober_driver_never (r : Request) (a : Accident) (c : Bool) (h : a.operatorImpaired = false) :
    placed r a c = false := by
  simp [placed, eligible, h]

/-- A 3¼ × 6 in plate passes either way round; 3½ in wide does not. -/
example : namePlateOk 13 24 true = true ∧ namePlateOk 24 13 true = true ∧ namePlateOk 14 24 true = false := by
  decide

/-- An incomplete request (no phone number etc.) is not placed. -/
example (a : Accident) (c : Bool) : placed ⟨true, true, true, true, true, false⟩ a c = false := by
  simp [placed, requestComplete]

end TxLaw.Harris.Rules.RoadsFatalityMarkers
