# Charles v. State

- Court: Court of Criminal Appeals of Texas
- Date: 25 October 1967; on rehearing 13 December 1967, 424 S.W.2d 909, No. 40608
- CourtListener cluster: 2412261

## Facts

On 11 March 1966 Charles, 18, was brought to the district attorney in Harrison
County and then taken before a justice of the peace, who gave him the art. 15.17
warnings. He was not charged and was released. On 17 March he went with officers
to Dallas for a polygraph test. After it he gave the district attorney a written,
signed confession to murder. Before it the district attorney warned him that he
need not make a statement, that he could consult a lawyer and that the statement
could be used in evidence against him. The confession recited the magistrate's
warnings of 11 March with time, place and name. He was not taken before a
magistrate in Dallas.

## What the court held

Art. 38.22 required only that the art. 15.17 warning be received "at some time"
before the confession; the six days did not vitiate it. On rehearing, "the
confession was not obtained in violation of the rules prescribed by the Supreme
Court in Miranda v. State of Arizona". Affirmed.

## Results checked

1. Former art. 38.22 did not bar the confession, though he was not taken before a
   magistrate after his arrest.
2. The confession was admissible.

## Formalization notes

- `formallyArrested := true`: the dissent and the State's position say he was
  arrested after the polygraph, before the statement. With no custody former art.
  38.22 would not apply at all, so this is the choice that tests it.
- `listener := .policeAgent`: a district attorney took the statement for the State.
- `lawyerPresent` and `terminate` false: neither the district attorney nor the
  1966 magistrate warning gave them.
- `showsWaiver := false`: the quoted confession recites warnings, not a waiver.
- The opinion gives the killing as the night of 2 March 1965 and the finding of the
  body as 3 March 1966; the first looks like a slip. Nothing turns on it.
- Art. 15.17 is not claimed. The court decided under art. 38.22, and no finding on
  a causal connection was made for `confessionSuppressed`.

## Possible errors in the block (the claims pass)

- **Former art. 38.22, 1 January 1966 to 27 August 1967.** `statutoryBars` asks for
  a magistrate's warning **or** a warning by the person taking the statement. The
  1965 text the opinion quotes asks for both: the written confession must show the
  accused received the art. 15.17 warning, and "must further show that the person
  to whom the confession is made warned the accused". A confession of 1966 with
  only the officer's warning would pass the block and fail that text. Here both
  warnings were given, so the result is unaffected.
- **Miranda.** `mirandaViolated` is documented as applying to "trials from 13 June
  1966" but keys on the day of the statement. This statement is of March 1966 and
  the trial of August 1966, so *Miranda* applied (*Johnson v. New Jersey*, cited in
  the dissent), and the block never asks its questions. Claim 2 therefore does not
  test *Miranda*.

Not legal advice.

## Block change since the analysis above (December 2026)

The block now asks for both warnings on a confession of this date, and tests
*Miranda* for a trial begun after 13 June 1966. The claims still hold.
