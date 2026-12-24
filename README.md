# DevOps with Docker: Part 3

My solutions to Part 3 of [DevOps with Docker](https://courses.mooc.fi/org/uh-cs/courses/devops-with-docker) (University of Helsinki × Eficode): building images automatically, and making them smaller and safer.

## What's inside

| Folder | What I did |
|---|---|
| `3_3` | `builder.sh`: clones a GitHub repository, builds its image and pushes it to Docker Hub |
| `3_4` | Packaged that builder script in its own Docker image (`FROM docker`) |
| `3_5` | Backend and frontend images that run as an **unprivileged user** instead of root |
| `3_6` | Fewer layers: related commands combined into single `RUN` steps |
| `3_7` | Switched to **Alpine** base images and cleaned build caches in the same layer |
| `3_89` | **Multi-stage builds**: the frontend builds with Node and serves only the built files; the backend compiles a static Go binary and ships it in a `scratch` image |
| `3_11` | Diagram of a Kubernetes cluster (control plane, worker nodes, pods, ingress, volumes) in Mermaid |
| `code/` | The course's example frontend and backend source |

## Example: the multi-stage backend (`3_89/Dockerfile.backend`)

```dockerfile
FROM golang:1.16-alpine AS build
WORKDIR /myproject
COPY code/example-backend .
RUN CGO_ENABLED=0 go build -o server

FROM scratch
COPY --from=build /myproject/server /server
USER 1000:1000
EXPOSE 8080
CMD ["/server"]
```

The final image contains only the compiled binary: no shell, no package manager and no Go toolchain.

## Run the builder

```bash
cd 3_3
./builder.sh <github-user>/<repo> <dockerhub-user>/<image>
```

## Tests

`.github/workflows/tests.yml` runs the course's checks on every push.

Part 1 (Dockerfiles): [devops-with-docker-part1](https://github.com/Mhammad-Ali/devops-with-docker-part1) · Part 2 (Docker Compose): [devops-with-docker-part2](https://github.com/Mhammad-Ali/devops-with-docker-part2)
