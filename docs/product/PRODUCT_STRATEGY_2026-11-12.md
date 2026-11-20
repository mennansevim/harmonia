# Vocalart — Product strategy: vocal coaching + choir management

**Date:** 12 November 2026 · **Status:** proposal, awaiting approval. No production code, subscription configuration or design was changed.

**How this was produced**

- Repository audit: `lib/trainer/`, `lib/choir/`, `supabase/`, design exports under `design-exports/`, and the existing product documents (`PRODUCT_PLAN_PERSONAL_CHOIR.md`, `COMPETITOR_RESEARCH.md`, `COMMERCIAL_BENCHMARK_2026-10.md`, `ENGAGEMENT_RESEARCH_2026-11.md`, `docs/product/VOCALART_GROWTH_AUDIT_2026-11-09.md`, ADR-035/040/041).
- Competitor research: official sites and App Store listings fetched on 12 November 2026. Storefront and currency are stated per price.
- **Limits:** desk research only. No competitor app was installed or used with a paid account. The Vocalart screens were assessed from code and design exports, not from a fresh device walkthrough. Third-party price trackers are marked as such. Every price, tier and timeline proposed here is a hypothesis to test, not a forecast.

---

## 0. The short version

1. **The two halves are at opposite maturity.** Personal practice has a real curriculum and daily loop but nothing to sell yet. The choir module has an unusually deep *practise → record → feedback* loop but lacks the *logistics* layer (rehearsal calendar, attendance, announcements) that every choir competitor leads with.
2. **Keep the design and the information architecture.** Today · Exercises · (Choir) · Progress is right. The gains are in sequencing, labelling and a few missing surfaces, not in a redesign.
3. **Learning model: stay hybrid.** Goal-based entry + placement + per-skill ladders + a short daily route + a free library. Do not add a rigid global level system. Add goal *programmes* on top of the existing skill graph.
4. **Monetise the choir first, centrally.** One subscription per choir, paid by the conductor or the choir; singers never pay to do assigned work. A personal Vocal Pro subscription follows once educator-approved depth exists. This is Model C (hybrid), launched in two steps.
5. **First batch after approval:** rehearsal events with RSVP, a choir card on Today, a "ready for rehearsal" board for the conductor, an honest Exercises tab, and consented minimal analytics. No payment work in the first batch.

---

## 1. Current product assessment

### 1.1 What exists today (verified in code)

| Area | Exists | Evidence |
|---|---|---|
| Shell | Three tabs: Today, Exercises, Progress. Choir tab appears for people who said they sing in or lead a choir, or who already have one. Settings sits behind the profile button | `lib/trainer/home/home_shell.dart` |
| Onboarding | Six steps: welcome, name, goal, level, minutes, ready. Exits to home, first lesson or placement | `onboarding_flow.dart` (`enum Ob`) |
| Goals and level | Six practice goals (beginner, ear, voice, choir, stage, exam); three experience levels; "Find my level" placement | `daily_route.dart`, `placement.dart`, `placement_flow.dart` |
| Daily route | Breath → review cards → lesson → echo → voice, sized to 5/12/15 minutes. Steps are named, numbered and skippable; skipping writes no XP or streak | `daily_route.dart`, `today_steps.dart` |
| Curriculum | Note, interval, chord, scale trainers. Listen → Sing → Tell apart. 80% mastery per node. Spaced review cards | `curriculum.dart`, `trainers.dart`, `review_memory.dart` |
| Exercise library | Breath, Listen and sing, Melody echo, Rhythm echo, Clap the rhythm, Odd-metre (aksak) rhythm, How many voices. Search and categories. Some entries tagged EXPERIMENTAL, DRAFT or COMING SOON | `koro_hub.dart` |
| Voice | Listen-and-repeat range test (wrong octave is not a pass), mic check, live pitch tracker in the range test | `range_test.dart`, `range_ladder.dart` |
| Progress | Practice XP levels, streak, active days, last-7-days chart, first-try accuracy per listening skill, range card marked "draft measurement" | `stats_tab.dart` |
| Reminders | Local notifications with seven reminder kinds (review, streak, choir, come back, range, routine, weekly) | `reminder_planner.dart` |
| Choir, practice | Assignments with several pieces, MIDI or audio reference, bar range, due date, note. Mixer with own part forward, tempo 50–120%, loop. Five-step support ladder (listen → part in front → sing along → part faint → part missing) | `lib/choir/app/practice_screen.dart`, `part_ladder.dart` |
| Choir, recording | Accompanied take on one phone, headphone gate (speaker blocked, Bluetooth warning), manual alignment, listen back, submit. Takes are not scored | `take_screen.dart`, `take_controller.dart` |
| Choir, conductor | Create choir, new assignment from MIDI, per-part submission summary, listening queue, moment marks, feedback tags, voice note, accept or ask for a retake | `assignment_editor.dart`, `review_screen.dart` |
| Choir, bridge | Feedback tags offered to the singer as "Work on this" chips | design export `05_korist_odev.png`, `choir_text.dart` |
| Choir, library | Scores (PDF), rehearsal recordings, notes; search and filter | `library_screen.dart`, `resource.dart` |
| Choir, online | Supabase (Mumbai): sign-in by e-mail code, Apple, Google; 8-character invite code + QR; join request and approval; part assignment; section leader who forwards takes to the conductor; choir's own Google Drive as file store; account deletion; KVKK consent | `lib/choir/online/`, `supabase/`, ADR-041 |
| Bilingual UI | Turkish and English through `tr()` | `lib/domain/lang.dart` |

### 1.2 What does not exist (verified absent)

- **Payments.** No store product, no purchase package in `pubspec.yaml`. The membership screen is a preview with a disabled button and "Price not set yet".
- **Educator review (Plus).** Domain contracts only; no backend, no delivery.
- **Persisted analytics.** `ProductEvent` is an in-memory schema; nothing is stored or sent. D7/D30 cannot be measured today.
- **Choir logistics.** No rehearsal or concert calendar, no RSVP or attendance, no announcements, no push notifications (local reminders only), no calendar export.
- **In-app score reading.** PDFs open in an external viewer; no annotation.
- **Choir roles beyond two.** `ChoirRole` is conductor or singer, plus a `leadsPart` flag. No administrator or co-conductor; one conductor per choir (ADR-041).
- **Mic-scored singing as a headline feature.** Deliberately gated behind benchmark, VAD and device acceptance. The 2/3/4-part echo waits for the recorded piano files.

### 1.3 Honest read of where the product stands

- The choir loop is the most differentiated thing in the repository, and it does not depend on any unverified audio scoring.
- The personal side is strongest in ear training. "Vocal coach" is a promise the app cannot yet fully keep: there is one draft breath routine and no educator-approved warm-up sequence.
- Nothing has been validated with real users at scale. The first choir pilot (the owner's own choir, about 35 singers) is the nearest source of evidence.

---

## 2. UX strengths worth preserving

| Keep | Why it works |
|---|---|
| Cream canvas, aubergine hero card, lime accent, hard-shadow cards, Manrope | Distinct from the purple-gradient look of most competitors; already consistent across personal and choir screens |
| One hero card with one action on Today | Matches the pattern of the strongest consumer apps; low decision load |
| Named, numbered, skippable steps | Removes the "what will this make me do?" hesitation; skipping without penalty is rare and kind |
| Honest states: "Not measured", "Draft measurement", neutral "not sent" | Builds trust. Competitor reviews complain about voice-type results that change between runs (Simply Sing, TR App Store) |
| Headphone gate before accompanied recording | Prevents a bad take before it happens; no competitor description reviewed mentions this |
| Five-step part ladder | A structured answer to "can I hold my part alone?"; not found in any competitor description reviewed |
| Section leader forwards to conductor | Cuts the conductor's listening load, which is the main scaling risk of the model |
| Feedback tags that link to personal practice | The bridge between the two products already has a visible home |
| Choir tab only when relevant | Solo learners never see a "choir app" |

---

## 3. Competitor benchmarking

Research date for all rows: 12 November 2026.

### 3.1 Vocal education

| Product | Value proposition | Free vs paid | Verified prices | Recurring complaints | Source |
|---|---|---|---|---|---|
| **Simply Sing** | Sing songs adapted to your range | Range test free; songs behind subscription | US: Premium tiers $4.99–$89.99, unlabelled. TR: ₺149.99–₺3,499.99, unlabelled. Third-party: about $14.99–19.99/month, $59.99–89.99/year | "Appears free until you've given it your voice"; no free song; changing voice-type result | [App Store US](https://apps.apple.com/us/app/simply-sing-my-singing-app/id1592900217), [App Store TR](https://apps.apple.com/tr/app/simply-sing-my-singing-app/id1592900217), [Singing Carrots price guide](https://blog.singingcarrots.com/best-online-singing-courses-prices-2026-updated-guide/) |
| **Yousician** | Curriculum with real-time pitch and timing feedback, several instruments | Short free lessons; subscription | TR: Premium+ ₺279.99/month, ₺1,299.99/year; one instrument ₺52.99/month, ₺329.99/year. US (trackers): Premium+ $29.99/month, $139.99/year | Too expensive (TR review); free lessons too short; English only | [App Store TR](https://apps.apple.com/tr/app/yousician-learn-play-guitar/id959883039), [App Pricing Lab](https://apppricinglab.com/app/apple/959883039) |
| **Sing Sharp** | Real-time pitch, six training programmes, coach videos, AI mentor | Ads + membership | TR: 1 month ₺999.99, 1 year ₺2,299.99 (an older 1-year item at ₺1,499.99). US: 1 year $99.99, 3 months $39.99 | Only a yearly option; inappropriate ads; a request for maqam content | [App Store TR](https://apps.apple.com/tr/app/id772052329), [App Store US](https://apps.apple.com/us/app/id772052329) |
| **Vocal Image** (adjacent: speaking) | AI speaking coach, long quiz, early paywall | Limited free; weekly to yearly plans | TR: 1 month ₺229.99, 1 year ₺799.99–₺3,999.99. US: 1 month $12.99, 1 year $79.99–89.99 | 30 minutes of questions before any voice check; too much paywalled; billing disputes | [App Store TR](https://apps.apple.com/tr/app/vocal-image-ai-voice-coach/id1535324205), [Trustpilot](https://ca.trustpilot.com/review/vocalimage.app) |

Onboarding and lesson structure for these four were covered in the earlier screen-template study (`docs/research/2026-11-04-voice-coach-screen-template.md`); that study was also desk-based.

### 3.2 Choir management and rehearsal

| Product | Value proposition | Who pays | Verified prices | Notable features | Complaints | Source |
|---|---|---|---|---|---|---|
| **Chorilo** | All-in-one choir organisation | Choir, flat, any size | €10/month or €100/year per choir; sub-ensemble €33/year; 60-day free trial; purchase on the web only | Calendar with attendance, polls, annotated sheet music, practice sessions, voice trainer with real-time pitch from MusicXML | Not found | [Subscription help](https://custom.chorilo.com/en/help/ensembles/subscription-overview), [Features](https://www.chorilo.com/en/features) |
| **Choir Genius** | Membership database and admin suite | Choir | Conductor $22/month, Team $44, Executive $88 (annual billing); unlimited members on Conductor | Attendance, calendars, music library, riser placement, mailing lists, ticketing on higher tiers | Not reviewed | [Pricing](https://www.choirgenius.com/pricing) |
| **ChoirMate** | Set lists, files, calendar, polls | Singer individually, or a choir package | Premium $4.99 (US, period not shown). Choir package prices unpublished | Set lists, audio, sheet music, activity calendar, self-practice, polls; 4.8★ from 196 ratings | None quoted | [App Store US](https://apps.apple.com/us/app/choirmate/id1495545798) |
| **ChorusClass** | Multitrack rehearsal player | Individual | PLUS $2.49–3.99/month, PRO $7.99–8.49/month, PRO yearly $91.99 (AU listing, "$") | Mute/half-volume parts, loop, slow down, PDF view, chorus folders with admins | Playback stops after pause; slow loading; 4.5★ from 20 ratings | [App Store AU](https://apps.apple.com/au/app/chorusclass/id1120676185) |
| **Choir Player** | SATB tracks for a fixed song catalogue | Individual, per song | £1.99–£2.99 per song (GB) | Solo a part, loop sections, speed, key change, record into the mix | Bass too quiet; wants piano not backing track; leaders cannot buy for the group; 3.4★ from 17 ratings | [App Store GB](https://apps.apple.com/gb/app/choir-player-learn-practice-perform/id1139783014) |
| **VocalCentric** | Choir planning + stems + AI vocal feedback + director approval | Individual or seat packs | Seats: 10 for $39.99, 25 for $94.99, 50 for $179.99, 100 for $339.99; "Premium Choir 35" $139.99 (US; periods not shown) | Submissions, AI feedback on pitch/rhythm/tone, roles, notifications | No ratings yet | [App Store US](https://apps.apple.com/us/app/id6739209305) |
| **Chorus Connection** | Admin suite | Choir, per user | Prices not shown on the page; free tier excludes payments and ticketing | — | — | [Pricing](https://chorusconnection.com/pricing) |
| **cori** | Choir app with AI feedback while singing | Unverified | Unverified; store text mentions a 30-day free trial for the whole choir | Own part louder, stylus annotations, calendar | Unverified | [Google Play](https://play.google.com/store/apps/details?id=app.cori.android) |
| **Choirhub** | Admin with QR check-in | Choir | Unverified (a non-official page lists 49 per month per choir) | QR attendance | Unverified | — |

### 3.3 What the market shows

- **Three clusters.** Consumer vocal coaches (song- or programme-led, hard paywall right after the range test). Choir admin suites (logistics-led; practice is an afterthought). Rehearsal players (part mixing, loop, tempo; no management).
- **A fourth cluster is forming.** VocalCentric, cori and Chorilo's voice trainer combine choir logistics with machine pitch feedback. That is the direct competition for the combined product, and they lead with AI scoring claims.
- **Choir pricing is per choir and low.** €100–$264 a year covers a whole choir on the admin suites. Per-singer subscriptions exist only on the rehearsal players, and one of their users explicitly asks for leader-pays.
- **Consumer vocal pricing in Turkey is wide.** Roughly ₺330–₺3,500 a year, with the best-known brand (Yousician Premium+) at ₺1,299.99.
- **The loudest consumer complaint is the paywall ambush**, not the price itself.

### 3.4 Feature matrix

Effort: S ≤ 2 days, M ≤ 1 week, L > 1 week (single developer). "Sources reviewed" means the listings above, not hands-on use.

| Feature | Vocalart today | Competitors | User value | Strategic weight | Effort | Recommendation |
|---|---|---|---|---|---|---|
| Rehearsal and concert calendar | No | Chorilo, Choir Genius, ChoirMate, cori | High | High, table stakes | M | **Build** |
| RSVP and attendance | No | Chorilo, Choir Genius, Choirhub (QR) | High for conductor | High | M | **Build** (RSVP first, check-in later) |
| Announcements | No | Chorilo, Choir Genius, ChoirMate | Medium | Medium | S–M | Build minimal, one-way |
| Push notifications | Local only | Most | High | High | M + Apple/Firebase setup | Build after calendar |
| Part mixer, tempo, loop | Yes | ChorusClass, Choir Player | High | Parity | — | Keep |
| Structured part-independence ladder | Yes | Not found | High | **Differentiator** | — | Keep, make progress persistent |
| Accompanied take + conductor feedback | Yes | VocalCentric | High | Differentiator | — | Keep |
| Section-leader triage | Yes | Not found | High for conductor | Differentiator | — | Keep |
| Feedback tag → personal exercise | Partly | Not found | High | **Core synergy** | S–M | Finish |
| Conductor readiness dashboard | Per-part submission counts only | Choir Genius "music learning tracking" (Team tier) | High | High | M | **Build**, self-reported and labelled so |
| In-app PDF viewer | No (external) | Chorilo, ChorusClass, cori | Medium | Medium | M | Build viewer; annotations later |
| Synced annotations | No | Chorilo, cori | Medium | Low now | L | Later |
| AI pitch scoring of choir takes | No (gated) | VocalCentric, cori, Chorilo | Uncertain | Risky | L + benchmark | **Do not ship before the audio gates**; offer as optional, diagnostic |
| Calendar export (ICS) | No | Common | Medium | Low | S | Quick win after calendar |
| Ticketing, donations, store, riser charts | No | Choir Genius | Low for target choirs | Low | L | **Reject** |
| Chat | No | Chorilo | Low (WhatsApp exists) | Low | L | Reject; announcements are enough |
| Song catalogue sung to your range | No | Simply Sing | High for hobby singers | Off-strategy, licensing | L + licences | Reject for now |
| Goal programmes over a skill graph | Goals exist, programmes do not | Yousician paths, Sing Sharp programmes | High | High for Vocal Pro | M + content | Build with educator |
| Educator-approved warm-ups | One draft breath routine | Sing Sharp, Vocal Image | High | Needed to say "vocal coach" | M + educator | Build |
| Spaced review | Yes | Rare in this category | Medium | Differentiator | — | Keep |
| Family or multi-profile | No | Simply, Yousician | Low now | Low | L | Later |

---

## 4. Screen-by-screen usability opportunities

Small changes first. Each row: problem → evidence → change → benefit → effort → validation.

| # | Screen | Current problem | Evidence or principle | Proposed change | Expected benefit | Effort | How to validate |
|---|---|---|---|---|---|---|---|
| U1 | Onboarding "ready" | A "Your plan is ready" summary sits between the user and the first exercise | Earlier screen-template study: first exercise straight after onboarding; Vocal Image reviewers quit before reaching value | Make "Start the first session" the single primary action; fold the summary into the first step's header | Shorter time to first completed exercise | S | Time from first open to first finished exercise, before/after, in the usability protocol |
| U2 | Onboarding role | Choir members and conductors enter the same flow as solo learners, then must find the join path | Jobs differ: a singer invited by a conductor wants the assignment, not a goal quiz | If the app is opened from an invite link or QR, go: sign in → join → part → first assignment. Offer personal setup afterwards | Higher invite acceptance | M | Invite sent → joined → first assignment opened, from server timestamps |
| U3 | Today | A choir singer's most urgent item (due assignment, next rehearsal) competes with the personal route | Contextual priority; design export `01_bugun_son_tarih.png` already shows a due-date card | One "Choir this week" card above the route when a deadline or rehearsal is within 7 days: next rehearsal, due assignment, one action | Choir tasks are not missed; personal route stays intact | S–M | Share of assignments opened from Today; on-time submissions |
| U4 | Exercises | EXPERIMENTAL, DRAFT and COMING SOON entries sit beside finished ones | Unfinished work lowers perceived quality; earlier audit made the same point | Group them under a collapsed "Lab" section at the bottom; keep the honest labels there | Cleaner first impression without hiding the truth | S | First-click test: can a new user pick an exercise in under 10 seconds? |
| U5 | Exercises | No filter by goal or time | Growth audit WIDE-02; discoverability | Add two filter chips to the existing row: "5 min" and "For my goal" | Faster choice | S | Search and filter usage; exercise start rate from the tab |
| U6 | Progress | XP titles (Master, Virtuoso) can read as certified ability | Growth audit finding 6 | Caption the card "Practice level" and add one line: "Counts practice, not skill" | Prevents a false claim | S | Five-user comprehension check |
| U7 | Progress | Listening accuracy, voice work and choir work are mixed in one scroll | Hierarchy | Three sections with the existing cards: Listening, Voice, Choir (choir only when a member) | Clearer story of progress | S–M | Users can say what improved this week |
| U8 | Session end | Not reviewed in depth here | Single focus at the end of a session | One result line, one sentence, two buttons (Again / Next); confirm against `session_end.dart` before changing | Fewer exits to home mid-route | S | Share of routes completed in one sitting |
| U9 | Membership | Three tabs (Premium, Plus, Choir) for things that cannot be bought | Subscription clarity (Apple 3.1.2(c)) | After the pricing decision: two cards only (Vocal Pro, Choir Pro). Until then leave as is | Removes overlap before launch | S | Five-user test: "what do you get, who pays?" |
| U10 | Conductor workspace | Creating a weekly assignment starts from zero each time | Task speed | "Repeat last assignment" that copies pieces, parts and note, with a new due date. Check first whether a copy path already exists | Shorter assignment creation | S | Time to create an assignment |
| U11 | Conductor assignment view | Counts show sent/accepted, not who still needs a nudge | Conductor's weekly job | Per-part row expands to names with neutral states; one "Remind" action per part | Less chasing on WhatsApp | M | Reminders sent; late submissions |
| U12 | Listening queue | 30 singers × about 1.5 minutes is about 45 minutes per assignment | `PRODUCT_PLAN_PERSONAL_CHOIR.md` workload estimate | Playback at 1.25×, jump to next take on decision, "listen to a sample of each part" | Sustainable conductor load | S–M | Listening minutes per assignment; unheard takes |
| U13 | Singer practice screen | Ladder progress is not saved | Engagement research §4.7 | Persist the highest step reached per piece; show it on the piece card | Visible progress; feeds the readiness board | S–M | Share of singers reaching step 5 before the due date |
| U14 | Library | PDFs leave the app | Flow continuity | In-app PDF view with page memory; keep "open in…" | Score and audio in one place | M | Opens per singer per week |
| U15 | Empty states | Choir tab for a conductor with no singers yet | First-run guidance | Three-step checklist: invite singers → connect Drive → create first assignment | Faster choir activation | S | Choir created → first assignment published |
| U16 | Accessibility | Text scale capped at 2×; no manual VoiceOver pass recorded | Growth audit WIDE-04 | Manual VoiceOver pass on Today, an exercise, and the choir take flow | Real access, not test-only | M | Task completion with VoiceOver |

Not recommended: changing the palette, the tab count, card shapes or typography. None has a reasoned benefit.

---

## 5. Learning experience and progression model

### 5.1 Models compared

| Model | Beginners | Intermediate | Advanced | Choir members | Verdict |
|---|---|---|---|---|---|
| Structured beginner-to-advanced course | Clear path | Forced through known material | Bored, leave | Irrelevant to this week's repertoire | Not as the only model |
| Fully adaptive | Opaque | Good if measurement is reliable | Good | Needs reliable scoring | Not yet: listening is measured reliably, voice production is not |
| Goal-based programmes | Motivating | Motivating | Useful (exam, stage) | Useful (rehearsal prep) | **Adopt as the outer layer** |
| Short daily session | Strong habit | Strong | Acceptable | Strong | **Keep** (exists) |
| Technique modules | Needs guidance | Good | Good | Good for tagged weaknesses | Keep inside the skill graph |
| Open exercise library | Overwhelming alone | Good | Preferred | Good | **Keep** (exists) |
| Hybrid guided + self-directed | Good | Good | Good | Good | **Recommended** |

### 5.2 Recommendation: per-skill ladders, goal programmes, test-out

Vocalart already has the right skeleton. Strengthen it rather than replace it.

1. **No global level.** A learner can be advanced in rhythm and a beginner in intervals; the existing per-skill ladders and `LEARNING_MODEL.md` already say so.
2. **Goal programmes as the outer layer.** A programme is an ordered selection from the existing skill graph, four to six weeks long, with named milestones. Candidates: "First steps", "Ear for choir singers", "Conservatoire ear prep", "Stage and speech". Only the first two have enough content today; the others need educator material.
3. **Test-out everywhere.** "Find my level" exists. Add a short test-out at the start of each skill and each programme so that experienced users skip ahead.
4. **Milestones are evidence, not XP.** "Holds a major third unaided on a new starting note" is a milestone. XP stays a habit counter.
5. **The daily route draws from the programme, review cards and choir assignments**, in that order of urgency when a choir deadline is close.
6. **Choir members get a generated "rehearsal prep" route**: short warm-up → the tagged weakness from the last feedback → the assigned piece at the singer's current ladder step.

How it appears in the existing UI: the Today hero keeps its shape. Its eyebrow line names the programme and week ("Ear for choir singers · week 2"). The Progress tab gains one programme card with milestones. Settings › Practice goal becomes the place to switch programme.

### 5.3 Curriculum areas and where professional input is required

| Area | State | Needs a vocal educator before shipping |
|---|---|---|
| Initial range assessment | Exists; draft measurement; selects practice register only | Wording of "this is not your voice type" |
| Goals and experience | Exists | — |
| Breath and warm-up | One draft 4/2/6 routine | **Yes**: patterns, durations, a no-hold alternative, warm-up sequences |
| Pitch accuracy, ear training | Strongest area | Review of difficulty order |
| Rhythm and coordination | Exists, including aksak | Review |
| Vocal technique, expression | Not present | **Yes**; do not automate judgement |
| Harmony and ensemble | Part ladder; "How many voices" | Review; the 2/3/4-part echo waits for recordings |
| Practice recommendations | Rule-based suggestions | — |
| Milestones | Proposed | Educator agrees the wording |
| Adaptive difficulty | Listening only | — |
| Safe practice boundaries | Skip and stop exist | **Yes**: stop-on-discomfort copy, rest guidance. No health claims |

---

## 6. Choir management workflow improvements

### 6.1 Journeys today

**Conductor:** create choir ✅ → invite (code/QR, approval) ✅ → upload repertoire (MIDI, PDF, audio to Drive) ✅ → organise parts ✅ (SATB-style parts, section leader) → schedule rehearsal ❌ → assign homework ✅ → review preparation ◐ (submission counts and listening queue; no readiness view).

**Singer:** join ✅ → part ✅ (conductor confirms) → see next rehearsal ❌ → open repertoire ✅ (PDF leaves the app) → practise ✅ → submit ✅ → track progress ◐ (feedback visible; ladder progress not saved).

### 6.2 By role

| Role | Main unmet need | Proposal |
|---|---|---|
| Conductor | "Who is ready for Thursday?" | Readiness board per piece and part: sent, accepted, self-marked ready. Self-report is labelled as self-report |
| Conductor | Scheduling and absences | Events (rehearsal, concert) with RSVP: coming / not coming / maybe, optional note |
| Administrator | Does not exist as a role | Add an "organiser" permission for events, members and announcements, without access to recordings. Requires SQL, `ChoirAccess` and tests to change together |
| Section leader | Triage exists | Add part-level reminder and part-level readiness |
| Singer | One place for "what do I do before the next rehearsal?" | Event page: date, place, pieces on the programme, my status per piece, one practise action |

### 6.3 Candidate features, assessed

| Candidate | Decision | Reason |
|---|---|---|
| Configurable voice parts | Check `ChoirPart` coverage (divisi, SSAA, TTBB); extend if fixed | Many Turkish choirs are polyphonic with divisi |
| Events + RSVP | **Build first** | Largest gap against every choir competitor |
| Attendance check-in | After RSVP | Conductor marks present/absent on the event; QR is unnecessary at 35 people |
| Programme per event, repertoire readiness | **Build** with events | Turns the assignment data into "are we ready for the concert?" |
| Contextual notifications | Local reminders now; push later | Push needs APNs/FCM setup and a privacy-label update |
| Calendar export | Small follow-up | One ICS link per choir |
| In-app PDF | Build viewer | Annotation later, only if conductors ask |
| Playback speed and loop | Exists for MIDI | Audio time-stretch is a separate spike |
| Homework deadlines | Exists | Add neutral "late" state |
| Chat, ticketing, finance | Reject | Outside the product's reason to exist |

### 6.4 Privacy, rights, access

- Takes stay visible only to part-mates, the section leader and, once forwarded, the conductor (ADR-041). The readiness board must not expose audio or individual pitch data.
- Attendance is personal data: visible to conductor and organiser; a singer sees only their own.
- Reference files already carry a rights declaration. Keep it mandatory; do not ship or share any catalogue.
- Minors: adult choirs only in the pilot (earlier decision K4). A children's choir needs a guardian-consent path first.
- Data is hosted in Mumbai; the KVKK cross-border basis still needs a lawyer's confirmation (open item in `CURRENT_ROADMAP.md`).

---

## 7. Premium packaging and subscription strategy

### 7.1 Models compared

| | A · Individual freemium | B · Separate vocal and choir plans | C · Hybrid ecosystem | D · Choir plan with sponsored seats |
|---|---|---|---|---|
| Who pays | Each user | User for vocal; choir for choir | Same as B, plus optional bundle | Choir pays for the choir and may buy Vocal Pro seats for members |
| Who gets access | Payer | Payer; whole choir | Payer; whole choir | Whole choir; sponsored members |
| Free | Core practice | Core practice; joining a choir | Core practice; joining; a small free choir | As C |
| Conversion friction | High for singers told to pay to do homework | Low for singers | Low | Low, but a harder sale to the choir |
| Retention | Individual habit only | Choir season anchors retention | Strongest: season + habit | As C |
| Complexity | Low | Medium | Medium–high if a bundle exists at launch | High |
| Fit with evidence | Contradicts choir-pays market norm and the Choir Player review | Matches the market | Matches the market and the product's synergy | No demand evidence yet |

### 7.2 Recommendation

**Model C, launched in two steps, without a bundle at first.**

1. **Step 1 — Choir Pro (per choir).** Paid by the conductor or the choir. Every member uses all choir features free. Its value does not depend on unverified scoring, and the market already pays per choir.
2. **Step 2 — Vocal Pro (per person).** Launch when at least two educator-approved programmes and a warm-up set exist. Until then personal practice stays free, as the app says today.
3. **Bridge, not bundle.** The conductor of a Choir Pro choir receives Vocal Pro at no charge (one person per choir). A choir-sponsored seat pack (Model D) is an experiment for later, only if pilots ask.
4. **Plus (educator review)** stays outside this packaging until the HUM gates close.

Why users would pay:

- **Choir Pro:** one place replaces WhatsApp voice notes, shared-drive folders and a spreadsheet; the conductor hears every part with less effort; singers arrive prepared.
- **Vocal Pro:** structure and depth — programmes, full ladders, long-term progress. Not the unlocking of basics.

### 7.3 Entitlement matrix (proposal)

| Capability | Free | Vocal Pro | Choir Free | Choir Pro |
|---|---|---|---|---|
| Daily route, breath, range test, mic check | ✅ | ✅ | — | — |
| Foundation tiers of every skill | ✅ | ✅ | — | — |
| Advanced tiers, goal programmes, custom practice | — | ✅ | — | — |
| Review cards | Daily cap | Unlimited, with mistake carry-over | — | — |
| Progress | Last 7 days | Full history, weekly report | — | — |
| Accessibility, stop/skip, data export and deletion, measurement quality | ✅ always | ✅ | ✅ | ✅ |
| Join a choir, do assigned work, record, receive feedback | ✅ always | ✅ | ✅ | ✅ |
| Choir size | — | — | Up to 12 members | 40 or 80 by tier |
| Events, RSVP, announcements | — | — | ✅ | ✅ |
| Active assignments | — | — | 1 at a time | Unlimited |
| Listening queue, voice notes, section leaders | — | — | ✅ | ✅ |
| Readiness board, attendance history, reminders per part | — | — | — | ✅ |
| Storage | — | — | Choir's own Drive | Choir's own Drive |

Rules: a singer never needs a personal subscription for assigned work. A lapsed Choir Pro falls back to read-only above the free limits; nothing is deleted. Nothing that is a paid feature for an existing payer is removed (Apple 3.1.2(a)).

### 7.4 Trial, upgrade, downgrade

- Choir Pro: 30-day full trial for a new choir without a payment method, matching the category (Chorilo 60 days, cori 30 days per store text).
- Vocal Pro: 7-day trial on the annual plan only; the end date, renewal price and cancel path shown before purchase (already promised on the membership screen).
- One subscription group per product so that a user cannot hold two variants (3.1.2(b)).
- No paywall before the first completed exercise. This is the direct answer to the most common competitor complaint.

### 7.5 Apple requirements checked (guidelines fetched 12 November 2026)

| Rule | Consequence |
|---|---|
| 3.1.1 — unlocking features in the app requires in-app purchase | Vocal Pro must be an auto-renewable subscription through StoreKit |
| 3.1.2(a) — ongoing value, ≥ 7 days, all devices | Both plans qualify; entitlement must follow the account |
| 3.1.2(c) — say clearly what the price buys | Two cards, plain language |
| 3.1.3(b) — multiplatform services | A choir plan bought on the web may be used in the app **only if it is also offered as in-app purchase** |
| 3.1.3(c) — enterprise services | Applies only when selling solely to organisations. Vocalart also sells to consumers, so do not rely on it without legal advice |
| 3.1.1(a) / 3.1.3 — no steering | Outside entitled storefronts the app may not link to or promote web purchase. Whether the Turkish storefront is entitled was not verified |
| Small Business Program | 15% commission under $1M proceeds (secondary sources; confirm on Apple's page) |

Practical route: sell Choir Pro both as in-app purchase (bought by the conductor, entitlement stored on the choir in Supabase) and on the web for choirs that need an invoice; never mention the web option inside the iOS app. A purchase by one account that benefits other members has store precedent (VocalCentric seat packs are listed as in-app purchases), but App Review acceptance is not guaranteed. **A lawyer or Apple developer support should confirm before implementation.**

### 7.6 Cost structure (what is known)

| Cost | Status |
|---|---|
| Store commission | 15% under the Small Business Program, to be confirmed |
| VAT (Turkey) | 20%, as used in the earlier model; other Turkish digital taxes not verified |
| File storage | The choir's own Google Drive: no storage cost to Vocalart |
| Audio streaming | Passes through a Supabase Edge Function: bandwidth cost grows with listening. **Not measured** |
| Supabase, Resend, domain | Fixed monthly costs; current plan and limits not recorded in the repository |
| AI | `gpt-4o-mini` for explanations only, server-side; not in use |
| Educator review | Modelled in `human_review_capacity.dart`; no real data |
| Support | Not estimated |

Illustrative contribution, using the repository's earlier method (VAT 20%; no other costs):

| Item | Price incl. VAT | Excl. VAT | After 15% store fee | After ~3% web fee |
|---|---:|---:|---:|---:|
| Choir Pro ₺599/month | 599.00 | 499.17 | 424.29 | 484.19 |
| Vocal Pro ₺899.99/year | 899.99 | 749.99 | 637.49 | — |

These are arithmetic, not forecasts. No conversion, churn or revenue estimate is offered because there is no data to base one on.

---

## 8. Pricing scenarios

All figures are hypotheses for willingness-to-pay interviews. Anchors: Chorilo €100/year per choir; Choir Genius $264/year; Yousician Premium+ ₺1,299.99/year and one-instrument ₺329.99/year in Turkey; Sing Sharp ₺2,299.99/year; Simply Sing about $59.99–89.99/year in the US; the repository's earlier ₺999/month choir hypothesis.

| | Accessible (market entry) | **Balanced (recommended)** | Premium positioning |
|---|---|---|---|
| **Vocal Pro, Turkey** | ₺99.99/month · ₺599.99/year | **₺149.99/month · ₺899.99/year** | ₺249.99/month · ₺1,499.99/year |
| **Vocal Pro, international** | $4.99/month · $29.99/year | **$7.99/month · $49.99/year** | $12.99/month · $79.99/year |
| **Choir Pro, Turkey, up to 40** | ₺399/month · ₺3,999/year | **₺599/month · ₺5,999/year** | ₺999/month · ₺9,999/year |
| **Choir Pro, Turkey, up to 80** | ₺599/month · ₺5,999/year | **₺999/month · ₺9,999/year** | ₺1,499/month · ₺14,999/year |
| **Choir Pro, international, up to 40** | $9.99/month · $99/year | **$14.99/month · $149/year** | $29/month · $290/year |
| **Choir Pro, international, up to 80** | $14.99/month · $149/year | **$24.99/month · $249/year** | $49/month · $490/year |

Reasoning for the balanced column:

- **Vocal Pro, Turkey:** below the category's best-known brand (₺1,299.99) while the content is narrower; above the one-instrument tier because of Turkish content and the choir bridge.
- **Choir Pro, Turkey:** ₺5,999 a year for a 35-voice choir is about ₺171 per singer per year. The earlier ₺999/month hypothesis becomes the large-choir tier.
- **Choir Pro, international:** above Chorilo's flat €100 because of the practice and feedback loop, below Choir Genius's $264 because the admin suite is thinner.
- **Turkey and international are priced separately**, by storefront, not by conversion.

What must be tested before any price is set: three to five conductor interviews with a direct payment question; whether Turkish amateur choirs have a budget holder at all; whether a university or municipality choir needs an invoice (which forces the web route).

---

## 9. Professional feature opportunities

### Essential (needed to be competitive)

| Feature | How it appears in the existing UI |
|---|---|
| Events with RSVP | A new "Rehearsals" row in the choir workspace, same card style as Library. Event page uses the assignment page layout: date chip in lime, programme list, three RSVP buttons |
| Choir card on Today | Lime card above the route, same shape as the conductor's "Listening queue" card |
| Readiness board | Extends the existing per-part summary on the assignment page with a third count, "ready", and expandable names |
| Announcements | One pinned text card at the top of the choir workspace; conductor edits in place |
| Push notifications | No new screen; a row in Settings › Notifications |
| Educator-approved warm-ups | Additional entries in the existing Warm-up category |

### Differentiating (reasons to choose Vocalart)

| Feature | How it works |
|---|---|
| **Rehearsal prep route** | Two days before an event, the Today route becomes: warm-up → tagged weakness → assigned piece at the singer's ladder step. Built only from data the app already has |
| **Feedback tag → personal exercise** | Finish the existing "Work on this" chips: each tag opens a fixed, hand-mapped exercise. No automatic diagnosis |
| **Persistent part ladder** | The five steps become a per-piece progress line on the piece card and feed the readiness board |
| **Conductor insight without surveillance** | The board shows states and self-reports per part; no audio, no pitch numbers, no ranking of singers |
| **Goal programmes** | See §5.2 |
| **Turkish repertoire skills** | Aksak rhythm exists; extend with educator content |

### Experimental (validate first)

| Idea | Gate |
|---|---|
| Optional pitch analysis of an assigned passage | Audio benchmark, VAD and bleed test must pass. Diagnostic only, source-labelled, conductor can override. No accuracy claim before evidence |
| Hard-bar heat map for the conductor | Depends on the item above and a human holdout |
| Choir-sponsored Vocal Pro seats | Demand from pilot choirs |
| Live rehearsal mode (score synced to all devices) | Server work; conductor demand |
| Home-screen widget | Native work; owner approval for a new dependency |

---

## 10. Measurement

### 10.1 Minimum instrumentation

- **Choir funnel needs no new client telemetry.** Membership, assignment, submission and feedback timestamps already live in Supabase. Add events and RSVP and the choir metrics below can be computed server-side.
- **Personal funnel needs consent and persistence.** Today's events are in-memory. Minimum: an opt-in research toggle, an anonymous install ID, and local persistence of a small event set with explicit, consented upload. Until then, no D7/D30 number exists and none should be quoted.

### 10.2 Events and success criteria

Targets are starting hypotheses to be replaced by the first measured baseline.

| Metric | Definition | Events | Initial target |
|---|---|---|---|
| Onboarding completion | Finished `Ob.ready` ÷ started | `onboarding_started`, `onboarding_finished` | Baseline first |
| Time to first exercise | First open → first `exerciseFinished` | existing `appOpened`, `exerciseFinished` | Under 3 minutes in moderated tests |
| First-week activation | ≥ 3 practice days in days 0–6 | `route_step_finished` with date | Baseline first |
| Weekly active practitioners | Users with ≥ 1 valid finished exercise in the week | as above | Trend |
| Route completion | Routes with all steps done ÷ routes started | `route_started`, `route_finished`, `route_step_skipped` | Baseline first |
| Invite acceptance | Approved members ÷ invite codes redeemed | server | ≥ 80% in the pilot choir |
| Time to create an event or assignment | Editor opened → published | server + one client timer | Under 2 minutes for a repeat assignment |
| Homework completion | Singers who submitted ÷ assigned, by due date | server | Pilot baseline |
| Readiness before rehearsal | Singers "ready" ÷ part size at event time | server | Pilot baseline |
| Conductor load | Listening minutes per assignment; unheard takes | server + player timer | Falling week on week |
| D7, D30 | Return on day 7 / 30 after install | consented install ID | Not measurable until consented analytics exist |
| Trial → paid, churn | Store reports | App Store Connect | After launch |
| Satisfaction | Five-question survey to pilot conductor and singers; "better than WhatsApp?" | manual | Qualitative |

Guardrails: opening the app, playing a demo or an invalid recording never counts as practice. Completion is not learning; delayed unseen checks measure learning separately.

---

## 11. Prioritisation

Scores 1–5; effort and risk are inverted (5 = small, safe). Confidence reflects the strength of the evidence above.

| Candidate | Pain | Reach | Compet. | Revenue | Retention | Effort | Risk | Confid. | Total |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Events + RSVP | 5 | 4 | 5 | 4 | 4 | 3 | 4 | 4 | 33 |
| Choir card on Today | 4 | 4 | 3 | 2 | 4 | 5 | 5 | 4 | 31 |
| Readiness board + saved ladder | 4 | 4 | 4 | 4 | 4 | 3 | 4 | 3 | 30 |
| Exercises "Lab" grouping | 3 | 5 | 2 | 1 | 2 | 5 | 5 | 4 | 27 |
| First exercise straight after onboarding | 4 | 5 | 4 | 2 | 4 | 4 | 4 | 3 | 30 |
| Repeat last assignment | 4 | 2 | 2 | 2 | 3 | 5 | 5 | 3 | 26 |
| Consented analytics | 2 | 5 | 1 | 3 | 3 | 3 | 3 | 5 | 25 |
| Feedback tag → exercise (finish) | 3 | 3 | 4 | 3 | 4 | 4 | 4 | 3 | 28 |
| Push notifications | 4 | 4 | 4 | 2 | 4 | 3 | 3 | 4 | 28 |
| In-app PDF viewer | 3 | 4 | 3 | 2 | 2 | 3 | 4 | 3 | 24 |
| Goal programmes | 3 | 4 | 4 | 4 | 4 | 2 | 3 | 3 | 27 |
| Educator-approved warm-ups | 4 | 4 | 4 | 4 | 3 | 2 | 3 | 3 | 27 |
| Choir Pro purchase flow | 1 | 2 | 3 | 5 | 2 | 2 | 2 | 3 | 20 |
| Vocal Pro purchase flow | 1 | 4 | 3 | 4 | 2 | 2 | 2 | 2 | 20 |
| AI pitch scoring of takes | 2 | 3 | 4 | 3 | 3 | 1 | 1 | 1 | 18 |
| Ticketing, chat, store | 1 | 1 | 2 | 1 | 1 | 1 | 2 | 4 | 13 |

### Roadmap

**Quick wins** — U1, U4, U5, U6, U10, U15, choir card on Today.

**High-impact** — events + RSVP, readiness board with saved ladder, push, feedback-tag exercises, consented analytics, in-app PDF.

**Strategic** — goal programmes, educator-approved warm-ups, Choir Pro, Vocal Pro, organiser role.

**Later or rejected** — AI scoring of takes (gated), synced annotations, live rehearsal mode, family plans, song catalogue, ticketing, chat, finance.

### 30 / 60 / 90 days

External work (pilot choir, educator, lawyer, device tests) sets the pace; code alone does not close these gates.

| Window | Product | External |
|---|---|---|
| **Days 1–30** | Events + RSVP; choir card on Today; saved ladder + readiness board; quick wins U1, U4, U6, U10, U15; analytics consent and event set | Start the 35-singer pilot; three to five conductor interviews with the payment question; begin educator sourcing for warm-ups |
| **Days 31–60** | Push notifications; feedback-tag exercises; in-app PDF; attendance marking; listening-queue speed and sampling; first goal programme with test-out | Pilot weeks 3–6: measure homework completion, readiness, conductor minutes; lawyer on KVKK transfer and the Apple purchase route |
| **Days 61–90** | Choir Pro entitlement on the server, trial, in-app purchase and web checkout; membership screen reduced to two cards; educator-approved warm-up set; second programme | Price decision from interviews and pilot; App Store privacy labels and review; second pilot choir |

Vocal Pro is deliberately after day 90.

---

## 12. First implementation batch (after approval)

Small, testable, no payment work, no change to audio scoring, tolerances or rubrics.

| # | Item | Scope | Acceptance |
|---|---|---|---|
| B1 | Rehearsal and concert events with RSVP | Domain model, SQL with role-checked functions and RLS, `ChoirAccess` rules, fake backend, conductor editor, singer event page | pgTAP, Deno and Dart tests change together; a non-member sees nothing; a singer sees only their own RSVP |
| B2 | Choir card on Today | Next event and nearest due assignment within 7 days; one action | Hidden for non-members; widget tests in Turkish and English |
| B3 | Saved ladder step + readiness board | Persist highest `PartStep` per piece; "ready" self-mark at step 5; per-part counts for the conductor | Labelled as self-report; no audio or score exposed |
| B4 | Exercises "Lab" grouping and "Practice level" caption | Presentation only | No exercise lost; existing tests updated |
| B5 | Onboarding ends in the first exercise | Reorder the final step only | Stored onboarding state stays compatible |
| B6 | Analytics consent and persisted event set | Opt-in toggle, anonymous ID, local store; no upload yet | Off by default; delete-my-data clears it |

In parallel, outside the code: the pilot, the conductor interviews, and the legal questions in §7.5.

---

## 13. Decisions needed from the owner

1. Approve the direction: choir first, paid per choir, singers free.
2. Approve batch B1–B6, or reorder it.
3. Choose the pricing scenario to take into conductor interviews.
4. Confirm whether an "organiser" role is wanted (it changes the single-conductor decision in ADR-041).
5. Authorise push notifications (APNs/FCM setup and a privacy-label change).
6. Name the educator who will approve warm-ups and programme milestones.

## Sources

Vocal: [Simply Sing US](https://apps.apple.com/us/app/simply-sing-my-singing-app/id1592900217) · [Simply Sing TR](https://apps.apple.com/tr/app/simply-sing-my-singing-app/id1592900217) · [Simply Sing help](https://sing-help.hellosimply.com/en/articles/11112159-subscribe-to-simply-sing) · [Yousician TR](https://apps.apple.com/tr/app/yousician-learn-play-guitar/id959883039) · [Yousician price tracker](https://apppricinglab.com/app/apple/959883039) · [Sing Sharp TR](https://apps.apple.com/tr/app/id772052329) · [Sing Sharp US](https://apps.apple.com/us/app/id772052329) · [Vocal Image TR](https://apps.apple.com/tr/app/vocal-image-ai-voice-coach/id1535324205) · [Vocal Image Trustpilot](https://ca.trustpilot.com/review/vocalimage.app) · [Singing Carrots price guide](https://blog.singingcarrots.com/best-online-singing-courses-prices-2026-updated-guide/)

Choir: [Chorilo subscription](https://custom.chorilo.com/en/help/ensembles/subscription-overview) · [Chorilo features](https://www.chorilo.com/en/features) · [Choir Genius pricing](https://www.choirgenius.com/pricing) · [ChoirMate](https://apps.apple.com/us/app/choirmate/id1495545798) · [ChorusClass](https://apps.apple.com/au/app/chorusclass/id1120676185) · [Choir Player](https://apps.apple.com/gb/app/choir-player-learn-practice-perform/id1139783014) · [VocalCentric](https://apps.apple.com/us/app/id6739209305) · [Chorus Connection pricing](https://chorusconnection.com/pricing) · [cori](https://play.google.com/store/apps/details?id=app.cori.android)

Platform: [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) · [Small Business Program summary](https://www.revenuecat.com/blog/engineering/app-store-fees)
