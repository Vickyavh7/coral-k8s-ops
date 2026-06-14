-- Coral prometheus community source (PR #665)
-- Requires: PROMETHEUS_BASE_URL=http://127.0.0.1:9090

-- Scrape health overview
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

-- Alerts by severity
SELECT severity, COUNT(*) AS alert_count
FROM prometheus.alerts
WHERE alert_state = 'firing'
GROUP BY severity
ORDER BY alert_count DESC;
