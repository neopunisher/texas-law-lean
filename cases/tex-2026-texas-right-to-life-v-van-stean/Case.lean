import TxLaw.Cases.Harness
import TxLaw.Precedent.Mootness
import TxLaw.Rules.HS.HeartbeatActLimitations
import TxLaw.Rules.CP.TcpaMotionTimeline
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP TxLaw.Rules.CP.DeclaratoryAndAbortionSuitFees
open TxLaw.Rules.HS.HeartbeatActLimitations
open TxLaw.Precedent.Mootness TxLaw.CourtRules.MootCases

/-! The facts of `cases/tex-2026-texas-right-to-life-v-van-stean/case.md`,
formalized. -/

namespace Cases.TexasRightToLifeVVanStean

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-texas-right-to-life-v-van-stean", kind := .decision
    cite := "Tex. Right to Life v. Van Stean, No. 26-0099 (Tex. Nov. 20, 2026, corrected Dec. 4, 2026) (per curiam)"
    supplies := "Where the plaintiffs concede that limitations has ended any threat of suit and the defendants say there never was standing, there is no controversy either way; withdrawn, belated or unprevailed fee claims do not keep it alive, and the court of appeals' opinion is vacated."
    source := "data/raw/scotx/2026-12-04/txt/260099pc_corrected.txt"
    words := "Whether there was never a justiciable controversy at all or there used to be one that has since evaporated, nothing remains in this case for the judiciary to resolve."
    restsOn := ["HS-171.208", "CP-27.009", "CP-30.022", "CP-37.009", "TRAP-56.2", "646_SW3d_815",
      "562_SW3d_1", "484_SW3d_924", "601_SW3d_785"]
    alsoRelies := ["State v. Zurawski, 690 S.W.3d 644 (Tex. 2024)",
      "Tex. Right to Life v. Van Stean, 702 S.W.3d 348 (Tex. 2024)"] }

#date "the fourteen suits were filed (shortly after 1 September 2021)" (date 2021 9 1)

/-- The latest day a violation could have accrued: the parties' account is that
none has occurred since the Human Life Protection Act took effect in August
2022. -/
def lastAccrual : Day := date 2022 8 31

/-- The day of the opinion. -/
def decided : Day := date 2026 11 20

/-- A threat of suit remains only while a suit would be timely. -/
def threat : Bool := s208d lastAccrual decided

/-- The case on either account of whether the plaintiffs ever had standing. -/
def controversy (hadStanding : Bool) : Controversy := ⟨hadStanding, threat⟩

/-- Plaintiffs' UDJA fee claims, withdrawn (the "nonsuit" of fees read by its
substance). -/
def plaintiffsUdja : FeeClaim := { basis := s37_009, pending := false }

/-- TRTL and Seago's UDJA request, first made after mootness was asserted. -/
def defendantsUdja : FeeClaim := { basis := s37_009, pending := true, firstRaisedAfterMoot := true }

/-- Their TCPA fees: the motion was denied, so they had not prevailed. -/
def defendantsTcpa : FeeClaim := { basis := .prevailingPartyOnly, pending := true }

/-- One of the claims against them, for § 30.022. -/
def challengeToAct : Claim :=
  { seeksDeclaratoryOrInjunctive := true, againstAbortionLawEnforcement := true }

/-- Their § 30.022 fees: prevailing only if already so before mootness. -/
def defendants30022 : FeeClaim :=
  { basis := s30_022basis, pending := true, prevailedBeforeMoot := s022b challengeToAct .pending }

def feeClaims : List FeeClaim :=
  [plaintiffsUdja, defendantsUdja, defendantsTcpa, defendants30022]

/-- Plaintiffs won below and ask for dismissal; the questions are important. -/
def appeal : MootedAppeal := { prevailingPartyMoots := true, publicImportance := true }

#rules (controversy true) feeClaims appeal

#claim "No Heartbeat Act suit on anything done up to August 2022 can now be timely" :
  s208d lastAccrual decided = false

#claim "Whether or not the plaintiffs ever had standing, no justiciable controversy remains" :
  justiciable (controversy true) = false ∧ justiciable (controversy false) = false ∧
  justiciable ⟨false, true⟩ = false

#claim "No fee claim keeps the case alive" :
  live (controversy true) feeClaims = false ∧ live (controversy false) feeClaims = false

#claim "TRTL and Seago had not prevailed under § 30.022 when the claims became moot" :
  s022b challengeToAct .pending = false

#claim "They had not prevailed under the TCPA, so it gives them no fees in this case" :
  TcpaMotionTimeline.movantFees false {} = .unavailable ∧ keepsAlive defendantsTcpa = false

#claim "The case is dismissed without argument or reaching the merits" :
  mayDismissWithoutMerits ⟨!live (controversy true) feeClaims, true⟩ = true

#claim "The court of appeals' opinion is vacated along with its judgment" :
  opinionFate appeal = .vacated

#rejected "TRTL and Seago: the plaintiffs' fee claims still keep the case from being moot" :
  keepsAlive plaintiffsUdja = true

#rejected "TRTL and Seago: their UDJA fee request prevents mootness" :
  live (controversy false) [defendantsUdja] = true

end Cases.TexasRightToLifeVVanStean
