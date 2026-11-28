# Security policy

## Reporting a vulnerability

Please do not open a public issue for a security problem. Report it privately
through GitHub:
<https://github.com/Neural-Dataworks/ndw-postgres-timescaledb/security/advisories/new>

Include the image tag, what you observed and, if you can, how to reproduce it.
This is a small project maintained on a best-effort basis, so we cannot
promise a response time. We will acknowledge your report and tell you what we
plan to do about it.

## Scope

This repository builds a wrapper image on top of the CloudNativePG operand
image, adding TimescaleDB and PostGIS. Report here:

- a problem in how the image is assembled, tagged or published;
- a vulnerable package version that the Dockerfile pins and a newer one fixes.

Report a vulnerability in PostgreSQL, TimescaleDB, PostGIS or CloudNativePG to
the respective upstream project. The image is rebuilt weekly on the current
base image, so upstream fixes reach a new build of the same tags.

## Supported versions

Only the latest release is supported. The image tracks one PostgreSQL major
version at a time; see the README for the one in use.
