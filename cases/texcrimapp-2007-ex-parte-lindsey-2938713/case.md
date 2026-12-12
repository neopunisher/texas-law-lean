# Ex parte Lindsey (on rehearing)

- Court: Court of Criminal Appeals of Texas (per curiam)
- Decided: 26 September 2007
- CourtListener cluster: 2938713
- Block: `TxLaw.Rules.PE.RobberyAndBurglary`

## Facts (from the opinion)

Lindsey was convicted in 1997 of an aggravated assault committed on 8 February
1994 (serious bodily injury, third degree) and of a burglary of a habitation
committed on 26 October 1994. The burglary indictment alleged entry with intent
to commit a felony other than theft, sexual assault. After his mandatory
supervision was revoked he was held ineligible for release.

## What the court held

The court withdrew its opinion of 13 June 2007 (cluster 2165764) and denied
relief. The assault does not bar mandatory supervision; the burglary does. It
now read the amended § 30.02(d) as making first degree a burglary where the
premises were a habitation "AND" the entry was with the other intent:

> "there was still a subsection (2) that described his offense and that it
> should be given effect"

Results checked:

1. First degree burglary on 26 October 1994, on the intent ground.
2. The amended text governs (from 1 September 1994).
3. Rejected: a habitation alone was enough on that day.
4. Before 1 September 1994 a habitation alone was enough.

## Formalization notes

- Governing date: the burglary, 26 October 1994.
- "Sexual assault" is `assault` and `felony`; entry and lack of consent come
  from the conviction.
- `theftOnly` changes only the intent, to isolate the habitation ground. It is
  not a fact of the case.
- The opinion paraphrases (d)(2) as intent to commit "a crime other than theft";
  the enacted words are "a felony other than felony theft". The block follows
  the statute. No difference on sexual assault.
- The withdrawn opinion quoted the superseded text as the 1994 version; case
  2165764 records that as a disagreement with the block. This opinion agrees
  with the block.
- Not modelled: art. 42.18 § 8(c), Gov't Code § 508.149 and street time. The
  assault of 8 February 1994: `AssaultGrading` returns `notModelled` for
  § 22.02 from 1 September 1979 to 31 August 1994, so the third degree grade is
  not claimed.

Not legal advice.
