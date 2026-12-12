import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-2007-miles-v-state-2938597/case.md`, formalized. -/

namespace Cases.C2938597

-- The opinion gives no date for the arrest; a stand-in before the 2006 appeal.
#date "the arrest (stand-in; not stated)" (date 2006 1 1)
def arrested : Day := date 2006 1 1

/-- Moore's arrest of Miles for driving while intoxicated. -/
def citizensArrest : Arrest :=
  { peaceOfficer := false, offense := .classB, perceived := .theOffense,
    endangersOthers := true, stillGoingOn := true }

/-- What came of that arrest, got by a private person who drove the wrong way to make it. -/
def arrestEvidence : Evidence :=
  { getter := .privatePerson, act := .arrest, offenseInView := true, brokeStatute := true }

#rules citizensArrest
#rules arrestEvidence arrested

#claim "Art. 14.01(a): the private person was authorized to arrest for DWI" :
  date 1967 8 28 ≤ arrested ∧ authorized1401 citizensArrest = true

#rejected "Appellant: Mr. Moore lacked any legal authority to arrest" :
  date 1967 8 28 ≤ arrested ∧ authorized1401 citizensArrest = false

#disputed "Art. 38.23 did not exclude the evidence despite the traffic violations"
  "art. 38.23(a) reaches evidence obtained 'by an officer or other person in violation of any provisions of the Constitution or laws'; its words excuse no traffic law a private person breaks in pursuit, and the court read them by history and purpose" :
  excludedOn arrested arrestEvidence = false

end Cases.C2938597
