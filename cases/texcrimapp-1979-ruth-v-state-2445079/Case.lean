import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2445079

#date "the statements were made (1973; the day is not given)" (date 1973 6 1)
def made : Day := date 1973 6 1

/-- In the hospital waiting room before the appellant had said anything about
the shooting. -/
def waitingRoom : Custody := {}

/-- The same room after he said he shot the victim: probable cause had been made
known; no one had said he could or could not leave; not at a police station. -/
def afterAdmission : Custody := { probableCauseManifested := true, otherRestraintSigns := true }

/-- "I shot him but it was an accident", answering the officer's "I need to find
out what happened". -/
def admission : Statement := { custody := waitingRoom, offeredFor := .caseInChief }

/-- What he said (his refusal to go on) when the officer then asked where he got
the gun. No warnings had been given. -/
def afterwards : Statement := { custody := afterAdmission }

#rules afterwards made

#claim "The first admission, made before custody, is not kept out" :
  admissibleOn made admission = true

#claim "Former art. 38.22 bars what he said once he had admitted the shooting" :
  statutoryBars made afterwards = [.custodialConfession1965]

#claim "What he said after that, unwarned, is inadmissible" :
  admissibleOn made afterwards = false

end Cases.C2445079
