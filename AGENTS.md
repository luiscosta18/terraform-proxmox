# Project Instructions

## Project Overview

This repository provides reusable OpenTofu configurations for managing Proxmox infrastructure.

Priorities:
- Security and reliability.
- Maintainability and reusability.
- Infrastructure consistency.
- Clear documentation.
- Minimal dependencies.
- Backward compatibility.

## General Rules

- Inspect existing files before making changes.
- Follow existing project conventions.
- Prefer simple, maintainable implementations.
- Keep changes focused and minimal.
- Avoid unnecessary dependencies and abstractions.
- Never introduce breaking changes without approval.
- Never silently change infrastructure behavior.
- Never invent provider resources, arguments or configuration options.
- Consult official documentation when uncertain.

## OpenTofu

- Prefer OpenTofu-compatible syntax.
- Use `.tofu` extensions for configuration files.
- Follow existing module structures.
- Declare provider requirements and version constraints.
- Commit dependency lockfiles.
- Use `snake_case` for variables, outputs and locals.
- Give variables and outputs descriptive names and descriptions.
- Use appropriate variable types.
- Add validation blocks where useful.
- Use secure defaults.
- Avoid unnecessary duplication.
- Preserve existing resource addresses whenever possible.
- Consider state compatibility before modifying resources.

## Proxmox

- Follow official Proxmox and provider documentation.
- Never expose API tokens or credentials.
- Apply least-privilege permissions.
- Prefer secure configurations.
- Document required permissions and prerequisites.
- Consider the impact on existing infrastructure.
- Avoid destructive changes unless explicitly requested.
- Never disable TLS verification as a workaround.

## Security

- Never commit secrets, credentials, tokens or private keys.
- Never hardcode sensitive information.
- Use supported secret-management mechanisms.
- Validate external inputs.
- Follow least-privilege principles.
- Avoid unnecessary privileged execution.
- Pin GitHub Actions to full commit SHAs.
- Use minimal workflow permissions.
- Review dependency updates.
- Consider security implications of infrastructure changes.

## GitHub Actions

- Use composite actions for repeated steps.
- Pin third-party actions to full commit SHAs.
- Include release versions in SHA comments.
- Set explicit workflow permissions.
- Default to `contents: read`.
- Grant additional permissions only when required.
- Set job timeouts.
- Use concurrency controls where appropriate.
- Never expose secrets to untrusted pull requests.
- Prefer maintained official actions.
- Keep workflows simple and readable.

## Code Quality

- Prefer readable and explicit configurations.
- Avoid unnecessary complexity.
- Use consistent naming conventions.
- Keep formatting consistent.
- Avoid duplicated logic.
- Add comments only when they provide useful context.
- Do not introduce unrelated refactoring.

## Validation

Run applicable checks before completing changes:

1. `tofu fmt -check -recursive`
2. `tofu init -backend=false` in affected modules.
3. `tofu validate` in affected modules.
4. TFLint.
5. Pre-commit hooks.
6. YAML validation.
7. Relevant security checks.

Do not claim that validation passed unless it was actually executed.

Clearly report checks that could not be performed.

## Documentation

- Update README files when functionality changes.
- Document public variables and outputs.
- Document provider requirements.
- Include practical examples where useful.
- Keep documentation consistent with implementation.
- Document breaking changes.

## Naming Conventions

- Use `snake_case` for variables, outputs and locals.
- Use descriptive resource names.
- Prefer lowercase filenames.
- Follow existing naming conventions.

## Dependencies

- Prefer official providers and maintained projects.
- Use explicit version constraints.
- Commit dependency lockfiles.
- Review dependency updates before merging.
- Avoid unnecessary dependencies.

## Git Commits

Follow Conventional Commits:

- `feat`: New functionality.
- `fix`: Bug fixes.
- `docs`: Documentation.
- `refactor`: Code restructuring.
- `perf`: Performance improvements.
- `test`: Tests.
- `ci`: CI/CD changes.
- `chore`: Maintenance.

Use `!` or a `BREAKING CHANGE:` footer for breaking changes.

## Pull Requests

- Explain what changed and why.
- Identify potential breaking changes.
- Describe validation performed.
- Highlight security implications.
- Keep modifications focused.

## AI Assistant Guidelines

- Inspect relevant files before modifying them.
- Understand module dependencies and relationships.
- Prefer minimal diffs.
- Preserve existing functionality.
- Do not invent undocumented provider features.
- Consult official documentation when uncertain.
- Explain important technical trade-offs.
- Ask for clarification when requirements are ambiguous.
- Never claim to have executed tests that were not run.
- Prioritize correctness, security and maintainability over clever solutions.
