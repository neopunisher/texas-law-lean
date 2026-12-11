import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 42, Subchapter 42B: residential building code standards

The Order of 8-25-2009 that applies Texas Local Government Code ch. 233,
subch. F ("the Act") to the unincorporated county and sets up the builder's
two notices: a pre-construction notice on the floodplain Development Permit
Application, and a post-final-inspection notice through an on-line system.
Written only from the text in `data/derived/harris/text.jsonl` (chapter 42,
Recitals and Secs 1–6), in three passes:

1. **Types** – a county for the Act's applicability test, the three facts of
   the pre-construction notice, a post-inspection filing.
2. **The text, clause by clause** – Recital 2 (the § 233.152 test as the
   order recites it), Sec 1 (adoption), Sec 2 (the form), Sec 3 (notice before
   construction), Sec 4 (the on-line system), Sec 5 (the 10-day notice),
   Sec 6 (effective date).
3. **Statements and proofs**.

**Units.** Days are `Nat` day numbers; calendar dates are `Nat` in the form
`yyyymmdd` (`20090901` is September 1, 2009), which orders correctly for real
dates.

**Not modelled:** the Act's own building standards, inspection stages and
inspector qualifications (LGC §§ 233.153–233.155), which Sec 1 adopts by
reference and which this file does not restate; the Floodplain Management
regulations that govern how the Development Permit Application is delivered
(chapter 19). Recitals 1 and 3–6 state the court's reasons and are not rules.
This is a reading aid, not legal advice.

Findings stated as theorems or comments:
* Recital 2 recites the Act's population test as "more than 100" (and the
  state text in the corpus says the same); every county with more than 100
  people and an order qualifies, so the border test never matters for such a
  county (`population_test_swallows_border_test`).
* Sec 5 says "On or before the 10" day": read as "10th day", the deadline of
  LGC § 233.154(c) ("not later than the 10th day") (`day10_ok_day11_late`).
* LGC § 233.154(c)(2) also sends the post-inspection notice to "the person for
  whom the new residential construction is being built, if different from the
  builder"; Secs 4–5 provide only the county's on-line system, so that second
  recipient is not served by anything in the order
  (`owner_recipient_not_in_order`).
* Sec 5 lets the *inspector's* filing satisfy the builder's duty
  (`inspector_filing_satisfies`); nothing in the order says what happens
  when an inspector files a notice showing non-compliance — it still
  satisfies the notice duty (`noncompliance_notice_still_satisfies`).
* Sec 2's form fields and Sec 3's notice facts are the same three facts
  (`form_matches_notice`).
-/

namespace TxLaw.Harris.Rules.BuildingResidential

open TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- What Recital 2's applicability test asks about a county. -/
structure County where
  /-- Has "adopted a resolution or order requiring application of the
  provisions of the subchapter". -/
  adoptedOrder : Bool
  /-- "located within 50 miles of an international border" -/
  within50MilesOfBorder : Bool
  population : Nat
  deriving DecidableEq, Repr

/-- The three facts Secs 2–3 ask for. `none` is a blank space on the form. -/
structure PreNotice where
  location : Option String := none
  /-- Approximate commencement date, `yyyymmdd`. -/
  approxStart : Option Nat := none
  /-- Version of the International Residential Code, e.g. "2006". -/
  ircVersion : Option String := none
  deriving DecidableEq, Repr

/-- Who files the post-inspection notice (Secs 4–5). -/
inductive Filer where
  | builder | inspector | other
  deriving DecidableEq, Repr

/-- One required inspection as reported through the on-line system. -/
structure InspectionReport where
  /-- Date of the inspection (day number). -/
  day : Nat
  /-- "whether or not the inspection showed compliance". -/
  compliant : Bool
  deriving DecidableEq, Repr

/-- A filing through the on-line system (Secs 4–5). -/
structure PostNotice where
  filer : Filer
  /-- Day the notice was given. -/
  filedDay : Nat
  /-- Reports given, one per required inspection. -/
  reports : List InspectionReport
  /-- Used the Permit Number of the Development Permit Application (Sec 4). -/
  usedPermitNumber : Bool := true
  deriving DecidableEq, Repr

/-- A new residential construction under the Act. -/
structure Project where
  /-- In the unincorporated portion of Harris County. -/
  unincorporated : Bool
  /-- "subject to the Act" (LGC § 233.153; not restated here). -/
  subjectToAct : Bool
  /-- Number of inspections the Act requires (LGC § 233.154(a)). -/
  requiredInspections : Nat
  /-- Day of the final inspection. -/
  finalInspectionDay : Nat
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Recitals -/

/-- Recital 2 (LGC § 233.152 as the order recites it): the subchapter applies
only to a county that has adopted an order *and* is either within 50 miles of
an international border or "has a population of more than 100". -/
def actApplies (c : County) : Bool :=
  c.adoptedOrder && (c.within50MilesOfBorder || 100 < c.population)

/-- Harris County as Recital 3 describes it: "a county with a population of
more than 100" that adopts this order. The figure is illustrative; any figure
over 100 gives the same result. Not within 50 miles of a border (the text does
not say; the test does not need it). -/
def harris : County := { adoptedOrder := true, within50MilesOfBorder := false, population := 4_700_000 }

/-! ### Sec 1 -/

/-- Sec 1: Subchapter F of LGC ch. 233, "as it may be amended in the future,
shall apply to Harris County". A standing adoption: the version that applies
is whatever is in force on the day (`version` is any label for it). -/
def appliedVersion (inForceOn : Nat → String) (day : Nat) : String := inForceOn day

/-! ### Sec 2 -/

/-- The spaces Sec 2 tells the County Engineer to add to the Development
Permit Application form. -/
inductive FormField where
  | location | approxStart | ircVersion
  deriving DecidableEq, Repr

/-- Sec 2(1)–(3). -/
def sec2Fields : List FormField := [.location, .approxStart, .ircVersion]

/-- A revised form complies with Sec 2 if it has a space for each field. -/
def formOk (spaces : List FormField) : Bool := sec2Fields.all (spaces.contains ·)

/-! ### Sec 3 -/

/-- The facts a `PreNotice` actually fills in. -/
def PreNotice.filled (n : PreNotice) : List FormField :=
  (if n.location.isSome then [.location] else []) ++
  (if n.approxStart.isSome then [.approxStart] else []) ++
  (if n.ircVersion.isSome then [.ircVersion] else [])

/-- Sec 3: "Before beginning construction subject to the Act in the
unincorporated portion of Harris County", the builder gives the three facts on
the Development Permit Application and delivers it to the County Engineer.
`deliveredDay`/`startDay` are day numbers; "before" is strict. -/
def preNoticeOk (n : PreNotice) (delivered : Bool) (deliveredDay startDay : Nat) : Bool :=
  delivered && formOk n.filled && deliveredDay < startDay

/-- Sec 3 applies only to construction subject to the Act in the
unincorporated county. -/
def sec3Applies (p : Project) : Bool := p.unincorporated && p.subjectToAct

/-! ### Sec 4 -/

/-- What Sec 4's on-line system must let a builder or inspector do. -/
inductive Capability where
  /-- "obtain a user names and passwords" -/
  | credentials
  /-- connect to the proper page "by using the Permit Number" -/
  | permitNumberLookup
  /-- "provide the date of each inspection required under the Act" -/
  | inspectionDates
  /-- "indicate whether or not the inspection showed compliance" -/
  | complianceFlag
  deriving DecidableEq, Repr

def sec4Capabilities : List Capability :=
  [.credentials, .permitNumberLookup, .inspectionDates, .complianceFlag]

/-- Sec 4: a system meets the order if it offers every capability, to both
builders and inspectors. -/
def systemOk (forBuilders forInspectors : List Capability) : Bool :=
  sec4Capabilities.all (forBuilders.contains ·) && sec4Capabilities.all (forInspectors.contains ·)

/-! ### Sec 5 -/

/-- Sec 5: "On or before the 10" day after the date of the final inspection"
— read as the 10th day. -/
def postNoticeDeadlineDays : Nat := 10

/-- Sec 5: who may give the notice. The builder "shall be responsible", but
"provision of such notice by the inspector ... shall also satisfy the
requirement". -/
def filerCounts : Filer → Bool
  | .builder => true
  | .inspector => true
  | .other => false

/-- Sec 5: the post-inspection notice satisfies the builder's duty if a
builder or inspector gives it through the system, by day 10 after the final
inspection, with a date and a compliance indication for each required
inspection. -/
def postNoticeOk (p : Project) (n : PostNotice) : Bool :=
  filerCounts n.filer && n.usedPermitNumber &&
  n.filedDay ≤ p.finalInspectionDay + postNoticeDeadlineDays &&
  p.requiredInspections ≤ n.reports.length

/-- Sec 5 applies only to construction subject to the Act in the
unincorporated county. -/
def sec5Applies (p : Project) : Bool := p.unincorporated && p.subjectToAct

/-- Who the post-inspection notice goes to. -/
inductive Recipient where
  | county | personBuiltFor
  deriving DecidableEq, Repr

/-- Recipients the order provides for (Secs 4–5: the on-line system). -/
def orderRecipients : List Recipient := [.county]

/-- Recipients LGC § 233.154(c) names when the person built for is not the
builder. -/
def statuteRecipients : List Recipient := [.county, .personBuiltFor]

/-! ### Sec 6 -/

/-- Sec 6: "This subchapter shall be effective September 1, 2009." -/
def effectiveDate : Nat := 20090901

/-- Date of the order (8-25-2009). -/
def orderDate : Nat := 20090825

def inEffect (date : Nat) : Bool := effectiveDate ≤ date

/-! ## 3. Statements and proofs -/

def countyCites : List (Nat × String) :=
  [(42, "Recitals"), (42, "Sec_1_Residential_Building_Code_Standards"),
   (42, "Sec_2_Development_Permit_Application"), (42, "Sec_3_Notifications_By_Builder"),
   (42, "Sec_4_On_Line_System"), (42, "Sec_5_Dates_Of_Inspections"),
   (42, "Sec_6_Effective_Date")]

#guard countyCitesExist countyCites

/-- The state sections the order applies and recites. -/
def cites : List (Code × String) := [(.LG, "233.152"), (.LG, "233.154"), (.LG, "233.157")]

#guard citesExist cites

/-- Harris County meets Recital 2's test. -/
theorem harris_applies : actApplies harris = true := by decide

/-- Without the order the Act does not apply, whatever the county's size. -/
theorem no_order_no_act (b : Bool) (n : Nat) :
    actApplies { adoptedOrder := false, within50MilesOfBorder := b, population := n } = false := by
  simp [actApplies]

/-- **The population test swallows the border test.** For a county with an
order and more than 100 people, the border test changes nothing. -/
theorem population_test_swallows_border_test (b : Bool) (n : Nat) (h : 100 < n) :
    actApplies { adoptedOrder := true, within50MilesOfBorder := b, population := n } = true := by
  simp [actApplies, h]

/-- A county of exactly 100 people is not "more than 100". -/
theorem exactly_100_needs_border :
    actApplies { adoptedOrder := true, within50MilesOfBorder := false, population := 100 } = false := by
  decide

/-- Sec 2's form and Sec 3's notice ask for the same three facts: a fully
filled form satisfies `formOk`. -/
theorem form_matches_notice :
    formOk ({ location := some "x", approxStart := some 20100101, ircVersion := some "2006" } : PreNotice).filled
      = true := by decide

/-- Leaving the IRC version blank fails Sec 3. -/
theorem blank_version_fails (d s : Nat) :
    preNoticeOk { location := some "x", approxStart := some 1 } true d s = false := by
  simp [preNoticeOk, formOk, PreNotice.filled, sec2Fields]

/-- Notice delivered on the day construction begins is not "before". -/
theorem same_day_too_late (n : PreNotice) (d : Nat) : preNoticeOk n true d d = false := by
  simp [preNoticeOk]

/-- Day 10 after the final inspection is on time, day 11 is late. -/
theorem day10_ok_day11_late (p : Project) (r : List InspectionReport)
    (hr : p.requiredInspections ≤ r.length) :
    postNoticeOk p { filer := .builder, filedDay := p.finalInspectionDay + 10, reports := r } = true ∧
    postNoticeOk p { filer := .builder, filedDay := p.finalInspectionDay + 11, reports := r } = false := by
  simp [postNoticeOk, filerCounts, postNoticeDeadlineDays, hr]

/-- The inspector's filing satisfies the builder's duty exactly when the
builder's own identical filing would. -/
theorem inspector_filing_satisfies (p : Project) (d : Nat) (r : List InspectionReport) (u : Bool) :
    postNoticeOk p { filer := .inspector, filedDay := d, reports := r, usedPermitNumber := u } =
    postNoticeOk p { filer := .builder, filedDay := d, reports := r, usedPermitNumber := u } := by
  simp [postNoticeOk, filerCounts]

/-- A filing by anyone else (an owner, a lender) never satisfies Sec 5. -/
theorem other_filer_fails (p : Project) (d : Nat) (r : List InspectionReport) (u : Bool) :
    postNoticeOk p { filer := .other, filedDay := d, reports := r, usedPermitNumber := u } = false := by
  simp [postNoticeOk, filerCounts]

/-- **A notice showing non-compliance still satisfies the notice duty.** Sec 5
requires indicating "whether or not" compliance was shown; the order attaches
no consequence to a "not" (the Act's penalty, LGC § 233.157(a)(2), is not
restated in the order). -/
theorem noncompliance_notice_still_satisfies :
    postNoticeOk { unincorporated := true, subjectToAct := true, requiredInspections := 3,
                   finalInspectionDay := 100 }
      { filer := .builder, filedDay := 105,
        reports := [⟨10, true⟩, ⟨50, false⟩, ⟨100, false⟩] } = true := by decide

/-- **The owner is not served.** LGC § 233.154(c)(2) names the person built
for as a second recipient; the order's system reaches only the county. -/
theorem owner_recipient_not_in_order :
    Recipient.personBuiltFor ∈ statuteRecipients ∧ Recipient.personBuiltFor ∉ orderRecipients := by
  decide

/-- Sec 4 needs every capability for inspectors too: a builder-only system
fails. -/
theorem builder_only_system_fails : systemOk sec4Capabilities [] = false := by decide

/-- The order was made a week before it took effect. -/
theorem order_before_effective : orderDate < effectiveDate ∧ inEffect orderDate = false ∧
    inEffect 20090901 = true := by decide

/-- Secs 3 and 5 reach the same projects. -/
theorem sec3_sec5_same_scope (p : Project) : sec3Applies p = sec5Applies p := rfl

/-! ### Worked cases -/

-- A house in unincorporated Harris County: notice on day 5, construction day 9.
example : preNoticeOk { location := some "123 Elm", approxStart := some 20100110, ircVersion := some "2006" }
    true 5 9 = true := by decide
-- Three inspections reported by the inspector eight days after the final one.
example : postNoticeOk { unincorporated := true, subjectToAct := true, requiredInspections := 3, finalInspectionDay := 200 }
      { filer := .inspector, filedDay := 208, reports := [⟨20, true⟩, ⟨90, true⟩, ⟨200, true⟩] } = true := by
  decide
-- Only two of three inspections reported: not enough.
example : postNoticeOk { unincorporated := true, subjectToAct := true, requiredInspections := 3, finalInspectionDay := 200 }
      { filer := .builder, filedDay := 201, reports := [⟨20, true⟩, ⟨200, true⟩] } = false := by decide

end TxLaw.Harris.Rules.BuildingResidential
