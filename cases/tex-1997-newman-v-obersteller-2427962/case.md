# Newman v. Obersteller

- Court: Supreme Court of Texas
- Docket: 96-0374 (960 S.W.2d 621)
- Decided: 18 April 1997
- CourtListener cluster: 2427962
- Blocks: `TxLaw.Rules.CP.CommonClaims` (CPRC § 101.106, pre-2003 text) and
  `TxLaw.Rules.CP.AppellateJurisdiction` (Gov't Code §§ 22.001, 22.225)

## Facts (from the opinion)

A high school student and his parents sued the Flour Bluff school district and
its head coach, Newman, for intentional infliction of emotional distress and
conspiracy. The district won summary judgment on governmental immunity; that
judgment was severed, was not challenged and became final. Newman moved for
summary judgment asserting immunity under § 101.106 and former Education Code
§ 21.912. The motion was denied and he appealed under § 51.014(5). The court of
appeals held § 101.106 is a bar, not an immunity, and declined jurisdiction.
Other courts of appeals had held that § 101.106 is an immunity statute.

## What the court decided

Section 101.106 confers immunity, so the court of appeals should have taken the
appeal; the judgment against the school district bars any further action
against Newman. Reversed and rendered. The Court had jurisdiction to resolve
the conflict among the courts of appeals.

> "The unchallenged summary judgment for the school district renders Newman
> immune from any further action in this matter."

Results checked:

1. Newman is out of the suit under § 101.106, because the claim against the
   district went to judgment.
2. The Supreme Court had jurisdiction of this interlocutory appeal because of
   the conflict (§§ 22.001(a)(2), 22.225(c)).

## Formalization notes

- The filing date and the day the denial was signed are not stated. Stand-ins
  (1 January 1994 and 1 August 1995) are used; any filing before 1 September
  2003 and any signing before 1 September 2017 gives the same results.
- The claims are common-law torts (`commonLawTort`); the district's summary
  judgment is `judgmentForOrAgainstUnit`. Both defendants were sued in one suit
  (`bothAtOnce`); the pre-2003 rule does not look at the order of suit.
- The conflict: the court of appeals here and other courts of appeals answered
  the same question of law in opposite ways, taken as `wouldOverrule`.
- Not claimed: that the denial was appealable under § 51.014(a)(5). The whole
  dispute was whether a § 101.106 motion asserts "immunity", and the block takes
  that as an input (`Grounds.individualImmunity`, whose docstring already counts
  § 101.106 as immunity). Setting it would only restate the holding.
- Former Education Code § 21.912 is not modelled. Not legal advice.
