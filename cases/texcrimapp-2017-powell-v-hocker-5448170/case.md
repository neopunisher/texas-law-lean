# In re State ex rel. Powell v. Hocker

- Court: Court of Criminal Appeals of Texas
- Decided: 5 April 2017
- CourtListener cluster: 5448170
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 44.01(a))

## Facts (from the opinion)

In a misdemeanor DWI prosecution the county court at law granted the
defendant's motion to let her lawyer give her copies of discovery material,
which art. 39.14(f) forbids. The State sought mandamus in the Court of Criminal
Appeals.

## What the court held

The court of appeals had no concurrent mandamus jurisdiction, and the State met
the test for mandamus. On the way, it noted that the State had no appeal from
the order.

> "An order permitting a defendant to obtain copies of discovery materials is
> not listed among those that the State is entitled to appeal in a criminal case
> under Article 44.01 of the Code of Criminal Procedure."

## Formalization notes

- `kind := .ordersDiscovery`, a description of what the order did. The block's
  docstring for that kind cites this case, so this is a regression test.
- `signedInWriting := true` is assumed (the opinion does not say). It is the
  choice most favorable to an appeal, so the result turns on the list in (a).
- Date: the day of the order is not stated; 1 June 2016 stands in. The State
  filed no notice of appeal; `filed` is a placeholder that (a)(1)-(4) and (6)
  do not read.
- Not modelled: mandamus jurisdiction and the mandamus test, and art. 39.14(f).

Not legal advice.
