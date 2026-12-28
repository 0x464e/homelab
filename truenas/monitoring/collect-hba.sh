#!/bin/bash
set -euo pipefail

export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
umask 077

base=/mnt/vault/monitoring
output="$base/textfile/hba.prom"

exec 9>"$base/hba.lock"
flock -n 9 || exit 0

tmp=$(mktemp "$base/textfile/.hba.XXXXXX")
trap 'rm -f -- "$tmp"' EXIT

if temperature=$(
    timeout --kill-after=5s 30s \
        "$base/bin/storcli64" /cALL show all J nolog |
        jq -er '
            [
                .Controllers[]
                | select(."Command Status".Status == "Success")
                | ."Response Data"
                | select(.Basics.Controller == 0)
                | .HwCfg
                | (
                    ."ROC temperature(Degree Celsius)"
                    // ."ROC temperature(Degree Celcius)"
                )
                | select(type == "number")
            ]
            | if length == 1 then .[0]
              else error("Missing or ambiguous HBA temperature")
              end
        '
); then
    cat > "$tmp" <<METRICS
# HELP truenas_hba_temperature_celsius HBA ROC temperature in degrees Celsius.
# TYPE truenas_hba_temperature_celsius gauge
truenas_hba_temperature_celsius{controller="0",model="LSI3008-IT"} $temperature
# HELP truenas_hba_collection_success Whether HBA metric collection succeeded.
# TYPE truenas_hba_collection_success gauge
truenas_hba_collection_success 1
METRICS
    result=0
else
    cat > "$tmp" <<METRICS
# HELP truenas_hba_collection_success Whether HBA metric collection succeeded.
# TYPE truenas_hba_collection_success gauge
truenas_hba_collection_success 0
METRICS
    echo "HBA temperature collection failed" >&2
    result=1
fi

chmod 0644 "$tmp"
mv -f "$tmp" "$output"

exit "$result"
