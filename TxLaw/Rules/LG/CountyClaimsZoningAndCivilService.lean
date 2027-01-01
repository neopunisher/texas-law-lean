import TxLaw.Rules.Core

/-!
# Local Government Code §§ 89.004, 89.0041, 211.011, 143.057, 51.075: suing a county or city and reviewing its boards

Five provisions Texas courts cite often, from the official text as downloaded
(current through the 89th Legislature, 2025):

* `Presentment`: § 89.004, a claim goes to the commissioners court before suit
  against a county or a county official.
* `NoticeOfSuit`: § 89.0041, written notice of a suit already filed to the
  county judge and the county or district attorney.
* `ZoningReview`: § 211.011, review in court of a board of adjustment's decision.
* `HearingExaminer`: § 143.057, a fire fighter's or police officer's appeal to
  an independent hearing examiner instead of the civil service commission.
* `HomeRule`: §§ 51.071 and 51.075, a home-rule municipality "may plead and be
  impleaded in any court".

Texas courts' answers are followed, each recorded in `CaseLaw`: § 89.004 does
not waive immunity (*Pelzel*); § 89.0041 is not jurisdictional, and notice that
arrives in time by some other means than mail is enough (*Roccaforte*); a
letter that omits the § 143.057(a) warning is cured by abatement (*DeSoto v.
White*); when an examiner exceeds his jurisdiction (*Pasadena v. Smith*, as
applied in *Waco v. Kelley*), that the city may appeal too, and the 10-day
deadline the text does not state (*Smith*); and § 51.075 does not waive
immunity (*Reata*).

Deadlines exclude the first day and move past a Saturday, Sunday or legal
holiday (Gov't Code § 311.014, which § 1.002 applies to this code). The 60 days
of § 89.004 are read without that extension (`CaseLaw.presentmentPeriodRollsOver`).

**Not modelled.** The rest of chapter 89 (§§ 89.001–89.003, 89.005, 89.006);
what is a "claim" and what a presentment must say (findings); the Tort Claims
Act's own notice (Civ. Prac. & Rem. Code § 101.101); separate waivers for
county contracts (§§ 262.007, 271.152); the texts of §§ 89.004 before the 2003
amendment and 211.011 before 1999 (the transition clauses of those acts were
not on disk); whether a dismissal under § 89.0041(c) is with prejudice (the
text does not say). For chapter 211: appeal to the board (§§ 211.009, 211.010),
the exhaustion of that appeal, who is "aggrieved", and the standard of review
the courts apply. For chapter 143: the commission appeal and its deadlines
(§§ 143.010, 143.052, 143.053), the review of a commission decision (§ 143.015,
used only for the deadline *Smith* borrows), the separate examiner section for a
municipality of 1.5 million or more (§ 143.1016, with its own selection,
hearing and 10-day rules), the grievance examiner appeal (§ 143.129), and ex
parte contact (§ 143.1018). The examiner's deadline here is for smaller cities
only. For chapter 51: the other home-rule powers (§§ 51.072–51.074,
51.076–51.078), general-law cities (§ 51.033), and the offset a city that sues
exposes itself to (*Reata*). This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.LG.CountyClaimsZoningAndCivilService

/-- Sections read. -/
def cites : List (Code × String) :=
  [(.LG, "89.004"), (.LG, "89.0041"), (.LG, "89.005"), (.LG, "89.006"), (.LG, "211.008"),
   (.LG, "211.009"), (.LG, "211.010"), (.LG, "211.011"), (.LG, "143.010"), (.LG, "143.015"),
   (.LG, "143.036"), (.LG, "143.052"), (.LG, "143.053"), (.LG, "143.057"), (.LG, "143.101"),
   (.LG, "143.1016"), (.LG, "143.1018"), (.LG, "143.129"), (.LG, "51.033"), (.LG, "51.071"),
   (.LG, "51.072"), (.LG, "51.073"), (.LG, "51.075"), (.LG, "271.152"), (.LG, "1.002"),
   (.GV, "311.014"), (.GV, "311.034"), (.CP, "101.101")]

#guard citesExist cites

/-! ## Common -/

/-- Gov't Code § 311.014(b): a period whose last day is "a Saturday, Sunday, or
legal holiday" is "extended to include the next day that is not a Saturday,
Sunday, or legal holiday". -/
def rolled (holiday : Holidays) (d : Day) : Day := d.rollPast (fun x => isWeekend x || holiday x)

theorem le_rolled (holiday : Holidays) (d : Day) : d ≤ rolled holiday d := Day.le_rollPast _ _ _

/-- The last day of a period of `n` days "after" `d`: § 311.014(a), "the first
day is excluded and the last day is included", then (b). -/
def lastDayAfter (holiday : Holidays) (d : Day) (n : Nat) : Day := rolled holiday (d.plus n)

theorem le_lastDayAfter (holiday : Holidays) (d : Day) (n : Nat) :
    d.plus n ≤ lastDayAfter holiday d n := le_rolled _ _

/-- Who is sued, as §§ 89.004 and 89.0041 ask. `officialCapacity`: sued "in the
official's capacity as" an official, not personally. -/
inductive Defendant where
  | county
  | countyOfficial (officialCapacity : Bool)
  | other
  deriving DecidableEq, Repr

/-- A county, or a county official in official capacity. -/
def Defendant.countyOrOfficialInCapacity : Defendant → Bool
  | .county => true
  | .countyOfficial c => c
  | .other => false

/-! ## 1. § 89.004: presentation of the claim -/

namespace Presentment

/-- What happened to a claim presented to the commissioners court. -/
structure Claim where
  /-- "the date of the presentation of the claim" to the commissioners court -/
  presented : Day
  /-- The day the court refused "to pay all or part of the claim", if it did. -/
  refused : Option Day := none
  /-- The day it paid the whole claim, if it did. -/
  paidInFull : Option Day := none

/-- "the 60th day after the date of the presentation of the claim" -/
def day60 (c : Claim) : Day := c.presented.plus 60

/-- § 89.004(a): "the commissioners court neglects or refuses to pay all or part
of the claim before the 60th day after the date of the presentation of the
claim", as things stand on `asOf`. **A choice:** silence becomes neglect on the
60th day itself, the first day on which it can be said that nothing was paid
before it (`CaseLaw.neglectCompleteOn`). -/
def neglectsOrRefusesBefore (c : Claim) (asOf : Day) : Bool :=
  c.presented ≤ asOf &&
  !c.paidInFull.any (fun q => q < day60 c && q ≤ asOf) &&
  (c.refused.any (fun r => r < day60 c && r ≤ asOf) || day60 c ≤ asOf)

/-- § 89.004(c): the same, "by the 60th day": the county has the whole of the
60th day. -/
def neglectsOrRefusesBy (c : Claim) (asOf : Day) : Bool :=
  c.presented ≤ asOf &&
  !c.paidInFull.any (fun q => q ≤ day60 c && q ≤ asOf) &&
  (c.refused.any (fun r => r ≤ day60 c && r ≤ asOf) || day60 c < asOf)

/-- Presented 2 March 2026, never answered: (a) is met on 1 May, the 60th day;
(c) only on 2 May. A refusal on 10 March meets both at once. -/
example : day60 { presented := date 2026 3 2 } = date 2026 5 1 ∧
    neglectsOrRefusesBefore { presented := date 2026 3 2 } (date 2026 4 30) = false ∧
    neglectsOrRefusesBefore { presented := date 2026 3 2 } (date 2026 5 1) = true ∧
    neglectsOrRefusesBy { presented := date 2026 3 2 } (date 2026 5 1) = false ∧
    neglectsOrRefusesBy { presented := date 2026 3 2 } (date 2026 5 2) = true ∧
    neglectsOrRefusesBefore { presented := date 2026 3 2, refused := some (date 2026 3 10) }
      (date 2026 3 10) = true := by decide

/-- A suit, with the facts § 89.004 asks about. -/
structure Suit where
  defendant : Defendant
  filed : Day
  /-- "suit on a claim" -/
  onClaim : Bool := true
  /-- A claim brought under the Tort Claims Act, which has its own notice. -/
  tortClaimsAct : Bool := false
  /-- "a suit for injunctive relief" -/
  seeksInjunction : Bool := false
  /-- "any portion of the suit that seeks monetary damages" -/
  seeksDamages : Bool := true
  /-- `none`: the claim was never presented. -/
  claim : Option Claim := none

/-- § 89.004(a): a suit "on a claim against a county or an elected or appointed
county official in the official's capacity as an appointed or elected
official". **A choice:** a Tort Claims Act claim is left to that Act's notice
(Civ. Prac. & Rem. Code § 101.101), as the Dallas court of appeals reads it
(`CaseLaw.tortClaimPresentment`). -/
def presentmentRequired (s : Suit) : Bool :=
  s.onClaim && s.defendant.countyOrOfficialInCapacity && !s.tortClaimsAct

/-- § 89.004(c), first sentence: "A person may file a suit for injunctive relief
against a county." **A choice:** against the county only, as written
(`CaseLaw.injunctionAgainstOfficial`). -/
def injunctionException (s : Suit) : Bool := s.defendant == .county && s.seeksInjunction

/-- § 89.004(a): "Except as provided by Subsection (c), a person may not file
suit ... unless the person has presented the claim to the commissioners court
and the commissioners court neglects or refuses to pay all or part of the
claim before the 60th day". -/
def mayFile (s : Suit) : Bool :=
  !presentmentRequired s || injunctionException s ||
    s.claim.any (fun c => neglectsOrRefusesBefore c s.filed)

/-- No presentment: a damages suit against the county may not be filed; one for
an injunction may, as may a Tort Claims Act suit or one against an official
personally. -/
example : mayFile { defendant := .county, filed := date 2026 6 1 } = false ∧
    mayFile { defendant := .countyOfficial true, filed := date 2026 6 1 } = false ∧
    mayFile { defendant := .countyOfficial false, filed := date 2026 6 1 } = true ∧
    mayFile { defendant := .county, filed := date 2026 6 1, tortClaimsAct := true } = true ∧
    mayFile { defendant := .county, filed := date 2026 6 1, seeksInjunction := true } = true ∧
    mayFile { defendant := .county, filed := date 2026 6 1,
              claim := some { presented := date 2026 3 2 } } = true := by decide

/-- § 89.004(b): "If the plaintiff in a suit against a county does not recover
more than the commissioners court offered to pay on presentation of the claim,
the plaintiff shall pay the costs of the suit." `presented`: the claim was
presented to the commissioners court. **A choice:** the measure is what was
"offered to pay on presentation of the claim", so (b) does not reach a claim never
presented, such as one under the Tort Claims Act
(`CaseLaw.unpresentedClaimCosts`). **A choice:** where nothing was offered on
presentation the offer is zero (`CaseLaw.noOfferCosts`). -/
def plaintiffPaysCosts (defendant : Defendant) (presented : Bool) (recovered : Cents)
    (offeredOnPresentation : Option Cents) : Bool :=
  defendant == .county && presented && decide (recovered ≤ offeredOnPresentation.getD 0)

/-- Offered $1,000: recovering $1,000 leaves the plaintiff with the costs,
$1,000.01 does not. The subsection speaks of a county only. -/
example : plaintiffPaysCosts .county true 100_000 (some 100_000) = true ∧
    plaintiffPaysCosts .county true 100_001 (some 100_000) = false ∧
    plaintiffPaysCosts .county true 0 none = true ∧
    plaintiffPaysCosts .county true 1 none = false ∧
    plaintiffPaysCosts .county false 0 none = false ∧
    plaintiffPaysCosts (.countyOfficial true) true 0 (some 100_000) = false := by decide

/-- The application for temporary injunctive relief. -/
inductive Application where
  | notSought
  | pending
  | ruled (on : Day)
  deriving DecidableEq, Repr

/-- § 89.004(c): "After the court's ruling on the application for temporary
injunctive relief, any portion of the suit that seeks monetary damages shall be
abated until the claim is presented to the commissioners court and the
commissioners court neglects or refuses to pay all or part of the claim by the
60th day". **A choice:** where no temporary relief is sought there is no ruling
to wait for, and the damages portion is abated from the start
(`CaseLaw.damagesWithoutApplication`). -/
def damagesAbated (s : Suit) (a : Application) (asOf : Day) : Bool :=
  injunctionException s && presentmentRequired s && s.seeksDamages &&
  (match a with
    | .notSought => true
    | .pending => false
    | .ruled d => decide (d ≤ asOf)) &&
  !s.claim.any (fun c => neglectsOrRefusesBy c asOf)

/-- While the application is pending nothing is abated; after the ruling the
damages wait for presentment and the 60 days. -/
example :
    let s : Suit := { defendant := .county, filed := date 2026 2 2, seeksInjunction := true }
    let p : Suit := { s with claim := some { presented := date 2026 3 2 } }
    damagesAbated s .pending (date 2026 2 10) = false ∧
    damagesAbated s (.ruled (date 2026 2 16)) (date 2026 2 17) = true ∧
    damagesAbated p (.ruled (date 2026 2 16)) (date 2026 5 1) = true ∧
    damagesAbated p (.ruled (date 2026 2 16)) (date 2026 5 2) = false := by decide

/-- A suit that needs presentment and has none may not be filed, unless it is an
injunction suit against the county. -/
theorem no_presentment_no_suit (s : Suit) (hr : presentmentRequired s = true)
    (hx : injunctionException s = false) (hc : s.claim = none) : mayFile s = false := by
  simp [mayFile, hr, hx, hc]

/-- Whatever meets (c)'s "by the 60th day" meets (a)'s "before the 60th day". -/
theorem by_implies_before (c : Claim) (asOf : Day) (h : neglectsOrRefusesBy c asOf = true) :
    neglectsOrRefusesBefore c asOf = true := by
  obtain ⟨p, r, q⟩ := c
  cases r <;> cases q <;>
    simp [neglectsOrRefusesBy, neglectsOrRefusesBefore, day60, Day.plus, Day.le_def,
      Day.lt_def] at * <;> omega

/-- Not conversely: on the 60th day an unanswered claim meets (a) and not (c).
The two subsections give two answers for the same day. -/
theorem a_and_c_differ_on_day_60 (p : Day) :
    neglectsOrRefusesBefore { presented := p } (p.plus 60) = true ∧
    neglectsOrRefusesBy { presented := p } (p.plus 60) = false := by
  simp [neglectsOrRefusesBy, neglectsOrRefusesBefore, day60, Day.plus, Day.le_def, Day.lt_def]

end Presentment

/-! ## 2. § 89.0041: notice of suit against a county -/

namespace NoticeOfSuit

/-- How the notice went. -/
inductive Means where
  | certifiedMail | registeredMail | personalService | otherMeans
  deriving DecidableEq, Repr

/-- The written notice. The two days are when each official received it, `none`
if never. -/
structure Notice where
  /-- "(1) the county judge" -/
  countyJudge : Option Day
  /-- "(2) the county or district attorney having jurisdiction to defend the
  county in a civil suit" -/
  civilAttorney : Option Day
  means : Means := .certifiedMail
  /-- "(1) the style and cause number of the suit" -/
  styleAndCause : Bool := true
  /-- "(2) the court in which the suit was filed" -/
  court : Bool := true
  /-- "(3) the date on which the suit was filed" -/
  dateFiled : Bool := true
  /-- "(4) the name of the person filing suit" -/
  filerName : Bool := true

/-- § 89.0041 took effect September 1, 2003. **A choice:** the act's transition
clause was not on disk, so the section is applied by the day suit was filed
(`CaseLaw.noticeTransition`). -/
def inForce : Day := date 2003 9 1

/-- § 89.0041(a): "A person filing suit against a county or against a county
official in the official's capacity as a county official". -/
def applies (d : Defendant) (filed : Day) : Bool :=
  inForce ≤ filed && d.countyOrOfficialInCapacity

/-- § 89.0041(b): "by the 30th business day after suit is filed". **A choice:**
the day that counts is the day the officials receive it, not the day it is
mailed (`CaseLaw.mailedOrReceived`). -/
def lastDay (holiday : Holidays) (filed : Day) : Day := plusBusinessDays holiday filed 30

/-- Acts 2005, ch. 1094, § 21 added "(4) the name of the person filing suit",
effective September 1, 2005, with no saving clause of its own. -/
def nameRequiredFrom : Day := date 2005 9 1

/-- § 89.0041(b)(1)–(4): what the notice must "contain". -/
def contents (filed : Day) (n : Notice) : Bool :=
  n.styleAndCause && n.court && n.dateFiled && (filed < nameRequiredFrom || n.filerName)

/-- "deliver written notice to: (1) the county judge; and (2) the county or
district attorney": both, each by the last day. -/
def bothInTime (holiday : Holidays) (filed : Day) (n : Notice) : Bool :=
  n.countyJudge.any (· ≤ lastDay holiday filed) &&
  n.civilAttorney.any (· ≤ lastDay holiday filed)

/-- § 89.0041(b): "delivered by certified or registered mail". -/
def byMail (m : Means) : Bool := m == .certifiedMail || m == .registeredMail

/-- Notice "as required by this section", to the letter. -/
def asRequired (holiday : Holidays) (filed : Day) (n : Notice) : Bool :=
  bothInTime holiday filed n && contents filed n && byMail n.means

/-- What *Roccaforte* asks: timely receipt, by any means, of everything the
notice must contain. -/
def sufficient (holiday : Holidays) (filed : Day) (n : Notice) : Bool :=
  bothInTime holiday filed n && contents filed n

inductive Outcome where
  | proceeds | dismissed
  deriving DecidableEq, Repr

/-- § 89.0041(c): "If a person does not give notice as required by this section,
the court in which the suit is pending shall dismiss the suit on a motion for
dismissal made by the county or the county official." `n = none`: no notice.
Without a motion the suit goes on. -/
def outcome (holiday : Holidays) (d : Defendant) (filed : Day) (n : Option Notice)
    (motion : Bool) : Outcome :=
  if applies d filed && motion && !n.any (sufficient holiday filed) then .dismissed else .proceeds

/-- Suit filed Monday 2 March 2026: the 30th business day is Monday 13 April.
Notice received that day is in time, a day later is not. Hand delivery in time
is not "as required" but does not get the suit dismissed (*Roccaforte*). -/
example : lastDay noHolidays (date 2026 3 2) = date 2026 4 13 ∧
    asRequired noHolidays (date 2026 3 2)
      { countyJudge := some (date 2026 4 13), civilAttorney := some (date 2026 4 13) } = true ∧
    outcome noHolidays .county (date 2026 3 2)
      (some { countyJudge := some (date 2026 4 14), civilAttorney := some (date 2026 4 13) }) true
      = .dismissed ∧
    asRequired noHolidays (date 2026 3 2)
      { countyJudge := some (date 2026 3 5), civilAttorney := some (date 2026 3 5),
        means := .personalService } = false ∧
    outcome noHolidays .county (date 2026 3 2)
      (some { countyJudge := some (date 2026 3 5), civilAttorney := some (date 2026 3 5),
              means := .personalService }) true = .proceeds ∧
    outcome noHolidays .county (date 2026 3 2) none true = .dismissed ∧
    outcome noHolidays .county (date 2026 3 2) none false = .proceeds ∧
    outcome noHolidays (.countyOfficial false) (date 2026 3 2) none true = .proceeds := by decide

/-- The name is asked only of suits filed from September 1, 2005. -/
example :
    let n : Notice := { countyJudge := none, civilAttorney := none, filerName := false }
    contents (date 2005 8 31) n = true ∧ contents (date 2005 9 1) n = false := by decide

/-- "on a motion": without one there is no dismissal. -/
theorem no_motion_no_dismissal (holiday : Holidays) (d : Defendant) (filed : Day)
    (n : Option Notice) : outcome holiday d filed n false = .proceeds := by
  simp [outcome]

/-- Notice given to the letter never gets a suit dismissed. -/
theorem asRequired_proceeds (holiday : Holidays) (d : Defendant) (filed : Day) (n : Notice)
    (motion : Bool) (h : asRequired holiday filed n = true) :
    outcome holiday d filed (some n) motion = .proceeds := by
  have hs : sufficient holiday filed n = true := by
    simp only [asRequired, Bool.and_eq_true] at h
    simp only [sufficient, Bool.and_eq_true]; exact h.1
  simp [outcome, hs]

end NoticeOfSuit

/-! ## 3. § 211.011: judicial review of a board of adjustment's decision -/

namespace ZoningReview

/-- § 211.011(a): who the petitioner is. A person may be more than one. -/
structure Petitioner where
  /-- "(1) a person aggrieved by a decision of the board" -/
  aggrieved : Bool := false
  /-- "(2) a taxpayer" -/
  taxpayer : Bool := false
  /-- "(3) an officer, department, board, or bureau of the municipality" -/
  municipalBody : Bool := false

/-- § 211.011(a): "Any of the following persons". -/
def mayPetition (p : Petitioner) : Bool := p.aggrieved || p.taxpayer || p.municipalBody

inductive ReviewCourt where
  | district | county | countyCourtAtLaw | other
  deriving DecidableEq, Repr

/-- § 211.011(a): "to a district court, county court, or county court at law". -/
def courtAllowed : ReviewCourt → Bool
  | .other => false
  | _ => true

/-- § 211.011(b): "within 10 days after the date the decision is filed in the
board's office". The count runs from filing, not from the vote or from notice. -/
def lastDay (holiday : Holidays) (filedInBoardOffice : Day) : Day :=
  lastDayAfter holiday filedInBoardOffice 10

/-- § 211.011(b). **A choice:** a petition presented before the decision is filed
is not late (`CaseLaw.prematurePetition`). -/
def timely (holiday : Holidays) (filedInBoardOffice presented : Day) : Bool :=
  presented ≤ lastDay holiday filedInBoardOffice

structure Petition where
  person : Petitioner
  court : ReviewCourt
  /-- "a verified petition" -/
  verified : Bool := true
  /-- "stating that the decision of the board of adjustment is illegal in whole
  or in part" -/
  statesIllegal : Bool := true
  /-- "specifying the grounds of the illegality" -/
  statesGrounds : Bool := true
  presented : Day

/-- § 211.011(a)–(b) together. -/
def proper (holiday : Holidays) (filedInBoardOffice : Day) (p : Petition) : Bool :=
  mayPetition p.person && courtAllowed p.court && p.verified && p.statesIllegal &&
    p.statesGrounds && timely holiday filedInBoardOffice p.presented

/-- Filed in the board's office Wednesday 1 April 2026: the tenth day is Saturday
the 11th, so Monday the 13th is in time and the 14th is not. -/
example : lastDay noHolidays (date 2026 4 1) = date 2026 4 13 ∧
    proper noHolidays (date 2026 4 1)
      { person := { taxpayer := true }, court := .countyCourtAtLaw, presented := date 2026 4 13 }
      = true ∧
    proper noHolidays (date 2026 4 1)
      { person := { taxpayer := true }, court := .district, presented := date 2026 4 14 }
      = false ∧
    proper noHolidays (date 2026 4 1)
      { person := {}, court := .district, presented := date 2026 4 2 } = false ∧
    proper noHolidays (date 2026 4 1)
      { person := { aggrieved := true }, court := .district, verified := false,
        presented := date 2026 4 2 } = false := by decide

/-- The tenth day is always in time. -/
theorem tenth_day_timely (holiday : Holidays) (filed : Day) :
    timely holiday filed (filed.plus 10) = true := by
  exact decide_eq_true (le_lastDayAfter holiday filed 10)

/-- § 211.011(c): the time for the board's return "must be after 10 days and may
be extended by the court". **A choice:** the 10 days run from the grant of the
writ (`CaseLaw.returnDaysRunFromWrit`). -/
def returnDayAllowed (writGranted returnBy : Day) : Bool := writGranted.plus 10 < returnBy

/-- "may be extended by the court": an extension never shortens the time. -/
def returnDue (set : Day) (extendedTo : Option Day) : Day :=
  match extendedTo with
  | some e => set.later e
  | none => set

/-- § 211.011(c): "Granting of the writ does not stay the proceedings on the
decision under appeal, but on application and after notice to the board the
court may grant a restraining order if due cause is shown." -/
def mayRestrain (application noticeToBoard dueCause : Bool) : Bool :=
  application && noticeToBoard && dueCause

/-- Are the proceedings stayed? Only by a restraining order the court was
allowed to grant and did; the writ alone does nothing. -/
def stayed (writGranted application noticeToBoard dueCause orderGranted : Bool) : Bool :=
  let _ := writGranted
  mayRestrain application noticeToBoard dueCause && orderGranted

/-- The writ by itself never stays. -/
theorem writ_does_not_stay (w n d o : Bool) : stayed w false n d o = false := by
  simp [stayed, mayRestrain]

example : returnDayAllowed (date 2026 5 1) (date 2026 5 11) = false ∧
    returnDayAllowed (date 2026 5 1) (date 2026 5 12) = true ∧
    returnDue (date 2026 5 20) (some (date 2026 5 15)) = date 2026 5 20 ∧
    returnDue (date 2026 5 20) (some (date 2026 6 1)) = date 2026 6 1 ∧
    stayed true false false false false = false ∧
    stayed true true true true true = true := by decide

/-- What the board sends back. -/
inductive ReturnPaper where
  | original | certifiedCopy | swornCopy | unswornCopy
  deriving DecidableEq, Repr

/-- § 211.011(d): the board "is not required to return the original documents
... but may return certified or sworn copies of the documents or parts of the
documents". -/
def paperSuffices : ReturnPaper → Bool
  | .unswornCopy => false
  | _ => true

/-- § 211.011(d): "The board's return must be verified and must concisely state
any pertinent and material facts that show the grounds of the decision under
appeal." -/
def returnSufficient (verified statesFacts : Bool) (papers : List ReturnPaper) : Bool :=
  verified && statesFacts && papers.all paperSuffices

example : returnSufficient true true [.certifiedCopy, .swornCopy] = true ∧
    returnSufficient true true [.unswornCopy] = false ∧
    returnSufficient false true [.original] = false := by decide

/-- Who takes further evidence. -/
inductive EvidenceTaker where
  | nobody | court | referee
  deriving DecidableEq, Repr

/-- § 211.011(e): "If at the hearing the court determines that testimony is
necessary for the proper disposition of the matter, it may take evidence or
appoint a referee to take evidence as directed." -/
def mayProceed (testimonyNecessary : Bool) (t : EvidenceTaker) : Bool :=
  t == .nobody || testimonyNecessary

/-- § 211.011(e): "The referee shall report the evidence to the court with the
referee's findings of fact and conclusions of law." The report is then "a part
of the proceedings on which the court shall make its decision". -/
def refereeReportComplete (evidence findingsOfFact conclusionsOfLaw : Bool) : Bool :=
  evidence && findingsOfFact && conclusionsOfLaw

example : mayProceed false .referee = false ∧ mayProceed true .referee = true ∧
    mayProceed false .nobody = true ∧ refereeReportComplete true true false = false := by decide

inductive Disposition where
  | reverse | affirm | modify | remand
  deriving DecidableEq, Repr

/-- § 211.011(f): "The court may reverse or affirm, in whole or in part, or
modify the decision that is appealed." **A choice:** a remand is not among them
(`CaseLaw.remandAvailable`). -/
def dispositionListed : Disposition → Bool
  | .remand => false
  | _ => true

/-- § 211.011(f): "Costs may not be assessed against the board unless the court
determines that the board acted with gross negligence, in bad faith, or with
malice in making its decision." -/
def costsMayBeAssessedAgainstBoard (grossNegligence badFaith malice : Bool) : Bool :=
  grossNegligence || badFaith || malice

/-- A board that was merely wrong pays no costs, whatever the result. -/
theorem no_costs_for_mere_error : costsMayBeAssessedAgainstBoard false false false = false := rfl

example : dispositionListed .modify = true ∧ dispositionListed .remand = false ∧
    costsMayBeAssessedAgainstBoard false true false = true := by decide

/-- § 211.011(g): the court "may not apply a different standard of review" to a
board composed of members of the governing body under § 211.008(g). The
standard is whatever it would be; who sits on the board does not enter. -/
def standardOfReview {S : Type} (standard : S) (boardIsGoverningBody : Bool) : S :=
  let _ := boardIsGoverningBody
  standard

theorem same_standard {S : Type} (s : S) : standardOfReview s true = standardOfReview s false := rfl

end ZoningReview

/-! ## 4. § 143.057: hearing examiners -/

namespace HearingExaminer

/-- What was done to the fire fighter or police officer. A bypass carries the day
it occurred, which the 2005 transition clause asks. -/
inductive Action where
  | indefiniteSuspension
  | suspension
  | promotionalBypass (occurred : Day)
  | recommendedDemotion
  | other
  deriving DecidableEq, Repr

/-- Acts 2005, ch. 869 (S.B. 1050), § 6(b): its changes to §§ 143.036 and
143.057 "apply only in relation to a promotional bypass that occurs on or after
the effective date of this Act", September 1, 2005. -/
def bypassAmendmentFrom : Day := date 2005 9 1

/-- § 143.057(a): "in an appeal of an indefinite suspension, a suspension, a
promotional bypass, or a recommended demotion, the appealing fire fighter or
police officer may elect to appeal to an independent third party hearing
examiner instead of to the commission". (Before the 2005 act the words were
"promotional passover".) -/
def electionOffered : Action → Bool
  | .other => false
  | _ => true

/-- § 143.057(a): "the written notice for a promotional bypass or the letter of
disciplinary action, as applicable, ... must state" the election and the
waiver. The notice for a bypass was added for bypasses from September 1, 2005. -/
def statementRequired : Action → Bool
  | .promotionalBypass d => bypassAmendmentFrom ≤ d
  | .other => false
  | _ => true

/-- What the notice or letter said. -/
structure Letter where
  /-- that the person "may elect to appeal to an independent third party hearing
  examiner instead of to the commission" -/
  statesElection : Bool := true
  /-- that electing it "waives all rights to appeal to a district court except
  as provided by Subsection (j)" -/
  statesWaiver : Bool := true

def letterComplies (l : Letter) : Bool := l.statesElection && l.statesWaiver

/-- What a defective notice leads to for an officer who chose the examiner. -/
inductive Cure where
  | nothing | abatement
  deriving DecidableEq, Repr

/-- The text names no consequence. *DeSoto v. White*: the omission does not
deprive the examiner of jurisdiction; the appeal is abated so the officer can
choose again knowing of the waiver, unless he in fact knew of it. -/
def cure (a : Action) (l : Letter) (officerKnewOfWaiver : Bool) : Cure :=
  if statementRequired a && !letterComplies l && !officerKnewOfWaiver then .abatement else .nothing

example : cure .suspension { statesWaiver := false } false = .abatement ∧
    cure .suspension { statesWaiver := false } true = .nothing ∧
    cure .suspension {} false = .nothing ∧
    cure (.promotionalBypass (date 2005 8 31)) { statesWaiver := false } false = .nothing ∧
    cure (.promotionalBypass (date 2005 9 1)) { statesWaiver := false } false = .abatement := by
  decide

/-- The request to go to an examiner. -/
structure Election where
  /-- "a written request" -/
  written : Bool := true
  /-- "submit to the director" -/
  toDirector : Bool := true
  /-- "as part of the original notice of appeal required under this chapter" -/
  inOriginalNotice : Bool := true

/-- § 143.057(b): "To exercise the choice of appealing to a hearing examiner,
the appealing fire fighter or police officer must submit to the director a
written request as part of the original notice of appeal". -/
def electionValid (a : Action) (e : Election) : Bool :=
  electionOffered a && e.written && e.toDirector && e.inOriginalNotice

inductive Route where
  | commission | examiner
  deriving DecidableEq, Repr

/-- Where the appeal goes: to the commission unless the choice was exercised. -/
def route (a : Action) (e : Election) : Route :=
  if electionValid a e then .examiner else .commission

example : route .suspension {} = .examiner ∧
    route .suspension { inOriginalNotice := false } = .commission ∧
    route .other {} = .commission := by decide

/-- What a district court is asked to review a decision for. -/
inductive Ground where
  | withoutJurisdiction
  | exceededJurisdiction
  | fraud
  | collusion
  | otherUnlawfulMeans
  /-- that the decision is wrong on the facts or the merits -/
  | wrongOnMerits
  deriving DecidableEq, Repr

/-- § 143.057(j): "only on the grounds that the arbitration panel was without
jurisdiction or exceeded its jurisdiction or that the order was procured by
fraud, collusion, or other unlawful means". -/
def subsectionJGround : Ground → Bool
  | .wrongOnMerits => false
  | _ => true

/-- § 143.057(c): "The hearing examiner's decision is final and binding on all
parties", and an officer who chooses the examiner "waives all rights to appeal
to a district court except as provided by Subsection (j)". A commission
decision is reviewed under § 143.015, which this limit does not touch. -/
def districtCourtMayHear : Route → Ground → Bool
  | .examiner, g => subsectionJGround g
  | .commission, _ => true

theorem no_merits_review_of_examiner :
    districtCourtMayHear .examiner .wrongOnMerits = false := rfl

/-- When an examiner exceeds his jurisdiction (*Pasadena v. Smith*, quoted in
*Waco v. Kelley*): "when his acts are not authorized by the Act or are contrary
to it, or when they invade the policy-setting realm protected by the
non-delegation doctrine". -/
def exceedsJurisdiction (authorizedByAct contraryToAct invadesPolicyRealm : Bool) : Bool :=
  !authorizedByAct || contraryToAct || invadesPolicyRealm

/-- Reinstating an officer without hearing evidence is contrary to the Act
(*Smith*). -/
example : exceedsJurisdiction true true false = true ∧
    exceedsJurisdiction true false false = false := by decide

/-- § 143.057(d): "If the parties do not agree on the selection of a hearing
examiner on or within 10 days after the date the appeal is filed". -/
def lastDayToAgree (holiday : Holidays) (appealFiled : Day) : Day :=
  lastDayAfter holiday appealFiled 10

/-- § 143.057(d): then "the director shall immediately request a list of seven
qualified neutral arbitrators". -/
def listMustBeRequested (holiday : Holidays) (appealFiled : Day) (agreed : Option Day) : Bool :=
  !agreed.any (· ≤ lastDayToAgree holiday appealFiled)

/-- § 143.057(d): "If they do not agree within five working days after the date
they received the list". -/
def lastDayToAgreeOnList (holiday : Holidays) (listReceived : Day) : Day :=
  plusBusinessDays holiday listReceived 5

/-- § 143.057(d): "each party or the party's designee shall alternate striking a
name from the list". Each party is given as the choice it makes among the names
left; `k` strikes, `first` striking first. -/
def strike (first second : List Nat → Nat) : Nat → List Nat → List Nat
  | 0, l => l
  | k + 1, l => strike second first k (l.erase (first l))

/-- "and the name remaining is the hearing examiner": six strikes from seven. -/
def namesLeft (first second : List Nat → Nat) : List Nat :=
  strike first second 6 [1, 2, 3, 4, 5, 6, 7]

/-- Whoever strikes, if each strikes a name that is there, `k` strikes remove
`k` names: six leave exactly one of seven. -/
theorem strike_length (first second : List Nat → Nat) (h1 : ∀ l, l ≠ [] → first l ∈ l)
    (h2 : ∀ l, l ≠ [] → second l ∈ l) (k : Nat) :
    ∀ l : List Nat, k ≤ l.length → (strike first second k l).length = l.length - k := by
  induction k generalizing first second with
  | zero => intro l _; simp [strike]
  | succ k ih =>
    intro l hk
    have hne : l ≠ [] := by intro h; simp [h] at hk
    have hlen : (l.erase (first l)).length = l.length - 1 := List.length_erase_of_mem (h1 l hne)
    rw [strike, ih second first h2 h1 _ (by omega), hlen]
    omega

theorem one_examiner_remains (first second : List Nat → Nat) (h1 : ∀ l, l ≠ [] → first l ∈ l)
    (h2 : ∀ l, l ≠ [] → second l ∈ l) : (namesLeft first second).length = 1 :=
  strike_length first second h1 h2 6 _ (by decide)

/-- The text does not say who strikes first, and it can matter: both sides
strike the highest number, except that of 1 and 2 the second side strikes 1. -/
theorem first_striker_matters :
    let a : List Nat → Nat := fun l => l.foldl max 0
    let b : List Nat → Nat := fun l => if l == [1, 2] then 1 else l.foldl max 0
    namesLeft a b = [2] ∧ namesLeft b a = [1] := by decide

/-- § 143.057(e): "If the hearing examiner cannot begin the hearing within 45
calendar days after the date of selection, the fire fighter or police officer
may, within two days after learning of that fact, call for the selection of a
new hearing examiner". The choice is the officer's alone. -/
def mayCallForNewExaminer (holiday : Holidays) (selected earliestStart learned called : Day) :
    Bool :=
  lastDayAfter holiday selected 45 < earliestStart &&
    learned ≤ called && called ≤ lastDayAfter holiday learned 2

/-- § 143.057(f): "the hearing examiner has the same duties and powers as the
commission, including the right to issue subpoenas". -/
def examinerHasPower (commissionHasIt : Bool) : Bool := commissionHasIt

/-- § 143.057(g): in an expedited procedure the parties agree to, "Unless
otherwise agreed by the parties, ... the hearing examiner shall render a
decision on the appeal within 10 days after the date the hearing ended."
`none`: the procedure was not expedited. -/
def expeditedDecisionDue (holiday : Holidays) (expedited : Bool) (hearingEnded : Day)
    (otherwiseAgreed : Option Day) : Option Day :=
  if expedited then some (otherwiseAgreed.getD (lastDayAfter holiday hearingEnded 10)) else none

/-- § 143.057(h): "In an appeal that does not involve an expedited hearing
procedure", the examiner "shall make a reasonable effort to
render a decision on the appeal within 30 days after the date the hearing ends
or the briefs are filed". **A choice:** where briefs are filed the 30 days run
from their filing (`CaseLaw.briefsOrHearing`). A target, not a deadline.
`none`: the procedure was expedited, and (h)'s 30 days do not apply. -/
def effortTarget (holiday : Holidays) (expedited : Bool) (hearingEnded : Day)
    (briefsFiled : Option Day) : Option Day :=
  if expedited then none else some (lastDayAfter holiday (briefsFiled.getD hearingEnded) 30)

/-- What a late decision might have cost. -/
structure DelayEffect where
  losesJurisdiction : Bool
  voidsDiscipline : Bool
  undoesDecision : Bool

/-- § 143.057(h): "The hearing examiner's inability to meet the time
requirements imposed by this section does not affect the hearing examiner's
jurisdiction, the validity of the disciplinary action, or the hearing
examiner's final decision." It speaks of the whole section, so of (g) too. -/
def delayEffect (due decided : Day) : DelayEffect :=
  let _ := due
  let _ := decided
  ⟨false, false, false⟩

theorem lateness_costs_nothing (due decided : Day) :
    (delayEffect due decided).losesJurisdiction = false ∧
    (delayEffect due decided).voidsDiscipline = false ∧
    (delayEffect due decided).undoesDecision = false := ⟨rfl, rfl, rfl⟩

example : mayCallForNewExaminer noHolidays (date 2026 3 2) (date 2026 4 16) (date 2026 4 16)
      (date 2026 4 16) = false ∧
    mayCallForNewExaminer noHolidays (date 2026 3 2) (date 2026 4 17) (date 2026 3 9)
      (date 2026 3 11) = true ∧
    mayCallForNewExaminer noHolidays (date 2026 3 2) (date 2026 4 17) (date 2026 3 9)
      (date 2026 3 12) = false ∧
    listMustBeRequested noHolidays (date 2026 3 2) (some (date 2026 3 12)) = false ∧
    listMustBeRequested noHolidays (date 2026 3 2) (some (date 2026 3 13)) = true ∧
    expeditedDecisionDue noHolidays true (date 2026 3 2) none = some (date 2026 3 12) ∧
    effortTarget noHolidays false (date 2026 3 2) none = some (date 2026 4 1) ∧
    effortTarget noHolidays false (date 2026 3 2) (some (date 2026 3 16)) = some (date 2026 4 15) ∧
    effortTarget noHolidays true (date 2026 3 2) none = none := by decide

inductive Party where
  | officer | department
  deriving DecidableEq, Repr

/-- § 143.057(i): "The hearing examiner's fees and expenses are shared equally
by the appealing fire fighter or police officer and by the department." An odd
cent is put on the department. -/
def feeShare (total : Cents) : Party → Cents
  | .officer => total / 2
  | .department => total - total / 2

/-- § 143.057(i): "The costs of a witness are paid by the party who calls the
witness." -/
def witnessPaidBy (calledBy : Party) : Party := calledBy

/-- The two shares make up the whole and differ by at most a cent. -/
theorem fees_split (total : Nat) :
    (feeShare total .officer : Nat) + (feeShare total .department : Nat) = total ∧
    (feeShare total .department : Nat) ≤ (feeShare total .officer : Nat) + 1 := by
  show total / 2 + (total - total / 2) = total ∧ total - total / 2 ≤ total / 2 + 1
  omega

/-- The court an appeal is brought in. -/
structure AppealCourt where
  isDistrictCourt : Bool := true
  /-- "having jurisdiction in the municipality in which the fire or police
  department is located" -/
  coversMunicipality : Bool := true

/-- § 143.057(j), last sentence. -/
def properAppealCourt (c : AppealCourt) : Bool := c.isDistrictCourt && c.coversMunicipality

/-- Who may appeal an examiner's award. The text does not say; the officer and,
by *Clark* as applied in *Smith*, the municipality. -/
def mayAppeal : Party → Bool
  | .officer => true
  | .department => true

/-- The earlier of two days that may not have happened. -/
def firstOf : Option Day → Option Day → Option Day
  | some a, some b => some (a.earlier b)
  | some a, none => some a
  | none, b => b

/-- The text states no deadline. *Smith* borrows § 143.015(a)'s: 10 days after
the decision "is sent ... by certified mail; or ... is personally received", for
every appellant in a municipality under 1.5 million. **A choice:** when both
happen the first starts the period (`CaseLaw.whichServiceStarts`). `none`: not
started, or a municipality of 1.5 million or more (§ 143.1016(j), not modelled). -/
def appealLastDay (holiday : Holidays) (population : Nat) (sentCertified received : Option Day) :
    Option Day :=
  if population < 1_500_000 then
    (firstOf sentCertified received).map (fun d => lastDayAfter holiday d 10)
  else none

/-- Would an appeal of an examiner's award lie under § 143.057(j) and *Smith*: a
listed ground, the right court, and not after the last day. `none`: a
municipality of 1.5 million or more, whose appeal is under § 143.1016(j) and is
not modelled. **A choice:** a petition filed before the decision is sent or
received, when the 10 days have not begun, is not late
(`CaseLaw.appealBeforeService`). -/
def appealLies (holiday : Holidays) (population : Nat) (sentCertified received : Option Day)
    (g : Ground) (c : AppealCourt) (filed : Day) : Option Bool :=
  if population < 1_500_000 then
    some (subsectionJGround g && properAppealCourt c &&
      (appealLastDay holiday population sentCertified received).all (filed ≤ ·))
  else none

/-- *Smith*'s own dates: sent by regular mail, received April 11, 2005, filed
April 20, nine days later: timely. -/
example : appealLastDay noHolidays 141_674 none (some (date 2005 4 11)) = some (date 2005 4 21) ∧
    appealLies noHolidays 141_674 none (some (date 2005 4 11)) .exceededJurisdiction {}
      (date 2005 4 20) = some true ∧
    appealLies noHolidays 141_674 none (some (date 2005 4 11)) .exceededJurisdiction {}
      (date 2005 4 22) = some false ∧
    appealLies noHolidays 141_674 none (some (date 2005 4 11)) .wrongOnMerits {}
      (date 2005 4 20) = some false ∧
    appealLies noHolidays 141_674 none none .fraud {} (date 2005 4 12) = some true ∧
    appealLastDay noHolidays 2_000_000 none (some (date 2005 4 11)) = none ∧
    appealLies noHolidays 2_000_000 none (some (date 2005 4 11)) .fraud {} (date 2005 4 12)
      = none := by decide

end HearingExaminer

/-! ## 5. §§ 51.071 and 51.075: a home-rule municipality in court -/

namespace HomeRule

inductive MunicipalityKind where
  | homeRule | typeA | typeB | typeC | specialLaw
  deriving DecidableEq, Repr

/-- § 51.071: "This subchapter applies only to a home-rule municipality." -/
def subchapterApplies (k : MunicipalityKind) : Bool := k == .homeRule

/-- § 51.075: "The municipality may plead and be impleaded in any court."
`false` means only that this section does not reach the municipality
(§ 51.033 says as much for a Type A general-law one). -/
def mayPleadUnder51075 (k : MunicipalityKind) : Bool := subchapterApplies k

/-- Does § 51.075 waive immunity from suit? No (*Reata*, following *Tooke*):
the waiver must be found elsewhere. -/
def waivesImmunity (k : MunicipalityKind) : Bool :=
  let _ := k
  false

example : mayPleadUnder51075 .homeRule = true ∧ mayPleadUnder51075 .typeA = false ∧
    waivesImmunity .homeRule = false := by decide

theorem capacity_without_waiver :
    mayPleadUnder51075 .homeRule = true ∧ waivesImmunity .homeRule = false := ⟨rfl, rfl⟩

end HomeRule

/-! ## 6. Questions the text does not settle -/

namespace CaseLaw

/-- `Presentment.mayFile`. -/
def presentmentWaivesImmunity : OpenQuestion where
  sections := [(.LG, "89.004"), (.GV, "311.034")]
  question := "Does § 89.004, which says when a person may file suit on a claim against a county, \
    waive the county's immunity from that suit?"
  assumed := "No: it is a condition to suit, and the waiver must be found elsewhere."

def presentmentWaivesImmunity_ruling : Ruling presentmentWaivesImmunity where
  citation := "Travis County v. Pelzel & Assocs., Inc., 77 S.W.3d 246, 247 (Tex. 2002)"
  opinion := 2099504
  court := .highest
  words := "Because Local Government Code § 89.004 does not waive sovereign immunity from suit \
    for a claim against a county"
  holding := "Presenting the claim does not give a court jurisdiction over a suit that immunity \
    bars."
  changed := false
  currency := "Pelzel read the presentment statute before the 2003 amendment, which added county \
    officials, the 60th day and Subsection (c) and no words of waiver. § 271.152 (2005) waives \
    immunity separately for some contract claims."

/-- `Presentment.mayFile`. -/
def presentmentIsJurisdictional : OpenQuestion where
  sections := [(.LG, "89.004"), (.GV, "311.034")]
  question := "Since the 2005 amendment of Gov't Code § 311.034, does a failure to present the \
    claim first deprive the court of jurisdiction (dismissal), or may the suit be abated and cured?"
  assumed := "The suit may not be filed; presentment is a statutory prerequisite to suit, so \
    § 311.034 makes it jurisdictional."

theorem presentmentIsJurisdictional_settled : Settled presentmentIsJurisdictional := sorry

/-- `Presentment.neglectsOrRefusesBefore`. -/
def neglectCompleteOn : OpenQuestion where
  sections := [(.LG, "89.004")]
  question := "When the commissioners court is silent, may suit be filed on the 60th day after \
    presentment, or only after it? (a) says 'before the 60th day', (c) 'by the 60th day'."
  assumed := "Each by its own words: under (a) on the 60th day, under (c) the day after."

theorem neglectCompleteOn_settled : Settled neglectCompleteOn := sorry

/-- `Presentment.day60`. -/
def presentmentPeriodRollsOver : OpenQuestion where
  sections := [(.LG, "89.004"), (.GV, "311.014")]
  question := "If the 60th day after presentment is a weekend or legal holiday, does § 311.014(b) \
    give the commissioners court until the next working day?"
  assumed := "No: the day fixes when suit may be filed, and is not moved."

theorem presentmentPeriodRollsOver_settled : Settled presentmentPeriodRollsOver := sorry

/-- `Presentment.presentmentRequired`. -/
def tortClaimPresentment : OpenQuestion where
  sections := [(.LG, "89.004"), (.CP, "101.101")]
  question := "Must a claim under the Tort Claims Act also be presented under § 89.004?"
  assumed := "No: the Tort Claims Act's notice is exclusive (the Dallas court of appeals in \
    Parsons v. Dallas County and Dallas County v. Posey; subsequent history not checked)."

def tortClaimPresentment_ruling : Ruling tortClaimPresentment where
  citation := "Dallas County v. Posey, 239 S.W.3d 336, 340 (Tex. App.—Dallas 2007), rev'd on other \
    grounds, 290 S.W.3d 869 (Tex. 2009)"
  opinion := 2355771
  court := .appeals
  words := "the notice provision contained in section 101.101(a) of that act constitutes the exclusive \
    notice requirement for bringing suit under that statute ... Accordingly, the notice \
    provision of section 89.004(a) is inapplicable to the plaintiffs’ claims brought under the \
    tort claims act."
  holding := "A Tort Claims Act claim need not also be presented under 89.004(a); the Act's own notice \
    is exclusive."
  changed := false
  currency := "The Supreme Court's reversal (290 S.W.3d 869) turned on the immunity waiver, not \
    presentment. LG 89.004 was last amended effective September 1, 2003, after this suit was \
    filed; CP 101.101 dates from 1985. Jefferson County v. Farris, No. 01-17-00493-CV (Tex. \
    App.—Houston [1st Dist.] Dec. 28, 2018), likewise held that presentment under chapter 89 \
    is not a statutory prerequisite to a Tort Claims Act suit."

/-- `Presentment.injunctionException`. -/
def injunctionAgainstOfficial : OpenQuestion where
  sections := [(.LG, "89.004")]
  question := "(a) covers claims against county officials, (c) speaks of a suit for injunctive \
    relief against a county. Does (c) excuse presentment for an injunction suit against an official?"
  assumed := "No: (c) reaches a suit against the county only."

theorem injunctionAgainstOfficial_settled : Settled injunctionAgainstOfficial := sorry

/-- `Presentment.damagesAbated`. -/
def damagesWithoutApplication : OpenQuestion where
  sections := [(.LG, "89.004")]
  question := "(c) abates damages 'after the court's ruling on the application for temporary \
    injunctive relief'. What if no temporary relief is applied for?"
  assumed := "The damages portion is abated until presentment and the 60 days."

theorem damagesWithoutApplication_settled : Settled damagesWithoutApplication := sorry

/-- `Presentment.plaintiffPaysCosts`. -/
def noOfferCosts : OpenQuestion where
  sections := [(.LG, "89.004")]
  question := "Does (b) apply when the commissioners court offered nothing?"
  assumed := "Yes, with the offer at zero: a plaintiff who recovers nothing pays the costs."

theorem noOfferCosts_settled : Settled noOfferCosts := sorry

/-- `Presentment.plaintiffPaysCosts`. -/
def unpresentedClaimCosts : OpenQuestion where
  sections := [(.LG, "89.004"), (.CP, "101.101")]
  question := "(b) speaks of a plaintiff 'in a suit against a county' and of what was offered 'on \
    presentation of the claim'. Does it charge costs where the claim was never presented, as in a \
    Tort Claims Act suit?"
  assumed := "No: (b) applies only where the claim was presented."

theorem unpresentedClaimCosts_settled : Settled unpresentedClaimCosts := sorry

/-- `NoticeOfSuit.inForce`. -/
def noticeTransition : OpenQuestion where
  sections := [(.LG, "89.0041")]
  question := "Which suits does § 89.0041 reach, as added in 2003? The act's transition clause \
    was not on disk."
  assumed := "Suits filed on or after September 1, 2003."

theorem noticeTransition_settled : Settled noticeTransition := sorry

/-- `NoticeOfSuit.outcome`. -/
def noticeIsJurisdictional : OpenQuestion where
  sections := [(.LG, "89.0041"), (.GV, "311.034")]
  question := "Is the notice of suit jurisdictional under Gov't Code § 311.034, or can the county \
    waive a failure to give it?"
  assumed := "Not jurisdictional: dismissal only on the county's motion."

def noticeIsJurisdictional_ruling : Ruling noticeIsJurisdictional where
  citation := "Roccaforte v. Jefferson County, 341 S.W.3d 919, 925-26 (Tex. 2011)"
  opinion := 2541563
  court := .highest
  words := "Section 311.034 applies to prerequisites to suit, not notice requirements that can \
    be satisfied only after suit is filed."
  holding := "§ 89.0041 is not jurisdictional, and the county can waive noncompliance."
  changed := false
  currency := "§ 89.0041 was last amended in 2005 and § 311.034's sentence on prerequisites added \
    in 2005, both before the opinion."

/-- `NoticeOfSuit.sufficient`. -/
def noticeByOtherMeans : OpenQuestion where
  sections := [(.LG, "89.0041")]
  question := "Must the suit be dismissed when the county judge and the attorney received timely \
    notice, but not 'by certified or registered mail'?"
  assumed := "No: timely receipt of everything the notice must contain is enough, by any means."

def noticeByOtherMeans_ruling : Ruling noticeByOtherMeans where
  citation := "Roccaforte v. Jefferson County, 341 S.W.3d 919, 927 (Tex. 2011)"
  opinion := 2541563
  court := .highest
  words := "Because those officers had the requisite notice, we conclude that the trial court \
    erred in dismissing Roccaforte's claims."
  holding := "Personal service in time, with every required item, was enough. One justice would \
    have reached the result by waiver instead."
  changed := false
  currency := "§ 89.0041 was last amended in 2005, before the opinion."

/-- `NoticeOfSuit.sufficient`. -/
def incompleteNotice : OpenQuestion where
  sections := [(.LG, "89.0041")]
  question := "Does substantial compliance excuse a notice that arrives in time but omits one of \
    the items (b) requires?"
  assumed := "No: every item is needed."

theorem incompleteNotice_settled : Settled incompleteNotice := sorry

/-- `NoticeOfSuit.lastDay`. -/
def mailedOrReceived : OpenQuestion where
  sections := [(.LG, "89.0041")]
  question := "Is certified mail sent by the 30th business day but received after it 'delivered \
    ... by' that day?"
  assumed := "No: the day of receipt counts."

theorem mailedOrReceived_settled : Settled mailedOrReceived := sorry

/-- `ZoningReview.timely`. -/
def prematurePetition : OpenQuestion where
  sections := [(.LG, "211.011")]
  question := "Is a petition presented before the decision is filed in the board's office \
    effective?"
  assumed := "Yes: it is not late."

theorem prematurePetition_settled : Settled prematurePetition := sorry

/-- `ZoningReview.proper`. -/
def unverifiedPetition : OpenQuestion where
  sections := [(.LG, "211.011")]
  question := "Is a timely petition that is not verified a nullity, or may verification be \
    supplied later?"
  assumed := "As the text says, the petition must be verified."

theorem unverifiedPetition_settled : Settled unverifiedPetition := sorry

/-- `ZoningReview.returnDayAllowed`. -/
def returnDaysRunFromWrit : OpenQuestion where
  sections := [(.LG, "211.011")]
  question := "The return time 'must be after 10 days': 10 days after what?"
  assumed := "After the writ is granted."

theorem returnDaysRunFromWrit_settled : Settled returnDaysRunFromWrit := sorry

/-- `ZoningReview.dispositionListed`. -/
def remandAvailable : OpenQuestion where
  sections := [(.LG, "211.011")]
  question := "(f) lets the court reverse, affirm or modify. May it remand to the board?"
  assumed := "No: only the listed dispositions."

theorem remandAvailable_settled : Settled remandAvailable := sorry

/-- `HearingExaminer.cure`. -/
def noticeOmissionRemedy : OpenQuestion where
  sections := [(.LG, "143.057")]
  question := "What follows when the letter omits the waiver statement (a) requires: no \
    jurisdiction for the examiner, dismissal of the charges, or a chance to choose again?"
  assumed := "The examiner keeps jurisdiction and the appeal is abated for a new election, unless \
    the officer in fact knew of the limit."

def noticeOmissionRemedy_ruling : Ruling noticeOmissionRemedy where
  citation := "City of DeSoto v. White, 288 S.W.3d 389, 398-401 (Tex. 2009)"
  opinion := 895132
  court := .highest
  words := "We nonetheless conclude that an abatement is the appropriate remedy because it cures \
    the notice omission"
  holding := "The notice is mandatory but not jurisdictional; abatement cures it, and an officer \
    who then chooses the commission gets a reasonable time to appeal there."
  changed := false
  currency := "§ 143.057(a) was last amended in 2005, before the opinion."

/-- `HearingExaminer.exceedsJurisdiction`. -/
def whenExaminerExceedsJurisdiction : OpenQuestion where
  sections := [(.LG, "143.057")]
  question := "(j) does not say when an examiner has 'exceeded its jurisdiction'. When has he?"
  assumed := "When his acts are not authorized by chapter 143, are contrary to it, or invade the \
    policy-setting realm the nondelegation doctrine protects."

def whenExaminerExceedsJurisdiction_ruling : Ruling whenExaminerExceedsJurisdiction where
  citation := "City of Waco v. Kelley, 309 S.W.3d 536, 542 (Tex. 2010) (quoting City of Pasadena \
    v. Smith, 292 S.W.3d 14, 21 (Tex. 2009))"
  opinion := 895199
  court := .highest
  words := "a hearing examiner exceeds his jurisdiction when his acts are not authorized by the \
    Act or are contrary to it, or when they invade the policy-setting realm protected by the \
    non-delegation doctrine."
  holding := "Excess of jurisdiction is measured by what the Act authorizes, not by abuse of \
    discretion."
  changed := false
  currency := "§ 143.057 was last amended in 2005, before the opinion."

/-- `HearingExaminer.mayAppeal`. -/
def municipalityMayAppeal : OpenQuestion where
  sections := [(.LG, "143.057")]
  question := "May the municipality, as well as the officer, appeal an examiner's award?"
  assumed := "Yes."

def municipalityMayAppeal_ruling : Ruling municipalityMayAppeal where
  citation := "City of Pasadena v. Smith, 292 S.W.3d 14, 17 (Tex. 2009) (applying City of \
    Houston v. Clark, 197 S.W.3d 314 (Tex. 2006))"
  opinion := 895166
  court := .highest
  words := "Clark rejected the argument that only a fire fighter or police officer can appeal to \
    the district court and held that a municipality may appeal as well"
  holding := "Clark applies to every civil service city, so the city may appeal under (j)."
  changed := false
  currency := "§ 143.057(j) is as enacted in 1987."

/-- `HearingExaminer.appealLastDay`. -/
def examinerAppealDeadline : OpenQuestion where
  sections := [(.LG, "143.057"), (.LG, "143.015")]
  question := "§ 143.057(j) states no time for the appeal. How long is there?"
  assumed := "Outside a municipality of 1.5 million or more, the 10 days of § 143.015(a), for \
    every appellant."

def examinerAppealDeadline_ruling : Ruling examinerAppealDeadline where
  citation := "City of Pasadena v. Smith, 292 S.W.3d 14, 21-22 (Tex. 2009)"
  opinion := 895166
  court := .highest
  words := "We think the latter is the more closely analogous provision in this case, so that the \
    same deadline applies to all appellants other than in Houston, whether cities, officers, or \
    fire fighters."
  holding := "§ 143.015(a)'s 10 days apply. The Court did not decide whether the limit is \
    jurisdictional."
  changed := false
  currency := "§ 143.015(a) and § 143.057(j) are as enacted in 1987."

/-- `HearingExaminer.appealLastDay`. -/
def whichServiceStarts : OpenQuestion where
  sections := [(.LG, "143.057"), (.LG, "143.015")]
  question := "§ 143.015(a) counts from sending by certified mail 'or' from personal receipt. \
    When both happen on different days, which starts the 10 days?"
  assumed := "Whichever comes first."

theorem whichServiceStarts_settled : Settled whichServiceStarts := sorry

/-- `HearingExaminer.appealLies`. -/
def appealBeforeService : OpenQuestion where
  sections := [(.LG, "143.057"), (.LG, "143.015")]
  question := "Is a petition filed before the examiner's decision is sent by certified mail or \
    personally received, when the borrowed 10 days have not begun, effective?"
  assumed := "Yes: it is not late."

theorem appealBeforeService_settled : Settled appealBeforeService := sorry

/-- `HearingExaminer.strike`. -/
def whoStrikesFirst : OpenQuestion where
  sections := [(.LG, "143.057")]
  question := "Who strikes the first name from the list of seven?"
  assumed := "The text names no one; the definition takes the first striker as given."

theorem whoStrikesFirst_settled : Settled whoStrikesFirst := sorry

/-- `HearingExaminer.effortTarget`. -/
def briefsOrHearing : OpenQuestion where
  sections := [(.LG, "143.057")]
  question := "The 30 days run from when 'the hearing ends or the briefs are filed'. Which, when \
    briefs are filed after the hearing?"
  assumed := "From the briefs."

theorem briefsOrHearing_settled : Settled briefsOrHearing := sorry

/-- `HomeRule.waivesImmunity`. -/
def pleadAndBeImpleadedWaives : OpenQuestion where
  sections := [(.LG, "51.075")]
  question := "Does 'may plead and be impleaded in any court' waive a home-rule municipality's \
    immunity from suit?"
  assumed := "No."

def pleadAndBeImpleadedWaives_ruling : Ruling pleadAndBeImpleadedWaives where
  citation := "Reata Constr. Corp. v. City of Dallas, 197 S.W.3d 371, 378 (Tex. 2006) (citing \
    Tooke v. City of Mexia, 197 S.W.3d 325, 342 (Tex. 2006))"
  opinion := 1399904
  court := .highest
  words := "we have held that the phrase \"plead and be impleaded\" in section 51.075 does not \
    clearly and unambiguously reflect legislative intent to waive immunity from suit."
  holding := "§ 51.075 gives capacity to be in court, not consent to be sued."
  changed := false
  currency := "§ 51.075 is as enacted in 1987."

end CaseLaw

end TxLaw.Rules.LG.CountyClaimsZoningAndCivilService
