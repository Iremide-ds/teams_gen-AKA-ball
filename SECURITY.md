# Security policy

## Supported versions

Only the latest release gets security fixes. Before reporting, check that the
problem still happens on the
[latest release](https://github.com/Iremide-ds/teams_gen-AKA-ball/releases/latest)
or on the `develop` branch.

| Version | Supported |
| --- | --- |
| Latest release | Yes |
| Older releases | No |

## Reporting a vulnerability

**Don't open a public issue, pull request or discussion for a security
problem.**

Report it privately through GitHub instead:

1. Open the repository's [Security tab](https://github.com/Iremide-ds/teams_gen-AKA-ball/security).
2. Select **Report a vulnerability**.
3. Describe the problem, the affected platform (Android, iOS or web) and
   version, the steps to reproduce it, and its impact.

You can expect an acknowledgement within 7 days. Once the problem is
confirmed, a fix is released as soon as practical and you are credited in the
advisory, unless you'd rather not be. Please give us a reasonable chance to
release a fix before disclosing the problem publicly.

## Scope

ball has no backend and no accounts. Player and match data stays on the
device: in SQLite on Android and iOS, and in the browser's IndexedDB or OPFS
storage on the web. Relevant reports include, for example:

- Ways to read or change another app's or another site's data through ball
- Vulnerabilities in the web build or its Firebase Hosting configuration,
  such as missing or weakened security headers
- Problems in how releases are built, signed or published, including the
  GitHub Actions workflows
- Vulnerable dependencies that ball's code actually reaches

Out of scope:

- Anyone with access to an unlocked device or the browser profile reading the
  app's local data
- Vulnerabilities in Flutter, Android, iOS or browsers themselves; report those
  to their maintainers
- Dependency advisories that don't affect ball; Dependabot keeps dependencies
  up to date
