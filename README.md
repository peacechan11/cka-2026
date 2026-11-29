# CKA 2026 — Killercoda Practice Labs (Questions 1–16)

Hands-on CKA practice labs structured in the `CKA-PREP` format for the **Killercoda CKA Playground** (`https://github.com/peacechan11/cka-2026`).

## Repository Structure

Each question has its own folder named `Question-X` (`Question-1` through `Question-16`), containing:
- `Question.bash` — The lab task description
- `LabSetUp.bash` — Executable script to prepare the Killercoda lab environment
- `SolutionNotes.bash` — Step-by-step solution commands
- `validate.sh` — Executable script to validate your solution

## Questions Overview

| Question | Topic |
|---|---|
| `Question-1` | HorizontalPodAutoscaler (`apache-server` in `autoscale`) |
| `Question-2` | Ingress Resource (`echo` in `sound-repeater`) |
| `Question-3` | Prepare Linux Node (`cri-dockerd` & `sysctl`) |
| `Question-4` | WordPress Pod Resource Requests (`relative-fawn`) |
| `Question-5` | Sidecar Container (`synergy-leverager`) |
| `Question-6` | Install Calico CNI with NetworkPolicy Support |
| `Question-7` | Create Default StorageClass (`local-path`) |
| `Question-8` | Deployment Port 80 & NodePort (`spline-reticulator`) |
| `Question-9` | PriorityClass `high-priority` & Patch Deployment |
| `Question-10` | Argo CD Helm Chart Template without CRDs |
| `Question-11` | Restore MariaDB Deployment Using Retained PV |
| `Question-12` | Choose & Apply Least-Permissive NetworkPolicy (`~/netpol`) |
| `Question-13` | Troubleshoot Migrated Kubeadm Cluster (`kube-apiserver`) |
| `Question-14` | Extract cert-manager CRDs & Certificate Docs |
| `Question-15` | Update NGINX ConfigMap to Allow TLSv1.2 |
| `Question-16` | Migrate Ingress to Kubernetes Gateway API (`web-app`) |

## How to Use in Killercoda

1. Open the CKA Playground: https://killercoda.com/playgrounds/scenario/cka
2. Clone this repository:
   ```bash
   git clone https://github.com/peacechan11/cka-2026.git
   cd cka-2026
   ```
3. Make the question scripts executable and run setup (example for Question 1):
   ```bash
   chmod +x Question-1/LabSetUp.bash Question-1/validate.sh
   ./Question-1/LabSetUp.bash
   ```
4. Read the question:
   ```bash
   cat Question-1/Question.bash
   ```
5. Solve the task in the Killercoda terminal.
6. Validate your answer:
   ```bash
   ./Question-1/validate.sh
   ```
7. *(Optional)* View solution hints:
   ```bash
   cat Question-1/SolutionNotes.bash
   ```

## Recommendations
- Most labs (`Question-1` to `Question-12`, `Question-14` to `Question-16`) can run in the same Killercoda session.
- `Question-13` breaks `/etc/kubernetes/manifests/kube-apiserver.yaml` on `controlplane` — run it in a fresh Killercoda session or at the end.
