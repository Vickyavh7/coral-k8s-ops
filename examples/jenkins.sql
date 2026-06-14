-- Coral jenkins community source (PR #472)
-- Requires: JENKINS_BASE_URL, JENKINS_AUTHORIZATION (Basic header)

-- Job inventory
SELECT name, color, url
FROM jenkins.jobs
LIMIT 50;

-- Last build for a pipeline
SELECT job_name, build_number, result, commit_hash, build_url
FROM jenkins.builds
WHERE job_name = 'my-pipeline';

-- Failed last build
SELECT job_name, build_number, result, commit_hash
FROM jenkins.builds
WHERE job_name = 'api-deploy'
  AND result != 'SUCCESS';

-- Git SHA from job actions
SELECT job_name, git_sha
FROM jenkins.job_last_revision
WHERE job_name = 'my-pipeline';
