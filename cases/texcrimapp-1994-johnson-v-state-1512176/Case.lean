import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1994-johnson-v-state-1512176/case.md`, formalized. -/

namespace Cases.C1512176

open TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules.CR.StatementsAndSuppression

#date "the statement was made" (date 1990 8 30)
def statementDay : Day := date 1990 8 30
def orderDay : Day := date 1991 6 3

def suppression : Order := { kind := .grantsSuppression }

def notice : Notice := { filed := date 1991 6 10, certified := some (date 1991 6 10) }

/-- The statement after a warrantless arrest without probable cause, with the
arrest warrant signed in between. -/
def statement : Evidence :=
  { act := .arrest, offenseInView := false, interveningEvent := true }

#rules suppression notice orderDay

#rules statement statementDay

#claim "The State could appeal the suppression order on its certification" :
  mayAppeal orderDay suppression notice = true

#claim "Art. 38.23 did not exclude the statement: the taint was attenuated" :
  excludedOn statementDay statement = false

end Cases.C1512176
