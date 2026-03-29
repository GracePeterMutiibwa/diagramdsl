# ── Stage 1: builder ──────────────────────────────────────────────────────────
FROM python:3.12-slim AS builder

WORKDIR /app

RUN pip install --upgrade pip build

COPY pyproject.toml README.md ./
COPY diagramdsl/ ./diagramdsl/

RUN python -m build --wheel --outdir /dist


# ── Stage 2: runtime ──────────────────────────────────────────────────────────
FROM python:3.12-slim AS runtime

# System dependencies required by Playwright / Chromium on Debian Bookworm.
# Note: libasound2 was renamed to libasound2t64 in Bookworm.
RUN apt-get update && apt-get install -y --no-install-recommends \
  libnss3 \
  libnspr4 \
  libatk1.0-0 \
  libatk-bridge2.0-0 \
  libcups2 \
  libdrm2 \
  libxkbcommon0 \
  libxcomposite1 \
  libxdamage1 \
  libxfixes3 \
  libxrandr2 \
  libgbm1 \
  libpango-1.0-0 \
  libcairo2 \
  libx11-6 \
  libx11-xcb1 \
  libxcb1 \
  libxext6 \
  libxshmfence1 \
  libgl1 \
  libasound2t64 \
  fonts-liberation \
  fonts-noto-color-emoji \
  wget \
  ca-certificates \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Create non-root user early so Playwright installs Chromium into
# /home/appuser/.cache — not root's home which won't be accessible later.
RUN useradd --create-home --shell /bin/bash appuser

COPY --from=builder /dist/*.whl /tmp/

# Install the package into system site-packages (as root).
RUN pip install --no-cache-dir /tmp/*.whl

# Switch to appuser before installing Chromium so the browser cache
# lands in /home/appuser and is accessible at runtime.
USER appuser

RUN playwright install chromium

# Token must be injected at runtime — never baked into the image.
ENV DIAGRAMDSL_AUTH_TOKEN=""
ENV DIAGRAMDSL_HOST="0.0.0.0"
ENV DIAGRAMDSL_PORT="8421"

EXPOSE 8421

# Fail fast if no token was provided.
CMD ["sh", "-c", \
  "if [ -z \"$DIAGRAMDSL_AUTH_TOKEN\" ]; then \
  echo 'ERROR: DIAGRAMDSL_AUTH_TOKEN is not set. Aborting.' >&2; exit 1; \
  fi && \
  diagramdsl serve \
  --host \"$DIAGRAMDSL_HOST\" \
  --port \"$DIAGRAMDSL_PORT\" \
  --auth \"$DIAGRAMDSL_AUTH_TOKEN\""]