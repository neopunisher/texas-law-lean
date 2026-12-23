import TxLaw.Cases.Harness
import TxLaw.Precedent.PetitionDeadline
import TxLaw.Rules.CP.CivilLimitations

open TxLaw.Rules TxLaw.Cases
open TxLaw.CourtRules.PetitionForReview
open TxLaw.Precedent.PetitionDeadline (EnBancRules LostClaim excusedForLostClaim)

/-! The facts of `cases/tex-2026-ellis-v-prince/case.md`, formalized. -/

namespace Cases.Tex2026EllisVPrince

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-ellis-v-prince", kind := .decision
    cite := "Ellis v. Prince, No. 25-0939 (Tex. Dec. 4, 2026) (per curiam)"
    supplies := "An untimely motion for en banc reconsideration does not extend the time to petition the Supreme Court, even if filed within the court of appeals' plenary power; a late petition is not excused because a claim would be lost, at least here, and a grant on it is set aside."
    source := "data/raw/scotx/2026-12-04/txt/250939pc.txt"
    words := "Under the current rules, an untimely motion for en banc reconsideration does not extend the deadline for filing a petition for review in this Court, whether or not the motion is filed within the period of the court of appeals’ plenary power."
    restsOn := ["TRAP-4.1", "TRAP-49.1", "TRAP-49.5", "TRAP-49.9", "TRAP-53.7", "TRAP-56.1",
      "201_SW3d_667", "471_US_84"]
    alsoRelies := ["Tex. Civ. Prac. & Rem. Code §§ 16.001, 16.003",
      "Weiner v. Wasson, 900 S.W.2d 316, 321 (Tex. 1995)"] }

#date "the court of appeals rendered judgment" (date 2025 8 14)

/-- The "Emergency Motion to Vacate Judgment", denied October 13. -/
def emergencyMotion : Motion := { filed := date 2025 10 9, ruled := some (date 2025 10 13) }
/-- The "Motion for En Banc Reconsideration". The opinion gives no ruling on it. -/
def enBancMotion : Motion := { filed := date 2025 10 14, enBanc := true }
/-- The court of appeals' docket after judgment. No legal holiday falls on a
day that decides anything. -/
def appeal : Appeal := { judgment := date 2025 8 14, motions := [emergencyMotion, enBancMotion] }
def petitionFiled : Day := date 2025 10 22

/-- Ellis's argument: the emergency motion, filed while the court of appeals
had plenary power (through October 13, 60 days after judgment), worked like a
motion for en banc reconsideration under *Hartman*. -/
def ellisReading : Appeal := { appeal with motions := [{ emergencyMotion with enBanc := true }] }
def plenaryEnds : Day := date 2025 10 13

#rules appeal petitionFiled

#claim "Motions for rehearing or en banc reconsideration were due August 29" :
  rehearingDeadline appeal = date 2025 8 29

#claim "The emergency motion, even treated as a motion for rehearing, was 41 days late" :
  motionTimely appeal emergencyMotion = false ∧
    daysLate (rehearingDeadline appeal) emergencyMotion.filed = 41

#claim "The motion for en banc reconsideration was 46 days late" :
  motionTimely appeal enBancMotion = false ∧
    daysLate (rehearingDeadline appeal) enBancMotion.filed = 46

#claim "The petition was due September 29, September 28 being a Sunday" :
  petitionLastDay appeal = some (date 2025 9 29) ∧ (date 2025 9 28).weekday = 6

#claim "Filed October 22, the petition was 23 days late" :
  petitionTimely appeal petitionFiled = false ∧
    daysLate (date 2025 9 29) petitionFiled = 23

#claim "The time to seek a retroactive extension of the petition deadline had run by the day the petition was filed" :
  petitionExtensionAvailable appeal petitionFiled = false

#claim "Being late, the grant may be set aside and the petition dismissed as improvidently granted" :
  afterGrant appeal petitionFiled = .maySetAsideGrant

#claim "Time to ask the court of appeals to extend the rehearing deadline ran September 15, before anything was filed" :
  rehearingExtensionLastDay appeal = date 2025 9 15 ∧
    rehearingExtensionLastDay appeal < emergencyMotion.filed

#claim "Were there no express en banc deadline, Hartman would still apply: the motion within plenary power would move the petition deadline" :
  TxLaw.Precedent.PetitionDeadline.petitionTimely .noExpressDeadline plenaryEnds ellisReading
    petitionFiled = true

#rejected "Ellis: the motion filed within plenary power made the petition timely" :
  TxLaw.Precedent.PetitionDeadline.petitionTimely .deadline49_5 plenaryEnds ellisReading
    petitionFiled = true

/-! ### Why losing the claim does not excuse lateness -/

open TxLaw.Rules.CP.CivilLimitations in
/-- H.D.E., eight on October 18, 2024, turns 18 no earlier than October 19,
2033. The birthday is not in the opinion; this is the earliest it can be. -/
def childsClaim : Facts :=
  { claim := { action := .personalInjury }, start := date 2024 10 18,
    disabilities := [.minor (date 2033 10 19)] }

open TxLaw.Rules.CP.CivilLimitations in
/-- The same claim held by an adult. -/
def adultsClaim : Facts := { childsClaim with disabilities := [] }

#rules childsClaim

open TxLaw.Rules.CP.CivilLimitations in
#claim "Her minority keeps the claim from expiring: suit may be brought into 2035" :
  lastDay childsClaim = some (date 2035 10 19)

open TxLaw.Rules.CP.CivilLimitations in
#claim "An adult's two years would have run in October 2026, before this decision" :
  lastDay adultsClaim = some (date 2026 10 18)

open TxLaw.Rules.CP.CivilLimitations in
/-- Dismissed without prejudice, and limitations still open on December 4, 2026. -/
def lost : LostClaim :=
  { dismissedWithoutPrejudice := true
    claimSurvives := (lastDay childsClaim).any fun d => decide (date 2026 12 4 ≤ d) }

#claim "The late filing is not excused" : excusedForLostClaim lost = some false

end Cases.Tex2026EllisVPrince
