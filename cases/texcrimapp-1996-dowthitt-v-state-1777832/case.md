# Dowthitt v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 26 June 1996; rehearing denied 16 October 1996 (931 S.W.2d 244)
- CourtListener cluster: 1777832
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (arts. 38.14, 38.22, 38.23)

## Facts (from the opinion)

Capital murder on or about 13 June 1990. Delton Dowthitt, appellant's son, who
strangled one of the two girls, testified against him. Other evidence:
appellant admitted he was present; others saw father and son together before
and after; blood spatter on his shirt; a beer bottle at his business with the
victim's blood and his fingerprint; admissions to relatives; the knife was one
he carried.

On 20 June 1990 appellant came to the sheriff's office on his own, gave two
unwarned written statements, and took a polygraph from 7 p.m. after Miranda
warnings, on videotape. Around 1 a.m., after long questioning, he admitted he
had been there during the murders. The interrogation went on, on tape. He then
signed a third written statement at about 3:55 a.m., warned three times before
signing. He was arrested without a warrant; no act of his showed an intent to
escape.

## What the court held

- The accomplice was corroborated.

  > "Delton's testimony was sufficiently corroborated."

- Custody began after he admitted being there.

  > "we believe that \"custody\" began after appellant admitted to his presence during the murders."

- The warnings were adequate under art. 38.22 for both the videotaped oral
  statements and the third written statement; § 2(a)'s "person to whom the
  statement is made" does not apply to oral statements.
- The warrantless arrest was illegal under art. 14.04, but the taint was
  sufficiently attenuated, so the statements came in.
- "I can't say more than that. I need to rest." was not an unambiguous
  invocation of silence.

## Formalization notes

- Delton: `affirmativeAct`, `sharedIntent`.
- Items: admitted presence `presentNearScene`; seen together
  `withAccompliceNearOffense`; blood spatter and the bottle `physicalTrace`;
  admissions to relatives `ownAdmission`; asking forgiveness
  `suspiciousConduct`.
- Custody before the admission: at the station, nothing else the block can
  take. After: `probableCauseManifested` (the admission of presence). The
  restroom escorts and the ignored requests to see his wife, which the court
  also weighs, have no field.
- The statement claims use `statutoryBars` (art. 38.22 alone), so they do not
  turn on whether the remark invoked silence. That classification is an input
  of the block and is not tested. Who gave the warnings has no field.
- The recorded statement takes the default recording features (copy 20 days
  before, voices identified, accurate).
- Attenuation: the court found no intervening circumstance and no flagrant
  conduct; both are entered so.

## Analysis: the attenuation claim fails (a real finding)

The block gives "excluded". `taintBroken` needs an intervening event (without
flagrancy) or an independent source. The court found no intervening event and
still held the taint attenuated, weighing the four factors of *Brown v.
Illinois*: warnings given, short time, nothing intervening, but conduct not
purposeful or flagrant, and statements that flowed from a lawful noncustodial
admission. The module documentation says this weighing is not modelled, but
`excludedOn` still answers "excluded" for it. Art. 38.23(a) says evidence
"obtained ... in violation" of law; attenuation is case law about when evidence
is so obtained.

Also noted, without a failing claim: the block treats probable cause made known
at the station, with nothing said about leaving, as custody by itself
(`inCustody`). *Dowthitt* says "situation four does not automatically establish
custody"; it asks whether that manifestation, combined with other
circumstances, would lead a reasonable person to think himself under arrest.

## Stale marks

The checker marks 4 of 7 claims stale because the block also reads
arts. 38.22 and 38.23, amended after the governing date, and these claims use no
dated rule (art. 38.14 has none). Those amendments do not touch art. 38.14,
which the block says is unchanged since 1965, so the marks are not findings.

Not legal advice.

## Block change since the analysis above (December 2026)

Two inputs were added to the block. `otherRestraintSigns := true` after the
admission: hours of questioning, restroom escorts, unanswered requests to see his
wife. `followsLawfulAdmission := true`: the court found that the custodial
statements grew out of an admission made before custody and before the illegal
arrest. All claims hold. The attenuation claim rests on that input, which is the
court's own finding about where the statements came from.
