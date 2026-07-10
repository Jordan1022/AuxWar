# Aux War — Design Spec

**Date:** 2026-07-10
**Author:** Jordan Allen (+ Claude)
**Target:** Internal TestFlight build, ready for a 45-minute drive the morning of 2026-07-11.

## Purpose

A loud, competitive, voice-and-audio music-ID party game for a car full of teenage
boys (15 and 18) plus the driver (dad). Real song clips blast through the car
stereo; players shout out the title/artist; the app reveals the answer and tracks
score. Designed to fill a ~45-minute surf drive and crown a champion on arrival.

## Non-Goals (YAGNI)

- **Not** a true CarPlay dashboard app. CarPlay custom UI requires an Apple-granted
  entitlement (weeks-long review, no "game" category). This app runs on the phone
  and plays audio through the car via Bluetooth/CarPlay audio. A separate CarPlay
  *Audio* entitlement request is a future track, not part of this build.
- **No** speech recognition / auto-judging. Answers are honor-system, human-scored.
- **No** account system, backend, or persistence beyond the current session.
- **No** Apple Music / Spotify subscription dependency.

## Core Interaction Model

- **Driver never touches the phone.** The front passenger (the 15-year-old) is the
  "phone holder / scorekeeper" and taps the screen.
- **Answering is honor-system + reveal:** clip plays → players shout answers →
  passenger taps to reveal the answer → passenger taps who got it → points awarded.
- Everything that matters is also **spoken aloud** by a hyped announcer voice, so
  the driver can play fully by ear.

## Round Flow

1. Host announces the category: *"Round 3 — 2010s rap. First to shout it wins it."*
2. A real ~15-second song clip plays through the car.
3. Players shout the title/artist.
4. Passenger taps **Reveal** → host says the answer: *"Sicko Mode — Travis Scott, 2018."*
5. Passenger taps the **winner's name** (or "nobody") → points awarded, host trash-talks.
6. Next song. Scoreboard updates.
7. Final round is **double points**; on completion a **Champion** screen + host crowning plays.

## Players & Scoring

- 3 players by default: driver + two boys. Names editable on the start screen.
- Simple integer scores; +1 per correct (configurable), 2× in the final round.
- Big, glanceable running scoreboard. Winner highlighted at the end.
- Scope: free-for-all individual scoring (not teams) for v1.

## Content: Rounds & Song Pool

- Curated, fixed setlist tuned to "current hits + classics across eras."
- ~6–7 rounds × ~5 songs each ≈ 30–35 clips ≈ fills 45 minutes with banter.
- Default categories: Current Hits · 2010s Rap · Classic Rock · One-Hit Wonders ·
  Movie/TV Themes · Surf & Summer · Dealer's Choice.
- Each song entry: `{ title, artist, year, category, appleTrackId or search query }`.

## Technical Approach

### Song clips — iTunes preview API
- Apple's iTunes Search/Lookup API returns free **30-second preview** `.m4a` URLs
  for essentially any track, with **no subscription and no licensing hassle**
  (previews are publicly streamable).
- The curated setlist is resolved to preview URLs, and **all clips are
  pre-downloaded to local storage over home wifi before departure**. Playback on
  the drive is 100% local → immune to canyon dead zones.
- We play the first ~15s of each 30s preview (configurable).

### Host voice — on-device speech
- `AVSpeechSynthesizer` (offline, free) speaks host lines: category calls, reveals,
  trash talk, crowning. Scripted line banks with variety so it doesn't repeat.
- Sound effects (airhorn, buzzer, drumroll, applause) as bundled audio assets.

### App
- **Native SwiftUI, iOS**, single-screen game with a start/setup screen.
- Audio session configured for playback that mixes correctly with the car
  (`.playback` category) and routes over Bluetooth/CarPlay automatically.
- No network required during play (all assets pre-fetched); network only used at
  home to fetch preview URLs + download clips.

### Distribution
- Signed under Jordan's Apple Developer account, uploaded to App Store Connect,
  distributed via **internal TestFlight** (no beta review; live within ~an hour of
  processing).

## Architecture (units, each independently testable)

- **`SongCatalog`** — the curated setlist data (static) + category grouping.
- **`PreviewResolver`** — takes a catalog entry, queries the iTunes API, returns a
  preview URL. Pure networking, mockable.
- **`ClipDownloader`** — downloads resolved preview URLs to local files; reports
  progress; idempotent (skips already-downloaded). Used only on the prep screen.
- **`AudioPlayer`** — plays a local clip file for N seconds; plays SFX; configures
  the audio session. No game logic.
- **`HostVoice`** — wraps `AVSpeechSynthesizer`; exposes `say(line)` and line banks
  (categoryCall, reveal, trashTalk, crowning) with non-repeating selection.
- **`GameEngine`** — owns game state: players, scores, round/song index, phase
  (Idle → Playing → Revealed → Scored → …→ Finished). Pure logic, no UI/audio.
  Drives `AudioPlayer` + `HostVoice` via a thin coordinator.
- **`Views`** — SwiftUI: `StartView` (player names + "Download clips" prep),
  `GameView` (scoreboard, current category, Reveal button, winner buttons),
  `ChampionView`.

## Data Flow

`StartView` → user sets names, taps **Prepare** → `PreviewResolver` + `ClipDownloader`
fetch & cache all clips (progress bar) → **Start Game** enabled → `GameEngine`
advances phases, telling `AudioPlayer` to play the local clip and `HostVoice` to
speak; passenger taps map to engine events (`reveal()`, `award(playerId)`, `next()`)
→ on last song, `GameEngine` → Finished → `ChampionView`.

## Error Handling

- **Preview not found / download fails for a song:** skip it, log it, keep going;
  the setlist has enough spares that a few misses don't matter. Prep screen shows
  "X of Y clips ready."
- **No network on prep screen:** block "Start Game," show a clear "connect to wifi
  to download clips" message. (Play itself never needs network.)
- **Audio route/interruption (calls, Siri):** observe `AVAudioSession` interruption
  notifications; pause and resume cleanly.
- **App backgrounded:** pause playback; resume on foreground.

## Testing Strategy

- **Unit:** `GameEngine` phase transitions and scoring (incl. double-points final
  round, "nobody" case, champion tie handling); `HostVoice` non-repeating selection;
  `PreviewResolver` parsing against a captured iTunes API JSON fixture.
- **Component:** `GameView` renders correct phase controls (Reveal vs winner
  buttons) and scoreboard updates on award, using a fake engine.
- **Manual E2E (device, before departure):** run the prep download on wifi, then
  toggle airplane mode and play a full round to confirm fully-offline playback +
  audio routes over the car Bluetooth.
- No UI snapshot tests. Zero flaky tests.

## Success Criteria

1. Installs from TestFlight on Jordan's phone the morning of 2026-07-11.
2. Downloads all clips on wifi, then plays a full game **fully offline**.
3. Audio (clips + host + SFX) plays through the car stereo; driver never needs the phone.
4. Fills roughly the 45-minute drive and ends with a champion.
5. The boys think it's cool.
