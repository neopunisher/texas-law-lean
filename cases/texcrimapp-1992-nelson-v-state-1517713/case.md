# Nelson v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 70711
- Decided: 25 November 1992 (848 S.W.2d 126)
- CourtListener cluster: 1517713
- Blocks: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 14.01),
  `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.23)

## Facts (from the opinion)

Officer Janke saw Nelson drive a motorcycle on a public street with a faded
licence plate. When Nelson returned about fifteen minutes later Janke saw that
the plate had expired, asked for identification, saw a small bag he took for
cocaine in Nelson's wallet, and arrested him. Fingerprints taken after the
arrest matched prints in a murder victim's apartment, and Nelson gave two
written statements. About a week earlier Janke had been told that a murder
suspect resembling Nelson had been seen nearby. The killing was on 25 August
1987.

## What the court held

The warrantless arrest was lawful (art. 14.01(b)); a claim that the stop was a
pretext failed because there was an actual violation. The statements were not
the fruit of an illegal arrest.

> "he had probable cause to arrest appellant."

Results checked:

1. Art. 14.01 authorized the arrest.
2. The statements are not excluded under art. 38.23.

## Formalization notes

- The arrest date is not given; it was after 25 August 1987. 1 September 1987
  stands in. There was no warrant, so art. 38.23(b) does not matter.
- The expired registration is an offense the officer saw (`perceived :=
  .theOffense`, `offenseInView`, `sawTrafficViolation`). Its grade is entered as
  Class C.
- The officer's suspicion about the murder (pretext) has no field: the block
  does not ask about subjective motive, which matches *Garcia v. State*.
- Not checked: the separate holding that statements to a psychiatrist, a
  psychologist and a dormitory supervisor at a youth facility in 1984 were
  admissible; it turns on whether they were agents of the State, which is the
  block's input (`Listener`).
- The art. 14.01 claim is reported *stale* because other articles in that block
  have since been amended.
- Not legal advice.
