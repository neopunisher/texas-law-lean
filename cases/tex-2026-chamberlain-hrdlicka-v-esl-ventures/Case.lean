import TxLaw.Cases.Harness
import TxLaw.CourtRules.JuryCharge
import TxLaw.Precedent.DirectedVerdict
import TxLaw.Precedent.OmittedElements
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2026-chamberlain-hrdlicka-v-esl-ventures/case.md`,
formalized. -/

namespace Cases.ChamberlainVEslVentures

open TxLaw.CourtRules.JuryCharge TxLaw.Precedent.DirectedVerdict

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-chamberlain-hrdlicka-v-esl-ventures", kind := .decision
    cite := "Chamberlain, Hrdlicka, White, Williams & Aughtry, P.C. v. ESL Ventures, LLC, No. 24-0825 (Tex. Dec. 4, 2026)"
    supplies := "An ambiguous order granting a directed verdict is read by the motion that asked for it when the record holds the motion, and a party that neither obtained a liability finding on its higher-fee theory nor, over objection, could have one deemed cannot recover on it."
    source := "data/raw/scotx/2026-12-04/txt/240825.txt"
    words := "We hold that ESL waived recovery under the High Fee provision because it did not obtain a finding that Chamberlain breached that provision."
    restsOn := ["TRCP-268", "TRCP-279", "818_SW2d_392", "467_SW2d_402", "784_SW2d_667",
      "838_SW2d_235"]
    alsoRelies := ["Exxon Corp. v. Emerald Oil & Gas Co., 348 S.W.3d 194 (Tex. 2011)",
      "Nall v. Plunkett, 404 S.W.3d 552 (Tex. 2013)",
      "Arnold v. Tarrant Beverage Co., 215 S.W.2d 894 (Tex. App.—Galveston 1948, writ ref'd n.r.e.)",
      "Horton v. Kan. City S. Ry. Co., 692 S.W.3d 112 (Tex. 2024)"] }

#date "the trial (no date given; before the court of appeals' 2024 decision)" (date 2024 1 1)

/-- The order as to breach of the Low Fee provision. The court of appeals found
the oral order ambiguous; it is taken as ambiguous here. -/
def lowFeeGround : Ground :=
  { orderWords := .ambiguous, motionStates := true, laterConductSuggests := true }

/-- The order as to breach of the High Fee provision: the oral motion spoke only
of the Baseline Report and the $40,000 fee. -/
def highFeeGround : Ground :=
  { orderWords := .ambiguous, motionStates := false, laterConductSuggests := true }

#rules highFeeGround

/-- Breach of the Low Fee provision, as an element of recovery: established as a
matter of law exactly if the directed verdict reached it. -/
def lowFeeBreach : Element :=
  { conclusive := reaches lowFeeGround, evidenceSupports := true }

/-- Breach by terminating after the Recommendation Report without paying the
High Fee. Chamberlain asked for the question, ESL objected, the court refused
it, and Chamberlain objected to the omission. `referable` is the choice between
the two classifications the Court did not make: an element of a partly
submitted ground (damages was submitted) or an independent ground. Some
evidence is assumed, the strongest case for ESL. -/
def highFeeBreach (referable : Bool) : Element :=
  { conclusive := reaches highFeeGround, found := false,
    referableElementFound := referable, groundSubmittedOrRequested := true,
    requestOrObjection := true, evidenceSupports := true }

#rules (highFeeBreach true)

/-- The most the Low Fee bullet can come to, on one or two projects: $40,000
for each. -/
def lowFeeCeiling (projects : Nat) : Cents := projects * 40_000_00

/-- The jury's answer. -/
def verdict : Cents := 700_000_00

/-- The largest damages the liability findings can carry: the verdict if breach
of the High Fee provision stands, else the Low Fee ceiling. -/
def ceiling (projects : Nat) : Cents :=
  if supportsJudgment (highFeeBreach true) then verdict else lowFeeCeiling projects

#claim "The directed verdict decided breach of the Low Fee provision and not of the High Fee provision" :
  reaches lowFeeGround = true ∧ reaches highFeeGround = false

#rejected "Court of appeals (reversed): the order covered liability generally, not only under the Low Fee provision" :
  reaches highFeeGround = true

#claim "So construed, the order grants nothing the motion did not ask for" :
  grantedOnUnpresentedGround lowFeeGround = false ∧
    grantedOnUnpresentedGround highFeeGround = false

#claim "Had the order covered the High Fee provision, it would have been error" :
  grantedOnUnpresentedGround { highFeeGround with orderWords := .covers } = true

#claim "Breach of the Low Fee provision supports a judgment" :
  supportsJudgment lowFeeBreach = true

#claim "ESL cannot recover under the High Fee provision, whether the omission is of an element or of a ground" :
  supportsJudgment (highFeeBreach true) = false ∧ supportsJudgment (highFeeBreach false) = false

#rejected "Court of appeals (reversed): High Fee liability could rest on the jury's damages answer" :
  supportsJudgment (highFeeBreach true) = true

#claim "The $700,000 award cannot stand: it exceeds what the Low Fee provision allows even on two projects" :
  ceiling 2 < verdict

end Cases.ChamberlainVEslVentures
