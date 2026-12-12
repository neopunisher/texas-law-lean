# Pittman v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 24 July 1968 (rehearing later)
- CourtListener cluster: 2400522
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16)

## Facts (from the opinion)

Capital murder trial in which the State sought death. 42 veniremen were excused
after stating conscientious scruples against the death penalty. 38 of them also
clearly stated they could never vote to impose it in any case. Three (Reynolds,
Wilson, Holt) gave answers that were less than unambiguous on that point. A
juror, Buckey, had no such scruples but said he could never vote for death for a
teenager and was prejudiced against the law that allowed it. Appellant, arrested
on 23 September 1966, was 18 at the time.

Appellant also attacked his confessions under art. 15.17: he was taken before a
magistrate at 10:30 a.m. after a 3:50 a.m. arrest, and again that night.

## What the court held

The State's challenges were properly sustained; where it is doubtful whether a
juror has such scruples the ruling is upheld. The confessions were admissible.
Affirmed, and rehearing overruled.

> "The court's action in sustaining the State's challenge for cause to these
> members of the panel is clearly supported by the Witherspoon decision."

Results checked:

1. A venireman who could never vote for death was challengeable by the State.
2. Sustaining the challenge to the three equivocal veniremen is upheld.
3. Buckey was challengeable by the State (the court says so in a footnote).

## Formalization notes

- The trial date is not given; the offense date is the governing date. The block
  has no dated art. 35.16 rule for that time (`challengeableOn` starts in 1991),
  so the claims use the current grounds.
- `stateSeeksDeath := true`: the court treats the case as one where the State
  was seeking the death penalty.
- Buckey's refusal to vote death for a teenager is `wouldNotConsiderMaximum`.
- Claim 2 rests on `vacillates := true`, under which the block upholds any
  ruling; it tests only that deference.
- Art. 15.17 claims are left out: the opinion says the magistrate gave "the
  warnings required by Article 15.17" without listing them, so there is nothing
  to compute from.
- Not legal advice.
