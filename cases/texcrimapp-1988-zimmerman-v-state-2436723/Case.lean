import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2436723

#date "the letter was written" (date 1977 7 9)
def written : Day := date 1977 7 9

/-- A letter to his wife, written by him in jail, asked for by no one; no
warnings on it. -/
def letter : Statement :=
  { medium := .written,
    listener := .privatePerson,
    prompt := .volunteered,
    custody := { formallyArrested := true },
    writing := { ownHandwriting := true, showsWarnings := false, showsWaiver := false } }

#rules letter written

#claim "The letter was inadmissible under art. 38.22 as it stood before 29 August 1977" :
  admissibleOn written letter = false

#claim "Because it was made in custody, though not by interrogation" :
  barsOn written letter = [.custodialConfession1965]

#claim "Under the 1977 amendment the same letter would have been admissible" :
  admissibleOn (date 1977 8 29) letter = true

end Cases.C2436723
