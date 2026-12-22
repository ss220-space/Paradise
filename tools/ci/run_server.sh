#!/bin/bash
set -euo pipefail

# The test DB settings are this run's overrides.txt
cp tools/ci/dbconfig.txt config/overrides.txt

# Now run the server and the unit tests
DreamDaemon paradise.dmb -close -trusted -verbose

# Check if the unit tests actually suceeded
cat data/clean_run.lk
