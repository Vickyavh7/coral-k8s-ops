# Kubernetes source (PR #420)

**Upstream:** [sources/community/k8s](https://github.com/withcoral/coral/tree/main/sources/community/k8s)  
**Merged:** [withcoral/coral#420](https://github.com/withcoral/coral/pull/420)

Query live cluster state — workloads, networking, storage, events, nodes — via the Kubernetes REST API.

## Install

```bash
kubectl proxy --port=8080
export K8S_BASE_URL=http://127.0.0.1:8080
coral source add --file sources/community/k8s/manifest.yaml
coral source test k8s
```

## Key tables

| Category | Tables |
|----------|--------|
| Workloads | `pods`, `deployments`, `daemonsets`, `statefulsets`, `replicasets`, `jobs`, `cronjobs` |
| Networking | `services`, `endpoints`, `ingresses`, `networkpolicies` |
| Storage | `persistentvolumeclaims` |
| Cluster | `nodes`, `events`, `configmaps`, `serviceaccounts` |

## Example queries

```sql
-- Failing pods (namespace-scoped, RBAC-friendly)
SELECT namespace, name, status, status_reason
FROM k8s.pods
WHERE namespace = 'production' AND status != 'Running'
LIMIT 20;

-- Deployment replica mismatch
SELECT namespace, name, replicas, available_replicas
FROM k8s.deployments
WHERE replicas != available_replicas
LIMIT 50;

-- Recent warning events
SELECT namespace, object_kind, object_name, reason, message
FROM k8s.events
WHERE type = 'Warning'
ORDER BY COALESCE(last_timestamp, event_time) DESC NULLS LAST
LIMIT 20;
```

More: [examples/k8s.sql](../examples/k8s.sql)

## RBAC

See [rbac/clusterrole.yaml](../rbac/clusterrole.yaml). Namespace filter rewrites to namespaced API paths for users without cluster-wide list.

## Notes

- Read-only v1; use `kubectl proxy` or pre-authenticated gateway
- `fetch_limit_default: 500` caps rows per query — add SQL `LIMIT` and filters on large clusters
