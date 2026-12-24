import TxLaw.Rules.Core

/-!
# Local Government Code §§ 133.102, 134.101–134.103: consolidated court costs on conviction

What a person convicted of an offense pays as the state consolidated fee
(§ 133.102(a)) and the local consolidated fee (§§ 134.101(a), 134.102(a),
134.103(a)), when a person counts as "convicted" (§§ 133.101, 134.002(b)), which
allocation rule applies by offense date (§§ 133.102(c)–(d), 134.052), and the
minimum percentages each account or fund receives (§§ 133.102(e),
134.101(b), 134.102(b), 134.103(b)), with the Texas Commission on Law
Enforcement split in § 133.102(f).

Percentages are in ten-thousandths of a percent, the precision the text uses:
`24.6704 percent` is `246_704`, and 100 percent is `1_000_000`. Money is in
cents: `$185` is `185_00`.

What the text gives, stated as theorems: all four percentage lists sum to
exactly 100 percent (`e_sums_to_100` and its local twins). Because the
percentages are floors ("may not receive less than"), in exact arithmetic a
floor list summing to 100 percent fixes every share (`floors_fix`). In whole
cents it cannot: exact compliance is possible only when the amount allocated
is a multiple of $10,000 (`e_whole_cents_need_10000`,
`local_whole_cents_need_10000`), and otherwise a rounding residue of fewer
than one cent per listed account is left (`e_residue_lt_19`). The text does
not say what assigns that residue: the "to the extent practicable, utilizing
historical data" standard in the same sentence, a reading in which "to the
extent practicable" also softens the floors, or something else. The fee bands
of (a) leave a gap for a jailable misdemeanor that no statute designates
Class A or B, such as Health and Safety Code § 751.011(b)
(`fee_bands_have_a_gap`), and, on the reading chosen at `Case.isNonjailable`,
for a Class C offense made punishable by jail on a repeat conviction
(`enhanced_class_c_in_gap`).

Not modelled: collection, remittance and the 10 percent service fee
(§§ 133.051–133.058, 134.051); the § 133.102(e) percentages "as that subsection
existed and was applied on December 31, 2019" (S.B. 346 prints them struck
through); the
"historical data" distributions; how the funds may spend the money
(§§ 133.121–133.125, 134.151–134.157); nonjailable-misdemeanor fees collected
in a county or district court (§ 134.051(c)), since `LocalCourt` covers only
justice and municipal courts; multiple convictions in one case; indigence,
waiver, and payment plans under the Code of Criminal Procedure.

**Which amounts.** `stateFee`, `localFee` and `total` give today's amounts
($185/$147/$62, $105/$123/$14) and do not look at dates. For an offense
committed before January 1, 2020, use `stateFeeOn`, `localFeeOn` and `totalOn`.
They read S.B. 346 (86th Leg., R.S., ch. 1352), whose § 1.03 struck "$133",
"$83" and "$40" from § 133.102(a) and whose § 5.01 keeps "the law in effect on
the date the offense was committed" for older offenses, together with
Government Code § 51.608, which for a district, county or statutory county
court substitutes "the law in effect on the date the defendant is convicted".
Not modelled: the separate court costs in force before January 1, 2004, when
§ 133.102 took effect, and the separate local costs that Chapter 134 replaced
on January 1, 2020. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.LG.ConsolidatedCourtCosts

/-! ## 1. Types -/

/-- Percent in ten-thousandths of a percent: `1_000_000` is 100 percent. -/
abbrev Pct4 := Nat

/-- What the offense is, as the law designates it. Grades come from Core. -/
inductive Offense where
  /-- A felony or a misdemeanor designated Class A, B or C (Penal Code §§ 12.03, 12.04). -/
  | graded (g : Grade)
  /-- A misdemeanor outside the Penal Code that no statute designates by class;
  `jailable` says whether confinement in jail is a possible punishment.
  Penal Code § 12.41 classifies such offenses only "for purposes of this subchapter". -/
  | unclassifiedMisdemeanor (jailable : Bool)
  deriving DecidableEq, Repr

/-- The facts §§ 133.101–133.102 and 134.002, 134.052, 134.101–134.103 ask about. -/
structure Case where
  /-- The offense of conviction. § 133.102(a)(1)–(3); §§ 134.101(a)–134.103(a). -/
  offense : Offense
  /-- "An offense relating to a pedestrian or the parking of a motor vehicle". § 133.102(a)(3) -/
  pedestrianOrParking : Bool := false
  /-- "A judgment, a sentence, or both ... are imposed". §§ 133.101(1), 134.002(b)(1) -/
  judgmentOrSentence : Bool := true
  /-- "Community supervision, deferred adjudication, or deferred disposition".
  §§ 133.101(2), 134.002(b)(2) -/
  supervisionOrDeferral : Bool := false
  /-- "The court defers final disposition of the case or imposition of the
  judgment and sentence". §§ 133.101(3), 134.002(b)(3) -/
  dispositionDeferred : Bool := false
  /-- Date the offense was committed, written `YYYYMMDD` (`2020_01_01`). If its
  elements occurred on different days, the first: S.B. 346 § 5.01 treats an
  offense as committed before January 1, 2020, "if any element of the offense
  occurred before that date". §§ 133.102(c)–(d), 134.052. Comparing such
  numbers compares dates when the month and day are in range. -/
  committed : Nat := 2025_01_01
  /-- "It is shown" at trial that the defendant's prior convictions make an
  offense designated Class C punishable by confinement in jail, for example:
  Penal Code § 12.43(c) (disorderly conduct and public intoxication,
  "confinement in jail for a term not to exceed 180 days"), Alcoholic Beverage
  Code § 106.071(c) (alcohol offenses by a minor), § 106.041(c) (driving under
  the influence by a minor). Such a conviction is entered as `.graded .classC`
  with this set. -/
  jailByEnhancement : Bool := false
  deriving DecidableEq, Repr

/-- The accounts and funds of § 133.102(e)(1)–(19), in the order listed. -/
inductive StateFund where
  | crimeStoppers | breathAlcohol | blackwoodInstitute | tcole | officerRetirement
  | cjPlanning | prairieViewCenter | crimeVictims | emergencyRadio | judicialTraining
  | correctionalInstitute | fairDefense | judicialFund | dnaTesting | specialtyCourt
  | eFiling | juryService | youthDiversion | transportationAdmin
  deriving DecidableEq, Repr

/-- The accounts and funds of § 134.101(b)(1)–(6), in the order listed. -/
inductive FelonyFund where
  | clerk | recordsPreservation | countyJury | courthouseSecurity | courtTechnology
  | specialtyCourt
  deriving DecidableEq, Repr

/-- The accounts and funds of § 134.102(b)(1)–(8), in the order listed. -/
inductive MisdFund where
  | clerk | recordsPreservation | prosecutorFees | countyJury | courthouseSecurity
  | courtTechnology | courtReporter | specialtyCourt
  deriving DecidableEq, Repr

/-- The four items of § 134.103(b)(1)–(4). Items (1) and (3) each name a fund
"as appropriate"; see `NJItem.dest`. -/
inductive NJItem where
  | security | youthDiversion | technology | jury
  deriving DecidableEq, Repr

/-- Where a nonjailable-misdemeanor fee is handled. § 134.051(b)–(c). Only
justice and municipal courts are modelled. § 134.051(c) sends fees from "a
justice, county, or district court" to the county treasury, but § 134.103(b)(3)
names only a "justice court technology fund, municipal court technology fund,
or consolidated ... fund", none of which plainly fits a county or district
court, so that case is left out rather than guessed. -/
inductive LocalCourt where
  | justice
  /-- A municipal court; `consolidated` says whether the city keeps a
  "consolidated municipal court building security and technology fund". -/
  | municipal (consolidated : Bool)
  deriving DecidableEq, Repr

/-- The actual funds § 134.103(b) can send money to. -/
inductive NJFund where
  | courthouseSecurity | municipalSecurity | consolidated | localYouthDiversion
  | justiceTechnology | municipalTechnology | countyJury | municipalJury
  deriving DecidableEq, Repr

def NJFund.all : List NJFund :=
  [.courthouseSecurity, .municipalSecurity, .consolidated, .localYouthDiversion,
   .justiceTechnology, .municipalTechnology, .countyJury, .municipalJury]

/-- How § 133.102(c)–(d) and § 134.052 say money is divided, by offense date. -/
inductive Regime where
  | historicalData | percentages2019 | currentPercentages
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- §§ 133.101, 134.002(b): "a person is considered to have been convicted" if
any of (1)–(3). The two sections use the same three subdivisions word for word. -/
def convicted (c : Case) : Bool :=
  c.judgmentOrSentence || c.supervisionOrDeferral || c.dispositionDeferred

/-- "A felony": any felony grade, state jail through capital (Penal Code § 12.04). -/
def Offense.isFelony : Offense → Bool
  | .graded g => g.isFelony
  | .unclassifiedMisdemeanor _ => false

/-- "A Class A or Class B misdemeanor", as designated (Penal Code § 12.03). -/
def Offense.isClassAorB : Offense → Bool
  | .graded g => g == .classA || g == .classB
  | .unclassifiedMisdemeanor _ => false

/-- "Nonjailable misdemeanor offense". **A choice:** a Class C misdemeanor is
nonjailable because Penal Code § 12.23 punishes it "by a fine not to exceed
$500"; a misdemeanor no statute classifies is nonjailable when jail is not a
possible punishment. Municipal ordinance violations, which (a)(3) "includ[es]",
are taken to be one of these. -/
def Offense.isNonjailable : Offense → Bool
  | .graded g => g == .classC
  | .unclassifiedMisdemeanor j => !j

/-- "Nonjailable misdemeanor offense", for this conviction. **A choice:** the
words ask whether jail can be imposed, so a Class C offense that § 12.43(c) or
the like makes punishable by jail on this conviction is not nonjailable. It is
not designated Class A or B either, so no fee band reaches it. The other reading
keeps it nonjailable because the offense is still designated Class C and the
repeat provision raises only the punishment. See `CaseLaw.enhancedClassC`. -/
def Case.isNonjailable (c : Case) : Bool := c.offense.isNonjailable && !c.jailByEnhancement

/-- § 133.102(a)(1): "$185 on conviction of a felony" -/
def a1 (c : Case) : Bool := convicted c && c.offense.isFelony

/-- § 133.102(a)(2): "$147 on conviction of a Class A or Class B misdemeanor" -/
def a2 (c : Case) : Bool := convicted c && c.offense.isClassAorB

/-- § 133.102(a)(3): "$62 on conviction of a nonjailable misdemeanor offense ...
other than a conviction of an offense relating to a pedestrian or the parking
of a motor vehicle" -/
def a3 (c : Case) : Bool := convicted c && c.isNonjailable && !c.pedestrianOrParking

/-- § 133.102(a): the state consolidated fee at today's amounts (`stateFeeOn`
picks the amounts by date). Zero when no subdivision applies,
which is what the pedestrian and parking words say; for the gap in
`fee_bands_have_a_gap` it is **a choice** (the text names no amount). -/
def stateFee (c : Case) : Cents :=
  if a1 c then 185_00 else if a2 c then 147_00 else if a3 c then 62_00 else 0

/-- § 134.101(a): "A person convicted of a felony shall pay $105" -/
def l101a (c : Case) : Bool := convicted c && c.offense.isFelony

/-- § 134.102(a): "convicted of a Class A or Class B misdemeanor shall pay $123" -/
def l102a (c : Case) : Bool := convicted c && c.offense.isClassAorB

/-- § 134.103(a): "convicted of a nonjailable misdemeanor offense, including a
criminal violation of a municipal ordinance, shall pay $14". No pedestrian or
parking exception. -/
def l103a (c : Case) : Bool := convicted c && c.isNonjailable

/-- §§ 134.101(a)–134.103(a): the local consolidated fee at today's amounts
(`localFeeOn` asks whether Chapter 134 applies at all). Zero when none
applies (**a choice** for the gap, as in `stateFee`). -/
def localFee (c : Case) : Cents :=
  if l101a c then 105_00 else if l102a c then 123_00 else if l103a c then 14_00 else 0

/-- Both consolidated fees together. -/
def total (c : Case) : Cents := stateFee c + localFee c

/-- § 133.102(c)–(d): which rule allocates the state fee. "Before January 1,
2004": historical data; "on or after January 1, 2004, but before January 1,
2020": subsection (e) as it stood on December 31, 2019; "on or after January 1,
2020": subsection (e). -/
def stateRegime (c : Case) : Regime :=
  if c.committed < 2004_01_01 then .historicalData
  else if c.committed < 2020_01_01 then .percentages2019
  else .currentPercentages

/-- § 134.052(a)–(b): offenses "on or after January 1, 2020" by the
percentages; "before January 1, 2020" by historical data. -/
def localRegime (c : Case) : Regime :=
  if c.committed < 2020_01_01 then .historicalData else .currentPercentages

/-- § 133.102(e)(1)–(19): "may not receive less than the following percentages". -/
def e : StateFund → Pct4
  | .crimeStoppers => 2_427 | .breathAlcohol => 3_900 | .blackwoodInstitute => 14_741
  | .tcole => 34_418 | .officerRetirement => 72_674 | .cjPlanning => 85_748
  | .prairieViewCenter => 8_540 | .crimeVictims => 246_704 | .emergencyRadio => 36_913
  | .judicialTraining => 33_224 | .correctionalInstitute => 8_522
  | .fairDefense => 178_857 | .judicialFund => 122_667 | .dnaTesting => 1_394
  | .specialtyCourt => 10_377 | .eFiling => 5_485 | .juryService => 64_090
  | .youthDiversion => 25_956 | .transportationAdmin => 43_363

def StateFund.all : List StateFund :=
  [.crimeStoppers, .breathAlcohol, .blackwoodInstitute, .tcole, .officerRetirement,
   .cjPlanning, .prairieViewCenter, .crimeVictims, .emergencyRadio, .judicialTraining,
   .correctionalInstitute, .fairDefense, .judicialFund, .dnaTesting, .specialtyCourt,
   .eFiling, .juryService, .youthDiversion, .transportationAdmin]

/-- § 134.101(b)(1)–(6). -/
def b101 : FelonyFund → Pct4
  | .clerk => 380_953 | .recordsPreservation => 238_095 | .countyJury => 9_524
  | .courthouseSecurity => 95_238 | .courtTechnology => 38_095 | .specialtyCourt => 238_095

def FelonyFund.all : List FelonyFund :=
  [.clerk, .recordsPreservation, .countyJury, .courthouseSecurity, .courtTechnology,
   .specialtyCourt]

/-- § 134.102(b)(1)–(8). -/
def b102 : MisdFund → Pct4
  | .clerk => 325_203 | .recordsPreservation => 203_252 | .prosecutorFees => 162_602
  | .countyJury => 8_130 | .courthouseSecurity => 81_301 | .courtTechnology => 32_520
  | .courtReporter => 24_390 | .specialtyCourt => 162_602

def MisdFund.all : List MisdFund :=
  [.clerk, .recordsPreservation, .prosecutorFees, .countyJury, .courthouseSecurity,
   .courtTechnology, .courtReporter, .specialtyCourt]

/-- § 134.103(b)(1)–(4): 35, 35.7143, 28.5714 and 0.7143 percent. -/
def b103 : NJItem → Pct4
  | .security => 350_000 | .youthDiversion => 357_143 | .technology => 285_714
  | .jury => 7_143

def NJItem.all : List NJItem := [.security, .youthDiversion, .technology, .jury]

/-- § 134.103(b)(1) and (3) name a fund "as appropriate". **A choice:** a
justice court uses the county funds; a city uses its consolidated fund for both
(1) and (3) if it keeps one, which both items name, and its separate municipal
funds otherwise. -/
def NJItem.dest (ct : LocalCourt) : NJItem → NJFund
  | .security => match ct with
    | .justice => .courthouseSecurity
    | .municipal true => .consolidated
    | .municipal false => .municipalSecurity
  | .youthDiversion => .localYouthDiversion
  | .technology => match ct with
    | .justice => .justiceTechnology
    | .municipal true => .consolidated
    | .municipal false => .municipalTechnology
  | .jury => match ct with
    | .justice => .countyJury
    | .municipal _ => .municipalJury

/-- The minimum share a fund gets under § 134.103(b): the sum of every item
that names it. -/
def njShare (ct : LocalCourt) (f : NJFund) : Pct4 :=
  ((NJItem.all.filter (fun i => i.dest ct == f)).map b103).sum

/-- § 133.102(f)(1): "33.3 cents" of each dollar credited to the Texas Commission
on Law Enforcement account "may be used only to pay administrative expenses".
Result in thousandths of a cent, so no rounding is needed. -/
def f1 (creditedCents : Cents) : Nat := creditedCents * 333

/-- § 133.102(f)(2): "the remainder" is for continuing education, in thousandths
of a cent. -/
def f2 (creditedCents : Cents) : Nat := creditedCents * 1000 - f1 creditedCents

/-! ### Which day's amounts

S.B. 346 § 5.01: its changes "apply only to a cost, fee, or fine on conviction
for an offense committed on or after the effective date of this Act" (January 1,
2020, § 5.04), and an older offense "is governed by the law in effect on the date
the offense was committed". Government Code § 51.608, "[n]otwithstanding any
other law that establishes the amount of a court cost collected by the clerk of
a district, county, or statutory county court ... based on the law in effect on
the date the offense was committed", requires "the amount established under the
law in effect on the date the defendant is convicted". The act that added it
(S.B. 389, 83rd Leg., § 2) "applies only to a defendant convicted of an offense
on or after" June 14, 2013. Bradshaw v. State (Tex. Crim. App. 2024) reads the
two this way for the state felony fee. -/

/-- The court that imposes the cost. -/
inductive TrialCourt where
  | district | county | statutoryCounty | justice | municipal
  deriving DecidableEq, Repr

/-- § 51.608 names "a district, county, or statutory county court" only. -/
def TrialCourt.reachedBy51608 : TrialCourt → Bool
  | .district | .county | .statutoryCounty => true
  | .justice | .municipal => false

/-- `Case.committed` as a `Day`. -/
def offenseDay (c : Case) : Day :=
  date (c.committed / 10000) (c.committed / 100 % 100) (c.committed % 100)

/-- The day whose law fixes the amount of the cost: the day of conviction in a
court § 51.608 reaches, for a conviction on or after June 14, 2013; otherwise
the day of the offense (S.B. 346 § 5.01). -/
def amountLawDay (court : TrialCourt) (convictedOn : Day) (c : Case) : Day :=
  if court.reachedBy51608 && decide (date 2013 6 14 ≤ convictedOn) then convictedOn
  else offenseDay c

/-- The two sets of amounts § 133.102(a) has had. -/
inductive Version where
  /-- From January 1, 2004 (Acts 2003, ch. 209): $133, $83 and $40. The acts of
  2011 and 2017 amended (e), not these. -/
  | v2004
  /-- From January 1, 2020 (S.B. 346): $185, $147 and $62. The acts of 2023
  amended (e), not these. -/
  | v2020
  deriving DecidableEq, Repr

/-- The version of § 133.102(a) in force on a day; `none` before January 1, 2004,
when the section did not exist. -/
def versionOn (d : Day) : Option Version :=
  if date 2020 1 1 ≤ d then some .v2020
  else if date 2004 1 1 ≤ d then some .v2004
  else none

/-- § 133.102(a) in a given version. -/
def stateFeeIn (v : Version) (c : Case) : Cents :=
  if a1 c then (match v with | .v2004 => 133_00 | .v2020 => 185_00)
  else if a2 c then (match v with | .v2004 => 83_00 | .v2020 => 147_00)
  else if a3 c then (match v with | .v2004 => 40_00 | .v2020 => 62_00)
  else 0

/-- The state consolidated fee for a conviction on `convictedOn`. `none` when the
day whose law governs is before January 1, 2004: the separate costs then in
force are not modelled. -/
def stateFeeOn (court : TrialCourt) (convictedOn : Day) (c : Case) : Option Cents :=
  (versionOn (amountLawDay court convictedOn c)).map (fun v => stateFeeIn v c)

/-- The local consolidated fee for a conviction on `convictedOn`. Chapter 134
was added by S.B. 346 § 1.05, so under the law before January 1, 2020, there is
no consolidated local fee (the separate local costs then in force are not
modelled, and may be owed). For an older offense in a court § 51.608 reaches,
see `CaseLaw.localFeeOldOffense`. -/
def localFeeOn (court : TrialCourt) (convictedOn : Day) (c : Case) : Cents :=
  if date 2020 1 1 ≤ amountLawDay court convictedOn c then localFee c else 0

/-- Both consolidated fees for a conviction on `convictedOn`; `none` where
`stateFeeOn` is. -/
def totalOn (court : TrialCourt) (convictedOn : Day) (c : Case) : Option Cents :=
  (stateFeeOn court convictedOn c).map (· + localFeeOn court convictedOn c)

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.LG, "133.102"), (.LG, "134.101"), (.LG, "134.102"), (.LG, "134.103"),
   (.LG, "133.002"), (.LG, "133.003"), (.LG, "133.058"), (.LG, "133.101"),
   (.LG, "133.121"), (.LG, "133.122"), (.LG, "133.123"), (.LG, "133.124"),
   (.LG, "133.125"), (.LG, "134.002"), (.LG, "134.003"), (.LG, "134.051"),
   (.LG, "134.052"), (.LG, "134.151"), (.LG, "134.152"), (.LG, "134.153"),
   (.LG, "134.154"), (.LG, "134.155"), (.LG, "134.156"), (.LG, "134.157"),
   (.PE, "12.03"), (.PE, "12.04"), (.PE, "12.23"), (.PE, "12.41"), (.PE, "12.43"),
   (.PE, "42.01"), (.PE, "49.02"), (.AL, "106.041"), (.AL, "106.071"),
   (.HS, "751.011"), (.HS, "822.035"), (.GV, "51.608")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- Sections whose amendments the dated rules (`stateFeeOn`, `localFeeOn`,
`totalOn`) account for. This covers the amounts only: the percentage lists and
allocation regimes read today's text. -/
def versioned : List (Code × String) :=
  [(.LG, "133.102"), (.LG, "134.101"), (.LG, "134.102"), (.LG, "134.103")]

/-! ### Who pays what -/

/-- The three subdivisions of § 133.102(a) never overlap: at most one fee applies. -/
theorem a_bands_disjoint (c : Case) :
    !(a1 c && a2 c) && !(a1 c && a3 c) && !(a2 c && a3 c) := by
  rcases c with ⟨o, _, _, _, _, _, _⟩
  cases o with
  | graded g => cases g <;> simp [a1, a2, a3, Offense.isFelony, Offense.isClassAorB,
      Case.isNonjailable, Offense.isNonjailable, Grade.isFelony, Grade.rank]
  | unclassifiedMisdemeanor j => cases j <;> simp [a1, a2, a3, Offense.isFelony,
      Offense.isClassAorB, Case.isNonjailable, Offense.isNonjailable]

/-- **The fee bands leave a gap.** A misdemeanor outside the Penal Code that is
punishable by jail but that no statute designates Class A or B is not a felony,
not "a Class A or Class B misdemeanor", and not "nonjailable". No subdivision of
§ 133.102(a) or of §§ 134.101–134.103 reaches it. Such offenses exist on the
printed corpus: Health and Safety Code § 751.011(b) ("a misdemeanor punishable
by a fine of not more than $1,000, confinement in the county jail for not more
than 90 days, or both") and § 822.035(b) (the same form, $100 and 30 days).
Penal Code § 12.41(2) would call them Class B, but only "for purposes of this
subchapter"; a court reading § 12.41 as a general classification rule would
close the gap with the Class A/B fees. What these sections themselves say is
nothing. (That `stateFee` and `localFee` then return 0 is the marked choice in
their docstrings, not part of this statement.) -/
theorem fee_bands_have_a_gap :
    ∃ c : Case, convicted c = true ∧ a1 c = false ∧ a2 c = false ∧ a3 c = false ∧
      l101a c = false ∧ l102a c = false ∧ l103a c = false :=
  ⟨{ offense := .unclassifiedMisdemeanor true }, by decide⟩

/-- Every graded offense, Class C through capital, carries a state fee unless
the pedestrian or parking exception applies, or it is a Class C offense that a
repeat provision makes jailable (`enhanced_class_c_in_gap`). -/
theorem graded_offense_pays_state_fee (g : Grade) (c : Case) (h : c.offense = .graded g)
    (hc : convicted c = true) (hp : c.pedestrianOrParking = false)
    (he : g = .classC → c.jailByEnhancement = false) : 0 < stateFee c := by
  simp only [stateFee, a1, a2, a3, Case.isNonjailable, hc, h, hp]
  cases g <;> simp_all [Offense.isFelony, Offense.isClassAorB, Offense.isNonjailable,
    Grade.isFelony, Grade.rank]

/-- **A repeat Class C conviction that carries jail falls in the gap** (on the
choice at `Case.isNonjailable`): e.g. public intoxication with the three priors of
§ 12.43(c) shown. No subdivision of § 133.102(a) or §§ 134.101–134.103 reaches
it, and `total` returns 0. -/
theorem enhanced_class_c_in_gap :
    let c : Case := { offense := .graded .classC, jailByEnhancement := true }
    convicted c = true ∧ a1 c = false ∧ a2 c = false ∧ a3 c = false ∧
      l101a c = false ∧ l102a c = false ∧ l103a c = false ∧ total c = 0 := by decide

/-- Deferred adjudication alone is a "conviction" for both fees (§§ 133.101(2),
134.002(b)(2)): a Class A defendant placed on deferred adjudication, with no
judgment, owes $147 + $123. -/
theorem deferred_adjudication_owes :
    total { offense := .graded .classA, judgmentOrSentence := false,
            supervisionOrDeferral := true } = 270_00 := by decide

/-- Without any of the events in § 133.101, nothing is owed. -/
theorem no_conviction_no_fee (c : Case) (h : convicted c = false) : total c = 0 := by
  simp [total, stateFee, localFee, a1, a2, a3, l101a, l102a, l103a, h]

/-- Totals by band, both fees together: felony $290, Class A or B $270,
nonjailable $76. -/
theorem totals :
    total { offense := .graded .third } = 290_00 ∧
    total { offense := .graded .capital } = 290_00 ∧
    total { offense := .graded .classB } = 270_00 ∧
    total { offense := .graded .classC } = 76_00 ∧
    total { offense := .unclassifiedMisdemeanor false } = 76_00 := by decide

/-- **The pedestrian and parking exception is state-only.** § 133.102(a)(3)
excludes "an offense relating to a pedestrian or the parking of a motor
vehicle"; § 134.103(a) has no such words. A Class C parking conviction owes no
state fee but the $14 local fee. -/
theorem pedestrian_parking_pays_local_only :
    let c : Case := { offense := .graded .classC, pedestrianOrParking := true }
    stateFee c = 0 ∧ localFee c = 14_00 := by decide

/-- The local fee alone is not ordered by seriousness: a Class B misdemeanor
pays $123 under § 134.102, a felony $105 under § 134.101. -/
theorem local_fee_not_monotone :
    localFee { offense := .graded .third } < localFee { offense := .graded .classB } := by
  decide

/-- The two fees together are: with the same pedestrian or parking facts, a
more serious graded offense never owes less in total. -/
theorem total_monotone (g h : Grade) (hle : g ≤ h) (p : Bool) :
    total { offense := .graded g, pedestrianOrParking := p } ≤
      total { offense := .graded h, pedestrianOrParking := p } := by
  have hr : g.rank ≤ h.rank := hle
  cases g <;> cases h <;> cases p <;> simp [Grade.rank] at hr <;> decide

/-! ### Older offenses -/

/-- The 2020 version is today's `stateFee`. -/
theorem stateFeeIn_v2020 (c : Case) : stateFeeIn .v2020 c = stateFee c := rfl

/-- **In a district or county court, a conviction since 2020 takes today's
amount whatever the offense date** (§ 51.608). -/
theorem conviction_since_2020_takes_current (court : TrialCourt) (convictedOn : Day) (c : Case)
    (hc : court.reachedBy51608 = true) (hd : date 2020 1 1 ≤ convictedOn) :
    stateFeeOn court convictedOn c = some (stateFee c) ∧
      localFeeOn court convictedOn c = localFee c := by
  have h13 : date 2013 6 14 ≤ convictedOn :=
    Nat.le_trans (show (date 2013 6 14).n ≤ (date 2020 1 1).n by decide) hd
  have hl : amountLawDay court convictedOn c = convictedOn := by
    simp [amountLawDay, hc, h13]
  simp [stateFeeOn, localFeeOn, hl, versionOn, hd, stateFeeIn_v2020]

/-- A justice or municipal court stays with the offense date: § 51.608 does not
name it. -/
theorem justice_and_municipal_use_offense_date (court : TrialCourt) (convictedOn : Day)
    (c : Case) (hc : court.reachedBy51608 = false) :
    amountLawDay court convictedOn c = offenseDay c := by
  simp [amountLawDay, hc]

/-! ### Which rule divides the money -/

/-- The three date ranges of § 133.102(c)–(d) meet exactly: January 1, 2004
and January 1, 2020 each start a new rule, and the day before stays in the old. -/
theorem state_regime_boundaries :
    stateRegime { offense := .graded .third, committed := 2003_12_31 } = .historicalData ∧
    stateRegime { offense := .graded .third, committed := 2004_01_01 } = .percentages2019 ∧
    stateRegime { offense := .graded .third, committed := 2019_12_31 } = .percentages2019 ∧
    stateRegime { offense := .graded .third, committed := 2020_01_01 } = .currentPercentages := by
  decide

/-- **State and local fees are divided differently for 2004–2019 offenses.**
§ 133.102(d) uses the 2019 percentages for them; § 134.052(b) uses historical
data for every offense before 2020. -/
theorem old_offense_regimes_differ (c : Case) (h₁ : 2004_01_01 ≤ c.committed)
    (h₂ : c.committed < 2020_01_01) :
    stateRegime c = .percentages2019 ∧ localRegime c = .historicalData := by
  have h₀ : ¬ c.committed < 2004_01_01 := by omega
  simp [stateRegime, localRegime, h₀, h₂]

/-! ### The percentages

A general fact first: when floors add up to 100 percent and the whole amount is
allocated, every account gets exactly its floor. -/

/-- Pointwise `≤` gives `≤` of sums. -/
theorem sum_map_le {α} (l : List α) (r g : α → Nat) (h : ∀ x ∈ l, r x ≤ g x) :
    (l.map r).sum ≤ (l.map g).sum := by
  induction l with
  | nil => simp
  | cons x xs ih =>
    simp only [List.map_cons, List.sum_cons]
    have := h x (by simp)
    have := ih (fun y hy => h y (by simp [hy]))
    omega

/-- Pointwise `≤` with sums the other way round forces pointwise `=`. -/
theorem eq_of_sum_le {α} (l : List α) (r g : α → Nat) (h : ∀ x ∈ l, r x ≤ g x)
    (hs : (l.map g).sum ≤ (l.map r).sum) : ∀ x ∈ l, r x = g x := by
  induction l with
  | nil => simp
  | cons x xs ih =>
    intro y hy
    have hx := h x (by simp)
    have hrest := sum_map_le xs r g (fun y hy => h y (by simp [hy]))
    simp only [List.map_cons, List.sum_cons] at hs
    have ih' := ih (fun y hy => h y (by simp [hy])) (by omega)
    simp only [List.mem_cons] at hy
    rcases hy with rfl | hy
    · omega
    · exact ih' y hy

/-- A common factor comes out of a sum. -/
theorem sum_map_mul {α} (l : List α) (p : α → Nat) (T : Nat) :
    (l.map (fun x => p x * T)).sum = (l.map p).sum * T := by
  induction l with
  | nil => simp
  | cons x xs ih => simp [List.sum_cons, ih, Nat.add_mul]

/-- **Floors that sum to 100 percent fix every share.** If each account gets at
least its percentage of `T` ("may not receive less than") and the shares add to
`T` (the whole amount "received" is allocated to the listed accounts), each
share is exactly its percentage. So in exact arithmetic the floors fix every
share. In whole cents the hypotheses usually cannot all hold
(`e_whole_cents_need_10000`); only a rounding residue of fewer than one cent
per listed account is then left (`e_residue_lt_19`), and the text does not say
whether the "to the extent practicable, utilizing historical data" standard or
something else assigns it. -/
theorem floors_fix {α} (l : List α) (p a : α → Nat) (T : Nat)
    (hp : (l.map p).sum = 1_000_000) (hfloor : ∀ x ∈ l, p x * T ≤ a x * 1_000_000)
    (htot : (l.map a).sum = T) : ∀ x ∈ l, a x * 1_000_000 = p x * T := by
  have h := eq_of_sum_le l (fun x => p x * T) (fun x => a x * 1_000_000) hfloor (by
    rw [sum_map_mul, sum_map_mul, hp, htot]; exact Nat.le_of_eq (Nat.mul_comm _ _))
  intro x hx
  exact (h x hx).symm

/-- A share that is exactly `p` ten-thousandths of a percent of `T`, with `p`
sharing no factor with 1,000,000, forces `T` to be a multiple of 1,000,000. -/
theorem dvd_of_share {s p T : Nat} (hc : Nat.Coprime 1_000_000 p)
    (h : s * 1_000_000 = p * T) : 1_000_000 ∣ T :=
  Nat.Coprime.dvd_of_dvd_mul_left hc ⟨s, by rw [← h, Nat.mul_comm]⟩

/-- § 133.102(e): the nineteen percentages sum to exactly 100 percent. -/
theorem e_sums_to_100 : (StateFund.all.map e).sum = 1_000_000 := by decide

/-- § 134.101(b): the six percentages sum to exactly 100 percent. -/
theorem b101_sums_to_100 : (FelonyFund.all.map b101).sum = 1_000_000 := by decide

/-- § 134.102(b): the eight percentages sum to exactly 100 percent. -/
theorem b102_sums_to_100 : (MisdFund.all.map b102).sum = 1_000_000 := by decide

/-- § 134.103(b): the four percentages sum to exactly 100 percent. -/
theorem b103_sums_to_100 : (NJItem.all.map b103).sum = 1_000_000 := by decide

/-- **The text is silent on rounding, and exact compliance needs it.** If the
comptroller allocates `T` cents in whole cents, every account gets at least its
§ 133.102(e) percentage, and the whole is allocated, then `T` is a multiple of
$10,000. The crime stoppers share (0.2427 percent) is a whole number of cents
only then. This reads the floor as absolute. The floor stands in the same
sentence as "to the extent practicable", and a reading that lets those words
qualify the floor too would settle the rounding point; the text does not say
which reading is right. `T` is the aggregate "court costs received", not one
fee: the allocation is of receipts, not fee by fee. -/
theorem e_whole_cents_need_10000 (a : StateFund → Cents) (T : Cents)
    (hfloor : ∀ f ∈ StateFund.all, e f * T ≤ a f * 1_000_000)
    (htot : (StateFund.all.map a).sum = T) : 1_000_000 ∣ T := by
  exact dvd_of_share (by decide)
    (floors_fix StateFund.all e a T e_sums_to_100 hfloor htot .crimeStoppers (by decide))

/-- The same for each local list: 38.0953, 32.5203 and 35.7143 percent are
whole cents of `T` only when `T` is a multiple of $10,000. -/
theorem local_whole_cents_need_10000 (T : Cents) :
    (∀ a : FelonyFund → Cents, (∀ f ∈ FelonyFund.all, b101 f * T ≤ a f * 1_000_000) →
      (FelonyFund.all.map a).sum = T → 1_000_000 ∣ T) ∧
    (∀ a : MisdFund → Cents, (∀ f ∈ MisdFund.all, b102 f * T ≤ a f * 1_000_000) →
      (MisdFund.all.map a).sum = T → 1_000_000 ∣ T) ∧
    (∀ a : NJItem → Cents, (∀ f ∈ NJItem.all, b103 f * T ≤ a f * 1_000_000) →
      (NJItem.all.map a).sum = T → 1_000_000 ∣ T) := by
  refine ⟨fun a hf ht => ?_, fun a hf ht => ?_, fun a hf ht => ?_⟩
  · exact dvd_of_share (by decide) (floors_fix _ b101 a T b101_sums_to_100 hf ht .clerk (by decide))
  · exact dvd_of_share (by decide) (floors_fix _ b102 a T b102_sums_to_100 hf ht .clerk (by decide))
  · exact dvd_of_share (by decide)
      (floors_fix _ b103 a T b103_sums_to_100 hf ht .youthDiversion (by decide))

/-- An illustration, not a per-fee requirement: § 134.103(b) allocates the
aggregate "court costs received", but if those receipts were $14 (one
nonjailable-misdemeanor fee), they could not be divided in whole cents so that
each item gets its minimum read as absolute: 35.7143 percent of $14 is
$5.000002. -/
theorem fourteen_dollars_cannot_be_split :
    ¬ ∃ a : NJItem → Cents, (∀ f ∈ NJItem.all, b103 f * 14_00 ≤ a f * 1_000_000) ∧
      (NJItem.all.map a).sum = 14_00 := by
  rintro ⟨a, hf, ht⟩
  exact absurd ((local_whole_cents_need_10000 14_00).2.2 a hf ht) (by decide)

/-- A total of $10,000 can be divided exactly: the floors are met, the whole is
allocated, so `floors_fix` is not vacuous. -/
theorem ten_thousand_divides_exactly :
    ∃ a : NJItem → Cents, (∀ f ∈ NJItem.all, b103 f * 10_000_00 ≤ a f * 1_000_000) ∧
      (NJItem.all.map a).sum = 10_000_00 :=
  ⟨fun i => b103 i, by decide⟩

/-- Rounded-down shares and their remainders add back to the whole. -/
theorem sum_div_mod {α} (l : List α) (p : α → Nat) (T M : Nat) :
    (l.map (fun x => p x * T / M)).sum * M + (l.map (fun x => p x * T % M)).sum =
      (l.map p).sum * T := by
  induction l with
  | nil => simp
  | cons x xs ih =>
    simp only [List.map_cons, List.sum_cons, Nat.add_mul]
    have h := Nat.div_add_mod (p x * T) M
    rw [Nat.mul_comm M] at h
    omega

/-- Each remainder is below `M`, so together they fall short of `length * M`
by at least `length`. -/
theorem sum_mod_le {α} (l : List α) (p : α → Nat) (T M : Nat) (hM : 0 < M) :
    (l.map (fun x => p x * T % M)).sum + l.length ≤ l.length * M := by
  induction l with
  | nil => simp
  | cons x xs ih =>
    simp only [List.map_cons, List.sum_cons, List.length_cons, Nat.succ_mul]
    have := Nat.mod_lt (p x * T) hM
    omega

/-- **The rounding residue is under one cent per account.** Give each of the
nineteen § 133.102(e) accounts its percentage of `T` rounded down to a whole
cent: the shares never exceed `T`, and fewer than 19 cents are left over. Who
gets those cents is what the text leaves open (see `floors_fix`). -/
theorem e_residue_lt_19 (T : Cents) :
    (StateFund.all.map (fun f => e f * T / 1_000_000)).sum ≤ T ∧
      T < (StateFund.all.map (fun f => e f * T / 1_000_000)).sum + 19 := by
  have h1 := sum_div_mod StateFund.all e T 1_000_000
  have h2 := sum_mod_le StateFund.all e T 1_000_000 (by decide)
  have hl : StateFund.all.length = 19 := rfl
  rw [e_sums_to_100] at h1
  rw [hl] at h2
  generalize (StateFund.all.map (fun f => e f * T / 1_000_000)).sum = s at *
  generalize (StateFund.all.map (fun f => e f * T % 1_000_000)).sum = r at *
  have h1n : @Eq Nat (s * 1000000 + r) (1000000 * T) := h1
  have h2n : @LE.le Nat _ (r + 19) (19 * 1000000) := h2
  show @LE.le Nat _ s T ∧ @LT.lt Nat _ T (s + 19)
  clear h1 h2
  omega

/-- **The "as appropriate" routing neither loses nor double-counts money.** For
every modelled court, the minimum shares of all actual funds add to exactly 100
percent, even where items (1) and (3) of § 134.103(b) both land in the
"consolidated municipal court building security and technology fund". -/
theorem nj_routing_preserves_total (ct : LocalCourt) :
    (NJFund.all.map (njShare ct)).sum = 1_000_000 := by
  cases ct with
  | justice => decide
  | municipal b => cases b <;> decide

/-- Example: a city with a consolidated fund puts 35 + 28.5714 = 63.5714
percent there; a city without one splits it 35 / 28.5714. -/
example :
    njShare (.municipal true) .consolidated = 635_714 ∧
    njShare (.municipal false) .municipalSecurity = 350_000 ∧
    njShare (.municipal false) .municipalTechnology = 285_714 := by decide

/-! ### Worked cases -/

-- § 133.102(f): of $1,000 credited to the TCOLE account, $333 is for
-- administration and $667 for continuing education (thousandths of a cent).
example : f1 1_000_00 = 333_00_000 ∧ f2 1_000_00 = 667_00_000 := by decide
-- A felony fee's minimum to the crime victims account: 24.6704% of $185 = $45.64024.
example : e .crimeVictims * 185_00 = 4_564_024_000 := by decide
-- Public intoxication: $76 on a first conviction; with § 12.43(c) shown the
-- conviction carries jail and no band reaches it.
example : total { offense := .graded .classC } = 76_00 ∧
    total { offense := .graded .classC, jailByEnhancement := true } = 0 := by decide
-- Deferred disposition of a speeding ticket (Class C): $62 state, $14 local.
example : total { offense := .graded .classC, judgmentOrSentence := false,
                  dispositionDeferred := true } = 76_00 := by decide
-- A 2010 offense: state money by the 2019 percentages, local by historical data.
example : stateRegime { offense := .graded .classA, committed := 2010_06_15 } = .percentages2019 ∧
    localRegime { offense := .graded .classA, committed := 2010_06_15 } = .historicalData := by
  decide
-- A felony committed July 8, 2019, district court, convicted October 20, 2022
-- (Bradshaw's dates): $185 state and, on the assumption above, $105 local.
example : stateFeeOn .district (date 2022 10 20)
    { offense := .graded .first, committed := 2019_07_08 } = some 185_00 := by decide
example : totalOn .district (date 2022 10 20)
    { offense := .graded .first, committed := 2019_07_08 } = some 290_00 := by decide
-- The same offense with a conviction in 2019: the former $133, no Chapter 134 fee.
example : totalOn .district (date 2019 12 31)
    { offense := .graded .first, committed := 2019_07_08 } = some 133_00 := by decide
-- A Class C offense of 2019 tried in justice court in 2022: $40, not $62.
example : totalOn .justice (date 2022 10 20)
    { offense := .graded .classC, committed := 2019_07_08 } = some 40_00 := by decide
-- The same committed on January 1, 2020: $62 and $14.
example : totalOn .justice (date 2022 10 20)
    { offense := .graded .classC, committed := 2020_01_01 } = some 76_00 := by decide
-- A 2002 offense in municipal court is older than § 133.102.
example : stateFeeOn .municipal (date 2003 5 1)
    { offense := .graded .classC, committed := 2002_06_15 } = none := by decide

namespace CaseLaw

/-- `localFeeOn`, `totalOn`, `conviction_since_2020_takes_current`. -/
def localFeeOldOffense : OpenQuestion where
  sections := [(.LG, "134.101"), (.LG, "134.102"), (.LG, "134.103"), (.GV, "51.608")]
  question := "Does Government Code § 51.608 make a defendant convicted in a district or county \
    court on or after January 1, 2020, of an offense committed before that date, pay the local \
    consolidated fee of Chapter 134, a cost that did not exist when the offense was committed?"
  assumed := "Yes: Chapter 134 is law in effect on the date of conviction (`localFeeOn`). \
    Bradshaw v. State (Tex. Crim. App. 2024) decides the point for the state fee of § 133.102 \
    only, and reports an earlier court of appeals decision (Hayes v. State, Tyler 2021) applying \
    the local fee only to offenses committed on or after January 1, 2020."

/-- `Offense.isNonjailable`, and so `a3`, `l103a`, `stateFee`, `localFee`, `totals`.
Repeat convictions that carry jail are the separate question `enhancedClassC`. -/
def whatIsNonjailable : OpenQuestion where
  sections := [(.LG, "133.102"), (.LG, "134.103"), (.PE, "12.23")]
  question := "Which offenses are a \"nonjailable misdemeanor offense\" under § 133.102(a)(3) \
    and § 134.103(a): every Class C misdemeanor, every misdemeanor (classified or not) for \
    which jail is not a possible punishment, and every criminal violation of a municipal \
    ordinance?"
  assumed := "Yes: a Class C misdemeanor (fine only, Penal Code § 12.23) and an unclassified \
    misdemeanor not punishable by jail are nonjailable, and ordinance violations are taken \
    to be one of these (`Offense.isNonjailable`)."

/-- `Case.isNonjailable`, `enhanced_class_c_in_gap`. -/
def enhancedClassC : OpenQuestion where
  sections := [(.LG, "133.102"), (.LG, "134.103"), (.PE, "12.43"), (.AL, "106.041"),
    (.AL, "106.071")]
  question := "Is a conviction of an offense designated Class C that a repeat provision makes \
    punishable by confinement in jail (Penal Code § 12.43(c), Alcoholic Beverage Code \
    §§ 106.041(c), 106.071(c)) still a conviction of a \"nonjailable misdemeanor offense\" under \
    § 133.102(a)(3) and § 134.103(a), and if not, which fee, if any, is owed?"
  assumed := "It is not nonjailable, and not \"a Class A or Class B misdemeanor\" either, so \
    `stateFee` and `localFee` return 0 (`Case.isNonjailable`)."

/-- `stateFee`, `localFee` and `total` on the offenses of `fee_bands_have_a_gap`. -/
def gapOffenseFee : OpenQuestion where
  sections := [(.LG, "133.102"), (.LG, "134.102"), (.PE, "12.41"), (.HS, "751.011")]
  question := "Does a person convicted of a jailable misdemeanor that no statute designates \
    Class A or B (e.g. Health and Safety Code § 751.011(b)) owe a consolidated fee under \
    § 133.102(a) or §§ 134.101–134.103, for example by treating it as Class B under Penal \
    Code § 12.41(2) despite that section's \"for purposes of this subchapter\" limit?"
  assumed := "No: no subdivision applies and `stateFee` and `localFee` return 0."

/-- `NJItem.dest`, `njShare` and the example after `nj_routing_preserves_total`. -/
def njAsAppropriate : OpenQuestion where
  sections := [(.LG, "134.103"), (.LG, "134.051")]
  question := "Where § 134.103(b)(1) and (3) name alternative funds \"as appropriate\", which \
    fund receives the share: in a justice court the county funds; in a city that keeps a \
    consolidated municipal court building security and technology fund, that fund for both \
    items; otherwise the separate municipal funds?"
  assumed := "Exactly that routing (`NJItem.dest`)."

/-- `e_whole_cents_need_10000`, `local_whole_cents_need_10000`, `fourteen_dollars_cannot_be_split`. -/
def floorsAbsolute : OpenQuestion where
  sections := [(.LG, "133.102"), (.LG, "134.101"), (.LG, "134.102"), (.LG, "134.103")]
  question := "Are the minimum percentages of § 133.102(e) and §§ 134.101(b)–134.103(b) \
    (\"may not receive less than\") absolute, or does \"to the extent practicable\" in the \
    same sentence also qualify them, so that whole-cent rounding below a floor is allowed?"
  assumed := "Absolute, as read in `e_whole_cents_need_10000` and its relatives; the \
    alternative reading is noted, and no definition assigns the rounding residue."

theorem whatIsNonjailable_settled : Settled whatIsNonjailable := sorry
theorem enhancedClassC_settled : Settled enhancedClassC := sorry
theorem gapOffenseFee_settled : Settled gapOffenseFee := sorry
theorem njAsAppropriate_settled : Settled njAsAppropriate := sorry
theorem floorsAbsolute_settled : Settled floorsAbsolute := sorry
theorem localFeeOldOffense_settled : Settled localFeeOldOffense := sorry

end CaseLaw

end TxLaw.Rules.LG.ConsolidatedCourtCosts
