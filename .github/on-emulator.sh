#!/bin/bash
# Runs a whole day inside the app on the emulator, then tries the release build against a real office.
set -e
mkdir -p phone
(cd app && flutter test integration_test/day_test.dart -d emulator-5554 --dart-define=CI=true)

(cd server && exec dart run laffa_server --demo --english --data "$RUNNER_TEMP/office" --port 8080 < /dev/null) > phone/office.log 2>&1 &
trap 'pkill -f laffa_server || true' EXIT # a program left behind would keep the job open
timeout 120 bash -c 'until curl -sf -o /dev/null http://127.0.0.1:8080/login; do sleep 1; done'
python3 .github/try-release.py release.apk phone/office.log "$RUNNER_TEMP/office/demo.db"
