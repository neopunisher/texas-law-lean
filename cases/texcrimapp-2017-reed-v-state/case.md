# Reed v. State

- Court: Court of Criminal Appeals of Texas, No. AP-77,054, delivered 12 April 2017, 541 S.W.3d 759
- CourtListener cluster 4383368, opinion id 4160621
- Block: `TxLaw.Rules.CR.DnaTesting`

## Facts

From the opinion. Rodney Reed was convicted of the capital murder of Stacey
Stites in the course of sexual assault and sentenced to death. In April 2014 the
State asked for an execution date. In July 2014, on the day of the hearing on
that request, Reed filed a Chapter 64 motion to test more than forty items. Some
were trial exhibits kept unpackaged by the clerk and handled without gloves.
Chapter 64 had existed for over thirteen years.

## What the court held (results checked)

1. Many of the clerk's exhibits fail the chain of custody requirement, having
   been contaminated or altered.
2. On a listed set of items, the condoms among them, "material exists or there
   is a reasonable likelihood that it exists" (the court did not rest on the
   older, stricter test for these, rejecting many of the trial court's findings).
3. He did not show that exculpatory results would have produced an acquittal.
4. He did not show the motion was not made to unreasonably delay execution.
5. Denial affirmed.

## Formalization notes

- Governing date: July 2014. The opinion does not give the day; 14 July 2014 is
  used, and any day of the month picks `v2011`.
- Two items stand for the forty: an unpackaged exhibit (fails custody) and the
  condoms (which the court kept in its list after the custody and biological
  material steps).
- `percentNotConvicted := 0` and `madeToDelay := true` are the court's findings.
- The condoms are entered as `provedBiologicalMaterial := true` (the default).
  The court's wording is in the alternative, so under the pre-2015 text that is
  an assumption; the result does not turn on it, since two other steps fail.
- Claims 3 and 4 are each enough by themselves; `noDelay` and `strongShowing`
  check that the other one still bars testing.
- Later federal litigation about these procedures is not modelled.

Not legal advice.
