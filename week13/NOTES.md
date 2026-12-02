# Practice 13 — Notes

## Level 2: Why the model never says new

UsersModel receives UserRepository through its constructor.
This allows us to use FakeUserRepository in tests instead of a real API.

## Level 3: Five green tests

Tests check:
- User JSON parsing.
- Invalid user ID type.
- UsersModel loading.
- UsersModel connection error.
- Repository 404 response.
- Repository 500 response.
- No internet connection.
- Invalid JSON data.

All 8 tests passed.

## Level 4: Extract widgets and test screen

Extracted OfflineBanner and EmptyView into separate widget files.
Updated UsersScreen to display the empty state.
Added a widget test for the empty users list.

All 9 tests passed.

## Level 5: Read a trace

The server can return incorrect JSON data.
For example, the latitude value can be a number instead of a String.

Geo.fromJson expects lat to be a String.
This causes a TypeError.

HttpUserRepository catches this error and throws BadResponseException.
This prevents invalid server data from crashing the application.

The repository test reproduces this situation and checks that
BadResponseException is thrown.

No application code changes were needed because the error
handling was already implemented.
