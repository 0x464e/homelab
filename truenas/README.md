# TrueNAS

Configuration for applications running on TrueNAS SCALE.

## Monitoring

Monitoring is collected by Prometheus and visualized in Grafana,
both running on the Docker VM.

### Local exporters

| Exporter | Purpose | Prometheus job |
|---|---|---|
| [Node Exporter](https://github.com/prometheus/node_exporter) | System resources, network, disk I/O, NFS and ZFS ARC | `node` |
| [SMART Exporter](https://github.com/prometheus-community/smartctl_exporter) | Physical disk health and SMART statistics | `smartctl` |
| [ZFS Exporter](https://github.com/katbyte/zfs-exporter) | Pool health, capacity, scrubs, vdev and disk performance, latency and errors | `zfs` |
| [SAS Exporter](https://github.com/katbyte/sas-exporter) | HBA health, temperature, PCIe and SAS links, controller and device errors | `sas` |

### Remote exporters

[TrueNAS Exporter](https://github.com/katbyte/truenas-exporter)
runs on the Docker VM as part of the observability stack.

It collects TrueNAS-specific information through the authenticated
WebSocket API, including datasets, snapshots, replication tasks,
services and system alerts.

Its Prometheus job is `truenas-health`.

The central monitoring configuration is maintained in
`../docker/observability/`.

## Deployment

Deploy each local application through the TrueNAS Web UI:

1. Navigate to Apps > Discover Apps > Install via YAML.
2. Use the directory name as the application name.
3. Paste the corresponding `docker-compose.yml`.
4. Install the application.

The Compose files in this repository are the source of truth.
Changes must be applied to the corresponding TrueNAS application
manually.

Do not install additional packages into the TrueNAS operating system
or modify its bundled binaries.

Keep API keys, private keys and other secrets outside the repository.

## SAS controller

- Hardware: Supermicro AOC-S3008L-L8e
- Controller: Broadcom / LSI SAS3008 (IT mode)
- Kernel driver: mpt3sas

SAS Exporter v0.5.0 has been tested successfully with this controller,
including PHY error counters and controller temperature readings.

The exporter reads controller temperature directly through
`/dev/mpt3ctl`, without requiring StorCLI or a privileged container.
