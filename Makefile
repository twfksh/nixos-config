# Select the named NixOS configuration. Override with `NIXNAME=... make ...`.
# Configurations are hostname-keyed, so the local hostname is the default.
NIXNAME ?= $(shell hostname -s)

.PHONY: switch test build check
switch:
	sudo nixos-rebuild switch --flake ".#$(NIXNAME)"

test:
	sudo nixos-rebuild test --flake ".#$(NIXNAME)"

build:
	nix build ".#nixosConfigurations.$(NIXNAME).config.system.build.toplevel"

check:
	nix flake check --no-build
