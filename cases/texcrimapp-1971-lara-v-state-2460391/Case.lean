import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `cases/texcrimapp-1971-lara-v-state-2460391/case.md`, formalized. -/

namespace Cases.C2460391

#date "the arrest" (date 1968 11 4)
def arrested : Day := date 1968 11 4

/-- Caught after running from the shacks; the officers saw he was under the
influence of a narcotic drug, a felony under art. 725c of the Penal Code. -/
def arrest : Arrest :=
  { peaceOfficer := true, offense := .third, perceived := .theOffense }

#rules arrest

#claim "Art. 14.01 authorized the arrest for being under the influence of a narcotic, a felony" :
  date 1967 8 28 ≤ arrested ∧ authorized1401 arrest = true

end Cases.C2460391
