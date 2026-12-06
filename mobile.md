# Mobile apps (iOS, Android)

Check the newest OWASP Mobile Top 10 and MASVS in step 2.

- **Secrets:** no API keys or credentials in the app bundle; assume anything shipped can be extracted.
- **Storage:** tokens and personal data only in Keychain or Keystore; nothing sensitive in plain files, shared preferences, logs or backups (`android:allowBackup`).
- **Network:**
  - TLS everywhere, no disabled certificate checks;
  - App Transport Security and Network Security Config exceptions justified;
  - certificate pinning only with a rotation plan.
- **Android components:** exported activities, services, receivers and providers; intent validation; deep link and App Link verification.
- **WebViews:** JavaScript bridges, file access, loading untrusted content.
- **Release build:**
  - `debuggable` off;
  - logging stripped;
  - obfuscation or minification configured;
  - test endpoints and feature flags removed.
- **Permissions:** only what is used; justification strings present.
- **Third-party SDKs:** what data they collect, and whether privacy labels and policies match.
