import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
import TxLaw.Rules.GV.JuryServiceQualificationsAndPay
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1999-mayo-v-state-2278323/case.md`, formalized. -/

namespace Cases.C2278323

open TxLaw.Rules.CR.AppealsArrestAndStrikes
  (Juror Trial Side Ground challengeable challengeableOn absolutelyDisqualified groundApplies)

#date "the jury was chosen (date not stated; before the 1998 appeal)" (date 1996 1 1)
def chosen : Day := date 1996 1 1

/-- A non-capital trial (aggravated sexual assault and indecency with a child). -/
def trial : Trial := {}

/-- The juror who did not live in Tarrant County, and so was not qualified to
vote there. Nothing else about the juror is in the opinion. -/
def juror : Juror := { qualifiedVoter := false }

#rules juror trial chosen

#claim "A venireperson who does not live in the county is subject to challenge (art. 35.16(a)(1))" :
  challengeableOn chosen trial juror .defense = some true

#claim "The ground is art. 35.16(a)(1), the qualified-voter ground" :
  groundApplies trial juror .a1 = true

#claim "Art. 35.16(a)(1) may be waived: the juror is not absolutely disqualified" :
  absolutelyDisqualified trial juror = false

#rejected "Court of appeals: county citizenship is an absolute disqualification that cannot be waived" :
  absolutelyDisqualified trial juror = true

/-! ### Gov't Code § 62.102, which the court harmonized with art. 35.16 -/

/-- The county of trial. Its population matters only to the small-county
exception of § 62.102(b); Tarrant County is far above 1,000. -/
def tarrant : TxLaw.Rules.GV.JuryServiceQualificationsAndPay.Venue := { population := 1_000_000 }

/-- The same juror. The age is not stated and is filled with an adult's. -/
def nonResident : TxLaw.Rules.GV.JuryServiceQualificationsAndPay.Person :=
  { age := 30, countyResident := false, qualifiedVoterInCounty := false }

#rules tarrant nonResident

#claim "Both statutes require county residence: the non-resident fails § 62.102" :
  TxLaw.Rules.GV.JuryServiceQualificationsAndPay.qualified tarrant nonResident = false

end Cases.C2278323
