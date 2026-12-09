# TEAM

Lab 2: A Production-Ready REST API Client

## Owners

| Area | Owner | Reviewer |
| --- | --- | --- |
| lib/core/api and lib/core/storage | Aiganym Bakyt | To be completed |
| features/auth and features/catalogue | Aiganym Bakyt | To be completed |
| features/collection and features/settings | To be completed | Aiganym Bakyt |
| test/ | Aiganym Bakyt | To be completed |
| release | Aiganym Bakyt | To be completed |

## Workflow

Use feature branches and pull requests. Each pull request must be reviewed by the other team member before merging into main. Complete the owners and reviewer names before the defence.

## Contributions

Run `git shortlog -sn` before the defence and paste the output here.

## Backend

- Catalogue: REST Countries API at `restcountries.com`, version `v3.1`.
- Authentication: DummyJSON at `dummyjson.com`, endpoint `/auth/login`.
- Collection: MockAPI.io or a local Mockoon/json-server instance. Add the selected service and exact base URL here before using real mode.

## Decisions

1. ApiClient owns HTTP requests, timeout handling, status mapping and the Authorization header: Aiganym Bakyt.
2. The token is stored only through flutter_secure_storage: Aiganym Bakyt.
3. ApiException is sealed so every screen must handle each failure type: Aiganym Bakyt.
4. The catalogue query is sent to the REST Countries API instead of filtering a full local response: Aiganym Bakyt.
5. The last successful catalogue response is stored in the application documents directory: Aiganym Bakyt.
6. The collection is reloaded after a save or delete so the UI reflects the backend response: Aiganym Bakyt.
7. Settings are loaded before runApp to prevent a theme flash: Aiganym Bakyt.
8. Fake repositories provide an offline defence mode: Aiganym Bakyt.
