# Speights v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0543-14 (464 S.W.3d 719)
- Decided: 1 July 2015
- CourtListener cluster: 2950348
- Block: `TxLaw.Rules.PE.SexualOffenses`

## Facts (from the opinion)

In 2007, on one occasion in a bathroom, Speights exposed his penis to S.O., a
boy younger than 17, masturbated, and caused S.O. to touch it. A jury convicted
him of indecency by contact and indecency by exposure.

## What the court decided

The Sixth Court of Appeals held exposure is necessarily subsumed in contact and
rendered an acquittal on the exposure count. The CCA reversed that part.

> "Here the evidence plainly established that Appellant committed both
> indecency with a child by exposure and indecency with a child by sexual
> contact."

(The line breaks of the slip opinion are removed.)

Results checked:

1. Causing S.O. to touch his penis is indecency by contact, second degree.
2. The exposure is indecency by exposure, third degree.
3. They are separate offenses.
4. Rejected: exposure is necessarily subsumed in contact.

## Formalization notes

- The day in 2007 is not given; 1 June 2007 is assumed.
- S.O.'s age is not given beyond "younger than 17"; 16 is used, so nothing turns
  on a lower age. S.O. is male (the opinion says "he").
- Speights's age is not given; more than three years older is assumed
  (`monthsActorOlder := 120`), and same sex.
- Intent to arouse is taken from the verdict.
- `separateOffenses` cites *Speights*, so claims 3 and 4 are regression tests.
- The aggravated sexual assault conviction (another date) was not at issue.
