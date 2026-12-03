# Real Drive Pakistan — Android CI setup

This patch adds two Godot Android export presets and a GitHub Actions workflow.

- APK: installable debug build for device testing.
- AAB: debug-signed Android App Bundle artifact for pipeline verification.
- GitHub Actions uploads both files under the artifact name `RealDrivePakistan-Android-Builds`.

Important:
- The CI signing key is temporary and regenerated on every workflow run. The APK is for testing only.
- The debug-signed AAB is NOT a Play Store release. Before publishing, create a permanent release keystore, store it securely in GitHub Actions Secrets, and configure release signing. Never commit a keystore or its passwords.
- This setup uses Godot 4.3.0 to match the current project feature version.
- The build has not been run in this environment. The first GitHub Actions run is the actual validation.
