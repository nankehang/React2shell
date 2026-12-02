# Webbook — OWASP Top 10 (2017) · A9 Lab

A deliberately out-of-date e-book shop, for teaching **A9: Using Components with
Known Vulnerabilities**, built around **React2Shell (CVE-2025-55182)**.

The site is ordinary on purpose. No "vulnerable app" banner, no hacking console,
no flag on the homepage. It is a nice bookshop — which *is* the lesson: the UI
tells you nothing, and the bug is not in any line of code the team wrote.

```
http://localhost:8080   next@15.1.0   ← vulnerable  (CVE-2025-55182)
http://localhost:8081   next@15.1.9   ← patched
```

Same source tree. Same pages. Same pixels. One argument different in the
Dockerfile.

---

## Quick start

```bash
docker compose up -d --build      # first build pulls two npm trees, ~4 min
```

Open <http://localhost:8080>. Click around — real catalogue, filters, search,
book pages, working newsletter form, light/dark themes.

```bash
docker compose ps                 # confirm both are Up
docker compose down               # stop everything
```

<!-- instructor -->
> A clone of this repo builds **without a flag** — `.env` is gitignored, so
> `LAB_FLAG` is empty and the flag step is skipped. See [The flag](#the-flag)
> for the two ways to add one.
<!-- /instructor -->

---

## The flag

One, in `DCS{...}` format, at **`/app/.env`** inside the vulnerable container.

It is readable by the app user, so reaching code execution is enough — there is
no privilege-escalation step bolted on, which keeps the challenge about the CVE
and nothing else. Because `/app/.env` is the Next project root, the server's env
loader reads it at startup too, so a PoC can take it either way:

```
cat /app/.env            # file read
process.env.LAB_FLAG     # in-process, after the server has restarted once
```

It does **not** reach the browser (the name has no `NEXT_PUBLIC_` prefix) and it
does **not** show up in `docker exec ... env` or `/proc/<pid>/environ`, so the
flag still costs an exploit.

It exists in the **vulnerable** container only. The patched twin has nothing to
capture, so "did it land on 8080 or 8081?" has an unambiguous answer.

### A fresh `git clone` has no flag — that is deliberate

`.env` is gitignored and was never committed, so `LAB_FLAG` is empty on a clone
and the Dockerfile skips the flag step entirely. You get a flag-free teaching
lab, which is exactly what students should get. The build log says so:

```
>>> LAB_FLAG is empty: building a FLAG-FREE lab (this is what students get).
```

Two ways to get the scored version:

```bash
# A) bake it in (survives down/up, needs a rebuild)
cp .env.example .env
$EDITOR .env                       # set LAB_FLAG=DCS{...}
docker compose up -d --build

# B) plant it into a running container (instant, no rebuild)
bash lab/plant-flag.sh 'DCS{...}'
```

A bakes the flag into an image layer, which means it is also recorded in the
image metadata — `docker history --no-trunc` on the vulnerable image prints it
in clear text, no exploit required. That is fine for an image you build and keep
locally, but never hand that image to anyone, and prefer B for a scored session:
B never touches image metadata.

B writes the same file at runtime and restarts the vulnerable container. It is
the fast path for rotating between sessions, but the file lives in the writable
layer: it survives `restart` and `stop`/`start`, and is gone after `down`, `rm`
or any `up` that recreates the container. Rerun the script then.

### Capturing it, and checking it during a session

The instructor-side runbook. Steps 1 and 5 are the ones that get skipped and
then cost you ten minutes in front of the room.

**1. Before the room arrives — plant it and prove both twins.**

```bash
docker compose up -d
bash lab/plant-flag.sh 'DCS{fresh_one_per_session}'
```

The script already checks both containers, but if you baked the flag in with
`.env` instead, check by hand. Both lines must behave as shown:

```bash
docker exec -u node webbook-vuln    cat /app/.env   # LAB_FLAG=DCS{...}
docker exec -u node webbook-patched cat /app/.env   # No such file — correct
```

If the patched twin also prints a flag, the lab proves nothing: "did it land on
8080 or 8081?" stops having an answer. Stop and fix that before teaching.

**2. The three ways the flag comes out.** Same flag, different audiences:

```bash
# you, no exploit at all — the "so what if it RCEs?" demo
bash lab/blast-radius.sh

# you, straight at it
docker exec -u node webbook-vuln cat /app/.env

# a student, through the CVE — their payload runs inside the server, so
# either of these is a valid capture:
#   cat /app/.env
#   process.env.LAB_FLAG
```

`process.env.LAB_FLAG` works because `/app/.env` sits in the Next project root
and `BaseServer`'s constructor loads it through `@next/env` at boot. If you
planted the flag into an already-running container by hand rather than with
`lab/plant-flag.sh`, restart it once or that second path stays empty:

```bash
docker restart webbook-vuln
```

**3. Checking a submission.** Compare against the live container, never against
your notes or this file — the container is the only thing that cannot be stale:

```bash
SUBMITTED='DCS{what_they_handed_you}'
docker exec -u node webbook-vuln cat /app/.env \
  | grep -qxF "LAB_FLAG=$SUBMITTED" && echo VALID || echo INVALID
```

**4. Checking *how* they got it.** A flag alone does not prove they exploited
anything — they may have read it over someone's shoulder. The RSC error channel
leaves the evidence in your own log:

```bash
docker compose logs webbook | grep -E "digest: '[^0-9]"
```

A real capture shows a non-numeric digest carrying their command output. No
hits means no exploitation went through this container, whatever they submitted.
See [Detection](#detection) for why that grep works.

**5. After the session — burn it.**

```bash
docker compose down
```

Any flag that has reached a terminal, a container log or a chat window is
spent. Plant a new one next time; step 1 takes five seconds.

---

## Running the demo

Roughly 45 minutes. Full lesson plan with talking points, in Thai:
**[TEACHING.md](TEACHING.md)**.

### Act 1 — "find the bug" (10 min)

Put <http://localhost:8080> on the projector. Ask the class to find a
vulnerability. Say nothing else.

They will try XSS in the search box, poke at query strings, open DevTools, and
**find nothing** — the app is written cleanly and has no A1–A8 bugs to chew on.
Let the frustration build; it is the setup for the rest of the hour.

### Act 2 — black-box recon (5 min)

```bash
bash lab/fingerprint.sh
```

Shows what an attacker learns from outside:

- `Vary: RSC`, `x-nextjs-cache` → it is **Next.js**
- `self.__next_f` in the HTML → **App Router + RSC**
- `Content-Type: text/x-component` on a `Next-Action` POST → **the Server Action
  handler engages**, which is the deserialization path the CVE lives in
- the **version** → nowhere to be seen

> Teaching point: an attacker holding an exploit does not need the version. They
> spray every Next.js host on the internet. That is why this CVE was mass-scanned
> within hours of disclosure.

### Act 3 — where the version actually lives (10 min)

```bash
bash lab/triage.sh
```

Prints both containers side by side:

```
=== webbook ===                 === webbook-patched ===
    next@15.1.0                     next@15.1.9
    48 distinct advisories          47 distinct advisories
    React2Shell PRESENT             React2Shell absent
```

**Stop here and let it land.** One version bump removed exactly **one**
advisory out of 48. By headcount that looks like a rounding error. That one was
an unauthenticated RCE at CVSS 10.0; the other 47 are DoS and cache-poisoning
issues with preconditions.

> Ask the class: *"if your team's KPI is 'reduce vulnerability count', what
> happens?"* — they farm the easy ones and leave the one that matters.

### Act 4 — what it actually costs you (10 min)

```bash
bash lab/blast-radius.sh
```

Runs commands **as the app user**, no exploitation, to show what someone who
reached code execution already holds: both flags, the app source, the
environment, the network position.

Then show what it did *not* get: root, the host filesystem, the other
container. That is the container boundary earning its keep — and the argument
for why production Next.js should not run as root either.

### Act 5 — the reveal (10 min)

Put :8080 and :8081 side by side on the projector. Identical pixels. Then:

```bash
grep NEXT_VERSION webbook/Dockerfile
docker compose config | grep -A2 'NEXT_VERSION'
```

The entire difference between "fine" and "CVSS 10.0 unauthenticated RCE" is one
number in a build argument.

---

## Live exploitation

**No working exploit ships in this repo**, deliberately — see the note at the
end of [TEACHING.md](TEACHING.md) for the reasoning.

If you are bringing your own, `lab/probe.sh` builds up to it one layer at a
time: it discovers the per-build Server Action id, replays a legitimate call so
you can see the real wire format, and then shows two deliberately broken
requests that fail *identically* on both twins — the point being that "my probe
failed" and "the target is patched" look the same from outside. Run your own
PoC against `:8080` and `:8081` for the actual differential.

### Detection

A successful exploitation leaves a trail in your own application log, because
output smuggled out through the RSC error channel lands in the digest field:

```bash
docker compose logs webbook | grep -E "digest: '[^0-9]"
```

Normal digests are plain numbers (`434108181`). Anything else — `'node'`,
`'uid=1000(node) ...'`, a chunk of a config file — is someone using errors to
carry data back out. That one grep is a usable detection rule, and it is the
blue-team half of the lesson.

The lab is a genuine target and needs no modification to accept one. It runs
real `next@15.1.0`, App Router, with a real Server Action registered
(`webbook/app/actions.js`, the newsletter form), so the vulnerable
deserialization path is reachable. Point a public PoC at `127.0.0.1:8080` and
`127.0.0.1:8081` to show it landing on one and failing on the other.

> If the handler ever stops engaging, `lab/fingerprint.sh` will say so: a
> response of `text/html` instead of `text/x-component` means the request fell
> through to ordinary page rendering and no payload will ever reach the parser.
> An app with zero `"use server"` actions in its build is not exploitable by
> this CVE.

---

<!-- instructor -->
## Handing the lab out

Two bundles, depending on whether the room has internet.

### Source bundle — needs a link, 32KB

```bash
bash lab/make-student-bundle.sh      # -> dist-student/webbook-lab-student.*
```

Students run `docker compose up -d --build`, which pulls two npm dependency
trees: about four minutes each, per laptop. Fine over a decent link, miserable
when thirty machines share one.

### USB bundle — needs nothing, 250MB

```bash
bash lab/make-usb-bundle.sh          # -> dist-usb/webbook-lab-usb/
```

Copy that folder to the stick. Students run one command:

```bash
bash load.sh                                    # Linux / macOS / Git Bash
powershell -ExecutionPolicy Bypass -File load.ps1   # Windows
```

which `docker load`s both pre-built twins off the stick and starts them. No
registry, no npm, no pull. `lab/triage.sh` still works because `npm ls` and
`npm audit` were already run at build time and their reports are baked into
the images.

The folder also carries `docker-compose.build.yml`, so a student who does have
a link can build from source instead and get the identical lab.

Both bundles are built from the same stripped source tree, and
`make-usb-bundle.sh` refuses to finish unless all of these hold:

- no `DCS{`, no `LAB_FLAG`, no `/app/.env` anywhere in the folder
- neither image has the flag or its path in `docker history`
- neither image contains `/app/.env`
- the saved layer tar itself has no `DCS{` in it

That last set matters more than it looks: a flag on a USB stick is a flag in
thirty pockets, and `docker save` carries build metadata along with the layers.
Students still need Docker installed — nothing on the stick can fix that — and
they should copy the folder to local disk before loading, because Docker wants
somewhere to unpack 250MB.

---
<!-- /instructor -->

## Safety

This stack deliberately runs a version with a **CVSS 10.0 unauthenticated RCE**.
By default it is bound to localhost and safe on a laptop:

- ports bind to `127.0.0.1` only
- no host directory is mounted into either container
- the app runs as the unprivileged `node` user
- `pids_limit` and `mem_limit` are capped

### Letting students reach it (ngrok / LAN)

When students have no shared network, a tunnel is the only practical option.
`docker-compose.exposed.yml` is the override for that case. It binds `0.0.0.0`,
and more importantly it puts the containers on an **egress-blocked** network and
drops every capability — so a successful exploit gets a container that cannot
phone home, pull tooling, or reach anything else on your machine.

```bash
# build first — the BUILD needs the network, the runtime does not
docker compose build

# bring it up exposed + caged
docker compose -f docker-compose.yml -f docker-compose.exposed.yml up -d

# verify the cage actually holds before you open the tunnel
docker compose exec webbook sh -c \
  'timeout 5 node -e "fetch(\"http://example.com\").then(()=>console.log(\"EGRESS OPEN - STOP\")).catch(()=>console.log(\"egress blocked - good\"))"'

# tunnel ONLY the vulnerable instance, behind a password
ngrok http 8080 --basic-auth "student:pick-something"
```

Give students the URL and the password. Scanners sweeping ngrok domains hit a
401 and move on, which removes the drive-by mass-exploitation risk that makes
this CVE dangerous to expose at all.

**Before going public:**

- rotate both flags in `.env` — any flag that has been in a terminal, a log, or
  a chat window is burned
- tunnel `8080` only; keep the patched twin local for your own demo
- watch it live: `docker compose logs -f webbook`
- `docker compose down` the moment the session ends; do not leave it up
  overnight

Do not run the exposed override on a machine holding anything you care about,
and do not leave the tunnel open unattended.

---

## Layout

```
docker-compose.yml     two builds of one app, one pinned version apart
webbook/               the Next.js App Router source (the "normal" site)
  Dockerfile           ARG NEXT_VERSION is the entire difference; plants the flag
  app/                 routes: / · /library · /book/[slug] · 404
  app/actions.js       the one Server Action (newsletter signup)
  components/          header, footer, cards, CSS-generated covers
  lib/books.js         catalogue data
lab/fingerprint.sh     black-box recon
lab/triage.sh          version + advisory triage across both twins
lab/probe.sh           the RSC wire format, one step at a time
lab/blast-radius.sh    impact, and the flag            (instructor only)
lab/plant-flag.sh      set or rotate the flag, no rebuild (instructor only)
lab/make-student-bundle.sh   source bundle for students (instructor only)
lab/make-usb-bundle.sh       offline USB bundle         (instructor only)
lab/usb/               load.sh, load.ps1, START-HERE.md for the stick (instructor only)
docker-compose.offline.yml   image-based stack, no build (instructor only)
TEACHING.md            45-minute lesson plan, ภาษาไทย
```

### Running without Docker

```bash
cd webbook && npm install && npm run dev     # http://localhost:3000
```

Note that the flag lives in the Docker image, not the source tree, so
`blast-radius.sh` has nothing to show in this mode.
