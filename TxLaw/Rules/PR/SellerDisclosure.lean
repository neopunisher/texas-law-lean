import TxLaw.Rules.Core

/-!
# Property Code § 5.008: the seller's disclosure of property condition

From the official text, current through 2025 (last amended by Acts 2023, 88th
Leg., R.S., ch. 390).

**What turns on the words.** (f) lets a purchaser who signed without the notice
terminate "within seven days after receiving the notice". It names no right for
a purchaser who never receives it (`CaseLaw.beforeReceipt`).

**Modelled.** (a) who must give the notice, (c) what need not be disclosed, (d)
unknown answers, (e) the eleven excluded transfers, and (f) delivery and
termination.

**Not modelled.** The items of the form in (b), and whether a substitute is
"substantially similar"; liability for a false answer; fraud. A reading aid, not
legal advice.
-/

namespace TxLaw.Rules.PR.SellerDisclosure

/-- The transfers (e) excludes. -/
inductive Transfer where
  /-- An ordinary sale. -/
  | ordinary
  /-- "pursuant to a court order or foreclosure sale". (1) -/
  | courtOrderOrForeclosure
  /-- "by a trustee in bankruptcy". (2) -/
  | bankruptcyTrustee
  /-- "to a mortgagee by a mortgagor", or to a deed of trust beneficiary. (3) -/
  | toMortgagee
  /-- By a mortgagee who acquired at foreclosure or by deed in lieu. (4) -/
  | byMortgageeAfterAcquiring
  /-- "by a fiduciary in the course of the administration of" an estate,
  guardianship, conservatorship or trust. (5) -/
  | byFiduciary
  /-- "from one co-owner to one or more other co-owners". (6) -/
  | betweenCoOwners
  /-- "to a spouse or to a person or persons in the lineal line of
  consanguinity". (7) -/
  | toSpouseOrLineal
  /-- "between spouses resulting from a decree" of dissolution or separation. (8) -/
  | divorceSettlement
  /-- "to or from any governmental entity". (9) -/
  | governmental
  /-- "a new residence" never before occupied. (10) -/
  | newResidence
  deriving DecidableEq, Repr

structure Property where
  /-- "located in this state". (a) -/
  inTexas : Bool := true
  residential : Bool := true
  dwellingUnits : Nat := 1
  /-- Value of the dwelling and of the whole property, for (e)(11). -/
  dwellingValue : Cents
  propertyValue : Cents
  deriving DecidableEq, Repr

/-- (e)(11): "the value of any dwelling does not exceed five percent of the value
of the property". -/
def smallDwelling (p : Property) : Bool := decide (p.dwellingValue * 100 ≤ p.propertyValue * 5)

/-- (a) with (e): must this seller give the notice? (a): "residential real
property comprising not more than one dwelling unit". -/
def required (p : Property) (t : Transfer) : Bool :=
  p.inTexas && p.residential && p.dwellingUnits ≤ 1 && t == .ordinary && !smallDwelling p

/-- A matter a buyer might ask about. (c) -/
inductive Matter where
  /-- "a death by natural causes, suicide, or accident unrelated to the condition
  of the property". -/
  | deathUnrelatedToCondition
  /-- A death the property's condition had to do with. -/
  | deathFromCondition
  /-- Whether a previous occupant has or had AIDS, an HIV related illness or HIV
  infection. -/
  | occupantHiv
  | other
  deriving DecidableEq, Repr

/-- (c): "shall have no duty to make a disclosure". `false` here means (c)
removes the duty; `true` means (c) does not. -/
def notExcusedByC : Matter → Bool
  | .deathUnrelatedToCondition | .occupantHiv => false
  | .deathFromCondition | .other => true

inductive Answer where
  | yes | no | unknown
  deriving DecidableEq, Repr

/-- How the form in (b) asks a question. -/
inductive Question where
  /-- Items 1 and 2, which offer "Unknown". -/
  | offersUnknown
  /-- The "Are you (Seller) aware of" items: "write No (N) if you are not aware". -/
  | asksAwareness
  deriving DecidableEq, Repr

/-- (b) and (d): the answer is "to the best of seller's belief and knowledge".
Where the form offers it, an unknown fact is shown as unknown, "and by that act
is in compliance"; an awareness question is answered "No" by a seller who is not
aware. `belief` is what the seller believes on signing; `none` when the seller
does not know. -/
def answerComplies (q : Question) (belief : Option Bool) (given_ : Answer) : Bool :=
  match q, belief with
  | _, some true => given_ == .yes
  | .offersUnknown, some false => given_ == .no
  | .offersUnknown, none => given_ == .unknown
  | .asksAwareness, _ => given_ == .no

/-- The dates (f) turns on. -/
structure Delivery where
  /-- "the effective date of an executory contract binding the purchaser". -/
  contract : Day
  /-- The day the purchaser receives the notice; `none` if never. -/
  received : Option Day
  /-- The day the sale closed, after which the contract is no longer "executory". -/
  closed : Option Day := none
  deriving DecidableEq, Repr

/-- (f), first sentence: delivered "on or before the effective date". -/
def timely (d : Delivery) : Bool := d.received.any fun r => decide (r ≤ d.contract)

/-- The last day to terminate, seven days after receipt, rolled past a weekend
or legal holiday (Gov't Code § 311.014(b), by Prop. Code § 1.002). -/
def lastDay (holiday : Holidays) (received : Day) : Day :=
  (received.plus 7).rollPast fun x => isWeekend x || holiday x

/-- (f), second sentence: may the purchaser terminate "for any reason" on day
`on`? **A choice:** "within seven days after receiving" is read as a last day
only, so a termination before the notice arrives is in time; see
`CaseLaw.beforeReceipt`. -/
def mayTerminate (p : Property) (t : Transfer) (d : Delivery) (on : Day)
    (holiday : Holidays := noHolidays) : Bool :=
  required p t && !timely d && decide (d.contract ≤ on) &&
    d.closed.all (fun c => decide (on < c)) &&
    match d.received with
    | some r => decide (on ≤ lastDay holiday r)
    | none => true

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) := [(.PR, "5.008"), (.PR, "1.002"), (.GV, "311.014")]

#guard citesExist cites

/-- **A timely notice leaves no right under (f).** -/
theorem timely_no_termination (p : Property) (t : Transfer) (d : Delivery) (on : Day)
    (h : timely d = true) : mayTerminate p t d on = false := by
  simp [mayTerminate, h]

/-- **None of the excluded transfers needs the notice.** -/
theorem excluded_transfer_needs_none (p : Property) (t : Transfer) (h : t ≠ .ordinary) :
    required p t = false := by
  simp [required, h]

private def house : Property := { dwellingValue := 200_000_00, propertyValue := 250_000_00 }

example : required house .ordinary = true := by decide
example : required house .byFiduciary = false := by decide
example : required { house with dwellingUnits := 2 } .ordinary = false := by decide
/-- A $20,000 cabin on $1,000,000 of land. -/
example : required { dwellingValue := 20_000_00, propertyValue := 1_000_000_00 } .ordinary
    = false := by decide
/-- Signed 1 June 2026, notice on Friday 5 June: seven days later is Friday the
12th. -/
example : mayTerminate house .ordinary
    { contract := date 2026 6 1, received := some (date 2026 6 5) } (date 2026 6 12) = true := by
  decide
example : mayTerminate house .ordinary
    { contract := date 2026 6 1, received := some (date 2026 6 5) } (date 2026 6 13) = false := by
  decide
/-- Notice on Saturday 6 June: the seventh day is a Saturday, so Monday the 15th. -/
example : lastDay noHolidays (date 2026 6 6) = date 2026 6 15 := by decide
example : answerComplies .offersUnknown none .unknown = true ∧
    answerComplies .offersUnknown (some true) .unknown = false := by decide
/-- Not knowing of termites, the seller writes "No". -/
example : answerComplies .asksAwareness none .no = true := by decide
/-- After closing there is nothing left to terminate. -/
example : mayTerminate house .ordinary
    { contract := date 2026 6 1, received := none, closed := some (date 2026 7 1) }
    (date 2026 7 2) = false := by decide

namespace CaseLaw

/-- `mayTerminate` before the notice arrives. -/
def beforeReceipt : OpenQuestion where
  sections := [(.PR, "5.008")]
  question := "§ 5.008(f) lets a purchaser who contracted without the notice terminate 'within \
    seven days after receiving the notice'. May the purchaser terminate before receiving it, \
    including when the seller never delivers one?"
  assumed := "Yes: the words set a last day, not a first (`mayTerminate`). The case law has not \
    been searched for this block."

theorem beforeReceipt_settled : Settled beforeReceipt := sorry

end CaseLaw

end TxLaw.Rules.PR.SellerDisclosure
