# Review guide

- Children use this app: no text reaches a kid unless its `Passage` is `approved`, in the kid's reading language, within their level and not hidden by them. Check `Passage.eligible_for` and every place that finds a passage.
- The admin screens inherit `Admin::BaseController` and `ensure_admin`. A new admin controller that does not is a finding.
- The accessibility screen reads `Current.user` and takes no user id.
- Archiving readings never deletes rows. A hidden passage never returns, also after a reset.
- Touch targets are at least 96 px and every choice has text and an emoji.
- No new gem, no service object, no network call in tests.
- User strings go through `t(...)` with keys in `nl`, `en` and `it`.
