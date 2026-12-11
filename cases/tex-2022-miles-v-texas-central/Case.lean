import TxLaw.Cases.Harness
import TxLaw.Rules.SD.EminentDomainLetterTemplate
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2022-miles-v-texas-central/case.md`, formalized. -/

namespace Cases.MilesVTexasCentral

open SD.EminentDomainLetterTemplate (dayOf)

#date "Texas Central Railroad acquired Chapter 131 authority (charter amended 21 Jan 2015)" (date 2015 1 21)

/-- The letter of 26 December 2012. It named Transportation Code provisions for
railroad companies but not Chapter 131. -/
def letter2012 : SD.EminentDomainLetterTemplate.Letter :=
  { mailedOn := dayOf 2012 12 26, statesAuthority := true,
    identifiesEachProvision := false, certifiedMailReturnReceipt := true }

/-- Texas Central Railroad, as to its authority as an interurban electric
railway company (Transportation Code ch. 131). Formed in December 2012 (the
day is not given; the 1st is used). It acquired that authority only when it
amended its charter on 21 January 2015. -/
def tcr : SD.EminentDomainLetterTemplate.Entity :=
  { createdOn := dayOf 2012 12 1, powerAcquiredOn := dayOf 2015 1 21,
    letters := [letter2012] }

/-- Integrated Texas Logistics, formed in 2017 (day not given). -/
def logistics : SD.EminentDomainLetterTemplate.Entity :=
  { createdOn := dayOf 2017 1 1, powerAcquiredOn := dayOf 2017 1 1 }

def dayAfterExpiry : Nat := dayOf 2013 9 2

#rules tcr SD.EminentDomainLetterTemplate.Submitted.mailed dayAfterExpiry

#claim "Texas Central Railroad's Chapter 131 eminent-domain authority did not expire in 2013 under § 2206.101" :
  SD.EminentDomainLetterTemplate.gvC .mailed tcr dayAfterExpiry = true

#claim "Texas Central Railroad is outside § 2206.101(a) as to that authority (acquired after 31 Dec 2012)" :
  SD.EminentDomainLetterTemplate.gvA tcr = false

#claim "Texas Logistics, formed in 2017, is not subject to Section 2206.101" :
  SD.EminentDomainLetterTemplate.gvA logistics = false

end Cases.MilesVTexasCentral
