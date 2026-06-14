# coral-k8s-ops

**Coral community sources — showcase & runbook for 4 merged PRs**

Query Kubernetes, Prometheus, Jenkins, and HubSpot with SQL via [Coral](https://github.com/withcoral/coral). This repo documents the community sources I contributed upstream — setup, example queries, cross-source joins, and validation steps.

| Source | Merged PR | Tables | Docs |
|--------|-----------|--------|------|
| **Kubernetes** | [#420](https://github.com/withcoral/coral/pull/420) | 16+ | [docs/k8s.md](./docs/k8s.md) |
| **Prometheus** | [#665](https://github.com/withcoral/coral/pull/665) | 2 | [docs/prometheus.md](./docs/prometheus.md) |
| **Jenkins** | [#472](https://github.com/withcoral/coral/pull/472) | 4 | [docs/jenkins.md](./docs/jenkins.md) |
| **HubSpot** | [#489](https://github.com/withcoral/coral/pull/489) | 6 | [docs/hubspot.md](./docs/hubspot.md) |

Upstream manifests: [`withcoral/coral/sources/community/`](https://github.com/withcoral/coral/tree/main/sources/community)

---

## Why this exists

DevOps and platform teams need relational answers across live systems without maintaining one-off scripts:

- Which pods are failing and what events correlate?
- Which Prometheus targets are down?
- Which Jenkins jobs last failed and on which commit?
- Which HubSpot contacts match Stripe customers?

Coral community sources expose these APIs as SQL tables — joinable in one runtime, local-first, agent-ready.

---

## Architecture

```
                    ┌─────────────────────────────────────┐
                    │         Coral CLI / MCP             │
                    │    (local-first SQL runtime)        │
                    └──────────┬──────────────────────────┘
                               │
       ┌───────────┬───────────┼───────────┬───────────┐
       ▼           ▼           ▼           ▼           ▼
   k8s.*     prometheus.*  jenkins.*   hubspot.*   (bundled:
   REST API   :9090 API    Jenkins     HubSpot      stripe, etc.)
              query/alerts  JSON API    CRM v3
```

**Cross-source example:** join Prometheus firing alerts → Kubernetes pod status:

```sql
SELECT a.alert_name, a.pod, a.namespace, p.status
FROM prometheus.alerts a
JOIN k8s.pods p ON a.pod = p.name AND a.namespace = p.namespace
WHERE a.alert_state = 'firing'
LIMIT 20;
```

See [examples/cross-source.sql](./examples/cross-source.sql).

---

## Quick start

### 1. Install Coral

```bash
brew install withcoral/tap/coral
# https://withcoral.com/docs/getting-started/installation
```

### 2. Clone upstream (for manifests)

```bash
git clone https://github.com/withcoral/coral.git
cd coral
```

### 3. Add sources you need

```bash
# Kubernetes (kubectl proxy on :8080)
export K8S_BASE_URL=http://127.0.0.1:8080
kubectl proxy --port=8080 &
coral source add --file sources/community/k8s/manifest.yaml
coral source test k8s

# Prometheus
export PROMETHEUS_BASE_URL=http://127.0.0.1:9090
coral source add --file sources/community/prometheus/manifest.yaml
coral source test prometheus

# Jenkins (Basic auth header required)
export JENKINS_BASE_URL=http://127.0.0.1:8081
export JENKINS_AUTHORIZATION="Basic $(echo -n 'admin:YOUR_API_TOKEN' | base64 -w0)"
coral source add --file sources/community/jenkins/manifest.yaml
coral source test jenkins

# HubSpot
export HUBSPOT_ACCESS_TOKEN=pat-na1-...
coral source add --file sources/community/hubspot/manifest.yaml
coral source test hubspot
```

### 4. Run queries

```bash
coral query "SELECT namespace, name, status FROM k8s.pods WHERE status != 'Running' LIMIT 10"
```

---

## Example queries by source

| Source | Example |
|--------|---------|
| k8s | Failing pods, replica mismatches, RBAC audit — [examples/k8s.sql](./examples/k8s.sql) |
| prometheus | Scrape health, firing alerts — [examples/prometheus.sql](./examples/prometheus.sql) |
| jenkins | Job inventory, failed builds, git SHA — [examples/jenkins.sql](./examples/jenkins.sql) |
| hubspot | Contacts, deals pipeline, CRM search — [examples/hubspot.sql](./examples/hubspot.sql) |
| **Cross-source** | Alerts ↔ pods, CI commit ↔ cluster — [examples/cross-source.sql](./examples/cross-source.sql) |

---

## Validation checklist

```bash
make lint-sources                                    # in coral repo
coral source lint sources/community/k8s/manifest.yaml
coral source test k8s
coral source test prometheus
coral source test jenkins
coral source test hubspot
```

---

## RBAC (Kubernetes source)

Apply [rbac/clusterrole.yaml](./rbac/clusterrole.yaml) for cluster-wide list access, or use namespace filters for scoped RBAC.

---

## Contributing upstream

Improvements belong in [withcoral/coral](https://github.com/withcoral/coral). Open an issue first per [CONTRIBUTING.md](https://github.com/withcoral/coral/blob/main/CONTRIBUTING.md).

This repo is a **showcase and learning guide** — not a manifest fork.

---

## Author

**Vicky Avhad** — [GitHub](https://github.com/Vickyavh7) · [LinkedIn](https://www.linkedin.com/in/vicky-avhad-956982270/)

Merged PRs: [#420 k8s](https://github.com/withcoral/coral/pull/420) · [#665 prometheus](https://github.com/withcoral/coral/pull/665) · [#472 jenkins](https://github.com/withcoral/coral/pull/472) · [#489 hubspot](https://github.com/withcoral/coral/pull/489)
