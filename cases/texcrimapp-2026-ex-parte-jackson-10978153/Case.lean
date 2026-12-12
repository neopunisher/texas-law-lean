import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2026-ex-parte-jackson-10978153/case.md`, formalized. -/

namespace Cases.C10978153

#date "the offense was committed (stand-in)" (date 2003 1 1)
def committed : Day := date 2003 1 1

/-- Unlawful possession of a firearm; one usable prior felony and one state jail felony. -/
def sentencing : PE.RepeatFelonyOffenders.Facts :=
  { grade := .third, priors := [{ kind := .other }, { kind := .stateJail }] }

#rules sentencing committed

#claim "Punishment is that of a second degree felony, not habitual" :
  PE.RepeatFelonyOffenders.punishmentOn committed sentencing = some (.forGrade .second)

#claim "25 years is outside the range: a second degree felony tops out at 20" :
  maxConfinement .second = .years 20 ∧
    PE.RepeatFelonyOffenders.punishmentOn committed sentencing ≠ some (.lifeOrTerm 25)

#date "the application was received" (date 2022 3 15)
def filed : Day := date 2022 3 15

def writ (d : Day) : CR.HabeasCorpus.Application :=
  { filed := d, claim := { ground := .illegalSentence } }

#rules (writ filed)

#claim "The illegal-sentence claim is decided on its merits" :
  CR.HabeasCorpus.screen1107 (writ filed) = .merits

end Cases.C10978153
