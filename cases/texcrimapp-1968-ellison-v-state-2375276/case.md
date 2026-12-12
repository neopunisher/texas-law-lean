# Ellison v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 30 October 1968 (on remand from *Ellison v. Texas*, 392 U.S. 649)
- CourtListener cluster: 2375276
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16)

## Facts (from the opinion)

Ellison was convicted of robbery with a deadly weapon and sentenced to death;
the conviction had been affirmed and mandate issued on 17 November 1967. All
prospective jurors who said "they did not believe in the death penalty or had
conscientious scruples in regard to its infliction" were challenged by the
State and excused.

## What the court held

Under *Witherspoon v. Illinois* the jury that assessed death was not impartial.
The court said it could not send back punishment alone, recalled its mandate,
reversed and remanded for a new trial. It recorded that the excused jurors

> "were challenged by the state and excused"

after stating no more than disbelief in, or scruples about, the death penalty.

Results checked:

1. A juror with scruples only is not challengeable by the State for cause.
2. The excusals do not stand.

## Formalization notes

- `stances := [.qualmsButWouldFollow]`: the block's nearest stance. The record
  as described shows scruples or disbelief only. It does not show that these
  jurors said they would follow the instructions, and it does not show that any
  said they would never vote for death. With `.neverDeath` the block would
  allow the State's challenge.
- The statute in force at trial let the State challenge a juror who had
  "conscientious scruples in regard to the infliction of the punishment of
  death". The current text reads the same. Those words alone would have allowed
  these challenges; the block follows *Witherspoon* and later cases in reading
  them more narrowly, as the court did here. The block records no
  `Invalidation` for the literal words.
- The dated rule `challengeableOn` answers `none` before 26 August 1991, so the
  claims use the undated `challengeable`.
- Not tested: the holding that a new trial of the whole case was required
  because punishment could not be retried alone (arts. 37.07, 44.29). No block
  computes it.
- Governing date: the trial date is not given; it was before the first mandate,
  17 November 1967.

## Stale claims

The claims are proved but marked *stale*: art. 35.16 has been amended since
(1975, 1981, 1983 and later), and the dated rule does not reach back this far.

Not legal advice.
