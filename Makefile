CRUN              ?= container
CONTAINERFILES    := $(wildcard Containerfile.*)
APPS              := $(notdir $(CONTAINERFILES:Containerfile.%=%))
SRCDIR             = $(CURDIR)
DEVDIR             = /workspace

.PHONY: changes build release alias clean-images

build:
	@for cf in $(CONTAINERFILES); do \
		app=$${cf#Containerfile.}; \
		echo "== Building $$app"; \
		$(CRUN) build -t $$app:latest -f $$cf context/$$app || exit 1; \
	done

R ?= latest
release:
	@git fetch
	@git checkout develop
	git checkout -b release/$R

changes:
	$(CRUN) run -it -v $(HOME)/.ssh:/root/.ssh -v $(SRCDIR):$(DEVDIR) -w $(DEVDIR) nvim
	@git add -A
	git commit

# Build a single image from its Containerfile
%: Containerfile.%
	$(CRUN) build -t $@ -f $< $$(mktemp -d)

clean-images:
	@for img in $(IMAGES); do \
		$(CRUN) rmi "$$img" 2>/dev/null || true; \
	done
