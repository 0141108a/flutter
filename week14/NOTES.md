
# Practice 14 — Ship It

## Version
- 1.0.0 — application version.
- 1 — build number.
- The version changes when a new app version is released.
- The build number increases with every uploaded build.

## Target audience
Users who need to view and manage user information.

## Application identity
- Application ID: kz.aiganym.users
- Namespace: kz.aiganym.users

## Build information
The About screen displays the application version, build number, build mode, environment and API host.


## Signing Key

The release APK is signed with my own upload key.

The keystore file is stored outside the project:
C:\Users\user1\upload-keystore.jks

The key password and store password are private and must never be committed to Git.

The file android/key.properties is ignored by Git.

If someone gets the keystore and passwords, they can sign a fake app update. Losing the keystore can also prevent me from signing future updates with the same key.

Google Play App Signing can help protect the app signing key. The upload key is used to upload new versions.

If a key is exposed, I must replace it and remove the secret from Git history. Deleting a file in a new commit is not enough because it may remain in previous commits.
