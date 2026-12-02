# syntax=docker/dockerfile:1
# ---------------------------------------------------------------------------
#  Webbook — the same source tree builds the vulnerable and the patched twin.
#  The ONLY difference between them is this one argument. That is the lesson.
#
#    15.1.0  -> bundles react-server-dom-webpack 19.x  (CVE-2025-55182)
#    15.1.9  -> first patched release on the 15.1 line
# ---------------------------------------------------------------------------
FROM node:22-slim

ARG NEXT_VERSION=15.1.0
ENV NEXT_TELEMETRY_DISABLED=1

WORKDIR /app
RUN chown node:node /app

# Build as the unprivileged user from the start. A late `chown -R /app` would
# rewrite every file in node_modules into a second ~360MB layer.
USER node

COPY --chown=node:node package.json ./
RUN npm pkg set dependencies.next="$NEXT_VERSION" \
 && npm install --no-fund --no-audit \
 && npm cache clean --force

# Teaching artefacts, baked at build time because `npm audit` needs the registry
# and the classroom might not have it. Read them from inside the container:
#   docker compose exec webbook cat /app/audit-report.txt
RUN npm ls next react react-dom > /app/versions.txt 2>&1 || true; \
    npm ls --all --json    > /app/sbom.json          2>/dev/null || true; \
    npm audit --json       > /app/audit-report.json  2>/dev/null || true; \
    npm audit              > /app/audit-report.txt   2>&1 || true

# Copy sources explicitly — a bare `COPY . .` would clobber the package.json
# we just pinned above and the patched twin would silently claim to be 15.1.0.
COPY --chown=node:node next.config.mjs jsconfig.json ./
COPY --chown=node:node app ./app
COPY --chown=node:node components ./components
COPY --chown=node:node lib ./lib
COPY --chown=node:node public ./public

RUN npm run build

# The flag. Readable by the app user, so reaching code execution is enough —
# no privilege escalation needed, which keeps the challenge about the CVE.
# Only the vulnerable twin gets it: compose passes LAB_FLAG to that build
# alone, so the patched container has nothing to capture.
#
# It lands in /app/.env, which Next's env loader reads at startup, so a PoC can
# take it as a file read OR as process.env.LAB_FLAG. Keep this step AFTER
# `npm run build`: a .env present during the build would let a NEXT_PUBLIC_*
# name get inlined into the client bundle, and the flag would leak to the
# browser with no exploit at all.
#
# LAB_FLAG comes from .env at the repo root, which is gitignored and therefore
# NOT in a fresh `git clone`. A clone builds a flag-free lab on purpose — the
# else branch below says so in the build log instead of failing silently.
ARG LAB_FLAG=
RUN if [ -n "$LAB_FLAG" ]; then \
      printf 'LAB_FLAG=%s\n' "$LAB_FLAG" > /app/.env \
   && chmod 400 /app/.env \
   && echo ">>> flag planted at /app/.env"; \
    else \
      echo ">>> LAB_FLAG is empty: building a FLAG-FREE lab (this is what students get)."; \
      echo ">>> For the scored build: cp .env.example .env, set LAB_FLAG, then"; \
      echo ">>>   docker compose up -d --build"; \
      echo ">>> Already running? bash lab/plant-flag.sh 'DCS{...}' needs no rebuild."; \
    fi

ENV NODE_ENV=production
EXPOSE 3000
CMD ["npm", "run", "start"]
