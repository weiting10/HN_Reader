# Stage 1 — API and data pipe

## Student decisions

After the purpose gate, help the student select a web service appropriate to the chosen topic. Ask for:

- API/service name and documentation URL
- The endpoint or endpoint family to use; help the student choose if they are unsure
- Whether a key is required and, if so, the key supplied by the student
- Any required query parameters, account limits, or attribution rules

The API must not be one featured in course projects. Excluded: Financial Modeling Prep (`financialmodelingprep.com`) and OpenWeatherMap (`openweathermap.org`), including resellers of either. If eligibility is otherwise uncertain, ask the student rather than guessing. Do not ask the student to paste a secret into committed code. Help them configure it locally, and test that the app can read it.

Before coding, state the selected endpoint, expected response format, at least six candidate data points, and the planned local model. Ask the student to confirm this plan.

## Implementation

Implement the smallest end-to-end vertical slice first: configuration, request, HTTP response handling, decoding, mapping into app models, and a visible diagnostic result. Handle loading, empty, malformed-response, and network-error states. Keep networking and decoding independently testable. Do not log secrets.

## Blocking verification gate

Run the project build and automated unit tests for request construction, successful decoding/mapping, malformed data, and error handling. Then verify the live service if network access and credentials allow:

1. Confirm the request targets the student-approved URL and does not expose the key.
2. Confirm HTTP success (normally status 200) and record the observed status.
3. Inspect a real response and confirm the local model fields map to the intended response values. Use a breakpoint or debugger when useful; explain what the student should inspect and ask them to confirm what they see.
4. Confirm the six selected data points are available from the decoded model or identify any change needed.

Do not proceed to UI planning until automated checks are green and the live data path has been verified, or the student has explicitly confirmed a documented environment limitation and an appropriate recorded fixture has been used for deterministic tests. Never describe a fixture-only check as a live API check.

Record the API, endpoint pattern with secrets redacted, status, model fields, test commands/results, and any live-check limitation in `docs/evidence.md` (create it if absent).
