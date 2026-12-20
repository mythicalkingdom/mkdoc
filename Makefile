# mkdoc - the document layer of the MK programs: rich text model, layout, and the file formats. No GUI.
#   make test             the unit tests (plain fpc, nothing but the FPC packages)
#   make check-consumers  build and test the programs that use mkdoc against this checkout
.DEFAULT_GOAL := test
FPC = fpc -Mobjfpc -Sh -FUbuild/test -Fusrc
TESTS = $(basename $(notdir $(wildcard tests/*_test.pas)))

test:
	@mkdir -p build/test
	@set -e; for t in $(TESTS); do \
	  $(FPC) -obuild/test/$$t tests/$$t.pas > build/test/$$t.log 2>&1 || { echo "FAIL: $$t does not compile (build/test/$$t.log)"; exit 1; }; \
	  build/test/$$t || exit 1; \
	done
	@echo "mkdoc: all $(words $(TESTS)) test programs passed"

check-consumers:
	tools/check-consumers.sh

clean:
	rm -rf build
.PHONY: test check-consumers clean
