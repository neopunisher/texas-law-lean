import TxLaw.Authority

/-!
# Tex. R. Civ. P. 268 and 279: directed-verdict grounds and omitted charge questions

Rule 268 makes a motion for directed verdict state its specific grounds. Rule
279 says what becomes of an independent ground, or of one element of a ground,
that the charge leaves out. Written from the text in
`data/derived/text/TRCP.jsonl`.

Rule 279 speaks of "factually sufficient evidence" for findings on an omitted
element; the cases that restate it say "some evidence". One input,
`evidenceSupports`, stands for whichever standard applies.

Not modelled: Rule 277 (broad-form submission), the form of a request or
objection (Rules 272-276), the notice and hearing before written findings, and
the right to complain after verdict that evidence was insufficient to warrant a
question. A reading aid, not legal advice.
-/

namespace TxLaw.CourtRules.JuryCharge

open TxLaw.Authority

def trcp268 : Node :=
  { key := "TRCP-268", kind := .courtRule
    cite := "Tex. R. Civ. P. 268"
    supplies := "A motion for directed verdict states its specific grounds."
    source := "data/derived/text/TRCP.jsonl"
    words := "A motion for directed verdict shall state the specific grounds therefor." }

def trcp279 : Node :=
  { key := "TRCP-279", kind := .courtRule
    cite := "Tex. R. Civ. P. 279"
    supplies := "An independent ground neither conclusively established nor submitted or requested in any element is waived; an element omitted without request or objection, where necessarily referable elements were submitted and found and factually sufficient evidence supports it, may be found by the court or is deemed found."
    source := "data/derived/text/TRCP.jsonl"
    words := "Upon appeal all independent grounds of recovery or of defense not conclusively established under the evidence and no element of which is submitted or requested are waived." }

/-- One thing a party needs found to recover on (or defend by) a ground: an
element of it, or the whole ground if it has one element. -/
structure Element where
  /-- "conclusively established under the evidence" (a directed verdict on it
  included). -/
  conclusive : Bool := false
  /-- A jury question on it was submitted and answered for the party. -/
  found : Bool := false
  /-- Another element of the same ground, necessarily referable to this one, was
  "submitted to and found by the jury" (or otherwise established in the charge).
  `false` when this element is itself a complete and independent ground. -/
  referableElementFound : Bool := false
  /-- Some element of the ground was "submitted or requested". -/
  groundSubmittedOrRequested : Bool := false
  /-- The party against whom it would be deemed requested the question or
  objected to its omission. -/
  requestOrObjection : Bool := false
  /-- The evidence would support the finding. -/
  evidenceSupports : Bool := false
  deriving DecidableEq, Repr

/-- What Rule 279 makes of one element. -/
inductive Status where
  | conclusivelyEstablished | foundByJury | deemedFound | waived | notFound
  deriving DecidableEq, Repr

/-- Rule 279. -/
def status (e : Element) : Status :=
  if e.conclusive then .conclusivelyEstablished
  else if e.found then .foundByJury
  else if !(e.groundSubmittedOrRequested || e.referableElementFound) then .waived
  else if e.referableElementFound && !e.requestOrObjection && e.evidenceSupports then .deemedFound
  else .notFound

/-- Whether a judgment may rest on the element. -/
def supportsJudgment (e : Element) : Bool :=
  status e == .conclusivelyEstablished || status e == .foundByJury || status e == .deemedFound

/-- An element neither proved conclusively nor found can carry a judgment only
by being deemed: a referable element was found, nobody objected or asked, and
the evidence supports it. -/
theorem unfound_needs_deeming (e : Element) (hc : e.conclusive = false) (hf : e.found = false) :
    supportsJudgment e = true ↔
      e.referableElementFound = true ∧ e.requestOrObjection = false ∧
        e.evidenceSupports = true := by
  obtain ⟨c, f, r, g, o, ev⟩ := e
  subst hc hf
  cases r <;> cases g <;> cases o <;> cases ev <;> decide

/-- A ground no element of which was submitted or requested, and not
conclusively proved, is waived however strong its evidence. -/
theorem wholly_omitted_is_waived (ev o : Bool) :
    status { evidenceSupports := ev, requestOrObjection := o } = .waived := rfl

end TxLaw.CourtRules.JuryCharge
