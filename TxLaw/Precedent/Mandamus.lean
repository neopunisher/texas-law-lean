import TxLaw.Authority

/-!
# Mandamus: the two requirements

*Walker v. Packer*, 827 S.W.2d 833 (Tex. 1992), and *In re Prudential
Insurance Co. of America*, 148 S.W.3d 124 (Tex. 2004). The writ issues to
correct a clear abuse of discretion for which there is no adequate remedy by
appeal. Whether an appeal is "adequate" is a balance of benefits against
detriments (*Prudential*), which the court strikes: it is an input here, not
computed.
-/

namespace TxLaw.Precedent.Mandamus

open TxLaw.Authority

def walker : Node :=
  { key := "827_SW2d_833", kind := .precedent
    cite := "Walker v. Packer, 827 S.W.2d 833, 839-40 (Tex. 1992)"
    supplies := "Mandamus issues to correct a clear abuse of discretion or the violation of a duty imposed by law when there is no other adequate remedy by law; a clear failure to analyze or apply the law correctly is an abuse of discretion."
    source := "data/raw/scotx/precedents/827_SW2d_833.txt"
    words := "a clear failure by the trial court to analyze or apply the law correctly will constitute an abuse of discretion"
    alsoRelies := ["Johnson v. Fourth Court of Appeals, 700 S.W.2d 916 (Tex. 1985)"] }

def prudential : Node :=
  { key := "148_SW3d_124", kind := .precedent
    cite := "In re Prudential Ins. Co. of Am., 148 S.W.3d 124, 135-36 (Tex. 2004)"
    supplies := "An appellate remedy is adequate when the benefits of mandamus review are outweighed by its detriments."
    source := "data/raw/scotx/precedents/148_SW3d_124.txt"
    words := "benefits to mandamus review are outweighed by the detriments"
    restsOn := ["827_SW2d_833"] }

/-- What a court asked for mandamus decides about the order under review. -/
structure Facts where
  /-- The decision was so arbitrary and unreasonable as to amount to a clear and
  prejudicial error of law. -/
  arbitrary : Bool := false
  /-- The trial court clearly failed to analyze or apply the law correctly. -/
  misappliedLaw : Bool := false
  /-- The benefits of reviewing now outweigh the detriments, so an appeal is not
  an adequate remedy (*Prudential*). -/
  benefitsOutweighDetriments : Bool := false

/-- *Walker*'s first requirement. -/
def abuseOfDiscretion (f : Facts) : Bool := f.arbitrary || f.misappliedLaw

/-- *Walker*'s second requirement, as *Prudential* reads "adequate". -/
def adequateRemedyByAppeal (f : Facts) : Bool := !f.benefitsOutweighDetriments

/-- Both requirements, for the abuse-of-discretion ground. *Walker*'s other
ground, violation of a duty imposed by law, is not modelled. -/
def writIssues (f : Facts) : Bool := abuseOfDiscretion f && !adequateRemedyByAppeal f

theorem no_abuse_no_writ (f : Facts) (h : abuseOfDiscretion f = false) : writIssues f = false := by
  simp [writIssues, h]

theorem adequate_appeal_no_writ (f : Facts) (h : adequateRemedyByAppeal f = true) :
    writIssues f = false := by
  simp [writIssues, h]

end TxLaw.Precedent.Mandamus
