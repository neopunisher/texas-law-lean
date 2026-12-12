import TxLaw.Cases.Harness
import TxLaw.Precedent.WillSpeaksAtDeath
import TxLaw.Precedent.RemedialExclusivity
import TxLaw.Rules.PR.JudicialTrustModification
open TxLaw.Rules TxLaw.Cases TxLaw.Precedent

/-! Estate of Long, No. 25-0601 (Tex. Dec. 4, 2026). The facts of `case.md`,
formalized. -/

namespace Cases.Tex2026EstateOfLong

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-estate-of-long", kind := .decision
    cite := "Estate of Long, No. 25-0601 (Tex. Dec. 4, 2026)"
    supplies := "Whether a will's named beneficiary exists at death is decided on relevant evidence beyond the four corners, though the will is unambiguous; on the briefing the Court was not persuaded that § 112.054 makes a decree the only way to continue a trust."
    source := "data/raw/scotx/2026-12-04/txt/250601.txt"
    words := "when parties dispute whether a will’s beneficiary continues to exist upon the testator’s death, courts must consider relevant evidence beyond the four corners."
    restsOn := ["35_SW3d_636", "650_SW3d_428__6478920", "PR-112.054", "GV-311.016"]
    alsoRelies := ["Stephens v. Beard, 485 S.W.3d 914, 918 (Tex. 2016)",
      "Shriner's Hosp. for Crippled Child. of Tex. v. Stahl, 610 S.W.2d 147, 150 (Tex. 1980)",
      "White v. Taylor, 286 S.W.2d 925, 926 (Tex. 1956)",
      "Stewart v. Selder, 473 S.W.2d 3, 6 (Tex. 1971)"] }

#date "Charles Long's death (2020; day not stated)" (date 2020 1 1)

/-- The trustees' evidence that the trusts were continued and still operate. -/
def continuation : WillSpeaksAtDeath.Offer :=
  { ambiguous := false, purpose := .factsAtDeath }

#rules continuation

#claim "The evidence of continuation must be considered although the will is unambiguous" :
  WillSpeaksAtDeath.mayConsider continuation = true

#rejected "Court of appeals: without an ambiguity the competing evidence cannot be considered" :
  WillSpeaksAtDeath.mayConsider continuation = false

#claim "The same evidence offered to change what the words mean would stay out" :
  WillSpeaksAtDeath.mayConsider { continuation with purpose := .meaningOfWords } = false

/-- § 112.054(a), (b-1): "a court may order". -/
def section112_054 : RemedialExclusivity.Authorization :=
  { use := { word := .may } }

#rules section112_054

#rejected "Zazulak: § 112.054 gives courts exclusive authority to continue a trust" :
  RemedialExclusivity.displacesOtherMechanisms section112_054 = true

#claim "'May' there grants permission" :
  TxLaw.Rules.GV.CodeConstructionWords.effect section112_054.use = .permission

end Cases.Tex2026EstateOfLong
