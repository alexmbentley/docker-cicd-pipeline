# Docker CI/CD Pipeline

A GitHub Actions pipeline that **builds** a container image, **tests** it, and **pushes** it to Docker Hub, but only when the test passes on `main`.

![Build, test and push](https://github.com/alexmbentley/docker-cicd-pipeline/actions/workflows/build-test-push.yml/badge.svg)

## How it works

```mermaid
flowchart LR
    A[Push or PR to main] --> B[Build image]
    B --> C[Smoke test:<br/>run container + curl]
    C -->|fails| X[Stop: nothing pushed]
    C -->|passes, PR| P[Done: checked, not published]
    C -->|passes, push to main| D[Log in to Docker Hub]
    D --> E[Tag: commit SHA + latest]
    E --> F[Push to Docker Hub]
```

1. **Build** the image with Docker Buildx and load it into the runner, without pushing.
2. **Smoke test:** start the container, wait for Nginx, and check the page is actually served (`curl` + `grep`).
3. **Publish** (push to `main` only): log in, tag the image with the **commit SHA** and `latest`, and push.

Pull requests run steps 1 and 2 only, so unmerged code is never published.

## Design decisions

| Decision | Why |
|---|---|
| Test before push | A broken image never reaches the registry |
| No push on pull requests | Unreviewed code isn't published, and PRs from forks don't get secrets |
| Tag with the commit SHA | Every image traces back to exactly one commit, so any version can be rolled back |
| Docker Hub **access token** in GitHub Secrets | No password in the repo or logs; the token can be revoked on its own |
| Copy only `site/` into the image | Nothing else in the repo (Dockerfile, workflow) gets served |
| GitHub Actions layer cache | Faster rebuilds when only the site changes |

## Run it yourself

**Locally:**
```bash
docker build -t docker-cicd-pipeline .
docker run -d -p 8080:80 docker-cicd-pipeline
```
Then open http://localhost:8080.

**In your own fork**, add two repository secrets (Settings → Secrets and variables → Actions):

| Secret | Value |
|---|---|
| `DOCKERHUB_USERNAME` | your Docker Hub username |
| `DOCKERHUB_TOKEN` | a Docker Hub access token with Read & Write |

## Project structure

```
.
├── .github/workflows/build-test-push.yml   # the pipeline
├── site/index.html                         # the page Nginx serves
├── Dockerfile                              # nginx:alpine + the site
└── .dockerignore
```

## Next steps

- Push to **AWS ECR** using OIDC (no long-lived AWS keys)
- Scan the image for vulnerabilities (e.g. Trivy) before pushing
- Deploy the image to **AWS ECS**

## Tech

GitHub Actions · Docker · Docker Buildx · Nginx · Docker Hub
