# Oursbourn v. State

- Court: Court of Criminal Appeals of Texas, PD-1687-06 (259 S.W.3d 159)
- Decided: 4 June 2008
- CourtListener cluster: 2334003
- The same opinion is also CourtListener cluster 2940517.
- Block: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

Oursbourn was arrested for a November 2003 carjacking in Houston. An
investigator read him his Miranda rights; he waived them and made a videotaped
statement on 24 November 2003. She denied any promise, threat or coercion, but
she falsely told him that witnesses had picked him out of a photo spread and
said he had a gun; he then admitted the carjacking. He had been hurt and wore a
neck brace. At trial there was evidence that he was bipolar, that he was manic
around the arrest, and that two months later he was found incompetent to stand
trial; a psychologist said he was competent when he gave the statement. He did
not request any jury instruction on voluntariness.

## What the court decided

The court of appeals held there was no charge error. The Court of Criminal
Appeals reversed: the evidence raised a general voluntariness issue under art.
38.22 § 6, so that instruction was the law of the case; it raised no art. 38.23
issue, since there was no police overreaching. Remanded for the egregious-harm
review.

> "Article 38.22, § 6 was “the law applicable” to this case; Article 38.23 was not."

Results checked:

1. A § 6 general voluntariness instruction was required.
2. No art. 38.23 instruction was required.
3. The investigator's lie about the line-up was not police overreaching.

## Formalization notes

- Governing date: the statement, 24 November 2003.
- `voluntarinessRaisedByEvidence := true` stands for the evidence of pain and
  bipolar illness from which a jury could find the statement involuntary. That
  characterization is the Court's (and the court of appeals'); the test in claim
  1 is only that the § 6 rule asks for no police coercion.
- `coercionRaisedByEvidence := false`: the evidence shows no force, threat or
  promise, only a lie.
- The warnings given are entered as the four Miranda warnings; the opinion does
  not say whether the right to terminate was given, so art. 38.22 §§ 2–3
  compliance is not claimed.
- Not claimed: the standard of harm (*Almanza*), and whether the statement was
  in fact voluntary, which was left to the jury.
