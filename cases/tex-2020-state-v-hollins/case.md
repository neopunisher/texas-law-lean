# State v. Hollins

- Court: Supreme Court of Texas, No. 20-0729, delivered 7 October 2020, per curiam (620 S.W.3d 400)
- CourtListener opinion id: 4575704
- Block: `TxLaw.Rules.EL.MailBallotEligibility` (§ 6)

It is contested because it decided whether a county clerk could mail
vote-by-mail applications to every registered voter, during the 2020 general
election and the COVID-19 pandemic.

## Facts

From the opinion. Before the July 2020 primary runoff, the Harris County Clerk
sent applications to vote by mail to every registered voter in the county 65 or
older, all of them eligible to vote by mail. On 25 August he announced that he
would send one to every registered voter under 65, only a fraction of whom were
eligible. The Secretary of State's Director of Elections demanded on 27 August
that he stop. The State sued to enjoin the mailing. The district court denied a
temporary injunction on 11 September, and the Fourteenth Court of Appeals
affirmed on 18 September, holding that irreparable injury had not been shown.

## What the court held (results checked)

1. The Election Code does not expressly authorize the mailing, and no authority
   to make it is implied: implied authority must be necessary and
   indispensable to the clerk's express duties.
2. Section 84.012 "does not prohibit mass mailings" but "expressly contemplates
   that ballot applications are to be requested by voters."
3. "We hold that the Election Code does not authorize an early-voting clerk to
   send an application to vote by mail to a voter who has not requested one and
   that a clerk's doing so results in irreparable injury to the State."
4. The July mailing to voters 65 and older was not challenged, "and its
   legality is not before us."

## Formalization notes

- Governing date: 25 August 2020. `textOnSending` returns `none` for an
  unrequested mailing before S.B. 1: the words neither authorized nor forbade
  it, and `maySend` then applies the holding that a clerk needs authority.
- `Sending` records who sends, whether the voter asked, and the voter's age
  if shown (not set here: the plan reached voters under 65). No fact says whether the clerk had authority.
- A private sender, a party or a candidate is treated as free to send. The Court
  relied on the Code's "express recognition of private distribution of ballot
  applications" (§ 84.013) to conclude that official distribution is
  unauthorized; it decided no question about a private sender, party or
  candidate. S.B. 1 later added § 84.0111(c) for parties and candidates.
- `maySend` states the Court's holding (an official without a request may not
  send), so the first and last results check that the block and the opinion
  agree. They are not an independent derivation of the holding from the words.
- The report marks every claim stale for the reason given in
  `tex-2020-in-re-state-of-texas/case.md`; `#guard` lines keep them tested.
- Not modelled: ultra vires doctrine, irreparable injury, the temporary
  injunction standard, the Secretary of State's authority.

## Analysis

The block gives the holding. One point where the holding's words are wider than
the question decided: they cover any voter who has not requested an application,
while the Court said twice that the legality of the mailing to voters 65 and
older was not before it. The block follows the words (`maySend` is false for
that voter too) and records the question as open
(`CaseLaw.unsolicitedToThoseOver65`). Since 2 December 2021 the question is
answered by text for later conduct: § 84.0111(a) forbids an officer to
distribute an unrequested application, and § 276.016(a)(2) makes an official's
knowing distribution a state jail felony (`sb1_reaches_the_over_65_mailing`).
This does not decide anything about the 2020 mailing.

This is not legal advice.
