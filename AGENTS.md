# Skill Tree

## What this is

A reading-practice web app for our three children. A child picks an activity, an exercise type and a topic on big, emoji-labelled tiles, then reads one short text from Wikipedia and can switch it between Dutch and English. Reading is the first branch of the skill tree; other modules (maths, spelling, geography) and exercise types plug in next to it. The app is built on the [appkit](https://github.com/eirvandelden/appkit) engine (sign-in, PWA, preferences) and runs on a Rails 8.1 stack with SQLite and Solid Queue. The licence is OSaaSy (`LICENSE.md`).

## How to use it

- First run: open `/first_run` and create the first administrator.
- An administrator creates kid accounts (name, email, password, level 1 to 8, reading language, OpenDyslexic on or off) in the admin screen.
- An administrator opens the references, presses Import per reference (it fetches the Wikipedia intro through a background job), then approves or rejects each draft passage and corrects its level.
- A kid signs in, taps 📖 Lezen, 📄 Tekst lezen and a topic, and reads. "Klaar" records a reading, "Volgende" shows another text, "Niet meer weergeven" hides a text for that kid for good, and the 🇳🇱 or 🇬🇧 button shows the same article in the other language.
- A topic shows a tile only when the kid has at least one readable text in it.
- A kid or an administrator turns OpenDyslexic on or off for their own account in the accessibility screen. An administrator can also set it on any account.
- Topics, sources and references are seeded in `db/seeds.rb`; there is no screen to edit them yet.

## Domain

- `User` comes from the template with appkit: role `user` (a "kid", `User#kid?`) or `admin`. It adds `level` (1 to 8), `reading_language` (`nl` or `en`) and `dyslexia_font`. The interface `locale` and the `reading_language` are separate: a kid with locale `it` can read Dutch.
- `Topic` (name in Dutch and English, emoji) has many `Reference`s. `Source` is a wiki host in one language. A `Reference` is a Topic's article in one Source. Its `counterpart` is the Reference in the other language, set by hand and mutual.
- `Passage` is one short text (4 to 8 sentences) of a Reference, with a `position`, a `level` and a `status` (`draft`, `approved`, `rejected`). Only `approved` passages reach a kid. The passage at the same position in the counterpart Reference is its `counterpart`.
- `Passage.eligible_for(user, topic)`: approved, in the kid's reading language, at or below the kid's level, not hidden by that kid.
- `Reading` records a finished passage. When no unread eligible passage is left in a topic, `Reading.complete!` archives that kid's readings in the topic (`archived_at`); rows are kept.
- `Hiding` is a kid's "Niet meer weergeven": the passage and its counterpart never show again for that kid, in any read cycle. An administrator restores them.
- `Source::Wikipedia` reads the intro through the MediaWiki API (`Net::HTTP`), cuts it into draft passages and keeps approved and rejected ones on re-import. `ImportReferenceJob` runs it from the admin button.
- `Passage::Level` suggests a level from word and sentence length and maps a level to an AVI label (Dutch only).

## Commands

```sh
bin/dev                    # run the server
bin/rails test             # tests, in parallel processes (threads hang on SQLite)
bin/rails test:system      # browser tests (headless Chrome through Cuprite)
bundle exec rubocop        # lint
bin/brakeman --no-pager    # security scan
bin/bundler-audit check    # gem advisories
bin/rails rbs_rails:all    # generate Rails signatures into sig/ (not committed)
steep check                # type check, inline RBS in app/
bin/rails db:seed          # topics, sources and references; two dev users in development
```

Use `rv` for Ruby and `bi` to install gems.

## Gotchas

- Run one test command at a time per worktree. Two commands at once share `storage/db/test.sqlite3*` and fail at random with `SQLite3::BusyException: database is locked` in `POST /session`: one run alone passed 12 of 12 times, two at once failed 10 of 10. A second agent that reviews the branch counts as a second run.
- Tests stub the MediaWiki API with recorded JSON in `test/fixtures/files/`; no test calls the network.
- Rails' query cache makes repeated `Passage.next_for` calls return one row inside a test; wrap such loops in `ActiveRecord::Base.uncached`.
- Touch targets are at least 96 px. Every choice shows text and an emoji.
- OpenDyslexic (SIL OFL) lives in `app/assets/fonts/`, loaded by `1_base/dyslexic.css` (imported by `application.css`) and applied only when `body[data-font="dyslexic"]` is set, for users whose `dyslexia_font` is on.
- `config/deploy.yml`, the `Dockerfile` and `.github/workflows/` need Etienne's approval before a deploy. Never run `kamal deploy` without his word.
- Locale keys for this app live in `config/locales/skill_tree.<locale>.yml`; the template keys stay in `<locale>.yml`.
- `AGENTS.md` is a real file and `CLAUDE.md` points to it. Never link either to another repository: the template once linked `agents.md` to the dotfiles repository, and a write through that link replaced the dotfiles file.
