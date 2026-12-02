
# Noisy

A Python script that generates random HTTP/DNS traffic noise in the background while you go about your regular web browsing, to make your web traffic data less valuable for selling and for extra obscurity.

## Getting Started

These instructions will get you project up and running on your machine.
Two approaches are proposed: running noisy.py directly or running it within a container (Docker)


### Dependencies

Python **3.11+** is required (`validators` 0.36 dropped older runtimes).

Install pinned dependencies from `requirements.txt`:

```
pip3 install -r requirements.txt
```

### Usage

Clone the repository
```
git clone https://github.com/Arduous/noisy.git
```

Navigate into the `noisy` directory
```
cd noisy
```

Run the script

```
python3 noisy.py --config config.json

# or

make run
```

The program can accept a number of command line arguments:
```
$ python3 noisy.py --help
usage: noisy.py [-h] [--log -l] --config -c [--timeout -t]

options:
  -h, --help    show this help message and exit
  --log -l      logging level
  --config -c   config file (repeatable; merged in order)
  --timeout -t  for how long the crawler should be running, in seconds
```
Only the config file argument is required.

### Output

```
$ python3 noisy.py --config config.json --timeout 15 --log info
INFO:root:Visiting https://www.wikipedia.org/wiki/Python_(programming_language)
INFO:root:Visiting https://www.python.org/
INFO:root:Exiting with reason: Timeout reached.
```

Run unit checks with `make test`.

## Build Using Docker

1. Build the image

`docker build -t noisy .`

2. Create the container and run:

`docker run -it noisy --config config.json`

To further simplify starting a few containers with noisy you can run `make scale=[num of containers] multi-run`.

## Some examples

Some edge-cases examples are available on the `examples` folder. You can read more there [examples/README.md](examples/README.md).

## Authors

* **Itay Hury** - *Initial work* - [1tayH](https://github.com/1tayH)

See also the list of [contributors](https://github.com/1tayH/Noisy/contributors) who participated in this project.

## License

This project is licensed under the GNU GPLv3 License — see the [LICENSE](LICENSE) file for details.

## Acknowledgments

This project has been inspired by
* [RandomNoise](http://www.randomnoise.us)
* [web-traffic-generator](https://github.com/ecapuano/web-traffic-generator)
