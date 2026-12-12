import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CivilLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1996-sv-v-rv-1517134/case.md`, formalized. -/

namespace Cases.C1517134

open CP.CivilLimitations

#date "suit was filed (R.'s intervention)" (date 1991 2 19)

/-- R.'s negligence claim: personal injury, accrued (legal injury rule) no later
than the last day before her eighteenth birthday, 15 October 1988. The conduct
flags of § 16.0045 are off: the section was not enacted until 1995. -/
def rv : Facts :=
  { claim := { action := .personalInjury }, start := ⟨1988, 10, 14⟩,
    disabilities := [.minor ⟨1988, 10, 15⟩] }

def filed : CP.CivilLimitations.Date := ⟨1991, 2, 19⟩

#rules rv

#claim "The last day to sue was 15 October 1990 (two years from the 18th birthday)" :
  lastDay rv = some ⟨1990, 10, 15⟩

#claim "Suit filed on 19 February 1991 was out of time" :
  (lastDay rv).map (fun last => decide (filed ≤ last)) = some false

end Cases.C1517134
