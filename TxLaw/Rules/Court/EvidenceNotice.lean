import TxLaw.Rules.Court.CivilTime

/-!
# Tex. R. Evid. 609, 902(10), 1009: the evidence rules that count

Impeachment by a conviction and its ten-year limit, the business records
affidavit served 14 days before trial, and the translation served 45 days
before trial. Written from `data/derived/text/TRE.jsonl`.

What a court finds (probative value against prejudice, a timely written request,
sufficient notice) is an input.

**Not modelled.** The rest of the rules of evidence; what a records affidavit
must say (902(10)(B)); the good cause that can excuse 902(10)(A) or alter the
times of 1009 (inputs); what the trier of fact does with conflicting
translations (1009(d)). Rule 1009 and 902(10) do not say how to count, or what
happens when the day falls on a weekend; calendar days are used and the
question is named below. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Court.EvidenceNotice

open TxLaw.Rules

/-- A conviction offered to attack a witness's character for truthfulness. -/
structure Conviction where
  felony : Bool
  moralTurpitude : Bool
  convicted : Day
  /-- The day of release from confinement for it, if any. -/
  released : Option Day := none
  /-- Elicited from the witness or established by public record. -/
  establishedProperly : Bool
  /-- A pardon, annulment, certificate of rehabilitation or equivalent, on a
  finding of rehabilitation. -/
  rehabilitated : Bool := false
  probationCompleted : Bool := false
  /-- A pardon, annulment or equivalent on a finding of innocence. -/
  innocence : Bool := false
  /-- A later conviction of a felony or crime of moral turpitude. -/
  laterSeriousCrime : Bool := false
  juvenile : Bool := false
  appealPending : Bool := false
  deriving DecidableEq

/-- What the court has found, and the proceeding. -/
structure Finding where
  /-- 609(a)(2): probative value outweighs prejudice to a party. -/
  probativeOutweighs : Bool
  /-- 609(b): "substantially outweighs", supported by specific facts. -/
  substantiallyOutweighs : Bool := false
  /-- 609(d)(1): the witness is a party in a proceeding under title 3 of the
  Family Code. -/
  partyInJuvenileProceeding : Bool := false
  constitutionRequires : Bool := false
  /-- 609(f): after a timely written request, sufficient notice was not given. -/
  noticeFailed : Bool := false
  deriving DecidableEq

/-- 609(b): have more than ten years passed, on the day offered, since the
later of conviction and release? -/
def moreThanTenYears (c : Conviction) (offered : Day) : Bool :=
  decide (plusYears (c.convicted.later (c.released.getD c.convicted)) 10 < offered)

/-- 609(c): rehabilitation without a later serious crime, or innocence. -/
def rule609c (c : Conviction) : Bool :=
  (c.rehabilitated && !c.laterSeriousCrime) ||
  (c.probationCompleted && !c.laterSeriousCrime) ||
  c.innocence

/-- 609(a)–(f): is evidence of the conviction admissible? -/
def rule609 (c : Conviction) (f : Finding) (offered : Day) : Bool :=
  (c.felony || c.moralTurpitude) && c.establishedProperly &&
  (if moreThanTenYears c offered then f.substantiallyOutweighs else f.probativeOutweighs) &&
  !rule609c c &&
  (!c.juvenile || f.partyInJuvenileProceeding || f.constitutionRequires) &&
  !c.appealPending && !f.noticeFailed

/-- 902(10)(A): the record and affidavit served on each other party at least 14
days before trial, or good cause shown. -/
def rule902_10A (served trial : Day) (goodCauseOrder : Bool := false) : Bool :=
  decide (served.plus 14 ≤ trial) || goodCauseOrder

/-- 1009(a): the translation, the original and the translator's affidavit served
at least 45 days before trial. -/
def rule1009a (served trial : Day) : Bool := decide (served.plus 45 ≤ trial)

/-- 1009(b): an objection served at least 15 days before trial. -/
def rule1009b (served trial : Day) : Bool := decide (served.plus 15 ≤ trial)

/-- 1009(c): may a party attack the accuracy of a translation properly submitted?
Only with its own translation submitted under (a), or an objection under (b). -/
def mayAttackTranslation (ownTranslation objection : Option Day) (trial : Day) : Bool :=
  (ownTranslation.map (rule1009a · trial)).getD false ||
  (objection.map (rule1009b · trial)).getD false

def courtCites : List (RuleSet × String) := [(.TRE, "609"), (.TRE, "902"), (.TRE, "1009")]

#guard courtCitesExist courtCites

/-! ## Statements and proofs -/

/-- **A conviction on appeal never comes in.** -/
theorem appeal_pending_excluded (c : Conviction) (f : Finding) (d : Day)
    (h : c.appealPending = true) : rule609 c f d = false := by
  simp [rule609, h]

/-- **A finding of innocence excludes it whatever came later.** -/
theorem innocence_excludes (c : Conviction) (f : Finding) (d : Day) (h : c.innocence = true) :
    rule609 c f d = false := by
  simp [rule609, rule609c, h]

/-- **A later felony removes the shelter of rehabilitation and completed
probation**, though not of innocence. -/
theorem later_crime_removes_shelter (c : Conviction) (h : c.laterSeriousCrime = true)
    (hi : c.innocence = false) : rule609c c = false := by
  simp [rule609c, h, hi]

/-- **With no translation and no objection in time, the accuracy cannot be
attacked.** -/
theorem silent_party (trial : Day) : mayAttackTranslation none none trial = false := rfl

/-- Convicted in 2015 and released 1 June 2017: offered on 1 June 2027 the ten
years have passed but not "more than"; the next day they have. -/
example : moreThanTenYears
    { felony := true, moralTurpitude := false, convicted := date 2015 3 1,
      released := some (date 2017 6 1), establishedProperly := true } (date 2027 6 1) = false := by
  decide
example : moreThanTenYears
    { felony := true, moralTurpitude := false, convicted := date 2015 3 1,
      released := some (date 2017 6 1), establishedProperly := true } (date 2027 6 2) = true := by
  decide

/-! ## Questions the text leaves open -/

namespace CaseLaw

def countingBackFromTrial : OpenQuestion where
  sections := []
  question := "Tex. R. Evid. 902(10)(A) and 1009(a)-(b): when the last day for service counted back from trial is a Saturday, Sunday or legal holiday, may service be made the next business day, or must it be made before?"
  assumed := "Before: calendar days are counted and nothing is carried forward (`rule902_10A`)."

theorem countingBackFromTrial_settled : Settled countingBackFromTrial := sorry

end CaseLaw

end TxLaw.Rules.Court.EvidenceNotice
