# Loving v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1334-12 (401 S.W.3d 642)
- Decided: 26 June 2013
- CourtListener cluster: 2947957
- Block: `TxLaw.Rules.PE.SexualOffenses`

## Facts (from the opinion)

Loving, nineteen, invited two sisters aged eight and nine to play video games
in his bedroom. In their presence he exposed his genitals and masturbated on a
couch. He then asked the older girl to touch his penis; she "punched it". The
review concerned only his two convictions as to the older girl for the exposure
and for causing her to touch him.

## What the court decided

The Third Court of Appeals vacated the exposure conviction as subsumed in the
contact. The CCA reversed that part: the two are separate offenses, and the
punch was sexual contact.

> "the plain language of the statute forbade the touching at issue here because
> Appellant caused the older sister to touch his genitals when she punched his
> penis."

Results checked:

1. Her punching his penis at his request is indecency by contact, second degree.
2. The exposure is indecency by exposure, third degree.
3. The exposure and the contact are separate offenses.
4. Rejected: the exposure is subsumed in the contact.

## Formalization notes

- The older girl is taken as nine (the opinion gives the sisters' ages as eight
  and nine).
- The offense date is not given. 1 January 2010 is assumed: the statute the
  court quotes as in force has no "not the person's spouse" words, so the
  offense is from 1 September 2009 on, and the court of appeals numbers are
  from 2011.
- `monthsActorOlder := 120` (nineteen against nine, at least nine years).
- Intent to arouse is taken from the jury's verdict.
- The punch is `touchedChildWithIntimatePart` (§ 21.11(c)(2): her body touched
  with his genitals); the direction to do it is § 21.11(a)(1) "causes the child
  to engage".
- `separateOffenses` records this holding (its docstring cites *Loving*), so
  claims 3 and 4 are regression tests.
