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
| `MUST` | `Kind.obligation` |
| `SHANT` / `MUST NOT` | `Kind.prohibition` |
| `MAY` | `Kind.permission` |
| the action | `Norm.act` (a prose gloss, not a declared L4 action) |
| `IF c THEN rule ELSE FULFILLED` | `Norm.cond` (all) and `Norm.except` (none) |
| `WITHIN n` | `Timing.within n event` |
| `LEST BREACH BY p BECAUSE r` | `Norm.sanctions` |
| `HENCE` | no field: what follows compliance is not recorded |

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
  the sketch writes it as the `BECAUSE` reason of the default `BREACH`. A
  sanction that is itself a duty (to pay a fine) could become a `LEST` rule
  of its own; the norm layer does not record whom that duty would bind.
* Every L4 rule here would need its party, its action and its conditions
  declared (`DECLARE`, `GIVEN`) before L4 accepts it. The sketch quotes them
  as backticked names and leaves the declarations out, so the text is the
  shape of the rule, not a file L4's checker has accepted.
-/

namespace TxLaw.Harris.Norm

/-- The L4 modal for a norm's kind: `MUST`, `SHANT` or `MAY`
(<https://legalese.com/l4/reference/regulative/PARTY>). Other kinds have none. -/
def Kind.l4Modal : Kind → Option String
  | .obligation => some "MUST"
  | .prohibition => some "SHANT"
  | .permission => some "MAY"
  | _ => none

/-- Does a breach follow when the deadline passes without the action? L4:
yes for `MUST`, never for `MAY`; for `SHANT`, a breach follows the action,
not the deadline. -/
def Kind.l4Lest : Kind → Bool
  | .obligation | .prohibition => true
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

/-- The `LEST` line, when the norm states a sanction: a breach by the bound
party, with the sanctions as the reason
(<https://legalese.com/l4/reference/regulative/BECAUSE>). Without a stated
sanction, L4's default (`BREACH` for `MUST` and `SHANT`) applies and no line
is written. -/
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

/-- The norm as an L4 regulative rule, or `none` when its kind has no L4
modal. The result is a sketch: names are quoted, not declared. -/
def Norm.toL4? (n : Norm) : Option String := do
  let m ← n.kind.l4Modal
  let body := [some n.who.l4Party, some (m ++ " " ++ l4Quote n.act), n.l4Within?, n.l4Lest?].filterMap _root_.id
  let head := s!"-- {n.id}: Harris County Code ch. {n.src.chap}, {n.src.name}"
  match n.l4Guard? with
  | none => pure ("\n".intercalate (head :: body))
  | some g =>
    pure ("\n".intercalate ([head, s!"IF {g}", "THEN"] ++ body.map ("  " ++ ·) ++ ["ELSE FULFILLED"]))

/-- How many of `ns` have an L4 modal, and of those how many carry a
`WITHIN` and a `LEST`. -/
def l4Coverage (ns : List Norm) : Nat × Nat × Nat :=
  let ds := ns.filter (·.kind.l4Modal.isSome)
  (ds.length, (ds.filter (·.l4Within?.isSome)).length, (ds.filter (·.l4Lest?.isSome)).length)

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
#guard l4Coverage [ex1, ex2, { ex1 with kind := .definition }] == (2, 1, 1)

end TxLaw.Harris.Norm
