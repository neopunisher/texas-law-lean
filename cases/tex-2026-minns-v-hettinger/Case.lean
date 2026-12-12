import TxLaw.Cases.Harness
import TxLaw.Precedent.TcpaApplicability
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP TxLaw.Rules.CP.TcpaProtectedActivity
open TxLaw.Precedent.TcpaApplicability

/-! The facts of `cases/tex-2026-minns-v-hettinger/case.md`, formalized. -/

namespace Cases.MinnsVHettinger

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-minns-v-hettinger", kind := .decision
    cite := "Minns v. Hettinger, Nos. 25-0897, 25-0948 (Tex. Dec. 4, 2026) (per curiam)"
    supplies := "A report to the government that someone defrauded it is a matter of public concern and petitioning activity; a suit over the report is within the TCPA whatever the speaker's motive."
    source := "data/raw/scotx/2026-12-04/txt/250897_250948pc.txt"
    words := "A report to the government that someone has defrauded the government, such as the report that Kelly and Minns made to the SBA, is almost by definition a matter of public concern."
    restsOn := ["CP-27.001", "CP-27.005", "CP-27.006", "462_SW3d_507", "526_SW3d_462",
      "735_SW3d_702"]
    alsoRelies := ["D Mag. Partners, L.P. v. Rosenthal, 529 S.W.3d 429 (Tex. 2017)",
      "ExxonMobil Pipeline Co. v. Coleman, 512 S.W.3d 895 (Tex. 2017)",
      "McLane Champions, LLC v. Hous. Baseball Partners LLC, 671 S.W.3d 907 (Tex. 2023)",
      "Creative Oil & Gas, LLC v. Lona Hills Ranch, LLC, 591 S.W.3d 127 (Tex. 2019)"] }

#date "the statements (undated; about COVID-19 SBA loans, so 2020 or later)" (date 2020 3 27)

/-- This decision's own step: a report to the government of a fraud on the
government is a matter of public concern. -/
def fraudReportConcernsPublic (madeToGovernment allegesFraudOnGovernment : Bool) : Bool :=
  madeToGovernment && allegesFraudOnGovernment

/-- Kelly's and Minns's statements to the SBA employee, as Andrew's petition
pleads them: not public, and (Andrew says) made only to harm him. That the SBA
was reasonably likely to review them is the Court's finding. -/
def report : Communication :=
  { regardsPublicSubject := fraudReportConcernsPublic true true
    likelyToEncourageReview := true
    madePublicly := false
    meantOnlyToHarm := true }

/-- Andrew's defamation suit names the statements as the tort. -/
def suit : Suit := { assertsItIsTortious := true }

#rules report

#claim "The reports to the SBA were an exercise of the right of free speech (§ 27.001(3))" :
  s001_3 report = true

#claim "They were also an exercise of the right to petition (§ 27.001(4)(C))" :
  s001_4 report = true

#claim "Andrew's suit is based on or in response to them" : basedOn suit = true

#claim "The TCPA applies on Andrew's pleadings alone, even if the movants' affidavits are incompetent" :
  applicabilityShown (pleadingsShowCovered report suit) true false = true

#claim "Applicability does not decide the motions: absent a prima facie case they are granted, with one they are denied (left to the court of appeals)" :
  TcpaMotionTimeline.dismiss (showing report (basedOn suit)) = true ∧
  TcpaMotionTimeline.dismiss { showing report (basedOn suit) with primaFacie := true } = false

#rejected "Court of appeals (reversed): neither Kelly nor Minns showed that the TCPA applies" :
  applicabilityShown (pleadingsShowCovered report suit) true false = false

#rejected "Court of appeals: the statements were no matter of public concern" :
  s001_7 report = false

#rejected "Andrew: a motive solely to harm takes the report outside the TCPA" :
  s001_3 { report with meantOnlyToHarm := true } = false

end Cases.MinnsVHettinger
