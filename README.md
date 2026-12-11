# P-3 Agent-led App Project

This folder is the working assignment brief for the student and their coding agent. Place the whole `docs` folder in the root folder of a new SwiftUI iOS project (the folder that contains the `.xcodeproj`). Keep this README at the project root so the agent can discover it.

## Start here

The assignment sheet contains the kickoff prompt. Paste it into the Xcode agent:

> Read the project README and every Markdown file in `docs/` before changing code. Start the sequence in `docs/00-sequence.md`: first assess whether my app purpose is clear enough to proceed, ask only for missing decisions, and wait at every required gate. Do not skip verification stages.

## Project purpose

Create an API-driven data app on a topic the student chooses and knows something about. The project must consume at least one web service and present at least six meaningful data points across two dedicated, full-screen API content views. The app also has four interstitial views (including Settings and InfoView), as scoped in `docs/02-app-design.md`.

The student chooses the topic, the API, the API content, and the organization of the two API views. Do not assume weather or a particular service. The topic and intended user need only be clear enough to make those decisions.

## Assignment docs

- `docs/00-sequence.md` — agent workflow, stage order, and blocking rules
- `docs/01-api-and-data.md` — API choices, credential handling, data pipe, and verification
- `docs/02-app-design.md` — four interstitial views, two API views, previews, and UI tests
- `docs/03-custom-feature.md` — separate feature branch and functional acceptance gate
- `docs/04-polish-and-platform.md` — settings, InfoView, localization, animation, colors, icon, launch screen, notification, and Git
- `docs/05-portfolio-pdf.md` — student metadata interview and portfolio PDF
- `docs/06-evidence-and-reporting.md` — evidence expectations and final completion report

## Student control

The agent may recommend options, but the student makes the product decisions. The agent must explain its interpretation before implementation when a decision affects the product. It must never invent an API key or claim a check passed without running it and recording evidence.
