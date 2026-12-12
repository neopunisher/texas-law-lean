import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.HabeasCorpus

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1637927

#date "the district court application was filed" (date 1995 2 15)

/-- Murder, 25 years, final. -/
def murder : Judgment := { felony := true, disposition := .sentence, appealOpen := false }

/-- The complaint about the parole revocation. -/
def parole (day : Day) : Application :=
  { judgment := murder, filed := day, inCustody := true,
    claim := { attacks := .sentenceAdministration } }

/-- The stand-in filing day, named so that the claims read the text of that day. -/
def filed : Day := date 1995 2 15

#rules (parole filed) murder

#claim "The complaint belongs under art. 11.07" :
  vehicle murder = .art1107

#claim "A parolee may bring it under art. 11.07: heard, not dismissed" :
  screen1107 (parole filed) = .merits

#claim "Only the Court of Criminal Appeals may grant relief" :
  mayGrantRelief murder .courtOfCriminalAppeals = true

#claim "The district judge had no authority to grant relief" :
  mayGrantRelief murder .convictingCourt = false

#rejected "District court: it could grant relief because revocation was not final" :
  mayGrantRelief murder .convictingCourt = true

end Cases.C1637927
