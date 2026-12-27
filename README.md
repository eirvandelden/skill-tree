# Skill Tree

A reading-practice web app for children. They choose an activity, an exercise type and a topic they like (Minecraft, pizza, stars and planets, Harry Potter, capybaras) and read one short text from Wikipedia, in Dutch or English. Accounts with the dyslexia setting on see the text in OpenDyslexic.

Parents (admins) import texts from Wikipedia, approve them with a reading level, and create child accounts.

## Run it

```sh
bin/setup
bin/rails db:seed
bin/dev
```

Open <http://localhost:3000>. Create the first administrator at `/first_run`, then import and approve texts under the admin screens (`Bronnen`, `Teksten`).

## Test it

```sh
bin/rails test
bundle exec rubocop
```

## Text licence

Texts are excerpts from Wikipedia, shown under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) with a link to the source article. The font OpenDyslexic is licensed under the SIL Open Font License (`app/assets/fonts/OFL.txt`).

## Licence

[O'Saasy](LICENSE.md).
