# 0006. Run MySQL as an InnoDB Cluster with MySQL Operator

- Status: Accepted
- Date: 2026-12-30
- Deciders: hungfnguyen

## Context

The source should fail over like a production database, because surviving failover is one of the hardest parts of CDC.

Checked on 2026-12-28:

- Operator series 8.4 and 9.7 are discontinued. The operator now has a single release line that also supports MySQL Server 8.4.
- Oracle publishes each architecture under its own tag: plain tags are amd64 only, and arm64 images end in `-aarch64`.
- The operator builds image names from the version and does not select an architecture.
- MySQL Router has no `8.4.13` tag, while its version defaults to the server version.

## Decision

- Run a three-member InnoDB Cluster with MySQL Router.
- Use the current operator release with **MySQL Server 8.4 LTS**.
- Mirror the amd64 and arm64 images to Docker Hub as multi-architecture images, and point `imageRepository` at the mirror.
- Set the Router version explicitly.

## Consequences

- One set of values works on Mac and Linux.
- The mirror must be updated with every version change.
- Every table needs a primary key, as Group Replication requires.
- Three members use more memory than a single instance.
- Clients must retry: Router can refuse writes for some seconds after a member changes its address.

## Alternatives considered

- **Single MySQL StatefulSet:** lighter, but cannot exercise failover.
- **Percona operators:** mature, but move away from upstream MySQL.
- **MySQL Server 9.7 LTS:** newer, and supported since Debezium 3.7 at the latest. Kept as the target of an upgrade exercise with CDC running.
- **Architecture-specific tags in values:** works without a mirror, but needs different configuration per machine.

## Validation

A three-member cluster was tested on kind on arm64. Deleting the primary stopped writes for about 2.4 seconds and lost no acknowledged rows. Router 26.10.0 worked with Server 8.4.13. See [the test results](evidence/0006-innodb-cluster-failover.md).

Still to verify during implementation: amd64 nodes, and images pulled from the Docker Hub mirror.
