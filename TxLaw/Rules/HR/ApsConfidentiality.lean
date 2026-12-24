import TxLaw.Rules.Core
import TxLaw.Authority

/-!
# Human Resources Code § 48.101(a)–(c): adult protective services records

What an abuse, neglect or exploitation investigation under chapter 48 keeps
confidential, and when a court may order it disclosed. Written from the official
text, current through 2025.

**Modelled.** (a)(1)–(3): the three kinds of confidential information. (b): the
condition on any disclosure of it; the subsection names no one who is or is not
bound. (c)(1)–(3): the motion, hearing, notice, in camera review and finding a
court order needs.

Not modelled: (d), (d-1) and (e) (release by department rule to the subject, to
a court with a matter pending, to representatives), (e-1), (f)–(g-1)
(exchanges between agencies and providers); what "essential to the
administration of justice" means, taken as the court's finding. Whether a
court, or a special master it appoints, discloses anything by searching the
records itself is not said by the section; `violates` treats a recipient that is
the court's own arm as no disclosure, an assumption the Supreme Court of Texas
accepted without deciding it (*In re Tex. Dep't of Family & Protective Servs.*,
No. 25-0663, Dec. 4, 2026).

One difference between the words and that opinion: subsection (c) speaks of
"confidential information" without distinction, while the opinion says a court
may order disclosure of only the investigation files of (a)(3), and that reports
and reporters' identities "may not be disclosed at all". `s101c` follows the
words. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.HR.ApsConfidentiality

open TxLaw.Rules TxLaw.Authority

/-- The kinds of information subsection (a) lists. -/
inductive Info where
  /-- (a)(1): a report of abuse, neglect or exploitation. -/
  | report
  /-- (a)(2): who made the report. -/
  | reporterIdentity
  /-- (a)(3): files, records, communications and working papers of an
  investigation or of services that followed it. -/
  | investigationFile
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- § 48.101(a). -/
def s101a : Info → Bool
  | .other => false
  | _ => true

/-- § 48.101(b): confidential information may be disclosed only for a purpose
consistent with chapter 48 and as department or investigating state agency rule
and federal law provide. -/
def s101b (consistentWithChapter asRulesAndFederalLawProvide : Bool) : Bool :=
  consistentWithChapter && asRulesAndFederalLawProvide

/-- What has happened before a court orders disclosure. -/
structure Procedure where
  /-- (c)(1): a motion requesting release was filed. -/
  motionFiled : Bool := false
  /-- (c)(1): the request has been heard. -/
  hearingHeld : Bool := false
  /-- (c)(2): notice of the hearing was served on the department or
  investigating state agency. -/
  noticeToDepartment : Bool := false
  /-- (c)(2): and on each interested party. -/
  noticeToInterestedParties : Bool := false
  /-- (c)(3): the court has reviewed the information in camera. -/
  inCameraReview : Bool := false
  /-- (c)(3): it found disclosure essential to the administration of justice. -/
  essentialToJustice : Bool := false
  /-- (c)(3): it found disclosure will not endanger the life or safety of any
  subject of a report, reporter or participant in an investigation. -/
  noOneEndangered : Bool := false

/-- § 48.101(c): whether a court may order disclosure. -/
def s101c (p : Procedure) : Bool :=
  p.motionFiled && p.hearingHeld && p.noticeToDepartment && p.noticeToInterestedParties
    && p.inCameraReview && p.essentialToJustice && p.noOneEndangered

/-- Without the in camera review nothing else is enough. -/
theorem no_review_no_order (p : Procedure) (h : p.inCameraReview = false) : s101c p = false := by
  simp [s101c, h]

/-- A court order that lets someone reach the agency's records. -/
structure AccessOrder where
  /-- What the recipient can see under the order, not only what it is looking
  for. -/
  reaches : List Info
  /-- The recipient is the court itself, or a master in chancery appointed under
  Tex. R. Civ. P. 171. -/
  recipientIsArmOfCourt : Bool := false

/-- The order discloses confidential information that subsection (c) does not
yet allow to be disclosed. -/
def violates (o : AccessOrder) (p : Procedure) : Bool :=
  o.reaches.any s101a && !o.recipientIsArmOfCourt && !s101c p

/-- Handing an outsider anything confidential before in camera review violates
the section, whatever the outsider was sent to find. -/
theorem outsider_before_review (o : AccessOrder) (p : Procedure)
    (h : p.inCameraReview = false) (ho : o.recipientIsArmOfCourt = false)
    (i : Info) (hi : i ∈ o.reaches) (hc : s101a i = true) : violates o p = true := by
  have : o.reaches.any s101a = true := List.any_eq_true.mpr ⟨i, hi, hc⟩
  simp [violates, this, ho, no_review_no_order p h]

def cites : List (Code × String) := [(.HR, "48.101")]

#guard citesExist cites

namespace CaseLaw

/-- `violates`; the recipient that is the court's own arm. -/
def courtSearchIsNoDisclosure : OpenQuestion where
  sections := [(.HR, "48.101")]
  question := "Does a court, or a master in chancery it appoints, 'disclose' confidential \
    information under § 48.101(c) by searching the agency's records itself to find what it is \
    to review in camera?"
  assumed := "No (`violates`). The Supreme Court of Texas assumed so for the sake of argument \
    and did not decide it (No. 25-0663, Dec. 4, 2026)."

theorem courtSearchIsNoDisclosure_settled : Settled courtSearchIsNoDisclosure := sorry

end CaseLaw

def node : Node :=
  { key := "HR-48.101", kind := .statute
    cite := "Tex. Hum. Res. Code § 48.101(a), (c)"
    supplies := "Reports, reporters' identities and investigation files are confidential; a court may order disclosure only after motion, notice, hearing, in camera review and a necessity-and-safety finding."
    source := "data/derived/text/HR.jsonl"
    words := "A court may order disclosure of confidential information only if:" }

end TxLaw.Rules.HR.ApsConfidentiality
