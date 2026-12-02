# Examples

## Run multiple containers using `docker-compose`

`docker-compose` is useful if you want to run more than one container at the same time, to generate more noise. To do so, simply run the following commands:
```
$ cd examples/docker-compose
$ docker-compose build
$ docker-compose up --scale noisy=<number-of-containers>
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

You can further tweak the noise generation by adding more root urls to visit eg.: Alexa top 1 million sites.
An example bash script which does this can be found here
You can run it from the project folder:

```bash
curl -sSL https://gist.githubusercontent.com/szepnapot/6fffd93688556f97e4a8f79837a1c0ca/raw/b7853a7038d1967dbe8fa94ff85ef5624a8d27d1/update_root_urls.sh | bash
```
