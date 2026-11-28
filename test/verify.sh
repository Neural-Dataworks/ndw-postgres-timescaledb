#!/bin/bash
#
# Starts the image and makes it do the thing it exists for.
#
# A database image that builds but cannot load its extension fails at a
# rolling restart of a primary otherwise, which is the wrong place to find
# out. So every build runs this: initdb, start with the library preloaded,
# create the extensions, create a hypertable, enable compression, check the
# edition, and run a spatial query through an index.
#
# A file rather than a script inlined in the workflow, because the SQL needs
# single quotes and nesting those through YAML and `docker run -c` is how the
# first version of this ended up passing literal backslashes to psql.

set -euo pipefail

export PGDATA=/tmp/verify
mkdir -p "$PGDATA"
chown postgres "$PGDATA"

run() { su postgres -c "psql -v ON_ERROR_STOP=1 -tAc \"$1\""; }

su postgres -c "initdb -D $PGDATA -A trust" > /dev/null
su postgres -c "pg_ctl -D $PGDATA -o '-c shared_preload_libraries=timescaledb' -w start" > /dev/null

run "CREATE EXTENSION timescaledb" > /dev/null

server=$(run 'SHOW server_version' | cut -d' ' -f1)
extension=$(run "SELECT extversion FROM pg_extension WHERE extname = 'timescaledb'")
echo "server:    $server"
echo "extension: $extension"

# The published tags name these versions, and a tag that names a version the
# image does not contain is worse than no tag at all: CloudNativePG reads the
# tag to decide whether it is being asked to upgrade, so a wrong one can start
# a pg_upgrade against a server that never changed.
if [ -n "${EXPECT_PG:-}" ] && [ "$server" != "$EXPECT_PG" ]; then
  echo "image has PostgreSQL $server but the tags would claim $EXPECT_PG" >&2
  exit 1
fi
if [ -n "${EXPECT_TS:-}" ] && [ "$extension" != "$EXPECT_TS" ]; then
  echo "image has TimescaleDB $extension but the tags would claim $EXPECT_TS" >&2
  exit 1
fi

# Community, not Apache. Both provide hypertables; only Community provides
# compression, and CREATE EXTENSION succeeds under either — so nothing above
# would notice an -oss package substituted by mistake.
license=$(run 'SHOW timescaledb.license')
echo "license:   $license"
if [ "$license" != "timescale" ]; then
  echo "expected the Community edition, got '$license'" >&2
  exit 1
fi

run "CREATE TABLE t (at timestamptz NOT NULL, v double precision)" > /dev/null
run "SELECT create_hypertable('t', 'at')" > /dev/null
run "ALTER TABLE t SET (timescaledb.compress)" > /dev/null
echo "hypertable and compression: ok"

# PostGIS needs no shared_preload_libraries entry, so it is created on the
# same server started above. The tag names its version, and a tag that
# claims a version the image does not contain is wrong in the same way as the
# PostgreSQL and TimescaleDB ones above.
run "CREATE EXTENSION postgis" > /dev/null

postgis=$(run "SELECT extversion FROM pg_extension WHERE extname = 'postgis'")
echo "postgis:   $postgis"
if [ -n "${EXPECT_POSTGIS:-}" ] && [ "$postgis" != "$EXPECT_POSTGIS" ]; then
  echo "image has PostGIS $postgis but the tags would claim $EXPECT_POSTGIS" >&2
  exit 1
fi

# Loads the library and its GEOS, PROJ and GDAL dependencies, so a missing
# shared object fails here and not at the first query in production.
echo "postgis_full_version: $(run 'SELECT postgis_full_version()')"

# A GiST index and a distance query that uses it. Three points, one of them
# within 1 km of the origin; geography, so the distance is in meters.
run "CREATE TABLE places (id int, geom geography(Point, 4326))" > /dev/null
run "INSERT INTO places VALUES (1, 'SRID=4326;POINT(0 0)'), (2, 'SRID=4326;POINT(0.001 0)'), (3, 'SRID=4326;POINT(1 1)')" > /dev/null
run "CREATE INDEX places_geom_idx ON places USING gist (geom)" > /dev/null
near=$(run "SELECT count(*) FROM places WHERE ST_DWithin(geom, 'SRID=4326;POINT(0 0)'::geography, 1000)")
if [ "$near" != "2" ]; then
  echo "ST_DWithin found $near places within 1 km, expected 2" >&2
  exit 1
fi
echo "spatial index and ST_DWithin: ok"
