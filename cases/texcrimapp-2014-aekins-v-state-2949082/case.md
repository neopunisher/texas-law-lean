# Aekins v. State

- Court: Court of Criminal Appeals of Texas, No. PD-1712-13; Cochran, J., for the Court; Keller, P.J., and Keasler, J., concurring
- Decided: 22 October 2014
- CourtListener cluster: 2949082
- The concurrence is filed separately as cluster 2949083.
- Block: `TxLaw.Rules.PE.SexualOffenses` (§ 6, units of prosecution)

## Facts (from the opinion)

On 2 February 2012 Aekins, against the will of Jessica Parnell (an adult), put
his mouth on her sexual organ and put his fingers inside it, on one occasion.
A jury convicted him of three counts of sexual assault: penetration by finger,
penetration by mouth, and contact by mouth, each with 55 years.

## What the court held

The contact conviction was properly vacated: contacting and penetrating with
the mouth were one act and one offense.

> "We agree with the court of appeals that the jury in this case could not have found two separate acts of the defendant’s mouth contacting and penetrating Jessica’s sexual organ."

It added that the two penetration counts may both be punished:

> "This is why appellant may be punished for the two penetration counts in this case (penetration by finger and penetration by mouth)"

Results checked:

1. Contact by mouth on the way to penetration by mouth is not a second offense.
2. The jury's result, two offenses for that one act, is rejected.
3. Penetration by finger and penetration by mouth are two offenses.

## Formalization notes

- `separateOffenses` takes `Act`s: the mouth contact is
  `.contact .sexualOrgan .mouth true` (on the way to penetration), the
  penetrations `.penetration .sexualOrgan .mouth` and
  `.penetration .sexualOrgan .hand` (a finger).
- `distinctActs := true` for claim 3: the jury convicted on two penetration
  counts and the court treats them as separate acts.
- The date does not enter `separateOffenses`; 2 February 2012 is recorded.
- The offense elements (lack of consent, § 22.011(b)) were not at issue and no
  claim is made on them.
- Only the contact count was before the Court on the State's petition. The
  statement about the two penetration counts explains why they stand; it was not
  contested, so it carries less weight than the holding on contact.

## Report

All three claims hold. `separateOffenses` takes `distinctActs`, the finding that
two penetrations of one orifice were separate acts and not one act of uncertain
means. Claim 3 sets it, as the opinion does for the finger and mouth counts
("separate acts of penetration with different instruments"). Left `false`, the
answer is the *Jourdan* one. The statute words ("by any means") do not fix the
unit of prosecution, and the two penetration counts were not contested here.

Not legal advice.
