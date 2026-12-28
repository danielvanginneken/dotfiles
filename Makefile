.PHONY: bootstrap install doctor update validate optional work macos-defaults

bootstrap:
	./scripts/bootstrap.sh

install:
	./install.sh

doctor:
	./scripts/doctor.sh

update:
	./scripts/update.sh

validate:
	./scripts/validate.sh

optional:
	brew bundle install --file=./Brewfile.optional

work:
	brew bundle install --file=./Brewfile.work

macos-defaults:
	./macos/defaults.sh --apply
