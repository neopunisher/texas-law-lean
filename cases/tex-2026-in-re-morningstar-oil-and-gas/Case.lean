import TxLaw.Cases.Harness
import TxLaw.Rules.BO.ForeignLimitedPartnershipDerivative
import TxLaw.CourtRules.DelawareCertification
import TxLaw.Precedent.Certification
import TxLaw.Precedent.DelawareDemandFutility
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2026-in-re-morningstar-oil-and-gas/case.md`,
formalized. -/

namespace Cases.InReMorningstarOilAndGas

open TxLaw.Rules.BO.ForeignLimitedPartnershipDerivative
open TxLaw.CourtRules.DelawareCertification TxLaw.Precedent.Certification
open TxLaw.Precedent.DelawareDemandFutility

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-in-re-morningstar-oil-and-gas", kind := .decision
    cite := "In re MorningStar Oil & Gas, LLC, No. 25-0557 (Tex. Dec. 4, 2026)"
    supplies := "Delaware law governs demand for a Delaware limited partnership's derivative suit; whether futility is pleaded against an entity general partner or its board, after delegation, is unsettled and is certified to the Delaware Supreme Court."
    source := "data/raw/scotx/2026-12-04/txt/250557.txt"
    words := "Pursuant to Rule 41 of the Delaware Supreme Court, we ask that Court to accept certification of this unsettled legal question"
    restsOn := ["BO-153.412", "DEL-6-17-1001", "DEL-6-17-1003", "DEL-6-17-403c",
      "2020_WL_756965", "2026_WL_874818", "955_SW2d_853", "DEL-SCT-R-41"]
    alsoRelies := ["United Food & Com. Workers Union v. Zuckerberg, 262 A.3d 1034 (Del. 2021)",
      "Lipman v. GPB Cap. Holdings LLC, 2020 WL 6778781 (Del. Ch.)",
      "Meyer v. Hatteras Inv. Partners, L.P., 2025 WL 2901008 (N.C. Super. Ct.)",
      "Connolly v. Gasmire, 257 S.W.3d 831 (Tex. App.—Dallas 2008, no pet.)"] }

#date "the derivative counterclaim (after the 2023 offering; no date given)" (date 2024 1 1)

/-- TXO Partners, L.P. is a Delaware limited partnership. -/
def txo : Proceeding := { foreign := true }

#rules txo

/-- Vennerberg made no demand. That futility is adequately pleaded as to TXO GP
as an entity is apparently undisputed; no court has measured the pleading
against TXO GP's board. -/
def pleading : Pleading := { entityFutility := true, boardMajorityFutility := none }

/-- The open question, with where each answer would leave the case. -/
def question : Question :=
  { unsettled := true,
    underFirstAnswer := excused .entity pleading,
    underSecondAnswer := excused .directorByDirector pleading }

#rules question

/-- The request to Delaware. That the construction of §§ 17-403(c), 17-1001 and
17-1003 is unsettled and the answer urgent are the Court's judgments. -/
def request : Request :=
  { highestCourtOfAnotherState := true, delawareQuestionPending := true,
    beforeDecision := true, unsettledStatute := true, urgent := true }

#rules request

#claim "Delaware law governs the demand requirement" :
  lawFor txo .demand = .jurisdictionOfFormation

#claim "On an entity-level test the plaintiff may proceed, adequacy being apparently undisputed" :
  excused .entity pleading = some true

#claim "On a director-by-director test the result is not yet known" :
  excused .directorByDirector pleading = none

#claim "The unsettled question is central to the disposition" : appropriate question = true

#claim "The Delaware Supreme Court is authorized to accept the certification" :
  authorized request = true

end Cases.InReMorningstarOilAndGas
