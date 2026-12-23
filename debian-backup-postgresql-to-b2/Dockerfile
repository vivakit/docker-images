# syntax=docker/dockerfile:1
FROM python:3.14.11-slim-trixie

ARG PG_MAJOR=18
ADD --chmod=0644 --checksum=sha256:0144068502a1eddd2a0280ede10ef607d1ec592ce819940991203941564e8e76 \
    https://www.postgresql.org/media/keys/ACCC4CF8.asc /usr/share/keyrings/postgresql.asc
RUN echo "deb [signed-by=/usr/share/keyrings/postgresql.asc] https://apt.postgresql.org/pub/repos/apt trixie-pgdg main" > /etc/apt/sources.list.d/pgdg.list \
   && apt-get update \
   && apt-get upgrade -y --no-install-recommends \
   && apt-get install -y --no-install-recommends "postgresql-client-${PG_MAJOR}" gzip \
   && rm -rf /var/lib/apt/lists/* \
   && pg_dump --version | grep -F "PostgreSQL) ${PG_MAJOR}."

ENV B2_VERSION=5.0.4
RUN python -m pip install --no-cache-dir --upgrade pip==26.3.1 \
   && python -m pip install --no-cache-dir "b2==${B2_VERSION}" \
   && python -m pip check

WORKDIR /app
COPY --chmod=0755 debian-backup-postgresql-to-b2/backup.sh ./backup.sh
RUN useradd --create-home --user-group backupjob
USER backupjob
RUN b2 account authorize --help >/dev/null \
   && b2 file upload --help >/dev/null \
   && bash -n ./backup.sh
