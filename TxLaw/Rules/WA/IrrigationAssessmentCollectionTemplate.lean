import TxLaw.Rules.Core

/-!
# Water Code §§ 51.306–51.313 and their twins in chs. 55 and 58: collecting an irrigation assessment

Three kinds of district — water control and improvement districts (ch. 51),
water improvement districts (ch. 55) and irrigation districts (ch. 58) — carry
the same words, section for section, on how the per-acre assessment of
§ 51.305(a) / § 55.354(a) / § 58.305(a) is noticed, paid and collected:

| what                          | ch. 51  | ch. 55  | ch. 58  |
|-------------------------------|---------|---------|---------|
| notice                        | 51.306  | 55.355  | 58.306  |
| installments, harvest         | 51.307  | 55.356  | 58.307  |
| lien on crops                 | 51.309  | 55.359  | 58.309  |
| delinquent list               | 51.310  | 55.360  | 58.310  |
| interest, penalty, fees       | 51.313  | 55.363  | 58.313  |

Written from the official text as downloaded (current through 2025). Definitions
are named after the ch. 51 subdivision; the ch. 55 and ch. 58 sections read the
same except for the section they cross-refer to. Days are counted under Gov't
Code § 311.014(a) (first day excluded, last day included), which § 311.002(1)
applies to the Water Code. Money is in cents; rates in basis points.

What is modelled: the notice deadlines (§ 51.306(b)–(c)); acceleration on an
early harvest (§ 51.307(b)); 15% a year interest from the due date, delinquency
on "the first day of the month following", the penalty of "up to 15 percent",
and the 15% collection or attorney's fee on "the unpaid assessment, penalty, and
interest" (§ 51.313); the items the crop lien secures (§ 51.309(a)).

What the text leaves open, stated rather than settled quietly:
* interest is "15 percent a year" with no word on simple or compound interest,
  day-count or rounding (a choice in `S313.aInterest`);
* "up to 15 percent" says nothing of a rate set above 15% (a choice in
  `S313.aPenalty`);
* § 51.313(a)'s "not paid by the first day" could include or exclude that day;
  § 51.310, in the same subchapter and amended by the same 1997 act, says the
  assessment "become[s] delinquent on the first day", and the file reads the two
  together (a choice in `S313.aDelinquent`; the readings differ on that one day
  only, `by_readings_differ_only_on_first_day`);
* the fee's base includes interest, which keeps running; the text does not say on
  what day the base is measured (`fee_base_day_matters`);
* § 51.309(a)'s lien names the assessment, interest and fees, not the penalty;
  both readings are defined and compared (`lien_penalty_readings_differ`).

A consequence recorded, not an ambiguity: after an early harvest the assessment
"becomes due at once", so a payment that meets § 51.307(b)'s 10-day deadline can
still be past the first of the next month and draw the § 51.313(a) penalty
(`timely_harvest_payment_can_be_delinquent`).

Not modelled: who must pay and how the board sets the assessment (§ 51.305,
§ 55.354(d)); the place of public posting (§ 51.306(a)); what "special
assessments" in § 51.306(c) are (no section printed here defines them); the
weekend and holiday extension of § 311.014(b); collection by the tax
assessor-collector (§ 51.308), notes and contracts (§ 51.302) that keep a person
off the delinquent list, discontinuing water (§ 51.311), venue (§ 51.312);
§ 55.359(b)'s waiver of the lien, which ch. 51 and ch. 58 lack; partial payments.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.WA.IrrigationAssessmentCollectionTemplate

/-! ## 1. Types -/

/-- The three chapters that carry this text. -/
inductive Chapter where
  | ch51 | ch55 | ch58
  deriving DecidableEq, Repr

/-- A calendar date (proleptic Gregorian). -/
structure Date where
  year : Nat
  month : Nat
  day : Nat
  deriving DecidableEq, Repr

def isLeap (y : Nat) : Bool := (y % 4 == 0 && y % 100 != 0) || y % 400 == 0

def daysInMonth (y m : Nat) : Nat :=
  match m with
  | 2 => if isLeap y then 29 else 28
  | 4 | 6 | 9 | 11 => 30
  | _ => 31

/-- A real date. -/
def Date.valid (d : Date) : Bool :=
  1 ≤ d.year && 1 ≤ d.month && d.month ≤ 12 && 1 ≤ d.day && d.day ≤ daysInMonth d.year d.month

/-- Day number: days since 1 March of year 0. Used to count "days" under § 311.014(a). -/
def Date.num (d : Date) : Nat :=
  let y := if d.month ≤ 2 then d.year - 1 else d.year
  let yoe := y % 400
  let mp := (d.month + 9) % 12
  let doy := (153 * mp + 2) / 5 + d.day - 1
  (y / 400) * 146097 + yoe * 365 + yoe / 4 - yoe / 100 + doy

/-- The date with a given day number (inverse of `Date.num`; checked below by `#guard`). -/
def ofNum (z : Nat) : Date :=
  let era := z / 146097
  let doe := z % 146097
  let yoe := (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365
  let doy := doe - (365 * yoe + yoe / 4 - yoe / 100)
  let mp := (5 * doy + 2) / 153
  let m := if mp < 10 then mp + 3 else mp - 9
  let y := yoe + era * 400
  { year := if m ≤ 2 then y + 1 else y, month := m, day := doy - (153 * mp + 2) / 5 + 1 }

def Date.addDays (d : Date) (n : Nat) : Date := ofNum (d.num + n)

/-- Calendar order as one number (for valid dates: month ≤ 12, day ≤ 31). -/
def Date.key (d : Date) : Nat := d.year * 416 + d.month * 32 + d.day

/-- The numbers each chapter's text sets. Rates in basis points (1500 = 15%). -/
structure Params where
  /-- "not later than the fifth day before the date on which the assessment is due" -/
  noticeDaysBefore : Nat
  /-- "within 10 days after the assessment is levied" (special assessments) -/
  specialNoticeDays : Nat
  /-- "within 10 days after the crop is harvested" -/
  harvestPayDays : Nat
  /-- "interest ... at the rate of 15 percent a year" -/
  interestBp : Nat
  /-- "a penalty of up to 15 percent" -/
  penaltyCapBp : Nat
  /-- "an additional amount of 15 percent" -/
  feeBp : Nat
  deriving DecidableEq, Repr

/-- One unpaid assessment (or installment). -/
structure Assessment where
  /-- Imposed under § 51.305(a) / § 55.354(a) / § 58.305(a): the per-acre
  assessment on irrigable land. § 51.313(a) reaches only these. -/
  underA : Bool := true
  /-- The unpaid amount, in cents. -/
  amount : Cents
  /-- "the date payment is due" (§ 51.313(a)); fixed by the board (§ 51.307(a)). -/
  due : Date
  /-- The penalty rate the district applies, in basis points. § 51.313(a): "up to 15 percent". -/
  penaltyBp : Nat := 1500
  /-- § 51.313(b): "suit is filed to foreclose a lien on crops". -/
  suitToForecloseCropLien : Bool := false
  /-- § 51.313(b): "a delinquent assessment is collected by an attorney before or after suit". -/
  collectedByAttorney : Bool := false
  deriving DecidableEq, Repr

/-- One installment fixed by the board (§ 51.307(a)). -/
structure Installment where
  due : Date
  amount : Cents
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- The numbers of ch. 51, from §§ 51.306(b)–(c), 51.307(b), 51.313(a)–(b). -/
def ch51 : Params :=
  { noticeDaysBefore := 5, specialNoticeDays := 10, harvestPayDays := 10,
    interestBp := 1500, penaltyCapBp := 1500, feeBp := 1500 }

/-- The numbers of ch. 55, from §§ 55.355(b)–(c), 55.356(b), 55.363(a)–(b). -/
def ch55 : Params :=
  { noticeDaysBefore := 5, specialNoticeDays := 10, harvestPayDays := 10,
    interestBp := 1500, penaltyCapBp := 1500, feeBp := 1500 }

/-- The numbers of ch. 58, from §§ 58.306(b)–(c), 58.307(b), 58.313(a)–(b). -/
def ch58 : Params :=
  { noticeDaysBefore := 5, specialNoticeDays := 10, harvestPayDays := 10,
    interestBp := 1500, penaltyCapBp := 1500, feeBp := 1500 }

def params : Chapter → Params
  | .ch51 => ch51 | .ch55 => ch55 | .ch58 => ch58

namespace S306

/-- § 51.306(b): "Not later than the fifth day before the date on which the
assessment is due, notice shall be mailed to each landowner". -/
def b (p : Params) (mailed due : Date) : Bool := mailed.num + p.noticeDaysBefore ≤ due.num

/-- § 51.306(c): "Notice of special assessments shall be given within 10 days
after the assessment is levied." **A choice:** notice on the day of the levy is
in time; the 10th day after is the last day (§ 311.014(a)). -/
def c (p : Params) (levied noticed : Date) : Bool :=
  levied.num ≤ noticed.num && noticed.num ≤ levied.num + p.specialNoticeDays

/-- The last day to mail under (b). -/
def bLastDay (p : Params) (due : Date) : Date := ofNum (due.num - p.noticeDaysBefore)

end S306

namespace S307

/-- § 51.307(b), trigger: "a crop for which water was furnished by the district
is harvested before the due date of any installment payment". `waterFurnished`
is the first condition (the district furnished water for this crop). -/
def bTriggered (waterFurnished : Bool) (harvest : Date) (unpaid : List Installment) : Bool :=
  waterFurnished && unpaid.any fun i => harvest.num < i.due.num

/-- § 51.307(b): "the entire unpaid assessment becomes due at once". -/
def bEntireUnpaid (unpaid : List Installment) : Nat :=
  unpaid.foldl (fun s i => s + i.amount) 0

/-- § 51.307(b): "shall be paid within 10 days after the crop is harvested and
before the crop is removed from the county". **A choice:** payment on the day
of removal counts as before it (day-granularity cannot order events within a day). -/
def bTimely (p : Params) (harvest paid : Date) (removed : Option Date) : Bool :=
  paid.num ≤ harvest.num + p.harvestPayDays &&
    match removed with
    | none => true
    | some r => paid.num ≤ r.num

end S307

/-- "the first day of the month following" a date. -/
def firstOfNextMonth (d : Date) : Date :=
  if d.month = 12 then ⟨d.year + 1, 1, 1⟩ else ⟨d.year, d.month + 1, 1⟩

namespace S313

/-- § 51.313(a): "Assessments not paid by the first day of the month following
the date payment is due are delinquent." **A choice:** "by" is read as "before",
so the assessment is delinquent on the first day itself. This is the reading
under which § 51.313(a) agrees with § 51.310 ("shall become delinquent on the
first day"), a section of the same subchapter amended by the same act (Acts 1997,
ch. 789); reading sections together favours it. -/
def aDelinquent (due asOf : Date) : Bool := (firstOfNextMonth due).num ≤ asOf.num

/-- The other reading of "by" in § 51.313(a), for contrast only: paying on the
first day itself is in time, so delinquency starts the day after. -/
def aDelinquentInclusive (due asOf : Date) : Bool := (firstOfNextMonth due).num < asOf.num

/-- § 51.313(a): "shall bear interest from the date payment is due at the rate of
15 percent a year". **A choice:** simple interest on the unpaid assessment only,
for whole days elapsed, over a 365-day year, rounded down to the cent. The
text says none of these. -/
def aInterest (p : Params) (amount days : Nat) : Nat :=
  amount * p.interestBp * days / (10000 * 365)

/-- § 51.313(a): "a penalty of up to 15 percent of the amount of the past-due
assessment shall be added", once delinquent. The rate is the district's
(`penaltyBp`). **A choice:** a rate above 15% is not authorized, and the text
does not say what follows from one; it is read down to 15% here. Rounded down. -/
def aPenalty (p : Params) (amount bp : Nat) (delinquent : Bool) : Nat :=
  if delinquent then amount * min bp p.penaltyCapBp / 10000 else 0

/-- § 51.313(b), trigger: "If suit is filed to foreclose a lien on crops or if a
delinquent assessment is collected by an attorney before or after suit". -/
def bApplies (suit attorney delinquent : Bool) : Bool := suit || (attorney && delinquent)

/-- § 51.313(b): "an additional amount of 15 percent on the unpaid assessment,
penalty, and interest". Rounded down. -/
def bFee (p : Params) (base : Nat) (applies : Bool) : Nat :=
  if applies then base * p.feeBp / 10000 else 0

end S313

namespace S310

/-- § 51.310: assessments "not paid when due shall become delinquent on the first
day of the month following the date payment is due". -/
def delinquent (due asOf : Date) : Bool := (firstOfNextMonth due).num ≤ asOf.num

end S310

/-- The § 51.313 stack, as arithmetic: assessment, interest, penalty, then the
fee on all three. -/
def stack (p : Params) (amount bp days : Nat) (delinquent feeOn : Bool) : Nat :=
  let base := amount + S313.aInterest p amount days + S313.aPenalty p amount bp delinquent
  base + S313.bFee p base feeOn

/-- What is owed on `asOf` if nothing has been paid. **A choice** (see
`fee_base_day_matters`): the fee's base is measured on the same day. A charge
not imposed under § 51.305(a) (e.g. a water-use charge under § 51.305(c)) is
outside § 51.313 and is left at its face amount here; other law may add to it. -/
def owed (c : Chapter) (a : Assessment) (asOf : Date) : Nat :=
  let del := S313.aDelinquent a.due asOf
  if a.underA then
    stack (params c) a.amount a.penaltyBp (asOf.num - a.due.num) del
      (S313.bApplies a.suitToForecloseCropLien a.collectedByAttorney del)
  else a.amount

/-- The other reading of § 51.313(b): the fee's base is fixed on the day suit is filed. -/
def owedFeeFixedAtSuit (c : Chapter) (a : Assessment) (suit asOf : Date) : Nat :=
  let p := params c
  let delS := S313.aDelinquent a.due suit
  let del := S313.aDelinquent a.due asOf
  a.amount + S313.aInterest p a.amount (asOf.num - a.due.num) + S313.aPenalty p a.amount a.penaltyBp del
    + S313.bFee p (a.amount + S313.aInterest p a.amount (suit.num - a.due.num)
        + S313.aPenalty p a.amount a.penaltyBp delS) true

/-- § 51.309(a): the crop lien secures "an assessment ..., interest, and
collection or attorney's fees". **A choice** (one of two readings, compared in
`lien_penalty_readings_differ`): the penalty is outside the listed items, since
the list does not name it. The fee keeps its § 51.313(b) base, which includes the
penalty, because the list names the fee as such. -/
def lienPenaltyOut (c : Chapter) (a : Assessment) (asOf : Date) : Nat :=
  let p := params c
  let del := S313.aDelinquent a.due asOf
  let i := S313.aInterest p a.amount (asOf.num - a.due.num)
  let base := a.amount + i + S313.aPenalty p a.amount a.penaltyBp del
  a.amount + i + S313.bFee p base (S313.bApplies a.suitToForecloseCropLien a.collectedByAttorney del)

/-- The other reading of § 51.309(a): a penalty "added to the amount due"
(§ 51.313(a)) becomes part of the "assessment" the lien secures, so the lien
covers everything § 51.313 makes owing. -/
def lienPenaltyIn (c : Chapter) (a : Assessment) (asOf : Date) : Nat := owed c a asOf

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.WA, "51.305"), (.WA, "51.306"), (.WA, "51.307"), (.WA, "51.309"), (.WA, "51.310"),
   (.WA, "51.312"), (.WA, "51.313"), (.WA, "51.302"), (.WA, "51.308"), (.WA, "51.311"),
   (.WA, "55.354"), (.WA, "55.355"), (.WA, "55.356"), (.WA, "55.359"), (.WA, "55.360"),
   (.WA, "55.363"),
   (.WA, "58.305"), (.WA, "58.306"), (.WA, "58.307"), (.WA, "58.309"), (.WA, "58.310"),
   (.WA, "58.313"),
   (.GV, "311.002"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

-- Executable check: `ofNum` inverts `Date.num`, and gives valid dates, over 2024–2031.
#guard (List.range 2922).all fun i =>
  let z := Date.num ⟨2024, 1, 1⟩ + i
  (ofNum z).num == z && (ofNum z).valid

/-- Transcription check, not a result about the law: the numbers copied into
`ch51`, `ch55`, `ch58` are equal. That the three texts match word for word (but
for cross-references) was checked by reading them, not by Lean. -/
theorem chapters_agree : ch51 = ch55 ∧ ch55 = ch58 := by decide +kernel

/-- Transcription check: hence the model gives the same amount owed in every
chapter. -/
theorem owed_same_in_every_chapter (c c' : Chapter) (a : Assessment) (d : Date) :
    owed c a d = owed c' a d := by
  cases c <;> cases c' <;> rfl

theorem interest_mono (p : Params) (amount : Nat) {d d' : Nat} (h : d ≤ d') :
    S313.aInterest p amount d ≤ S313.aInterest p amount d' :=
  Nat.div_le_div_right (Nat.mul_le_mul_left _ h)

theorem fee_mono (p : Params) {b b' : Nat} {f f' : Bool} (h : b ≤ b') (hf : f = true → f' = true) :
    S313.bFee p b f ≤ S313.bFee p b' f' := by
  cases f <;> cases f' <;> simp_all [S313.bFee]
  exact Nat.div_le_div_right (Nat.mul_le_mul_right _ h)

/-- More days, or delinquency, or the fee, never lower the total. -/
theorem stack_mono (p : Params) (amount bp : Nat) {d d' : Nat} {del del' f f' : Bool}
    (hd : d ≤ d') (hdel : del = true → del' = true) (hf : f = true → f' = true) :
    stack p amount bp d del f ≤ stack p amount bp d' del' f' := by
  have hi := interest_mono p amount hd
  have hp : S313.aPenalty p amount bp del ≤ S313.aPenalty p amount bp del' := by
    cases del <;> cases del' <;> simp_all [S313.aPenalty]
  have hb : amount + S313.aInterest p amount d + S313.aPenalty p amount bp del
      ≤ amount + S313.aInterest p amount d' + S313.aPenalty p amount bp del' := by omega
  have := fee_mono p hb hf
  simp only [stack]
  omega

/-- Waiting never lowers what is owed: the amount on a later day is at least the
amount on an earlier day, in every chapter. -/
theorem owed_mono (c : Chapter) (a : Assessment) {d d' : Date} (h : d.num ≤ d'.num) :
    owed c a d ≤ owed c a d' := by
  have hdel : S313.aDelinquent a.due d = true → S313.aDelinquent a.due d' = true := by
    simp only [S313.aDelinquent, decide_eq_true_eq]; omega
  have hf : S313.bApplies a.suitToForecloseCropLien a.collectedByAttorney (S313.aDelinquent a.due d) = true →
      S313.bApplies a.suitToForecloseCropLien a.collectedByAttorney (S313.aDelinquent a.due d') = true := by
    cases h1 : S313.aDelinquent a.due d <;> cases h2 : S313.aDelinquent a.due d' <;> simp_all [S313.bApplies]
  simp only [owed]
  split
  · exact stack_mono _ _ _ (by omega) hdel hf
  · exact Nat.le_refl _

/-- **The stacked maximum.** Within a year of the due date the total of
assessment, interest, the full 15% penalty and the 15% fee on all three is at
most 149.5% of the assessment (1.15 × (1 + 0.15 + 0.15)), whatever rate the
district picks. For a rate above 15% this rests on the choice in
`S313.aPenalty` to read such a rate down to 15%. -/
theorem one_year_cap (c : Chapter) (amount bp days : Nat) (del f : Bool) (h : days ≤ 365) :
    stack (params c) amount bp days del f * 1000 ≤ amount * 1495 := by
  have hc : params c = ch51 := by cases c <;> rfl
  rw [hc]
  have hi : S313.aInterest ch51 amount days ≤ amount * 15 / 100 := by
    refine Nat.le_trans (interest_mono ch51 amount h) ?_
    simp only [S313.aInterest, ch51]
    omega
  have hp : S313.aPenalty ch51 amount bp del ≤ amount * 15 / 100 := by
    cases del
    · simp [S313.aPenalty]
    · simp only [S313.aPenalty, ch51, ↓reduceIte]
      refine Nat.le_trans (Nat.div_le_div_right (Nat.mul_le_mul_left amount (Nat.min_le_right bp 1500))) ?_
      omega
  simp only [stack]
  generalize S313.aInterest ch51 amount days = I at *
  generalize S313.aPenalty ch51 amount bp del = P at *
  cases f <;> simp [S313.bFee, ch51] <;> omega

/-- The cap is reached: $1,000 a full year late, with the full penalty and the
fee, is $1,495. -/
theorem one_year_cap_reached :
    stack ch51 1_000_00 1500 365 true true = 1_495_00 := by decide +kernel

/-- The fee is charged on the penalty too: on that $1,000, the fee is $195, not
the $172.50 it would be on assessment and interest alone. -/
theorem fee_reaches_penalty :
    S313.bFee ch51 (1_000_00 + S313.aInterest ch51 1_000_00 365
        + S313.aPenalty ch51 1_000_00 1500 true) true = 195_00 ∧
    S313.bFee ch51 (1_000_00 + S313.aInterest ch51 1_000_00 365) true = 172_50 := by decide +kernel

theorem daysInMonth_le (y m : Nat) : daysInMonth y m ≤ 31 := by
  unfold daysInMonth; split <;> (try split) <;> omega

/-- The delinquency date comes after the due date (valid dates). -/
theorem delinquency_after_due (d : Date) (hd : d.valid = true) :
    d.key < (firstOfNextMonth d).key := by
  have := daysInMonth_le d.year d.month
  simp [Date.valid] at hd
  unfold firstOfNextMonth Date.key
  split <;> simp <;> omega

/-- **The delinquency date is monotone in the due date**: a later due date never
gives an earlier "first day of the month following". -/
theorem delinquency_date_monotone (d e : Date) (hd : d.valid = true) (he : e.valid = true)
    (h : d.key ≤ e.key) : (firstOfNextMonth d).key ≤ (firstOfNextMonth e).key := by
  have h1 := daysInMonth_le d.year d.month
  have h2 := daysInMonth_le e.year e.month
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at hd he
  obtain ⟨⟨⟨⟨_, hd1⟩, hd2⟩, hd3⟩, hd4⟩ := hd
  obtain ⟨⟨⟨⟨_, he1⟩, he2⟩, he3⟩, he4⟩ := he
  obtain ⟨dy, dm, dd⟩ := d
  obtain ⟨ey, em, ed⟩ := e
  simp only [Date.key] at h hd1 hd2 hd3 hd4 he1 he2 he3 he4 h1 h2 ⊢
  have lex : dy < ey ∨ (dy = ey ∧ dm ≤ em) := by omega
  clear h
  unfold firstOfNextMonth
  by_cases hm : dm = 12 <;> by_cases hn : em = 12 <;> simp only [hm, hn, ↓reduceIte] <;>
    omega

/-- The grace before delinquency depends on where in the month the due date
falls: one day for a due date of January 31, thirty-one for January 1. -/
theorem grace_varies :
    (firstOfNextMonth ⟨2025, 1, 31⟩).num - (Date.num ⟨2025, 1, 31⟩) = 1 ∧
    (firstOfNextMonth ⟨2025, 1, 1⟩).num - (Date.num ⟨2025, 1, 1⟩) = 31 := by decide +kernel

/-- Interest runs before the penalty: paid on January 20 an assessment due
January 10 carries interest but no penalty and no fee. $10,000: 10 days at 15%
is $41.09. -/
theorem interest_without_penalty :
    owed .ch51 { amount := 10_000_00, due := ⟨2025, 1, 10⟩, collectedByAttorney := true }
      ⟨2025, 1, 20⟩ = 10_041_09 := by decide +kernel

/-- **An ambiguity in "by", which § 51.310 resolves.** The two readings of
§ 51.313(a)'s "not paid by the first day" disagree on exactly one day: the first
of the month following the due date. On every other day they give the same
answer, so the choice in `S313.aDelinquent` (agreeing with § 51.310) moves the
penalty by at most one day. -/
theorem by_readings_differ_only_on_first_day (due d : Date) :
    S313.aDelinquent due d ≠ S313.aDelinquentInclusive due d ↔
      d.num = (firstOfNextMonth due).num := by
  simp only [S313.aDelinquent, S313.aDelinquentInclusive, ne_eq, decide_eq_decide]
  omega

/-- The witness: due January 10, on February 1 the chosen reading (and
§ 51.310) says delinquent; the inclusive reading of "by" would not. -/
example : S313.aDelinquent ⟨2025, 1, 10⟩ ⟨2025, 2, 1⟩ = true ∧
    S310.delinquent ⟨2025, 1, 10⟩ ⟨2025, 2, 1⟩ = true ∧
    S313.aDelinquentInclusive ⟨2025, 1, 10⟩ ⟨2025, 2, 1⟩ = false := by decide +kernel

/-- **A payment on time under § 51.307(b) can still draw the penalty.** A crop the
district watered is harvested January 25; the next installment was due June 1.
"The entire unpaid assessment becomes due at once", so January 25 is "the date
payment is due" for § 51.313(a). Payment on February 3 meets § 51.307(b)'s
10-day deadline, but February 1 has passed, so the $500 is delinquent and owes
the 15% penalty ($75) and 9 days' interest ($1.84). -/
theorem timely_harvest_payment_can_be_delinquent :
    let harvest : Date := ⟨2025, 1, 25⟩
    let paid : Date := ⟨2025, 2, 3⟩
    S307.bTriggered true harvest [⟨⟨2025, 6, 1⟩, 500_00⟩] = true ∧
    S307.bTimely ch51 harvest paid none = true ∧
    S313.aDelinquent harvest paid = true ∧
    owed .ch51 { amount := 500_00, due := harvest } paid = 576_84 := by decide +kernel

/-- **On what day is the fee's base measured?** § 51.313(b) adds 15% "on the
unpaid assessment, penalty, and interest", and interest keeps running. $1,000 due
January 15, 2025, suit filed March 1, 2025, paid March 1, 2026: measuring the
base on the day of payment and on the day of suit give different totals. -/
theorem fee_base_day_matters :
    let a : Assessment := { amount := 1_000_00, due := ⟨2025, 1, 15⟩, suitToForecloseCropLien := true }
    owed .ch51 a ⟨2026, 3, 1⟩ = 1_516_26 ∧
    owedFeeFixedAtSuit .ch51 a ⟨2025, 3, 1⟩ ⟨2026, 3, 1⟩ = 1_493_76 := by decide +kernel

/-- **Two readings of the lien, and where they part.** § 51.309(a) secures the
assessment, interest and fees; § 51.313(a) adds a penalty "to the amount due".
Whether that penalty is part of the secured "assessment" is not said. The two
readings agree on every day before delinquency (no penalty yet), so the question
only arises once an assessment is delinquent. -/
theorem lien_readings_agree_before_delinquency (c : Chapter) (a : Assessment) (d : Date)
    (hA : a.underA = true) (h : S313.aDelinquent a.due d = false) :
    lienPenaltyOut c a d = lienPenaltyIn c a d := by
  simp only [lienPenaltyOut, lienPenaltyIn, owed, stack, hA, h, S313.aPenalty, ↓reduceIte,
    Bool.false_eq_true, Nat.add_zero]

/-- After delinquency they differ, by the penalty: $1,000 due January 15, on
March 1 under suit, the penalty-out reading secures $150 less than the
penalty-in reading. This is recorded, not called a defect. -/
theorem lien_penalty_readings_differ :
    let a : Assessment := { amount := 1_000_00, due := ⟨2025, 1, 15⟩, suitToForecloseCropLien := true }
    lienPenaltyIn .ch51 a ⟨2025, 3, 1⟩ - lienPenaltyOut .ch51 a ⟨2025, 3, 1⟩ = 150_00 := by
  decide +kernel

/-! ### Worked cases -/

-- Notice for an assessment due March 1 must be mailed by February 24 in 2025
-- and by February 25 in the leap year 2024.
example : S306.bLastDay ch51 ⟨2025, 3, 1⟩ = ⟨2025, 2, 24⟩ := by decide +kernel
example : S306.bLastDay ch51 ⟨2024, 3, 1⟩ = ⟨2024, 2, 25⟩ := by decide +kernel
example : S306.b ch51 ⟨2025, 2, 24⟩ ⟨2025, 3, 1⟩ = true := by decide +kernel
example : S306.b ch51 ⟨2025, 2, 25⟩ ⟨2025, 3, 1⟩ = false := by decide +kernel
-- Special assessment levied June 1: notice June 11 is in time, June 12 is not.
example : S306.c ch51 ⟨2025, 6, 1⟩ ⟨2025, 6, 11⟩ = true := by decide +kernel
example : S306.c ch51 ⟨2025, 6, 1⟩ ⟨2025, 6, 12⟩ = false := by decide +kernel
-- Harvest July 20 before installments due September 1 and December 1: the whole
-- $900 is due; payment July 30 is in time, July 31 is not, nor July 28 if the
-- crop left the county July 27.
example : S307.bTriggered true ⟨2025, 7, 20⟩ [⟨⟨2025, 9, 1⟩, 400_00⟩, ⟨⟨2025, 12, 1⟩, 500_00⟩] = true := by decide +kernel
-- The same harvest of a crop the district did not water: no acceleration.
example : S307.bTriggered false ⟨2025, 7, 20⟩ [⟨⟨2025, 9, 1⟩, 400_00⟩] = false := by decide +kernel
example : S307.bEntireUnpaid [⟨⟨2025, 9, 1⟩, 400_00⟩, ⟨⟨2025, 12, 1⟩, 500_00⟩] = 900_00 := by decide +kernel
example : S307.bTimely ch51 ⟨2025, 7, 20⟩ ⟨2025, 7, 30⟩ none = true := by decide +kernel
example : S307.bTimely ch51 ⟨2025, 7, 20⟩ ⟨2025, 7, 31⟩ none = false := by decide +kernel
example : S307.bTimely ch51 ⟨2025, 7, 20⟩ ⟨2025, 7, 28⟩ (some ⟨2025, 7, 27⟩) = false := by decide +kernel
-- Harvest after every installment's due date: no acceleration.
example : S307.bTriggered true ⟨2025, 12, 5⟩ [⟨⟨2025, 12, 1⟩, 500_00⟩] = false := by decide +kernel
-- Due December 10: delinquent if not paid by January 1 of the next year.
example : firstOfNextMonth ⟨2025, 12, 10⟩ = ⟨2026, 1, 1⟩ := by decide +kernel
-- $2,000 due April 15, collected by an attorney, paid October 12 (180 days):
-- interest $147.94, penalty (10% rate) $200, fee 15% of $2,347.94 = $352.19.
example :
    owed .ch58
      { amount := 2_000_00, due := ⟨2025, 4, 15⟩, penaltyBp := 1000, collectedByAttorney := true }
      ⟨2025, 10, 12⟩ = 2_700_13 := by decide +kernel

namespace CaseLaw

/-- `S313.aDelinquent`, `owed`, `lienPenaltyOut` and the delinquency theorems
(`by_readings_differ_only_on_first_day`, `timely_harvest_payment_can_be_delinquent`). -/
def notPaidByFirstDay : OpenQuestion where
  sections := [(.WA, "51.313"), (.WA, "51.310"), (.WA, "55.363"), (.WA, "58.313")]
  question := "Under § 51.313(a), is an assessment paid on the first day of the month \
    following the due date paid \"by\" that day, or is it already delinquent on that day?"
  assumed := "Delinquent on the first day itself, agreeing with § 51.310 \
    (`S313.aDelinquent`; the other reading is `S313.aDelinquentInclusive`)."

/-- `S313.aInterest`, `stack`, `owed` and every worked amount that includes interest. -/
def interestMethod : OpenQuestion where
  sections := [(.WA, "51.313"), (.WA, "55.363"), (.WA, "58.313")]
  question := "§ 51.313(a)'s interest \"at the rate of 15 percent a year\": simple or \
    compound, on what base (the assessment alone, or also the penalty), on what day-count, \
    and how rounded?"
  assumed := "Simple interest on the unpaid assessment only, whole days over a 365-day \
    year, rounded down to the cent (`S313.aInterest`)."

/-- `S313.aPenalty`; `one_year_cap` for rates above 15%. -/
def penaltyAboveCap : OpenQuestion where
  sections := [(.WA, "51.313"), (.WA, "55.363"), (.WA, "58.313")]
  question := "If a district sets the § 51.313(a) penalty above the \"up to 15 percent\" \
    the text allows, is the penalty void, or collectible up to 15 percent?"
  assumed := "Collectible up to 15 percent: the rate is read down to the cap (`S313.aPenalty`)."

/-- `owed` (and `lienPenaltyIn`); compared with `owedFeeFixedAtSuit` in `fee_base_day_matters`. -/
def feeBaseDay : OpenQuestion where
  sections := [(.WA, "51.313"), (.WA, "55.363"), (.WA, "58.313")]
  question := "The § 51.313(b) fee is 15 percent \"on the unpaid assessment, penalty, and \
    interest\", and interest keeps running: is that base measured on the day suit is filed \
    (or the attorney takes the claim), or on the day of payment or judgment?"
  assumed := "On the same day as the amount owed is measured (`owed`); the suit-day \
    reading is `owedFeeFixedAtSuit`."

/-- `lienPenaltyOut`; compared in `lien_penalty_readings_differ`. -/
def lienCoversPenalty : OpenQuestion where
  sections := [(.WA, "51.309"), (.WA, "51.313"), (.WA, "55.359"), (.WA, "58.309")]
  question := "Does the § 51.309(a) crop lien, which secures \"an assessment ..., interest, \
    and collection or attorney's fees\", also secure the § 51.313(a) penalty \
    \"added to the amount due\"?"
  assumed := "No: the penalty is outside the listed items, while the fee keeps its \
    § 51.313(b) base including the penalty (`lienPenaltyOut`; the other reading is \
    `lienPenaltyIn`)."

/-- `S306.c` and its worked cases. -/
def specialNoticeSameDay : OpenQuestion where
  sections := [(.WA, "51.306"), (.WA, "55.355"), (.WA, "58.306"), (.GV, "311.014")]
  question := "Is notice of a special assessment given on the day of the levy itself \
    given \"within 10 days after the assessment is levied\" under § 51.306(c)?"
  assumed := "Yes: any day from the levy through the 10th day after counts (`S306.c`)."

/-- `S307.bTimely` and its worked cases. -/
def paidOnRemovalDay : OpenQuestion where
  sections := [(.WA, "51.307"), (.WA, "55.356"), (.WA, "58.307")]
  question := "Under § 51.307(b), is payment made on the same day the crop is removed \
    from the county made \"before the crop is removed\"?"
  assumed := "Yes: a payment on the day of removal counts as before it (`S307.bTimely`)."

theorem notPaidByFirstDay_settled : Settled notPaidByFirstDay := sorry
theorem interestMethod_settled : Settled interestMethod := sorry
theorem penaltyAboveCap_settled : Settled penaltyAboveCap := sorry
theorem feeBaseDay_settled : Settled feeBaseDay := sorry
theorem lienCoversPenalty_settled : Settled lienCoversPenalty := sorry
theorem specialNoticeSameDay_settled : Settled specialNoticeSameDay := sorry
theorem paidOnRemovalDay_settled : Settled paidOnRemovalDay := sorry

end CaseLaw

end TxLaw.Rules.WA.IrrigationAssessmentCollectionTemplate
