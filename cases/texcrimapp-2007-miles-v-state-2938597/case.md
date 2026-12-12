# Miles v. State

- Court: Court of Criminal Appeals of Texas
- Date: 17 October 2007, Nos. PD-1019-06 and PD-1047-06
- CourtListener cluster: 2938597

## Facts

At 1:45 a.m. in Houston, Miles's Corvette hit a car that hit a waiting limousine.
Those there thought him drunk (slurred speech, unsteady balance, alcohol on his
breath). He drove off before police came, running a red light. Joseph Moore, a tow
truck driver, and others followed him for public safety. Miles drove over a curb,
crossed a parking lot at speed, nearly sideswiped a car, went the wrong way down a
one-way street and into oncoming traffic on Westheimer. Moore followed, at one
point going the wrong way himself with his overhead lights on. Moore and others
cornered him in a bar parking lot; Moore reached in for the keys and Miles put a
handgun to his head. Police arrived minutes later. Miles was charged with DWI and
unlawfully carrying a weapon.

## What the court held

A private person may arrest for a misdemeanor in his view if the conduct poses a
threat of continuing violence or harm: "Thus, Mr. Moore was legally authorized to
make a citizen's arrest of appellant under Article 14.01(a)." Moore's traffic
violations did not bring art. 38.23 into play, on the rule that a private person
can do what a police officer standing in his shoes can legitimately do. Affirmed.

## Results checked

1. Art. 14.01(a) authorized Moore, a private person, to arrest for DWI.
2. Appellant's contention that Moore had no authority to arrest was rejected.
3. Art. 38.23 did not exclude the evidence although Moore broke traffic laws.
   **Fails** under the block.

## Finding: the block of art. 38.23 lacks the rule of this case

`CR.StatementsAndSuppression.violation` says a private person's evidence is
illegally obtained when `brokeStatute` holds ("Getting it was itself an offense or
broke a statute that governs how such evidence is got"). Moore drove the wrong way
on a one-way street to make the arrest, so the fact is true and the block answers
`excluded`. The Court of Criminal Appeals held the opposite: a private person may
break the traffic laws an officer in his place could break while pursuing. The
words of art. 38.23(a) ("by an officer or other person in violation of any
provisions of the Constitution or laws of the State of Texas") read literally
would reach the violation; the court read them by their history and purpose. The
block follows courts where they have read the words, so this is a gap in the
block and the claim is left failing, not marked disputed.

## Formalization notes

- `peaceOfficer := false`; `offense := .classB` (DWI).
- `perceived := .theOffense`: Moore saw Miles drive. That Miles was intoxicated
  rested on Moore's probable cause, which the trial court found and the court
  accepted; no block computes probable cause.
- `violence := false`, `endangersOthers := true` (the wrong way into oncoming
  traffic), `stillGoingOn := true` (he was still driving when followed). These are
  what the result of claim 1 depends on: for a private person and a class B
  offense the block needs danger and continuing danger.
- `getter := .privatePerson`, `act := .arrest`. `brokeStatute := true` from the
  traffic offense Moore committed. Setting it false would only restate the court's
  holding, so it is not done.
- The date of the arrest is not in the opinion; 1 January 2006 is a stand-in (the
  court of appeals decided the case in 2006, so the arrest was earlier). No result
  here depends on the day.
- Claims 1 and 2 are made dated by asserting the arrest is after 28 August 1967,
  the start of the text the block has.

Not legal advice.

## Marked disputed (December 2026)

Claim 3 is now `#disputed`. Art. 38.23(a) says "by an officer or other person in
violation of any provisions of the Constitution or laws of the State of Texas".
A wrong-way drive breaks a law of Texas, and the words except nothing for a
private person in pursuit. The court reached its result from the history and
purpose of the article, so the block is not changed to follow it.
