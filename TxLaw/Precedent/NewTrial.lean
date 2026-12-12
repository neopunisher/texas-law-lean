import TxLaw.Precedent.Mandamus

/-!
# A new trial after a verdict, and the negligence verdict it sets aside

* *In re Columbia Medical Center of Las Colinas, Subsidiary, L.P.*, 290 S.W.3d
  204 (Tex. 2009): the trial court must give its reasons and may not substitute
  its views for the jury's without a valid basis.
* *In re Rudolph Automotive, LLC*, 674 S.W.3d 289 (Tex. 2023): the reasons are
  reviewed on the merits; one resting on legal error or without record support
  is corrected by mandamus. An order that says the jury departed from its
  function must show why no rational jury could have decided as this one did.
* *Golden Eagle Archery, Inc. v. Jackson*, 116 S.W.3d 757 (Tex. 2003): the jury
  alone judges credibility and weight.
* *Bustamante v. Ponte*, 529 S.W.3d 447 (Tex. 2017): the elements of
  negligence.
-/

namespace TxLaw.Precedent.NewTrial

open TxLaw.Authority
open TxLaw.Precedent

def goldenEagle : Node :=
  { key := "116_SW3d_757", kind := .precedent
    cite := "Golden Eagle Archery, Inc. v. Jackson, 116 S.W.3d 757, 761 (Tex. 2003)"
    supplies := "The jury is the sole judge of the credibility of witnesses and the weight of their testimony."
    source := "data/raw/scotx/precedents/116_SW3d_757.txt"
    words := "the jury is the sole judge of the credibility of witnesses and the weight to be given to their testimony" }

def columbia : Node :=
  { key := "290_SW3d_204", kind := .precedent
    cite := "In re Columbia Med. Ctr. of Las Colinas, 290 S.W.3d 204, 212-13 (Tex. 2009)"
    supplies := "A new-trial order after a verdict must give understandable, reasonably specific reasons; the judge may not substitute his views for the jury's without a valid basis."
    source := "data/raw/scotx/precedents/290_SW3d_204.txt"
    words := "such discretion should not, and does not, permit a trial judge to substitute his or her own views for that of the jury without a valid basis." }

def rudolph : Node :=
  { key := "674_SW3d_289", kind := .precedent
    cite := "In re Rudolph Auto., LLC, 674 S.W.3d 289, 299-305, 310-12 (Tex. 2023)"
    supplies := "A new-trial order resting on legal error or lacking record support is set aside by mandamus; one that says the jury departed from its function must show why no rational jury could have decided as this one did; jurors are presumed, absent a compelling rebuttal, to follow curative instructions."
    source := "data/raw/scotx/precedents/674_SW3d_289.txt"
    words := "if the order is predicated on legal error or lacks record support, mandamus should issue to require the withdrawal of the new-trial order."
    restsOn := ["290_SW3d_204", "116_SW3d_757"]
    alsoRelies := ["In re Toyota Motor Sales, U.S.A., Inc., 407 S.W.3d 746 (Tex. 2013)",
      "In re Bent, 487 S.W.3d 170 (Tex. 2016)"] }

def bustamante : Node :=
  { key := "529_SW3d_447", kind := .precedent
    cite := "Bustamante v. Ponte, 529 S.W.3d 447, 456-57 (Tex. 2017)"
    supplies := "Negligence requires a duty, a breach and damages proximately caused: cause in fact as a substantial factor without which the harm would not have occurred, and foreseeability."
    source := "data/raw/scotx/precedents/529_SW3d_447.txt"
    words := "a legal duty, a breach of that duty, and damages proximately caused by the breach"
    alsoRelies := ["IHS Cedars Treatment Ctr. of DeSoto, Tex., Inc. v. Mason, 143 S.W.3d 794 (Tex. 2004)"] }

/-! ## What the evidence compels (*Golden Eagle*, *Bustamante*) -/

/-- The evidence on one element. -/
structure Proof where
  /-- There is evidence for it. -/
  supporting : Bool
  /-- There is probative evidence against it that a jury could credit. -/
  controverting : Bool

/-- Undisputed: something supports it and nothing controverts it. Weighing
conflicting evidence is the jury's. -/
def undisputed (p : Proof) : Bool := p.supporting && !p.controverting

theorem battle_of_experts_is_for_the_jury (s : Bool) : undisputed ⟨s, true⟩ = false := by
  cases s <;> rfl

/-- The elements the plaintiff must prove by a preponderance. -/
structure Negligence where
  duty : Proof
  breach : Proof
  /-- A substantial factor without which the harm would not have occurred. -/
  causeInFact : Proof
  foreseeability : Proof

/-- The evidence leaves the jury no rational way to answer against the
plaintiff: every element is undisputed. (Conclusive evidence can also be
evidence a jury could not reject although disputed; that is not modeled.) -/
def conclusive (n : Negligence) : Bool :=
  undisputed n.duty && undisputed n.breach && undisputed n.causeInFact
    && undisputed n.foreseeability

/-- A "no" verdict is one a rational jury could give. -/
def noAnswerRational (n : Negligence) : Bool := !conclusive n

theorem disputed_breach_leaves_no (n : Negligence) (h : n.breach.controverting = true) :
    noAnswerRational n = true := by
  simp [noAnswerRational, conclusive, undisputed, h]

theorem disputed_causation_leaves_no (n : Negligence) (h : n.causeInFact.controverting = true) :
    noAnswerRational n = true := by
  simp [noAnswerRational, conclusive, undisputed, h]

/-! ## Review of the order (*Columbia*, *Rudolph*) -/

/-- A reason a new-trial order gives for setting a verdict aside. -/
structure Reason where
  /-- Understandable and reasonably specific (facial validity). -/
  facial : Bool
  /-- What it says about the evidence is borne out by the record. -/
  recordSupports : Bool
  restsOnLegalError : Bool := false

/-- The reason survives review of the merits. -/
def survivesMerits (r : Reason) : Bool := r.recordSupports && !r.restsOnLegalError

/-- The reason will carry the order. -/
def carries (r : Reason) : Bool := r.facial && survivesMerits r

/-- A reason without record support does not carry the order, however clearly
it is written. -/
theorem facial_is_not_enough (e : Bool) : carries ⟨true, false, e⟩ = false := by
  cases e <;> rfl

/-- Both of *Walker*'s requirements for a new-trial order, as *Rudolph* (mandamus
"should issue") applies them: an order whose reason fails is an abuse of
discretion, and appeal does not repair a lost verdict. Both are built in. -/
def mandamusFacts (r : Reason) : Mandamus.Facts :=
  { misappliedLaw := !carries r, benefitsOutweighDetriments := !carries r }

theorem writ_iff_reason_fails (r : Reason) :
    Mandamus.writIssues (mandamusFacts r) = !carries r := by
  unfold mandamusFacts Mandamus.writIssues Mandamus.abuseOfDiscretion
    Mandamus.adequateRemedyByAppeal
  cases carries r <;> rfl

end TxLaw.Precedent.NewTrial
