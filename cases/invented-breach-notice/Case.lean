import TxLaw.Cases.Harness
import TxLaw.Rules.BC.BreachNotice
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.BC.BreachNotice

/-! The facts of `cases/invented-breach-notice/case.md`, formalized.
An invented example, not a decided case. -/

namespace Cases.InventedBreachNotice

#date "the business determines the breach occurred (invented)" (date 2026 2 2)

def determined : Day := date 2026 2 2
def business : Holder := {}
def table : Record := { name := true, ssn := true }
def copied : Acquisition := {}
def laptop : Record := { name := true, ssn := true, nameEncrypted := true, itemsEncrypted := true }
def newsletter : Record := { name := true, accessCode := true }

#rules business table copied determined

#claim "The copied table is a breach the people must be told of" :
  mustNotifyIndividuals business table copied = true

#claim "The people must be told by 3 April" :
  (individualNoticeBy determined = some (date 2026 4 3)) = true

#claim "300 Texans: the attorney general must be told" : mustNotifyAg business table copied determined 300 = true

#claim "and by 4 March" : (agNoticeBy determined = some (date 2026 3 4)) = true

#claim "The encrypted laptop without the key is no breach" : breach laptop copied = false

#claim "300 people: no notice to consumer reporting agencies" :
  mustNotifyConsumerReportingAgencies 300 = false

#claim "The newsletter table is not sensitive personal information" :
  breach newsletter copied = false

end Cases.InventedBreachNotice
