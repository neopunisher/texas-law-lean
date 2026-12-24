import TxLaw.Rules.Core
import TxLaw.Authority

/-!
# Tax Code §§ 11.01, 11.12, 23.12(f): property exempt by federal law

Tangible personal property the state has jurisdiction to tax is taxable unless
exempt (§ 11.01(a)); property exempt by federal law is exempt (§ 11.12). The
owner of an inventory, other than the four dealer and retail manufactured
housing inventories § 23.12(f) names, may elect to have it appraised as of 1
September of the year before the tax year, by an application that reaches the
tax years beginning after the next 1 August until it is revoked or ownership
changes. Whether federal law exempts is taken as a fact here; see
`TxLaw.Precedent.StreamOfExport` for the Import-Export Clause.
-/

namespace TxLaw.Rules.TX.FederalExemption

open TxLaw.Rules TxLaw.Authority

/-! ## Authorities -/

def s11_01 : Node :=
  { key := "TX-11.01", kind := .statute, cite := "Tex. Tax Code § 11.01(a)"
    supplies := "Property the state has jurisdiction to tax is taxable unless exempt by law."
    source := "data/derived/text/TX.jsonl"
    words := "All real and tangible personal property that this state has jurisdiction to tax is taxable unless exempt by law." }

def s11_12 : Node :=
  { key := "TX-11.12", kind := .statute, cite := "Tex. Tax Code § 11.12"
    supplies := "Property exempt from ad valorem taxation by federal law is exempt in Texas."
    source := "data/derived/text/TX.jsonl"
    words := "Property exempt from ad valorem taxation by federal law is exempt from taxation."
    restsOn := ["TX-11.01"] }

def s23_12 : Node :=
  { key := "TX-23.12", kind := .statute, cite := "Tex. Tax Code § 23.12(f)"
    supplies := "An inventory owner, except of a dealer's motor vehicle, heavy equipment, or vessel and outboard motor inventory or a retail manufactured housing inventory, may elect appraisal as of September 1 of the year before the tax year."
    source := "data/derived/text/TX.jsonl"
    words := "The owner of an inventory other than a dealer's motor vehicle inventory as that term is defined by Section 23.121, a dealer's heavy equipment inventory as that term is defined by Section 23.1241, or a dealer's vessel and outboard motor inventory as that term is defined by Section 23.124, or a retail manufactured housing inventory as that term is defined by Section 23.127 may elect to have the inventory appraised at its market value as of September 1 of the year preceding the tax year" }

/-! ## Rules -/

/-- § 23.12(f): the kinds of inventory the subsection tells apart, each "as that
term is defined by" the section named. -/
inductive InventoryKind where
  /-- A dealer's motor vehicle inventory (§ 23.121). -/
  | dealerMotorVehicle
  /-- A dealer's heavy equipment inventory (§ 23.1241). -/
  | dealerHeavyEquipment
  /-- A dealer's vessel and outboard motor inventory (§ 23.124). -/
  | dealerVesselAndOutboardMotor
  /-- A retail manufactured housing inventory (§ 23.127). -/
  | retailManufacturedHousing
  /-- Any other inventory. -/
  | other
  deriving DecidableEq, Repr

structure Assessment where
  /-- § 11.01: the state has jurisdiction to tax the property. -/
  stateHasJurisdiction : Bool := true
  /-- § 11.12: federal law exempts the property from ad valorem tax. -/
  exemptByFederalLaw : Bool
  /-- § 23.12(f): the owner filed an application, signed and clearly describing
  this inventory, requesting appraisal as of 1 September. -/
  septemberElection : Bool := false
  /-- § 23.12(f): the kind of inventory. -/
  inventory : InventoryKind := .other
  /-- § 23.12(f): the day the application was filed with the chief appraiser.
  `none`: the day is not among the facts, and the application is taken to have
  been filed in time to reach the tax year. -/
  applicationFiled : Option Day := none
  /-- § 23.12(f): the day a written notice revoking the application was filed
  with the chief appraiser, if one was. -/
  revocationFiled : Option Day := none
  /-- § 23.12(f): the day ownership of the inventory first changed after the
  application was filed, if it did. -/
  ownershipChanged : Option Day := none
  taxYear : Nat
  deriving DecidableEq, Repr

/-- §§ 11.01(a), 11.12. -/
def taxable (a : Assessment) : Bool := a.stateHasJurisdiction && !a.exemptByFederalLaw

/-- § 23.12(f): "The owner of an inventory other than" the four named kinds "may
elect". -/
def mayElect (k : InventoryKind) : Bool := k == .other

/-- § 23.12(f): "each tax year that begins after the next August 1 following the
date the application is filed". The first such year; a tax year is a calendar
year (§ 1.04(13)). An application filed on 1 August waits for the next one. -/
def firstTaxYear (filed : Day) : Nat :=
  if filed < date filed.ymd.1 8 1 then filed.ymd.1 + 1 else filed.ymd.1 + 2

/-- § 23.12(f): a revocation "is effective for each tax year that begins after
the next September following the date the notice of revocation is filed". The
first such year.

A choice: for a notice filed during September, "the next September" is the
following year's (`CaseLaw.revocationInSeptember`). -/
def revokedFrom (filed : Day) : Nat :=
  if filed.ymd.2.1 < 9 then filed.ymd.1 + 1 else filed.ymd.1 + 2

/-- § 23.12(f): the application "applies to the appraisal of the inventory" in
the tax year, "unless the owner ... revokes the application or the ownership of
the inventory changes".

A choice: a change of ownership ends the application for the tax years that
begin after the change (`CaseLaw.changeOfOwnership`). -/
def electionApplies (a : Assessment) : Bool :=
  a.septemberElection && mayElect a.inventory
    && a.applicationFiled.all (fun f => firstTaxYear f ≤ a.taxYear)
    && a.revocationFiled.all (fun r => a.taxYear < revokedFrom r)
    && a.ownershipChanged.all (fun c => date a.taxYear 1 1 ≤ c)

/-- The day as of which the property is appraised: 1 September of the preceding
year under § 23.12(f), otherwise 1 January (§ 23.01(a)). -/
def appraisalDate (a : Assessment) : Day :=
  if electionApplies a then date (a.taxYear - 1) 9 1 else date a.taxYear 1 1

/-! ## Citations -/

def cites : List (Code × String) :=
  [(.TX, "1.04"), (.TX, "11.01"), (.TX, "11.12"), (.TX, "23.01"), (.TX, "23.12")]

#guard citesExist cites

/-! ## Statements -/

/-- A federal exemption ends the matter, whatever the election. -/
theorem federal_exemption_controls (a : Assessment) (h : a.exemptByFederalLaw = true) :
    taxable a = false := by
  simp [taxable, h]

/-- The election moves the date and never the taxability. -/
theorem election_does_not_exempt (a : Assessment) (b : Bool) :
    taxable { a with septemberElection := b } = taxable a := rfl

/-- The four named inventories are appraised as of 1 January, whatever was
filed. -/
theorem excluded_inventory_cannot_elect (a : Assessment) (h : a.inventory ≠ .other) :
    appraisalDate a = date a.taxYear 1 1 := by
  simp [appraisalDate, electionApplies, mayElect, h]

example : appraisalDate { exemptByFederalLaw := false, septemberElection := true, taxYear := 2023 }
    = date 2022 9 1 := by decide

example : mayElect .other = true ∧ mayElect .dealerMotorVehicle = false
    ∧ mayElect .dealerHeavyEquipment = false ∧ mayElect .dealerVesselAndOutboardMotor = false
    ∧ mayElect .retailManufacturedHousing = false := by decide

/-- A dealer's motor vehicle inventory cannot elect. -/
example : appraisalDate
    { exemptByFederalLaw := false, septemberElection := true, inventory := .dealerMotorVehicle,
      taxYear := 2023 } = date 2023 1 1 := by decide

#guard firstTaxYear (date 2022 7 31) == 2023 && firstTaxYear (date 2022 8 1) == 2024

/-- Filed 15 August 2022: too late for 2023, in time for 2024. -/
example : let a : Assessment := { exemptByFederalLaw := false, septemberElection := true,
                                  applicationFiled := some (date 2022 8 15), taxYear := 2023 }
    appraisalDate a = date 2023 1 1
      ∧ appraisalDate { a with taxYear := 2024 } = date 2023 9 1 := by decide

#guard revokedFrom (date 2023 8 31) == 2024 && revokedFrom (date 2023 9 1) == 2025

/-- Revoked 15 October 2023: 2024 keeps the 1 September date, 2025 does not. -/
example : let a : Assessment := { exemptByFederalLaw := false, septemberElection := true,
                                  revocationFiled := some (date 2023 10 15), taxYear := 2024 }
    appraisalDate a = date 2023 9 1
      ∧ appraisalDate { a with taxYear := 2025 } = date 2025 1 1 := by decide

/-- Ownership changed 1 March 2023: 2023 is not disturbed, 2024 is appraised as
of 1 January. -/
example : let a : Assessment := { exemptByFederalLaw := false, septemberElection := true,
                                  ownershipChanged := some (date 2023 3 1), taxYear := 2023 }
    appraisalDate a = date 2022 9 1
      ∧ appraisalDate { a with taxYear := 2024 } = date 2024 1 1 := by decide

/-! ## Questions for case law -/

namespace CaseLaw

/-- `revokedFrom`. -/
def revocationInSeptember : OpenQuestion where
  sections := [(.TX, "23.12")]
  question := "When a notice revoking a § 23.12(f) application is filed during September, is \
    \"the next September following the date\" the rest of that month or September of the next \
    year?"
  assumed := "September of the next year (`revokedFrom`)."

/-- `electionApplies`. -/
def changeOfOwnership : OpenQuestion where
  sections := [(.TX, "23.12")]
  question := "From which tax year does a change of ownership end a § 23.12(f) application, \
    and does a change between 1 September and 1 January end it for the year about to begin?"
  assumed := "It ends for every tax year that begins after the change, including the year about \
    to begin (`electionApplies`)."

theorem revocationInSeptember_settled : Settled revocationInSeptember := sorry
theorem changeOfOwnership_settled : Settled changeOfOwnership := sorry

end CaseLaw

end TxLaw.Rules.TX.FederalExemption
