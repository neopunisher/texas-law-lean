# Triage: batch existing-018

Random-sample opinions citing a section an existing block models (here mostly
HS §§ 481.112, 481.115 and 481.121). A duplicate is another CourtListener
cluster of an opinion (or decision) already covered. Not legal advice.

| cluster | case | court | date | block | testable? | why / slug |
|---|---|---|---|---|---|---|
| 1676406 | Johnson v. State | texcrimapp | 1995-11-15 | none | no | When a person in flight is "seized" (Tex. Const. art. I, § 9; *Hodari D.*). No block computes the moment of seizure; § 481.112(c) is recited. |
| 2365320 | Villarreal v. State | texcrimapp | 1996-11-20 | CR.StatementsAndSuppression | no | Standing of a non-overnight guest to suppress under art. 38.23. The block takes standing as an input (`accusedOwnInterest`), so a claim would put the holding in a fact field. |
| 2427083 | Rhodes v. State | texcrimapp | 1997-04-30 | CR.StatementsAndSuppression | no | Handcuffing a passenger was an investigative detention, not an arrest. The block takes the act (`stop` or `arrest`) as an input and does not classify it. |
| 1785250 | Ex Parte Chappell | texcrimapp | 1998-01-21 | none | no | Double jeopardy (drug delivery and failure to pay the drug tax). No block computes multiple punishment. |
| 2342268 | Chavez v. State | texcrimapp | 2000-01-12 | CR.StatementsAndSuppression | no | An undercover buy outside the area of an interlocal agreement is not suppressed: no standing to enforce the agreement, and the breach is too remote. Both turn on inputs of the block (`accusedOwnInterest`, whether a contract breach is `brokeStatute`); `taintBroken` also has no field for remoteness without an intervening event or independent source. |
| 2104778 | Medford v. State | texcrimapp | 2000-02-23 | none | no | Meaning of "arrest" for escape (PE 38.06). No block computes escape or when an arrest is complete; the cocaine count was not before the court. |
| 1676546 | Young v. State | texcrimapp | 2000-03-22 | none | no | Sufficiency of a drug-free-zone finding (HS § 481.134), which HS.ControlledSubstanceDelivery does not model. The § 481.112(c) grade is recited from the indictment. |
| 1448541 | Robinson v. State | texcrimapp | 2000-04-12 | none | no | Whether an ineffective assistance claim can be raised first on appeal (Tex. R. App. P. 33.1). Not computed. |
| 1354311 | Miller v. State | texcrimapp | 2001-01-17 | none | no | Relevance of evidence offered on duress (PE 8.05). No block computes duress or relevance. The state jail grade and § 12.42(a)(2) enhancement are recited, not decided. |
| 1882057 | Hernandez v. State | texcrimapp | 2001-11-14 | none | no | Which harm standard (Tex. R. App. P. 44.2) applies to Fourth Amendment error. Not computed. |
| 1579821 | Johnson v. State | texcrimapp | 2002-09-11 | CR.PleasAndWaivers | no | A general notice of appeal after a plea bargain does not comply with Rule 25.2(b)(3). The block computes whether permission is needed (art. 44.02), not what the notice must say; its `mayProsecuteAppeal` would not see this defect. |
| 1494958 | Roy v. State | texcrimapp | 2002-11-06 | none | no | Petition dismissed as improvidently granted; only a dissent discusses the search. Decides nothing. |
| 1396688 | Lopez v. State | texcrimapp | 2003-06-11 | none | no | Offer to sell and later possession with intent to deliver the same cocaine are one offense (double jeopardy). No block computes unit of prosecution. |
| 1623327 | Garza v. State | texcrimapp | 2004-01-28 | CR.StatementsAndSuppression | no | Preservation of a suppression complaint (not computed), and refusal of an art. 38.23 instruction because no fact about the search was controverted. `instruction3823On` takes that as its input `contestedByEvidence`, so a claim would restate the holding. |
| 2936545 | Garza, Peter Zapata v. State | texcrimapp | 2004-01-28 | CR.StatementsAndSuppression | no | Duplicate of 1623327 (same opinion, slip form). |
| 1792000 | Campbell v. State | texcrimapp | 2004-10-27 | CR.JuryChargeAndPunishment; HS.ControlledSubstanceDelivery | yes | texcrimapp-2004-campbell-v-state-1792000 |
| 2936207 | Campbell III v. State | texcrimapp | 2004-10-27 | CR.JuryChargeAndPunishment | no | Duplicate of 1792000 (slip opinion); formalized there. |
| 2940567 | Williams v. State | texcrimapp | 2008-05-14 | none | no | Whether sentences run concurrently (HS §§ 481.132(d), 481.134(h)). No block computes cumulation. Same decision as cluster 1769978 (texcrimapp-2008-williams-v-state), which tests the § 481.112(c) grade. |
| 2940568 | Williams v. State | texcrimapp | 2008-05-14 | none | no | Duplicate of 2940567. |
| 2940564 | Williams v. State (Price, J., concurring) | texcrimapp | 2008-05-14 | none | no | Concurrence in the same decision on cumulation; the grade and repeat-offender enhancement are background. Grade already tested in texcrimapp-2008-williams-v-state (cluster 1769978). |
