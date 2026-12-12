import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1789280

#date "the order was signed (a few days after 21 May 2007; stand-in)" (date 2007 5 24)
def entered : Day := date 2007 5 24

/-- The order granting a "Directed Verdict" and dismissing the cause with
prejudice, after the jury was sworn. -/
def order : Order :=
  { kind := .dismissesCharge, findsEvidenceInsufficient := true, jurySworn := true }

/-- The State's notice (date not stated). -/
def notice : Notice := { filed := date 2007 5 30 }

#rules order notice entered

#claim "The State may not appeal the order, even read as a dismissal of the indictment" :
  appealableOrder entered order notice = false

end Cases.C1789280
