import TxLaw.Cases.Harness
import TxLaw.Precedent.InsuranceLimits
import TxLaw.Precedent.Recoupment
import TxLaw.Precedent.Waiver
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2026-zurich-american-v-bnsf/case.md`, formalized. -/

namespace Cases.ZurichAmericanVBnsf

open TxLaw.Precedent.InsuranceLimits TxLaw.Precedent.Recoupment

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-zurich-american-v-bnsf", kind := .decision
    cite := "Zurich Am. Ins. Co. v. Burlington N. & Santa Fe Ry. Co., No. 25-0511 (Tex. Dec. 4, 2026)"
    supplies := "Under these policies' words, claims from prolonged asbestos exposure in the environment around one operation are one accident or occurrence in a policy period; settling claims for the limits exhausts them and ends the duty to defend; without policy language an insurer may not recoup defense costs on a unilateral reservation."
    source := "data/raw/scotx/2026-12-04/txt/250511.txt"
    words := "Applying the terms of the policies themselves, Zurich’s tender of more than $4.5 million to settle over a thousand claims against BNSF establishes that BNSF exhausted the policies’ limits. Zurich is not entitled to recoup defense costs it advanced under its unilateral reservation of rights."
    restsOn := ["242_SW3d_1", "262_SW3d_773", "881_SW2d_312", "52_SW3d_128", "246_SW3d_42"]
    alsoRelies := ["Don's Bldg. Supply, Inc. v. OneBeacon Ins. Co., 267 S.W.3d 20 (Tex. 2008)",
      "Borg-Warner Corp. v. Flores, 232 S.W.3d 765 (Tex. 2007)"] }

#date "Zurich's payment under the 2012 settlement" (date 2012 1 1)

/-- Negligent loading-dock operations: deliberate, with a release of latent
asbestos neither intended nor expected. -/
def release : Happening :=
  { intentionalTort := false, effectIntended := false, effectExpected := false }

/-- The 1965 policy. That the claims come from one unintended event, prolonged
exposure to asbestos in the environment, is the Court's judgment. -/
def policy1965 : Exposure :=
  { wording := .byAccident, happening := release, oneUnintendedEvent := true }

/-- The 1968 and 1971 policies. That the claimants met substantially the same
general conditions is the Court's judgment. -/
def policy1968 : Exposure :=
  { wording := .exposureDeemer, happening := release, sameGeneralConditions := true }

/-- $100,000 a person, $500,000 an accident or occurrence, in each policy. -/
def limits : Limits := { perPerson := 100_000_00, perEvent := 500_000_00 }

/-- Three three-year policies. -/
def policies : List PolicyTerm :=
  [{ limits, annualPeriods := 3 }, { limits, annualPeriods := 3 }, { limits, annualPeriods := 3 }]

#rules policy1965

/-- The 2012 settlement as Zurich breaks it down: $5.4 million, of which
$900,000 was defense cost. -/
def settlement : Payment :=
  { limitsTotal := totalEventLimits policies, paidForRelease := 5_400_000_00,
    defensePart := 900_000_00, releasesInsurerToo := true }

#rules settlement

/-- Letters reserving a right to repayment, met with silence while the defense
payments went on. -/
def letters : Reimbursement := { unilateralLetter := true, silentAndAccepted := true }

#rules letters

/-- The exhaustion defense as *Ulico* asks for a limitation: coverage shown,
pleaded, proved. -/
def limitation : TxLaw.Precedent.Waiver.Limitation :=
  { insuredShowedCoverage := true, pleaded := true, proved := exhausted settlement }

/-- Six claimants each with damages at the per-person limit. -/
def sixClaimants : List Cents := List.replicate 6 100_000_00

#claim "1965 policy: the claimants' exposure is one accident" : oneEvent policy1965 = true

#claim "1968 and 1971 policies: one occurrence" : oneEvent policy1968 = true

#rejected "Trial court (reversed): each claimant's exposure is a separate accident or occurrence" :
  oneEvent policy1965 = false ∨ oneEvent policy1968 = false

#claim "The $500,000 cap applies to claimants of the one event together" :
  payable limits (oneEvent policy1965) sixClaimants = 500_000_00

#claim "Liability limits across the three policies total $4.5 million" :
  totalEventLimits policies = 4_500_000_00

#claim "The settlement payments exhausted the limits, on Zurich's own split of defense and indemnity" :
  exhausted settlement = true

#claim "Zurich carried its burden on the limitation" :
  TxLaw.Precedent.Waiver.limits limitation = true

#rejected "Court of appeals (reversed): without allocation or a statement of exhaustion, Zurich did not prove it" :
  exhausted settlement = false

#claim "Zurich owes no further defense under the 1965 policy" :
  dutyToDefend true settlement = false

#rejected "BNSF: \"in addition to\" the limit keeps the duty to defend alive after exhaustion" :
  dutyToDefend true settlement = true

#claim "Zurich may not recoup the defense costs it advanced" : mayRecoup letters = false

#rejected "Zurich: BNSF's continued acceptance after the letters accepted a right to repayment" :
  mayRecoup letters = true

end Cases.ZurichAmericanVBnsf
