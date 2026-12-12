import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CapitalMurder
import TxLaw.Rules.CR.CapitalSentencing
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE TxLaw.Rules.CR

/-! The facts of `cases/scotus-2017-buck-v-davis/case.md`, formalized. -/

namespace Cases.ScotusBuckVDavis

def committed : Day := date 1995 7 30
/-- Convicted and sentenced in May 1997; the day of the month is not used. -/
def sentencing : Day := date 1997 5 1

#date "the offense" (date 1995 7 30)

/-! ## The offense -/

/-- Two people died of their wounds in one episode; a third was shot and lived. -/
def charge : CapitalMurder.Charge :=
  { deaths := [{ age := 30, intentionally := true }, { age := 30, intentionally := true }],
    sameTransaction := true, actorAge := 30 }

#rules charge committed

#claim "Shooting two people to death in one criminal transaction is capital murder" :
  CapitalMurder.gradeOn committed charge = some .capital

/-! ## The verdict -/

/-- The jury was unanimous that he was a continuing threat and that there was not
a sufficient mitigating circumstance. -/
def verdict : CapitalSentencing.Votes := { threatYes := 12, mitigationYes := 0 }

#rules verdict committed

#claim "Those answers require a sentence of death" :
  CapitalSentencing.sentenceOn committed verdict = .death

#claim "Had even one juror not been persuaded of future danger, death could not have been imposed (the premise of the prejudice holding)" :
  ((List.range 12).all fun yes =>
    CapitalSentencing.sentenceOn committed { verdict with threatYes := yes, threatNo := 12 - yes }
      != .death) = true

#claim "With one juror doubting and the rest sure, the sentence is life: the jury cannot answer \"no\" and does not answer \"yes\"" :
  CapitalSentencing.sentenceOn committed { threatYes := 11, threatNo := 1 } = .life

/-! ## Race before the jury -/

/-- Dr. Quijano was called by the defense; the prosecutor put the race factor to
him again on cross-examination. Both pieces, as offered. -/
def onDirect (commenced : Day) : CapitalSentencing.RaceEvidence :=
  { offeredBy := .defense, toShowFutureConduct := true, proceedingCommenced := commenced }

def onCross (commenced : Day) : CapitalSentencing.RaceEvidence :=
  { onDirect commenced with offeredBy := .stateOnCross }

#rules (onDirect sentencing)

#date "the sentencing proceeding" (date 1997 5 1)

#claim "Art. 37.071 § 2(a)(2) did not yet apply at this sentencing, to either question" :
  CapitalSentencing.a2 (onDirect sentencing) = false ∧ CapitalSentencing.a2 (onCross sentencing) = false

#claim "Counterfactual, not a holding: the words in force since 2001, reading cross-examination as the State offering (an open question), would bar the cross-examination but not the testimony the defense itself put on" :
  CapitalSentencing.a2 (onCross (date 2002 1 1)) = true
    ∧ CapitalSentencing.a2 (onDirect (date 2002 1 1)) = false

end Cases.ScotusBuckVDavis
