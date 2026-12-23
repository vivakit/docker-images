VERSION := $(shell git rev-parse HEAD)
IMAGES := debian-ci debian-runtime debian-backup-postgresql-to-b2
DEBIAN := vivakit/debian-asdf-erlang-elixir-nodejs

debian-ci := $(DEBIAN):$(VERSION)-ci
debian-runtime := $(DEBIAN):$(VERSION)-runtime
debian-backup-postgresql-to-b2 := vivakit/debian-backup-postgresql-to-b2:$(VERSION)

.PHONY: build-all push-all $(addprefix build-,$(IMAGES)) $(addprefix push-,$(IMAGES)) $(addprefix tag-,$(IMAGES))

build-all: $(addprefix build-,$(IMAGES))
push-all: $(addprefix push-,$(IMAGES))

$(addprefix build-,$(IMAGES)): build-%:
	docker buildx build --pull --load -t $($*) -f $*/Dockerfile .

$(addprefix push-,$(IMAGES)): push-%:
	docker buildx build --pull --push --platform linux/amd64,linux/arm64 -t $($*) -f $*/Dockerfile .

$(addprefix tag-,$(IMAGES)): tag-%:
	@echo $($*)
