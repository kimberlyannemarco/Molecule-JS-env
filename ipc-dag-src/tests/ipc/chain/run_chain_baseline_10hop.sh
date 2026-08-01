#!/bin/bash
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"


echo "[10-Hop Baseline Chained Function Test] Alexa"
echo "frontend -> interact -> smarthome -> door -> light -> notification -> audit -> confirmation -> archive -> analytics -> report"

containers=(
    alexa-front
    alexa-interact
    alexa-smarthome
    alexa-door
    alexa-light
    alexa-notification
    alexa-audit
    alexa-confirmation
    alexa-archive
    alexa-analytics
    alexa-report
)

docker stop "${containers[@]}" > /dev/null 2>&1 || true

./docker_run-baseline-client.sh \
    tests/ipc/chain/front-interact \
    alexa-front

./docker_run-baseline-server.sh \
    tests/ipc/chain/front-interact \
    alexa-interact \
    12302

./docker_run-baseline-server.sh \
    tests/ipc/chain/interact-smarthome \
    alexa-smarthome \
    12303

./docker_run-baseline-server.sh \
    tests/ipc/chain/smarthome-door \
    alexa-door \
    12304

./docker_run-baseline-server.sh \
    tests/ipc/chain/door-light \
    alexa-light \
    12305

./docker_run-baseline-server.sh \
    tests/ipc/chain/light-notification \
    alexa-notification \
    12306

./docker_run-baseline-server.sh \
    tests/ipc/chain/notification-audit \
    alexa-audit \
    12307

./docker_run-baseline-server.sh \
    tests/ipc/chain/audit-confirmation \
    alexa-confirmation \
    12308

./docker_run-baseline-server.sh \
    tests/ipc/chain/confirmation-archive \
    alexa-archive \
    12309

./docker_run-baseline-server.sh \
    tests/ipc/chain/archive-analytics \
    alexa-analytics \
    12310

./docker_run-baseline-server.sh \
    tests/ipc/chain/analytics-report \
    alexa-report \
    12311

echo "[Test] Extended baseline functions started; test beginning"
sleep 3

./test_ipc.sh > /dev/null 2>&1

docker logs alexa-front \
    | sed -r "s/\x1B\[([0-9]{1,3}(;[0-9]{1,2})?)?[mGK]//g" \
    > alexa-front_logs.txt

docker logs alexa-interact \
    | sed -r "s/\x1B\[([0-9]{1,3}(;[0-9]{1,2})?)?[mGK]//g" \
    > alexa-interact_logs.txt

docker logs alexa-smarthome \
    | sed -r "s/\x1B\[([0-9]{1,3}(;[0-9]{1,2})?)?[mGK]//g" \
    > alexa-smarthome_logs.txt

docker logs alexa-door \
    | sed -r "s/\x1B\[([0-9]{1,3}(;[0-9]{1,2})?)?[mGK]//g" \
    > alexa-door_logs.txt

docker logs alexa-light \
    | sed -r "s/\x1B\[([0-9]{1,3}(;[0-9]{1,2})?)?[mGK]//g" \
    > alexa-light_logs.txt

docker logs alexa-notification \
    | sed -r "s/\x1B\[([0-9]{1,3}(;[0-9]{1,2})?)?[mGK]//g" \
    > alexa-notification_logs.txt

docker logs alexa-audit \
    | sed -r "s/\x1B\[([0-9]{1,3}(;[0-9]{1,2})?)?[mGK]//g" \
    > alexa-audit_logs.txt

docker logs alexa-confirmation \
    | sed -r "s/\x1B\[([0-9]{1,3}(;[0-9]{1,2})?)?[mGK]//g" \
    > alexa-confirmation_logs.txt

docker logs alexa-archive \
    | sed -r "s/\x1B\[([0-9]{1,3}(;[0-9]{1,2})?)?[mGK]//g" \
    > alexa-archive_logs.txt

docker logs alexa-analytics \
    | sed -r "s/\x1B\[([0-9]{1,3}(;[0-9]{1,2})?)?[mGK]//g" \
    > alexa-analytics_logs.txt

docker logs alexa-report \
    | sed -r "s/\x1B\[([0-9]{1,3}(;[0-9]{1,2})?)?[mGK]//g" \
    > alexa-report_logs.txt

docker stop "${containers[@]}" > /dev/null 2>&1 || true

caller_data=($(grep "callee " alexa-front_logs.txt | awk '{ print $9 }'))

for i in "${!caller_data[@]}"
do
    if [ "$i" -gt 0 ]; then
        caller_data_now=${caller_data[$i]}
        printf "#%s invocation: %s us\n" "$i" "$caller_data_now"
    fi
done
