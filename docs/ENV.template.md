# ENV.template.md - secrets and keys, in plain English

## The short version
**ListenLeaf needs NO secrets for development.** There is no backend, no API, no analytics, so there is no `.env` file, no API key, no database password, no Firebase config. If you (the agent) feel you need one, you are violating CONSTRAINTS C1: stop.

## Things that are NOT secrets but are machine-specific (never commit)
| File | What it is | Who creates it |
|---|---|---|
| `android/local.properties` | paths to your Android SDK and Flutter SDK | created by Flutter automatically |
| `android/key.properties` | release signing: passwords + keystore path | the owner, only at publish time |
| `*.jks` / `*.keystore` | the upload/signing key for Google Play. LOSING IT = you cannot update the app | the owner (`keytool`), store 2 backups offline |

## Release signing (owner-only, later)
`key.properties` (template; do not fill with real values in the repo):
```
storePassword=<the password you chose>
keyPassword=<the password you chose>
keyAlias=upload
storeFile=<full path to your .jks on your PC>
```
The agent may add the Gradle code that READS this file if it exists, and must fall back to debug signing when it does not, so builds never break overnight.

## Things that look like keys but do not exist here
- Google ML Kit: no API key (on-device).
- flutter_tts / Tesseract / sqflite: no keys.
- Translation: model download uses no key.

## If a backend is ever added (future project, NOT now)
It would be NestJS + PostgreSQL + Docker, deployed on Coolify. Then this file would list `DATABASE_URL`, `JWT_SECRET`, etc. Not applicable to v1.
