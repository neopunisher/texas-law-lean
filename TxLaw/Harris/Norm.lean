import TxLaw.Harris.Lines
import TxLaw.Harris.Rules.Core

/-!
# Norms: one uniform, typed reading of every rule-bearing provision

The rules blocks in `TxLaw/Harris/Rules/` model regulations each in its own
style. This module fixes one shape that every provision of the county code is
translated into, so the whole code can be counted, searched, compared and
checked the same way: a list of `Norm`s per shard of the code
(`TxLaw/Harris/Norms/<id>.lean`, see `data/harris/norms/BRIEF.md`).

A `Norm` is one operative clause: who (`Party`) must / must not / may / is
empowered to do what (`act`), under which conditions (`cond`) and unless which
exceptions apply (`except`), with the numbers it states (`vals`, typed
`Qty`), its time limits (`timing`), its sanctions, the provisions and statutes
it refers to (`refs`), the rules-block definitions that model it (`model`,
double-backtick names so Lean checks they exist), and what the text leaves
open (`issues`). `src` says which provision and which of its lines the clause
comes from; one provision usually yields several norms.

Prose is allowed only where a structure would be false precision: `act`,
`Cond.fact`, the `gloss` strings. Numbers, parties, deontic force, time
limits, cross-references and sanctions are always structured.

`SameAs` records a provision (or some of its lines) that repeats another word
for word (after `tools/harris_dedup.py`'s normalization); `Aside` records lines
that carry no rule (history notes, editor's notes, captions, placeholders).
`Shard.problems` checks a shard: sources exist and line numbers are in range,
every county cross-reference resolves, every state citation exists in the
corpus, local `Ref.norm` links resolve, ids are unique, quantities are well
formed, each kind carries what it needs, and every non-blank line of every
provision of the shard is covered by a norm, a `SameAs` or an `Aside`.

Everything here is plain data and `Bool` functions, evaluated by `#guard`, so
a file of a few hundred norms elaborates in seconds.
-/

namespace TxLaw.Harris.Norm

open TxLaw TxLaw.Rules

/-! ## Sources -/

/-- Where a norm comes from: a provision of the county code, by chapter number
and the site's anchor name, and the lines of its text (1-based, as numbered by
`tools/harris_shards.py show`; line k is `text.split("\n")[k-1]`). `[]` means
the whole provision. -/
structure Src where
  chap : Nat
  name : String
  lines : List Nat := []
  deriving Repr, BEq

/-- `src 3 "Sec_5_Appointee_Eligibility" [1, 2]`. -/
def src (chap : Nat) (name : String) (lines : List Nat := []) : Src := ⟨chap, name, lines⟩

/-- Lines `a` to `b`, inclusive. -/
def lns (a b : Nat) : List Nat := List.range' a (b + 1 - a)

/-! ## Parties -/

/-- Who a norm addresses or empowers. The common county actors have their own
constructors; anything else is named by its title as printed. -/
inductive Party where
  | commissionersCourt
  /-- Harris County as a body politic (owner, contracting party, "the County"). -/
  | county
  | countyJudge
  /-- A county commissioner, or "a member of the Court". -/
  | commissioner
  | countyAttorney
  | countyEngineer
  | countyClerk
  | countyAuditor
  | countyTreasurer
  | countyAdministrator
  | purchasingAgent
  | taxAssessorCollector
  | sheriff
  | constable
  | fireMarshal
  /-- Any peace officer / law enforcement officer as the provision defines it. -/
  | lawEnforcement
  /-- A county department, office or division, by name: "Office of County
  Administration", "Harris County Boards and Commissions Office", "Public Health". -/
  | dept (name : String)
  /-- A county official or employee by title, when not one of the above:
  "Agenda Director", "Director of Boards and Commissions", "Parliamentarian". -/
  | official (title : String)
  /-- A board, commission, committee, council, corporation or other body:
  "each County board or commission", "Harris County Historical Commission". -/
  | body (name : String)
  /-- A member (or officer, by `role`) of a body. -/
  | member (of_ : Party)
  /-- A state, federal or other outside agency, court or official: "TCEQ",
  "State Attorney General", "Texas Department of Transportation". -/
  | outside (name : String)
  /-- "Any person", "no person": the general public as regulated. -/
  | anyPerson
  /-- Members of the public as beneficiaries or participants (speakers, residents). -/
  | publicMember
  /-- A regulated role defined by the regulation: "applicant", "permittee",
  "owner", "operator", "tow truck operator", "contractor", "vendor". -/
  | role (name : String)
  /-- The text does not say (passive voice). -/
  | unspecified
  deriving Repr, BEq, Inhabited

/-! ## Quantities -/

/-- Units of measure. Money has its own constructor in `Qty`; `other` is for a
unit not listed (write it as printed). -/
inductive UoM where
  | count | percent
  | second | minute | hour | day | businessDay | week | month | year
  | inch | foot | yard | mile | millimeter | centimeter | meter | kilometer
  | sqInch | sqFoot | sqYard | acre | sqMile
  | cuFoot | cuYard | gallon | liter
  | gallonsPerDay | gallonsPerMinute | cfs
  | pound | ton
  | psi | degF | mph | decibel | volt | amp | watt
  | other (name : String)
  deriving Repr, BEq, Inhabited

/-- Cross-references. -/
inductive Ref where
  /-- Another county provision (some of its lines, or all of it). -/
  | county (chap : Nat) (name : String) (lines : List Nat := [])
  /-- A section of a state code in the corpus: `.state .GV "551.043"`. -/
  | state (c : Code) (sec : String)
  /-- A whole chapter of a state code: `.stateCh .GV "551"`. -/
  | stateCh (c : Code) (ch : String)
  /-- Another norm of the same file, by id. -/
  | norm (id : String)
  /-- Anything outside the data: federal law, the Texas Constitution's
  articles when not in the corpus, a model code, a manual, a form, a map, a
  web page, a section that cannot be found. Give it as printed. -/
  | ext (doc : String)
  deriving Repr, BEq


/-- An exact decimal: `m / 10^e`. `⟨25, 1⟩` is 2.5. -/
structure Dec where
  m : Nat
  e : Nat := 0
  deriving Repr, BEq

/-- A quantity as printed. -/
inductive Qty where
  /-- Money in cents: `$150.00` is `.money 150_00` (or `usd 150`). -/
  | money (cents : Nat)
  /-- A number with a unit: `.num ⟨30, 0⟩ .day` (or `qty 30 .day`). -/
  | num (d : Dec) (u : UoM)
  /-- A fraction with a unit: "1/2 inch" is `.frac 1 2 .inch`. -/
  | frac (p q : Nat) (u : UoM)
  /-- A rate: "$500 per day" is `.per (usd 500) .day`; "two resolutions per
  meeting" is `.per (qty 2 .count) (.other "regular court meeting")`. -/
  | per (q : Qty) (u : UoM)
  /-- A calendar date, `yyyymmdd`: `20210427`. -/
  | date (yyyymmdd : Nat)
  /-- A day of the year, `mmdd`: "October 1 of each year" is `.dayOfYear 1001`. -/
  | dayOfYear (mmdd : Nat)
  /-- A time of day on the 24-hour clock, `hhmm`: "4:00 pm" is `.clock 1600`. -/
  | clock (hhmm : Nat)
  /-- A value the text leaves to be set elsewhere ("a fee set by Commissioners
  Court", "the amount in the current fee schedule"): named, with who sets it. -/
  | param (name : String) (setBy : Party)
  /-- A value fixed by another provision or statute. -/
  | paramRef (name : String) (r : Ref)
  deriving Repr, BEq


def usd (dollars : Nat) : Qty := .money (dollars * 100)
def qty (n : Nat) (u : UoM) : Qty := .num ⟨n, 0⟩ u
/-- `dec 25 1 .inch` is 2.5 inches. -/
def dec (m e : Nat) (u : UoM) : Qty := .num ⟨m, e⟩ u
def date (y m d : Nat) : Qty := .date (y * 10000 + m * 100 + d)

/-- A bound on a quantity. `between` is inclusive at both ends unless the
text says otherwise (then say so in the `Val`'s `what`). -/
inductive Bound where
  | eq (q : Qty)
  | ge (q : Qty)
  | gt (q : Qty)
  | le (q : Qty)
  | lt (q : Qty)
  | between (lo hi : Qty)
  deriving Repr, BEq

/-- A number the norm states, with what it measures: "maximum term",
"application fee", "setback from the right-of-way line", "members". -/
structure Val where
  what : String
  b : Bound
  deriving Repr, BEq

/-! ## Conditions -/

/-- When a norm applies (`Norm.cond`, all must hold) or does not (`Norm.except`,
any one defeats it). -/
inductive Cond where
  /-- A fact stated in words, as close to the text as possible. -/
  | fact (gloss : String)
  /-- The addressee is (or is acting as) this party. -/
  | is (p : Party)
  /-- A measured quantity is within a bound: lot area ≥ 1 acre. -/
  | cmp (what : String) (b : Bound)
  /-- What another provision or statute provides: "unless statutory authority
  provides otherwise" is `.ref (.ext "statutory authority")` under `except`;
  "as provided in Section IV.B" is `.ref (.county 2 "Sec_IV_Agenda" [2])`. -/
  | ref (r : Ref)
  | not (c : Cond)
  | all (cs : List Cond)
  | any (cs : List Cond)
  deriving Repr, BEq

/-! ## Time -/

/-- Time limits and dates. `event` is a short gloss of the triggering event. -/
inductive Timing where
  /-- No later than `d` after `event`. -/
  | within (d : Qty) (event : String)
  /-- No later than `d` before `event` ("sixty days prior to ..."). -/
  | before (d : Qty) (event : String)
  /-- Not earlier than `d` after `event` (waiting periods). -/
  | after (d : Qty) (event : String)
  /-- For a period of `d` (validity, term, retention, duration). -/
  | lasting (d : Qty)
  /-- On or by a date or day of year (`Qty.date`, `Qty.dayOfYear`, `Qty.clock`). -/
  | by_ (when_ : Qty)
  | on (when_ : Qty)
  | from_ (when_ : Qty)
  /-- Recurring: every `d` ("annually" is `.every (qty 1 .year)`). -/
  | every (d : Qty)
  /-- Immediately upon `event`. -/
  | upon (event : String)
  /-- Any other time expression, as printed. -/
  | other (gloss : String)
  deriving Repr, BEq

/-! ## Sanctions -/

/-- What follows a violation. -/
inductive Sanction where
  /-- A criminal offense, with its grade if the text gives one. -/
  | offense (g : Option Grade)
  | fine (b : Bound)
  | civilPenalty (b : Bound)
  | jail (b : Bound)
  /-- Each day of violation is a separate offense / violation. -/
  | eachDaySeparate
  | denyPermit | suspendPermit | revokePermit | refuseRenewal
  | injunction
  /-- Removal from an office, board, meeting or premises. -/
  | removal (gloss : String)
  | contempt
  | forfeiture (gloss : String)
  /-- The county may do the work and charge the cost / place a lien. -/
  | abatementAtCost (gloss : String)
  | other (gloss : String)
  deriving Repr, BEq

/-! ## Kinds -/

/-- What a norm does. Pick the most specific kind; a clause that does two
things is two norms. -/
inductive Kind where
  /-- `term` means / includes / excludes `act`. -/
  | definition
  /-- How to read words or provisions (rules of construction, interpretation,
  computation of time, what governs in a conflict). -/
  | construction
  /-- To whom, where or to what a regulation applies or does not apply. -/
  | scope
  /-- Purpose, intent, findings, policy statements: no one is bound. -/
  | purpose
  /-- Creates a body, office, fund, program, district or position. -/
  | establishment
  /-- Membership, qualifications, number of members, terms, officers,
  quorum, voting rules of a body. -/
  | composition
  /-- Grants authority, jurisdiction or discretion ("is authorized to",
  "may ... at the discretion of", "has power to"). -/
  | power
  /-- "shall", "must", "is required to", "will" (when mandatory). -/
  | obligation
  /-- "shall not", "no person may", "is prohibited". -/
  | prohibition
  /-- "may" giving a liberty (not a power over others), "is permitted". -/
  | permission
  /-- An exception, exemption, waiver or variance carving out of another norm
  (link it with `refs := [.norm "..."]` or a county ref). -/
  | exemption
  /-- What qualifies for a status, permit, benefit or appointment. -/
  | eligibility
  /-- A step of a process: application, review, notice, hearing, appeal, vote. -/
  | procedure
  /-- A time limit is the point of the clause. -/
  | deadline
  /-- A fee, charge, rate, price or reimbursement amount. -/
  | fee
  /-- A sanction for violation. -/
  | penalty
  /-- A technical specification a thing must meet (dimensions, materials,
  performance, design criteria). `who` is the responsible party if stated. -/
  | standard
  /-- Adopts an outside document by reference (a model code, manual, map). -/
  | adoption
  /-- Effective date, sunset, transition, vested rights in time. -/
  | effective
  /-- Amends, repeals, supersedes or saves other law (repealers, savings clauses). -/
  | amendment
  | severability
  /-- "should", "is encouraged", "we recommend": not binding. -/
  | recommendation
  /-- Records a fact with no rule: an address, a name, a list, a history recital. -/
  | record
  deriving Repr, BEq, Inhabited

/-! ## Issues -/

/-- What the text leaves open. Record it; never resolve it silently. -/
inductive Issue where
  /-- Two or more readings are possible. -/
  | ambiguous (gloss : String)
  /-- Conflicts with another provision or statute. -/
  | conflict (r : Ref) (gloss : String)
  /-- A near-duplicate of `canon` (a `dups.json` cluster member) that differs:
  say how. -/
  | differs (canon : Ref) (cluster : String) (gloss : String)
  /-- Refers to something that does not exist or cannot be found. -/
  | dangling (gloss : String)
  /-- A misprint, misnumbering or wrong word in the text. -/
  | typo (gloss : String)
  /-- Something the rule needs that the text does not say (who, when, how much). -/
  | gap (gloss : String)
  /-- Refers to a body, office, law or form that has since changed. -/
  | stale (gloss : String)
  deriving Repr, BEq

/-! ## Norms -/

/-- One operative clause of the county code. -/
structure Norm where
  /-- Unique within the file; short and stable, e.g. `"1.2.cfr"`, `"3.5.1.arrears"`. -/
  id : String
  src : Src
  kind : Kind
  /-- Who is bound, empowered, permitted, exempted, or what body is created. -/
  who : Party := .unspecified
  /-- To whom or over whom (the recipient of a notice, the object of a power). -/
  whom : Option Party := none
  /-- What is required, forbidden, permitted or done, in words as close to the
  text as a short gloss allows; for a definition, what the term means. -/
  act : String := ""
  /-- For a definition: the defined term, as printed. -/
  term : String := ""
  /-- All must hold for the norm to apply. -/
  cond : List Cond := []
  /-- Any one defeats the norm (exceptions, provisos, "unless", "except", "provided that ... not"). -/
  except : List Cond := []
  vals : List Val := []
  timing : List Timing := []
  sanctions : List Sanction := []
  /-- Every provision, statute or document the clause refers to. -/
  refs : List Ref := []
  /-- Definitions in `TxLaw.Harris.Rules.*` that model this clause, as
  double-backtick names: ``TxLaw.Harris.Rules.General.isPerson. -/
  model : List Lean.Name := []
  issues : List Issue := []
  gloss : String := ""
  deriving Repr

/-- `src` repeats `canon` word for word (after normalization): it is not
formalized again. `cluster` is the `dups.json` cluster id. -/
structure SameAs where
  src : Src
  canon : Src
  cluster : String := ""
  deriving Repr

/-- Kinds of line that carry no rule. -/
inductive AsideKind where
  /-- "(Order of 4-27-2021, § 5)", "Adopted April 27, 2021", "Amended by Ord. ..." -/
  | history
  /-- Editor's notes, "[Note: ...]", "State Law reference: ...", "Cross
  reference: ..." (no legal effect under Ch. 1 Sec 4 and Sec 6). -/
  | editorNote
  /-- A caption or sub-heading inside the text ("Applicant Review"). -/
  | caption
  /-- A drafting placeholder ("[^^placeholder ...]") or a figure/table/image
  stand-in with no content. -/
  | placeholder
  /-- An example or illustration that states no rule of its own. -/
  | example
  deriving Repr, BEq

/-- Lines that carry no rule. A line holding both a rule and a history note is
covered by the norm, not by an aside. -/
structure Aside where
  src : Src
  kind : AsideKind
  gloss : String := ""
  /-- What an editor's note or state law reference cites (checked like a
  norm's refs, though it has no legal effect). -/
  refs : List Ref := []
  deriving Repr

/-- A shard's formalization. `items` is generated by
`python3 -I tools/harris_shards.py . lean <id>`. -/
structure Shard where
  id : String
  items : List (Nat × String)
  norms : List Norm
  sameAs : List SameAs := []
  asides : List Aside := []

/-! ## Checks -/

/-- The line table entry of a provision. -/
def lineInfo? (chap : Nat) (name : String) : Option LineInfo :=
  lineTable.find? fun i => i.chap == chap && i.name == name

/-- The provision exists and every line number is in range. -/
def srcOk (chap : Nat) (name : String) (lines : List Nat) : Bool :=
  match lineInfo? chap name with
  | none => false
  | some i => lines.all fun l => 1 ≤ l && l ≤ i.lines

def Src.ok (s : Src) : Bool := srcOk s.chap s.name s.lines

/-- Is the state chapter in the corpus? -/
def stateChapterExists (c : Code) (ch : String) : Bool :=
  (corpus c).any fun x => x.id == ch

def Ref.ok (ids : List String) : Ref → Bool
  | .county c n ls => srcOk c n ls
  | .state c s => citesExist [(c, s)]
  | .stateCh c ch => stateChapterExists c ch
  | .norm id => ids.contains id
  | .ext d => d != ""

def Qty.refs : Qty → List Ref
  | .per q _ => q.refs
  | .paramRef _ r => [r]
  | _ => []

def Bound.qtys : Bound → List Qty
  | .eq q | .ge q | .gt q | .le q | .lt q => [q]
  | .between a b => [a, b]

def Cond.refs : Cond → List Ref
  | .ref r => [r]
  | .cmp _ b => b.qtys.flatMap Qty.refs
  | .not c => c.refs
  | .all cs => cs.attach.flatMap fun ⟨c, _⟩ => c.refs
  | .any cs => cs.attach.flatMap fun ⟨c, _⟩ => c.refs
  | _ => []

def Cond.qtys : Cond → List Qty
  | .cmp _ b => b.qtys
  | .not c => c.qtys
  | .all cs => cs.attach.flatMap fun ⟨c, _⟩ => c.qtys
  | .any cs => cs.attach.flatMap fun ⟨c, _⟩ => c.qtys
  | _ => []

def Timing.qtys : Timing → List Qty
  | .within d _ | .before d _ | .after d _ | .lasting d | .every d => [d]
  | .by_ q | .on q | .from_ q => [q]
  | _ => []

def Sanction.qtys : Sanction → List Qty
  | .fine b | .civilPenalty b | .jail b => b.qtys
  | _ => []

def Issue.refs : Issue → List Ref
  | .conflict r _ => [r]
  | .differs r _ _ => [r]
  | _ => []

/-- Every quantity the norm states. -/
def Norm.qtys (n : Norm) : List Qty :=
  n.vals.flatMap (·.b.qtys) ++ n.cond.flatMap Cond.qtys ++ n.except.flatMap Cond.qtys ++
    n.timing.flatMap Timing.qtys ++ n.sanctions.flatMap Sanction.qtys

/-- Every reference the norm makes, wherever it is written. -/
def Norm.allRefs (n : Norm) : List Ref :=
  n.refs ++ n.cond.flatMap Cond.refs ++ n.except.flatMap Cond.refs ++
    n.qtys.flatMap Qty.refs ++ n.issues.flatMap Issue.refs

def validDate (d : Nat) : Bool :=
  let y := d / 10000
  let m := d / 100 % 100
  let dd := d % 100
  1800 ≤ y && y ≤ 2100 && 1 ≤ m && m ≤ 12 && 1 ≤ dd && dd ≤ 31

def Qty.ok : Qty → Bool
  | .money _ => true
  | .num _ u => u != .other ""
  | .frac _ q u => q != 0 && u != .other ""
  | .per q u => q.ok && u != .other ""
  | .date d => validDate d
  | .dayOfYear md => 1 ≤ md / 100 && md / 100 ≤ 12 && 1 ≤ md % 100 && md % 100 ≤ 31
  | .clock hm => hm / 100 ≤ 24 && hm % 100 < 60
  | .param n _ => n != ""
  | .paramRef n _ => n != ""

/-- The value of a plain quantity as a fraction `(numerator, denominator)`,
for comparing the ends of a `between`; `none` when not comparable. -/
def Qty.ratio? : Qty → Option (Nat × Nat)
  | .money c => some (c, 1)
  | .num d _ => some (d.m, 10 ^ d.e)
  | .frac p q _ => some (p, q)
  | _ => none

def Bound.ok : Bound → Bool
  | .between lo hi =>
    lo.ok && hi.ok &&
    match lo.ratio?, hi.ratio? with
    | some (a, b), some (c, d) => a * d ≤ c * b
    | _, _ => true
  | b => b.qtys.all Qty.ok

/-- The fields a kind cannot do without. -/
def Norm.shapeOk (n : Norm) : Bool :=
  match n.kind with
  | .definition => n.term != "" && n.act != ""
  | .obligation | .prohibition | .permission | .power | .procedure
  | .standard | .recommendation | .exemption | .eligibility => n.act != ""
  | .fee => n.vals.any fun v => v.b.qtys.any fun
      | .money _ | .per (.money _) _ | .param _ _ | .paramRef _ _ => true
      | _ => false
  | .penalty => !n.sanctions.isEmpty
  | .deadline => !n.timing.isEmpty
  | .adoption => !n.refs.isEmpty
  | _ => n.act != "" || n.gloss != ""

def Norm.ok (ids : List String) (n : Norm) : Bool :=
  n.id != "" && n.src.ok && n.shapeOk &&
  n.qtys.all Qty.ok &&
  n.vals.all (·.b.ok) &&
  n.allRefs.all (Ref.ok ids)

/-- Ids that occur more than once. -/
def dupIds (ids : List String) : List String :=
  (ids.filter fun i => (ids.filter (· == i)).length > 1).eraseDups

/-- Lines of `(chap, name)` covered by a list of sources: `none` = all of them. -/
def coveredBy (chap : Nat) (name : String) (srcs : List Src) : Option (List Nat) :=
  let mine := srcs.filter fun s => s.chap == chap && s.name == name
  if mine.any (·.lines.isEmpty) then none else some (mine.flatMap (·.lines))

/-- Non-blank lines of a shard item no norm, `SameAs` or `Aside` covers. -/
def uncoveredLines (s : Shard) (chap : Nat) (name : String) : List Nat :=
  match lineInfo? chap name with
  | none => []
  | some i =>
    let srcs := s.norms.map (·.src) ++ s.sameAs.map (·.src) ++ s.asides.map (·.src)
    match coveredBy chap name srcs with
    | none => []
    | some ls => (lns 1 i.lines).filter fun l => !i.blank.contains l && !ls.contains l

/-- Everything wrong with a shard, as messages. A shard file ends with
`#guard shard.problems.isEmpty`; when that fails, `#eval shard.problems`
says why. -/
def Shard.problems (s : Shard) : List String :=
  let ids := s.norms.map (·.id)
  let items := s.items.filterMap fun (c, n) =>
    if (lineInfo? c n).isSome then none else some s!"shard item ({c}, {n}) is not a provision"
  let dups := (dupIds ids).map fun i => s!"duplicate norm id {i}"
  let bad := s.norms.filterMap fun n =>
    if n.ok ids then none else
      let why :=
        (if n.id == "" then ["empty id"] else []) ++
        (if n.src.ok then [] else ["bad src"]) ++
        (if n.shapeOk then [] else ["kind lacks its required fields"]) ++
        (if n.qtys.all Qty.ok && n.vals.all (·.b.ok) then [] else ["malformed quantity"]) ++
        (n.allRefs.filter (!Ref.ok ids ·)).map fun r => s!"unresolved ref {repr r}"
      some s!"norm {n.id}: {why}"
  let same := s.sameAs.filterMap fun x =>
    if x.src.ok && x.canon.ok then none
    else some s!"sameAs {x.src.name} -> {x.canon.name}: bad source"
  let aside := s.asides.filterMap fun x =>
    if x.src.ok && x.refs.all (Ref.ok ids) then none
    else some s!"aside {x.src.name} {x.src.lines}: bad source or unresolved ref"
  let outside := (s.norms.map (·.src) ++ s.sameAs.map (·.src) ++ s.asides.map (·.src)).filterMap
    fun x => if s.items.contains (x.chap, x.name) || (lineInfo? x.chap x.name).isNone then none
      else some s!"source ({x.chap}, {x.name}) is not in the shard (allowed only for narrative provisions you report)"
  let cover := s.items.filterMap fun (c, n) =>
    match uncoveredLines s c n with
    | [] => none
    | ls => some s!"({c}, {n}): lines {ls} not covered"
  items ++ dups ++ bad ++ same ++ aside ++ outside.eraseDups ++ cover

/-! ## Summaries -/

def Kind.label : Kind → String
  | .definition => "definition" | .construction => "construction" | .scope => "scope"
  | .purpose => "purpose" | .establishment => "establishment" | .composition => "composition"
  | .power => "power" | .obligation => "obligation" | .prohibition => "prohibition"
  | .permission => "permission" | .exemption => "exemption" | .eligibility => "eligibility"
  | .procedure => "procedure" | .deadline => "deadline" | .fee => "fee" | .penalty => "penalty"
  | .standard => "standard" | .adoption => "adoption" | .effective => "effective"
  | .amendment => "amendment" | .severability => "severability"
  | .recommendation => "recommendation" | .record => "record"

/-- How many norms of each kind, for reports: `#eval shard.byKind`. -/
def Shard.byKind (s : Shard) : List (String × Nat) :=
  let ks := (s.norms.map (·.kind.label)).eraseDups
  ks.map fun k => (k, (s.norms.filter (·.kind.label == k)).length)

end TxLaw.Harris.Norm
