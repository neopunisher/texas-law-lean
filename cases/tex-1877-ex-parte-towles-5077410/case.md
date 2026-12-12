# Ex Parte Towles

- Court: Supreme Court of Texas
- Decided: the reporter's note says 7 February 1878 (CourtListener lists 1877)
- CourtListener cluster: 5077410
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (`justiciable`)

## Facts (from the opinion)

After a county-seat election, the Commissioner's Court decided a contest. Voters
took it to the District Court under an 1875 Act that let "any legal voter" who
felt aggrieved appeal, or sue there directly if the county court did not act.
The Act gave the voter no property or money interest in where the county seat
was, cited no one to oppose him, and led to no judgment for or against anyone.
The county seat stayed where it was until final adjudication. The District Court
dismissed for want of jurisdiction.

## What the court held

Affirmed. The proceeding was not a case or suit the Constitution let a District
Court hear: it "is wanting in each and all of the attributes of a case or suit
cognizable in the District Court." Letting the court decide it would make it "a
commission to try an extra-judicial question." The court also held the
appeal from the Commissioner's Court repugnant to the Constitution. Justice Gould
disagreed in part: he would have let the Legislature give the District Court the
contest even without a pecuniary interest.

## Formalization notes

- **How far the block fits.** The court decided this under art. V § 8 (the
  District Court's jurisdiction). It did not cite art. I § 13 or art. II § 1,
  which `justiciable` states in its modern form. What the two share is what was
  applied here: a legally recognized interest, an opposing party, a judgment
  that does something, and no abstract questions. Read the claims with that
  limit.
- `injuryToPlaintiff := false` rests on the voter having no property, office or
  money at stake. Whether that counts as injury is partly the court's own legal
  view, so the second claim gives him the injury and gets the same result from
  the two facts of procedure (no opposing party, no judgment).
- The court did not treat an opposing party as always necessary: it named
  escheats, proceedings in rem, habeas corpus and divorce. `justiciable` has no
  field for those and would answer them wrongly if the parties and remedy were
  entered as `false`. This is a limit of the block, not tested by these claims.
- `officeSuit` is the court's contrast (suits for a right to an office had been
  entertained), stated in passing rather than decided.
- `TxLaw.Precedent.Standing.individual` asks the same three things for modern
  standing; it was looked at and not used.
- Not modelled: art. V § 8 and § 16 jurisdiction and amounts, the validity of
  the appeal from the Commissioner's Court and of the rest of the 1875 Act.
