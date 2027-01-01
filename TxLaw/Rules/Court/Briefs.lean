import TxLaw.Rules.Court.AppealTimes

/-!
# Tex. R. App. P. 38.6 and 9.4(i): when briefs are due and how long they may be

Written from `data/derived/text/TRAP.jsonl`.

**Not modelled.** What a brief must contain (38.1–38.5), habeas corpus and bail
appeals (Rule 31), appeals with an appendix under Rule 34.5a (38.6(a) excepts
them), local rules, extensions and shortened times (38.6(d)), the consequences
of no brief (38.8), and typeface and layout (9.4(a)–(h)). Words and pages are
counted by whoever files; 9.4(i)(1) says which parts are left out. A reading aid,
not legal advice.
-/

namespace TxLaw.Rules.Court.Briefs

open TxLaw.Rules TxLaw.Rules.Court.AppealTimes

/-- 38.6: 30 days, or 20 in an accelerated appeal. -/
def period (accelerated : Bool) : Nat := if accelerated then 20 else 30

/-- 38.6(a): after the later of the filing of the clerk's record and of the
reporter's record. -/
def rule38_6a (c : Calendar) (accelerated : Bool) (clerkRecord reporterRecord : Day) : Day :=
  rule4_1 c (clerkRecord.later reporterRecord) (period accelerated)

/-- 38.6(b): the appellee's brief, after the appellant's brief was filed; in a
civil case where none was filed, after it was due. -/
def rule38_6b (c : Calendar) (accelerated : Bool) (appellantFiled : Option Day)
    (appellantDue : Day) : Day :=
  rule4_1 c (appellantFiled.getD appellantDue) (period accelerated)

/-- 38.6(c): a reply brief, within 20 days of the appellee's brief, accelerated
or not. -/
def rule38_6c (c : Calendar) (appelleeFiled : Day) : Day := rule4_1 c appelleeFiled 20

/-- The documents of 9.4(i)(2). -/
inductive Document where
  /-- (A): brief or response, direct appeal to the Court of Criminal Appeals in a
  death case, and subsequent art. 11.071 applications. -/
  | capitalBrief
  /-- (B): any other brief or response in an appellate court, and a petition or
  response in an original proceeding in a court of appeals. -/
  | brief
  /-- (C): a reply brief, or a reply in an original proceeding in a court of
  appeals. -/
  | replyBrief
  /-- (D): a petition for review or original petition, or response, in the
  Supreme Court. -/
  | supremeCourtPetition
  /-- (E): a petition for discretionary review, a petition or response in a
  non-capital original proceeding in the Court of Criminal Appeals, and a motion
  for rehearing or response in an appellate court. -/
  | discretionaryReviewOrRehearing
  /-- (F): a reply to a response to a petition in the Supreme Court. -/
  | supremeCourtReply
  /-- (G): a motion or response in the Supreme Court, other than on rehearing. -/
  | supremeCourtMotion
  /-- (H): a reply in a non-capital original proceeding in the Court of Criminal
  Appeals, or to a petition for discretionary review. -/
  | criminalAppealsReply
  /-- (I): petition or response, capital original proceeding in the Court of
  Criminal Appeals. -/
  | capitalOriginal
  /-- (J): a reply in such a proceeding. -/
  | capitalOriginalReply
  deriving DecidableEq, Repr

/-- 9.4(i)(2): the limit in words, when computer-generated. -/
def maxWords : Document → Nat
  | .capitalBrief => 37500
  | .brief => 15000
  | .replyBrief => 7500
  | .supremeCourtPetition => 6500
  | .discretionaryReviewOrRehearing => 4500
  | .supremeCourtReply => 3250
  | .supremeCourtMotion => 2500
  | .criminalAppealsReply => 2400
  | .capitalOriginal => 9000
  | .capitalOriginalReply => 4800

/-- 9.4(i)(2): the limit in pages, when not computer-generated. -/
def maxPages : Document → Nat
  | .capitalBrief => 125
  | .brief => 50
  | .replyBrief => 25
  | .supremeCourtPetition => 20
  | .discretionaryReviewOrRehearing => 15
  | .supremeCourtReply => 10
  | .supremeCourtMotion => 10
  | .criminalAppealsReply => 8
  | .capitalOriginal => 30
  | .capitalOriginalReply => 16

/-- A filing's length. -/
structure Filing where
  document : Document
  computerGenerated : Bool
  words : Nat
  pages : Nat
  /-- A certificate of compliance states the number of words (9.4(i)(3)). -/
  certified : Bool := false
  deriving DecidableEq, Repr

/-- 9.4(i)(2), (3): within its limit, and certified if the limit is in words. -/
def rule9_4i (f : Filing) : Bool :=
  if f.computerGenerated then decide (f.words ≤ maxWords f.document) && f.certified
  else decide (f.pages ≤ maxPages f.document)

/-- 9.4(i)(2)(B), second sentence: in a civil case in the court of appeals, all
of one party's briefs together: 27,000 words, or 90 pages. -/
def rule9_4iAggregate (computerGenerated : Bool) (briefs : List Filing) : Bool :=
  if computerGenerated then decide ((briefs.map (·.words)).sum ≤ 27000)
  else decide ((briefs.map (·.pages)).sum ≤ 90)

def courtCites : List (RuleSet × String) := [(.TRAP, "38"), (.TRAP, "9"), (.TRAP, "4")]

#guard courtCitesExist courtCites

/-! ## Statements and proofs -/

/-- **Two briefs each within their own limit can break the party's total.** -/
theorem aggregate_is_tighter :
    ∃ a b : Filing, rule9_4i a = true ∧ rule9_4i b = true ∧
      rule9_4iAggregate true [a, b] = false :=
  ⟨⟨.brief, true, 15000, 50, true⟩, ⟨.brief, true, 15000, 50, true⟩, by decide, by decide,
    by decide⟩

/-- An appellee's brief and a reply of the greatest length fit within it. -/
example : rule9_4iAggregate true
    [⟨.brief, true, 15000, 50, true⟩, ⟨.replyBrief, true, 7500, 25, true⟩] = true := by decide

/-- The reply is never shorter in time in an accelerated appeal: 20 days either
way. -/
example : period true = 20 ∧ period false = 30 := by decide

/-- A computer-generated brief without a certificate does not comply. -/
example : rule9_4i ⟨.brief, true, 100, 1, false⟩ = false := by decide

/-- Reporter's record filed after the clerk's, on Friday 4 December 2026: the
appellant's brief is due Monday 4 January. -/
example : rule38_6a {} false (date 2026 11 2) (date 2026 12 4) = date 2027 1 4 := by decide

end TxLaw.Rules.Court.Briefs
