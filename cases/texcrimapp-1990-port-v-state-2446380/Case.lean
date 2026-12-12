import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2446380

#date "the statements were made" (date 1984 6 8)
def made : Day := date 1984 6 8

def mirandaGiven : Warnings :=
  { silent := true, usedInCourt := true, lawyerPresent := true, appointedLawyer := true }

/-- On the way to the station, after ten minutes of silence and no question:
the account of shooting at her, hitting her at least twice, "maybe on the head".
Unrecorded. -/
def volunteeredAccount : Statement :=
  { prompt := .volunteered,
    custody := { formallyArrested := true },
    warnings := mirandaGiven,
    answeredAfterWarnings := true,
    assertsFactAboutOffense := true,
    factFoundTrue := true }

/-- "Yes, that is the one I used to kill her", answering whether he recognized
the pistol. The police held the pistol but had not tested it; the body had not
been found. Ballistics later showed it was the weapon. -/
def thatIsTheGun : Statement :=
  { custody := { formallyArrested := true },
    warnings := mirandaGiven,
    answeredAfterWarnings := true,
    assertsFactAboutOffense := true,
    factFoundTrue := true,
    factAlreadyKnown := false }

#rules thatIsTheGun made

#claim "§ 3(c) lifts art. 38.22 § 3(a) from the gun statement: no statutory bar" :
  statutoryBars made thatIsTheGun = []

#claim "The gun statement is admissible though unrecorded" :
  admissibleOn made thatIsTheGun = true

#claim "The volunteered account is admissible" :
  admissibleOn made volunteeredAccount = true

#rejected "Court of Appeals: the oral statement about the gun was inadmissible" :
  admissibleOn made thatIsTheGun = false

end Cases.C2446380
