# PreMarket

Qt 6 C++ / QML Android ARM64 project, application ID `org.fred.premarket`.

Build input: `PreMarket_R15_Qt6_Source.zip` (the complete original source package). Upload the ZIP to the repository root. The Android workflow extracts it, runs desktop parser tests, builds and signs the APK, and publishes a release.

For stable upgrades configure repository Actions secrets `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`. Without these, builds use a temporary test key.
