# Contributing

Thank you for considering a contribution.

## Branches

- `main` is production. Publishing the image and cutting a release happen only
  from `main`. Nobody commits to it directly.
- `dev` is the integration branch. **Open pull requests against `dev`.**

Create a branch from the latest `dev`, make your change, and open a pull
request into `dev`. Maintainers merge `dev` into `main` when it is time to
release.

## Before you open a pull request

- The Dockerfile takes versions as build arguments; the workflow's `env` block
  names the same versions for the tags and for the checks in `test/verify.sh`.
  Change them together, and update the README and `CHANGELOG.md` (under
  **Unreleased**) in the same pull request.
- CI builds the image and runs `test/verify.sh` against it on every pull
  request. It must pass.
- Keep image tags version-shaped. CloudNativePG derives the PostgreSQL major
  version from the tag, so a tag must begin with the PostgreSQL version; see
  the README.
- Describe what changed and why in the pull request. Small, focused changes are
  reviewed faster.

## Reporting problems

Open an issue for bugs and requests. For a security vulnerability follow
[SECURITY.md](SECURITY.md) instead.
