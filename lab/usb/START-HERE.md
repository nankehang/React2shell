# Webbook lab — USB copy

Everything is on the stick. You do **not** need internet.

## Run it

Linux / macOS / Git Bash:

```bash
bash load.sh
```

Windows PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File load.ps1
```

That loads two Docker images off the stick and starts them:

- <http://localhost:8080> — the shop
- <http://localhost:8081> — the same shop, one version newer

You need Docker installed and running. Nothing here can install it for you.

**Copy this whole folder to your own disk first.** `docker load` reads a 250MB
file and Docker needs somewhere to unpack the layers; running it off a slow or
read-only stick is how you lose ten minutes.

## Your job

Work out what the difference between the two is, and why one of them should
keep you awake at night.

```bash
bash lab/fingerprint.sh     # what can you tell from outside?
bash lab/triage.sh          # what does the dependency tree say?
bash lab/probe.sh           # the request format, one layer at a time
```

`lab/triage.sh` reads reports that were generated when the images were built,
so it works with no network.

## Stop it

```bash
docker compose down
```

The images stay on your machine after that. `bash load.sh` the next time is
instant — it notices they are already there.

## This copy has no flag in it

The scored instance is the one your instructor is hosting — ask for the
address. Nothing you do to this copy will produce a flag.

## If you would rather build from source

Needs internet, takes about four minutes, gives you the identical lab:

```bash
docker compose -f docker-compose.build.yml up -d --build
```

## Safety

The lab is deliberately exploitable. Both ports are bound to `127.0.0.1`, so
only your own machine can reach them. Keep it that way: do not put it on a
network, do not run it on a machine you share, and shut it down when you are
done for the day.
