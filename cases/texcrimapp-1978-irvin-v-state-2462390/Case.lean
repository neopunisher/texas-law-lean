import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1978-irvin-v-state-2462390/case.md`, formalized. -/

namespace Cases.C2462390

open CR.AppealsArrestAndStrikes CR.StatementsAndSuppression

#date "the arrest and search (17 March 1974)" (date 1974 3 17)
def obtained : Day := date 1974 3 17

/-- The motel security guard, not a peace officer. The most that could support
the arrest is carrying a pistol on premises not shown to be licensed (a
misdemeanor) and Connally's hearsay that appellant waved one in the lounge.
Nothing shows that any of it was done where the guard saw it. -/
def guardArrest : Arrest :=
  { peaceOfficer := false, offense := .classA, perceived := .nothingItself, violence := true }

/-- The same supposing the guard saw the pistol carried, with no violence
(Beaujon: no breach of the peace when he took the pistol). -/
def guardSawCarrying : Arrest :=
  { guardArrest with perceived := .theOffense, violence := false }

/-- Officer Connally's search of appellant, justified only if incident to a
lawful arrest. -/
def search : Evidence :=
  { act := .personSearch, incidentToLawfulArrest := authorized1401 guardArrest }

#rules guardArrest
#rules search

#claim "The security guard's arrest was not authorized by art. 14.01" :
  authorized1401 guardArrest = false

#claim "A private person may not arrest for a misdemeanor seen that is no breach of the peace" :
  authorized1401 guardSawCarrying = false

#claim "The fruits of the arrest should have been excluded (art. 38.23)" :
  excludedOn obtained search = true

#rejected "Trial court: the blank pistols, keys and pens were admissible" :
  excludedOn obtained search = false

end Cases.C2462390
