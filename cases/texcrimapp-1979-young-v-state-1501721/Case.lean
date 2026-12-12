import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
import TxLaw.Rules.PE.CapitalMurder
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1979-young-v-state-1501721/case.md`, formalized. -/

namespace Cases.C1501721

open TxLaw.Rules.PE.CapitalMurder (Death b1)

#date "the offense was committed" (date 1976 5 22)

/-- What the indictment alleged: former § 19.02(a)(1), now (b)(1). -/
def indictmentCovers (d : Death) : Bool := b1 d

/-- What the voluntary manslaughter paragraph accepted: (a)(1) or (a)(2). -/
def chargeConvicts (d : Death) : Bool := b1 d || d.intendedSeriousInjury

/-- A finding the charge accepts: no intent to kill, only to injure seriously. -/
def injureOnly : Death :=
  { age := 30, intentionally := false, intendedSeriousInjury := true }

def review : Review :=
  { trial := date 1977 1 1, appealDecided := date 1979 7 18, complaint := none,
    convictsOnUnallegedTheory := chargeConvicts injureOnly && !indictmentCovers injureOnly }

#rules review

#claim "The charge reached a theory the indictment did not allege" :
  chargeConvicts injureOnly = true ∧ indictmentCovers injureOnly = false

#claim "Reversed for fundamental error without objection" :
  reversal review = some true

end Cases.C1501721
