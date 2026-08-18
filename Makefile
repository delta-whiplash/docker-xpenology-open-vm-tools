# Makefile — local build & validation helpers. The CI workflows mirror these
# steps so you can reproduce them locally.
IMAGE      := ghcr.io/delta-whiplash/docker-xpenology-open-vm-tools
TAG        ?= latest
IMAGE_TAG  := $(IMAGE):$(TAG)

.PHONY: build lint test scan push clean help

build:  ## Build the image
	docker build -t $(IMAGE_TAG) .

lint:   ## Lint shell scripts, Dockerfile and GitHub Actions workflows
	shellcheck entrypoint.sh shutdown.sh tests/smoke.sh
	hadolint Dockerfile
	actionlint .github/workflows/*.yml

test: build  ## Build then run the container smoke tests
	./tests/smoke.sh $(IMAGE_TAG)

scan:   ## Scan the image for CVEs with Trivy
	trivy image --severity HIGH,CRITICAL $(IMAGE_TAG)

push:   ## Push the image to the registry
	docker push $(IMAGE_TAG)

clean:  ## Remove the locally built image
	docker rmi $(IMAGE_TAG) 2>/dev/null || true

help:   ## Show this help
	@grep -hE '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | \
		awk -F':.*?## ' '{printf "  %-10s %s\n", $$1, $$2}'
