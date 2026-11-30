# Select the named NixOS configuration. Override with `NIXNAME=... make ...`.
HOST := $(shell hostname -s)
ifeq ($(HOST),toufiqspc)
NIXNAME ?= laptop-x1c7
else
NIXNAME ?= $(HOST)
endif

.PHONY: switch test build check
switch:
	sudo nixos-rebuild switch --flake ".#$(NIXNAME)"

test:
	sudo nixos-rebuild test --flake ".#$(NIXNAME)"

build:
	nix build ".#nixosConfigurations.$(NIXNAME).config.system.build.toplevel"

check:
	nix flake check --no-build
