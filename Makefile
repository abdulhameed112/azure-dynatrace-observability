.PHONY: tf-fmt tf-init tf-validate tf-plan tf-destroy k8s-deploy load-test fault-500

tf-fmt:
	terraform -chdir=terraform fmt -recursive

tf-init:
	terraform -chdir=terraform init

tf-validate:
	terraform -chdir=terraform validate

tf-plan:
	terraform -chdir=terraform plan

tf-destroy:
	terraform -chdir=terraform destroy

k8s-deploy:
	kubectl apply -f k8s/sample-app/namespace.yaml
	kubectl apply -f k8s/sample-app/deployment.yaml
	kubectl apply -f k8s/sample-app/service.yaml

load-test:
	python3 scripts/simulate_load.py --url http://localhost:8080/health --duration 60 --rps 5

fault-500:
	bash scripts/inject_fault.sh error-spike
