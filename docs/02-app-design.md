# Stage 2 — App design and screens

## Student decisions

Plan the content before implementing screens. Ask the student to allocate the API content across **two dedicated full-screen views** and name at least six meaningful data points in total. These two views are reserved for API data content. The student decides what each view shows and how the information is grouped.

Plan **four interstitial views** that support the chosen app. Settings and InfoView (Stage 4) are two of them; the student chooses the other two (for example a Profile or home hub, a welcome view, or a detail view). They are separate from the two full-screen API content views, giving six views in total. Do not treat alerts or action sheets as required assignment work.

Present a compact screen map with each view's purpose, key content, navigation entry/exit, and data dependencies. Ask the student to confirm it before implementation.

## Implementation and previews

Build navigation and the six-view information architecture. Each itemized view must have a SwiftUI preview. Previews should use representative sample data and cover meaningful states where applicable (for example, populated and empty/error states). Keep previews deterministic and independent of a live API call.

Make the two API views readable and clearly expose the selected data points. Keep the four interstitial views purposeful and consistent with the app's design. Include loading, empty, and failure states for API-backed content.

## Blocking verification gate

Run a build, all relevant unit tests, and UI tests covering:

- Navigation to and from all six views
- The two API views display the correct mapped values for representative data
- At least six distinct data points are visible across the two API views
- Loading, empty, and error states do not leave a broken or misleading screen
- Core controls and navigation work at the supported device size(s)

Open and inspect every itemized view preview. Capture screenshots for the evidence folder. If any view is not reachable or a required preview/test fails, stop, fix, and rerun before Stage 3.
