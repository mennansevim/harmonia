# Product

<!-- impeccable:product-schema 1 -->

## Platform

adaptive

One Flutter app for iOS and Android with a single shared brand UI
(`lib/trainer/ui/kit.dart`, `docs/DESIGN_LANGUAGE.md`). The look does not
switch to Cupertino or Material per OS. Each OS still keeps its own
platform affordances: safe areas, back gesture and navigation, system
permission dialogs, Apple sign-in on iOS only, and store purchase sheets.

## Users

The app has two co-primary audiences, weighted equally:

- **General music learner:** a self-learner who wants ear, rhythm,
  musical memory and voice training as a daily habit (ADR-047: "as engaging
  as Duolingo, as professional as EarMaster").
- **Conservatory / music-exam candidate:** a student preparing for
  conservatory or music-school entrance exams, often without regular teacher
  support or practising at home between lessons.

Secondary audiences: choir auditionees, amateur singers, and choir members
and conductors through the separate Choir module. Paying users are students,
parents, private music teachers and music schools. Users under 13 use the app
without an account. Ages 13–17 need parental email consent for account
features.

## Product Purpose

Vocalart is a personal aural-skills and voice coach. The learner hears a
note, interval, rhythm or melody, answers or repeats it, sees exactly what
went wrong (note, octave or timing), and gets the next exercise
automatically. It is a teaching loop, not a test bank: micro-lesson → guided
perception → supported production → recall without hints → transfer → delayed
check. Success means the learner practises regularly and measurably improves
across four axes: Ear, Rhythm, Memory and Voice.

## Positioning

- Deterministic, honest measurement. Scores come from deterministic analysis,
  never from AI guesses. Unmeasured values stay unmeasured, invalid attempts
  produce no score, and a wrong octave never counts as success.
- Turkish-first teaching context (conservatory exam format, movable-do
  solfège), with English for the global store.
- A separate Choir module (conductor, parts, assignments, recordings) built
  around how real amateur choirs work. Neighbouring apps like Yousician,
  EarMaster and Simply Sing don't offer this.
- Real human educators write Plus feedback themselves. AI (`gpt-4o-mini`,
  backend only) only explains results or gives opt-in suggestions.

## Operating Context

- Short daily sessions (around 10 minutes), mostly at home. Headphones are
  recommended for reference playback, and the microphone is used for singing,
  clapping and the range test.
- Exercise flow: today's plan → prepare/headphone check → listen →
  sing/tap/clap → measurement → result with error explanation → retry or next
  → daily report.
- Acquisition hook: the voice range test and its 9:16 share card. These are
  measurement context, not a voice-type label or a talent ranking.
- Choir: invite-only module. The conductor sets up the choir, parts,
  reference audio and assignments, choristers send recordings (stored in the
  choir's own Google Drive), and the conductor listens and writes feedback.
  Supabase holds the metadata.
- Chord direction: pre-recorded 2/3/4-voice piano recordings play from a
  folder and the student repeats the voices one by one. Placeholders stay off
  until the user supplies and reviews the recordings.

## Capabilities and Constraints

- Training: note recognition, intervals, chords, scales and progressions
  (tap, measured), single-pitch singing, range test (microphone, indicative),
  clap rhythm, rhythm echo, melody echo, melody/rhythm dictation, degree mode,
  breathing, lessons/skill paths and a mock exam.
- Progress shows four axes that are never merged into one number. Rhythm and
  Memory mic rounds are recorded (ADR-049) but stay labelled "INDICATIVE · not
  verified on device" until real-device mic accuracy is proven. Mock,
  synthetic, microphone and unverified sources are never mixed.
- Physical-device pitch/onset accuracy has **not** been verified. Fake or
  synthetic tests don't count as passing device, microphone, educator or
  human holdout gates.
- Premium (ADR-042/043/047): continuation of lessons (the first stage of
  every skill is free) plus personal coaching. Target pricing is ₺99/month or
  ₺599.99/year, with a 7-day trial on yearly only. `salesEnabled` and
  `gateEnabled` are both off: nothing is sold or locked today. Mascot
  characters are sold separately. The Choir package is sold per choir and paid
  by the conductor. Plus (educator review) is not priced yet.
- Accounts: guest-first. Supabase auth with Apple (iOS), Google and email.
  Sentry stays a no-op without a DSN, and no PII is sent.
- Localization: English source strings with a Turkish catalog
  (`lib/l10n/catalogs.dart`). Both languages must render on every screen.
- Naming: the user-facing name is **Vocalart** (store id
  `com.mennansevim.vocalart`). The code, package and file formats keep the
  internal name Resonia.
- Not claimed: replacing a teacher or real rehearsal, guaranteeing an exam
  pass, assigning SATB voices from range alone, or using user voices to train
  models.

## Brand Commitments

- Name: Vocalart.
- Mascot: the default lovebird "Vocalart" (two wings, headset mic) is free.
  A roster of user-type characters is planned (`docs/MASCOT_PERSONAS.md`,
  `docs/MASCOT_ROSTER.md`); a character without approved artwork doesn't
  ship.
- Voice: plain, encouraging and honest. It says "not measured yet" rather
  than inventing a number, and it never labels a learner's talent or voice
  type from a single test.
- The current visual system lives in `docs/DESIGN_LANGUAGE.md` (DESIGN-30
  light sky/white/navy/blue; glass disc, piano, mascot, ThinkingOrbs and
  press/spring effects are kept). Visual decisions belong in that file or a
  future DESIGN.md, not here.

## Evidence on Hand

- Product and decision records: `PRODUCT_SPEC.md`, `DECISIONS.md`
  (ADR-021…049), `LEARNING_MODEL.md`, `GROWTH_ROADMAP.md`,
  `PRODUCT_PLAN_PERSONAL_CHOIR.md`, `COMPETITOR_RESEARCH.md`,
  `COMMERCIAL_BENCHMARK_2026-10.md`.
- Visual exports with sample data (not device verification) under
  `design-exports/`. Brand assets: `assets/brand/app_icon.png`,
  `assets/mascot/`.
- **Absent, do not fabricate:** user testimonials, real user counts,
  retention/conversion data, device-verified accuracy figures, educator
  endorsements, peer percentiles, store ratings, press, and final non-Turkish
  pricing.

## Product Principles

1. **Measure honestly or not at all.** Null and status values beat
   plausible-looking scores, and indicative values are always labelled.
2. **Teach, don't just test.** Every result points to the next useful step.
3. **One clear action per moment.** An exercise has one main thing to do and
   explanations sit behind an info affordance.
4. **Personal first, choir by invite.** Everyone shares voice, breath, ear and
   rhythm training. Choir features never get in the way of a solo learner.
5. **Respect the learner.** Many users are minors: no dark patterns, no
   pressure, privacy by default, and no upload without explicit action.

## Accessibility & Inclusion

- Audiences include minors (13–17 with parental consent, under 13 without an
  account) and adults 55+ in amateur choirs. Readable type and comfortable
  touch targets matter.
- Reduce Motion is honoured: infinite animations such as ThinkingOrbs have to
  respect it.
- Exercise outcomes can't rely on audio alone. Every result needs a visual and
  text explanation. Answer options must never give the answer away
  (for example, note colours aren't tied to quiz choices).
