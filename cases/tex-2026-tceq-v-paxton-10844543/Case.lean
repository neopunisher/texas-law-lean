import TxLaw.Cases.Harness
import TxLaw.Rules.GV.PublicInformationDeadlines
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.GV.PublicInformationDeadlines

/-! The facts of `cases/tex-2026-tceq-v-paxton-10844543/case.md`, formalized. -/

namespace Cases.C10844543

/-- The block's day numbers have `n % 7 = 0` on a Monday; Core's count is two
days off that, hence the `+ 2`. -/
def d2019 (m d : Nat) : Nat := day 2019 m d + 2

#date "the request was received and the decision was asked for (July 2019)" (date 2019 7 1)

def july1 : Nat := d2019 7 1
def july2 : Nat := d2019 7 2
def july4 : Nat := d2019 7 4
def july5 : Nat := d2019 7 5
def july16 : Nat := d2019 7 16
def july17 : Nat := d2019 7 17
def july18 : Nat := d2019 7 18

/-- Weekends and Independence Day are not business days; Friday 5 July is. -/
def fifthOpen : Calendar := closing weekdays july4
/-- The same with 5 July, when TCEQ was closed, also not a business day. -/
def fifthClosed : Calendar := closing fifthOpen july5

/-- TCEQ's letter to the Office of the Attorney General: deposited in the
interagency mail on 17 July, received on 18 July. -/
def letter : Sending :=
  { delivered := some july18, interagencyMail := true, interagencyDeposit := some july17 }

/-- The same letter with no evidence of the day of deposit: only its arrival counts. -/
def arrivalOnly : Sending := { delivered := some july18 }

/-- Sierra Club's request, received by hand (email) on 1 July. -/
def request : Arrival := { actual := july1 }

/-- Timely under § 552.301(b) read with § 552.308, the clock running from `start`. -/
def onTime (biz : Calendar) (start : Nat) (s : Sending) : Bool :=
  S308.timely (fun x => S301.b biz start x) s

#rules letter request

example : july1 % 7 = 0 ∧ july5 % 7 = 4 := by decide

#claim "OAG's count (from 1 July, 5 July a business day) puts the tenth business day on 16 July" :
  nthAfter fifthOpen july1 10 = some july16

#claim "Clock restarted on 2 July: if 5 July was a business day, the deadline was 17 July" :
  nthAfter fifthOpen july2 10 = some july17

#claim "Letter timely: deposited in the interagency mail on 17 July, within the period from 2 July" :
  onTime fifthOpen july2 letter = true

#rejected "Court of appeals: TCEQ's request for a decision was untimely" :
  onTime fifthOpen july2 letter = false

#claim "Received 18 July alone would not have been timely with 5 July a business day" :
  S301.b fifthOpen july2 july18 = false

-- Footnote 2: each of TCEQ's three points is worth one day; it needs two.
#claim "Restart (2 July) plus mailbox (17 July) suffices" :
  onTime fifthOpen july2 letter = true

#claim "Restart (2 July) plus 5 July closed suffices, counting receipt on 18 July" :
  onTime fifthClosed july2 arrivalOnly = true

#claim "5 July closed plus mailbox (17 July) suffices, counting from 1 July" :
  onTime fifthClosed july1 letter = true

#claim "Restart alone does not suffice" : onTime fifthOpen july2 arrivalOnly = false
#claim "5 July closed alone does not suffice" : onTime fifthClosed july1 arrivalOnly = false
#claim "Mailbox alone does not suffice" : onTime fifthOpen july1 letter = false

#claim "With all three, TCEQ sent its letter one day early (deadline 18 July, deposit 17 July)" :
  nthAfter fifthClosed july2 10 = some july18

end Cases.C10844543
