# Examples

## Run multiple containers using `docker-compose`

`docker compose` is useful if you want to run more than one container at the same time, to generate more noise. To do so, simply run the following commands:
```
$ cd examples/docker-compose
$ docker compose build
$ docker compose up --scale noisy=<number-of-containers>
```

## Set noisy to run automatically via systemd

You can use systemd to start `noisy.py` on boot. The example unit runs as the
`noisy` system user from `/opt/noisy`, using a virtualenv with pinned deps from
`requirements.txt` (Python **3.11+**).

Prepare the install directory (from the repo root):

```bash
sudo bash examples/systemd/setup-install-dir.sh
```

Install and start the unit:

```bash
sudo cp examples/systemd/noisy.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now noisy.service
```

Check status and logs:

```bash
systemctl status noisy.service
journalctl -u noisy.service -f
```

The unit uses `Restart=on-failure` and common systemd sandbox options
(network only, restricted privileges). Adjust paths or hardening in
`examples/systemd/noisy.service` if your layout differs.

## Bulk update root urls

Add or remove entries in the `root_urls` array in `config.json`. If you merge a third-party site list, review it offline first. Do not pipe remote scripts into a shell.
