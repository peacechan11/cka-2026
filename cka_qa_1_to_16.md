# CKA Exam Questions & Answers (1–16)

Questions and solutions extracted from the provided PDF (`Questions and Answers PDF`, Version 11.0).

---

### Question 1 *(PDF Q69)*
- **Host:** `ssh cka000050`
- **Task:**
  Create a new HorizontalPodAutoscaler (HPA) named `apache-server` in the `autoscale` namespace. This HPA must target the existing Deployment called `apache-server` in the `autoscale` namespace.
  Set the HPA to aim for `50%` CPU usage per Pod. Configure it to have at least `1` Pod and no more than `4` Pods. Also, set the downscale stabilization window to `30` seconds.

#### Answer / Solution
1. SSH into the correct host:
   ```bash
   ssh cka000050
   ```
2. Verify the deployment exists:
   ```bash
   kubectl get deployment apache-server -n autoscale
   ```
3. Create the HPA:
   ```bash
   kubectl autoscale deployment apache-server \
     --namespace autoscale \
     --cpu-percent=50 \
     --min=1 \
     --max=4
   ```
4. Patch the HPA to add the 30-second downscale stabilization window:
   ```bash
   cat <<EOF > hpa-patch.yaml
   spec:
     behavior:
       scaleDown:
         stabilizationWindowSeconds: 30
   EOF

   kubectl patch hpa apache-server -n autoscale --patch "$(cat hpa-patch.yaml)"
   ```
5. Verify:
   ```bash
   kubectl describe hpa apache-server -n autoscale
   ```
   *(Confirm Min/Max Pods: `1/4`, Target CPU utilization: `50%`, Behavior > ScaleDown stabilization window: `30s`.)*

---

### Question 2 *(PDF Q70)*
- **Host:** `ssh cka000024`
- **Task:**
  Create a new Ingress resource as follows:
  - **Name:** `echo`
  - **Namespace:** `sound-repeater`
  - Exposing Service `echoserver-service` on `http://example.org/echo` using Service port `8080`
  - Verification command (should return `200`): `curl -o /dev/null -s -w "%{http_code}\n" http://example.org/echo`

#### Answer / Solution
1. SSH into the correct host:
   ```bash
   ssh cka000024
   ```
2. Verify the namespace and service exist:
   ```bash
   kubectl get svc -n sound-repeater
   ```
3. Create the Ingress manifest (`echo-ingress.yaml`) and apply it:
   ```bash
   cat <<EOF > echo-ingress.yaml
   apiVersion: networking.k8s.io/v1
   kind: Ingress
   metadata:
     name: echo
     namespace: sound-repeater
     annotations:
       nginx.ingress.kubernetes.io/rewrite-target: /$1
   spec:
     rules:
     - host: example.org
       http:
         paths:
         - path: /echo
           pathType: Prefix
           backend:
             service:
               name: echoserver-service
               port:
                 number: 8080
   EOF

   kubectl apply -f echo-ingress.yaml
   ```
4. Verify with `curl` (should return `200`):
   ```bash
   curl -o /dev/null -s -w "%{http_code}\n" http://example.org/echo
   ```

---

### Question 3 *(PDF Q71)*
- **Host:** `ssh cka000051` *(PDF: `Cka000051`)*
- **Context:**
  You manage a WordPress application. Some Pods are not starting because resource requests are too high. Your task is to prepare a Linux system for Kubernetes. Docker is already installed, but you need to configure it for `kubeadm`.
- **Task:**
  Complete these tasks to prepare the system for Kubernetes:
  - Set up `cri-dockerd`:
    - Install the Debian package `~/cri-dockerd_0.3.9.3-0.ubuntu-jammy_amd64.deb` (Debian packages are installed using `dpkg`)
    - Enable and start the `cri-docker` service
  - Configure these system parameters:
    - Set `net.bridge.bridge-nf-call-iptables` to `1`

#### Answer / Solution
1. SSH into the correct host:
   ```bash
   ssh cka000051
   ```
2. Install `cri-dockerd`:
   ```bash
   sudo dpkg -i ~/cri-dockerd_0.3.9.3-0.ubuntu-jammy_amd64.deb
   # If dependencies are missing:
   # sudo apt-get install -f -y
   ```
3. Enable and start `cri-docker` services:
   ```bash
   sudo systemctl enable cri-docker.service
   sudo systemctl enable --now cri-docker.socket
   sudo systemctl start cri-docker.service
   sudo systemctl status cri-docker.service
   ```
4. Set `net.bridge.bridge-nf-call-iptables=1` immediately and persistently:
   ```bash
   sudo sysctl net.bridge.bridge-nf-call-iptables=1
   echo "net.bridge.bridge-nf-call-iptables = 1" | sudo tee /etc/sysctl.d/k8s.conf
   sudo sysctl --system
   ```
5. Verify:
   ```bash
   sysctl net.bridge.bridge-nf-call-iptables
   # Should return: net.bridge.bridge-nf-call-iptables = 1
   ```

---

### Question 4 *(PDF Q72)*
- **Host:** `ssh cka000058` *(PDF: `Cka000058`)*
- **Context:**
  You manage a WordPress application. Some Pods are not starting because resource requests are too high.
- **Task:**
  A WordPress application in the `relative-fawn` namespace consists of:
  - A WordPress Deployment with 3 replicas.
  Adjust all Pod resource requests as follows:
  - Divide node resources evenly across all 3 Pods.
  - Give each Pod a fair share of CPU and memory.

#### Answer / Solution
1. SSH into the correct host:
   ```bash
   ssh cka000058
   ```
2. Check the node's CPU and memory capacity:
   ```bash
   kubectl describe node | grep -A5 "Capacity"
   ```
   *(Example: if the node has `cpu: 3` and `memory: 3Gi`, dividing evenly across 3 pods gives `cpu: "1"` and `memory: "1Gi"` per pod. Adjust based on the actual node capacity in the cluster.)*
3. Edit the WordPress deployment:
   ```bash
   kubectl edit deployment wordpress -n relative-fawn
   ```
   Under `spec.template.spec.containers`, update `resources.requests`:
   ```yaml
   resources:
     requests:
       cpu: "1"
       memory: "1Gi"
   ```
4. Verify all 3 pods are running and have the updated requests:
   ```bash
   kubectl get pods -n relative-fawn
   kubectl describe pod <pod-name> -n relative-fawn | grep -A5 "Containers"
   ```

---

### Question 5 *(PDF Q73)*
- **Host:** `ssh cka000037` *(PDF: `Cka000037`)*
- **Context:**
  A legacy app needs to be integrated into the Kubernetes built-in logging architecture (i.e. `kubectl logs`). Adding a streaming co-located container is a good and common way to accomplish this requirement.
- **Task:**
  Update the existing Deployment `synergy-leverager`, adding a co-located container named `sidecar` using the `busybox:stable` image to the existing Pod.
  The new co-located container has to run the following command:
  `/bin/sh -c "tail -n+1 -f /var/log/synergy-leverager.log"`
  Use a Volume mounted at `/var/log` to make the log file `synergy-leverager.log` available to the co-located container.
  Do not modify the specification of the existing container other than adding the required volume mount. Failure to do so may result in a reduced score.

#### Answer / Solution
1. SSH into the correct host:
   ```bash
   ssh cka000037
   ```
2. Edit the deployment:
   ```bash
   kubectl edit deployment synergy-leverager
   ```
3. Inside `spec.template.spec`, make the following 3 additions (without changing anything else on the existing container):
   - Add a shared `emptyDir` volume under `volumes:`:
     ```yaml
     volumes:
     - name: log-volume
       emptyDir: {}
     ```
   - Add `volumeMounts` to the existing container:
     ```yaml
     volumeMounts:
     - name: log-volume
       mountPath: /var/log
     ```
   - Add the `sidecar` container under `containers:`:
     ```yaml
     - name: sidecar
       image: busybox:stable
       command:
       - /bin/sh
       - -c
       - "tail -n+1 -f /var/log/synergy-leverager.log"
       volumeMounts:
       - name: log-volume
         mountPath: /var/log
     ```
4. Verify:
   ```bash
   kubectl get pods -l app=synergy-leverager
   kubectl describe pod <pod-name>
   ```

---

### Question 6 *(PDF Q74)*
- **Host:** `ssh cka000054` *(PDF: `Cka000054`)*
- **Context:**
  Your cluster's CNI has failed a security audit. It has been removed. You must install a new CNI that can enforce network policies.
- **Task:**
  Install and set up a Container Network Interface (CNI) that meets these requirements. Pick and install one of these CNI options:
  - **Flannel version 0.26.1**
    Manifest: `https://github.com/flannel-io/flannel/releases/download/v0.26.1/kube-flannel.yml`
  - **Calico version 3.28.2**
    Manifest: `https://raw.githubusercontent.com/projectcalico/calico/v3.28.2/manifests/tigera-operator.yaml`

#### Answer / Solution
- Choose **Calico v3.28.2** (Calico supports enforcing `NetworkPolicy` natively; Flannel does not).
1. SSH into the correct host:
   ```bash
   ssh cka000054
   ```
2. Install Calico CNI:
   ```bash
   kubectl apply -f https://raw.githubusercontent.com/projectcalico/calico/v3.28.2/manifests/tigera-operator.yaml
   ```
3. Wait for Calico pods to become `Running`:
   ```bash
   kubectl get pods -n tigera-operator
   kubectl get pods -n calico-system
   ```
4. *(Optional)* Confirm NetworkPolicy CRDs are installed:
   ```bash
   kubectl get crds | grep networkpolicy
   ```

---

### Question 7 *(PDF Q75)*
- **Host:** `ssh cka000046` *(PDF: `Cka000046`)*
- **Task:**
  - First, create a new StorageClass named `local-path` for an existing provisioner named `rancher.io/local-path`.
  - Set the volume binding mode to `WaitForFirstConsumer`. (Not setting the volume binding mode or setting it to anything other than `WaitForFirstConsumer` may result in a reduced score.)
  - Next, configure the StorageClass `local-path` as the default StorageClass.

#### Answer / Solution
1. SSH into the correct host:
   ```bash
   ssh cka000046
   ```
2. Create `local-path-sc.yaml` and apply it:
   ```bash
   cat <<EOF > local-path-sc.yaml
   apiVersion: storage.k8s.io/v1
   kind: StorageClass
   metadata:
     name: local-path
     annotations:
       storageclass.kubernetes.io/is-default-class: "true"
   provisioner: rancher.io/local-path
   volumeBindingMode: WaitForFirstConsumer
   EOF

   kubectl apply -f local-path-sc.yaml
   ```
3. Verify it is marked as `(default)`:
   ```bash
   kubectl get storageclass
   ```

---

### Question 8 *(PDF Q76)*
- **Host:** `ssh cka000022` *(PDF: `Cka000022`)*
- **Task:**
  - Reconfigure the existing Deployment `front-end` in namespace `spline-reticulator` to expose port `80/tcp` of the existing container `nginx`.
  - Create a new Service named `front-end-svc` exposing the container port `80/tcp`.
  - Configure the new Service to also expose the individual Pods via a `NodePort`.

#### Answer / Solution
1. SSH into the correct host:
   ```bash
   ssh cka000022
   ```
2. Edit the `front-end` deployment to expose port `80/tcp` on container `nginx`:
   ```bash
   kubectl edit deployment front-end -n spline-reticulator
   ```
   Under `spec.template.spec.containers` (`nginx`):
   ```yaml
   ports:
   - containerPort: 80
     protocol: TCP
   ```
3. Check the deployment's pod label selector (e.g., `app: front-end`):
   ```bash
   kubectl get deployment front-end -n spline-reticulator -o yaml | grep labels -A 2
   ```
4. Create the `NodePort` Service (`front-end-svc.yaml`) and apply it:
   ```bash
   cat <<EOF > front-end-svc.yaml
   apiVersion: v1
   kind: Service
   metadata:
     name: front-end-svc
     namespace: spline-reticulator
   spec:
     type: NodePort
     selector:
       app: front-end
     ports:
     - port: 80
       targetPort: 80
       protocol: TCP
   EOF

   kubectl apply -f front-end-svc.yaml
   ```
5. Verify:
   ```bash
   kubectl get svc front-end-svc -n spline-reticulator
   ```

---

### Question 9 *(PDF Q77)*
- **Host:** `ssh cka000049` *(PDF: `Cka000049`)*
- **Task:**
  Perform the following tasks:
  - Create a new PriorityClass named `high-priority` for user-workloads with a value that is one less than the highest existing user-defined priority class value.
  - Patch the existing Deployment `busybox-logger` running in the `priority` namespace to use the `high-priority` priority class.

#### Answer / Solution
1. SSH into the correct host:
   ```bash
   ssh cka000049
   ```
2. Find the highest existing user-defined PriorityClass (exclude `system-*` and global default classes like `critical-pods`):
   ```bash
   kubectl get priorityclasses.scheduling.k8s.io
   ```
   *(Example: if the highest user-defined value is `2000`, the new value should be `1999`.)*
3. Create `high-priority.yaml` and apply it:
   ```bash
   cat <<EOF > high-priority.yaml
   apiVersion: scheduling.k8s.io/v1
   kind: PriorityClass
   metadata:
     name: high-priority
   value: 1999
   globalDefault: false
   description: "High priority class for user workloads"
   EOF

   kubectl apply -f high-priority.yaml
   ```
4. Patch the `busybox-logger` deployment in the `priority` namespace:
   ```bash
   kubectl patch deployment busybox-logger -n priority \
     --type='merge' \
     -p '{"spec": {"template": {"spec": {"priorityClassName": "high-priority"}}}}'
   ```
5. Verify:
   ```bash
   kubectl get deployment busybox-logger -n priority -o jsonpath='{.spec.template.spec.priorityClassName}'
   kubectl get priorityclass high-priority
   ```

---

### Question 10 *(CKA-PREP Question-1-ArgoCD)*
- **Task:**
  Install Argo CD in a Kubernetes cluster using Helm while ensuring the CRDs are not installed (as they are pre-installed):
  1. Add the official Argo CD Helm repository with the name `argocd` (`https://argoproj.github.io/argo-helm`)
  2. Generate a Helm template using the release name `argocd` from the Argo CD chart version `7.7.3` for the `argocd` namespace
  3. Ensure that CRDs are not installed by configuring the chart accordingly
  4. Save the generated YAML manifest to `/root/argo-helm.yaml`

#### Answer / Solution
1. Add the Argo CD Helm repository:
   ```bash
   helm repo add argocd https://argoproj.github.io/argo-helm
   helm repo list
   ```
2. Generate the Helm chart template without CRDs and save to `/root/argo-helm.yaml`:
   ```bash
   helm template argocd argocd/argo-cd \
     --version 7.7.3 \
     --set crds.install=false \
     --namespace argocd \
     > /root/argo-helm.yaml
   ```
3. Verify:
   ```bash
   cat /root/argo-helm.yaml
   ```

---

### Question 11 *(PDF Q79)*
- **Host:** `ssh cka000047` *(PDF: `Cka000047`)*
- **Task:**
  A MariaDB Deployment in the `mariadb` namespace has been deleted by mistake. Your task is to restore the Deployment ensuring data persistence. Follow these steps:
  - Create a PersistentVolumeClaim (PVC) named `mariadb` in the `mariadb` namespace with the following specifications:
    - **Access mode:** `ReadWriteOnce`
    - **Storage:** `250Mi`
  - You must use the existing retained PersistentVolume (PV). Failure to do so will result in a reduced score. There is only one existing PersistentVolume.
  - Edit the MariaDB Deployment file located at `~/mariadb-deployment.yaml` to use PVC you created in the previous step.
  - Apply the updated Deployment file to the cluster.
  - Ensure the MariaDB Deployment is running and stable.

#### Answer / Solution
1. SSH into the correct host:
   ```bash
   ssh cka000047
   ```
2. Inspect the existing PersistentVolume to get its exact name (e.g., `mariadb-pv`):
   ```bash
   kubectl get pv
   ```
3. Create the PVC (`mariadb-pvc.yaml`) referencing that PV and apply it:
   ```bash
   cat <<EOF > mariadb-pvc.yaml
   apiVersion: v1
   kind: PersistentVolumeClaim
   metadata:
     name: mariadb
     namespace: mariadb
   spec:
     accessModes:
     - ReadWriteOnce
     resources:
       requests:
         storage: 250Mi
     volumeName: mariadb-pv
   EOF

   kubectl apply -f mariadb-pvc.yaml
   ```
4. Edit `~/mariadb-deployment.yaml` to mount the `mariadb` PVC at `/var/lib/mysql`:
   - Under `spec.template.spec.containers`:
     ```yaml
     volumeMounts:
     - name: mariadb-storage
       mountPath: /var/lib/mysql
     ```
   - Under `spec.template.spec`:
     ```yaml
     volumes:
     - name: mariadb-storage
       persistentVolumeClaim:
         claimName: mariadb
     ```
5. Apply the updated Deployment and verify:
   ```bash
   kubectl apply -f ~/mariadb-deployment.yaml
   kubectl get pods -n mariadb
   kubectl describe pod -n mariadb <mariadb-pod-name>
   ```

---

### Question 12 *(PDF Q80)*
- **Host:** `ssh cka000056` *(PDF: `Cka000056`)*
- **Task:**
  Review and apply the appropriate NetworkPolicy from the provided YAML samples.
  - Ensure that the chosen NetworkPolicy is not overly permissive, but allows communication between the `frontend` and `backend` Deployments, which run in the `frontend` and `backend` namespaces respectively.
  - First, analyze the `frontend` and `backend` Deployments to determine the specific requirements for the NetworkPolicy that needs to be applied.
  - Next, examine the NetworkPolicy YAML samples located in the `~/netpol` folder. Failure to comply may result in a reduced score.
  - Do not delete or modify the provided samples. Only apply one of them.
  - Finally, apply the NetworkPolicy that enables communication between the `frontend` and `backend` Deployments, without being overly permissive.

#### Answer / Solution
1. SSH into the correct host:
   ```bash
   ssh cka000056
   ```
2. Inspect the `frontend` and `backend` Deployments to check their labels:
   ```bash
   kubectl get deployment -n frontend -o yaml
   kubectl get deployment -n backend -o yaml
   ```
3. List and review all NetworkPolicy YAML files in `~/netpol`:
   ```bash
   ls ~/netpol
   cat ~/netpol/*.yaml
   ```
4. Identify the policy that:
   - Targets `namespace: backend`
   - Uses a `podSelector` matching the `backend` pods (e.g., `app: backend`)
   - Includes an `ingress.from` rule selecting the `frontend` namespace via `namespaceSelector` (and ideally also `podSelector` matching the `frontend` pods), without allowing all namespaces or all pods.
5. Apply only the matching sample file (without modifying or deleting any files):
   ```bash
   kubectl apply -f ~/netpol/<chosen-file>.yaml
   ```

---

### Question 13 *(PDF Q81)*
- **Host:** `ssh cka000059` *(PDF: `Cka000059`)*
- **Context:**
  A kubeadm provisioned cluster was migrated to a new machine. It needs configuration changes to run successfully.
- **Task:**
  Fix a single-node cluster that got broken during machine migration.
  - First, identify the broken cluster components and investigate what breaks them.
  - The decommissioned cluster used an external etcd server.
  - Next, fix the configuration of all broken cluster components.

#### Answer / Solution
1. SSH into the correct host:
   ```bash
   ssh cka000059
   ```
2. Check cluster, kubelet, and control-plane container status:
   ```bash
   kubectl get nodes
   sudo systemctl status kubelet
   sudo crictl ps -a | grep kube
   # or: docker ps -a | grep kube
   ```
3. Inspect the static pod manifests in `/etc/kubernetes/manifests`, especially `kube-apiserver.yaml`:
   ```bash
   ls /etc/kubernetes/manifests
   sudo nano /etc/kubernetes/manifests/kube-apiserver.yaml
   ```
   - Update `--etcd-servers=` to the correct IP/hostname of the external etcd server.
   - Verify certificate and key paths (`--etcd-cafile`, `--etcd-certfile`, `--etcd-keyfile`), e.g.:
     - `/etc/kubernetes/pki/etcd/ca.crt`
     - `/etc/kubernetes/pki/apiserver-etcd-client.crt`
     - `/etc/kubernetes/pki/apiserver-etcd-client.key`
4. Save the manifest so kubelet restarts the static pod, and check other manifests in `/etc/kubernetes/manifests/` (`kube-controller-manager`, `kube-scheduler`) as well as `/etc/kubernetes/kubelet.conf` and `/etc/kubernetes/admin.conf` if still broken.
5. Verify the API server and cluster health:
   ```bash
   crictl ps | grep kube-apiserver
   # or: docker ps | grep kube-apiserver
   kubectl get componentstatuses
   kubectl get nodes
   ```

---

### Question 14 *(PDF Q82)*
- **Host:** `ssh cka000055` *(PDF: `Cka000055`)*
- **Task:**
  Verify the `cert-manager` application which has been deployed to your cluster.
  - Using `kubectl`, create a list of all cert-manager Custom Resource Definitions (CRDs) and save it to `~/resources.yaml`.
    You must use `kubectl`'s default output format. Do not set an output format. Failure to do so will result in a reduced score.
  - Using `kubectl`, extract the documentation for the `subject` specification field of the Certificate Custom Resource and save it to `~/subject.yaml`.

#### Answer / Solution
1. SSH into the correct host:
   ```bash
   ssh cka000055
   ```
2. List all `cert-manager` CRDs using `kubectl`'s default output format (no `-o` flag) and save to `~/resources.yaml`:
   ```bash
   kubectl get crds | grep cert-manager | awk '{print $1}' | xargs kubectl get crd > ~/resources.yaml
   ```
3. Extract the documentation for `spec.subject` of the `Certificate` CRD and save to `~/subject.yaml`:
   ```bash
   kubectl explain certificate.spec.subject > ~/subject.yaml
   ```
4. *(Optional)* Verify the CRD exists:
   ```bash
   kubectl get crd certificates.cert-manager.io
   ```

---

### Question 15 *(PDF Q83)*
- **Host:** `ssh cka000048b`
- **Task:**
  An NGINX Deployment named `nginx-static` is running in the `nginx-static` namespace. It is configured using a ConfigMap named `nginx-config`.
  - First, update the `nginx-config` ConfigMap to also allow `TLSv1.2` connections.
  - You may re-create, restart, or scale resources as necessary.
  - You can use the following command to test the changes: `curl --tls-max 1.2 https://web.k8s.local`

#### Answer / Solution
1. SSH into the correct host:
   ```bash
   ssh cka000048b
   ```
2. Export and edit the `nginx-config` ConfigMap:
   ```bash
   kubectl get configmap nginx-config -n nginx-static -o yaml > nginx-config.yaml
   nano nginx-config.yaml
   ```
   Update the TLS protocol line (e.g., `ssl_protocols TLSv1.3;`) to include `TLSv1.2`:
   ```nginx
   ssl_protocols TLSv1.2 TLSv1.3;
   ```
   Apply the updated ConfigMap:
   ```bash
   kubectl apply -f nginx-config.yaml
   ```
3. Restart the NGINX pods so they pick up the updated ConfigMap:
   ```bash
   kubectl rollout restart deployment nginx-static -n nginx-static
   # or: kubectl delete pod -n nginx-static -l app=nginx-static
   ```
4. Verify with `curl`:
   ```bash
   curl --tls-max 1.2 https://web.k8s.local
   ```

---

### Question 16 *(CKA-PREP Gateway API)*
- **Namespace:** `web-app`
- **Context:**
  You have an existing web application deployed in a Kubernetes cluster using an Ingress resource named `web`.
  You must migrate the existing Ingress configuration to the new Kubernetes Gateway API, maintaining the existing HTTPS access configuration.
- **Task:**
  - Create a `Gateway` resource named `web-gateway` with hostname `gateway.web.k8s.local` that maintains the existing TLS and listener configuration from the existing Ingress resource named `web`.
  - Create an `HTTPRoute` resource named `web-route` with hostname `gateway.web.k8s.local` that maintains the existing routing rules from the current Ingress resource named `web`.
  - Note: A `GatewayClass` named `nginx-class` is already installed in the cluster.

#### Answer / Solution
1. Inspect the existing Secret, Ingress, and GatewayClass:
   ```bash
   kubectl get secret -n web-app
   kubectl describe ingress -n web-app web
   kubectl get gatewayclass
   ```
2. Create the `Gateway` (`web-gateway`):
   ```bash
   cat <<EOF | kubectl apply -f -
   apiVersion: gateway.networking.k8s.io/v1
   kind: Gateway
   metadata:
     name: web-gateway
     namespace: web-app
   spec:
     gatewayClassName: nginx-class
     listeners:
     - name: https
       protocol: HTTPS
       port: 443
       hostname: gateway.web.k8s.local
       tls:
         mode: Terminate
         certificateRefs:
         - kind: Secret
           name: web-tls
   EOF
   ```
3. Create the `HTTPRoute` (`web-route`):
   ```bash
   cat <<EOF | kubectl apply -f -
   apiVersion: gateway.networking.k8s.io/v1
   kind: HTTPRoute
   metadata:
     name: web-route
     namespace: web-app
   spec:
     parentRefs:
     - name: web-gateway
     hostnames:
     - "gateway.web.k8s.local"
     rules:
     - matches:
       - path:
           type: PathPrefix
           value: /
       backendRefs:
       - name: web-service
         port: 80
   EOF
   ```
4. Verify:
   ```bash
   kubectl get gateway,httproute -n web-app
   ```
