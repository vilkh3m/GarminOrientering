# Security Policy

## Supported versions

Only the latest release gets security fixes. It is available in the
[Connect IQ Store](https://apps.garmin.com/apps/70f9d4b8-bd44-4fc2-9c18-cb11861295e9) and in
[GitHub Releases](https://github.com/vilkh3m/GarminOrientering/releases/latest).

| Version | Supported |
|---------|-----------|
| Latest release | Yes |
| Older releases | No, please update |

## Reporting a vulnerability

Please do not report vulnerabilities in public issues or pull requests.

Report them privately on GitHub:
[**Report a vulnerability**](https://github.com/vilkh3m/GarminOrientering/security/advisories/new).
Only you and the maintainer can see the report.

Please include:

- the app version, watch model and watch software version,
- steps to reproduce the problem,
- what an attacker could do with it.

## What to expect

This is a hobby project with one maintainer, so these times are goals, not guarantees:

- You get a first reply within 7 days.
- If the vulnerability is confirmed, a fix is prepared privately and released as a new version, normally within 90 days.
- After the fix is released, the vulnerability is disclosed in a GitHub security advisory. You are credited unless you prefer not to be.
- If the report is declined, you get an explanation.

## Scope

The data field reads your position during an activity to calculate distance and bearing.
It has no network access and does not store or send your position.

Examples of what to report:

- your position or other data leaving the data field,
- a release file or the build process being tampered with,
- a secret, such as a signing key, published in this repository.

Crashes, wrong values and layout problems without a security impact are regular bugs:
please [open an issue](https://github.com/vilkh3m/GarminOrientering/issues).
Report vulnerabilities in the watch itself, Garmin Connect or the Connect IQ Store to Garmin.
