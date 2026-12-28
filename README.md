# K8s Homelab With Proxmox Bootstrapper

Bootstrap a Kubernetes (kubeadm) homelab on a single Proxmox host. Terraform creates the VMs and Ansible prepares the nodes and brings up the cluster.

**Stack:** Ubuntu 24.04, containerd 2.x, kubeadm, Cilium, MetalLB (L2), local-path-provisioner, metrics-server and, optionally, Cloudflare Tunnel.

The defaults create 1 control plane (2 vCPU, 3 GB, 40 GB) and 2 workers (3 vCPU, 5 GB, 80 GB each), sized for a 16 GB host. Only one control plane is supported.

## Prerequisites

On your machine:

- Terraform >= 1.6, Ansible (ansible-core >= 2.13) and `make`
- An SSH key that can log in to the Proxmox host as `root`, loaded in your agent (`ssh-add -l`). The Terraform provider uses SSH to upload the cloud-init snippets.

On the Proxmox host (once):

```bash
# 1. Enable snippets on the local storage
pvesm set local --content iso,vztmpl,backup,snippets,import

# 2. Create a user and API token for Terraform
pveum user add terraform@pve
pveum aclmod / -user terraform@pve -role Administrator   # broad on purpose; restrict it if you want
pveum user token add terraform@pve tf --privsep 0
```

## Configuration

1. `cp terraform/terraform.tfvars.example terraform/terraform.tfvars` and fill in your Proxmox, network and node details.
2. In `ansible/group_vars/all.yml`, set `metallb_ip_range` to a free range of your LAN.

Node IPs and the MetalLB range must be outside your router's DHCP range.

## Usage

```bash
make vms       # create the VMs and generate ansible/inventory.ini
make ping      # check SSH connectivity
make cluster   # OS setup, containerd, kubeadm and addons
```

To use the cluster from your machine, point the API server name to your control plane IP:

```bash
echo "<control-plane-ip> k8s-api.homelab.lan" | sudo tee -a /etc/hosts
export KUBECONFIG=$PWD/ansible/artifacts/admin.conf
kubectl get nodes -o wide
```

`admin.conf` grants full access to the cluster. Keep it private.

To start over:

```bash
make reset && make cluster      # reinstall Kubernetes on the same VMs
make destroy && make all        # recreate the VMs too
```

## Exposing services with Cloudflare Tunnel (optional)

Your DNS zone must be on Cloudflare. Create a tunnel in the Cloudflare dashboard, copy its token, then:

```bash
kubectl apply -f cloudflared/namespace.yaml
kubectl -n cloudflare create secret generic tunnel-token --from-literal=token=<your-token>
kubectl apply -f cloudflared/deployment.yaml
```

In the tunnel's public hostnames, point each domain to the in-cluster service, e.g. `http://my-service.my-namespace.svc.cluster.local:80`.

The deployment runs two replicas on different nodes, so it needs at least two schedulable nodes.

## Notes

- **HDD hosts:** etcd is sensitive to fsync latency. If you see `apply request took too long` or `slow fdatasync` warnings, move the control plane disk to an SSD.
- **Storage:** local-path volumes live on one node's disk and are not replicated. Back up your data.
- **ZFS on Proxmox:** limit the ARC size, otherwise it competes with the VMs for RAM.
- **Upgrades:** change `kube_minor` for new installs. Upgrading a running cluster (`kubeadm upgrade`) is intentionally not automated.

## License

[MIT](LICENSE)
