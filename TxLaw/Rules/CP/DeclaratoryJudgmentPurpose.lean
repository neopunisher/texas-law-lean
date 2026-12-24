import TxLaw.Rules.Core
import TxLaw.Authority

/-!
# Civil Practice and Remedies Code §§ 37.002(b), 37.004: what a declaratory
judgment is for, and boundary lines

The Uniform Declaratory Judgments Act exists "to settle and to afford relief
from uncertainty and insecurity with respect to rights, status, and other legal
relations" (§ 37.002(b)). Since 2007 § 37.004(c) lets a person described by
§ 37.004(a) obtain a determination of a boundary line when that is the sole
title issue, notwithstanding Property Code § 22.001 (trespass to try title).
Whether a controversy is justiciable is case law:
`TxLaw.Precedent.DeclaratoryJusticiability`.
-/

namespace TxLaw.Rules.CP.DeclaratoryJudgmentPurpose

open TxLaw.Rules TxLaw.Authority

/-! ## Authorities -/

def s37_002 : Node :=
  { key := "CP-37.002", kind := .statute, cite := "Tex. Civ. Prac. & Rem. Code § 37.002(b)"
    supplies := "The Declaratory Judgments Act exists to settle uncertainty about rights, status and legal relations, and is liberally construed."
    source := "data/derived/text/CP.jsonl"
    words := "its purpose is to settle and to afford relief from uncertainty and insecurity with respect to rights, status, and other legal relations" }

def s37_004 : Node :=
  { key := "CP-37.004", kind := .statute, cite := "Tex. Civ. Prac. & Rem. Code § 37.004(c)"
    supplies := "A boundary line may be determined by declaratory judgment when it is the sole title issue."
    source := "data/derived/text/CP.jsonl"
    words := "determination of the proper boundary line between adjoining properties"
    restsOn := ["CP-37.002"] }

/-! ## Rules -/

structure Request where
  /-- § 37.004(a): the person is "interested under a deed, will, written
  contract, or other writings constituting a contract", or is one "whose
  rights, status, or other legal relations are affected by a statute,
  municipal ordinance, contract, or franchise". Not every writing counts under
  the first limb, and the second names only a municipal ordinance. -/
  interestedUnder37_004a : Bool
  /-- § 37.004(c): the sole issue concerning title to real property is the proper
  boundary line between adjoining properties. -/
  boundaryIsSoleTitleIssue : Bool
  deriving DecidableEq, Repr

/-- § 37.004(c): the boundary may be determined under this chapter,
notwithstanding Property Code § 22.001. `false` says only that (c) does not
give the route, not that there is none. -/
def boundaryRouteUnder37_004c (r : Request) : Bool :=
  r.interestedUnder37_004a && r.boundaryIsSoleTitleIssue

-- A deed holder whose only title issue is the line.
#guard boundaryRouteUnder37_004c
  { interestedUnder37_004a := true, boundaryIsSoleTitleIssue := true }
-- Interested only under a letter that is not a deed, will or contract, and no
-- statute, municipal ordinance, contract or franchise affects their rights: not
-- a person described by § 37.004(a).
#guard !boundaryRouteUnder37_004c
  { interestedUnder37_004a := false, boundaryIsSoleTitleIssue := true }

/-! ## Citations -/

def cites : List (Code × String) := [(.CP, "37.002"), (.CP, "37.004")]

#guard citesExist cites

/-- Another title issue in the case takes the boundary question out of (c). -/
theorem other_title_issue_not_c (r : Request) (h : r.boundaryIsSoleTitleIssue = false) :
    boundaryRouteUnder37_004c r = false := by
  simp [boundaryRouteUnder37_004c, h]

end TxLaw.Rules.CP.DeclaratoryJudgmentPurpose
