import TxLaw.Cases.Harness
import TxLaw.Rules.BC.TelephoneSolicitation
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.BC.TelephoneSolicitation

/-! The facts of `cases/texapp-2011-first-national-collection-v-walker/case.md`, formalized. -/

namespace Cases.TexappFirstNationalCollectionVWalker

#date "the calls were made (2008)" (date 2008 1 15)

/-- A debt-collection call to a mobile phone: no sale. -/
def call : ChargedMessage := { forSale := false, knownChargedMobile := true }

#rules call

#claim "The private action lies for a violation of 47 U.S.C. § 227" :
  privateActionFor (date 2008 1 15) true call = true

#claim "Not decided by the court: a collection call is no offense under ch. 305 subch. A" :
  offense305 call = none

#claim "Statutory damages on 98 calls: $49,000" :
  damages305 (countableCalls true 98 4) 0 = 49_000_00

#claim "With the increase for willful and knowing calls: $147,000, the judgment affirmed" :
  maxDamages305 (countableCalls true 98 4) 0 true = 147_000_00

#rejected "Collector: only calls shown to have been received count" :
  countableCalls true 98 4 = countableByWords 4

#claim "Not decided by the court: on the words 'receives a communication' alone, $2,000" :
  damages305 (countableByWords 4) 0 = 2_000_00

end Cases.TexappFirstNationalCollectionVWalker
