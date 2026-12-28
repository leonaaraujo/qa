# Suggestions by language (used during setup)

A starting point, not a closed list. What the project already uses comes first. Confirm the package
name and the configuration file format in the current documentation before installing.

| Language | Lint / format | Types / build | Tests (unit · component · e2e) | Security | API docs |
|---|---|---|---|---|---|
| JavaScript / TypeScript | ESLint, Prettier, Biome, oxlint | `tsc --noEmit`, build script | Vitest, Jest · Testing Library · Playwright, Cypress | `npm audit` / `pnpm audit` | swagger-jsdoc, `@nestjs/swagger`, tsoa, zod-to-openapi |
| Python | Ruff; Black, Pylint, Flake8 | mypy, pyright | pytest + pytest-cov · — · Playwright | pip-audit, Bandit | FastAPI (built in), drf-spectacular, flask-smorest |
| C# / .NET | StyleCop, Roslynator, `dotnet format`, .NET analyzers | `dotnet build -warnaserror` | xUnit, NUnit + coverlet · bUnit · Playwright | `dotnet list package --vulnerable` | Swashbuckle, NSwag, Microsoft.AspNetCore.OpenApi |
| Go | golangci-lint, gofmt, goimports, staticcheck | `go build ./...`, `go vet ./...` | `go test -cover` · — · — | govulncheck, gosec | swaggo/swag, oapi-codegen |
| Java | Checkstyle, Spotless, PMD, SpotBugs | Maven, Gradle | JUnit + JaCoCo · — · Selenium, Playwright | OWASP Dependency-Check | springdoc-openapi |
| Kotlin | ktlint, detekt | Gradle | JUnit, Kotest + Kover | OWASP Dependency-Check | springdoc-openapi |
| PHP | PHP-CS-Fixer, PHP_CodeSniffer | PHPStan, Psalm | PHPUnit, Pest · — · Dusk | `composer audit` | swagger-php |
| Ruby | RuboCop, Standard | Sorbet (optional) | RSpec, Minitest + SimpleCov · — · Capybara | bundler-audit, Brakeman | rswag |
| Rust | Clippy, rustfmt | `cargo build` | `cargo test` + cargo-llvm-cov | cargo-audit | utoipa |
| Swift | SwiftLint, SwiftFormat | `xcodebuild`, `swift build` | XCTest | — | — |
| Dart / Flutter | `dart analyze`, `dart format` | `flutter build` | `flutter test` · widget test · integration_test | `dart pub outdated` | — |
| SQL | SQLFluff | — | tSQLt, pgTAP | — | — |
| Shell | ShellCheck, shfmt | — | Bats | — | — |
| CSS / SCSS | Stylelint, Prettier | — | — | — | — |

**Cross-language:** secrets (gitleaks, trufflehog) · static analysis (semgrep) · spelling (cspell,
codespell, typos) · quality (SonarQube, SonarCloud, CodeClimate, Codacy) · OpenAPI validation
(Redocly CLI, Spectral).

**i18n:** next-intl, react-i18next, vue-i18n, `@angular/localize` · gettext, Babel · `.resx` with
`IStringLocalizer` · go-i18n · Java `ResourceBundle` · Rails I18n · Laravel lang · Flutter ARB.

**Components:** Storybook, Histoire (Vue), Ladle (React), widgetbook (Flutter), BlazingStory
(Blazor).
