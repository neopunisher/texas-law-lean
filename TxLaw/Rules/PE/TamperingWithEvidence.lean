import TxLaw.Rules.Core

/-!
# Penal Code § 37.09: tampering with or fabricating physical evidence

From the official text, current through 2025 (last amended by Acts 2021, 87th
Leg., R.S., ch. 915).

**What turns on the words.** (b) reaches only where the privileged or
work-product thing was *concealed*; as written it says nothing of one destroyed
or altered (`privilege_covers_concealing_only`,
`CaseLaw.destroyedPrivilegedThing`). (a) asks that the actor know a proceeding is
pending; (d)(1) asks only that the actor know an offense was committed.

**Modelled.** (a)(1)–(2), (b), (c), (c-1), (d)(1)–(2).

**Not modelled.** What is privileged or work product, and whether a proceeding is
"official" (§ 1.07(a)(33)); the acts of § 43.261(f)(3). A reading aid, not legal
advice.
-/

namespace TxLaw.Rules.PE.TamperingWithEvidence

/-- What was done to a "record, document, or thing". -/
inductive Act where
  /-- "alters". -/
  | alter
  | destroy | conceal
  /-- "makes, presents, or uses". (a)(2) -/
  | makePresentOrUse
  deriving DecidableEq, Repr

/-- Is it one of (a)(1)'s and (d)(1)'s three? -/
def Act.isAlterDestroyConceal : Act → Bool
  | .makePresentOrUse => false
  | _ => true

/-- One thing done to one record, document or thing. -/
structure Handling where
  act : Act
  /-- "with intent to impair its verity, legibility, or availability as
  evidence". (a)(1), (d)(1) -/
  intentToImpair : Bool := false
  /-- "with knowledge of its falsity". (a)(2) -/
  knowsFalse : Bool := false
  /-- "with intent to affect the course or outcome". (a)(2) -/
  intentToAffect : Bool := false
  humanCorpse : Bool := false
  /-- The thing "is privileged or is the work product of the parties". (b) -/
  privilegedOrWorkProduct : Bool := false
  /-- Visual material under § 43.261, destroyed as its (f)(3) describes. (c-1) -/
  visualMaterialUnder43261 : Bool := false
  deriving DecidableEq, Repr

structure Facts where
  handlings : List Handling := []
  /-- "knowing that an investigation or official proceeding is pending or in
  progress". (a) -/
  knowsProceedingPending : Bool := false
  /-- "knowing that an offense has been committed". (d)(1) -/
  knowsOffenseCommitted : Bool := false
  /-- "observes a human corpse". (d)(2) -/
  observedCorpse : Bool := false
  /-- "under circumstances in which a reasonable person would believe that an
  offense had been committed". (d)(2) -/
  reasonableBeliefOfOffense : Bool := false
  /-- "knows or reasonably should know" that law enforcement is not aware of the
  corpse or its location. (d)(2) -/
  shouldKnowPoliceUnaware : Bool := false
  reported : Bool := false
  deriving DecidableEq, Repr

/-- (b): the section does not apply to a thing "concealed" that is privileged or
work product. **A choice:** only a concealed thing, and only as to that thing. -/
def privilegeApplies (h : Handling) : Bool := h.act == .conceal && h.privilegedOrWorkProduct

/-- (a)(1). -/
def a1 (f : Facts) (h : Handling) : Bool :=
  f.knowsProceedingPending && h.act.isAlterDestroyConceal && h.intentToImpair

/-- (a)(2). -/
def a2 (f : Facts) (h : Handling) : Bool :=
  f.knowsProceedingPending && h.act == .makePresentOrUse && h.knowsFalse && h.intentToAffect

/-- (d)(1). -/
def d1 (f : Facts) (h : Handling) : Bool :=
  f.knowsOffenseCommitted && h.act.isAlterDestroyConceal && h.intentToImpair

/-- (d)(2): failing to report a corpse. -/
def d2 (f : Facts) : Bool :=
  f.observedCorpse && f.reasonableBeliefOfOffense && f.shouldKnowPoliceUnaware && !f.reported

/-- The provision met. -/
inductive Offense where
  | a1 | a2 | d1 | d2
  deriving DecidableEq, Repr

/-- (c): (a) and (d)(1) are third degree felonies, second if the thing "altered,
destroyed, or concealed is a human corpse". -/
def gradeOfHandling (h : Handling) : Grade :=
  if h.humanCorpse && h.act.isAlterDestroyConceal then .second else .third

/-- (c-1): a defense to (a) or (d)(1) that the visual material "was destroyed". -/
def defense (h : Handling) : Bool := h.act == .destroy && h.visualMaterialUnder43261

/-- The offenses one handling makes out, with their grades. -/
def offensesFor (f : Facts) (h : Handling) : List (Offense × Grade) :=
  if privilegeApplies h || defense h then []
  else
    ((if a1 f h then [Offense.a1] else []) ++ (if a2 f h then [Offense.a2] else []) ++
      (if d1 f h then [Offense.d1] else [])).map fun o => (o, gradeOfHandling h)

/-- Every offense the facts make out. (d)(2) is a Class A misdemeanor. (c) -/
def offenses (f : Facts) : List (Offense × Grade) :=
  f.handlings.flatMap (offensesFor f) ++ (if d2 f then [(.d2, .classA)] else [])

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PE, "37.09"), (.PE, "42.08"), (.PE, "43.261"), (.PE, "1.07"),
   (.PE, "12.21"), (.PE, "12.33"), (.PE, "12.34")]

#guard citesExist cites

/-- **(b) speaks of a thing concealed.** The same privileged paper destroyed is
still within the section, as written. -/
theorem privilege_covers_concealing_only :
    let f : Facts := { knowsProceedingPending := true }
    let paper : Handling := {
      act := .conceal, intentToImpair := true, privilegedOrWorkProduct := true }
    offensesFor f paper = [] ∧
    offensesFor f { paper with act := .destroy } = [(.a1, .third)] := by decide

/-- Without knowledge of a proceeding or of an offense, handling a thing is no
offense under (a) or (d)(1). -/
theorem needs_knowledge (f : Facts) (h : Handling) (hp : f.knowsProceedingPending = false)
    (ho : f.knowsOffenseCommitted = false) : offensesFor f h = [] := by
  simp [offensesFor, a1, a2, d1, hp, ho]

/-- Flushing drugs as police knock: (d)(1), and (a)(1) too if an investigation is
known to be in progress. -/
example : offenses {
    handlings := [{ act := .destroy, intentToImpair := true }],
    knowsOffenseCommitted := true } = [(.d1, .third)] := by decide
example : offenses {
    handlings := [{ act := .destroy, intentToImpair := true }],
    knowsOffenseCommitted := true, knowsProceedingPending := true }
    = [(.a1, .third), (.d1, .third)] := by decide
example : offenses {
    handlings := [{ act := .conceal, intentToImpair := true, humanCorpse := true }],
    knowsOffenseCommitted := true } = [(.d1, .second)] := by decide
example : offenses {
    observedCorpse := true, reasonableBeliefOfOffense := true,
    shouldKnowPoliceUnaware := true } = [(.d2, .classA)] := by decide
/-- A death that looks natural need not be reported under this section. -/
example : offenses { observedCorpse := true, shouldKnowPoliceUnaware := true } = [] := by decide
/-- Destroying the original and presenting a forged one. -/
example : offenses {
    handlings := [
      { act := .destroy, intentToImpair := true },
      { act := .makePresentOrUse, knowsFalse := true, intentToAffect := true }],
    knowsProceedingPending := true } = [(.a1, .third), (.a2, .third)] := by decide

namespace CaseLaw

/-- `privilegeApplies`. -/
def destroyedPrivilegedThing : OpenQuestion where
  sections := [(.PE, "37.09")]
  question := "§ 37.09(b) says the section does not apply if the record, document or thing \
    'concealed' is privileged or work product. Does it also cover one that was altered or \
    destroyed, or take away other offenses in the same facts?"
  assumed := "No: only a concealed thing, and only as to that thing (`privilegeApplies`). \
    The case law has not been searched for this block."

def destroyedPrivilegedThing_statute : StatuteAnswer destroyedPrivilegedThing where
  citation := "Tex. Penal Code § 37.09(b)"
  code := .PE
  sect := "37.09"
  words := "This section shall not apply if the record, document, or thing concealed is privileged"
  holding := "The exception names only a thing 'concealed', while (a), (c) and (d) separately list \
    'alters, destroys, or conceals', so an altered or destroyed thing is not within it. It \
    says only that 'This section' does not apply, so it takes away no offense under another \
    section."
  changed := false

end CaseLaw

end TxLaw.Rules.PE.TamperingWithEvidence
