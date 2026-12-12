import TxLaw.Cases.Harness
import TxLaw.CourtRules.Rule91a
import TxLaw.Precedent.PremisesCrime
import TxLaw.Precedent.NegligentUndertaking
open TxLaw.Rules TxLaw.Cases TxLaw.Precedent

/-! The facts of `cases/tex-2026-in-re-simon-property-group/case.md`, formalized. -/

namespace Cases.Tex2026InReSimonPropertyGroup

open TxLaw.CourtRules

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-in-re-simon-property-group", kind := .decision
    cite := "In re Simon Prop. Grp., L.P., No. 26-0023 (Tex. Dec. 4, 2026)"
    supplies := "Against a Rule 91a motion a petition must plead facts that would support a judgment; these pleaded no foreseeable and unreasonable risk of a mass shooting and no negligent-undertaking duty, so the claims had to be dismissed."
    source := "data/raw/scotx/2026-12-04/txt/260023.txt"
    words := "owed no duty to protect these plaintiffs from this horrific crime."
    restsOn := ["TRCP-91a", "GV-22.004", "595_SW3d_651", "671_SW3d_653", "735_SW3d_719__10861437",
      "972_SW2d_749", "267_SW3d_9", "517_SW3d_98", "644_SW3d_137", "450_SW3d_524",
      "827_SW2d_833", "148_SW3d_124"]
    alsoRelies := ["Walker v. Harris, 924 S.W.2d 375 (Tex. 1996)",
      "City of Dallas v. Sanchez, 494 S.W.3d 722 (Tex. 2016)",
      "In re Facebook, Inc., 625 S.W.3d 80 (Tex. 2021)",
      "In re Oncor Elec. Delivery Co., 716 S.W.3d 525 (Tex. 2025)",
      "Carden v. Minton, Bassett, Flores & Carsey, P.C., 740 S.W.3d 487 (Tex. 2026)",
      "Torrington Co. v. Stutzman, 46 S.W.3d 829 (Tex. 2000)"] }

#date "the shooting at the Allen Premium Outlets" (date 2023 5 6)

def motion : Rule91a.Motion := {}

/-! ### What the petition points to

For the calls and the property crimes, `similar` follows the Court; for
shootings elsewhere it is conceded to the plaintiffs, since the Court rejects
them for where they happened. -/

/-- Mass shootings at malls in other states, some run by Relators. -/
def otherMalls : PremisesCrime.Prior := { actualCrime := true, onOrNear := false, similar := true }

/-- Shootings in El Paso, Midland and Uvalde. -/
def otherCities : PremisesCrime.Prior := { actualCrime := true, onOrNear := false, similar := true }

/-- 3,066 calls to Allen police about the Outlets, 2020-2023. -/
def policeCalls : PremisesCrime.Prior := { actualCrime := false, onOrNear := true, similar := false }

/-- A "shooting" call to the fire department about a week before. -/
def shootingCall : PremisesCrime.Prior := { actualCrime := false, onOrNear := true, similar := false }

/-- Unspecified "violence, burglaries, and other crimes" at and around the Outlets. -/
def propertyCrimes : PremisesCrime.Prior := { actualCrime := true, onOrNear := true, similar := false }

/-- Recency, frequency and publicity are conceded to the plaintiffs: the result
does not turn on them. No direct knowledge of an imminent attack is pleaded.
Active-shooter drills are general awareness, not a prior incident. -/
def foreseeability : PremisesCrime.Foreseeability :=
  { priors := [otherMalls, otherCities, policeCalls, shootingCall, propertyCrimes],
    recentFrequentPublicised := true }

/-- The petition pleads no facts showing that the risk outweighed the burden of
preventing it (III.A.2). -/
def premises : PremisesCrime.Premises :=
  { foreseeability := foreseeability, riskOutweighsBurden := false }

#rules premises
#rules foreseeability

#claim "The pleaded facts do not make this shooting foreseeable" :
  PremisesCrime.foreseeable foreseeability = false
#rejected "Plaintiffs: shootings at other malls and in other cities made it foreseeable" :
  PremisesCrime.foreseeable
    { priors := [otherMalls, otherCities], recentFrequentPublicised := true } = true
#rejected "Plaintiffs: the police calls and the shooting call made it foreseeable" :
  PremisesCrime.foreseeable
    { priors := [policeCalls, shootingCall], recentFrequentPublicised := true } = true
#claim "Relators owed no duty to protect against this crime" :
  PremisesCrime.dutyToProtect premises = false
#claim "Even were it foreseeable there would be no duty (Part III.A.2)" :
  PremisesCrime.dutyToProtect { premises with foreseeability :=
    { priors := [], recentFrequentPublicised := false, imminentKnowledge := true } } = false

/-- Negligence, gross negligence, premises liability, and negligent hiring,
training and supervision each need that duty. Breach, causation and damage are
taken as pleaded. -/
def needsDuty : Rule91a.Claim :=
  { elements := [.facts, .facts, .facts],
    barEstablished := !PremisesCrime.dutyToProtect premises }

#claim "Negligence, gross negligence, premises liability and negligent hiring are barred" :
  Rule91a.mustDismiss motion needsDuty = true

/-! ### Negligent undertaking -/

/-- "Increased the risk of the harm to Plaintiffs": a recitation, no facts. -/
def increasedRiskPleaded : Rule91a.Support := .conclusion

/-- "Occurred because of their reliance": a recitation, no facts. -/
def reliancePleaded : Rule91a.Support := .conclusion

/-- Posting a guard, remote surveillance and the rest are pleaded as facts; the
two ways the duty arises are not. -/
def undertaking : NegligentUndertaking.Undertaking :=
  { servicesForProtection := true, affirmativeAct := true,
    increasedRisk := increasedRiskPleaded.credited,
    relianceHarm := reliancePleaded.credited }

def undertakingClaim : Rule91a.Claim :=
  { elements := [.facts, if increasedRiskPleaded.credited || reliancePleaded.credited
      then .facts else .conclusion, .facts],
    barEstablished := !NegligentUndertaking.duty undertaking }

#rules undertaking

#claim "No negligent-undertaking duty" : NegligentUndertaking.duty undertaking = false
#claim "The negligent-undertaking claim must be dismissed" :
  Rule91a.mustDismiss motion undertakingClaim = true
#rejected "Plaintiffs: fair notice and recited elements get the undertaking claim past Rule 91a" :
  Rule91a.hasBasisInLaw undertakingClaim = true

/-! ### Remedies and the writ -/

/-- All five theories against Relators. -/
def claims : List Rule91a.Claim :=
  [needsDuty, needsDuty, needsDuty, needsDuty, undertakingClaim]

/-- The Court's judgment on adequacy: early dismissal is lost for good and the
novel theory would greatly widen premises liability. -/
def benefitsOutweigh : Bool := true

#claim "Every claim goes, so the request for exemplary damages fails" :
  Rule91a.remedySurvives motion claims = false
#claim "Mandamus is conditionally granted: dismiss all claims against Relators" :
  Rule91a.mandamusIssues true (claims.any (Rule91a.mustDismiss motion)) benefitsOutweigh = true
#rejected "Trial court: deny the Rule 91a motion" :
  claims.all (fun c => !Rule91a.mustDismiss motion c) = true
#rejected "Court of appeals (and plaintiffs: not an exceptional case): no mandamus" :
  Rule91a.mandamusIssues true (claims.any (Rule91a.mustDismiss motion)) benefitsOutweigh = false

end Cases.Tex2026InReSimonPropertyGroup
