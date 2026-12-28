.PHONY: bootstrap install doctor update validate profiles macos-defaults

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

# Install profiles: make profiles WITH=msp,network  (or WITH=all)
profiles:
	./scripts/bootstrap.sh --skip-link --with $(WITH)

macos-defaults:
	./macos/defaults.sh --apply
