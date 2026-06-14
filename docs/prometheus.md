# Prometheus source (PR #665)

**Upstream:** [sources/community/prometheus](https://github.com/withcoral/coral/tree/main/sources/community/prometheus)  
**Merged:** [withcoral/coral#665](https://github.com/withcoral/coral/pull/665)

Query scrape health and active alerts from Prometheus with SQL.

## Install

```bash
export PROMETHEUS_BASE_URL=http://127.0.0.1:9090
curl -sf "$PROMETHEUS_BASE_URL/-/healthy" && echo OK
coral source add --file sources/community/prometheus/manifest.yaml
coral source test prometheus
```

## Tables

| Table | Description |
|-------|-------------|
| `query_up` | PromQL `up` — scrape health per target |
| `alerts` | Active alerts from `/api/v1/alerts` |

## Example queries

```sql
-- Scrape health
SELECT metric_name, instance, job, sample_value
FROM prometheus.query_up
LIMIT 20;

-- Targets not up
SELECT instance, job, sample_value
FROM prometheus.query_up
WHERE sample_value < 1
LIMIT 20;

-- Firing alerts
SELECT alert_name, alert_state, severity, namespace, pod, summary
FROM prometheus.alerts
WHERE alert_state = 'firing'
LIMIT 20;
```

More: [examples/prometheus.sql](../examples/prometheus.sql)

## Join with k8s

```sql
SELECT a.alert_name, a.pod, p.status
FROM prometheus.alerts a
JOIN k8s.pods p ON a.pod = p.name AND a.namespace = p.namespace
WHERE a.alert_state = 'firing'
LIMIT 20;
```

## Notes

- `query_up` uses Prometheus `limit=500` on the query API
- `alerts` has no server-side limit — use SQL `LIMIT`
- Read-only; no arbitrary PromQL table in v1
