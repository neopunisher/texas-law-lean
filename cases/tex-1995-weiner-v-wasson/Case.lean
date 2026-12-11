import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CivilLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1995-weiner-v-wasson/case.md`, formalized. -/

namespace Cases.WeinerVWasson

#date "the claim accrued (surgery, May 1988)" (date 1988 5 1)

/-- Wasson's malpractice claim, treated by the court as a personal-injury
claim under §§ 16.001 and 16.003 once art. 4590i § 10.01 was held
unconstitutional as applied to minors. -/
def claim : CP.CivilLimitations.Facts :=
  { claim := { action := .personalInjury },
    start := ⟨1988, 5, 1⟩, accrues := none, personalAction := true,
    disabilities := [.minor ⟨1990, 12, 16⟩] }

def filed : CP.CivilLimitations.Date := ⟨1992, 8, 25⟩

#rules claim

#claim "Two years after attaining age eighteen: last day 16 December 1992" :
  CP.CivilLimitations.lastDay claim =
    some (CP.CivilLimitations.yearsAfter ⟨1990, 12, 16⟩ 2)

#claim "Suit filed 25 August 1992 was within the period" :
  (CP.CivilLimitations.lastDay claim).map (fun d => decide (filed ≤ d)) = some true

#claim "\"file a claim before reaching age twenty\": last day 15 December 1992" :
  CP.CivilLimitations.lastDay claim = some ⟨1992, 12, 15⟩

end Cases.WeinerVWasson
