import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 26, Article V: booting and towing delinquent vehicles

Written from the printed code (Supplement No. 92), §§ 26-261 to 26-268.

1. **Types** – a parking citation (day issued, whether it was cleared and when,
   whether it is a disability-space citation, whether the present owner held the
   vehicle then).
2. **The text** – "unresolved" and "delinquent vehicle" (§ 26-261), the notice
   before listing (§ 26-263), when an officer may tow instead of boot and when a
   booted vehicle may be towed (§ 26-264), the service hours of lots and boot
   crews (§ 26-264(d)–(e)), release (§ 26-265), the hearing windows (§ 26-266),
   the offenses (§ 26-267) and release from the compound (§ 26-268).
3. **Statements and proofs.**

Findings, each stated as a theorem:

* **A broken cross-reference.** § 26-267(c) forbids removing "any notice placed
  upon a booted vehicle under section 26-265(b)(3)". § 26-265 has no lettered
  subsections; the notice is placed under § 26-264(b)(3)
  (`notice_reference_is_broken`). Read as a reference to § 26-264(b)(3), the
  offense works.
* **A condition that cannot be met.** § 26-268 requires a hearing within two
  hours "if the towing was not initiated at a time otherwise authorized for
  towing under subsection (c) of section 26-264", but § 26-264(c) says "A vehicle
  may be booted or towed at any time on any day" (`every_time_is_authorized`), so
  the two-hour hearing never becomes due (`two_hour_hearing_never_due`).
* **The earliest listing.** A citation is "unresolved" only after 30 days, and the
  notice, at least 15 days before listing, needs a vehicle that is already
  delinquent or has two unresolved citations (§ 26-263(c)). So no vehicle can be
  listed before the 46th day after some citation was issued
  (`listing_needs_46_days`, `earliest_listing`).
* **One disability citation is enough** to make a vehicle delinquent, where other
  citations need three (`one_disability_citation_suffices`).
* **Late hearings cost storage regardless of outcome** (§ 26-266(g)), worked out.

Not modelled: what evidence the hearing officer weighs (§ 26-266(e)), the bond
mechanics (§ 26-266(c)), the claimant's proof of identity (§ 26-265). A reading
aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch26Delinquent

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- Article V's state references: the abandoned-vehicle auction procedure that
unredeemed towed vehicles follow (§ 26-265), and the justice-court tow hearing
offered as an alternative (§ 26-266(h)). -/
def cites : List (Code × String) := [(.TN, "683.001"), (.OC, "2308.452"), (.OC, "2308.456")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["26-261", "26-262", "26-263", "26-264", "26-265", "26-266", "26-267", "26-268"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types -/

/-- A parking citation on a vehicle. Days are counted from a fixed origin. -/
structure Citation where
  issued : Nat
  /-- the day an appearance cleared it, if one has -/
  appeared : Option Nat
  /-- "related to parking in a space designated for a transport vehicle for a
  person with disabilities" -/
  disability : Bool
  /-- issued "during the time the vehicle has been registered to or otherwise
  held by the owner" -/
  currentOwner : Bool
  deriving DecidableEq, Repr

/-! ## 2. The text -/

/-- § 26-261 "Unresolved, with respect to a 'parking citation,' means a
citation issued and not cleared by an appearance within 30 days of issuance."
Under § 1-2 the day of issuance is not counted, so day `issued + 30` is the
last day to appear. A late appearance still resolves it from that day on:
§ 26-263(e)(1) takes a vehicle off the list when "All unresolved parking
citations ... are resolved by appearance", § 26-265 releases it on "an
appearance ... on all unresolved parking citations", and the delinquent-vehicle
definition counts only citations that "are outstanding". -/
def unresolved (today : Nat) (c : Citation) : Bool :=
  decide (c.issued + 30 < today) &&
    match c.appeared with
    | some a => decide (today < a)
    | none => true

/-- The citations that count for the present owner. -/
def counting (today : Nat) (cs : List Citation) : List Citation :=
  cs.filter fun c => c.currentOwner && unresolved today c

/-- § 26-261 "Delinquent vehicle means any vehicle on which three or more
unresolved parking citations are outstanding or on which any single unresolved
parking citation related to parking in a space designated for a transport
vehicle for a person with disabilities is outstanding, which citations were
issued during the time the vehicle has been registered to or otherwise held by
the owner." And "Vehicle means either a 'motor vehicle' or a 'trailer' ...
provided that it shall not include a vehicle registered to any governmental
entity or agency thereof." -/
def delinquent (today : Nat) (cs : List Citation) (governmentRegistered : Bool := false) : Bool :=
  !governmentRegistered &&
    (decide (3 ≤ (counting today cs).length) || (counting today cs).any (·.disability))

/-- § 26-263(c): "At least 15 days prior to placing a delinquent vehicle on the
delinquent vehicle list, the parking official shall mail a notice". -/
def noticeTimely (noticeDay listDay : Nat) : Bool := noticeDay + 15 ≤ listDay

/-- § 26-263(c): what must be true when the notice goes out. It lists the
"unresolved parking citations" of a delinquent vehicle; or, "For a vehicle that is
not yet a delinquent vehicle", it advises "that there are already two unresolved
parking citations and that a third parking citation (which shall also be
specified in the notice) will become unresolved if an appearance is not made
thereon by the date specified for placement". `listDay` stands for that date. -/
def noticeGrounds (cs : List Citation) (noticeDay listDay : Nat) : Bool :=
  delinquent noticeDay cs ||
    (decide (2 ≤ (counting noticeDay cs).length) &&
      cs.any fun c => c.currentOwner && decide (c.issued ≤ noticeDay) &&
        !unresolved noticeDay c && unresolved listDay c)

/-- § 26-263(d): a request for a hearing on the notice. -/
structure HearingRequest where
  /-- the day the clerk of the municipal courts received it -/
  received : Nat
  /-- "the date specified in the notice for placement of the vehicle on the
  delinquent vehicle list" -/
  dateSpecified : Nat
  /-- has the applicant been afforded the opportunity for a hearing? -/
  afforded : Bool
  deriving DecidableEq, Repr

/-- § 26-263(d): a request received "before the date specified" gets "an
opportunity for a hearing prior to placement of the vehicle on the delinquent
vehicle list". Is that opportunity still owed? -/
def hearingOwed : Option HearingRequest → Bool
  | none => false
  | some r => decide (r.received < r.dateSpecified) && !r.afforded

/-- § 26-263(b)–(d): may the vehicle be listed on `listDay`? "after notice has been
issued as provided in subsection (c), and a hearing, if requested, under
subsection (d)": delinquent then, noticed at least 15 days before on grounds (c)
allows, and no requested hearing still owed. -/
def mayList (cs : List Citation) (noticeDay listDay : Nat) (governmentRegistered : Bool := false)
    (hearing : Option HearingRequest := none) : Bool :=
  delinquent listDay cs governmentRegistered && noticeTimely noticeDay listDay &&
    noticeGrounds cs noticeDay listDay && !hearingOwed hearing

/-- § 26-263(e): once listed, a vehicle comes off only if "(1) All unresolved
parking citations ... are resolved by appearance; (2) ... the vehicle was not
registered to its current owner at the time ...; (3) ... title ... has been
transferred; or (4) ... the placement ... was erroneous." -/
def comesOff (allResolved notOwnerThen transferred erroneous : Bool) : Bool :=
  allResolved || notOwnerThen || transferred || erroneous

/-! ### § 26-264: booting and towing -/

/-- § 26-264(a)(1)–(6): why an officer may tow instead of boot. -/
structure TowGrounds where
  /-- (1) parked in violation of a parking law when found -/
  illegallyParked : Bool
  /-- (2) towing by a peace officer otherwise authorized -/
  otherwiseAuthorized : Bool
  /-- (3) a boot is impracticable on its wheels -/
  bootImpracticable : Bool
  /-- (4) significant possibility of theft or damage (a judgment, a Bool input) -/
  theftRisk : Bool
  /-- (5) owner convicted of tampering with a city boot -/
  priorTampering : Bool
  /-- (6) owner or operator asks in writing -/
  ownerAsks : Bool
  deriving DecidableEq, Repr

def anyGround (g : TowGrounds) : Bool :=
  g.illegallyParked || g.otherwiseAuthorized || g.bootImpracticable || g.theftRisk ||
    g.priorTampering || g.ownerAsks

/-- § 26-264(a): "A vehicle that has already been booted may be towed ... if any
of the circumstances enumerated in items (1) through (6) above exists, or if:
(7) The owner has not made arrangements ... to secure removal of the boot
within 72 hours after its installation; or (8) The vehicle remains immobilized
in any zone where parking is prohibited during certain hours until the
commencement of the restricted hours." Hours since booting. -/
def bootedMayBeTowed (g : TowGrounds) (hoursBooted : Nat) (arranged restrictedBegins : Bool) : Bool :=
  anyGround g || (decide (72 < hoursBooted) && !arranged) || restrictedBegins

/-- § 26-264(c): "A vehicle may be booted or towed at any time on any day." -/
def authorizedTime26_264c (_d : Weekday) (_m : Nat) : Bool := true

/-- § 26-264(c): "A hearing requested pursuant to section 26-266 ... shall be
conducted within two business days of such request." -/
def hearingTimely (businessDaysAfterRequest : Nat) : Bool := businessDaysAfterRequest ≤ 2

/-- § 26-264(d): each storage lot "shall have an attendant on duty or available
... from at least 6:00 a.m. to 9:00 p.m., Monday through Saturday, city
observed holidays excepted, and shall have an attendant on call who will come
to the lot upon one hour's notice at all other times." The longest wait, in
minutes, for a release. -/
def lotWait (d : Weekday) (holiday : Bool) (m : Nat) : Nat :=
  if d != .sunday && !holiday && inWindow (hm 6 0) (hm 21 0) m then 0 else 60

/-- § 26-264(e): officers "on duty or on call, to remove boots ... Monday through
Saturday, from 7:00 a.m. through 7:00 p.m. ... At other times, an officer shall
be on call to remove a boot upon two hours' notice." The longest wait, in
minutes, outside the staffed hours. **A choice:** inside the staffed hours the
text sets no time; it is written as 0. Unlike (d), (e) makes no holiday
exception, so the holiday flag does not matter. -/
def bootWait (d : Weekday) (_holiday : Bool) (m : Nat) : Nat :=
  if d != .sunday && inWindow (hm 7 0) (hm 19 0) m then 0 else 120

/-! ### §§ 26-265, 26-266: release, fees, hearing -/

/-- § 26-265: the fees due on release: the administrative fee if booted or towed,
the boot fee if booted, and towing/storage if towed. -/
def releaseFees (admin boot tow : Cents) (booted towed : Bool) : Cents :=
  (if booted || towed then admin else 0) + (if booted then boot else 0) + (if towed then tow else 0)

/-- § 26-265: "Towed vehicles that are not redeemed within 30 days shall be
subject to disposition" under Transportation Code ch. 683. -/
def disposable (daysTowed : Nat) : Bool := 30 < daysTowed

/-- § 26-266(g): "A hearing under this section must be requested within ten days
after the initial booting or towing". Later requests are heard if the vehicle
is still held, "provided the owner must pay the vehicle storage and related
fees for each day after the tenth day until the vehicle is reclaimed,
regardless of the adjudication hearing officer's determination." Days of
storage owed in any event when the hearing is requested on day `req` and the
vehicle reclaimed on day `back`. -/
def storageOwedAnyway (req back : Nat) : Nat := if 10 < req then back - 10 else 0

/-- § 26-266(f): after an order of release, storage runs "for each
twenty-four-hour period or portion thereof that a towed vehicle remains in
storage after the adjudication hearing officer orders its release if not
reclaimed within 24 hours". Hours after the order. -/
def storageAfterRelease (hoursAfter : Nat) : Nat :=
  if hoursAfter ≤ 24 then 0 else (hoursAfter + 23) / 24

/-- § 26-266(b): hearings "at least between 9:00 a.m. and 6:00 p.m., on Mondays
through Fridays, city observed holidays excepted". -/
def hearingsHeld (d : Weekday) (holiday : Bool) (m : Nat) : Bool :=
  d != .saturday && d != .sunday && !holiday && inWindow (hm 9 0) (hm 18 0) m

/-- § 26-266(e): "The adjudication hearing officer shall announce and record his
decision within one hour following the conclusion of the hearing." -/
def decisionTimely (minutesAfter : Nat) : Bool := minutesAfter ≤ 60

/-! ### § 26-267: offenses -/

/-- Who acts, as § 26-267(a) and (c) sort them. `officer` includes a person the
city authorizes by contract to act as one (§ 26-261 "Officer"). -/
inductive Actor where
  | officer | cityEmployee | otherAuthorized | other
  deriving DecidableEq, Repr

/-- § 26-267(a)–(c): (a) removing or tampering with a boot, "other than an officer,
employee of the city, or other authorized person acting in the course and scope
of his duties under this article"; (b) moving a booted vehicle, "except under the
written direction of a peace officer"; (c) removing the notice on a booted
vehicle, "other than an officer or employee of the city acting in the course and
scope of his duties or the owner or operator". The scope words reach each of the
persons listed before them; (c) does not except an "other authorized person". -/
def offense26_267 (who : Actor) (inScope tampers moves writtenDirection removesNotice ownerOrOperator : Bool) :
    Bool :=
  (tampers && !(who != .other && inScope)) || (moves && !writtenDirection) ||
    (removesNotice && !((who == .officer || who == .cityEmployee) && inScope) && !ownerOrOperator)

/-- § 26-267(d): "a fine of not less than $200.00 nor more than $500.00, and each
day that any violation continues shall constitute a separate offense". -/
def fineRange26_267 (days : Nat) : Cents × Cents :=
  (perDay (dollars 200) days, perDay (dollars 500) days)

/-- § 26-267(d), second sentence: "To the extent that any conduct declared to be
unlawful under this section also constitutes a violation of any valid and
applicable state law, then such unlawful conduct shall be punishable as provided
by state law." `none`: state law sets the punishment, not the city's range. -/
def punishment26_267 (alsoStateViolation : Bool) (days : Nat) : Option (Cents × Cents) :=
  if alsoStateViolation then none else some (fineRange26_267 days)

/-- Where the notice on a booted vehicle is placed, and where § 26-267(c) says it
is placed: (section, subsection path). -/
def noticePlacedUnder : Nat × String := (264, "(b)(3)")
def noticeCitedAs : Nat × String := (265, "(b)(3)")

/-- The lettered subsections of § 26-265 (it has none: one paragraph with
items (1)–(3)). -/
def subsections26_265 : List String := []

/-! ### § 26-268: release from the compound -/

/-- § 26-268: a vehicle towed for another reason and found on the list gets a
hearing "within two hours of a request" (or release) only "if the towing was not
initiated at a time otherwise authorized for towing under subsection (c) of
section 26-264". -/
def twoHourHearingDue (d : Weekday) (m : Nat) : Bool := !authorizedTime26_264c d m

/-! ## 3. Statements and proofs -/

/-- A citation issued on day 0 and unpaid is still resolvable on day 30 and
unresolved on day 31. -/
example : unresolved 30 ⟨0, none, false, true⟩ = false ∧ unresolved 31 ⟨0, none, false, true⟩ = true := by
  decide

/-- One unresolved disability citation makes a vehicle delinquent; one ordinary
citation does not. -/
theorem one_disability_citation_suffices :
    delinquent 40 [⟨0, none, true, true⟩] = true ∧ delinquent 40 [⟨0, none, false, true⟩] = false := by
  decide

/-- Three unresolved citations make a vehicle delinquent, unless one was issued
under a former owner. -/
example : delinquent 40 [⟨0, none, false, true⟩, ⟨1, none, false, true⟩, ⟨2, none, false, true⟩] = true := by
  decide
example : delinquent 40 [⟨0, none, false, true⟩, ⟨1, none, false, true⟩, ⟨2, none, false, false⟩] = false := by
  decide

/-- An appearance on day 30 keeps a citation from ever being unresolved; one
made on day 40 leaves it unresolved from day 31 to day 39 and resolves it from
day 40. -/
example : unresolved 31 ⟨0, some 30, false, true⟩ = false ∧ unresolved 35 ⟨0, some 40, false, true⟩ = true ∧
    unresolved 40 ⟨0, some 40, false, true⟩ = false := by
  decide

/-- No citation is unresolved before day `issued + 31`. -/
theorem unresolved_needs_31_days (today : Nat) (c : Citation) (h : unresolved today c = true) :
    c.issued + 31 ≤ today := by
  simp only [unresolved, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-- The earliest listing: with one disability citation issued on day 0, the notice
can go out on day 31 at the earliest and the vehicle be listed on day 46. -/
theorem earliest_listing :
    mayList [⟨0, none, true, true⟩] 31 46 = true ∧ mayList [⟨0, none, true, true⟩] 30 45 = false ∧
    mayList [⟨0, none, true, true⟩] 31 45 = false := by decide

/-- A notice mailed on day 16, when nothing is yet unresolved, does not count. -/
example : mayList [⟨0, none, true, true⟩] 16 31 = false := by decide

/-- No listing comes before the 46th day after some citation was issued. -/
theorem listing_needs_46_days (cs : List Citation) (noticeDay listDay : Nat) (gov : Bool)
    (h : Option HearingRequest) (hl : mayList cs noticeDay listDay gov h = true) :
    ∃ c ∈ cs, c.issued + 46 ≤ listDay := by
  simp only [mayList, Bool.and_eq_true] at hl
  obtain ⟨⟨⟨_, ht⟩, hg⟩, _⟩ := hl
  have hne : ∃ c, c ∈ counting noticeDay cs := by
    simp only [noticeGrounds, delinquent, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq,
      List.any_eq_true] at hg
    rcases hg with ⟨_, h3 | ⟨c, hc, _⟩⟩ | ⟨h2, _⟩
    · exact List.exists_mem_of_length_pos (by omega)
    · exact ⟨c, hc⟩
    · exact List.exists_mem_of_length_pos (by omega)
  obtain ⟨c, hc⟩ := hne
  simp only [counting, List.mem_filter, Bool.and_eq_true] at hc
  have h31 := unresolved_needs_31_days noticeDay c hc.2.2
  simp only [noticeTimely, decide_eq_true_eq] at ht
  exact ⟨c, hc.1, by omega⟩

/-- No notice goes out before anything is unresolved. Two unresolved citations and
a third named in the notice will do; two citations alone will not. -/
example : mayList [⟨0, none, false, true⟩, ⟨1, none, false, true⟩, ⟨2, none, false, true⟩] 1 33 = false := by
  decide
example : mayList [⟨0, none, false, true⟩, ⟨0, none, false, true⟩, ⟨14, none, false, true⟩] 31 46 = true ∧
    mayList [⟨0, none, false, true⟩, ⟨0, none, false, true⟩] 31 46 = false := by decide

/-- A vehicle registered to a government is never delinquent. -/
example : delinquent 40 [⟨0, none, true, true⟩] true = false ∧
    mayList [⟨0, none, true, true⟩] 31 46 true = false := by decide

/-- A hearing asked for before the date in the notice must be offered first; one
asked for on that date or later does not hold up the listing. -/
example : mayList [⟨0, none, true, true⟩] 31 46 false (some ⟨40, 46, false⟩) = false ∧
    mayList [⟨0, none, true, true⟩] 31 46 false (some ⟨40, 46, true⟩) = true ∧
    mayList [⟨0, none, true, true⟩] 31 46 false (some ⟨46, 46, false⟩) = true := by decide

/-- A booted vehicle may be towed after 72 hours without arrangements, not at
72. -/
example : bootedMayBeTowed ⟨false, false, false, false, false, false⟩ 72 false false = false ∧
    bootedMayBeTowed ⟨false, false, false, false, false, false⟩ 73 false false = true ∧
    bootedMayBeTowed ⟨false, false, false, false, false, false⟩ 200 true false = false := by decide

/-- § 26-264(c) authorizes every time of every day. -/
theorem every_time_is_authorized (d : Weekday) (m : Nat) : authorizedTime26_264c d m = true := rfl

/-- So § 26-268's two-hour hearing is never due. -/
theorem two_hour_hearing_never_due (d : Weekday) (m : Nat) : twoHourHearingDue d m = false := rfl

/-- § 26-267(c) cites a subsection of § 26-265 that does not exist; the notice
is placed under § 26-264(b)(3). -/
theorem notice_reference_is_broken :
    noticeCitedAs ≠ noticePlacedUnder ∧ subsections26_265 = [] := by decide

/-- Sunday at noon a lot may make you wait an hour, and a boot crew two hours;
Monday at noon, neither. -/
example : lotWait .sunday false (hm 12 0) = 60 ∧ bootWait .sunday false (hm 12 0) = 120 ∧
    lotWait .monday false (hm 12 0) = 0 ∧ bootWait .monday false (hm 12 0) = 0 := by decide

/-- Saturday 8 p.m.: the lot is staffed, the boot crew is on two hours' call. -/
example : lotWait .saturday false (hm 20 0) = 0 ∧ bootWait .saturday false (hm 20 0) = 120 := by decide

/-- A booted and towed vehicle owes all three fees; a booted one only two. -/
example : releaseFees 5000 7500 20000 true true = 32500 ∧ releaseFees 5000 7500 20000 true false = 12500 := by
  decide

/-- A hearing asked for on day 14, vehicle back on day 20: ten days of storage
are owed even if the owner wins. On time (day 10), none. -/
example : storageOwedAnyway 14 20 = 10 ∧ storageOwedAnyway 10 20 = 0 := by decide

/-- After an order of release: 24 hours free, then each day or part of a day. -/
example : storageAfterRelease 24 = 0 ∧ storageAfterRelease 25 = 2 ∧ storageAfterRelease 49 = 3 := by decide

/-- Hearings run on weekdays only, 9 to 6 at least. -/
example : hearingsHeld .friday false (hm 17 59) = true ∧ hearingsHeld .saturday false (hm 12 0) = false := by
  decide

/-- Requested on a Friday, a hearing two business days later is timely. -/
example : hearingTimely 2 = true ∧ hearingTimely 3 = false := by decide

/-- The owner may take the notice off; a passer-by may not. Moving a booted car
on a peace officer's written direction is lawful. -/
example : offense26_267 .other false false false false true true = false ∧
    offense26_267 .other false false false false true false = true ∧
    offense26_267 .other false false true true false false = false := by decide

/-- An off-duty city employee who pries off a boot commits the offense; an
authorized person acting in scope does not, but may not take the notice off. -/
example : offense26_267 .cityEmployee false true false false false false = true ∧
    offense26_267 .otherAuthorized true true false false false false = false ∧
    offense26_267 .otherAuthorized true false false false true false = true := by decide

/-- Three days of tampering: $600 to $1,500, unless it also breaks state law. -/
example : fineRange26_267 3 = (dollars 600, dollars 1_500) := by decide
example : punishment26_267 true 1 = none ∧
    punishment26_267 false 1 = some (dollars 200, dollars 500) := by decide

/-- A vehicle towed 31 days ago and not redeemed may go to auction. -/
example : disposable 30 = false ∧ disposable 31 = true := by decide

/-- Listing ends on any one of the four grounds. -/
example : comesOff false false true false = true ∧ comesOff false false false false = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def noticeCrossReference : OpenQuestion where
  sections := [(.TN, "683.001")]
  question := "Houston Code § 26-267(c): is removing the notice placed under § 26-264(b)(3) \
    an offense, although § 26-267(c) names a nonexistent § 26-265(b)(3)?"
  assumed := "Yes, reading the citation as a scrivener's error for § 26-264(b)(3) \
    (`notice_reference_is_broken`)."

theorem noticeCrossReference_settled : Settled noticeCrossReference := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch26Delinquent
