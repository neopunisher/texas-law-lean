# Neely v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 18 October 1978 (docket number not in the text held)
- CourtListener cluster: 2443849
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 37.09)

## Facts (from the opinion)

On 10 January 1976 Neely borrowed Gloria Alex's car, saying he would return it
in a couple of hours. She told him two days later that she needed it; she next
saw it three months later, damaged and with different plates. He was indicted
for and convicted of unauthorized use of a motor vehicle (§ 31.07), five years.
He argued that the evidence could not support that conviction because he took
the car with consent, so he could only be convicted of theft (§ 31.03).

## What the court held

Affirmed. Operating a vehicle is one way of appropriating it, so unauthorized
use can be proved by the same or less than all the facts needed for theft and is
a lesser included offense of theft (art. 37.09). Facts that would sustain theft
therefore sustain the conviction for unauthorized use.

> "it is a lesser included offense of theft"

Result checked: unauthorized use of a motor vehicle is included in theft of the
same car, and not the reverse (theft has the additional element of intent to
deprive).

## Formalization notes

- The offense records are read from the statutes as the opinion quotes them.
  Theft of the car: appropriate it (exercise control), without effective
  consent, the property a motor vehicle, with intent to deprive. Unauthorized
  use: operate it, without effective consent, intentionally or knowingly.
- Intent to deprive is entered as an element as well as the reason theft's
  mental state is `intentional`; unauthorized use is `knowing`.
- "Operate" is entered with the same words as theft's "exercise control". This
  is the one step of law in the record: art. 37.09(1) compares facts, and
  `JuryChargeAndPunishment.Offense` matches them as written, so the block does
  not itself decide that operating a car is a way of exercising control over it
  (§ 31.01(5)(B), which the court applied). What the block tests is the
  comparison once that is granted: every fact of the lesser is among the
  greater's, and the lesser's mental state is no higher.
- Whether the evidence proved consent was lacking is not modelled.
- The offense date is 10 January 1976; art. 37.09 is the text effective
  1 January 1974.
