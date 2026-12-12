import TxLaw.Authority

/-!
# The Import-Export Clause: goods in the stream of export

A state may lay no impost or duty on exports (U.S. Const. art. I, § 10,
cl. 2). Goods that have begun moving to a precommitted foreign destination are
exempt from ad valorem tax; a stop for the owner's business purpose ends the
exportation, a stop the journey requires does not (*Virginia Indonesia Co. v.
Harris County Appraisal District*, 910 S.W.2d 905 (Tex. 1995)). This test,
not the *Michelin* policy analysis, governs goods in transit.

The United States Supreme Court authorities are not on disk: their nodes quote
the 4 December 2026 opinion (*San Patricio CAD v. Devon Gas*, No. 26-0153)
that states them.

Not modelled: imports, *Michelin*'s three policies for goods at rest, and the
Commerce Clause nexus test *ETC Marketing* also applied.
-/

namespace TxLaw.Precedent.StreamOfExport

open TxLaw.Authority

def importExportClause : Node :=
  { key := "USConst-I-10-2", kind := .constitution, cite := "U.S. Const. art. I, § 10, cl. 2"
    supplies := "No state may, without the consent of Congress, lay imposts or duties on imports or exports beyond what inspection laws absolutely require."
    source := "data/raw/scotx/2026-12-04/txt/260153_260157.txt"
    words := "lay any Imposts or Duties on Imports or Exports, except what may be absolutely necessary for executing [its] inspection Laws" }

def richfield : Node :=
  { key := "329_US_69", kind := .precedent
    cite := "Richfield Oil Corp. v. State Bd. of Equalization, 329 U.S. 69, 82-83 (1946)"
    supplies := "Delivery to a common carrier is the best evidence that exportation has begun, though the same certainty may exist without one; no state line need be crossed."
    source := "data/raw/scotx/2026-12-04/txt/260153_260157.txt"
    words := "may normally be best evidenced by the fact that [the goods] have been delivered to a common carrier."
    restsOn := ["USConst-I-10-2"] }

def carson : Node :=
  { key := "279_US_95", kind := .precedent
    cite := "Carson Petroleum Co. v. Vial, 279 U.S. 95, 105-09 (1929)"
    supplies := "Oil bought to fill foreign orders already received, held in tanks to await ships, stays in continuous export transit without being matched to shipments."
    source := "data/raw/scotx/2026-12-04/txt/260153_260157.txt"
    words := "continuity of transit was not interrupted when oil was unloaded from trains into storage tanks to await arrival of ships."
    restsOn := ["USConst-I-10-2"] }

def vico : Node :=
  { key := "910_SW2d_905", kind := .precedent
    cite := "Va. Indon. Co. v. Harris Cnty. Appraisal Dist., 910 S.W.2d 905, 911-14 (Tex. 1995)"
    supplies := "Goods moving to a precommitted foreign destination are exempt, whatever Michelin's policies; a stop for the owner's business purpose ends the exportation."
    source := "data/raw/scotx/precedents/910_SW2d_905.txt"
    words := "If the stoppage is attributable to the business purpose of the owner, then the exportation is deemed to have terminated, and the goods are subject to tax in the jurisdiction of their stoppage."
    restsOn := ["USConst-I-10-2", "329_US_69", "279_US_95"]
    alsoRelies := ["Minnesota v. Blasius, 290 U.S. 1 (1933)", "Kosydar v. Nat'l Cash Register Co., 417 U.S. 62 (1974)",
      "Coe v. Errol, 116 U.S. 517 (1886)", "Hughes Bros. Timber Co. v. Minnesota, 272 U.S. 469 (1926)"] }

def etc : Node :=
  { key := "528_SW3d_70", kind := .precedent
    cite := "ETC Mktg., Ltd. v. Harris Cnty. Appraisal Dist., 528 S.W.3d 70, 79-85 (Tex. 2017)"
    supplies := "Storing goods with no committed destination so as to time the market breaks continuity of transit; presence and time alone do not make goods taxable."
    source := "data/raw/scotx/precedents/528_SW3d_70.txt"
    words := "ETC stores gas to avoid transportation for the time being—the antithesis of continuity."
    restsOn := ["910_SW2d_905", "279_US_95"] }

def humble : Node :=
  { key := "289_SW2d_547", kind := .precedent
    cite := "Humble Oil & Ref. Co. v. Tex. & Pac. Ry. Co., 289 S.W.2d 547, 551-52 (Tex. 1955)"
    supplies := "Shippers of commingled oil get equivalent volumes; individual barrels need not be traced."
    source := "data/raw/scotx/precedents/289_SW2d_547.txt"
    words := "Every shipper contracted to and was satisfied to receive the equivalent of the oil delivered to the pipeline." }

/-- Why goods stopped. -/
inductive Stop where
  /-- Waiting for the ship or other means of transport. -/
  | awaitingTransport
  /-- A necessary change in the mode of transportation. -/
  | changeOfMode
  /-- Safety or convenience in the course of the movement. -/
  | safetyOrConvenience
  | furtherProcessing
  /-- Storage pending the receipt of orders. -/
  | awaitingOrders
  /-- Holding a surplus to sell when prices are better. -/
  | timingTheMarket
  deriving DecidableEq, Repr

/-- The stop serves the owner's business purpose, not the journey. -/
def forBusinessPurpose : Stop → Bool
  | .awaitingTransport | .changeOfMode | .safetyOrConvenience => false
  | .furtherProcessing | .awaitingOrders | .timingTheMarket => true

/-- The goods on the tax day. Volumes are in any one unit (barrels). -/
structure Goods where
  deliveredToCommonCarrier : Bool
  ultimatelyExported : Bool
  /-- Without carrier delivery and export, the court finds on all the evidence a
  start of exportation as certain as delivery to a carrier. A power to divert is
  one of the circumstances weighed in that finding. -/
  otherProofOfStart : Bool := false
  /-- The owner could still send them to the domestic market. -/
  rightToDivert : Bool := false
  crossedStateLine : Bool := false
  /-- Committed to foreign buyers (orders already received or contracts) before
  the stop, not gathered in hope of future orders. -/
  committedBeforeStop : Bool
  committedBeforeEnteringPipeline : Bool := false
  /-- The volume shown to be committed abroad, by allocation or measurement. -/
  committedVolume : Nat
  /-- The volume the district taxed. -/
  taxedVolume : Nat
  stop : Stop
  /-- Some such goods are on hand every day of the year. -/
  constantPresence : Bool := false
  deriving DecidableEq, Repr

/-- Actual movement: carrier delivery followed by export, or other proof. After
the first a power to divert has no legal significance. On the second it "may be
relevant" (*San Patricio*, No. 26-0153) but is not by itself decisive (*VICO*),
so it is weighed inside `otherProofOfStart` and `rightToDivert` is not read. -/
def movementBegun (g : Goods) : Bool :=
  (g.deliveredToCommonCarrier && g.ultimatelyExported) || g.otherProofOfStart

/-- A defined volume, at least the one taxed, was precommitted. -/
def precommitted (g : Goods) : Bool := g.committedBeforeStop && g.taxedVolume ≤ g.committedVolume

def continuityOfTransit (g : Goods) : Bool := !forBusinessPurpose g.stop

/-- In the stream of export, and so beyond an ad valorem tax. -/
def inStreamOfExport (g : Goods) : Bool :=
  movementBegun g && precommitted g && continuityOfTransit g

/-- A power to divert is never decisive by itself. -/
theorem diversion_not_decisive (g : Goods) (b : Bool) :
    inStreamOfExport { g with rightToDivert := b } = inStreamOfExport g := rfl

/-- Constant presence, a state line and commitment before the pipeline are not
part of the test. -/
theorem presence_lines_and_pipeline_irrelevant (g : Goods) (a b c : Bool) :
    inStreamOfExport
      { g with constantPresence := a, crossedStateLine := b, committedBeforeEnteringPipeline := c }
      = inStreamOfExport g := rfl

/-- A stop to time the market is taxable, whatever else is so. -/
theorem market_timing_taxable (g : Goods) (h : g.stop = .timingTheMarket) :
    inStreamOfExport g = false := by
  simp [inStreamOfExport, continuityOfTransit, forBusinessPurpose, h]

end TxLaw.Precedent.StreamOfExport
