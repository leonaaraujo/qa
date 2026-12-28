# Review dimensions

Go through them on the files in scope. The project's rules (`guidelines`, `project_rules`) take
precedence over what is here.

## Contents
1 Business logic · 2 Architecture · 3 Language idiom and style · 4 Naming and visibility ·
5 Dead code · 6 Comments · 7 Documentation · 8 Typos and text · 9 Security · 10 Errors ·
11 Silent failure · 12 i18n · 13 API · 14 Components · 15 Tests · 16 Performance and resources ·
17 Data and migrations · 18 Dependencies and configuration · 19 Code smell

## 1. Business logic and correctness
Inverted condition, edge cases (empty, null, zero, limit), time zones and rounding, concurrency.
A rule or calculation changed without the task, the pull request or a decision record asking for it
is CRITICAL.

## 2. Architecture
Dependency between layers in the wrong direction, business logic in a controller, view or data
access, coupling to an implementation where there is an interface, ignored project pattern.

## 3. Language idiom and style
What the linter misses: non-idiomatic construct, deprecated API, loose type (`any`, `object`,
`dynamic`) without a reason, new lint or type suppression without justification.

## 4. Naming and visibility
Project convention, a name that says something else, public or exported with no consumer (check the
references before claiming it).

## 5. Dead code
Unreferenced (function, variable, parameter, import, file, route, translation key, flag),
commented-out block, unreachable branch, `console.log` and other debugging leftovers. Watch out for
use through reflection, dependency injection or framework convention.

## 6. Comments
Contradicts the code: CRITICAL. Repeats the code or narrates the change: FORMATTING. New `TODO`
with no reference: WARNING. Docstring with outdated parameters or return value.

## 7. Documentation
README, `.env.example`, guides, changelog and diagrams that the change made false or incomplete:
command, variable, route, flag, behavior. Search the whole repository for the old name.

## 8. Typos and text
Identifiers, messages, comments and docs; accents and diacritics; mixed languages. A typo in a
public name or in a contract is WARNING, and renaming it may break consumers.

## 9. Security
Secret or personal data in code, tests, fixtures or logs · injection (SQL, command, path,
template) · XSS · authentication and authorization per action, on the server · identity coming from
the client · input validation · SSRF · upload and deserialization · weak cryptography and
randomness · permissive CORS and cookies · errors that leak internal details.

## 10. Clear, standardized errors
Failure cases use the project's pattern (type, code, response format) · correct HTTP status · the
message says what happened and what to do · technical detail goes to the log, not to the user ·
context preserved when propagating. If the project has no pattern, say so once and propose one.

## 11. Silent failure
Empty `catch`, ignored error, unhandled promise, empty or default return that hides a dependency
being down, partial result treated as complete.

## 12. Internationalization (if `i18n.status` is not `none`)
Visible text hardcoded in the source · key used and missing in some language · orphan key ·
concatenation that prevents translation, hand-made plurals · dates, numbers and currency without
the locale.

## 13. API documentation (if there is an API)
Route, parameter, body, response, status or authentication changed without the OpenAPI/Swagger
following: CRITICAL if what is documented becomes false, WARNING if it becomes incomplete. Breaking
change without a new version.

## 14. Component documentation (if configured)
New component without a story, new props or states (error, empty, loading) without an example,
story for a removed prop. In UI code, also check labels, focus and keyboard use.

## 15. Tests and coverage
All new or changed code has a test that exercises it, according to `coverage`. Use the coverage
report crossed with the diff lines; without a report, check by reading and say it was done by
reading. Business rule, validation, calculation and bug fix without a test: CRITICAL. Also: test
without assertions, test that only repeats the mock, dependency on order, clock or network,
forgotten `skip`/`only`, test deleted or loosened to pass.

## 16. Performance and resources
N+1, repeated work in a loop, avoidable quadratic search, collection without limit or pagination,
connection, file or listener never closed, external call without timeout, rendering or bundle that
grows needlessly.

## 17. Data and migrations
Query parameters, index for a new filter, transaction, migration that is reversible and safe with
existing data, already applied script edited.

## 18. Dependencies and configuration
New dependency (needed? maintained? license?), lockfile consistent with the manifest, unpinned
version, new environment variable without an example, committed local file or binary.

## 19. Code smell
Long function, deep nesting, boolean parameter that switches the flow, magic number, duplication,
abstraction with no second use.
