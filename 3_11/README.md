# 3.11 Kubernetes cluster diagram

Two applications run in the cluster: a **Blog website** and a **Game server**.

```mermaid
flowchart LR
    DEV["💻 My own computer<br/>(kubectl apply -f ...)"]
    USER["🌐 User on the Internet<br/>HTTP GET blog.example.com"]
    EXTAPI["☁️ External API<br/>(outside the cluster)"]

    subgraph CLUSTER["Kubernetes Cluster"]
        direction LR

        subgraph N1["Host machine 1 — Control plane node"]
            API["API server"]
            SCHED["Scheduler"]
            ETCD[("etcd<br/>cluster state")]
        end

        ING["Ingress / Load balancer"]

        subgraph N2["Host machine 2 — Worker node"]
            KUBELET2["kubelet"]
            subgraph PB1["Pod: blog-1"]
                CB1["Container: blog app"]
            end
            subgraph PG1["Pod: game-1"]
                CG1["Container: game server"]
            end
        end

        subgraph N3["Host machine 3 — Worker node"]
            KUBELET3["kubelet"]
            subgraph PB2["Pod: blog-2"]
                CB2["Container: blog app"]
            end
            subgraph PDB["Pod: blog-db"]
                CDB["Container: Postgres"]
            end
            VOL[("Volume<br/>(PersistentVolume for DB data)")]
        end

        SVCB["Service: blog-service"]
        SVCG["Service: game-service"]
        SVCDB["Service: blog-db-service"]
    end

    DEV -- "kubectl sends instructions" --> API
    API --> SCHED
    API <--> ETCD
    API -- "schedules Pods" --> KUBELET2
    API -- "schedules Pods" --> KUBELET3

    USER -- "HTTP request" --> ING
    ING -- "/ (blog)" --> SVCB
    ING -- "/play (game)" --> SVCG
    SVCB --> PB1
    SVCB --> PB2
    SVCG --> PG1
    CB1 --> SVCDB
    CB2 --> SVCDB
    SVCDB --> PDB
    CDB --- VOL
    CG1 -- "calls" --> EXTAPI
```

## How it works
- **Cluster:** three host machines. One runs the **control plane**, and two are **worker nodes** that run the apps.
- **My computer** sends instructions with **kubectl** to the **API server**. The **scheduler** decides which worker node each **Pod** runs on, and the **kubelet** on that node starts it.
- **Pod:** the smallest unit Kubernetes runs. Each Pod wraps one or more **Containers**.
- **Service:** a stable address for a group of Pods. `blog-service` load-balances between `blog-1` and `blog-2`, which run on different machines.
- **Volume:** the Postgres Pod stores its data on a **PersistentVolume**, so the data survives if the Pod restarts.
- **HTTP from the internet:** the request reaches the **Ingress / load balancer**, which routes `/` to `blog-service` and `/play` to `game-service`. The Service then forwards it to one of the matching Pods.
- The game server also calls an **external API** outside the cluster.
