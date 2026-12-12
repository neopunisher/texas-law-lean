import TxLaw.Cases.Harness
import TxLaw.CourtRules.Rule91a
import TxLaw.Precedent.VicariousLiability
import TxLaw.Precedent.ContractOffer
import TxLaw.Precedent.FraudReliance
import TxLaw.Precedent.UpstreamDtpa
import TxLaw.Rules.OC.ManufacturerDealerControl
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases TxLaw.Precedent

/-! The facts of `cases/tex-2026-in-re-ford-motor/case.md`, formalized. -/

namespace Cases.Tex2026InReFordMotor

open TxLaw.CourtRules
open TxLaw.Rules.OC TxLaw.Rules.BC TxLaw.Rules.PE

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-in-re-ford-motor", kind := .decision
    cite := "In re Ford Motor Co., No. 25-0865 (Tex. Dec. 4, 2026)"
    supplies := "Pleading that a manufacturer advertised its dealers and advised one about a repair states no claim against it for the dealer's conduct, and the denial of its Rule 91a motion is correctable by mandamus."
    source := "data/raw/scotx/2026-12-04/txt/250865.txt"
    words := "we hold the vicarious liability claim has no basis in law"
    restsOn := ["TRCP-91a", "671_SW3d_653", "735_SW3d_719__10861437", "561_SW3d_125",
      "OC-2301.476", "353_SW3d_128", "51_SW3d_573", "919_SW2d_644", "BC-17.45", "BC-17.50",
      "450_SW3d_524", "827_SW2d_833", "148_SW3d_124", "595_SW3d_651",
      "tex-2026-in-re-simon-property-group"]
    alsoRelies := ["Massage Heights Franchising, LLC v. Hagman, 712 S.W.3d 615 (Tex. 2025)",
      "Loaisiga v. Cerda, 379 S.W.3d 248 (Tex. 2012)",
      "Tex. Penal Code § 22.01(a)",
      "In re Oncor Elec. Delivery Co., 716 S.W.3d 525 (Tex. 2025)"] }

#date "Cweren's dealings with the dealer (2024; no day pleaded)" (date 2024 1 1)

def motion : Rule91a.Motion := {}

/-! ### Vicarious liability -/

/-- The six allegations about Ford: advertisements, pickup and delivery
advertised, advice on the clock spring, no action against the dealership,
"lures" customers, a website recommendation. -/
def fordTies : List VicariousLiability.Tie :=
  [.advertises, .advertises, .advisesOnRequest, .failsToAct, .advertises, .recommendsSomeone]

/-- The boilerplate "full authorization or ratification" paragraph is only a
conclusion, so it is what remains if no factual tie counts. -/
def link : Rule91a.Support :=
  if VicariousLiability.vicarious fordTies then .facts else .conclusion

/-- The dealer's conduct is taken as pleaded; the link to Ford is the question. -/
def vicariousClaim : Rule91a.Claim := { elements := [.facts, link] }

#claim "The allegations show no tie that makes Ford answer for the dealer" :
  VicariousLiability.vicarious fordTies = false
#claim "The vicarious liability claim has no basis in law" :
  Rule91a.mustDismiss motion vicariousClaim = true

/-- What Cweren's response to the motion asserts without pleaded facts: that Ford
violated the Code, here by controlling its own franchised dealer. -/
def fordControls : ManufacturerDealerControl.Facts :=
  { act := .operateOrControl, dealer := .franchised true }

#rules fordControls

#claim "Ford could not lawfully control the franchised Ford dealer" :
  ManufacturerDealerControl.forbidden fordControls = true
#claim "Nor lawfully act as the dealer" :
  ManufacturerDealerControl.forbidden { fordControls with act := .actAsDealer } = true

/-! ### Breach of contract -/

/-- The advertisements: inviting, but about what dealers will do. That they
could sound like a commitment is conceded to Cweren; the result does not turn
on it. -/
def advertisement : ContractOffer.Communication :=
  { fromDefendant := true, ownIntentToAct := false, soundsLikeCommitment := true }

def contractClaim : Rule91a.Claim :=
  { elements := [if ContractOffer.isOffer advertisement then .facts else .silent, .facts, .facts] }

#rules advertisement

#claim "The advertisements are no offer by Ford" :
  ContractOffer.isOffer advertisement = false
#claim "The contract claim must be dismissed" : Rule91a.mustDismiss motion contractClaim = true

/-! ### Fraud and fraud by nondisclosure -/

/-- Pickup and delivery: he used it, but chose the dealer for its mechanics. -/
def onAdvertising : FraudReliance.Reliance := { knewWhenActing := true, actedBecauseOfIt := false }

/-- Ford's advice: he agreed to pay without knowing of it. -/
def onAdvice : FraudReliance.Reliance := { knewWhenActing := false, actedBecauseOfIt := false }

/-- Both fraud counts, each needing reliance on something of Ford's. -/
def fraudClaim : Rule91a.Claim :=
  { elements := [.facts, if FraudReliance.relied onAdvertising || FraudReliance.relied onAdvice
      then .facts else .silent] }

#rules onAdvice

#claim "No reliance on Ford's advice or its advertising" :
  (FraudReliance.relied onAdvice || FraudReliance.relied onAdvertising) = false
#claim "Both fraud claims must be dismissed" : Rule91a.mustDismiss motion fraudClaim = true

/-! ### DTPA -/

def cweren : DtpaConsumerStatus.Claimant :=
  { kind := .individual, soughtOrAcquired := true, byPurchaseOrLease := true }

/-- The advice went to the mechanic and reached Cweren after the transaction. -/
def adviceLink : UpstreamDtpa.Link :=
  { upstream := true, reachedConsumer := false, connectedToTransaction := false }

/-- The advertising reached him. The Court's DTPA discussion does not mention
it; that it was unconnected to the transaction is inferred from the holding that
the allegations show no consumer status with respect to Ford. -/
def advertisingLink : UpstreamDtpa.Link :=
  { upstream := true, reachedConsumer := true, connectedToTransaction := false }

def dtpaClaim : Rule91a.Claim :=
  { elements := [if DtpaConsumerStatus.consumer cweren then .facts else .silent,
      if UpstreamDtpa.reaches adviceLink || UpstreamDtpa.reaches advertisingLink
      then .facts else .silent] }

#rules cweren
#rules adviceLink

#claim "The DTPA does not reach Ford for the advice" : UpstreamDtpa.reaches adviceLink = false
#claim "Nor for the advertising (inferred; the Court does not discuss it here)" :
  UpstreamDtpa.reaches advertisingLink = false
#claim "The DTPA claim must be dismissed" : Rule91a.mustDismiss motion dtpaClaim = true
/- The Court says the allegations do not show "consumer status with respect to
Ford". In the statute's words Cweren is a consumer (he sought repair services);
what fails is the connection with Ford that *Amstadt* requires, run above. -/
example : DtpaConsumerStatus.consumer cweren = true := by decide

/-! ### Assault -/

/-- Dealer employees threatened him with imminent bodily injury. -/
def threat : AssaultGrading.Facts := { threatened := true, threatMens := some .intentional }

def assaultClaim : Rule91a.Claim :=
  { elements := [if AssaultGrading.assaults threat then .facts else .silent, link] }

#claim "The threats pleaded are an assault by the employees" :
  AssaultGrading.assaults threat = true
#claim "Yet the assault claim against Ford must be dismissed" :
  Rule91a.mustDismiss motion assaultClaim = true

/-! ### The writ -/

def claims : List Rule91a.Claim :=
  [vicariousClaim, contractClaim, fraudClaim, dtpaClaim, assaultClaim]

/-- The Court's judgment: an untested theory, inconsistent with a statute, is
worth deciding before more is spent; it is also mindful of recurrence. -/
def benefitsOutweigh : Bool := true

#claim "No claim against Ford survives" : Rule91a.disposesOfCase motion claims = true
#claim "Mandamus is conditionally granted: grant the motion" :
  Rule91a.mandamusIssues true (claims.any (Rule91a.mustDismiss motion)) benefitsOutweigh = true
#rejected "Trial court: deny Ford's motion" :
  claims.all (fun c => !Rule91a.mustDismiss motion c) = true
#rejected "Court of appeals: no mandamus" :
  Rule91a.mandamusIssues true (claims.any (Rule91a.mustDismiss motion)) benefitsOutweigh = false

/-- Note 4: Cweren never amended, so Ford's reply was no amended motion under
Rule 91a.5(b), whatever the dates. -/
example (t : Rule91a.Timeline) : Rule91a.amendedMotionRestarts t none true = false :=
  Rule91a.no_amendment_no_restart t true

end Cases.Tex2026InReFordMotor
