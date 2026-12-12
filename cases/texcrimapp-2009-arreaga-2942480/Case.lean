import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules.PE.RepeatFelonyOffenders

/-! The facts of `cases/texcrimapp-2009-arreaga-2942480/case.md`, formalized. -/

namespace Cases.C2942480

#date "the offense was committed (stand-in)" (date 2000 1 1)

def committed : Day := date 2000 1 1

/-- A third degree felony with no enhancement. -/
def thirdDegree : Facts := { grade := .third }

#rules thirdDegree committed

#claim "Twenty years is more than a third degree felony allows" :
  punishmentOn committed thirdDegree = some (.forGrade .third)
    ∧ noShorter (maxConfinement .third) (.years 20) = false

#date "the application was filed (stand-in)" (date 2008 6 1)

def filed : Day := date 2008 6 1

/-- A first application on the same conviction, then one raising this claim
that was dismissed. -/
def app (d : Day) : Application :=
  { filed := d,
    priors :=
      [{ filed := date 2006 1 1, result := .merits },
       { filed := date 2007 1 1, result := .dismissed }],
    claim := { ground := .illegalSentence, presentedBefore := true } }

#rules (app filed)

#claim "A subsequent application: § 4 applies and an exception is needed" :
  subsequent1107 (app filed) = true

#claim "An illegal sentence may be complained of without a direct appeal" :
  cognizable filed (app filed).claim = true

end Cases.C2942480
