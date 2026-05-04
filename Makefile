# seismix -- Algol 68 build driver
# Requires algol68g (a68g) >= 3.0

A68G        := a68g
A68FLAGS    := --check --no-warnings
A68RUN      := $(A68G)

SRC         := $(wildcard src/*.a68)
TESTS       := $(wildcard tests/*.a68)
EXAMPLES    := $(wildcard examples/*.a68)

.PHONY: all check test demo clean

all: check

check:
	@for f in $(SRC); do \
	  echo "  CHECK $$f"; \
	  $(A68G) $(A68FLAGS) $$f || exit 1; \
	done

test:
	@for f in $(TESTS); do \
	  echo "  TEST  $$f"; \
	  $(A68RUN) $$f || exit 1; \
	done

demo:
	$(A68RUN) examples/synthetic.a68

clean:
	rm -f *.tmp core
