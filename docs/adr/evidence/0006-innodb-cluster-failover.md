# Evidence for ADR 0006: InnoDB Cluster failover on kind

Run on 2026-12-30 on an Apple Silicon Mac, in a temporary kind cluster with one control-plane node and three workers.

## Setup

- MySQL Operator 26.10.0-2.3.2, MySQL Server 8.4.13, MySQL Router 26.10.0
- Three MySQL members with required anti-affinity, one Router, 2 GiB volumes, 128 MB buffer pool
- The `-aarch64` images were retagged without the suffix in a local repository, to imitate the planned mirror
- A client inserted one row at a time through Router port 6446 and logged every acknowledged insert

## Results

| Check | Result |
|---|---|
| Three members and Router ready | About 1 minute, with images already on the nodes |
| Placement | One member per worker |
| Defaults set by the operator | GTID on, `ROW` binlog format, full row image, `log_replica_updates` on |
| Primary pod deleted by force | Another member took over, writes failed for about 2.4 seconds |
| Acknowledged rows lost | 0 of 305 |
| Deleted member rejoined | About 40 seconds, without help |
| Memory used by the four nodes | About 4.8 GB, including Kubernetes itself |

## Findings

**Router can use an old pod address.** The restarted member had a new IP address. When it was made primary again shortly afterwards, Router still tried the old address and refused writes for about 10 seconds. It then recovered without help. Clients must retry.

**GTID numbers go backwards.** Members allocate numbers from separate blocks of 1,000,000. After failover the new primary reached 1000244, and a later insert on the same primary received 66. This rules out the GTID number as a row version in [ADR 0011](../0011-replacingmergetree-version-and-deletes.md).

**Binlog positions differ between members.** At the same moment one member was writing `mysql.000004` and the others `mysql.000003`, at different offsets.

## Not covered

- amd64 nodes, and images pulled from a real mirror
- Node drain and loss of a volume
- Debezium reading the binlog during failover
