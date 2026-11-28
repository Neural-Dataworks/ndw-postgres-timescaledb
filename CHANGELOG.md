# Changelog

All notable changes to this project are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
Releases are named by the versions they contain, not by Semantic Versioning;
see "Versioning" in the README. Dates are ISO 8601.

## [Unreleased]

### Added

- PostGIS 3.7.0 from the PGDG apt repository, verified in CI by a
  spatial-indexed `ST_DWithin` query (#1).
- Image tag `<postgresql>-ts<timescaledb>-pg<postgis>`, for example
  `17.12-ts2.30.1-pg3.7`, which names every extension in the image (#1).
- Community health files, a changelog, dependabot configuration, and a release
  job that tags and releases each new version combination from `main`.

### Changed

- The base image moved to PostgreSQL 17.12 (#2).
- GitHub Actions are pinned by commit SHA.

## Before the first tagged release

No git tags or GitHub Releases existed before this changelog. The images were
published from `main` under version tags, reconstructed here from the commit
history.

### 2026-09-20

- First publication: the CloudNativePG operand image with the TimescaleDB 2.30.1
  Community edition, on PostgreSQL 17.11, tagged `17.11-ts2.30.1` and `17.11`.
- CI boots the image and verifies the extension before publishing.
- The image is tagged by version because CloudNativePG reads the tag as a
  PostgreSQL version and refuses `latest`.

[Unreleased]: https://github.com/Neural-Dataworks/ndw-postgres-timescaledb/commits/dev
