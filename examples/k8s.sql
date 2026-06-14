-- Coral k8s community source — example operational queries
-- Requires: kubectl proxy --port=8080 && coral source add --file sources/community/k8s/manifest.yaml

-- Failing pods (namespace-scoped, RBAC-friendly)
SELECT namespace, name, status, status_reason
FROM k8s.pods
WHERE namespace = 'production'
  AND status != 'Running'
LIMIT 20;

-- Deployment replica mismatch
SELECT namespace, name, replicas, available_replicas
FROM k8s.deployments
WHERE replicas != available_replicas
LIMIT 50;

-- Recent warning events
SELECT namespace, object_kind, object_name, reason, message,
       COALESCE(last_timestamp, event_time) AS event_at, count
FROM k8s.events
WHERE type = 'Warning'
ORDER BY COALESCE(last_timestamp, event_time) DESC NULLS LAST
LIMIT 20;

-- Events for a specific pod
SELECT namespace, reason, message, object_name,
       COALESCE(last_timestamp, event_time) AS event_at, count
FROM k8s.events
WHERE object_kind = 'Pod'
  AND object_name = 'api-service'
ORDER BY COALESCE(last_timestamp, event_time) DESC NULLS LAST
LIMIT 20;

-- Pending PVCs
SELECT namespace, name, phase, storage_class
FROM k8s.persistentvolumeclaims
WHERE phase = 'Pending'
LIMIT 20;

-- Pods on a node (relational join)
SELECT p.namespace, p.name, p.status, n.kubelet_version
FROM k8s.pods p
JOIN k8s.nodes n ON p.node_name = n.name
LIMIT 20;

-- Label-filtered pods
SELECT namespace, name, status
FROM k8s.pods
WHERE namespace = 'kube-system'
  AND label_selector = 'k8s-app=kube-dns'
LIMIT 50;
