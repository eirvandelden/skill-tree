# Plan: Skill Tree, reading practice MVP

Author: Etienne van Delden. Status: accepted (2026-12-21). Type: feature. Delivery: autonomous. Codex: no.

## Problem

Our children need to read more, but they find the school texts boring. Reading material that matches their interests (Minecraft, pizza, stars and planets, Harry Potter, capybaras) is hard to find at their level, in Dutch and in English. One child is highly gifted and probably dyslexic. Nothing at home gives them a reading exercise they choose themselves, with a font that helps.

## Proposed outcome

A web app, "Skill Tree", that our three children use on their own device. A child picks an activity, an exercise type and a topic with big, emoji-labelled tiles, then reads one short text. The child can switch the text between Dutch and English. A child account always sees OpenDyslexic. Admins import and approve texts and create child accounts. The app runs on our homelab through Kamal. Reading is the first branch of the skill tree: later modules (maths, spelling, geography) and later exercise types plug in next to it.

## Affected users and systems

- Our three children (account role `user`, called "kid" in the app) and the parents (role `admin`).
- Wikipedia (NL and EN), read through the public MediaWiki API.
- The homelab server and registry that sticker-app already uses (`192.168.1.101`, `registry.vandelden.family`, builder `192.168.1.102`).
- The appkit engine (`eirvandelden/appkit`, release 7.0.0): used unchanged.

## Constraints

- Public repository `eirvandelden/skill-tree` with the OSaaSy licence. The text comes from https://osaasy.dev and is not written from memory.
- Rails 8.1 app, started from `~/Developer/my-rails-template`. The template runs `git init` and `git commit` in `template/finish.rb`, so the app is generated in a scratch directory outside any git repository, reviewed, copied into the worktree and committed by hand.
- The template's roles stay: `enum :role, { user: 0, admin: 1 }` and its `ensure_admin` guard. A kid is a `user`. Appkit's first-run initializer already creates an `admin`.
- Approved dependencies: those the template installs, plus `appkit` and `mvpa-css` from GitHub, and `rubocop-eirvandelden`. No other gem. The Wikipedia client uses `Net::HTTP`. OpenDyslexic ships as a font file in the app (SIL Open Font License), not as a gem. Steep and RBS come from the global install, not the Gemfile.
- Deploy: the template only runs `kamal init`, so `config/deploy.yml` is written by hand from sticker-app: `service: skill_tree`, host `skill-tree.vandelden.family`, `ssl: false`, `app_port: 3000`, registry `registry.vandelden.family`, remote builder `ssh://root@192.168.1.102`, `SECRET_KEY_BASE`, its own storage volume and `.kamal/secrets`. The written `deploy.yml`, `Dockerfile` and `.github/workflows/` need Etienne's approval, shown as a diff, before anything deploys. `kamal deploy` runs only after his explicit word.
- Appkit needs `User` and `Session` models, `Current` with `user` and `session`, a `root` route and an `app_name` set as a lambda (the template does this).
- Touch targets are at least 96 px high and wide. Every choice shows text and an emoji.
- Texts come from CC BY-SA 4.0 sources. A passage is an excerpt, so each keeps its `source_url`, the licence name "CC BY-SA 4.0" with its link and an "excerpt" note, and the reading screen shows them.
- The reading language is Dutch or English, set per child, and switching is one tap. It is separate from `User#locale`, which only sets the language of the interface.
- The template's welcome email callback is removed: kids get no mail and the homelab has no SMTP setup.

## In scope

- Appkit login, first-run admin, kid accounts created by an admin.
- `User` gets `level` (1 to 8), `reading_language` (`nl` or `en`) and `dyslexia_font` (boolean). `dyslexia_font` turns OpenDyslexic on or off for that account. A new kid account starts with it on, a new admin account with it off.
- Two places change `dyslexia_font`: an admin on any account in the admin user form, and the signed-in user on their own account in a big-toggle accessibility screen (`/accessibility`), linked from the start screen. Appkit's own preferences page permits only theme, locale and timezone, so this screen belongs to the app.
- Models `Topic`, `Source`, `Reference`, `Passage`, `Reading`.
- A Wikipedia importer, run in a Solid Queue job from an admin button per `Reference`: fetch the intro text, follow redirects, cut it into passages of 4 to 8 sentences, store them as `draft` with a suggested level. `Reference` records `import_status` and `import_error`.
- Level heuristic from average word length and sentence length. A fixed table maps level 1 to 8 to AVI labels for Dutch texts (M3, E3, M4, E4, M5, E5, M6, E6).
- Child flow: start (📖 Lezen), type (📄 Tekst lezen), topic, read screen with language switch and the buttons "✅ Klaar", "➡️ Volgende" and "🚫 Niet meer weergeven".
- Read cycle per kid and topic: a finished text counts as read until the kid has read every eligible text in that topic. Then all readings of that topic are archived (the history stays) and every text counts as unread again.
- Hidden texts per kid: "Niet meer weergeven" hides a text, and its counterpart, for that kid for good. A reset of the read cycle never unhides it. An admin can restore a kid's hidden texts from the admin screen.
- Admin screens: references with an import button and status, approve or reject drafts (with level correction), create kid accounts (name, email, password, level, reading language), list `Reading` rows.
- Seeds for the five topics and their Wikipedia references, paired by hand per language.
- `AGENTS.md`, `CLAUDE.md` symlink, `README.md`, `REVIEW.md`, CI, Dependabot, `.ruby-version`, `Steepfile`, locales `nl`, `en`, `it`.
- Deploy configuration for `skill-tree.vandelden.family`, following sticker-app, and the first deploy after Etienne approves it.

## Out of scope

- Exercise types 2 to 5 (mark difficult words, find a sound, right or wrong per sentence, flash cards).
- Fandom as a source, the Ollama translation and any LLM use. No `Translator` class ships until a backend exists.
- Admin screens to edit topics and sources (they live in seeds for now; the models are configurable).
- Progress charts, scores, streaks.
- Other modules (maths, spelling, geography).
- Child login by avatar and PIN.
- Running `kamal deploy` without Etienne's explicit approval.

## Acceptance criteria

- A parent opens `/first_run`, creates the first administrator and lands in the app.
- An administrator creates a kid account with name, email, password, level 3 and reading language Dutch, and no mail is sent.
- A new kid account has the OpenDyslexic setting on; a kid who logs in sees the page in OpenDyslexic. A user with the setting off sees the normal font.
- A kid opens the accessibility screen from the start screen, taps the big "🔤 OpenDyslexic" toggle and the font changes on the next page. The kid can turn it back on.
- An administrator changes the setting for any account in the admin user form, and an administrator can change their own in the accessibility screen.
- A user cannot change another user's setting in the accessibility screen.
- The start screen shows a big "📖 Lezen" tile; choosing it shows a big "📄 Tekst lezen" tile; choosing that shows five topic tiles with their emoji.
- An eligible text is approved, in the kid's reading language, at or below the kid's level and not hidden by that kid.
- Choosing "🍕 Pizza's" shows one eligible pizza text, chosen at random among those the kid has not read in the current cycle.
- Tapping "➡️ Volgende" shows another eligible text in the same topic, preferring unread ones, and never the same text again. It records no reading. When no other eligible text exists, the button is disabled.
- Tapping "✅ Klaar" records a `Reading` with a completion time and shows the next text.
- When the kid finishes the last unread eligible text of a topic, all of that kid's readings in that topic are archived, so every eligible text in it counts as unread again. The archived readings stay in the admin list.
- Tapping "🚫 Niet meer weergeven" hides the text and its counterpart for this kid and shows the next text. A hidden text never shows again for this kid, also after the read cycle resets, and another kid still sees it.
- The topic screen lists only topics with at least one eligible text for that kid, so a topic with no approved text, or whose texts are all hidden or out of the kid's language or level, shows no tile. When no topic qualifies, the screen shows "Nog geen onderwerpen".
- When the last eligible text of the topic a kid is reading gets hidden, or a kid opens such a topic by its address, the screen shows "Nog geen teksten" and a way back.
- An administrator restores a kid's hidden texts in the admin screen, and the kid sees them again.
- A kid with interface locale `it` and reading language Dutch still gets Dutch texts.
- Tapping "🇬🇧" on a Dutch text shows its approved English counterpart, whatever its level; the language button is disabled when no approved counterpart exists.
- The reading screen shows the source link, "CC BY-SA 4.0" with its link and the excerpt note.
- A draft passage never shows to a kid; approving it makes it appear.
- Importing the Dutch "Capibara" reference, which is paired with the English "Capybara" reference, stores draft passages in both languages. Passages are paired by position; extra passages in one language have no counterpart.
- Importing a page that does not exist stores nothing and shows the error on the reference in the admin.
- Importing a reference again replaces its drafts and keeps its approved and rejected passages.
- An intro of fewer than 4 sentences becomes one passage. A disambiguation page is an import error.
- A kid who opens an admin page is redirected, and sees no admin content.

## Decisions

- First exercise type to build is "tekst lezen" (type 1) — the smallest working loop, no input from the child.
- Content comes from Wikipedia now; Fandom and Ollama come later — the languages work with Wikipedia alone, and Fandom has no language links.
- The app is called Skill Tree — each module (reading, maths, geography) is a branch.
- Children log in with plain email and password — Etienne chose it over QR transfer and avatar-plus-PIN.
- The reading level uses a level scale with AVI labels for Dutch — Etienne chose AVI; there is no official AVI mapping to an English system, so the level is our own number.
- An admin approves every imported text before a child sees it — keeps odd text away from the kids.
- The language switch shows the linked article in the other language, not a translation — no extra dependency or cost; the two articles are not sentence for sentence equal.
- Language pairs are set by hand per `Reference`, the Wikipedia language link is only a suggestion — the test showed a wrong pair (Harry Potter) and a missing one (Melkweg).
- The deploy follows the sticker-app setup (`192.168.1.101`, `registry.vandelden.family`, builder `192.168.1.102`, SQLite, Solid Queue in Puma) at `skill-tree.vandelden.family` — a proven setup.
- Today's scope: all child screens, importer, text approval, kid accounts, seeds; topics and sources are edited in seeds only — keeps today's goal reachable.
- OpenDyslexic is a setting (`dyslexia_font`), on by default for kids, changeable by an admin on any account and by the child on their own account — Etienne's instruction; it was first a fixed rule for kids.
- The licence is OSaaSy and the repository is public.
- Delivery is autonomous without Codex — fewest manual stages today.
- When a kid has read the last text of a topic, all texts in it count as unread again, so there is always something to read — Etienne's instruction. The readings are archived, not deleted, to keep the history.
- A topic without an approved text for the kid is not shown — Etienne's instruction. I read "approved" as eligible for that kid (reading language, level, not hidden), so the child never meets a dead end (a default, widened from the instruction).
- A "Volgende" button shows another text in the same topic, and a "Niet meer weergeven" button hides a text for that kid for good, also after a reset — Etienne's instruction.
- Hiding a text also hides its counterpart in the other language — the kid finds the content uninteresting, not the language (a default, not asked).
- An admin can restore a kid's hidden texts — a safeguard against a wrong tap by a child (a default, not asked).

## Open questions

None.

## Design

### Domain terms

Skill Tree (the app). Branch (a module: reading now). Exercise (a kind of practice inside a branch: "Tekst lezen"). Topic (a subject the children like). Source (a wiki host in one language). Reference (a Topic's article in one Source, so in one language). Counterpart (the Reference in the other language, set by hand; also the Passage at the same position). Passage (one short text with a level and a status). Reading (one child finished reading one Passage). Level (our own 1 to 8 scale). Reading language (the language a child reads in).

### Diagrams

```mermaid
classDiagram
  class User { role; level; reading_language; dyslexia_font; locale }
  class Topic { name_nl; name_en; emoji; position; active }
  class Source { kind; host; language; active }
  class Reference { page_title; import_status; import_error }
  class Passage { position; title; body; source_url; level; status }
  class Reading { completed_at; archived_at }
  class Hiding { }
  Topic "1" --> "*" Reference
  Source "1" --> "*" Reference
  Reference "0..1" --> "0..1" Reference : counterpart
  Reference "1" --> "*" Passage
  User "1" --> "*" Reading
  Passage "1" --> "*" Reading
  User "1" --> "*" Hiding
  Passage "1" --> "*" Hiding
```

### Signatures

Not final: the exact types are written in `implement` with inline `#:` comments. The public surface:

- `User` (host model, template roles, appkit concerns): `#kid?` (true for role `user`), `#admin?`, `#dyslexia_font?` (the stored setting).
- `AccessibilitiesController` (`edit`, `update`): changes `dyslexia_font` on `Current.user` only.
- `Topic`: `#name(language)`.
- `Source`: `#import(reference)`; `Source::Wikipedia` holds the MediaWiki calls and the cutting of text.
- `Reference`: `#import` (enqueues the job), `#counterpart`, `#language` (from its source).
- `Passage`: `.approved`, `.eligible_for(user, topic)` (approved, reading language, level, not hidden), `.next_for(user, topic, except:)` (random unread eligible text other than `except`, else another eligible text, else nil), `#hide_for(user)` (hides it and its counterpart), `#approve!(level:)`, `#reject!`, `#counterpart` (the approved passage at the same position in the paired reference, or nil), `#avi_label` (Dutch only), `#language`.
- `Passage::Level`: `.suggest(text)` returns an Integer from 1 to 8; `.avi_label(level)` returns "M3" to "E6".
- `Reading`: `.complete!(user:, passage:)` records the reading and, when no unread eligible text is left in the topic, archives the kid's readings in that topic. `.unarchived`.
- `Hiding`: one row per kid and passage; `User#hidden_passages`, `User#restore_hidden_passages`.

Checked by: steep check

### Complexity

- Choosing a passage runs one `passages` query; its counterpart is a second `passages` query.
- An import makes one HTTP call per reference, run in a Solid Queue job.

### Invariants

- A passage with status `draft` or `rejected` never shows to a kid. Enforced in `Passage.approved`.
- A reference and its counterpart have different languages and point at each other. Enforced by a validation on `Reference`.
- OpenDyslexic loads only for a signed-in user whose `dyslexia_font` is on. Enforced in the layout through `Current.user&.dyslexia_font?`.
- The accessibility screen changes only the signed-in user's own setting. Enforced by reading `Current.user` and accepting no user id.
- A re-import never changes an approved or rejected passage. Enforced in `Source::Wikipedia#import`.
- A hidden passage never shows to that kid, in any read cycle. Enforced in `Passage.eligible_for`; a cycle reset archives readings only and never touches `Hiding`.
- Archiving deletes nothing: readings keep their rows. Enforced in `Reading.complete!`.

### Alternatives

- Fetch live at each read: slow, unreviewed, needs the internet. Rejected.
- Translate with an LLM now: real same-text pairs, but a new dependency, a key and cost. Rejected for today.
- Use AVI as the only level: no good estimate for Dutch text and no English equivalent. Rejected for our own scale with an AVI label.
- Pair passages by sentence alignment: complex and the articles differ. Rejected for pairing by position.

## Design decisions

None beyond the Decisions above. The design gate was shown in chat (domain, alternatives) and Etienne chose "Keur het ontwerp goed". The architect agents and the "before" picture were not run: the repository is new and has no existing objects.

## Integration points

- appkit (`Appkit::Authenticatable`, `SessionBehavior`, `Transferable`, `UserTheming`, `Authentication`, `VersionHeaders`).
- MediaWiki API on `nl.wikipedia.org` and `en.wikipedia.org` (`action=query`, `prop=extracts`, `redirects=1`).
- sticker-app's Kamal target.

## Files that change

All files are new in `eirvandelden/skill-tree`, except where the template's files are modified:

- Generated by the template and then edited: `app/models/user.rb` (remove the welcome callback, add `level`, `reading_language`, `kid?`), `app/controllers/admin/users_controller.rb` and its `_form` (permit and show `level` and `reading_language`), the layouts (font), `config/initializers/appkit.rb` (app name), `config/deploy.yml`, `Dockerfile`, `.github/workflows/`, `lefthook.yml`, `.rubocop.yml`.
- `LICENSE.md` (OSaaSy), `README.md`, `AGENTS.md`, `CLAUDE.md` (symlink), `REVIEW.md`, `Steepfile`, `rbs_collection.yaml`.
- `app/models/{topic,source,reference,passage,reading,hiding}.rb`, `app/models/source/wikipedia.rb`, `app/models/passage/level.rb`, `app/jobs/import_reference_job.rb`.
- `app/controllers/{activities,exercises,topics,passages,readings,accessibilities}_controller.rb` and `app/controllers/admin/{references,passages,readings,hidings}_controller.rb`. A nested `hidings` resource under passages for the kid's hide button, and a `next` action on the passage for "Volgende".
- Views for each, `app/assets/fonts/OpenDyslexic*`, a stylesheet for the big tiles.
- `db/migrate/*`, `db/seeds.rb`, `config/locales/{nl,en,it}.yml`, `config/routes.rb`.
- `test/**`, fixtures.
- `docs/changes/reading-practice-mvp/`.

## Order of work

1. Generate the app from the template in a scratch directory outside any git repository, review every generated file, copy it into the worktree and commit the untouched skeleton.
2. Write the acceptance test for the kid flow (start, type, topic, read, switch language, done), run it, watch it fail.
3. Add the licence, `AGENTS.md`, `README.md`, `REVIEW.md`, `Steepfile`.
4. Remove the welcome email callback; add `level`, `reading_language` and `dyslexia_font` to `User` and the admin form (a new kid form starts with the font on).
5. `Passage::Level` and its unit tests.
6. Models and migrations for Topic, Source, Reference, Passage, Reading.
7. The Wikipedia importer, tested with stubbed responses; the import job and the admin import button.
8. Kid flow controllers, views and the big-tile stylesheet; OpenDyslexic for kids.
9. Admin screens for approval and readings.
10. Seeds for the five topics and their references.
11. Full suite, linters, Brakeman, Bundler Audit, `steep check`.
12. Write `config/deploy.yml` and show Etienne the diff; after his approval and his explicit word, deploy.

## Risks

- Wikipedia intro texts can be too hard for a young reader; the level filter and the admin approval cover it, and the first texts need a human read.
- The level heuristic is rough; the admin corrects the level at approval.
- Wikipedia may rate-limit; the import sends a clear `User-Agent` and runs one request at a time.
- Appkit has fixed names (`User`, `Session`, `Current`) and needs an `app_name` lambda; the template sets both.
- The template takes 5 to 10 minutes and generates many files; every generated file is reviewed before the first commit.
- Pairing by position can match two passages that cover different content; the admin approves each text and sees its counterpart.
- The first deploy touches the homelab; it waits for Etienne's word.

## Proof

- A parent opens `/first_run` and creates the first administrator → `test/integration/first_run_test.rb` `first run creates the administrator`
- An administrator creates a kid account with level 3 and reading language Dutch, and no mail is sent → `test/integration/admin_users_test.rb` `administrator creates a kid account`, `creating a kid enqueues no mail`
- A new kid account has the font on; the font follows the setting → `test/integration/font_test.rb` `new kid account has the font on`, `user with the setting on gets the OpenDyslexic font`, `user with the setting off gets the default font`
- A kid changes their own setting; an admin changes any account's setting; nobody changes another account's setting in the accessibility screen → `test/integration/accessibility_test.rb` `kid turns the font off and on`, `administrator changes their own setting`, `the screen ignores a user id`, `test/integration/admin_users_test.rb` `administrator changes the font setting of a kid`
- The start, type and topic screens show big tiles with emoji → `test/integration/kid_flow_test.rb` `kid walks from the start screen to the topic tiles`
- Choosing a topic shows an approved text at or below the level, in the reading language → `test/integration/kid_flow_test.rb` `kid reads an approved passage in their reading language`
- Eligible texts are approved, in the reading language, within the level and not hidden → `test/models/passage_test.rb` `eligible_for returns only approved passages in the language, within the level, not hidden`
- Unread texts come first; "Volgende" never shows the same text and records no reading → `test/models/passage_test.rb` `next_for prefers unread passages`, `next_for never returns the excluded passage`, `test/integration/kid_flow_test.rb` `next shows another passage without recording a reading`, `next is disabled with no other eligible passage`
- Finishing the last unread text archives the topic's readings, keeps the history and makes every text unread again → `test/models/reading_test.rb` `complete! archives the topic readings after the last unread passage`, `archived readings stay in the database`, `all passages are unread after the reset`
- Hiding a text hides it and its counterpart for that kid only, and survives a reset → `test/models/passage_test.rb` `hide_for hides the passage and its counterpart`, `a hidden passage stays hidden after a reset`, `another kid still sees a hidden passage`, `test/integration/kid_flow_test.rb` `hiding shows the next passage`
- An admin restores a kid's hidden texts → `test/integration/admin_hidings_test.rb` `administrator restores hidden passages`
- A topic without an eligible text shows no tile; with none at all, the empty message → `test/integration/kid_flow_test.rb` `topic without eligible passages shows no tile`, `no topics shows nog geen onderwerpen`, `hidden last passage shows nog geen teksten`
- A kid with locale `it` and reading language Dutch gets Dutch → `test/integration/kid_flow_test.rb` `interface locale does not change the reading language`
- Tapping the other language shows the counterpart; the button is disabled with no counterpart → `test/integration/kid_flow_test.rb` `kid switches language`, `language button is disabled without counterpart`
- The reading screen shows source link, licence and excerpt note → `test/integration/kid_flow_test.rb` `reading screen shows the source and licence`
- "Klaar" records a `Reading` and shows the next text → `test/integration/kid_flow_test.rb` `finishing records a reading and shows the next passage`
- A draft never shows to a kid; approving makes it appear → `test/integration/admin_passages_test.rb` `approving makes a passage visible`
- Importing a paired Dutch and English reference stores drafts and pairs them by position → `test/models/source/wikipedia_test.rb` `imports a paired reference as drafts`, `unequal passage counts leave extras without counterpart`
- A missing page stores nothing and the admin sees the error → `test/models/source/wikipedia_test.rb` `a missing page stores nothing`, `test/integration/admin_references_test.rb` `admin sees the import error`
- Re-importing keeps approved and rejected passages → `test/models/source/wikipedia_test.rb` `re-import replaces drafts only`
- A short intro and a disambiguation page → `test/models/source/wikipedia_test.rb` `a short intro becomes one passage`, `a disambiguation page is an error`
- A kid is redirected from admin pages → `test/integration/admin_access_test.rb` `kid is redirected from admin pages`
- Invariant: draft or rejected passages never reach a kid, enforced by `Passage.approved` → `test/models/passage_test.rb` `approved excludes drafts and rejected`
- Invariant: a reference and its counterpart differ in language and point at each other → `test/models/reference_test.rb` `counterpart must be the other language`, `counterpart is mutual`
- Invariant: OpenDyslexic loads only when the setting is on, enforced in the layout → `test/integration/font_test.rb` `user with the setting off gets the default font`
- Invariant: the accessibility screen changes only the signed-in user's setting → `test/integration/accessibility_test.rb` `the screen ignores a user id`
- Invariant: a re-import never changes an approved or rejected passage → `test/models/source/wikipedia_test.rb` `re-import replaces drafts only`
- Invariant: a hidden passage never shows to that kid, in any cycle → `test/models/passage_test.rb` `a hidden passage stays hidden after a reset`
- Invariant: archiving deletes nothing → `test/models/reading_test.rb` `archived readings stay in the database`
- Query count: choosing a passage runs one `passages` query, plus one for its counterpart, counted by table name → `test/models/passage_test.rb` `next_for runs one passages query`, `counterpart runs one passages query`

Per changed file, the unit tests expected, named as behaviour:
- `app/models/passage/level.rb`: `suggest rates short words and sentences low`, `suggest rates long words and sentences high`, `avi_label maps level 3 to M4`, `avi_label maps level 8 to E6`
- `app/models/passage.rb`: `eligible_for returns only approved passages at or below the level`, `approve! sets the level and status`, `counterpart returns the approved passage at the same position or nil`, `avi_label is nil for English`
- `app/models/source/wikipedia.rb`: `cuts an intro into passages of 4 to 8 sentences`, `keeps source_url and licence`, `suggests a level`, `follows redirects`
- `app/models/reference.rb`: `import enqueues the job`, `records the import status and error`
- `app/models/reading.rb`: `complete! stores the completion time`, `unarchived excludes archived readings`
- `app/models/hiding.rb`: `one hiding per kid and passage`, `User#restore_hidden_passages removes the hidings`
- `app/models/topic.rb`: `name returns the name for the language`, `.with_texts_for lists only topics that have an eligible text for the kid`
- `app/models/user.rb`: `kid? is true for role user`, `admin? is true for role admin`, `level and reading_language are validated`, `dyslexia_font defaults to off`

Test setup: Minitest with fixtures for users, topics, sources, references and passages. The MediaWiki API is stubbed with recorded JSON in `test/fixtures/files/`; no test calls the network.

---
Domain skills applied: software-design, rails-architecture, rails-ui, rails-testing, dependencies, new-repo-setup.

## Amendment 2026-12-24

Etienne agreed this addendum in chat on 2026-12-24. It adds three things to the delivered scope, on the same branch and pull request.

- The stylesheets follow SMACSS, as sticker-app does: `1_base/dyslexic.css` (font faces, `body.dyslexic`, `button[disabled]`), `2_layout/tiles.css` (`.tiles`), `3_modules/tile.css` and `3_modules/reading.css`, `4_themes/brand.css`, each folder with an `index.css`, all imported from `application.css`. The look stays the same. The kid flow system test for the 96 px targets still passes.
- `AGENTS.md` is a real file that describes the project, and `CLAUDE.md` links to it (commit `701217b`). The template had linked `agents.md` to the dotfiles repository.
- The two template system tests in `test/system/authentication_test.rb` that fail in CI match what this app does: after sign-out appkit goes to `new_session_path`, and the home page shows no email address. The sign-in test asserts the kid's name or a tile text instead of the email. No test is skipped or deleted.

Proof: `bin/rails test:system` and `bin/rails test` are green, `bundle exec rubocop` is clean, and CI on the pull request is green. Check: `find app/assets/stylesheets -type f` lists only SMACSS folders and `application.css`.

## Amendment 2 2026-12-24

Etienne agreed this addendum in chat on 2026-12-24, on the same branch and pull request. It makes the app pure CRUD, drops empty helpers and makes the app classless like mvpa-css.

- Routes become resources, and each new controller is a thin caller of the model method that already exists (`Passage#approve!`, `Passage#reject!`, `Reference#run_import`):
  - `PATCH /admin/passages/:id/approve` becomes `POST /admin/passages/:passage_id/approval` (`Admin::Passages::ApprovalsController#create`).
  - `PATCH /admin/passages/:id/reject` becomes `POST /admin/passages/:passage_id/rejection` (`Admin::Passages::RejectionsController#create`).
  - `POST /admin/references/:id/import` becomes `POST /admin/references/:reference_id/import` (`Admin::References::ImportsController#create`).
  - `GET /passages/:id/next` becomes `GET /passages/:passage_id/successor` (`Passages::SuccessorsController#show`).
  - `resources :dashboard, only: [:index]` is removed: it repeats `root "dashboard#index"`.
  - `resource :hidings` under admin users: read what it does first. Fix the plural only when it is wrong, and record the result in the delivery account.
- Only `app/helpers/application_helper.rb` stays. `home_helper.rb` and `admin/users_helper.rb` are empty and nothing references them.
- The views use no CSS classes. Tile groups are a `nav` inside `main` with plain links and buttons (`main nav a`, `main nav button`). The reading text is `article p`, its source line is `article footer small`, and its actions are a `nav` right after the `article` (`article + nav`). The font setting is `body[data-font="dyslexic"]`. The 96 px rule and the look stay the same. The selectors scope to `main`, so the header `nav` does not change.
- Tests that select on classes (`a.tile`, `p.reading-source`, the `querySelectorAll` in the kid flow system test, `body.dyslexic` in `font_test.rb`) select on the new elements and attribute.
- `AGENTS.md`: the font gotcha says the CSS is part of `application.css`, and the commands list stays correct.

Proof: `bin/rails routes` lists no `approve`, `reject`, `next` or member `import`. `grep -rn "class[=:]" app/views` prints nothing except what appkit requires. `bin/rails test`, `bin/rails test:system`, `bundle exec rubocop`, `bin/brakeman`, `steep check` and `bin/bundler-audit check` are green, and CI on the pull request is green.

Departures while building: `resource :hidings` was wrong, so it is now `resource :hiding` (`DELETE /admin/users/:user_id/hiding`). The admin layout sets `data-area="admin"` and the kid selectors use `body:not([data-area="admin"])`, so admin `nav` and `article` elements keep their plain look. `sig_manual/admin.rbs` declares the `Admin::Passages`, `Admin::References` and `Passages` namespaces for Steep.

## Amendment 3 2026-12-24

Etienne reported the doubled mailer layout in chat on 2026-12-24. This addendum fixes it and the new advisories, on the same branch and pull request.

- `app/views/layouts/mailer.text.erb` has two `yield` lines and `mailer.html.erb` holds the whole document twice. The template caused it: `gsub_file path, /.*/m, text` replaces the content and then the empty match at the end. Both layouts get one `yield` and one document. A test asserts that each mailer layout renders its content once. The template is fixed on its own branch in `my-rails-template`.
- `bin/bundler-audit check` reports `bootsnap 1.27.0` (fixed in 1.27.1) and `rdoc 8.1.0` (fixed in 8.2.0). `bundle update bootsnap rdoc` raises both. No gem is added or removed.
- The empty-helper cause in the template and the doubled-file bug get their own plans there.

Proof: the layout test fails before the fix and passes after. `bin/bundler-audit check` reports no vulnerabilities. `bin/rails test`, `bin/rails test:system`, `bundle exec rubocop`, `bin/brakeman`, `steep check` are green, `grep -rnE "<div|tag\.div|content_tag.*:div" app lib` prints nothing, and CI on the pull request is green.

## Critique

### Round 1 (fresh Claude, opus)

- Role names `kid` and `administrator` do not match the template's `user` and `admin` enum, first-run initializer and guards. Fix: use the template roles. → fixed (the plan keeps `user` and `admin`; a kid is a `user`, `User#kid?` added)
- `User#can_administer?` does not exist; the template uses `ensure_admin`. → fixed (the plan uses the template's `ensure_admin`; the test asserts a redirect)
- The invariant that a passage and its counterpart share a `Reference` can never hold, and nothing stores the hand-set pairs. → fixed (`Reference#counterpart` stores the pair; the invariant is now on `Reference`)
- The rule for pairing passages is undefined. → fixed (pair by position, extras have no counterpart, unit test for unequal counts)
- The AVI example test contradicts the table. → fixed (the test is now `avi_label maps level 3 to M4`)
- `Passage::Level` has no consistent shape and cannot know the language. → fixed (`Level.suggest` returns an Integer, `Level.avi_label` maps a number, `Passage#avi_label` handles language)
- Steep is not an approved dependency and the template has none. → dismissed: Steep and RBS come from the global install in `packages.conf` and `new-repo-setup` step 12 requires a `Steepfile`, so no gem is added
- Order of work starts with a test before the app exists. → fixed (generation is step 1, the failing acceptance test step 2)
- The template command commits everything in the worktree and creates a subdirectory. → fixed (generate in a scratch directory outside any git repository, review, copy, commit by hand)
- The deploy config does not come from the template and the plan contradicts itself about the first deploy. → fixed (exact `deploy.yml` values listed, a diff approval is required, the first deploy follows his explicit word and is in scope)
- The welcome email callback sends mail for every kid. → fixed (callback removed, test `creating a kid enqueues no mail`)
- The admin form cannot set `level`. → fixed (the controller and form are listed as modified; `level` and `reading_language` permitted)
- The UI locale and the reading language are mixed up. → fixed (separate `reading_language` on `User`, test with locale `it`)
- Importing has no admin screen and no failure state. → fixed (admin reference screen with an import button, `import_status` and `import_error`, integration test)
- Import edge cases are missing: short intro, redirect, disambiguation, re-import. → fixed (each case defined and tested)
- Passage choice and empty states are undefined. → fixed (random among unfinished, fallback to any, empty state text, switch ignores level)
- The query-count test is not well defined. → fixed (the test counts `passages` queries by table name)
- The licence notice may be incomplete: cutting is a change. → fixed (CC BY-SA 4.0 with link and an excerpt note, asserted in the test)
- The `Translator` stub has no caller. → fixed (class dropped, moved to out of scope until a backend exists)
- The `app_name` risk is out of date. → dismissed: the template sets a lambda and the appkit instructions require a callable, so the constraint stays accurate either way
