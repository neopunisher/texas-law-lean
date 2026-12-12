import TxLaw.Cases.Harness
import TxLaw.Precedent.PermissiveAppeal

open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Precedent.PermissiveAppeal

/-! The facts of `cases/tex-2026-kamkane-v-city-of-gholson/case.md`, formalized. -/

namespace Cases.Tex2026KamkaneVCityOfGholson

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-kamkane-v-city-of-gholson", kind := .decision
    cite := "KamKane Enters., LLC v. City of Gholson, No. 26-0391 (Tex. Dec. 4, 2026) (per curiam)"
    supplies := "An order denying summary judgment sought on a controlling question of law involves that question; § 51.014(d) requires no substantive ruling on it."
    source := "data/raw/scotx/2026-12-04/txt/260391pc.txt"
    words := "When summary judgment is sought on the basis of a controlling question of law, an order denying summary judgment “involves” the controlling question of law and may give rise to a permissive interlocutory appeal, assuming the other requirements of Section 51.014(d) are satisfied."
    restsOn := ["CP-51.014", "TRCP-168"]
    alsoRelies := ["Helena Chem. Co. v. Bales, 735 S.W.3d 728, 729 (Tex. 2026)",
      "Elephant Ins. Co. v. Kenyon, 644 S.W.3d 137, 142-47 (Tex. 2022)",
      "Renaissance Med. Found. v. Lugo, 672 S.W.3d 901, 903 (Tex. App.—Corpus Christi-Edinburg 2023), aff'd, 719 S.W.3d 505 (Tex. 2025)"] }

#date "the court of appeals refused the appeal" (date 2026 4 2)

/-- The order: cross-motions for summary judgment on how to characterize the
ordinance, both denied without explanation. -/
def order : OrderOnQuestion :=
  { decidesSomething := true, takesPosition := false, summaryJudgmentSoughtOnIt := true,
    deniesSummaryJudgment := true }

/-- The permission: the trial court found a substantial ground for difference
of opinion and material advancement, and the parties agree on both. The opinion
does not say what the difference of opinion consists of, so it is stated once
for each ground the block knows. Filing dates are placeholders. -/
def permission (disagree atOdds novel : Bool) : Permissive :=
  { signed := date 2026 1 5, actionFiled := date 2025 1 6, writtenPermission := true,
    questionOfLaw := true, controlsTheCase := true, courtsDisagree := disagree,
    atOddsWithPrecedent := atOdds, firstImpression := novel, couldAdvanceEnd := true }

def everyGround : List Permissive :=
  [permission true false false, permission false true false, permission false false true]

/-- When the application was filed: before April 2, 2026. -/
def applied : Day := date 2026 1 15

#rules order

#claim "The denial of the competing motions involves the controlling question" :
  involves order = some true

#rejected "Court of appeals: without a substantive ruling on the question, the order does not qualify" :
  involves order = some false

#claim "The order has no substantive ruling, the thing the court of appeals required" :
  substantiveRulingTest order = false ∧ involves order = some true

#rules (permission true false false) applied

#claim "Whatever the ground for difference of opinion, the appeal was permissible" :
  everyGround.all d_mayBePermitted = true

#claim "And the Supreme Court may direct the court of appeals to accept it" :
  everyGround.all (h_mayDirectAcceptance · applied) = true

#claim "Acceptance is directed, the merits not reached" :
  ordinaryCourse (permission true false false) applied false = some .directAcceptance

end Cases.Tex2026KamkaneVCityOfGholson
