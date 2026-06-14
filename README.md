# coral-k8s-ops

**Query Kubernetes cluster state with SQL — powered by [Coral](https://github.com/withcoral/coral)**

A showcase and companion guide for the [Kubernetes community source](https://github.com/withcoral/coral/tree/main/sources/community/k8s) in the Coral ecosystem. Built for DevOps engineers and SREs who want relational triage over live cluster metadata without custom kubectl + jq pipelines.

Inspired by community builders like [@jishanahmed-shaikh](https://github.com/jishanahmed-shaikh/coral_intelligence).

---

## Why this exists

Kubernetes is the default deployment platform, but answering operational questions still means stitching together kubectl output, scripts, and dashboards:

- Which pods are failing across namespaces?
- Which events correlate with a crashing workload?
- Which deployments have replica mismatches?
- Which PVCs are stuck pending?

The Coral **k8s** community source exposes workloads, networking, storage, events, and nodes as SQL tables over the Kubernetes REST API — so you can join, filter, and aggregate cluster state in one query.

---

## Architecture

```
┌─────────────────┐     kubectl proxy / API gateway      ┌──────────────────────┐
│  Coral CLI/MCP  │ ───────────────────────────────────► │  Kubernetes API    │
│  (SQL runtime)  │         HTTP (K8S_BASE_URL)          │  (pods, RBAC, …)   │
└────────┬────────┘                                      └──────────────────────┘
         │
         ▼
   k8s.pods, k8s.events, k8s.deployments, …
   (16 read-only tables in upstream v0.1.3)
```

| Layer | Role |
|-------|------|
| **Coral** | Local-first SQL runtime; imports community source manifests |
| **k8s manifest** | HTTP DSL v3 spec mapping K8s list APIs → relational tables |
| **Auth path** | `kubectl proxy` (local) or pre-authenticated API gateway (prod) |
| **RBAC** | Read-only ClusterRole / namespace-scoped Role for list/get |

---

## Quick start

### 1. Install Coral

```bash
brew install withcoral/tap/coral
# or see https://withcoral.com/docs/getting-started/installation
```

### 2. Start kubectl proxy

```bash
kubectl proxy --port=8080
```

### 3. Add the k8s source

```bash
git clone https://github.com/withcoral/coral.git
cd coral
export K8S_BASE_URL=http://127.0.0.1:8080
coral source add --file sources/community/k8s/manifest.yaml
coral source test k8s
```

### 4. Run triage queries

```bash
coral query "SELECT namespace, name, status FROM k8s.pods WHERE status != 'Running' LIMIT 20"
```

See [examples/queries.sql](./examples/queries.sql) for more.

---

## Example queries

### Failing pods in a namespace

```sql
SELECT namespace, name, status, status_reason
FROM k8s.pods
WHERE namespace = 'production'
  AND status != 'Running'
LIMIT 20;
```

### Deployment replica mismatch

```sql
SELECT namespace, name, replicas, available_replicas
FROM k8s.deployments
WHERE replicas != available_replicas
LIMIT 50;
```

### Recent warning events

```sql
SELECT namespace, object_kind, object_name, reason, message,
       COALESCE(last_timestamp, event_time) AS event_at, count
FROM k8s.events
WHERE type = 'Warning'
ORDER BY COALESCE(last_timestamp, event_time) DESC NULLS LAST
LIMIT 20;
```

### Pods joined to node version

```sql
SELECT p.namespace, p.name, p.status, n.kubelet_version
FROM k8s.pods p
JOIN k8s.nodes n ON p.node_name = n.name
LIMIT 20;
```

---

## RBAC

Apply the read-only ClusterRole in [rbac/clusterrole.yaml](./rbac/clusterrole.yaml), or use namespace-scoped Roles when filtering with `WHERE namespace = '…'` on list tables.

---

## Upstream

| Resource | Link |
|----------|------|
| Coral repo | https://github.com/withcoral/coral |
| k8s manifest | https://github.com/withcoral/coral/tree/main/sources/community/k8s |
| Community sources docs | https://withcoral.com/docs/reference/community-sources |
| Write a custom source | https://withcoral.com/docs/guides/write-a-custom-source |

---

## Contributing

Improvements belong in the upstream manifest under `withcoral/coral`. Open an issue first per [CONTRIBUTING.md](https://github.com/withcoral/coral/blob/main/CONTRIBUTING.md), then submit a focused PR.

This repo is a **showcase and learning guide** — not a fork of the manifest.

---

## Author

**Vicky Avhad** — [GitHub](https://github.com/Vickyavh7) · [LinkedIn](https://www.linkedin.com/in/vicky-avhad-956982270/) · [Coral PRs](https://github.com/withcoral/coral/pulls?q=is%3Apr+author%3AVickyavh7+is%3Amerged)

Merged upstream: [#420 k8s](https://github.com/withcoral/coral/pull/420) · [#665 prometheus](https://github.com/withcoral/coral/pull/665) · [#472 jenkins](https://github.com/withcoral/coral/pull/472) · [#489 hubspot](https://github.com/withcoral/coral/pull/489)
