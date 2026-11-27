# SnapText — Release Signing Guide

Google Play App Signing is the intended workflow. You keep an **upload key**;
Google holds the **app signing key** that users install.

## 1. Create an upload keystore (Windows)

Run once on a secure machine. **Do not paste passwords into Cursor chat.**

```bat
keytool -genkey -v -keystore D:\SnapTextKeys\snaptext-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias snaptext-upload
```

Create `D:\SnapTextKeys\` first. Store the keystore and passwords in a password
manager / encrypted backup. Losing the upload key complicates future updates.

## 2. Configure `android/key.properties`

```bat
copy android\key.properties.example android\key.properties
```

Edit `android\key.properties` with your real values (paths use forward slashes
or escaped backslashes as Gradle expects):

```
storePassword=...
keyPassword=...
keyAlias=snaptext-upload
storeFile=D:/SnapTextKeys/snaptext-upload.jks
```

`android/key.properties` and `*.jks` / `*.keystore` are **gitignored**. Never
commit them or upload them to GitHub.

## 3. Google Play App Signing

1. Create the app in Play Console (`com.snaptext.snaptext`).
2. Opt into **Play App Signing** (default for new apps).
3. Upload the first AAB signed with your **upload** key.
4. Google re-signs installs with the Play app signing key.
5. All future AABs must use the **same upload key**.

## 4. Build a signed, obfuscated AAB

```bat
cd /d D:\Projects\snaptext
flutter pub get
flutter analyze
flutter test
mkdir D:\SnapTextReleaseSymbols\1.0.0
flutter build appbundle --release --obfuscate --split-debug-info=D:\SnapTextReleaseSymbols\1.0.0
```

Artifact:

`build\app\outputs\bundle\release\app-release.aab`

Keep `D:\SnapTextReleaseSymbols\1.0.0` privately for crash de-obfuscation.
Do not commit symbols to GitHub.

## 5. Without `key.properties`

Release assemble/bundle tasks **fail fast** and will not use debug signing.
That is intentional for Play readiness.

## 6. Backup checklist

- [ ] Upload keystore backed up offline
- [ ] Passwords stored securely
- [ ] Symbol directory backed up per version
- [ ] `key.properties` exists only on build machines
