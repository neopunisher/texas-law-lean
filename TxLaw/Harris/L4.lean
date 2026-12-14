import TxLaw.Harris.Norm

/-!
# Norms as L4 regulative rules

The norm layer (`TxLaw.Harris.Norm`) and L4's regulative rules describe the
same thing: a party who must, may or must not do something, under conditions,
by a deadline, with a consequence if they do not. This module states the
correspondence and writes each obligation, prohibition and permission as an
L4 regulative rule, so that a norm can be read in L4's terms or carried into
L4 and run against a trace of events.

L4 reference:
* Regulative rules: <https://legalese.com/l4/reference/regulative>
* `PARTY`, `MUST`, `MAY`, `SHANT`, `DO`: <https://legalese.com/l4/reference/regulative/PARTY>
* `WITHIN`, `HENCE`, `LEST`, `PROVIDED`, `BREACH`, `RAND`, `ROR`:
  <https://legalese.com/l4/reference/regulative/consequences>
* `BECAUSE`: <https://legalese.com/l4/reference/regulative/BECAUSE>
* The `DEONTIC` type: <https://legalese.com/l4/reference/regulative/DEONTIC>
* Events and `#TRACE`: <https://legalese.com/l4/reference/regulative/EVENT>

## The correspondence

| L4 | Norm |
|---|---|
| `PARTY p` | `Norm.who` (`Party`) |
| `MUST` | `Kind.obligation`, `Kind.deadline`, `Kind.standard` |
| `SHANT` / `MUST NOT` | `Kind.prohibition` |
| `MAY` | `Kind.permission` |
| the action | `Norm.act` (a prose gloss, not a declared L4 action) |
| `IF c THEN rule ELSE FULFILLED` | `Norm.cond` (all) and `Norm.except` (none) |
| `WITHIN n` | `Timing.within n event` |
| `LEST BREACH BY p BECAUSE r` | `Norm.sanctions` |
| `WITHIN` (in another clause) | `Norm.within`: links to `deadline` norms |
| `HENCE` | `Norm.hence`: links to what follows compliance |
| `LEST` (in another clause) | `Norm.lest`: links to `penalty`, `ground` or duty norms |

Where the two differ:
* L4's `WITHIN` counts from the moment the rule becomes active, on a timeline
  with no fixed unit. `Timing.within d event` counts from a named event in a
  named unit. The sketch writes `WITHIN n` only for a `within` in a single
  unit of time and keeps the unit and the event in a comment; it treats the
  event as the moment the rule becomes active.
* L4's `PROVIDED` is a condition on the *action* (an event that fails it does
  not count). `Norm.cond` and `Norm.except` say when the *norm applies*, which
  in L4 is an `IF ... THEN rule ELSE FULFILLED` around the rule, as the
  consequences page shows.
* L4 has no separate modal for a power (`Kind.power`: "is authorized to"):
  `MAY` is a liberty. Powers, exemptions, procedures and the other kinds are
  not written as L4 rules here.
* A sanction is a consequence in law, not a further duty of the violator, so
  the sketch writes it, and the sanctions of `penalty` and `ground` norms
  that `lest` links to, as the `BECAUSE` reason of the default `BREACH`. A
  linked duty or permission (to correct, to request a hearing) is written as
  a nested `LEST` rule.
* Every L4 rule here would need its party, its action and its conditions
  declared (`DECLARE`, `GIVEN`) before L4 accepts it. The sketch quotes them
  as backticked names and leaves the declarations out, so the text is the
  shape of the rule, not a file L4's checker has accepted.
-/

namespace TxLaw.Harris.Norm

/-- The L4 modal for a norm's kind: `MUST`, `SHANT` or `MAY`
(<https://legalese.com/l4/reference/regulative/PARTY>). A `deadline` (who
must do what by when) and a `standard` (what must be met) are duties. Other
kinds have none. -/
def Kind.l4Modal : Kind → Option String
  | .obligation | .deadline | .standard => some "MUST"
  | .prohibition => some "SHANT"
  | .permission => some "MAY"
  | _ => none

/-- Does a breach follow when the deadline passes without the action? L4:
yes for `MUST`, never for `MAY`; for `SHANT`, a breach follows the action,
not the deadline. -/
def Kind.l4Lest : Kind → Bool
  | .obligation | .prohibition | .deadline | .standard => true
  | _ => false

/-- A backticked L4 name. L4 quotes multi-word names in backticks; a backtick
inside the text becomes an apostrophe. -/
def l4Quote (s : String) : String :=
  "`" ++ (s.map fun c => if c == '`' then '\'' else c) ++ "`"

/-- The party's name, as printed or as the constructor says. -/
partial def Party.l4Name : Party → String
  | .commissionersCourt => "Commissioners Court"
  | .county => "Harris County"
  | .countyJudge => "County Judge"
  | .commissioner => "Commissioner"
  | .countyAttorney => "County Attorney"
  | .countyEngineer => "County Engineer"
  | .countyClerk => "County Clerk"
  | .countyAuditor => "County Auditor"
  | .countyTreasurer => "County Treasurer"
  | .countyAdministrator => "County Administrator"
  | .purchasingAgent => "Purchasing Agent"
  | .taxAssessorCollector => "Tax Assessor-Collector"
  | .sheriff => "Sheriff"
  | .constable => "Constable"
  | .fireMarshal => "Fire Marshal"
  | .lawEnforcement => "peace officer"
  | .dept n | .official n | .body n | .outside n | .role n => n
  | .member p => "member of " ++ Party.l4Name p
  | .anyPerson => "any person"
  | .publicMember => "member of the public"
  | .unspecified => "unspecified"
  | .anyOf ps => " or ".intercalate (ps.map Party.l4Name)
  | .allOf ps => " and ".intercalate (ps.map Party.l4Name)
  | .eachOf ps => "each of " ++ ", ".intercalate (ps.map Party.l4Name)
  | .agentOf p => "agent of " ++ Party.l4Name p
  | .inferred p => Party.l4Name p

/-- The `PARTY` line. L4's `PARTY` names one party; joint and "each of"
actors are kept as one quoted name. -/
def Party.l4Party (p : Party) : String := "PARTY " ++ l4Quote p.l4Name

def UoM.l4Word : UoM → Option String
  | .second => some "seconds" | .minute => some "minutes" | .hour => some "hours"
  | .day => some "days" | .calendarDay => some "calendar days"
  | .businessDay => some "business days" | .workingDay => some "working days"
  | .week => some "weeks" | .month => some "months" | .year => some "years"
  | _ => none

/-- A `WITHIN` line for a `Timing.within` in whole units of time, with the
unit and the starting event kept in a comment
(<https://legalese.com/l4/reference/regulative/consequences#within>). -/
def Timing.l4Within? : Timing → Option String
  | .within (.num ⟨n, 0⟩ u) ev =>
    (UoM.l4Word u).map fun w => s!"WITHIN {n}  -- {w} after {ev}"
  | _ => none

/-- The deadline, if the norm has exactly one `WITHIN`-shaped time limit. -/
def Norm.l4Within? (n : Norm) : Option String :=
  match n.timing.filterMap Timing.l4Within? with
  | [w] => some w
  | _ => none

partial def Cond.l4Gloss : Cond → String
  | .fact g => g
  | .is p => "is " ++ p.l4Name
  | .cmp what _ => what ++ " within the stated bound"
  | .ref _ => "as the cited provision provides"
  | .not c => "not " ++ Cond.l4Gloss c
  | .all cs => " and ".intercalate (cs.map Cond.l4Gloss)
  | .any cs => " or ".intercalate (cs.map Cond.l4Gloss)
  | .time _ => "at the stated time"

def Sanction.l4Gloss : Sanction → String
  | .offense (some _) => "graded offense"
  | .offense none => "offense"
  | .fine _ => "fine" | .civilPenalty _ => "civil penalty" | .jail _ => "jail"
  | .eachDaySeparate => "each day a separate violation"
  | .denyPermit => "permit denied" | .suspendPermit => "permit suspended"
  | .revokePermit => "permit revoked" | .refuseRenewal => "renewal refused"
  | .injunction => "injunction" | .removal g => "removal from " ++ g
  | .contempt => "contempt" | .forfeiture g => "forfeiture of " ++ g
  | .abatementAtCost g => "abatement at cost: " ++ g | .other g => g
  | .asProvided _ g => if g.isEmpty then "as the cited law provides" else g
  | .violationOf _ => "a violation"
  | .eachSeparate u => "each " ++ u ++ " a separate violation"
  | .discretionary _ => "discretionary sanction"
  | .voidPermit => "permit void" | .reject w => "rejected: " ++ w
  | .waiverOfRights w => "waiver of " ++ w | .discipline w => "discipline: " ++ w
  | .withhold w => "withheld: " ++ w | .administrative w => w
  | .liability w => "liability: " ++ w

/-- The reason for a breach: the sanctions the norm states, and those of the
`penalty` and `ground` norms its `lest` links name
(<https://legalese.com/l4/reference/regulative/BECAUSE>). -/
def Norm.l4Reason (find : String → Option Norm) (n : Norm) : List String :=
  let linked := (n.lest.filterMap find).filter fun m => !m.kind.deontic
  (n.sanctions ++ linked.flatMap (·.sanctions)).map Sanction.l4Gloss |>.eraseDups

/-- The `LEST` line, when the norm states a sanction: a breach by the bound
party, with the sanctions as the reason. Without a stated sanction, L4's
default (`BREACH` for `MUST` and `SHANT`) applies and no line is written. -/
def Norm.l4Lest? (n : Norm) : Option String :=
  if n.kind.l4Lest && !n.sanctions.isEmpty then
    let why := "; ".intercalate (n.sanctions.map Sanction.l4Gloss)
    some s!"LEST BREACH BY {l4Quote n.who.l4Name} BECAUSE \"{why}\""
  else none

/-- The condition under which the norm applies, as one L4 condition, or
`none` when it always applies. -/
def Norm.l4Guard? (n : Norm) : Option String :=
  let pos := n.cond.map (l4Quote ∘ Cond.l4Gloss)
  let neg := n.except.map fun c => "NOT " ++ l4Quote c.l4Gloss
  match pos ++ neg with
  | [] => none
  | cs => some (" AND ".intercalate cs)

/-- The deadline: the norm's own `within`, else the one `WITHIN`-shaped time
limit of the `deadline` norms its `within` links name. -/
def Norm.l4WithinVia? (find : String → Option Norm) (n : Norm) : Option String :=
  n.l4Within?.orElse fun _ =>
    match (n.within.filterMap find).flatMap (·.timing.filterMap Timing.l4Within?) with
    | [w] => some w
    | _ => none

/-- A norm that is not written as an L4 rule, for a comment line. -/
def Norm.l4Note (n : Norm) : String :=
  s!"{n.id} ({n.kind.label}): {n.who.l4Name}: {n.act}"

def indent (ls : List String) : List String := ls.map ("  " ++ ·)

/-- Several rules side by side, all of which must be met: L4's `RAND`
(<https://legalese.com/l4/reference/regulative/consequences#rand-and-ror>). -/
def l4Rand : List (List String) → List String
  | [] => []
  | [r] => r
  | r :: rs => r ++ rs.flatMap fun x => "RAND" :: x

/-- The lines of the rule for `n`, following its `hence` and `lest` links to
`fuel` levels. Linked obligations, prohibitions and permissions become nested
rules; linked norms of other kinds become comments. -/
def Norm.l4Lines (find : String → Option Norm) : Nat → Norm → Option (List String)
  | fuel, n => do
    let m ← n.kind.l4Modal
    guard (!n.act.isEmpty)
    let nested (ids : List String) : List (List String) × List String :=
      let ms := ids.filterMap find
      match fuel with
      | 0 => ([], ms.map Norm.l4Note)
      | f + 1 =>
        let rules := (ms.filter (·.kind.deontic)).filterMap (Norm.l4Lines find f)
        (rules, (ms.filter (!·.kind.deontic)).map Norm.l4Note)
    let (henceRules, henceNotes) := nested n.hence
    let (lestRules, lestNotes) := nested n.lest
    let lestNotes := if n.kind.l4Lest then lestNotes else []
    let reason := n.l4Reason find
    let hence := if henceRules.isEmpty then henceNotes.map ("-- HENCE " ++ ·)
      else henceNotes.map ("-- HENCE " ++ ·) ++ ["HENCE"] ++ indent (l4Rand henceRules)
    let lest :=
      if !n.kind.l4Lest then []
      else if !lestRules.isEmpty then
        (if reason.isEmpty then [] else [s!"-- on breach: {"; ".intercalate reason}"]) ++
          ["LEST"] ++ indent (l4Rand lestRules)
      else if !reason.isEmpty then
        [s!"LEST BREACH BY {l4Quote n.who.l4Name} BECAUSE \"{"; ".intercalate reason}\""]
      else []
    -- A linked penalty already shows as the `BECAUSE` reason.
    let shown := (n.lest.filterMap find).filter fun x => !x.kind.deontic && !x.sanctions.isEmpty
    let lestNotes := lestNotes.filter fun l => !shown.any (l == ·.l4Note)
    let body := [n.who.l4Party, m ++ " " ++ l4Quote n.act] ++
      (n.l4WithinVia? find).toList ++ hence ++ lestNotes.map ("-- LEST " ++ ·) ++ lest
    match n.l4Guard? with
    | none => pure body
    | some g => pure ([s!"IF {g}", "THEN"] ++ indent body ++ ["ELSE FULFILLED"])

/-- The norm as an L4 regulative rule, following its links through `find`,
or `none` when its kind has no L4 modal. The result is a sketch: names are
quoted, not declared. -/
def Norm.toL4With (find : String → Option Norm) (n : Norm) : Option String := do
  let ls ← n.l4Lines find 2
  pure ("\n".intercalate (s!"-- {n.id}: Harris County Code ch. {n.src.chap}, {n.src.name}" :: ls))

/-- The norm alone, without following links. -/
def Norm.toL4? (n : Norm) : Option String := n.toL4With fun _ => none

/-- How many of `ns` have an L4 modal, and of those how many carry a
`WITHIN`, a `LEST` and a `HENCE`, following links within `ns`. -/
def l4Coverage (ns : List Norm) : Nat × Nat × Nat × Nat :=
  let find := fun i => ns.find? (·.id == i)
  let ds := ns.filter fun n => n.kind.deontic && !n.act.isEmpty
  (ds.length, (ds.filter (·.l4WithinVia? find |>.isSome)).length,
    (ds.filter fun n => n.kind.l4Lest && (!(n.l4Reason find).isEmpty ||
      (n.lest.filterMap find).any (·.kind.deontic))).length,
    (ds.filter (!·.hence.isEmpty)).length)

/-! ## Examples -/

private def ex1 : Norm :=
  { id := "x.notify", src := src 20 "Sec_6_Hearings", kind := .obligation,
    who := .dept "Public Health", act := "notify the permit holder of the hearing",
    timing := [.within (qty 3 .businessDay) "receipt of the request"] }

#guard ex1.toL4? == some "-- x.notify: Harris County Code ch. 20, Sec_6_Hearings
PARTY `Public Health`
MUST `notify the permit holder of the hearing`
WITHIN 3  -- business days after receipt of the request"

private def ex2 : Norm :=
  { id := "x.noTow", src := src 20 "Sec_9", kind := .prohibition, who := .anyPerson,
    act := "tow a mobile unit with a commercial tow vehicle",
    cond := [.fact "the unit is a trailer"], except := [.fact "the unit is empty"],
    sanctions := [.revokePermit] }

#guard ex2.toL4? == some "-- x.noTow: Harris County Code ch. 20, Sec_9
IF `the unit is a trailer` AND NOT `the unit is empty`
THEN
  PARTY `any person`
  SHANT `tow a mobile unit with a commercial tow vehicle`
  LEST BREACH BY `any person` BECAUSE \"permit revoked\"
ELSE FULFILLED"

-- A permission takes no `LEST`, even with a sanction recorded.
#guard ({ ex2 with kind := .permission }).l4Lest? == none
-- A power is not a liberty: no L4 modal.
#guard ({ ex1 with kind := .power }).toL4? == none
-- A deadline in a non-time unit, or two deadlines, gives no `WITHIN`.
#guard ({ ex1 with timing := [.within (qty 3 .businessDay) "a", .within (qty 5 .day) "b"] }).l4Within? == none
#guard l4Coverage [ex1, ex2, { ex1 with kind := .definition }] == (2, 1, 1, 0)

/-! ### Linked norms -/

private def y0 : Norm :=
  { id := "y.apply", src := src 20 "Sec_4", kind := .obligation, who := .role "operator",
    act := "apply for a permit", within := ["y.when"], hence := ["y.review"], lest := ["y.pen"] }

private def shard3 : List Norm :=
  [ y0,
    { id := "y.when", src := src 20 "Sec_4", kind := .deadline,
      timing := [.within (qty 30 .day) "the start of operations"] },
    { id := "y.review", src := src 20 "Sec_4", kind := .obligation, who := .dept "Public Health",
      act := "review the application", timing := [.within (qty 10 .businessDay) "receipt"] },
    { id := "y.pen", src := src 20 "Sec_7", kind := .penalty, who := .role "operator",
      sanctions := [.offense (some .classC)] } ]

private def find3 (i : String) : Option Norm := shard3.find? (·.id == i)

#guard (y0.toL4With find3) == some "-- y.apply: Harris County Code ch. 20, Sec_4
PARTY `operator`
MUST `apply for a permit`
WITHIN 30  -- days after the start of operations
HENCE
  PARTY `Public Health`
  MUST `review the application`
  WITHIN 10  -- business days after receipt
LEST BREACH BY `operator` BECAUSE \"graded offense\""

#guard l4Coverage shard3 == (2, 2, 1, 1)
#guard (y0.linkProblems find3).isEmpty
#guard (({ y0 with within := ["y.review", "y.pen"], lest := ["y.when", "nope"] }).linkProblems find3).length == 2
#guard (({ y0 with kind := .permission }).linkProblems find3) == ["a permission has no lest"]

end TxLaw.Harris.Norm
