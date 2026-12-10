# Stage 3 — Worthy custom feature

## Choose the feature

Now ask the student to propose a feature that adds meaningful user functionality to their app. Help clarify its user problem, inputs, expected result, and success criteria. Do not accept a purely decorative change (such as changing a background color) as the custom feature. Agree on one functional acceptance test with the student before implementation.

## Separate feature branch

Create and use a clearly named Git feature branch for this work. Preserve the main branch. Implement the feature in reviewable steps and explain important changes in plain language. Keep the feature consistent with the app's purpose and architecture.

## Blocking functional gate

Run automated tests for the feature's core behavior and the agreed functional acceptance test. Demonstrate the feature through the app UI using representative input. The student must confirm that the observed behavior matches the agreed outcome. If the feature cannot be functionally demonstrated, it does not pass; revise the feature or its implementation and repeat the gate.

Only after the acceptance test is green may the student merge the feature branch into the project integration branch. Record branch name, acceptance criteria, test evidence, and merge commit in `docs/evidence.md`.
