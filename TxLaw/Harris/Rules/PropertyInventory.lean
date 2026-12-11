import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 15, Procurement Manual Section V and Attachment D: county inventory and disposal

What the Procurement Manual (Order of 1-4-2022) says about county property:
Section V (Overview, V A Inventory Control, V B Disposal) and Attachment D,
"County Inventory Management" (Overview; 1 Harris County Property, the asset
classes; 2 Inventory Control and 2.1–2.2, who inventories what and when; 3
Disposal, 3.1 Surplus, 3.2 Salvage or Waste). Written from
`data/derived/harris/text.jsonl`, in three passes as in `TxLaw.Rules.Theft`.

Money is in cents; dates within a year as `(month, day)`.

Findings stated as theorems rather than settled silently:
* V B requires Court approval before disposing of "Capital County Assets,
  Controlled County Assets, and Discretionary County Assets"; Attachment D § 1
  defines only "Capital Assets" and "Non-Capital Assets", and § 3 requires
  approval for "all Capital Assets, Non-Capital Assets". "Controlled" and
  "Discretionary" are defined nowhere in the chapter; under § 3 every
  inventoried asset needs approval (`attachment_d_approval_covers_all`,
  `section_v_classes_undefined`).
* Attachment D § 3.1 cites Local Gov't Code § 262.011(i) (the July 1
  inventory) for transfers of surplus property; transfers are § 262.011(j), as
  V A and § 2.1 cite correctly (`surplus_transfer_cites_wrong_subsection`).
* The May 1 completion statements come two months before the July 1 filing
  they feed (`statements_precede_filing`).
* V B and § 3 exclude "wastepaper" from transfer to Purchasing Services for
  sale, but § 3.2 sends paper to recycling disposal contracts; consistent
  (`wastepaper_not_for_sale`).
* The $5,000 capital line: an item of exactly $5,000 is capital
  (`capital_boundary`).

Not modelled: how a department counts items (§ 2.2's advice), the
intranet procedure for reconciliation, and the recycling program beyond its
existence. This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.PropertyInventory

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Attachment D § 1: the property classes. -/
inductive AssetClass where
  | capital | nonCapital
  deriving DecidableEq, Repr

/-- Attachment D § 1 and § 3: what an item is, for disposal. -/
inductive Condition where
  /-- Not needed, still useful for its purpose. -/
  | surplus
  /-- "no value for the purpose for which it was originally intended, but may
  have value for other use". -/
  | salvage
  /-- "no value, either as originally intended or otherwise". -/
  | waste
  /-- "unable to be located but for which recovery is anticipated, usually
  within a year". -/
  | missing
  deriving DecidableEq, Repr

/-- Attachment D § 3 and § 3.2: ways to dispose of property. -/
inductive DisposalMethod where
  | sealedBid | publicAuction | worthlessScrap | tradeIn | disposalContract | trash
  deriving DecidableEq, Repr

/-- Tags (§ 1). -/
inductive Tag where
  | white | blue | none
  deriving DecidableEq, Repr

/-- An inventoried item. -/
structure Item where
  /-- Unit value, in cents. -/
  unitValue : Nat
  /-- A repair or replacement part of a larger asset. -/
  replacementPart : Bool := false
  condition : Condition := .surplus
  /-- Wastepaper (excluded from transfer for sale). -/
  wastepaper : Bool := false
  deriving DecidableEq, Repr

/-- The four classes V B and Attachment D name. -/
inductive NamedClass where
  | capitalCountyAsset | controlledCountyAsset | discretionaryCountyAsset | nonCapitalAsset
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- V Overview and Attachment D Overview: Purchasing Services "is responsible
for County inventory records, transfer, sale, and disposition of County
surplus, salvage, and/or abandoned or unclaimed property" and "oversees the
County recycling program". -/
inductive Duty where
  | inventoryRecords | transfer | sale | disposition | recycling
  deriving DecidableEq, Repr

def responsible (_ : Duty) : String := "Purchasing Services"

/-- Attachment D § 1: the $5,000 line, in cents. -/
def capitalThreshold : Nat := 5_000_00

/-- Attachment D § 1: "Capital Assets - County personal property with a unit
value of $5,000 or more"; "Repair or replacement parts of a larger asset are
not considered a capital asset". -/
def assetClass (i : Item) : AssetClass :=
  if capitalThreshold ≤ i.unitValue && !i.replacementPart then .capital else .nonCapital

/-- Attachment D § 1: capital assets get a white tag from the Purchasing Agent;
non-capital ones "may" get a blue tag from the user department, at the
discretion of the elected official or department head. -/
def requiredTag : AssetClass → Tag
  | .capital => .white
  | .nonCapital => .none

def permittedTags : AssetClass → List Tag
  | .capital => [.white]
  | .nonCapital => [.blue, .none]

/-- Attachment D § 1: capital items "must be received and paid by line item". -/
def paidByLineItem (c : AssetClass) : Bool := c == .capital

/-- Attachment D § 1: missing items — recovery anticipated "usually within a
year". Days since last seen. Reading: a guide ("usually"), not a rule. -/
def stillMissingNotLost (daysMissing : Nat) : Bool := daysMissing ≤ 365

/-- V A and § 2.1 (§ 262.011(i)): "On July 1 of each year, the Purchasing Agent
shall file with the County Auditor and each of the members of the board that
appoints the Purchasing Agent an inventory". -/
def annualFilingDate : Nat × Nat := (7, 1)

/-- § 2.2: "No later than May 1 of each year, every department and elected
office is required to submit ... a completed Inventory Completion Statement
(County Auditor's Form 3368)." -/
def completionStatementDue : Nat × Nat := (5, 1)

def onOrBefore (a b : Nat × Nat) : Bool := a.1 < b.1 || (a.1 == b.1 && a.2 ≤ b.2)

/-- § 2.2: a statement "later than May 1 will be considered delinquent, and
included on a quarterly report". -/
def statementDelinquent (submitted : Nat × Nat) : Bool := !onOrBefore submitted completionStatementDue

/-- V A and § 2.1 (§ 262.011(j)): transfer of unneeded supplies, materials and
equipment "with the approval of Commissioners Court", with a list furnished
to the Auditor. -/
def transferValid (notNeeded requiringUnit courtApproved listToAuditor : Bool) : Bool :=
  notNeeded && requiringUnit && courtApproved && listToAuditor

/-- V A, § 2 Overview: "Each individual user department is responsible for all
items assigned to its department, regardless of value." -/
def departmentResponsible (_unitValue : Nat) : Bool := true

/-- § 2.1: the Auditor inventories property of an official whose employment ends
"due to death, resignation, or retirement" (Road Law § 10). -/
inductive Separation where
  | death | resignation | retirement | other
  deriving DecidableEq, Repr

def auditorInventoriesOnSeparation : Separation → Bool
  | .other => false
  | _ => true

/-- § 2.1: each department conducts an annual inventory and compares it to the
County Inventory Listing; § 2 Overview: changes to records are requested on the
appropriate County form. -/
def departmentInventoryDone (annualCount compared : Bool) : Bool := annualCount && compared

/-- V B and § 3: "Surplus items and salvage items, other than wastepaper, may be
transferred to Purchasing Services for sale." -/
def mayTransferForSale (i : Item) : Bool :=
  (i.condition == .surplus || i.condition == .salvage) && !i.wastepaper

/-- § 3: "all Capital Assets, Non-Capital Assets must be submitted to Purchasing
Services for Commissioners Court approval prior to removal from the inventory
records and disposal." -/
def approvalNeededAttachmentD (_ : AssetClass) : Bool := true

/-- V B: approval is needed for "Capital County Assets, Controlled County Assets,
and Discretionary County Assets". Non-capital assets as such are not named. -/
def approvalNeededSectionV : NamedClass → Bool
  | .capitalCountyAsset | .controlledCountyAsset | .discretionaryCountyAsset => true
  | .nonCapitalAsset => false

/-- Which named classes Attachment D § 1 defines. -/
def definedInAttachmentD : NamedClass → Bool
  | .capitalCountyAsset | .nonCapitalAsset => true
  | _ => false

/-- § 3: "Through the Purchasing Agent, County property may be disposed of" by
sealed bid, public auction, discarding as worthless scrap, or trade-in
"approved by Commissioners Court"; § 3.2 adds disposal contracts and trash for
salvage and waste, with Court approval. -/
def methodAllowed (c : Condition) (m : DisposalMethod) : Bool :=
  match m with
  | .sealedBid | .publicAuction | .worthlessScrap | .tradeIn => c != .missing
  | .disposalContract => c == .salvage || c == .waste
  | .trash => c == .waste

/-- § 3 and § 3.2: Court approval is required for every disposal. -/
def disposalValid (c : Condition) (m : DisposalMethod) (courtApproved : Bool)
    (inventoried deletionFormFiled : Bool) : Bool :=
  methodAllowed c m && courtApproved && (!inventoried || deletionFormFiled)

/-- § 3.2: "A trade in may be in the best interest of the County if the
trade-in price offered is greater than the anticipated amount that may be
received by other means." Cents. -/
def tradeInInBestInterest (tradeInPrice anticipatedOther : Nat) : Bool :=
  anticipatedOther < tradeInPrice

/-- § 3.2: auction notices "are properly published in a newspaper of general
circulation". -/
def auctionNoticeOk (newspaperOfGeneralCirculation : Bool) : Bool := newspaperOfGeneralCirculation

/-- § 3: after Court authorization, Purchasing Services removes the item from
the records and notifies the department; "The department must dispose of the
item." -/
def disposer : String := "user department"

/-- § 3.1: Purchasing Services stores surplus and "will make it available for
transfer to County departments as requested". -/
def surplusAvailableOnRequest (requested inStock : Bool) : Bool := requested && inStock

/-- The subsection each clause cites for a transfer. -/
def citedForTransfer : String → String
  | "V_A" => "262.011(j)"
  | "2.1" => "262.011(j)"
  | "3.1" => "262.011(i)"
  | _ => ""

/-! ## 3. Statements and proofs -/

theorem capital_boundary :
    assetClass { unitValue := 5_000_00 } = .capital ∧ assetClass { unitValue := 4_999_99 } = .nonCapital ∧
      assetClass { unitValue := 9_000_00, replacementPart := true } = .nonCapital := by
  decide

/-- Every capital asset has a white tag; no non-capital one is required to have a tag. -/
theorem tags (i : Item) : requiredTag (assetClass i) ∈ permittedTags (assetClass i) := by
  cases h : assetClass i <;> decide

/-- Under Attachment D every inventoried asset needs Court approval before disposal. -/
theorem attachment_d_approval_covers_all (i : Item) : approvalNeededAttachmentD (assetClass i) = true := rfl

/-- Two of V B's three classes are not defined in Attachment D; the
non-capital class Attachment D requires approval for is not in V B's list. -/
theorem section_v_classes_undefined :
    approvalNeededSectionV .controlledCountyAsset = true ∧ definedInAttachmentD .controlledCountyAsset = false ∧
    approvalNeededSectionV .discretionaryCountyAsset = true ∧
      definedInAttachmentD .discretionaryCountyAsset = false ∧
    approvalNeededSectionV .nonCapitalAsset = false ∧ approvalNeededAttachmentD .nonCapital = true := by
  decide

theorem surplus_transfer_cites_wrong_subsection :
    citedForTransfer "3.1" ≠ citedForTransfer "V_A" ∧ citedForTransfer "V_A" = citedForTransfer "2.1" := by
  decide

theorem statements_precede_filing : onOrBefore completionStatementDue annualFilingDate = true := by decide

theorem may_first_on_time : statementDelinquent (5, 1) = false ∧ statementDelinquent (5, 2) = true := by
  decide

theorem wastepaper_not_for_sale (i : Item) (h : i.wastepaper = true) : mayTransferForSale i = false := by
  simp [mayTransferForSale, h]

/-- Nothing is disposed of without Court approval. -/
theorem no_disposal_without_court (c : Condition) (m : DisposalMethod) (a b : Bool) :
    disposalValid c m false a b = false := by
  simp [disposalValid]

/-- Only waste may go in the trash. -/
theorem trash_only_waste (c : Condition) (h : methodAllowed c .trash = true) : c = .waste := by
  cases c <;> simp_all [methodAllowed]

/-- A transfer without Court approval is invalid. -/
example : transferValid true true false true = false := by decide

example : tradeInInBestInterest 1_000_00 1_000_00 = false ∧ tradeInInBestInterest 1_000_01 1_000_00 = true := by
  decide

example : auditorInventoriesOnSeparation .retirement = true := by decide

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [ (15, "V_Overview"), (15, "V_A_Inventory_Control"), (15, "V_B_Disposal_Of_County_Property"),
    (15, "Inventory_Management_Overview"), (15, "1_Harris_County_Property"),
    (15, "Inventory_Control_Overview"), (15, "2.1_Inventory_Responsibilities_By_Department"),
    (15, "2.2_County_Inventory_Procedures"), (15, "Disposal_Of_County_Property_Overview"),
    (15, "3.1_Surplus_Property"), (15, "3.2_Salvage_Or_Waste_Property") ]

#guard countyCitesExist countyCites

def cites : List (Code × String) := [(.LG, "262.011"), (.LG, "263.151"), (.LG, "263.154")]

#guard citesExist cites

end TxLaw.Harris.Rules.PropertyInventory
