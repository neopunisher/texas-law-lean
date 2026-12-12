import TxLaw.Cases.Harness
import TxLaw.Precedent.CertificateOfMerit

open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CertificateOfMerit
open TxLaw.Precedent.CertificateOfMerit

/-! The facts of `cases/tex-2026-burns-v-burns-surveying/case.md`, formalized. -/

namespace Cases.Tex2026BurnsVBurnsSurveying

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-burns-v-burns-surveying", kind := .decision
    cite := "Burns v. Burns Surveying, LLC, No. 26-0493 (Tex. Dec. 4, 2026) (per curiam)"
    supplies := "Claims dismissed without prejudice for want of a certificate of merit may be reasserted by amended petition with the certificate while claims against other defendants remain pending."
    source := "data/raw/scotx/2026-12-04/txt/260493pc.txt"
    words := "Accordingly, Plaintiffs did not need to file a new lawsuit to pursue claims against Burns Surveying subject to Section 150.002. Instead, they properly amended their petition in the existing suit to assert the dismissed claims and appended the certificate of merit."
    restsOn := ["CP-150.002", "CP-150.001", "741_SW3d_67", "536_SW3d_487"] }

/-- The day the suit was filed is not in the opinion; it is taken to be after
September 1, 2023. Only that it is after June 10, 2019 matters here. -/
def commenced : Day := date 2024 1 2

#date "the action was commenced (assumed)" (date 2024 1 2)

/-- The claim against Burns Surveying, a firm of registered professional land
surveyors. -/
def surveyingClaim : Claim := { commenced, defendant := .landSurveyor }

/-- The original petition: no certificate. -/
def originalPetition : List (Affidavit × Filing) := []

/-- The second amended petition: the dismissed claims again, certificate
attached, other defendants still in the suit. -/
def secondAmended : Reassertion :=
  { prior := .withoutPrejudice, otherDefendantsPending := true, certificateAttached := true }

#rules surveyingClaim originalPetition

#claim "Burns Surveying is covered: a certificate of merit was required" :
  required surveyingClaim = true

#claim "Without one, the claims against it had to be dismissed" :
  motion surveyingClaim originalPetition = .mustDismiss

#rules secondAmended

#claim "The amended petition satisfied the contemporaneous filing requirement; no new suit was needed" :
  meetsFilingRequirement secondAmended = some true

#rejected "Court of appeals: only the original petition was the first-filed one, so amendment cannot cure" :
  meetsFilingRequirement secondAmended = some false

end Cases.Tex2026BurnsVBurnsSurveying
