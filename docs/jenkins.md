# Jenkins source (PR #472)

**Upstream:** [sources/community/jenkins](https://github.com/withcoral/coral/tree/main/sources/community/jenkins)  
**Merged:** [withcoral/coral#472](https://github.com/withcoral/coral/pull/472)

Query Jenkins jobs, last build results, and Git revision metadata via the REST JSON API.

## Install

```bash
export JENKINS_BASE_URL=http://127.0.0.1:8081
export JENKINS_AUTHORIZATION="Basic $(echo -n 'admin:YOUR_API_TOKEN' | base64 -w0)"
# macOS: base64 | tr -d '\n' instead of base64 -w0

coral source add --file sources/community/jenkins/manifest.yaml
coral source test jenkins
```

Create API token: **User → Configure → API Token**

## Tables

| Table | Description |
|-------|-------------|
| `jobs` | Top-level job inventory |
| `builds` | Last build number, result, commit hash |
| `job_last_revision` | Git SHA from job actions |
| `job_git_sha_by_action_index` | Git SHA via indexed actions path |

## Example queries

```sql
-- All jobs
SELECT name, color, url FROM jenkins.jobs LIMIT 50;

-- Last build for a pipeline
SELECT job_name, build_number, result, commit_hash, build_url
FROM jenkins.builds
WHERE job_name = 'my-pipeline';

-- Failed last build
SELECT job_name, build_number, result
FROM jenkins.builds
WHERE job_name = 'api-deploy' AND result != 'SUCCESS';
```

More: [examples/jenkins.sql](../examples/jenkins.sql)

## Join with k8s (CI ↔ cluster)

When CI injects `commit_hash` into pod annotations:

```sql
SELECT b.job_name, b.commit_hash, p.namespace, p.name, p.status
FROM jenkins.builds b
JOIN k8s.pods p ON b.commit_hash = p.annotation_commit_hash
WHERE b.result = 'FAILURE'
LIMIT 20;
```

## Notes

- `JENKINS_AUTHORIZATION` must be full `Basic ...` header (bare token → 403)
- Read-only v1; last build per job, not full history
