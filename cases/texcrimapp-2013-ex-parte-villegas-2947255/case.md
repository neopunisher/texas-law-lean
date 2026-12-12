# Ex parte Villegas

- Court: Court of Criminal Appeals of Texas
- Docket: WR-78,260-01
- Decided: 18 December 2013
- CourtListener cluster: 2947255
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

Villegas was convicted of capital murder and sentenced to life imprisonment;
the Eighth Court of Appeals affirmed (10 July 1997). In his art. 11.07
application (his first, `-01`) he said trial counsel was ineffective and that he
is actually innocent. The trial court heard evidence, found counsel
ineffective, and found him actually innocent under Schlup v. Delo.

## What the court decided

Relief for ineffective assistance. Innocence was not shown. A Schlup claim was
improper: "Applicant's ineffective assistance of counsel claims are not
procedurally barred as subsequent".

Results checked:

1. Article 11.07 is the vehicle (life sentence for capital murder).
2. The ineffective-assistance ground is not barred and is open on the merits.
3. The actual-innocence ground is open on the merits (decided, and not shown).

## Formalization notes

- No earlier application (`priors := []`), from the `-01` docket number and the
  holding that nothing bars the claims as subsequent; the concurrence calls it
  the initial writ application.
- The filing day is not given; 1 January 2009 is used.
- The ineffective-assistance ground rests on evidence outside the appeal record
  (other suspects not presented): `newEvidence := true`.
- The Schlup gateway itself is not modelled; the block only says whether § 4
  bars the ground. Whether counsel was ineffective, or innocence shown, is not
  modelled.
- Not legal advice.
