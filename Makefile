# Thin entry point. The data engine is tad (creation-guidelines/tad-engine), a released Rust tool; tables.toml declares the data;
# the queries composed_pages names say how the pages read, and ikb writes them.
SHELL := /bin/bash
TAD ?= tad

.PHONY: setup check canon pages land-regen test rst site sql verify
setup:            ## install tad and ikb (their pinned releases) and the tools' Python packages
	./bin/install-tad.sh
	$(TAD) engine
	sh bin/install-ikb.sh
	pip install -r tools/requirements.txt -r kit/requirements.txt
check:            ## every row and every rule across tables (tables.toml)
	$(TAD) check
canon:            ## rewrite data/ in canonical form (only when it checks out)
	$(TAD) canon
pages: canon      ## docs/ from the data: every page written whole by its query (composed_pages)
	$(TAD) engine >/dev/null
	ikb compose
land-regen: pages ## what land runs after it brought a branch up to a moved main
test:             ## tests for kit/guards and the release policy in kit/scripts
	python3 kit/guards/test_guards.py
	python3 kit/guards/test_rules.py
	python3 kit/guards/architecture.py
	python3 kit/scripts/test_structure_metrics.py
	python3 kit/scripts/test_screens.py
	bash kit/scripts/gate.sh
	python3 kit/scripts/test_ship.py
	python3 tools/test_site.py
rst:              ## every .rst file is valid and every path a document names exists
	python3 tools/check_rst.py
	python3 tools/check_paths.py
site:             ## build the GitHub Pages site into _site/ (fails on a broken link)
	python3 tools/build_site.py
sql:              ## ask the data in SQL: make sql Q="SELECT ..." (a change is kept only if every rule holds)
	$(TAD) sql "$(Q)"
verify: check     ## what CI runs: data is valid and canonical, and each page is what its query writes
	$(TAD) engine >/dev/null
	ikb compose --check
	@before="$$(find data -type f -print0 | sort -z | xargs -0 sha256sum)"; \
	$(TAD) canon || exit 1; \
	after="$$(find data -type f -print0 | sort -z | xargs -0 sha256sum)"; \
	if [ "$$before" != "$$after" ]; then \
	  echo "data/ was not canonical and has been rewritten. Review and commit:"; \
	  diff <(echo "$$before") <(echo "$$after") || true; exit 1; \
	fi; echo "verify: data canonical, each page what its query writes"
