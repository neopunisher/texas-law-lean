import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1877-ex-parte-towles-5077410/case.md`, formalized. -/

namespace Cases.C5077410

open CN.BillOfRightsAndProperty

#date "the District Court proceeding was brought (after the 1876 Constitution took effect)" (date 1876 4 18)

/-- A voter's contest of a county-seat election, carried to the District Court
under the 1875 Act.

* `injuryToPlaintiff`: he sues only as "any legal voter of the county"; the right
  given "has no reference to his property or pecuniary interest".
* `traceableToDefendant`: "there is but one party to the proceeding"; no person,
  officer or tribunal is cited to oppose him.
* `judgmentWouldRemedy`: "He does not obtain any judgment for anything, or against
  any person"; no writ of execution or possession.
* `disputeStillLive`: the county seat stays put until final adjudication. -/
def voterContest : Suit :=
  { injuryToPlaintiff := false, traceableToDefendant := false,
    judgmentWouldRemedy := false, disputeStillLive := true }

/-- The court's contrast: a suit to try the right to a salaried office that is
usurped or withheld, with contesting parties and a judgment between them. -/
def officeSuit : Suit :=
  { injuryToPlaintiff := true, traceableToDefendant := true,
    judgmentWouldRemedy := true, disputeStillLive := true }

#rules voterContest

#claim "Dismissal affirmed: the voter's contest is no case or suit the District Court can hear" :
  justiciable voterContest = false

#claim "Even counting the voter's interest, a proceeding with no opposing party and no judgment against anyone is not one" :
  justiciable { voterContest with injuryToPlaintiff := true } = false

#claim "A suit for a lucrative office wrongfully withheld is cognizable" :
  justiciable officeSuit = true

end Cases.C5077410
