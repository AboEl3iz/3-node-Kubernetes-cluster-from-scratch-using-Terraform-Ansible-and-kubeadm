.PHONY: init up provision all destroy ssh-master

init:
	cd terraform && terraform init

up: init
	cd terraform && terraform apply -auto-approve

provision:
	cd ansible && ansible-playbook -i inventory.ini k8s-setup.yml

all: up provision

destroy:
	cd terraform && terraform destroy -auto-approve
	rm -f k8s-cluster-key.pem ansible/inventory.ini

ssh-master:
	ssh -i k8s-cluster-key.pem -o StrictHostKeyChecking=no ubuntu@$$(cd terraform && terraform output -raw master_public_ip)
