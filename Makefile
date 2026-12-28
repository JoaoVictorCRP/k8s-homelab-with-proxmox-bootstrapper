.PHONY: vms inventory cluster all destroy reset ping

TF      = terraform -chdir=terraform
ANSIBLE = cd ansible && ansible-playbook

vms:
	$(TF) init -upgrade
	$(TF) apply

ping:
	cd ansible && ansible k8s -m ping

cluster:
	cd ansible && ansible-galaxy collection install -r requirements.yml
	$(ANSIBLE) site.yml

all: vms cluster

reset:
	cd ansible && ansible k8s -b -m shell -a "kubeadm reset -f && rm -rf /etc/cni/net.d /root/.kube /home/{{ ansible_user }}/.kube"

destroy:
	$(TF) destroy
