import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.HabeasCorpus

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1624651

#date "the habeas application was filed in the district court (stand-in day)" (date 1988 1 1)

/-- Felony theft, five years probation, not revoked; the appeal was dismissed. -/
def probation : Judgment :=
  { felony := true, disposition := .communitySupervision, appealOpen := false }

/-- The application for an out-of-time appeal. -/
def writ (day : Day) : Application :=
  { judgment := probation, filed := day, inCustody := false,
    claim := { attacks := .outOfTimeAppeal } }

/-- The stand-in filing day, named so that the claims read the text of that day. -/
def filed : Day := date 1988 1 1

#rules (writ filed) probation

#claim "A probationer whose probation is unrevoked cannot proceed under art. 11.07" :
  vehicle probation ≠ .art1107

#claim "An art. 11.07 application by him is in the wrong article" :
  screen1107 (writ filed) = .wrongArticle

#claim "The district court had jurisdiction to grant the out-of-time appeal" :
  mayGrantRelief probation .convictingCourt = true

#rejected "Court of Appeals: only the Court of Criminal Appeals could grant post-conviction relief" :
  mayGrantRelief probation .convictingCourt = false

end Cases.C1624651
