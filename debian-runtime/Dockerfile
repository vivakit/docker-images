# syntax=docker/dockerfile:1
FROM python:3.13.18-slim-trixie
ENV TZ=Etc/UTC
RUN apt-get update \
   && apt-get upgrade -y --no-install-recommends \
   && apt-get install -y --no-install-recommends \
      file fonts-dejavu-core imagemagick libcairo2 libglib2.0-0t64 \
      libncurses6 libpango-1.0-0 libpangocairo-1.0-0 libpq5 libstdc++6 \
      locales openssl shared-mime-info tzdata \
   && rm -rf /var/lib/apt/lists/* \
   && echo "en_US.UTF-8 UTF-8" > /etc/locale.gen \
   && locale-gen \
   && useradd --create-home --user-group app
ENV LANG=en_US.UTF-8 \
    LANGUAGE=en_US:en \
    LC_ALL=en_US.UTF-8
COPY debian-runtime/imagemagick-policy.xml /etc/ImageMagick-7/policy.xml
WORKDIR /home/app
RUN python -m pip install --no-cache-dir --upgrade pip==26.3.1
USER app
