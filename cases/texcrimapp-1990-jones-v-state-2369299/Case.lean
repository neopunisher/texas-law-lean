import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2369299

#date "the DWI videotape was made (year approximate; see case.md)" (date 1984 1 1)
def made : Day := date 1984 1 1

def arrested : Custody := { formallyArrested := true, atPoliceStation := true }

/-- "If I wanted to do this, I would have gone into the Marine Corps ... you all
are going to get me big time." Said, unasked, while being told to walk the line,
after she had asked for a lawyer. -/
def remark : Statement :=
  { prompt := .volunteered,
    custody := arrested,
    warnings := Warnings.full,
    recording := some {},
    invocation := .lawyerClear,
    questionedAfterInvocation := true }

/-- "No", to the officer's question whether she knew what a field sobriety test
is, asked after her request for a lawyer. -/
def answer : Statement := { remark with prompt := .attendantToArrest }

#rules answer made

#claim "Art. 38.22 does not reach a remark not drawn by interrogation" :
  statutoryBars made remark = []

#claim "Her volunteered remarks on the tape were admissible despite her request for counsel" :
  admissibleOn made remark = true

#claim "Her answers to sobriety-test queries were admissible: not interrogation" :
  admissibleOn made answer = true

end Cases.C2369299
