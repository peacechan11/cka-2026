# CKA Practice Labs — Organized by Exam Category (Q1–Q16)

All 16 CKA practice labs and question cards organized into the **5 official CNCF CKA Exam Domains**.

Each `Question-X` folder contains:
- `Question.bash` — Task description
- `Question-X.png` — Question card image
- `LabSetUp.bash` — Killercoda lab setup script
- `SolutionNotes.bash` — Step-by-step solution commands
- `validate.sh` — Auto-validation script

---

## Categories & Questions

### 1. Cluster Architecture, Installation & Configuration (`25%`) — [`01-cluster-architecture/`](./01-cluster-architecture)
- `Question-3` — Prepare Linux Node (`cri-dockerd` & `sysctl`)
- `Question-10` — Argo CD Helm Chart Template without CRDs
- `Question-14` — Extract `cert-manager` CRDs & Certificate Docs

### 2. Workloads & Scheduling (`15%`) — [`02-workloads-and-scheduling/`](./02-workloads-and-scheduling)
- `Question-1` — HorizontalPodAutoscaler (`apache-server` in `autoscale`)
- `Question-4` — Adjust WordPress Pod Resource Requests (`relative-fawn`)
- `Question-5` — Add Streaming Sidecar Container (`synergy-leverager`)
- `Question-9` — PriorityClass `high-priority` & Patch Deployment (`busybox-logger`)

### 3. Services & Networking (`20%`) — [`03-services-and-networking/`](./03-services-and-networking)
- `Question-2` — Create Ingress Resource (`echo` in `sound-repeater`)
- `Question-6` — Install Calico CNI with NetworkPolicy Support
- `Question-8` — Reconfigure Deployment Port 80 & NodePort Service (`spline-reticulator`)
- `Question-12` — Choose & Apply Least-Permissive NetworkPolicy (`~/netpol`)
- `Question-15` — Update NGINX ConfigMap to Allow TLSv1.2 (`nginx-static`)
- `Question-16` — Migrate Ingress to Kubernetes Gateway API (`web-app`)

### 4. Storage (`10%`) — [`04-storage/`](./04-storage)
- `Question-7` — Create Default StorageClass (`local-path` with `WaitForFirstConsumer`)
- `Question-11` — Restore MariaDB Deployment Using Retained PV

### 5. Troubleshooting (`30%`) — [`05-troubleshooting/`](./05-troubleshooting)
- `Question-13` — Troubleshoot Migrated Kubeadm Cluster (`kube-apiserver` / `etcd`)

---

## Usage on Killercoda

```bash
# Example: Run Question 1 from Workloads & Scheduling
./02-workloads-and-scheduling/Question-1/LabSetUp.bash
cat ./02-workloads-and-scheduling/Question-1/Question.bash

# After solving in terminal:
./02-workloads-and-scheduling/Question-1/validate.sh
```
