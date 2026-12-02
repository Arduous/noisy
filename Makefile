.PHONY: run test multi-run install-systemd-service help

run:
	python3 noisy.py --config config.json

test:
	python3 -m unittest discover -s tests -v

multi-run:
	bash -c "trap 'docker compose down' EXIT; cd examples/docker-compose && docker compose up --build --scale noisy=$(scale)"

install-systemd-service:
	sudo bash examples/systemd/setup-install-dir.sh
	sudo cp examples/systemd/noisy.service /etc/systemd/system/
	sudo systemctl daemon-reload
	sudo systemctl enable --now noisy.service
	@echo "Follow logs: journalctl -u noisy.service -f"

help:
	python3 noisy.py --help

