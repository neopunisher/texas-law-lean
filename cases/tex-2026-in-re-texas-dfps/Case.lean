import TxLaw.Cases.Harness
import TxLaw.Rules.HR.ApsConfidentiality
import TxLaw.CourtRules.ElectronicDiscovery
import TxLaw.Precedent.Mandamus
import TxLaw.Precedent.ForensicDiscovery
open TxLaw.Rules TxLaw.Cases TxLaw.Precedent

/-! The facts of `cases/tex-2026-in-re-texas-dfps/case.md`, formalized. -/

namespace Cases.Tex2026InReTexasDfps

open TxLaw.Rules.HR (ApsConfidentiality.Info ApsConfidentiality.Procedure
  ApsConfidentiality.AccessOrder)
open TxLaw.CourtRules

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-in-re-texas-dfps", kind := .decision
    cite := "In re Tex. Dep't of Family & Protective Servs., No. 25-0663 (Tex. Dec. 4, 2026)"
    supplies := "Ordering an unrequested forensic examination that opens a nonparty agency's confidential database to a private examiner is a clear abuse of discretion correctable by mandamus; Weekley Homes governs direct access to a nonparty's system."
    source := "data/raw/scotx/2026-12-04/txt/250663.txt"
    words := "We hold that the trial court clearly abused its discretion by sua sponte ordering DFPS to allow a third party to conduct a forensic examination of the IMPACT system."
    restsOn := ["HR-48.101", "TRCP-171", "TRCP-192.4", "TRCP-196.4", "262_SW3d_365",
      "295_SW3d_309", "540_SW3d_562", "578_SW3d_173", "827_SW2d_833", "148_SW3d_124"] }

-- The day of the order under review is not given; Denny's motion was filed in 2024.
#date "the motion to compel" (date 2024 1 1)

/-! ### A method of discovery nobody asked for -/

/-- The motion asked for documents for in camera review; at the hearing Denny
also asked to depose employees. -/
def requested : List ForensicDiscovery.Method := [.production, .deposition]

def ordered : List ForensicDiscovery.Method :=
  [.forensicExamination, .production, .deposition]

#claim "Only the forensic examination was ordered without a request" :
  ForensicDiscovery.unrequested requested ordered = [.forensicExamination]

/-! ### Human Resources Code § 48.101 -/

/-- The examiner was not appointed a master in chancery. -/
def examiner : ElectronicDiscovery.Appointee := {}

#rules examiner

/-- Access in IMPACT cannot be limited, so the examiner would reach everything. -/
def access : ApsConfidentiality.AccessOrder :=
  { reaches := [.report, .reporterIdentity, .investigationFile]
    recipientIsArmOfCourt := ElectronicDiscovery.isMaster examiner }

/-- A motion and hearing, but the order came before any review in camera or
finding. The opinion does not discuss notice; it is entered as given, so that
the missing review alone decides. -/
def procedure : ApsConfidentiality.Procedure :=
  { motionFiled := true, hearingHeld := true, noticeToDepartment := true,
    noticeToInterestedParties := true }

#rules access procedure

#claim "The order disclosed confidential information before § 48.101(c) allowed" :
  HR.ApsConfidentiality.violates access procedure = true
#claim "No disclosure order was yet permissible" :
  HR.ApsConfidentiality.s101c procedure = false
#rejected "Denny: the examiner would act as an extension of the trial court" :
  ElectronicDiscovery.isMaster examiner = true

/-- Everything subsection (c) asks. -/
def fullProcedure : ApsConfidentiality.Procedure :=
  { motionFiled := true, hearingHeld := true, noticeToDepartment := true,
    noticeToInterestedParties := true, inCameraReview := true,
    essentialToJustice := true, noOneEndangered := true }

#disputed "Reports and reporters' identities may not be disclosed at all"
    "§ 48.101(c) speaks of 'confidential information', which (a) defines to include reports and reporter identities; only (a)(3) carries 'except as provided by this section'" :
  HR.ApsConfidentiality.s101a .report = true ∧
    HR.ApsConfidentiality.s101c fullProcedure = false

/-! ### Weekley Homes -/

def examination : ForensicDiscovery.DirectAccess :=
  { -- the second investigation's records, found in an email and produced late
    defaultEvidence := [.promptThoughLateProduction, .skepticismOrBareAllegation]
    couldRecoverDeleted := false       -- purge evidence not controverted
    examinerKnowsSystem := false       -- no evidence
    examinerQualified := false         -- no evidence
    methodLikelyToYield := false       -- no evidence
    sensitive := true
    lessIntrusiveUntried := true }     -- the depositions

#rules examination

#claim "The record does not permit the examination" :
  ForensicDiscovery.mayOrder examination = false
#rejected "Denny: the belated production showed default" :
  ForensicDiscovery.showsDefault examination.defaultEvidence = true

/-- Even with every Weekley showing made, the untried depositions would stand in
the way of searching sensitive data. -/
def otherwiseShown : ForensicDiscovery.DirectAccess :=
  { defaultEvidence := [.concreteFailure], couldRecoverDeleted := true,
    examinerKnowsSystem := true, examinerQualified := true,
    methodLikelyToYield := true, sensitive := true, lessIntrusiveUntried := true }

#claim "The depositions had to be tried first" :
  ForensicDiscovery.mayOrder otherwiseShown = false

/-! ### The writ -/

def abused : Bool :=
  !(ForensicDiscovery.unrequested requested ordered).isEmpty
    || HR.ApsConfidentiality.violates access procedure
    || !ForensicDiscovery.mayOrder examination

def review : Mandamus.Facts := ForensicDiscovery.mandamusFacts abused true true

#rules review

#claim "Mandamus is conditionally granted" : Mandamus.writIssues review = true
#claim "Being a nonparty is enough to lack an appeal" :
  Mandamus.adequateRemedyByAppeal (ForensicDiscovery.mandamusFacts abused true false) = false
#claim "So is harm from revelation that appeal cannot undo" :
  Mandamus.adequateRemedyByAppeal (ForensicDiscovery.mandamusFacts abused false true) = false

end Cases.Tex2026InReTexasDfps
