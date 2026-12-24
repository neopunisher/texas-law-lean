import TxLaw.Rules.Core
import TxLaw.Authority

/-!
# Business and Commerce Code §§ 17.45(4), (10), 17.50(a): who may sue under the DTPA

The definition of "consumer", the large business consumer it excludes, and the
four kinds of wrong for which a consumer may sue. From the official text.

The definition asks what the plaintiff did (sought or acquired goods or
services); it names no defendant. Whether a particular defendant's conduct is
connected with that transaction is a separate question the courts ask
(`TxLaw/Precedent/UpstreamDtpa.lean`).

Not modelled: the § 17.45(1)–(2) definitions of goods and services; the
exemptions of § 17.49 (among them professional services, certain large
transactions, bodily injury and licensed brokers), so `mayMaintain` can answer
`true` for a claim § 17.49 takes out of the subchapter; the two-year limitations
period of § 17.565; and damages (`TxLaw/Rules/BC/DtpaDamagesAndNotice.lean`).
-/

namespace TxLaw.Rules.BC.DtpaConsumerStatus

open TxLaw.Authority

def node : Node :=
  { key := "BC-17.45", kind := .statute
    cite := "Tex. Bus. & Com. Code § 17.45(4)"
    supplies := "A consumer is an individual, partnership, corporation, this state or a subdivision or agency of it who seeks or acquires by purchase or lease any goods or services, other than a business consumer that has, or is owned or controlled by a corporation or entity with, assets of $25 million or more."
    source := "data/derived/text/BC.jsonl"
    words := "who seeks or acquires by purchase or lease, any goods or services, except that the term does not include a business consumer that has assets of $25 million or more, or that is owned or controlled by a corporation or entity with assets of $25 million or more." }

def reliefNode : Node :=
  { key := "BC-17.50", kind := .statute
    cite := "Tex. Bus. & Com. Code § 17.50(a)"
    supplies := "A consumer may sue when a listed wrong is a producing cause of economic damages or mental anguish."
    source := "data/derived/text/BC.jsonl"
    words := "A consumer may maintain an action where any of the following constitute a producing cause of economic damages or damages for mental anguish:"
    restsOn := ["BC-17.45"] }

/-- The persons § 17.45(4) names, and others. -/
inductive PersonKind where
  | individual | partnership | corporation | thisState | subdivisionOrAgency | other
  deriving DecidableEq, Repr

structure Claimant where
  kind : PersonKind
  /-- "seeks or acquires ... any goods or services" -/
  soughtOrAcquired : Bool
  byPurchaseOrLease : Bool
  /-- "for commercial or business use" (§ 17.45(10)) -/
  businessUse : Bool := false
  /-- Its own assets. -/
  assets : Cents := 0
  /-- Assets of a corporation or entity that owns or controls it. -/
  parentAssets : Cents := 0
  deriving DecidableEq, Repr

/-- § 17.45(10). -/
def businessConsumer (c : Claimant) : Bool :=
  c.businessUse && (c.kind == .individual || c.kind == .partnership || c.kind == .corporation)

/-- $25 million. -/
def assetCeiling : Cents := 25_000_000_00

/-- § 17.45(4). -/
def consumer (c : Claimant) : Bool :=
  c.kind != .other && c.soughtOrAcquired && c.byPurchaseOrLease &&
    !(businessConsumer c && (decide (assetCeiling ≤ c.assets) || decide (assetCeiling ≤ c.parentAssets)))

/-- § 17.50(a)(1)–(4). -/
inductive Wrong where
  /-- (1): a deceptive act listed in § 17.46(b); `relied` is (a)(1)(B). -/
  | deceptiveAct (enumerated relied : Bool)
  | breachOfWarranty
  | unconscionable
  /-- (4): a violation of Insurance Code chapter 541. -/
  | insuranceCode541
  deriving DecidableEq, Repr

def wrongCounts : Wrong → Bool
  | .deceptiveAct e r => e && r
  | _ => true

/-- § 17.50(a): whether the action lies under that subsection. The § 17.49
exemptions and the § 17.565 limitations period are not applied. -/
def mayMaintain (c : Claimant) (w : Wrong) (producingCause damages : Bool) : Bool :=
  consumer c && wrongCounts w && producingCause && damages

/-- One who never sought or acquired goods or services is no consumer. -/
theorem must_seek_or_acquire (c : Claimant) (h : c.soughtOrAcquired = false) :
    consumer c = false := by
  simp [consumer, h]

/-- Only business consumers can be too large: a household buyer is a consumer
whatever it owns. -/
theorem size_excludes_only_businesses (c : Claimant) (h : c.businessUse = false) :
    consumer c = (c.kind != .other && c.soughtOrAcquired && c.byPurchaseOrLease) := by
  simp [consumer, businessConsumer, h]

/-- Without reliance, a listed deceptive act gives no action. -/
theorem laundry_list_needs_reliance (c : Claimant) (e p d : Bool) :
    mayMaintain c (.deceptiveAct e false) p d = false := by
  simp [mayMaintain, wrongCounts]

def cites : List (Code × String) := [(.BC, "17.45"), (.BC, "17.50")]

#guard citesExist cites

end TxLaw.Rules.BC.DtpaConsumerStatus
