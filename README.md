# README

This README would normally document whatever steps are necessary to get the application up and running.

Things you may want to cover:

* Ruby version

* System dependencies

* Configuration

* Database creation

* Database initialization

* How to run the test suite

* Services (job queues, cache servers, search engines, etc.)

* Deployment instructions

* ...

## Configuration

## Configuration

### Environment Variables

Copy `.env.template` to `.env` and fill in your values:

```bash
cp .env.template .env
```

### Rails Extensions

Add framework-level customizations to `lib/rails_ext/`:

```ruby
# lib/rails_ext/my_extension.rb
ActiveSupport::Inflector.inflections(:en) do |inflect|
  inflect.plural 'media', 'media'
end
```

Files are auto-loaded by `config/initializers/rails_extensions.rb`.

### Data Migrations

Use data migrations for data changes (separate from schema):

```bash
rails generate data_migration AddInitialCategories
```

Run with: `rails data:migrate`

### Timezone Support

Users can set their timezone in preferences. The app automatically uses their timezone:

```ruby
@user.timezone       # => "America/New_York"
@user.time_zone     # => ActiveSupport::TimeZone object
Time.current         # Uses user's timezone in controllers
```

### Private Seeds

For local-only seed data, create `db/seeds_private.rb`:

```ruby
# db/seeds_private.rb (gitignored)
User.create!(email: "local@example.com", password: "secure")
```

Reference: `db/seeds_private.rb.example`

### SQLite

`config/database.yml` tunes SQLite for concurrent access in every environment:
- `journal_mode: wal` lets readers and a writer proceed at the same time instead of blocking each other.
- `timeout` uses sqlite3's Ruby-side busy handler for lock waits; `busy_timeout` is not also set as a pragma, because that would replace the handler.
- `test` relaxes durability (`synchronous: "OFF"`, no WAL auto-checkpointing) and raises the timeout, since tests run multi-threaded (see Parallel Testing above) against one shared file and don't need crash durability.
- `production` splits `primary`/`cache`/`queue`/`cable` into separate database files under `storage/db/` so Solid Queue/Cache/Cable don't contend with application writes on the same file.

When writing a background job that iterates and writes to the same table, prefer plucking IDs over `find_each`:

```ruby
# Avoid: find_each keeps a read cursor open while writing, holding up other writers
Vehicle.where(stale: true).find_each { |v| v.update!(checked_at: Time.current) }

# Prefer: pluck IDs to close the cursor immediately, then write in small batches
Vehicle.where(stale: true).pluck(:id).each_slice(50) do |batch_ids|
  Vehicle.where(id: batch_ids).each { |v| v.update!(checked_at: Time.current) }
end
```

### Security

**Content Security Policy**: Configured in `config/initializers/content_security_policy.rb`
- Report-only mode by default (safe for development)
- Adjust policies as needed for your assets

**Permissions Policy**: Configured in `config/initializers/permissions_policy.rb`
- Disables camera, microphone, geolocation, etc.
- Allows fullscreen for same-origin