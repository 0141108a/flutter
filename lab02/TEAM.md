# TEAM

Lab 2: A Production-Ready REST API Client

**Submission mode: individual.** This lab is finished solo, so the pair
contract below collapses to one name. The brief allows this path: "a pair
that splits finishes as two individual Lab 2s with the same requirements"
(and, per the owner's decision, this one is submitted individually from the
start). R1's owner/reviewer columns therefore name the same person.

## Owners (R1)

| Area | Owner | Reviewer |
| --- | --- | --- |
| lib/core/api and lib/core/storage | Aiganym Bakyt | Aiganym Bakyt (solo) |
| features/auth and features/catalogue | Aiganym Bakyt | Aiganym Bakyt (solo) |
| features/collection and features/settings | Aiganym Bakyt | Aiganym Bakyt (solo) |
| test/ | Aiganym Bakyt | Aiganym Bakyt (solo) |
| release | Aiganym Bakyt | Aiganym Bakyt (solo) |

Every folder under `lib/` and `test/` is covered above; the single feature
owner requirement ("each person owns at least one feature end-to-end") is
met trivially by a one-person team.

## Workflow (R2, applied to a solo submission)

There is no pair to review pull requests, so the PR step is not fabricated:
changes land as descriptive commits on `main` (no "fix" / "wip" / "final"
messages, R3). If a partner joins, work switches to `feature/<name>`
branches with reviewed PRs before merge.

## Contributions (R3)

Solo submission — one author, 100% of commits:

```
$ git shortlog -sn
    35  aiganym
```

(Counted before the 2026-12-09 completion commits; still a single author.)

## Backend (R8)

- **Catalogue**: countries.dev (`https://countries.dev`) — a keyless,
  REST Countries-compatible API. **Why not restcountries.com:** v3.1 was
  deprecated by the provider; legacy versions now return an error payload
  ("This API version has been deprecated…") and v5 requires a personal API
  key. countries.dev serves the same data with no key; its record shape
  differs (`alpha3Code`, plain-string `name`/`capital`) and is mapped in
  `HttpCatalogueRepository._mapCountry`. Live sample response:
  `docs/api_countries_sample.json`.
- **Authentication**: DummyJSON (`https://dummyjson.com`), `POST /auth/login`
  (test account `emilys` / `emilyspass`, shown on the login screen in real
  mode). Redacted sample response: `docs/api_auth_sample.json`.
- **Collection (CRUD)**: **not provisioned yet** — this is the one remaining
  manual step. Create a MockAPI.io project with a `trips` resource
  (fields: countryCode, countryName, startDate, endDate, budget, notes,
  rating), then set its host in `env/prod.json` (`COLLECTION_HOST`,
  currently the placeholder `YOUR_ID.mockapi.io`) and here. Until then the
  app runs fully in `--dart-define=USE_FAKES=true` mode (the defence mode),
  and in real mode the trips tab shows the honest offline/error state.

## Decisions

1. ApiClient owns HTTP requests, timeout handling, status mapping and the Authorization header: Aiganym Bakyt.
2. The token is stored only through flutter_secure_storage: Aiganym Bakyt.
3. ApiException is sealed so every screen must handle each failure type: Aiganym Bakyt.
4. The catalogue query is sent to the API's own region/name endpoints instead of filtering a full local response: Aiganym Bakyt.
5. The last successful catalogue response is stored in the application documents directory: Aiganym Bakyt.
6. The collection is reloaded after a save or delete so the UI reflects the backend response: Aiganym Bakyt.
7. Settings are loaded before runApp to prevent a theme flash: Aiganym Bakyt.
8. Fake repositories provide an offline defence mode: Aiganym Bakyt.
9. The catalogue host moved from restcountries.com v3.1 to countries.dev after the provider deprecated v3.1 (error payload, v5 behind an API key), with the shape mapping kept inside the HTTP repository: Aiganym Bakyt.
10. This lab is submitted individually, so every area has one owner and commits land directly on main with descriptive messages: Aiganym Bakyt.
