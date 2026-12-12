import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `cases/texcrimapp-1980-brown-v-state-1632475/case.md`, formalized. -/

namespace Cases.C1632475

#date "the arrest and search" (date 1975 8 24)
def arrested : Day := date 1975 8 24

/-- Shouting in a restaurant, heard by the officer: unreasonable noise, § 42.01. -/
def arrest : Arrest :=
  { peaceOfficer := true, offense := .classC, perceived := .theOffense }

#rules arrest

#claim "Art. 14.01(b): the officer was authorized to arrest for disorderly conduct" :
  date 1967 8 28 ≤ arrested ∧ authorized1401 arrest = true

end Cases.C1632475
