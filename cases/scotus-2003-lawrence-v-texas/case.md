# Lawrence v. Texas

Supreme Court of the United States. 539 U.S. 558 (2003), No. 02-102, decided June 26, 2003.
Contested because it overrules `Bowers v. Hardwick` and holds that Texas could not criminalize private consensual sexual conduct between adults of the same sex, by a divided Court.

## Facts

From the opinion (Cornell LII, `law.cornell.edu/supct/html/02-102.ZO.html`) and the court of appeals (`Lawrence v. State`, 41 S.W.3d 349, CourtListener cluster 2355314).

- Police answering a reported weapons disturbance entered a private residence and observed two men engaging in a sexual act.
- Both were adults; the conduct was private and consensual.
- They were charged under § 21.06, pleaded nolo contendere in county court on trial de novo, and were each fined $200.
- The court of appeals noted that because of the pleas the facts of the offense are not in the record.

## What the court held (results checked)

1. The charge is of an offense under § 21.06(a), a Class C misdemeanor (the premise; the court of appeals affirmed the convictions).
2. The statute reaches only persons of the same sex.
3. The court of appeals' result, that the statute is constitutional, was reversed.
4. "The Texas statute furthers no legitimate state interest which can justify its intrusion into the personal and private life of the individual." Private consensual conduct of adults may not be punished under it.

The opinion says the case "does not involve minors", persons who might be injured or coerced or in relationships where consent might not easily be refused, or "public conduct or prostitution".

## Formalization notes

- **Date.** 17 September 1998 comes from secondary accounts found by web search (Cornell LII's overview, the ACLU), not from either opinion. The words of §§ 21.06 and 21.01(1) did not change between 1 September 1994 and today, so the result does not depend on the day.
- `youngerAge := 18` stands for the opinion's "adults"; no ages are stated.
- **Extent of the holding.** The opinion does not use the words "on its face". The block records it as reaching what the opinion describes (`lawrence`, `facial := false`, `lawrenceReaches`), so that for public conduct, minors, coercion or payment the block still answers with the words. Whether § 21.06 can be enforced in those settings is the open question `lawrenceScope`; the project has no authority either way.
- **A choice:** "minors" is read as under 18.
- `mightBeInjured`, `forPayment` and `authorityOverOther` are false by default: nothing in either opinion says otherwise.
- **Not modelled.** The equal protection question (the Court decided on due process); Tex. Const. art. I, § 3a.

## Analysis

All claims follow from the words and the recorded holding. The corpus prints § 21.06 unchanged; only the `Invalidation` shows that the conduct in this case cannot be punished. Not legal advice.
