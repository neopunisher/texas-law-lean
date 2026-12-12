# State of Texas v. R.R.S., a Juvenile

- Court: Supreme Court of Texas
- Docket: 17-0819
- Decided: 27 March 2020
- CourtListener cluster: 4740159
- Block: `TxLaw.Rules.PE.SexualOffenses`

## Facts (from the opinion)

R.R.S., thirteen, was alleged in a juvenile petition to have committed
aggravated sexual assault (Penal Code § 22.021(a)) on his five-year-old twin
brothers. The opinion states that the State alleged, and R.R.S. admitted, that
he caused his sexual organ to penetrate one brother's anus and caused the other
brother's sexual organ to penetrate his (R.R.S.'s) mouth. He pleaded "true",
then moved to withdraw the plea.

## What the court held

The Court of Appeals held the plea was not knowing and voluntary because R.R.S.
was not told that, being under fourteen and unable to consent to sex (*In re
B.W.*), he could not have committed aggravated sexual assault. The Supreme Court
reversed: a child's inability to consent does not make him incapable of
committing aggravated sexual assault, and the adjudication was reinstated.

> "Such conduct constitutes aggravated sexual assault under section 22.021(a)
> regardless of whether either party consented or “agreed” to the conduct."

Results checked:

1. Each admitted act is aggravated sexual assault.
2. It is so whether or not either child consented.
3. Rejected: the reading that R.R.S. had a defense, so that there was no offense.

## Formalization notes

- Governing date: the day of the offense, which the opinion does not give. The
  court of appeals decided the case in 2017 and the brothers' interviews and the
  petition came before that. 1 January 2015 stands in. Two further claims run the
  first act under the text in force on 1 September 2010 and on 31 August 2017,
  with the same result.
- `victimAge := 5`, `victimMale := true`, `sameSex := true`.
- `monthsActorOlder := 96` is a stand-in (13 and 5 years old give 84 to 108
  months). It is read only by the age defenses, which do not reach § 22.021.
- "caused his sexual organ to penetrate his brother's anus" is
  `penetratedAnus` (§ 22.021(a)(1)(B)(i)).
- "caused his other brother's sexual organ to penetrate R.R.S.'s mouth" is
  `victimOrganContact` (§ 22.021(a)(1)(B)(iii): the child's sexual organ to
  "contact or penetrate the mouth ... of another person, including the actor").
- `intentionallyOrKnowingly := true`: admitted by the plea.
- The block has no field for the actor's age as a bar to liability, so it cannot
  state a child-actor incapacity at all. The claims test the rest of what the
  court applied: the two acts, the under-14 circumstance, and that consent is
  irrelevant.
- Not modelled: juvenile adjudication (Family Code title 3), the voluntariness
  of the plea, and *In re B.W.*'s rule that a child under fourteen cannot commit
  prostitution (no block computes it).
- Not legal advice.
