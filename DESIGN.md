---
name: Vocalart
description: Ear, rhythm, memory and voice training: a sky-blue deck where every sound is a card.
colors:
  action-blue: "#3A6CC4"
  action-blue-deep: "#2C59A8"
  ink-blue: "#2A5BB2"
  stage-voice: "#925483"
  stage-voice-deep: "#7A436D"
  stage-voice-soft: "#F6E4F1"
  on-action: "#FFFFFF"
  selection-sky: "#DCE9FF"
  selection-mist: "#E8F0FF"
  eyebrow-blue: "#2A5BB2"
  sky-canvas: "#F3F7FC"
  card-white: "#FFFFFF"
  navy-ink: "#121F3D"
  slate-body: "#344363"
  slate-muted: "#526382"
  slate-faint: "#73839F"
  hairline: "#D5E0F0"
  deck-shadow: "#DCE6F5"
  hero-from: "#F0F5FF"
  hero-to: "#E1ECFE"
  hero-line: "#CCDDF6"
  success-green: "#1E7A4F"
  success-soft: "#E1F4E8"
  success-teal: "#2FA58A"
  coral: "#D83A55"
  coral-deep: "#B0233F"
  coral-soft: "#FDE5EA"
  progress-orange: "#E0702A"
  progress-orange-deep: "#A8480F"
  warn-amber: "#8A6400"
  warn-soft: "#FFF1D6"
  streak-soft: "#FFE9D6"
  on-streak: "#8A3A0E"
  deck-sky: "#DDEEFF"
  deck-lilac: "#ECE6FA"
  deck-aqua: "#DDF1F5"
  deck-sand: "#F5EDE2"
  piano-ivory: "#FFFDF7"
  ivory-edge: "#D9D2C2"
  note-do: "#D83A55"
  note-re: "#E08A00"
  note-mi: "#2E9E6B"
  note-fa: "#1A9E94"
  note-sol: "#2F7DE0"
  note-la: "#2458BB"
  note-si: "#B8357D"
  dark-canvas: "#0E1B33"
  dark-card: "#16294A"
  dark-ink: "#F4F7FF"
  dark-accent: "#9CC2FF"
  dark-line: "#2A4470"
typography:
  page-title:
    fontFamily: "Manrope"
    fontSize: "30px"
    fontWeight: 800
    lineHeight: 1.2
    letterSpacing: "-0.5px"
  step-title:
    fontFamily: "Manrope"
    fontSize: "30px"
    fontWeight: 800
    lineHeight: 1.15
    letterSpacing: "-0.3px"
  display:
    fontFamily: "Manrope"
    fontSize: "22px"
    fontWeight: 800
    lineHeight: 1.2
    letterSpacing: "-0.2px"
  headline:
    fontFamily: "Manrope"
    fontSize: "18px"
    fontWeight: 800
  section:
    fontFamily: "Manrope"
    fontSize: "16px"
    fontWeight: 800
    letterSpacing: "-0.3px"
  title:
    fontFamily: "Inter"
    fontSize: "14px"
    fontWeight: 600
    lineHeight: 1.5
  body:
    fontFamily: "Inter"
    fontSize: "15px"
    fontWeight: 400
    lineHeight: 1.45
  small:
    fontFamily: "Inter"
    fontSize: "12px"
    fontWeight: 500
    lineHeight: 1.4
  button:
    fontFamily: "Inter"
    fontSize: "17px"
    fontWeight: 700
  eyebrow:
    fontFamily: "Inter"
    fontSize: "10px"
    fontWeight: 800
    letterSpacing: "1.5px"
rounded:
  icon-chip: "10px"
  segment: "14px"
  soft-button: "15px"
  control: "16px"
  card: "18px"
  primary-button: "19px"
  pill: "99px"
spacing:
  hairline: "1px"
  deck-depth: "5px"
  xs: "4px"
  sm: "8px"
  md: "12px"
  lg: "16px"
  page: "20px"
  xl: "24px"
components:
  button-primary:
    backgroundColor: "{colors.action-blue}"
    textColor: "{colors.on-action}"
    typography: "{typography.button}"
    rounded: "{rounded.primary-button}"
    height: "56px"
    padding: "0 18px"
  button-primary-disabled:
    backgroundColor: "{colors.hairline}"
    textColor: "{colors.slate-muted}"
    rounded: "{rounded.primary-button}"
    height: "56px"
  button-neutral:
    backgroundColor: "{colors.card-white}"
    textColor: "{colors.navy-ink}"
    rounded: "{rounded.card}"
    height: "56px"
  button-soft:
    backgroundColor: "{colors.selection-sky}"
    textColor: "{colors.navy-ink}"
    rounded: "{rounded.soft-button}"
    height: "50px"
  card-status:
    backgroundColor: "{colors.card-white}"
    rounded: "{rounded.card}"
    padding: "16px"
  card-deck:
    backgroundColor: "{colors.card-white}"
    rounded: "{rounded.card}"
    padding: "16px"
  card-hero:
    backgroundColor: "{colors.hero-to}"
    textColor: "{colors.navy-ink}"
    rounded: "{rounded.card}"
    padding: "20px"
  chip-option:
    backgroundColor: "{colors.card-white}"
    textColor: "{colors.slate-body}"
    rounded: "{rounded.control}"
    padding: "12px 14px"
  chip-option-selected:
    backgroundColor: "{colors.selection-sky}"
    textColor: "{colors.action-blue}"
    rounded: "{rounded.control}"
    padding: "12px 14px"
  input-field:
    backgroundColor: "{colors.card-white}"
    textColor: "{colors.navy-ink}"
    rounded: "{rounded.control}"
    padding: "18px 16px"
  hero-pill:
    backgroundColor: "{colors.card-white}"
    textColor: "{colors.navy-ink}"
    rounded: "{rounded.pill}"
    padding: "5px 9px"
  nav-bar:
    backgroundColor: "{colors.card-white}"
    textColor: "{colors.slate-muted}"
    padding: "8px 6px 6px"
  nav-item-active:
    backgroundColor: "{colors.selection-sky}"
    textColor: "{colors.action-blue}"
    rounded: "{rounded.icon-chip}"
    size: "40px 32px"
---

# Design System: Vocalart

## Overview

**Creative North Star: "The Sound Deck"**

In Vocalart every sound is a card. A lesson is a deck, a round is drawing
cards, and mistakes are cards shuffled back into the deck for a short
review. The interface is a cool, precise practice room built around that
idea: a pale sky canvas, white cards on hairlines, navy type and one deep
blue that marks the action. It aims for professional clarity, closer to a
well-made instrument than a game board. Surfaces are flat and quiet, and
depth only appears where you can act.

Expression is saved for the objects that are the instrument itself: the
liquid-glass listening disc, the lacquered piano case with red felt, the
ThinkingOrbs, the waveforms, the headset-wearing lovebird mascot, and the
celebration burst. They are drawn objects, not chrome. Everything around
them keeps still so they can lead. Motion is short (120–280 ms for
anything seen often, ~400 ms only for a rare celebration), carries meaning,
and becomes instant under Reduce Motion. Durations and curves come only
from `ResoniaMotion` (`lib/app/theme/resonia_theme.dart`); every pressable
control goes through `Pressable` (`lib/app/ui/pressable.dart`).

The density suits a phone held in one hand during a ten-minute session:
one main action per screen, explanations behind an "i" sheet, generous 15 pt
body text that older learners can read, and every measured value labelled
with its source and status. The system ships as one brand UI on iOS and
Android, in a light sky palette (default) and an ocean-navy dark palette
with the same roles.

**Key Characteristics:**
- A sky canvas (#F3F7FC), white cards and navy ink. One deep blue does the acting.
- Hard 5 px shadows mark cards you can press. Status cards are flat.
- Manrope ExtraBold headings over Inter body text. Numbers are always bold.
- Each colour has one meaning: green is correct, coral is wrong/mic,
  orange is progress.
- Drawn instruments (glass disc, piano, orbs, mascot) are the only
  ornament.

## Colors

A cool, low-saturation sky world with one confident action blue. Semantic
colours appear only to carry their meaning.

### Primary
- **Action Blue** (action-blue, `TC.sun`): every primary action fill
  (`BigButton`, hero actions) outside an exercise. It always carries white.
  `TC.block` is for a large surface (story card, front card, play button):
  the same blue in light, the pale dark-accent in dark, with `TC.onBlock` for
  what sits on it.
- **Ink Blue** (ink-blue, `TC.primary`, `TC.sunInk`): text, icons, outlines,
  eyebrow labels and the focused input border. Never a large fill.
- **Deep Action Blue** (action-blue-deep): the pressed and shadow tone under
  blue actions.

### Exercise Families (TEMA-01)
An exercise page takes its family's tone (`StageTone`): stage, main button,
progress bar and chips together. Lightness and saturation stay close to the
action blue; only the hue turns, so blue does not rule every screen (user
decision 2026-12-24).
- **Rhythm:** the action blue.
- **Voice** (stage-voice, a muted plum): warm-ups, part lessons, single note,
  vocal range, microphone check and short phrases. Sung notes are jelly steps;
  while the app listens, one large jelly opens its mouth with the input level
  only, never with pitch or a verdict. A result that was not measured is a
  hollow dashed body, never a filled or celebrating one. The single-note page
  uses dots instead (user decision 2026-12-24): a grid that gathers into a
  sphere while the piano plays; on the singer's turn the stage darkens and the
  sphere swells and lights up with the level only.
- **Direction** (petrol): which way it goes; pitch pairs, tune shapes, half or
  whole step. Notes are balloons.
- **Distance** (violet): how far; intervals, degrees, scales, the mixed round,
  and every question and lesson page of the five ear skills. Notes are hanging
  lanterns; "how many voices" shows a single one until it is answered.
- **Writing** (clay): melodic dictation and "find the wrong note". Notes are
  beads on a string that hangs level until the answer, then takes the tune's
  shape.
- **Results** stand on the same stage (`ResultStage`): the outcome in white, the
  marks on the dark band, the criterion in small type on the page. Mint and a
  tick is right, honey and an arrow is on a retry, dim is missed; there is no
  red on a stage. A page that mixes families uses distance; exam and duel use
  voice.
- **Lists:** a row's icon takes the family of what it opens (`familyTint`). Red
  appears only for something late, wrong or due.
- Before the answer every object has the same size and height, and their
  number never depends on the item. The answer lifts them to their pitch.
- Room for the result is held in advance so nothing moves; with text above
  1.3× it is not, because the page scrolls and the question must stay visible.
- No family uses green, amber or red: mint, honey and red carry the verdict.
- To change a colour, edit `lib/app/ui/stage_tone.dart` only.

### Secondary
- **Selection Sky** (selection-sky): selected chips, segments, mode and
  duration pickers, the active nav pill, and the `SoftButton` fill. It
  always carries navy or blue text, never white.
- **Selection Mist** (selection-mist): the third deck tint and the quietest
  selected fill.

### Tertiary (semantic only)
- **Success Green** (success-green) / **Success Soft** (success-soft) /
  **Success Teal** (success-teal): correct, measured, completed. Green is
  for text and ticks, teal for rings and toggles, soft for banners.
- **Coral** (coral) / **Coral Deep** (coral-deep) / **Coral Soft**
  (coral-soft): wrong answer, the microphone, range and choir accents. The
  fill carries white glyphs only, and coral-deep is its text colour.
- **Progress Orange** (progress-orange) / **Orange Deep**
  (progress-orange-deep): progress through a round or lesson, and nothing
  else.
- **Warn Amber** (warn-amber, warn-soft) and **Streak** (streak-soft,
  on-streak): warnings and the streak chip.

### Neutral
- **Sky Canvas** (sky-canvas): the flat page ground, with no gradient.
- **Card White** (card-white): cards, sheets, the nav bar and inputs.
- **Navy Ink** (navy-ink): headings and the strongest text.
- **Slate Body / Muted / Faint** (slate-body, slate-muted, slate-faint):
  body text, secondary text, and disabled or tertiary text. Every light
  surface stays at or above 4.5:1.
- **Hairline** (hairline): card borders, dividers, slider tracks and the
  disabled button fill.
- **Deck Shadow** (deck-shadow): the hard, blur-free shadow under a white
  pressable card.
- **Hero Wash** (hero-from → hero-to, hero-line hairline): the 120°
  gradient of the one hero card.
- **Piano Ivory** (piano-ivory, ivory-edge): piano keys only.
- **Deck Tints** (deck-sky, deck-lilac, deck-aqua, deck-sand; `TC.deckTints`,
  DESIGN-41): pastel faces for skill shortcut cards and routine stat tiles,
  cycled by position. They carry no meaning, so the set deliberately has no
  mint, peach or rose (those read as success, progress or wrong). Text on them
  stays navy ink / slate; icons sit on a white disc. Dark mode uses deep tinted
  surfaces with the same roles.

### Note Colours
Do coral, Re amber, Mi green, Fa teal, Sol blue, La action blue, Si magenta
(note-do…note-si). A sharp or flat takes its natural note's colour. They
appear only where a note is shown as a note (welcome tiles, note card,
keyboard legend), and only under large bold glyphs.

### Dark Palette
Ocean surfaces: dark-canvas, dark-card and dark-line, with dark-ink text.
Text, icons and thin strokes switch to the pale dark-accent blue. The action
fill and every stage go one step darker (action blue #2F5AA6) with white text. Roles are identical; screens
read `TC` tokens and never pick a palette.

### Named Rules
**The One Meaning Rule.** Every colour has exactly one job. Green never
decorates, coral never means anything but wrong/mic, and orange never means
anything but progress.

**The Token-Only Rule.** Screens never write `Color(0x…)` by hand. A new
colour is first added to `TrainerPalette` (both brightnesses). The only
exceptions are illustrations (mascot, orbs, clap scene, waveform) and the
Apple sign-in button's brand black/white.

**The Answer-Hiding Rule.** Note colours never appear on quiz options or
the quiz keyboard, because colour would give the answer away.

## Typography

**Display Font:** Manrope (ExtraBold 800)
**Body Font:** Inter (400–700)

**Character:** A geometric, tightly tracked ExtraBold for headings gives the
system a confident, engineered voice. Inter keeps body text, labels and
numbers neutral and highly legible. Lora and DM Serif Display are bundled
but used on no screen.

### Hierarchy
- **Page title** (800, 30 px, 1.2, −0.5): top-level tab titles.
- **Step title** (800, 30 px, 1.15, −0.3): flow steps such as welcome,
  onboarding result and lesson pages. Its token is historically named
  `serifTitle`.
- **Display** (800, 22 px, 1.2): hero card titles, sitting just under the
  page title.
- **Headline** (800, 18 px) and **Section** (800, 16 px, −0.3): sub-titles
  and sentence-case section heads.
- **Title** (Inter 600, 14 px, 1.5): row and card titles.
- **Body** (Inter 400, 15 px, 1.45): all running text. 15 pt is the floor.
- **Small** (Inter 500, 12 px): secondary lines. Medium weight keeps the
  muted colour at 4.5:1.
- **Eyebrow** (Inter 800, 10 px, +1.5 tracking, capitals, action blue): the
  label over page titles, section heads and hero cards.

### Named Rules
**The 15-Point Floor Rule.** Body text is never set below 15 pt on a screen,
so older learners can read without zooming.

**The Turkish Capitals Rule.** Uppercase labels go through `trCaps`, so
i → İ and ı → I. Plain `toUpperCase()` is wrong in Turkish.

**The No Hand-Set Family Rule.** Screens use `TT` styles. `fontFamily` is
never written on a screen.

## Layout

Single-column phone layout on the sky canvas. Pages use 20 px side gutters
(16 px in dense headers, 24 px in flow sheets). Cards stack with 10–12 px
rhythm, and a pressable card reserves its 5 px shadow depth below itself, so
pressing never shifts the list. `FitOrScroll` fills the screen so spacers
work, and scrolls only when large system text or landscape needs it.
Filters and option chips wrap onto new rows rather than needing horizontal
scrolling. The bottom nav is a white bar on a hairline with safe-area
padding. A soft radial `PageGlow` may sit at the top right of a page.

Five screen patterns cover the app:
1. **Hub** (Today, Exercises; MOBILE-IA-01, 2026-11-30): shared compact
   blue `StudyPageHeader`. Today puts the next step and primary action
   above the agenda. Time tabs, session choice, shortcuts and routine live
   in “Plan ve çalışma düzeni”; time chips wrap for large text. Exercises
   starts with category selection and catalogue rows, without a duplicate
   greeting/calendar. `StudyDetailLink` wraps secondary navigation labels.
   The existing blue palette and three main tabs remain unchanged.
2. **Path** (skill): hero card with its action, lesson cards, a
   `SoftButton` at the bottom.
3. **Round** (question): progress strip, listening disc, option cards, a
   fixed confirm at the bottom.
4. **Result**: one big number, with measured and unmeasured shown apart,
   and one primary button.
5. **Settings / picker**: white cards or a `RowGroup`, with the selected row
   outlined in blue.

**The One Action Rule.** A screen has one primary action (`BigButton`). A
second action is a `SoftButton` or `TextLink`.

## Elevation & Depth

Depth is used structurally, and almost never ambiently. Resting surfaces are
flat: white on sky, with a hairline. A hard, blur-free 5 px shadow appears
only under a card you can press, so users can tell what is tappable from the
shadow alone. The only soft shadows are the primary button's faint blue lift
and the hero card's diffuse drop.

### Shadow Vocabulary
- **Deck ledge** (`0 5px 0 deck-shadow`, no blur): under every pressable
  `DeckCard`. On press the card drops onto it (translateY 5 px, 90 ms).
- **Action lift** (`0 4px 10px`, the button's own colour at 16 %): under the
  primary button, which also carries a very subtle diagonal gradient.
- **Hero drop** (`0 8px 24px -6px rgba(0,0,0,0.12)`): the single hero card.

### Named Rules
**The Shadow Means Press Rule.** Only pressable cards cast the hard shadow.
A status card is flat. A conditionally disabled card (a locked lesson or a
closed exam) loses its shadow, so you can read locked vs open from depth.

**The Flat Choice Rule.** Selection rows and answer options show state with
a border, never a shadow (`lift: false`).

## Shapes

Gently rounded, consistent corners. Cards and hero are 18 px, controls
(inputs, chips, group lists, the neutral outlined button) 16 px, the soft
button 15 px, segments 14 px, and icon chips about 30–33 % of their size.
The primary button is 19 px. Pills and tags are fully rounded. Hairlines
are 1 px, and selected or bordered states use 1.5 px. The silhouettes
unique to this system are circles: the listening disc, orbs, progress rings
and the hero's decorative ring orbs.

## Components

### Buttons
Confident but quiet: a full-width pill with a slight squeeze on press.
- **Shape:** 56 px tall, 19 px radius (18 px for neutral fills).
- **Primary (`BigButton`):** action blue, or the exercise family's tone on an
  exercise page, with white 17 px Inter Bold,
  optional leading icon and trailing chevron, a subtle top-left → bottom-right
  gradient and the action lift. Busy shows three pulsing dots.
- **Press:** `Pressable` squeeze, to 0.97 over 120 ms ease-out, with the
  selection haptic gated by the haptics setting. Instant under Reduce
  Motion.
- **Disabled:** hairline fill, muted text.
- **Neutral:** white with a hairline and ink text (Google sign-in). Apple
  sign-in is brand black/white per Apple's guidelines.
- **Soft (`SoftButton`):** selection-sky fill, ink 14 px Bold, 50 px tall.
  For secondary actions.
- **Text (`TextLink`):** slate body, 14.5 px SemiBold.

### Chips
- **Style (`OptionChip`):** white, hairline, 16 px radius, 12 px SemiBold
  slate text.
- **Selected:** selection-sky fill, action-blue border and text, small
  check icon.

### Cards / Containers
- **Status card (`AppCard`):** white, 18 px, hairline, flat, 16 px padding.
- **Deck card (`DeckCard`):** the same face on the 5 px deck ledge. It sinks
  on press without moving the layout and is announced as one button.
- **Hero card (`HeroCard`):** at most one per screen. A 120° hero wash,
  hero-line hairline, hero drop, 20 px padding, optional ring orbs, and
  eyebrow-blue caps label.
- **Grouped list (`RowGroup` + `GroupRow`):** one white 16 px container with
  1 px dividers. Each row has a tinted icon square, title, muted subtitle
  and a trailing chevron when it opens something.
- **Stat tile, tip row, section head:** bold number tiles, a soft tip strip,
  and an eyebrow + section title pair.

### Inputs / Fields
- **Style:** white fill, hairline border, 16 px radius, 18 × 16 px padding,
  15 px muted hint and label. Choir forms keep persistent labels.
- **Focus:** the border shifts to action blue at 1.5 px.

### Navigation
- **Bottom bar:** a floating white pill (DESIGN-41): 12 px side and 8 px
  bottom margin over the canvas, 26 px radius, hairline border, no shadow. It
  stays in the bottom-navigation slot, so page content never runs under it.
  Icons are 20 px Lucide (300 stroke), and labels are 10.5 px Bold.
- **Active:** the icon sits in a 40 × 32 px selection-sky pill (radius 10),
  and the icon and label turn action blue (pale accent in dark mode). It
  animates over 180 ms.
- **Pushed screens:** start with a round `BackSquare`. Page eyebrows use
  `CrumbBar`.

### Listening Disc (signature)
The core sound card. A liquid-glass disc (transparent bubble, coloured glass
sphere, specular highlight) whose ring fills over the sound's length on an
orange-track trace. In a lesson's "which one?" step it opens centred. On
first tap it shrinks and moves up, then the question and separate Sound
A/B/C cards appear and a fixed confirm sits at the bottom. On a correct
answer the disc, not the mascot, celebrates.

### Dot Halo, Streak Matrix, Done Drift (DESIGN-45)
Adapted from a watch-screen set (2026-11-28): the patterns only, in the
Vocalart palette, with no orange and no photo grounds.
- **Dot halo:** `AudioReactiveOrb(style: OrbStyle.dots)` on the sing card
  and the range test. Rings of dots around one flat core (no glow or
  gradient). A wave of the live level lights the rings from the centre
  outwards; idle, the dots only breathe. Phase colours are unchanged
  (blue listening, coral when sound is heard, mic meaning only).
- **Streak matrix:** the streak hero shows one big figure with its unit
  small beside it ("7 gün"), then the last 28 days as a 4 × 7 dot matrix.
  A practised day is a streak dot that deepens with the share of the daily
  XP goal (under half / under goal / goal); a quiet day is pale blue; a day
  without answers is an empty ring; today has an ink ring. It reads recorded
  days only and never sets the streak.
- **Done drift:** when a Today plan step turns done while the card is alive,
  its row breaks into slate dots that blow away left to right (~0.9 s) and
  the done look settles in. It plays once, only when its route is on top,
  never on first build or under Reduce Motion.

### Piano Case (signature)
A lacquered body with red felt, dark gaps and decorative black keys, with
ivory keys carrying navy glyphs. It is used for the note-name keyboard and
teaching diagrams. A pressed key sinks.

### Rhythm Stage (RITIM-JOLE-01, RITIM-JOLE-02, signature)
Tap echo, clap echo and rhythm dictation, and the choir's warm-up and part
lessons, share one page (`ExercisePage`): `ExerciseHeader`, the stage in the
family's tone (`JellyStage`, 28 px radius), then one pinned row with the
action. One jelly per beat, as wide
as the wait until the next one; a white ball bounces over them.

- White words on the stage: a small line (rhythm, clap count, tempo in words),
  a headline, one sentence. Room for the longest sentence is held, so the
  jellies do not jump between steps.
- The verdict is on the jellies: mint and a check, honey and a diamond, a
  sunken jelly and a ring, a cross for an extra. Shape always goes with colour.
- Clap: the dark band says whether the microphone is on, for the whole round.
  No sound or haptic while the microphone is open. No clapping hands (user
  decision 2026-12-24, replaces DESIGN-43) and no count-in.
- Dictation: one still jelly until the answer, so the rhythm is only in the
  sound; nothing on screen or in the screen reader's label counts the beats.
  The options are the same blocks in white cards and keep their size and
  letter when marked. After the answer each option can be played.
- The square button beside the main one (`ListenAgainButton`) always means
  "hear it again".

### Choir Arc (KORO-GIRIS-01, signature)

`ChoirArc` draws the choir from the conductor's side: rows of discs around a
short stand, with S/A/T/B at the edge. It is still, never decorative filler,
and appears only where a place in the choir is the subject.

- **Front door:** one open ring is the reader's place; waiting for approval
  puts a dot in it. The other discs are pale and stand for no real person.
- **Rehearsal card (conductor, 6+ singers):** one disc per singer. Full is
  coming, half is maybe, ring is not coming, pale is no answer. Counts are
  always written below; shape carries the state, not colour alone. All
  "no answer" discs share one tone: sections are tinted in drawings only.
- **New choir (conductor, no singers):** `ChoirArc.empty`, every place a thin
  ring. A singer's page without work shows one full disc, their own.
- Hidden on the front door above 1.4 text scale, so the action stays near.
- **Choir home:** the choir's name is the page title and the choir picker.
  Each state has one `BigButton`; a failed refresh is said at the top.

### Mascot (signature)
The headset lovebird appears only at set moments: intro, empty states,
celebration, the "YOU ARE HERE" / "LET'S GET STARTED" path marker, the
"listen to the difference" card after a second consecutive miss, and
(DESIGN-41) a 44 pt round avatar beside the Today greeting. At most one bird
per screen: the Today hero no longer carries its own. It never
appears on a correct answer. A user setting hides it. When it's hidden the
44 pt header row stays so the disc doesn't jump.

## Do's and Don'ts

### Do:
- **Do** read every colour from `TC` and every text style from `TT`. Add
  new tokens to both palettes first.
- **Do** give pressable cards the 5 px deck ledge, and keep status cards
  flat.
- **Do** keep at most one large blue surface per screen.
- **Do** keep one primary action per screen, and use `SoftButton` or
  `TextLink` for the second.
- **Do** keep body text at 15 pt and route capitals through `trCaps`.
- **Do** make every animation instant under Reduce Motion. In tests, use
  `pump`, not `pumpAndSettle`, around infinite orbs.
- **Do** label measured vs unmeasured values visually (status chips such as
  "Draft, no measurement", "INDICATIVE").
- **Do** let wrapping replace horizontal scrolling for filters and chips.
- **Do** keep copy lean (DESIGN-39, 2026-11-27): a page header is a title
  plus at most an eyebrow, with no subtitle that restates it. A list row
  carries a subtitle only when it shows state or a value. Section headings
  get no explainer line. "How is this worked out?" text sits behind an
  info toggle. Measurement status, privacy, microphone, consent and sales
  disclosure lines stay.
- **Do** give motion its own stage (DESIGN-40, 2026-11-27): effects and
  celebrations stay clipped inside the stage; the scene keeps its size
  across steps; a success is shown by the scene itself (the jellies smile
  and the ball plays the rhythm again) rather than a badge laid over content. A learning path is one rail with
  stops, and only the next lesson is a card.

### Don't:
- **Don't** put note colours on quiz options or the quiz keyboard.
- **Don't** use green, coral or orange for anything but their one meaning.
- **Don't** put a hard shadow on a status card or an answer option.
- **Don't** place more than one hero card or one primary button on a
  screen.
- **Don't** hand-write `Color(0x…)`, `fontFamily`, or `Colors.white` on a
  hero. Use `TC.onHero` and `TC.heroGlass`.
- **Don't** cache a token in a field or `static final`. The palette switches
  at runtime.
- **Don't** show the mascot on a correct answer or in placement, exam and
  free-practice question screens.
- **Don't** add ornament beyond the drawn instruments. No decorative
  gradients, glows or illustrations on plain surfaces.
