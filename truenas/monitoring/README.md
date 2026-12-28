# TrueNAS monitoring

Custom Prometheus metrics collected using native TrueNAS cron jobs
and exposed through the Node Exporter textfile collector.

## HBA

- Hardware: Supermicro AOC-S3008L-L8e
- Controller: Broadcom / LSI SAS3008 (IT mode)
- Kernel driver: mpt3sas
- StorCLI version: 007.3603.0000.0000 (P37)

The bundled TrueNAS StorCLI version 007.2807 did not detect the
controller. P37 successfully reports its ROC temperature.

## Persistent storage

Create a Generic dataset named `vault/monitoring` using the TrueNAS UI.
The dataset must be mounted automatically, allow execution, and be
owned by root without write access for ordinary users.

Directory structure:

    /mnt/vault/monitoring/
    ├── bin/
    │   └── storcli64
    ├── collect-hba.sh
    └── textfile/
        └── hba.prom

Do not install additional packages into the TrueNAS operating system
or replace the bundled StorCLI binary.

## Install StorCLI

Run as root on TrueNAS:

```bash
mkdir -p /root/storcli-download
cd /root/storcli-download

curl -fLO \
    https://docs.broadcom.com/docs-and-downloads/host-bus-adapters/host-bus-adapters-common-files/sas_sata_nvme_12g_p37/STORCLI_SAS3.5_P37.zip

echo "aa864c1055eb1488368593f72c0d064177fc53bd5857e4ac126a2b5a1784b754  STORCLI_SAS3.5_P37.zip" |
    sha256sum -c - &&
    unzip STORCLI_SAS3.5_P37.zip -d unpacked

deb=$(find unpacked -type f \
    -path '*/Ubuntu/storcli*_all.deb' -print -quit)

test -n "$deb" &&
    dpkg-deb -x "$deb" extracted
```

Install the extracted binary into the persistent dataset:

```bash
bash -e <<'SETUP'
base=/mnt/vault/monitoring

mountpoint -q "$base"

install -d -m 0700 "$base/bin"
install -d -m 0755 "$base/textfile"

install -m 0700 \
    /root/storcli-download/extracted/opt/MegaRAID/storcli/storcli64 \
    "$base/bin/storcli64"

"$base/bin/storcli64" /c0 show all nolog |
    grep -Ei 'CLI Version|Temperature'
SETUP
```

The proprietary StorCLI binary is intentionally not stored in Git.

## Collector configuration

Copy `collect-hba.sh` from this repository to
`/mnt/vault/monitoring/collect-hba.sh`.

Ensure that it is owned by root and has permissions `0700`.

Test the script:

```bash
/mnt/vault/monitoring/collect-hba.sh
cat /mnt/vault/monitoring/textfile/hba.prom
```

Configure a cron job through System > Advanced Settings > Cron Jobs:

| Setting | Value |
|---|---|
| Description | Collect HBA temperature metrics |
| Command | `/bin/bash /mnt/vault/monitoring/collect-hba.sh` |
| User | root |
| Schedule | Every minute (`* * * * *`) |
| Hide standard output | Yes |
| Hide standard error | No |
| Enabled | Yes |

## Node Exporter

Install a custom TrueNAS application named `node-exporter`
using Install via YAML and the contents of `../node-exporter/docker-compose.yml`.

Only the textfile collector is enabled. The container has read-only
access to the metrics directory and no direct hardware access.

Additional collectors can write their own `.prom` files into the
same directory without requiring another exporter.

## Prometheus

The scrape configuration is maintained in
`docker/observability/prometheus.yml`.

Endpoint: `http://192.168.10.5:9100/metrics`

Job: `truenas-textfile`

Instance: `truenas`

## Verification

```bash
curl -fsS http://192.168.10.5:9100/metrics |
    grep -E '^(truenas_hba_|node_textfile_)'
```

Relevant PromQL queries:

- `truenas_hba_temperature_celsius`
- `truenas_hba_collection_success`
- `up{job="truenas-textfile"}`
- `time() - node_textfile_mtime_seconds{job="truenas-textfile"}`

Monitor both collection success and file freshness to detect failures
after TrueNAS or StorCLI upgrades.
