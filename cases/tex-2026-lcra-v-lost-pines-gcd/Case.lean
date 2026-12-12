import TxLaw.Cases.Harness
import TxLaw.Rules.WA.GroundwaterPermitFinality
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.WA.GroundwaterPermitFinality

/-! Lower Colorado River Authority v. Lost Pines Groundwater Conservation
District, No. 24-0958 (Tex. Dec. 4, 2026). The facts of `case.md`,
formalized. -/

namespace Cases.Tex2026LcraLostPines

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-lcra-v-lost-pines-gcd", kind := .decision
    cite := "Lower Colo. River Auth. v. Lost Pines Groundwater Conservation Dist., No. 24-0958 (Tex. Dec. 4, 2026)"
    supplies := "Water Code § 36.416(a) applies the APA only to the hearing SOAH conducts; the Water Code governs when the board's decision is final."
    source := "data/raw/scotx/2026-12-04/txt/240958.txt"
    words := "Section 36.416(a) does not make the APA’s finality provisions applicable to those later board proceedings, so the Water Code’s finality provisions remain controlling."
    restsOn := ["WA-36.251", "WA-36.412", "WA-36.413", "WA-36.416", "WA-36.4165", "WA-36.418",
      "GV-2001.146"]
    alsoRelies := ["Cockrell Inv. Partners, L.P. v. Middle Pecos GCD, 731 S.W.3d 331, 337 (Tex. 2026)",
      "Tex. Dep't of Transp. v. York, 284 S.W.3d 844, 846 (Tex. 2009)"] }

#date "the board's first decision" (date 2021 11 15)

/-- The application date is not stated (any date before the 2021 decision puts
it under the law before H.B. 1971). The day of the first request for rehearing
is not stated either: 6 December 2021 stands in. Under the former § 36.412 the
time to request rehearing ran from the board's findings and conclusions, whose
date is not stated, so `filingPeriodEnds` is a placeholder that is not read
when a request was filed. -/
def lcra : Decision :=
  { soahContracted := true
    applicationSubmitted := date 2021 1 1
    signed := date 2021 11 15
    filingPeriodEnds := date 2021 12 6
    requestFiled := some (date 2021 12 6)
    boardActed := some ⟨date 2022 2 16, true⟩
    renderedAfterRehearing := some (date 2022 5 18) }

/-- The petition for judicial review. -/
def suit : Day := date 2022 7 8

#rules lcra suit

#claim "The board's 16 February grant of rehearing was in time" :
  actionInTime lcra .theHearingOnly = true

#claim "That holds for any request day from 18 November 2021 to the day of the grant" :
  (List.range 91).all (fun k =>
    actionInTime { lcra with requestFiled := some ⟨(date 2021 11 18).n + k⟩ } .theHearingOnly)
  = true

#claim "The first decision did not become final at the APA's 55th day" :
  finalOn lcra .theHearingOnly ≠ some (lcra.signed.n + 55)

#rejected "Court of appeals: the suit was filed after the 60-day window had closed" :
  suitTiming lcra suit .theHearingOnly = .late

#claim "On the court of appeals' reading it would have been late, as LCRA did not dispute" :
  suitTiming lcra suit .wholeProceeding = .late

-- Not a holding: § 36.4165(e), which the opinion cites in a footnote, was added
-- in 2023 and does not reach this application.
example : rehearingDecisionDeadline lcra = none := by decide

end Cases.Tex2026LcraLostPines
