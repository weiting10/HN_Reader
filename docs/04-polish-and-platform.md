# Stage 4 — Supporting requirements and polish

Implement the following requirements in logical groups. Explain the plan, make any needed student choices, then verify each group before moving to the next. Tests should assert behavior and configuration where practical; visual requirements also need screenshot inspection.

## Settings and InfoView

- Create a dedicated Settings view and persist four meaningful application settings. At least one setting must visibly affect app behavior or presentation. Test persistence across relaunch and test each setting's effect.
- Create an InfoView that displays the app icon, app name, version, build number, and a human-readable copyright value read from the app bundle/Info.plist. Verify displayed values against bundle values.

## User notification

Implement one app-appropriate user notification with a clear purpose and user-controlled authorization/request flow. Test the trigger and notification content using the available simulator/device tools. If delivery permission or a physical-device behavior cannot be tested in the environment, document the limitation and ask the student to verify it manually.

## Localization

Support English plus two additional languages chosen with the student. Localize visible app text, accessibility labels, notification content, and relevant metadata. Check layout behavior for longer strings and right-to-left direction if a selected language requires it. Run localization/UI checks in each supported language.

## Animations

Implement three meaningful UI animations tied to user actions or state changes. Avoid animation that merely decorates a static screen. Add UI tests or deterministic state tests for the triggering behavior and inspect screenshots/video or simulator playback for the visible result.

## Colors, icon, and launch screen

- Define two custom colors, including `AccentColor`, and verify their use in light and dark appearance as appropriate.
- Have the student create an app icon with Icon Composer. The icon must be present in all three required versions. The agent may guide placement/export and verify the assets, but should not silently substitute a generic icon.
- Add a launch screen with a background color and image. Verify the configured launch screen and capture a simulator screenshot.

## Git hygiene

Include a suitable `.gitignore`. Ensure the project has at least six meaningful commits that reflect real milestones; do not manufacture empty commits. The custom feature must have been developed on a separate feature branch. Verify branch/commit history and ensure API credentials and generated secrets are not committed.

## Blocking gate

Run the full build and relevant test suite after each group. Inspect all affected views and previews, verify localization/RTL where applicable, and record evidence. Do not proceed to portfolio generation while any requirement in this file is failing or unverified.
