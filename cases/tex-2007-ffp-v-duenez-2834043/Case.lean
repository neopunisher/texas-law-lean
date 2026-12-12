import TxLaw.Cases.Harness
import TxLaw.Rules.AL.FurnishingAlcoholAndDramShop
import TxLaw.Rules.CP.ProportionateResponsibility
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2007-ffp-v-duenez-2834043/case.md`, formalized. -/

namespace Cases.C2834043

open TxLaw.Rules.AL TxLaw.Rules.CP

#date "the collision (day of July 1997 not given)" (date 1997 7 1)

/-- The sale of the twelve-pack to Ruiz, with the jury's findings. The two ages
are placeholders: § 2.02(b) does not read them. -/
def sale : FurnishingAlcoholAndDramShop.Facts :=
  { actorAge := 21, recipientAge := 21, gave := true, trade := .otherSeller,
    apparentlyObviouslyIntoxicated := true, dangerToSelf := true, dangerToOthers := true,
    intoxicationCausedDamages := true }

/-- F.F.P. as defendant with `p` percent of the responsibility. -/
def ffp (p : Nat) : ProportionateResponsibility.Defendant := { pct := p }

/-- The case against F.F.P. if the jury gave it `p` percent and Ruiz, a
responsible third party, the rest. -/
def verdict (p : Nat) : ProportionateResponsibility.Case :=
  { damages := 35_000_000_00, defendants := [ffp p], thirdParties := [100 - p] }

#rules sale

#claim "The jury's findings make out a dram shop claim against the store" :
  FurnishingAlcoholAndDramShop.b02 sale = true

#claim "At 50 percent or less, F.F.P. owes only its proportionate share" :
  (List.range 51).all (fun p =>
    ProportionateResponsibility.exposure (verdict p) (ffp p)
      == ProportionateResponsibility.pctOf p (verdict p).damages) = true

#claim "Over 50 percent, F.F.P. owes all the recoverable damages" :
  (List.range' 51 50).all (fun p =>
    ProportionateResponsibility.exposure (verdict p) (ffp p)
      == ProportionateResponsibility.s012 (verdict p)) = true

#rejected "Court of appeals: the provider owes everything whatever its share" :
  (List.range 101).all (fun p =>
    ProportionateResponsibility.exposure (verdict p) (ffp p)
      == ProportionateResponsibility.s012 (verdict p)) = true

end Cases.C2834043
