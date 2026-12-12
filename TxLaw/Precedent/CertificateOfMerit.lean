import TxLaw.Rules.CP.CertificateOfMerit

/-!
# The certificate of merit in the cases

* *Pedernal Energy v. Bruington Engineering*, 536 S.W.3d 487 (Tex. 2017): the
  dismissal may be without prejudice (not on disk; taken from *Studio E*).
* *Studio E. Architecture v. Lehmberg*, 741 S.W.3d 67 (Tex. 2026): after a
  dismissal without prejudice, with other defendants still in the suit, an
  amended petition with a certificate will do.
* *Melden & Hunt v. East Rio Hondo*, 520 S.W.3d 887 (Tex. 2017): against an
  engineering firm the affiant must be an engineer.
* *Levinson Alcoser v. El Pistolón II*, 513 S.W.3d 487 (Tex. 2017): holding the
  same license did not by itself show the knowledge of the defendant's area of
  practice that the earlier words of (a)(3) required (not on disk; taken from
  *Zody*).

*Melden*'s rule is a theorem of the statute block (`engineer_needed`).
*Levinson Alcoser*'s knowledge requirement is not in the current words and is not
modelled; `license_alone_fails` is a different point, resting on the
active-practice sentence of (b).
-/

namespace TxLaw.Precedent.CertificateOfMerit

open TxLaw.Authority TxLaw.Rules.CP.CertificateOfMerit

/-- Source: *Studio E*'s account of *Pedernal*. -/
def pedernal : Node :=
  { key := "536_SW3d_487", kind := .precedent
    cite := "Pedernal Energy, LLC v. Bruington Eng'g, Ltd., 536 S.W.3d 487, 492-94 (Tex. 2017)"
    supplies := "Dismissal for want of a certificate of merit may be without prejudice, in the trial court's discretion."
    source := "data/raw/scotx/precedents/741_SW3d_67.txt"
    words := "this permissive phrasing affords the trial court discretion to dismiss the complaint without prejudice"
    restsOn := ["CP-150.002"] }

def studioE : Node :=
  { key := "741_SW3d_67", kind := .precedent
    cite := "Studio E. Architecture & Interiors, Inc. v. Lehmberg, 741 S.W.3d 67, 72-73 (Tex. 2026)"
    supplies := "After a dismissal without prejudice, a plaintiff with claims still pending against others may reassert the claims, with a certificate of merit, by amending; no new suit is needed."
    source := "data/raw/scotx/precedents/741_SW3d_67.txt"
    words := "where, as here, the plaintiff has asserted claims against other defendants that have not been dismissed, she need not file a new suit to assert claims subject to Section 150.002 that were previously dismissed without prejudice."
    restsOn := ["CP-150.002", "CP-150.001", "536_SW3d_487"]
    alsoRelies := ["USAA Gen. Indem. Co., 629 S.W.3d at 886 n.26"] }

def meldenHunt : Node :=
  { key := "520_SW3d_887", kind := .precedent
    cite := "Melden & Hunt, Inc. v. E. Rio Hondo Water Supply Corp., 520 S.W.3d 887, 890 (Tex. 2017)"
    supplies := "When the defendant is an engineering firm, the certificate of merit must come from a qualified third-party engineer."
    source := "data/raw/scotx/precedents/520_SW3d_887.txt"
    words := "the defendant design professional is an engineering firm. The certificate of merit therefore must come from a competent and qualified third-party engineer"
    restsOn := ["CP-150.002", "CP-150.001"] }

/-- Source: the Dec. 4 opinion in *Zody*, quoting *Levinson Alcoser*. -/
def levinsonAlcoser : Node :=
  { key := "513_SW3d_487", kind := .precedent
    cite := "Levinson Alcoser Assocs., L.P. v. El Pistolón II, Ltd., 513 S.W.3d 487, 494 (Tex. 2017)"
    supplies := "Under the earlier words of (a)(3), knowledge of the defendant's area of practice was not shown merely by holding the same license."
    source := "data/raw/scotx/2026-12-04/txt/250374.txt"
    words := "nothing exists in [the affiant’s] affidavit from which to draw an inference that [the affiant] possessed knowledge of the defendants’ area of practice beyond the generalized knowledge associated with holding the same license"
    restsOn := ["CP-150.002"] }

/-! ## Reasserting a dismissed claim -/

inductive PriorDismissal where
  | withPrejudice | withoutPrejudice
  deriving DecidableEq, Repr

/-- A plaintiff whose claims against the professional were dismissed for want
of a certificate, and who now pleads them again. -/
structure Reassertion where
  prior : PriorDismissal
  /-- Claims against other defendants are still pending in the suit. -/
  otherDefendantsPending : Bool
  /-- The new pleading has the certificate with it. -/
  certificateAttached : Bool
  /-- It is filed as a new suit rather than by amendment. -/
  inNewSuit : Bool := false
  deriving DecidableEq, Repr

/-- Does the new pleading meet the contemporaneous filing requirement? The
dismissed claims are as if never brought, so the pleading that brings them back
is the "complaint". `none`: a case *Studio E* did not decide (no one else left
in the suit, or a new suit). A claim dismissed with prejudice cannot be brought
back. -/
def meetsFilingRequirement (r : Reassertion) : Option Bool :=
  match r.prior with
  | .withPrejudice => some false
  | .withoutPrejudice =>
      if !r.inNewSuit && r.otherDefendantsPending then some r.certificateAttached else none

/-- An amendment with a certificate, others pending, cures. -/
theorem amendment_cures (r : Reassertion) (h1 : r.prior = .withoutPrejudice)
    (h2 : r.otherDefendantsPending = true) (h3 : r.certificateAttached = true)
    (h4 : r.inNewSuit = false) : meetsFilingRequirement r = some true := by
  simp [meetsFilingRequirement, h1, h2, h3, h4]

/-! ## The reading *Zody* rejected -/

/-- The court of appeals in *Zody*: the affiant must also hold each designation
the defendant holds (there, windstorm qualified inspector). -/
def designationReading (c : Claim) (a : Affiant) : Bool :=
  qualified c a && c.defendantDesignations.all a.designations.contains

/-- It asks strictly more than the statute. -/
theorem designationReading_stronger :
    (∀ c a, designationReading c a = true → qualified c a = true) ∧
    ∃ c a, qualified c a = true ∧ designationReading c a = false := by
  refine ⟨fun c a h => ?_, ?_⟩
  · simp only [designationReading, Bool.and_eq_true] at h
    exact h.1
  · exact ⟨{ commenced := ⟨800000⟩, defendant := .professionalEngineer,
             defendantDesignations := [.windstormQualifiedInspector] },
           { license := .professionalEngineer, licensedInTexas := true, competent := true,
             activelyEngaged := [.engineering] }, by decide⟩

end TxLaw.Precedent.CertificateOfMerit
