-- Evidence for ADR 0011: which version column keeps ReplacingMergeTree correct?
-- Run from the repository root:
--   docker run --rm -i clickhouse/clickhouse-server:25.8 clickhouse-local --multiquery < docs/adr/evidence/0011-rmt-version.sql

-- 1. row_version: the delete carries the same version as the last update.
CREATE TABLE t1 (id UInt64, val String, v UInt64, d UInt8) ENGINE = ReplacingMergeTree(v, d) ORDER BY id;
INSERT INTO t1 VALUES (1, 'insert', 1, 0);
INSERT INTO t1 VALUES (1, 'update', 2, 0);
INSERT INTO t1 VALUES (1, 'update', 2, 1);
SELECT '1. row_version, in order', count() AS rows, if(rows = 0, 'correct', 'WRONG') FROM t1 FINAL;

-- 2. row_version: the update is delivered again after the delete.
INSERT INTO t1 VALUES (1, 'update', 2, 0);
SELECT '2. row_version, update redelivered', count() AS rows, if(rows = 0, 'correct', 'WRONG') FROM t1 FINAL;

-- 3. row_version: the row is inserted again after the delete and restarts at 1.
CREATE TABLE t3 AS t1;
INSERT INTO t3 VALUES (1, 'insert', 1, 0);
INSERT INTO t3 VALUES (1, 'update', 2, 0);
INSERT INTO t3 VALUES (1, 'update', 2, 1);
INSERT INTO t3 VALUES (1, 'insert again', 1, 0);
SELECT '3. row_version, re-insert', count() AS rows, if(rows = 1, 'correct', 'WRONG') FROM t3 FINAL;

-- 4. Kafka offset: update, delete and re-insert, then the sink delivers old records again.
CREATE TABLE t4 AS t1;
INSERT INTO t4 VALUES (1, 'insert', 10, 0);
INSERT INTO t4 VALUES (1, 'update', 11, 0);
INSERT INTO t4 VALUES (1, 'update', 12, 1);
INSERT INTO t4 VALUES (1, 'insert again', 13, 0);
INSERT INTO t4 VALUES (1, 'update', 11, 0);
INSERT INTO t4 VALUES (1, 'update', 12, 1);
SELECT '4. Kafka offset, re-insert and redelivery', count() AS rows, if(groupArray(val) = ['insert again'], 'correct', 'WRONG') FROM t4 FINAL;

-- 5. Kafka offset: the delete is the last change, then the update is delivered again.
CREATE TABLE t5 AS t1;
INSERT INTO t5 VALUES (1, 'update', 11, 0);
INSERT INTO t5 VALUES (1, 'update', 12, 1);
INSERT INTO t5 VALUES (1, 'update', 11, 0);
SELECT '5. Kafka offset, update redelivered', count() AS rows, if(rows = 0, 'correct', 'WRONG') FROM t5 FINAL;
