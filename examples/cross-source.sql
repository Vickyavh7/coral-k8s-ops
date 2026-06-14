-- Cross-source joins across Coral community sources
-- Load k8s + prometheus (and optionally jenkins, hubspot, stripe) before running

-- Prometheus firing alerts → Kubernetes pod status
SELECT a.alert_name, a.alert_state, a.severity,
       a.namespace, a.pod, p.status, p.status_reason
FROM prometheus.alerts a
JOIN k8s.pods p
  ON a.pod = p.name AND a.namespace = p.namespace
WHERE a.alert_state = 'firing'
LIMIT 20;

-- Down scrape targets → pods on same node (when instance label matches node IP)
SELECT u.instance, u.job, u.sample_value, n.name AS node_name, n.status
FROM prometheus.query_up u
JOIN k8s.nodes n ON u.instance LIKE n.name || ':%' OR u.instance LIKE '%' || n.internal_ip || '%'
WHERE u.sample_value < 1
LIMIT 20;

-- Jenkins failed build → pods with matching commit annotation (when CI injects it)
SELECT b.job_name, b.build_number, b.result, b.commit_hash,
       p.namespace, p.name, p.status
FROM jenkins.builds b
JOIN k8s.pods p ON b.commit_hash = p.annotation_commit_hash
WHERE b.result = 'FAILURE'
LIMIT 20;

-- HubSpot contact → Stripe customer (requires bundled stripe source)
SELECT s.email, c.firstname, c.lastname, d.dealname, d.dealstage
FROM stripe.customers s
JOIN hubspot.contacts c ON LOWER(s.email) = LOWER(c.email)
JOIN hubspot.deals d ON d.hubspot_owner_id = c.hubspot_owner_id
WHERE d.dealstage NOT IN ('closedwon', 'closedlost')
LIMIT 20;
