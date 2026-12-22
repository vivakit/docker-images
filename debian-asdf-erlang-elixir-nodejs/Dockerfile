# syntax=docker/dockerfile:1
ARG ASDF_VERSION=v0.20.2

FROM golang:1.27.5-alpine AS asdf-build
ARG ASDF_VERSION
RUN --mount=type=cache,target=/root/.cache/go-build \
    --mount=type=cache,target=/go/pkg/mod \
    CGO_ENABLED=0 GOTOOLCHAIN=local go install -trimpath -ldflags="-s -w" \
      "github.com/asdf-vm/asdf/cmd/asdf@${ASDF_VERSION}" \
   && /go/bin/asdf version

FROM python:3.13.18-slim-trixie AS runtime
ENV TZ=Etc/UTC
RUN apt-get update \
   && apt-get upgrade -y --no-install-recommends \
   && apt-get install -y --no-install-recommends \
      file fonts-dejavu-core imagemagick libcairo2 libgl1 libglib2.0-0t64 \
      libncurses6 libpango-1.0-0 libpangocairo-1.0-0 libpq5 libstdc++6 \
      locales openssl shared-mime-info tzdata \
   && rm -rf /var/lib/apt/lists/* \
   && echo "en_US.UTF-8 UTF-8" > /etc/locale.gen \
   && locale-gen \
   && useradd --create-home --user-group app
ENV LANG=en_US.UTF-8 \
    LANGUAGE=en_US:en \
    LC_ALL=en_US.UTF-8
COPY imagemagick-policy.xml /etc/ImageMagick-7/policy.xml
WORKDIR /home/app
RUN python -m pip install --no-cache-dir --upgrade pip==26.3.1
USER app

FROM debian:trixie-slim AS ci

ENV DEBIAN_FRONTEND=noninteractive \
    TZ=Etc/UTC
WORKDIR /app

ARG PG_MAJOR=18
ADD --chmod=0644 --checksum=sha256:0144068502a1eddd2a0280ede10ef607d1ec592ce819940991203941564e8e76 \
    https://www.postgresql.org/media/keys/ACCC4CF8.asc /usr/share/keyrings/postgresql.asc
RUN mkdir -p /build /usr/share/man/man1 \
   && apt-get update \
   && apt-get install -y --no-install-recommends ca-certificates \
   && echo "deb [signed-by=/usr/share/keyrings/postgresql.asc] https://apt.postgresql.org/pub/repos/apt trixie-pgdg main" > /etc/apt/sources.list.d/pgdg.list \
   && apt-get update \
   && apt-get upgrade -y --no-install-recommends \
   && apt-get install -y --no-install-recommends \
   autoconf \
   build-essential \
   curl \
   file \
   git \
   libncurses-dev \
   libpng-dev \
   libpq-dev \
   libssh-dev \
   locales \
   m4 \
   openssh-client \
   pkg-config \
   procps \
   tzdata \
   unixodbc-dev \
   unzip \
   wget \
   libbz2-dev \
   libffi-dev \
   liblzma-dev \
   libreadline-dev \
   libsqlite3-dev \
   libssl-dev \
   libxml2-dev \
   libxmlsec1-dev \
   tk-dev \
   uuid-dev \
   xz-utils \
   zlib1g-dev \
   imagemagick \
   fonts-dejavu-core \
   libgl1 \
   libglib2.0-0t64 \
   libpango-1.0-0 \
   libpangocairo-1.0-0 \
   "postgresql-client-${PG_MAJOR}" \
   && rm -rf /var/lib/apt/lists/* \
   && echo "en_US.UTF-8 UTF-8" > /etc/locale.gen \
   && locale-gen

ENV LANG=en_US.UTF-8 \
    LANGUAGE=en_US:en \
    LC_ALL=en_US.UTF-8

COPY imagemagick-policy.xml /etc/ImageMagick-7/policy.xml

ARG ASDF_VERSION
ENV ASDF_VERSION=${ASDF_VERSION} \
    ASDF_DATA_DIR=/root/.asdf
ENV PATH=${ASDF_DATA_DIR}/shims:/root/bin:$PATH

COPY --from=asdf-build /go/bin/asdf /root/bin/asdf

RUN set -e; \
   install_plugin() { \
      dir="$ASDF_DATA_DIR/plugins/$1"; \
      git clone --quiet --no-checkout "https://github.com/$2.git" "$dir"; \
      git -C "$dir" checkout --quiet --detach "$3"; \
   }; \
   install_plugin erlang asdf-vm/asdf-erlang 7d76f6bed86d01c77b792534c5d69bcadb08b9eb; \
   install_plugin elixir asdf-vm/asdf-elixir 98f9c2c31acb0b8a55dfeb1f0d00cae6d537d4f9; \
   install_plugin nodejs asdf-vm/asdf-nodejs 779c8dc84b3bdab38c2c80622d315c2c3267f74b; \
   install_plugin python danhper/asdf-python abc2a03863e4d569b4f9de0d0efc1a88d96c2c12

ARG ERLANG_VERSION=29.2.1
ENV ERLANG_VERSION=${ERLANG_VERSION}
RUN asdf install erlang "$ERLANG_VERSION" \
   && asdf set erlang "$ERLANG_VERSION" \
   && rm -rf "$ASDF_DATA_DIR/plugins/erlang/kerl-home/archives"

ENV PYTHON_VERSION=3.13.18
RUN asdf install python "$PYTHON_VERSION" \
   && asdf set python "$PYTHON_VERSION"

ARG ELIXIR_VERSION=1.20.5-otp-29
ENV ELIXIR_VERSION=${ELIXIR_VERSION}
RUN asdf install elixir "$ELIXIR_VERSION" \
   && asdf set elixir "$ELIXIR_VERSION" \
   && mix local.hex --force \
   && mix local.rebar --force

ENV NODEJS_VERSION=26.15.1
RUN asdf install nodejs "$NODEJS_VERSION" \
   && asdf set nodejs "$NODEJS_VERSION"

RUN python -m pip install --no-cache-dir --upgrade pip==26.3.1 \
   && asdf current \
   && elixir --version \
   && mix --version \
   && node --version \
   && npm --version \
   && python -c "import bz2, ctypes, lzma, sqlite3, ssl" \
   && psql --version | grep -F "PostgreSQL) ${PG_MAJOR}." \
   && pg_dump --version | grep -F "PostgreSQL) ${PG_MAJOR}."

FROM ci AS base
RUN apt-get update \
   && apt-get install -y --no-install-recommends \
      fop libgl1-mesa-dev libglu1-mesa-dev libmagickwand-dev libxml2-utils \
      llvm wx-common xsltproc postgis "postgresql-${PG_MAJOR}" \
      "postgresql-${PG_MAJOR}-postgis-3" "postgresql-${PG_MAJOR}-postgis-3-scripts" \
   && rm -rf /var/lib/apt/lists/* \
   && test -f "/usr/share/postgresql/${PG_MAJOR}/extension/postgis.control"
