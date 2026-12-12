import TxLaw.Authority
import TxLaw.Precedent.JurisdictionalPleading

/-!
# Ecclesiastical abstention: claim by claim, by neutral principles

The First Amendment's religion clauses; *Masterson v. Diocese of Northwest
Texas*, 422 S.W.3d 594 (Tex. 2013); *In re Diocese of Lubbock*, 624 S.W.3d 506
(Tex. 2021). Texas courts decide non-ecclesiastical questions involving churches
by neutral principles of law, and may read church documents to do it; a claim
whose substance is bound up with doctrine or church government is dismissed.

Whether adjudicating a claim needs doctrinal inquiry, intrudes on the church or
risks entanglement is the court's judgment, and is often not yet knowable from
the pleadings: hence `Option Bool`.

That a claim is shown secular only once its basis is pleaded (parties,
formation) is not from *Masterson* or *Lubbock*: it is the step *Rio Texas
Conference v. First Methodist Church of Alice* (Tex. 2026) takes for a contract
claim.
-/

namespace TxLaw.Precedent.EcclesiasticalAbstention

open TxLaw.Authority
open TxLaw.Precedent.JurisdictionalPleading

/-- The U.S. Constitution is not on disk: the words are the Dec. 4 opinion's
quotation of the First Amendment in *Rio Texas Conference v. First Methodist
Church of Alice*. -/
def firstAmendment : Node :=
  { key := "US-CONST-I", kind := .constitution
    cite := "U.S. Const. amend. I (religion clauses, applied to the states by amend. XIV)"
    supplies := "Civil courts may not inquire into theology, church discipline or ecclesiastical government."
    source := "data/raw/scotx/2026-12-04/txt/251086.txt"
    words := "law respecting an establishment of religion, or prohibiting the free" }

def masterson : Node :=
  { key := "422_SW3d_594", kind := .precedent
    cite := "Masterson v. Diocese of Nw. Tex., 422 S.W.3d 594, 601-07 (Tex. 2013)"
    supplies := "Texas courts apply neutral principles to non-ecclesiastical issues involving churches, reading church documents as needed, and may not decline jurisdiction that exists."
    source := "data/raw/scotx/precedents/422_SW3d_594.txt"
    words := "Texas courts are bound to exercise jurisdiction vested in them by the Texas Constitution and cannot delegate their judicial prerogative where jurisdiction exists."
    restsOn := ["US-CONST-I"]
    alsoRelies := ["Jones v. Wolf, 443 U.S. 595 (1979)", "Brown v. Clark, 116 S.W. 360 (Tex. 1909)"] }

def lubbock : Node :=
  { key := "624_SW3d_506__4891315", kind := .precedent
    cite := "In re Diocese of Lubbock, 624 S.W.3d 506, 513-14 (Tex. 2021)"
    supplies := "A claim whose substance and nature are inextricably intertwined with doctrine or church governance, or whose adjudication risks entanglement with them, must be dismissed."
    source := "data/raw/scotx/precedents/624_SW3d_506__4891315.txt"
    words := "are inextricably intertwined with matters of doctrine or church governance, then the case must be dismissed"
    restsOn := ["US-CONST-I", "422_SW3d_594"]
    alsoRelies := ["Westbrook v. Penley, 231 S.W.3d 389 (Tex. 2007)"] }

/-- One claim and remedy, as the pleadings and any evidence leave it. -/
structure ChurchClaim where
  /-- The obligation is found in a church's governing document. No rule here
  asks. -/
  inGoverningDocument : Bool := false
  /-- Doctrinal differences led to the suit. No rule here asks. -/
  doctrinalDisputeBehind : Bool := false
  /-- Where the obligation comes from, the contracting parties, and how and
  when it arose are pleaded. -/
  basisPleaded : Bool := false
  /-- Adjudication needs inquiry into religious doctrine; `none` if it cannot
  yet be told. -/
  needsDoctrinalInquiry : Option Bool := none
  /-- It would interfere with free exercise or meddle in church government;
  `none` if it cannot yet be told. -/
  intrudesOnGovernance : Option Bool := none
  /-- It "risks judicial entanglement" with a religious matter (*Lubbock* at
  514); `none` if it cannot yet be told. -/
  risksEntanglement : Option Bool := none
  deriving DecidableEq, Repr

/-- What the pleading does for jurisdiction over one claim. -/
def status (c : ChurchClaim) : Pleadings :=
  if c.needsDoctrinalInquiry == some true || c.intrudesOnGovernance == some true
      || c.risksEntanglement == some true then .negate
  else if c.needsDoctrinalInquiry == some false && c.intrudesOnGovernance == some false
      && c.risksEntanglement == some false && c.basisPleaded then .demonstrate
  else .insufficient

/-- **The document and the doctrinal quarrel decide nothing.** Changing either
leaves the status of a claim as it was. -/
theorem document_does_not_decide (c : ChurchClaim) (doc dispute : Bool) :
    status { c with inGoverningDocument := doc, doctrinalDisputeBehind := dispute } = status c :=
  rfl

/-- **A risk of entanglement is enough**, though no doctrinal question and no
intrusion is shown. -/
theorem risk_negates (c : ChurchClaim) (h : c.risksEntanglement = some true) :
    status c = .negate := by
  simp [status, h]

/-- **Jurisdiction must be shown, not presumed**: a claim pleaded without its
basis is never shown secular. -/
theorem bare_pleading_not_enough (c : ChurchClaim) (h : c.basisPleaded = false) :
    status c ≠ .demonstrate := by
  unfold status
  split
  · simp
  · simp [h]

end TxLaw.Precedent.EcclesiasticalAbstention
