# Age verification compliance (an invented example)

**Invented to exercise the checker. Not a real case, company or lawsuit, and nothing below is a holding.**

## Facts as told

1. "Example Media LLC" runs a video website. 6,000 of its 10,000 videos are sexual material harmful to minors. On October 1, 2025 the only check is an "I am 18 or older" button. It stays that way for 30 days, and two minors get in. It shows no health warnings or helpline notice.
2. It then hires a vendor that checks government ID. The vendor keeps copies of 12 visitors' IDs.
3. "Example News Forum" runs a site where 2,000 of 10,000 items are such material.
4. A company offers a face-swap app that can put a real person's face into sexual video. It has no rule against this and no filter. A user makes a video using a 30-year-old coworker who never consented.
5. A second company's app can do the same, but its terms forbid it, users must accept the terms before getting access, and it filters likely sexual material.
6. The Attorney General sues Example Media in Travis County. Its principal place of business is outside Texas.

## What is claimed (each a `#claim`)

1. The video site had to verify age, and the button did not do it.
2. With the vendor's ID check the site meets the verification requirement, but the vendor's retention violates § 129B.002(b).
3. For 30 days, 12 retentions and minors getting in, the penalty is at most $670,000.
4. The forum owes no verification.
5. The missing warnings fall short of the words but cannot be enforced.
6. The first app had to verify its users' age, and using the coworker was a violation. The second app owes neither.
7. Before September 1, 2025 neither app duty existed.
8. The suit is properly in Travis County; the same suit in Harris County is not.

## Formalization notes

- Block: `TxLaw.Rules.CP.AgeVerification`.
- Both gates are set to 18 (`Gate.admitsFromAge`): the button says "18 or older", and the vendor's check is taken to use the statute's age. The button fails on its method, not its age.
- Videos are the unit for "more than one-third". The statute names no unit (`oneThirdMeasure`).
- "Harmful to minors" is taken as found for the stated items.
- The LLC knows what it publishes (`knowingAndIntentional`).
- The 12 kept copies are counted as 12 instances. "Instance" is not defined.
- Not checked, because no claim could test it: what using the coworker adds to the civil penalty. § 129B.006(b) names § 129B.0045, but none of its three items counts a consent violation (`sourceViolationPenalty`). The Attorney General could still sue to enjoin it under § 129B.006(a).
- The user who made the video may face other law (for example Penal Code § 21.165, not modelled here).

## Plain-words duties

Read from the statute as amended through 2025. Not legal advice.

**Websites.** If you are a business that knowingly publishes or distributes material on a website, and more than one-third of it is sexual material harmful to minors:

- Make every visitor prove they are 18 or older with digital ID, or with a commercial age verification system that uses government ID or transaction records. A click-through button or a typed birthday is not on the list. A face scan is not named either, but Texas told the Supreme Court the law allows biometric methods, and the Court did not decide.
- Keep no identifying information. This binds your verification vendor too.
- § 129B.004 also asks for three health warnings (on the landing page and all advertisements) and a helpline notice (at the bottom of every page) in 14-point type or larger. A preliminary injunction bars the Attorney General from enforcing that part. It is not a final judgment, the words are still in the code, and whether it protects a business that was not a plaintiff is not settled by the opinions read; get advice before leaving them off.

**AI tools** (from September 1, 2025). If you are a business with a website that has a public tool for making sexual material of real, recognizable people, or that offers an app for making sexual material harmful to minors (of real people or not):

- Verify users' age. Where real people can be depicted, make sure anyone used as a source is 18 or older and agreed to the use of their face and body.
- Both duties fall away only if your terms, accepted before access, forbid making artificial sexual material of real people **and** you take technical steps to limit it.

**Outside the chapter:** bona fide news; internet providers, search engines and cloud providers that only carry other people's content.

**If you knowingly do not comply:** under this chapter only the Attorney General sues, in civil court. Up to $10,000 per day, $10,000 per retention instance, up to $250,000 more if a minor got in, plus an injunction and the State's attorney's fees. The chapter sets no penalty amount for missing warnings, and it creates no crime.
