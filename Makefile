.PHONY: up build deploy test load chaos heal-watch jenkins down
up:        ; ./scripts/bootstrap.sh
test:      ; cd app && pip install -q -r requirements.txt && flake8 app.py --max-line-length=110 && pytest -q
build:     ; docker build -t devops-app:local app/ && kind load docker-image devops-app:local --name devops-lab
deploy:    ; ./scripts/deploy.sh devops-app:local
load:      ; ./scripts/loadgen.sh 120
chaos:     ; ./scripts/chaos.sh errors
heal-watch:; python3 tools/autoheal.py
jenkins:   ; docker compose -f jenkins/docker-compose.yml up -d --build
down:      ; cd terraform && terraform destroy -auto-approve
