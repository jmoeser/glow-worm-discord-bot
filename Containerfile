FROM python:3.14-slim@sha256:f57c4c23b985d95deea5bc5249e2f9c8a512b4cc9d5d3fd31900cbd2f5f0a604

# pip vendors certifi and ignores PIP_CERT. Reject a base image that still
# ships pip older than the emSign CA fix (26.2.2).
# https://discuss.python.org/t/information-for-python-users-regarding-emudhra-emsign-ca-certificate-security-incident/109576
RUN python -c 'import pip, sys; parts=tuple(int("".join(c for c in p if c.isdigit()) or "0") for p in pip.__version__.split(".")[:3]); sys.exit("pip %s is older than 26.2.2" % pip.__version__) if parts < (26, 2, 2) else print("pip", pip.__version__)'

# Install uv for fast, reproducible dependency resolution.
COPY --from=ghcr.io/astral-sh/uv:0.13.13@sha256:b22461f453ec935bce4a4c3f81f6a0b108868936a28d19ba268187a561bb27af /uv /usr/local/bin/uv

ENV UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_PYTHON_DOWNLOADS=never

WORKDIR /app

COPY pyproject.toml uv.lock ./
RUN uv sync --frozen --no-dev --no-install-project

COPY bot/ bot/
RUN uv sync --frozen --no-dev

RUN useradd --no-create-home --shell /bin/false app \
    && chown -R app:app /app
USER app

CMD ["uv", "run", "python", "-m", "bot.main"]
