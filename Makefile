export VERSION := $(shell git rev-parse HEAD)
IMAGES := debian debian-ci debian-compat debian-runtime ubuntu debian-backup-postgresql-to-b2
PLATFORMS := --set '*.platform=linux/amd64' --set '*.platform=linux/arm64'

.PHONY: build-all push-all $(addprefix build-,$(IMAGES)) $(addprefix push-,$(IMAGES))

build-all:
	docker buildx bake --load

$(addprefix build-,$(IMAGES)): build-%:
	docker buildx bake --load $*

push-all:
	docker buildx bake --push $(PLATFORMS)

$(addprefix push-,$(IMAGES)): push-%:
	docker buildx bake --push $(PLATFORMS) $*
