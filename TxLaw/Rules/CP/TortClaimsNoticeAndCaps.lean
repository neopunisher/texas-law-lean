import TxLaw.Rules.Core

/-!
# Civil Practice and Remedies Code §§ 101.101 and 101.023: notice and caps

The Tort Claims Act. From the official text, current through 2025 (§ 101.101 not
amended since 1985; § 101.023 last amended by Acts 1997, 75th Leg., ch. 968).

**What turns on the words.** (c) excuses formal notice where the unit "has
actual notice" of death, injury or damage. The Supreme Court of Texas asks for
more than the words: awareness of the unit's alleged fault and of the parties
(`CaseLaw.actualNoticeNeedsFault`). A unit of local government's caps are lower
than a city's and the state's.

**Modelled.** § 101.101(a)–(c); § 101.023(a)–(d). Failing to give notice is
jurisdictional (Gov't Code § 311.034).

**Not modelled.** What a city charter may require (b); how a capped total is
divided among claimants; which units are which (§ 101.001); § 78.001 and the
other chapters' caps; whether immunity is waived at all (§§ 101.021–.022). A
reading aid, not legal advice.
-/

namespace TxLaw.Rules.CP.TortClaimsNoticeAndCaps

structure Claim where
  /-- "the day that the incident giving rise to the claim occurred". (a) -/
  incident : Day
  /-- The day the unit received notice; `none` if it did not. -/
  noticeReceived : Option Day := none
  /-- The notice reasonably describes "the damage or injury claimed". (a)(1) -/
  describesHarm : Bool := true
  /-- "the time and place of the incident". (a)(2) -/
  describesTimeAndPlace : Bool := true
  /-- "the incident". (a)(3) -/
  describesIncident : Bool := true
  /-- The last day under a city's charter or ordinance notice provision, where one
  applies. (b) -/
  charterDeadline : Option Day := none
  /-- The unit knows "that death has occurred, that the claimant has received some
  injury, or that the claimant's property has been damaged". (c) -/
  unitKnowsHarm : Bool := false
  /-- The unit is subjectively aware of its alleged fault in producing or
  contributing to it (Cathey; Simons). -/
  unitAwareOfFault : Bool := false
  /-- The unit knows the identity of the parties involved (Cathey). -/
  unitKnowsParties : Bool := false
  /-- The day by which the unit knew all three; `none` if it never did or the day
  is not shown. -/
  unitLearnedOn : Option Day := none
  deriving Repr

/-- (a): "not later than six months after the day" of the incident, a period
ending on a weekend or holiday running to the next day that is not (Gov't Code
§ 311.014(b)). -/
def sixMonths (holiday : Holidays) (incident : Day) : Day :=
  (plusMonths incident 6).rollPast fun d => isWeekend d || holiday d

/-- (a), (b): the last day for notice. **A choice:** a charter's period, where
there is one, takes the place of the six months; see `CaseLaw.charterPeriod`. -/
def deadline (holiday : Holidays) (c : Claim) : Day :=
  c.charterDeadline.getD (sixMonths holiday c.incident)

/-- (a): notice in time that describes all three things. -/
def formalNotice (holiday : Holidays) (c : Claim) : Bool :=
  c.noticeReceived.any (fun d => decide (d ≤ deadline holiday c)) &&
    c.describesHarm && c.describesTimeAndPlace && c.describesIncident

/-- (c), as the Supreme Court reads "actual notice". **A choice:** the knowledge
must come by the day notice was due; see `CaseLaw.actualNoticeTiming`. -/
def actualNotice (holiday : Holidays) (c : Claim) : Bool :=
  c.unitKnowsHarm && c.unitAwareOfFault && c.unitKnowsParties &&
    c.unitLearnedOn.any (fun d => decide (d ≤ deadline holiday c))

/-- (a)–(c): is the notice requirement met? -/
def noticeSatisfied (holiday : Holidays) (c : Claim) : Bool :=
  actualNotice holiday c || formalNotice holiday c

/-- Whose liability it is. -/
inductive Unit_ where
  /-- "the state government". (a) -/
  | state
  /-- "a unit of local government" other than a municipality. (b) -/
  | localGovernment
  /-- "a municipality". (c) -/
  | municipality
  /-- "an emergency service organization". (d) -/
  | emergencyService
  deriving DecidableEq, Repr

/-- The most "for each person" for bodily injury or death. -/
def capPerPerson : Unit_ → Cents
  | .state | .municipality => 250_000_00
  | .localGovernment | .emergencyService => 100_000_00

/-- The most "for each single occurrence for bodily injury or death". -/
def capPerOccurrence : Unit_ → Cents
  | .state | .municipality => 500_000_00
  | .localGovernment | .emergencyService => 300_000_00

/-- The most "for each single occurrence for injury to or destruction of
property", the same for every unit. -/
def capProperty : Cents := 100_000_00

/-- The most one occurrence's bodily injury and death claims can recover
together: each person capped, then the occurrence. There is one entry for each
person injured or killed, not for each claimant. -/
def injuryLiability (u : Unit_) (damagesByPerson : List Cents) : Cents :=
  min (damagesByPerson.map (min · (capPerPerson u))).sum (capPerOccurrence u)

/-- The most one occurrence's property damage can recover. -/
def propertyLiability (damages : Cents) : Cents := min damages capProperty

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CP, "101.101"), (.CP, "101.023"), (.CP, "101.001"), (.GV, "311.014"), (.GV, "311.034")]

#guard citesExist cites

/-- **No occurrence exceeds its cap**, however many are hurt. -/
theorem injury_within_occurrence_cap (u : Unit_) (ds : List Cents) :
    injuryLiability u ds ≤ capPerOccurrence u := Nat.min_le_right _ _

/-- **One person never recovers more than the per-person cap.** -/
theorem one_person_within_cap (u : Unit_) (d : Cents) :
    injuryLiability u [d] ≤ capPerPerson u := by
  simp only [injuryLiability, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,
    Nat.add_zero]
  exact Nat.le_trans (Nat.min_le_left _ _) (Nat.min_le_right _ _)

/-- **Knowing of the injury alone is not actual notice.** -/
theorem harm_alone_is_not_actual_notice (holiday : Holidays) (c : Claim)
    (h : c.unitAwareOfFault = false) : actualNotice holiday c = false := by
  simp [actualNotice, h]

/-- Learning everything only from a suit filed two years later is too late. -/
example : noticeSatisfied noHolidays
    { incident := date 2026 1 15, unitKnowsHarm := true, unitAwareOfFault := true,
      unitKnowsParties := true, unitLearnedOn := some (date 2028 1 10) } = false := by decide
example : noticeSatisfied noHolidays
    { incident := date 2026 1 15, unitKnowsHarm := true, unitAwareOfFault := true,
      unitKnowsParties := true, unitLearnedOn := some (date 2026 2 1) } = true := by decide
/-- Three people hurt by a county: $100,000 each at most, $300,000 in all. -/
example : injuryLiability .localGovernment [400_000_00, 400_000_00, 400_000_00]
    = 300_000_00 := by decide
/-- The same by a city: $250,000 each at most, $500,000 in all. -/
example : injuryLiability .municipality [400_000_00, 400_000_00, 400_000_00]
    = 500_000_00 := by decide
example : injuryLiability .state [50_000_00] = 50_000_00 := by decide
example : propertyLiability 250_000_00 = 100_000_00 := by decide
/-- An incident on 15 January: six months ends on 15 July. -/
example : formalNotice noHolidays
    { incident := date 2026 1 15, noticeReceived := some (date 2026 7 15) } = true := by decide
example : formalNotice noHolidays
    { incident := date 2026 1 15, noticeReceived := some (date 2026 7 16) } = false := by decide

namespace CaseLaw

/-- `actualNotice`. -/
def actualNoticeNeedsFault : OpenQuestion where
  sections := [(.CP, "101.101")]
  question := "§ 101.101(c) excuses notice where the governmental unit 'has actual notice that \
    death has occurred, that the claimant has received some injury, or that the claimant's \
    property has been damaged'. Is knowledge of the death, injury or damage enough?"
  assumed := "Yes, as the words read."

def actualNoticeNeedsFault_ruling : Ruling actualNoticeNeedsFault where
  citation := "Univ. of Tex. Sw. Med. Ctr. at Dallas v. Estate of Arancibia, 324 S.W.3d 544, \
    548 & n.2 (Tex. 2010) (citing Cathey v. Booth, 900 S.W.2d 339, 341 (Tex. 1995))"
  opinion := 895264
  court := .highest
  words := "we have rejected an interpretation of actual notice that would \"require[ ] only \
    that a governmental unit have knowledge of a death, an injury, or property damage,\" ... \
    Instead, we held that the governmental unit had to know of its \"alleged fault producing or \
    contributing to the death, injury, or property damage.\""
  holding := "No. The unit must also be subjectively aware of its alleged fault (at 549, \
    following Tex. Dep't of Crim. Justice v. Simons) and know the identity of the parties \
    (note 2)."
  changed := true
  currency := "§ 101.101 has not been amended since 1985. Gov't Code § 311.034 (2005) made \
    the notice jurisdictional without changing what notice is."

/-- `actualNotice`. -/
def actualNoticeTiming : OpenQuestion where
  sections := [(.CP, "101.101")]
  question := "§ 101.101(c) names no time. Must the unit's actual notice come within the \
    period for formal notice?"
  assumed := "Yes (`actualNotice`): (c) excuses a notice that was due by then. Opinions say \
    so in passing; no holding deciding it is recorded."

def actualNoticeTiming_ruling : Ruling actualNoticeTiming where
  citation := "Univ. of Tex. Health Sci. Ctr. at Hous. v. McQueen, 431 S.W.3d 750 (Tex. App.—Houston \
    [14th Dist.] 2014)"
  opinion := 2984093
  court := .appeals
  words := "we conclude there must exist something in the circumstances to provide a subjective signal \
    to the governmental unit within the six-month period that there might be a claim, even if \
    unfounded, at issue"
  holding := "Yes, as to the six-month period. The unit's subjective awareness that there might be a \
    claim must arise within that period, and awareness of fault first acquired well afterwards \
    does not satisfy sec. 101.101(c). The decision has one dissent and does not address a \
    charter period."
  changed := false
  currency := "Sec. 101.101 has not been amended since its 1985 codification. Later opinions cite McQueen \
    as 'no pet.'"

/-- `deadline`. -/
def charterPeriod : OpenQuestion where
  sections := [(.CP, "101.101")]
  question := "§ 101.101(b) ratifies a city's charter and ordinance notice provisions. Where \
    one sets a period, does it take the place of the six months of (a)?"
  assumed := "Yes (`deadline`)."

def charterPeriod_ruling : Ruling charterPeriod where
  citation := "City of Houston v. Torres, 621 S.W.2d 588 (Tex. 1981)"
  opinion := 2375709
  court := .highest
  words := "Since the evidence is undisputed that notice of the injury was not given to the City \
    until over five months after the injury, we reverse the judgments of the lower courts and \
    render judgment that Torres take nothing."
  holding := "A city charter's shorter notice period governs: notice given within six months but \
    after the charter's 90 days bars the claim, absent actual notice."
  changed := false
  currency := "Construed § 16 of former art. 6252-19, which ratified charter notice periods as \
    § 101.101(b) does now; § 101.101 has not been amended since the 1985 codification, and \
    City of San Antonio v. Tenorio, 543 S.W.3d 772, 775 (Tex. 2018), applies charter periods."

end CaseLaw

end TxLaw.Rules.CP.TortClaimsNoticeAndCaps
