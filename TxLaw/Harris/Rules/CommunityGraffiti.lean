import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 11, Subchapter 11B: graffiti removal

The Commissioners Court order of 9-15-2009 adopting Local Government Code
§ 250.006 (graffiti removal) for Harris County. The order's own text is a
recital of the statute, a decision to adopt it (Subchapter 11B), findings
(Secs 1, 2) and a general authorization of county officials and employees
(Sec 3). Its rules are therefore the statute's, which the adoption makes the
county's: they are encoded here from LG § 250.006 as the corpus gives it,
together with Sec 3. Written in three passes as in `TxLaw.Rules.Theft`.

Days are counted from the owner's receipt of notice; money in cents.

Findings stated as theorems rather than settled silently:
* LG § 250.006(b), (c) and (h) say what the order "must provide", "must
  require" and "must include" (the free-removal offer, the 15-day period, the
  transportation-infrastructure exception). The county order states none of
  them itself; it only adopts the section (`order_states_no_required_term`).
  The terms below apply only by that adoption.
* The charge for county removal is "in accordance with a fee schedule adopted by
  the county" (§ 250.006(c)); no schedule is in the order or the data, so it is
  the parameter `FeeSchedule` and the theorems hold for every schedule.

Secs 1 and 2 (the recitals are true; the statute is in the county's best
interest) state no rule and are recorded as narrative in the coverage file.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.CommunityGraffiti

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The terms LG § 250.006 requires an adopting order to contain. -/
inductive Term where
  /-- (b): no notice unless free removal was offered and refused. -/
  | offerFirst
  /-- (c): 15 days to remove after receipt. -/
  | fifteenDays
  /-- (h): the transportation-infrastructure hazard exception. -/
  | infrastructureException
  deriving DecidableEq, Repr

/-- How notice is given, § 250.006(d). -/
inductive Notice where
  /-- (1): personally to the owner, in writing. -/
  | personalWritten
  /-- (2): certified mail to the owner's address in the appraisal district records. -/
  | certifiedToAppraisalAddress
  /-- (3)(A): publication once in a newspaper of general circulation. -/
  | publication
  /-- (3)(B): posting on or near the front door of each building. -/
  | postedOnDoors
  /-- (3)(C): a placard on a stake on the property. -/
  | placard
  deriving DecidableEq, Repr

/-- One case. -/
structure Case where
  /-- The county offered to remove the graffiti free of charge. -/
  offeredFree : Bool
  /-- The owner refused. -/
  ownerRefused : Bool
  /-- (h)(1): the graffiti is on transportation infrastructure. -/
  onTransportationInfrastructure : Bool := false
  /-- (h)(2): removal would create a hazard for the person removing it. -/
  removalHazardous : Bool := false
  /-- Service under (d)(1) or (2) could be obtained. -/
  directServicePossible : Bool := true
  notice : Notice
  /-- Day the owner received notice. -/
  received : Nat
  deriving DecidableEq, Repr

/-- § 250.006(c): the county's charge for its own removal, by its fee schedule
(not in the data): a function from the expenses of removal to the charge, cents. -/
abbrev FeeSchedule := Nat → Nat

/-! ## 2. The text, clause by clause -/

/-- Subchapter 11B: the terms the county order itself states. None of the
statute's required terms is written out; the order adopts the section. -/
def orderStatedTerms : List Term := []

/-- The terms the statute requires, applying by adoption. -/
def requiredTerms : List Term := [.offerFirst, .fifteenDays, .infrastructureException]

/-- § 250.006(h): the exception. -/
def excepted (c : Case) : Bool := c.onTransportationInfrastructure && c.removalHazardous

/-- § 250.006(d): the notice method is proper; the substitutes in (3) only if
(1) and (2) cannot be had. -/
def noticeProper (c : Case) : Bool :=
  match c.notice with
  | .personalWritten | .certifiedToAppraisalAddress => true
  | .publication | .postedOnDoors | .placard => !c.directServicePossible

/-- § 250.006(a), (b): the county may give notice only after offering free
removal and the owner's refusal, and not in an excepted case. -/
def mayGiveNotice (c : Case) : Bool := c.offeredFree && c.ownerRefused && !excepted c

/-- § 250.006(c): the owner must remove the graffiti on or before the 15th day
after receipt. -/
def ownerInTime (c : Case) (day : Nat) : Bool := day ≤ c.received + 15

/-- § 250.006(c): after that, the county may remove it and charge per its schedule. -/
def countyMayRemoveAndCharge (c : Case) (day : Nat) : Bool :=
  mayGiveNotice c && noticeProper c && !ownerInTime c day

def charge (s : FeeSchedule) (c : Case) (day expenses : Nat) : Nat :=
  if countyMayRemoveAndCharge c day then s expenses else 0

/-- § 250.006(f): a lien statement must name the owner (if known), describe the
property legally and state the expenses. -/
structure LienStatement where
  ownerNamedIfKnown : Bool
  legalDescription : Bool
  amountStated : Bool
  filedWithCountyClerk : Bool
  deriving DecidableEq, Repr

def LienStatement.ok (l : LienStatement) : Bool :=
  l.ownerNamedIfKnown && l.legalDescription && l.amountStated && l.filedWithCountyClerk

/-- § 250.006(g): priority. The county's lien attaches on filing and ranks below
any lien recorded before, and below a purchaser or lender for value whose
interest came first. `true` = the county's lien is prior. -/
def countyLienPrior (filedDay otherRecordedDay : Nat) : Bool := filedDay < otherRecordedDay

/-- Sec 3: officials and employees are authorized to do whatever is necessary or
convenient to accomplish the order's purpose. -/
def authorized (necessaryOrConvenient : Bool) : Bool := necessaryOrConvenient

/-! ## 3. Statements and proofs -/

/-- The order writes out none of the terms the statute says it must contain. -/
theorem order_states_no_required_term :
    requiredTerms.all (fun t => !orderStatedTerms.contains t) = true := by decide

/-- No notice, so no charge, without a refused offer of free removal. -/
theorem no_charge_without_offer (s : FeeSchedule) (c : Case) (d e : Nat)
    (h : c.offeredFree = false) : charge s c d e = 0 := by
  simp [charge, countyMayRemoveAndCharge, mayGiveNotice, h]

/-- The owner has through day 15 after receipt; the county may act from day 16. -/
theorem fifteen_day_edge (c : Case) (h1 : mayGiveNotice c = true) (h2 : noticeProper c = true) :
    countyMayRemoveAndCharge c (c.received + 15) = false ∧
    countyMayRemoveAndCharge c (c.received + 16) = true := by
  simp [countyMayRemoveAndCharge, ownerInTime, h1, h2]

/-- Hazardous graffiti on transportation infrastructure is never charged. -/
theorem infrastructure_never_charged (s : FeeSchedule) (c : Case) (d e : Nat)
    (h1 : c.onTransportationInfrastructure = true) (h2 : c.removalHazardous = true) :
    charge s c d e = 0 := by
  simp [charge, countyMayRemoveAndCharge, mayGiveNotice, excepted, h1, h2]

/-- Posting or a placard serves only where personal and mailed service fail. -/
theorem substitutes_last (c : Case) (h : c.directServicePossible = true)
    (hn : c.notice = .placard) : noticeProper c = false := by
  simp [noticeProper, hn, h]

/-- A lien statement without a legal description does not comply. -/
theorem lien_needs_description :
    LienStatement.ok { ownerNamedIfKnown := true, legalDescription := false, amountStated := true,
                       filedWithCountyClerk := true } = false := by decide

/-- A previously recorded lien ranks ahead of the county's. -/
theorem earlier_lien_prior (f o : Nat) (h : o ≤ f) : countyLienPrior f o = false := by
  simp [countyLienPrior]; omega

example : authorized true = true := rfl

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [(11, "Subchapter_11B_-_Graffiti_Removal"),
   (11, "Sec_3:")]

#guard countyCitesExist countyCites

def cites : List (Code × String) := [(.LG, "250.006")]

#guard citesExist cites

end TxLaw.Harris.Rules.CommunityGraffiti
