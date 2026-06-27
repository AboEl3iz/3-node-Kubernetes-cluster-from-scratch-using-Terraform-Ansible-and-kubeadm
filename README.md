# Kubernetes The Hard Way (Automated)

This project demonstrates how to automatically provision and bootstrap a highly-available-ready, 3-node Kubernetes cluster from scratch on AWS. Instead of relying on managed services like EKS, this project uses `kubeadm` to build the cluster "the hard way", giving you complete control over the control plane and networking.

## 🏗️ Architecture

*   **Infrastructure Provider:** AWS
*   **Compute:** 3x EC2 Instances (1 Master Node, 2 Worker Nodes)
*   **OS:** Ubuntu 22.04 LTS
*   **Container Runtime:** containerd
*   **Networking (CNI):** Cilium (eBPF-based advanced networking)
*   **Provisioning Tools:** Terraform (IaC), Ansible (Configuration Management), Make (Orchestration)

> **⚠️ AWS Free Tier Note:** This project was originally designed for the AWS Free Tier (`t3.micro`). However, a full Kubernetes control plane + Cilium is highly memory and CPU intensive. The Ansible playbook automatically allocates a 2GB OS Swap file to prevent Out-Of-Memory crashes on `t3.micro` instances. Note that running this on the free tier means the worker nodes will be heavily CPU-throttled by AWS, causing initial cluster setup to take 20-30 minutes.

## 🛠️ Prerequisites

Before running this project, ensure you have the following installed on your local machine:
1.  **AWS CLI**: Configured with valid IAM credentials (`aws configure`).
2.  **Terraform**: To provision the AWS infrastructure.
3.  **Ansible**: To execute the configuration playbooks.
4.  **Make**: To run the automation commands.

## 🚀 Quick Start

The entire project lifecycle is controlled via a simple `Makefile`.

### 1. Build the Cluster
Run the following command to provision the AWS servers via Terraform, generate a dynamic IP inventory, and immediately hand off to Ansible to install Kubernetes:
```bash
make all
```

### 2. Access the Cluster
Once Ansible finishes running (and Cilium has compiled on the worker nodes), you can securely log into your Master Node to interact with the cluster:
```bash
make ssh-master
```
*(Once inside, try running `kubectl get nodes` or `kubectl get pods -A`)*

### 3. Clean Up
Because AWS charges by the hour (if you scaled up past the free tier), always remember to destroy the infrastructure when you are done learning! This wipes everything cleanly:
```bash
make destroy
```

## 📂 Project Structure

*   **`terraform/`**: Contains the IaC definitions for the VPC, Subnets, Security Groups, and EC2 instances. It dynamically outputs `inventory.ini`.
*   **`ansible/`**: Contains the `k8s-setup.yml` playbook which installs the runtimes, bootstraps the control plane, and joins the worker nodes.
*   **`k8s_cluster_plan.md`**: Detailed technical breakdown and architectural insights.
