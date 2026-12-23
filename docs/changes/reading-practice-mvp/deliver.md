# Delivery account: reading-practice-mvp

## Behaviour delivered

- Kids sign in with email and password (appkit). They pick 📖 Lezen, 📄 Tekst lezen and a topic with big emoji tiles (at least 96 px).
- A kid reads one Wikipedia excerpt at a time in Dutch or English, with the source link and "CC BY-SA 4.0" shown. The language button shows the paired article in the other language.
- "Klaar" records a reading. "Volgende" shows another text. "Niet meer weergeven" hides a text, and its counterpart, for that kid for good. When a kid has read every text of a topic, the readings are archived and all texts count as unread again.
- Topics without a readable text for the kid show no tile.
- OpenDyslexic is a per-account setting, on for new kid accounts. Admins change it for any account. A kid changes their own in the accessibility screen.
- Admins import texts per reference, approve drafts with a level (1 to 8, AVI label for Dutch), create kid accounts and restore hidden texts.
- Five topics are seeded with hand-paired Dutch and English Wikipedia pages.
- OSaaSy licence, public repository, `config/deploy.yml` for `skill-tree.vandelden.family`.

## Evidence

- Tests: 132 runs, 412 assertions, 0 failures.
- Browser test in headless Chrome through Cuprite: 6 of 6 runs on the final code (tile size, font setting, language switch, hiding). One unexplained failure was seen in about 20 earlier runs.
- RuboCop, Brakeman, bundler-audit and Steep: no findings.
- Migrations replayed on an empty scratch database: all applied, `db/schema.rb` unchanged.
- Live Wikipedia import in a runner: Capibara and Capybara imported, a missing page ended as failed with a readable error.

## Dependency decisions

- Removed faultline, which pinned a vulnerable `mcp`.
- Bumped `image_processing` to 2.x.
- Added `rbs_rails` (development) and `cuprite` (test), as Etienne chose.

## Review outcome

- Round 1: 2 important and 6 nit findings. Kids could open hidden or too-hard texts by address, and the importer left failed imports on "importing". All fixed or dismissed with a reason.
- Round 2: 2 nits. One fixed (a database error while storing drafts), one dismissed with a reason.

## Limitations

- Nothing is deployed. `kamal deploy` needs Etienne's explicit word and the secrets in `.kamal/secrets`.
- The browser test is not proven stable, runs headless on desktop Chrome only, and ignores JS errors because of a harmless view transition rejection.
- Wikipedia is the only source. Fandom, Ollama translation, exercise types 2 to 5 and screens to edit topics and sources are out of scope.
