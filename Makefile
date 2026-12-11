CXX ?= clang++
CXXFLAGS ?= -std=c++20 -O2 -Wall -Wextra -Iinclude
LDFLAGS_SQLITE ?= -lsqlite3
HEADERS := $(shell find include -type f \( -name '*.hpp' -o -name '*.h' \))

.PHONY: all test bench clean

all: aegisql aegis_test bench_tpch

aegisql: tools/aegisql.cpp $(HEADERS)
	$(CXX) $(CXXFLAGS) -o $@ $<

aegis_test: tests/test_aegis.cpp $(HEADERS)
	$(CXX) $(CXXFLAGS) -o $@ $<

bench_tpch: bench/bench_tpch.cpp $(HEADERS)
	$(CXX) $(CXXFLAGS) -o $@ $< $(LDFLAGS_SQLITE)

test: aegis_test
	./aegis_test
	@set -eu; \
	test_dir=$$(mktemp -d "$${TMPDIR:-/tmp}/aegis-tests.XXXXXX"); \
	trap 'rm -rf "$$test_dir"' EXIT; \
	$(CXX) $(CXXFLAGS) tests/test_bloom_clear.cpp -o "$$test_dir/aegis-bloom-clear-test"; \
	"$$test_dir/aegis-bloom-clear-test"; \
	$(CXX) $(CXXFLAGS) tests/test_bloom_capacity.cpp -o "$$test_dir/aegis-bloom-capacity-test"; \
	"$$test_dir/aegis-bloom-capacity-test"; \
	$(CXX) $(CXXFLAGS) tests/test_bloom_round2.cpp -o "$$test_dir/aegis-bloom-round2-test"; \
	"$$test_dir/aegis-bloom-round2-test"; \
	$(CXX) $(CXXFLAGS) tests/test_slotted_round3.cpp -o "$$test_dir/aegis-slotted-round3"; \
	"$$test_dir/aegis-slotted-round3"; \
	$(CXX) $(CXXFLAGS) tests/test_completion.cpp -o "$$test_dir/aegis-completion-contracts"; \
	"$$test_dir/aegis-completion-contracts"; \
	$(CXX) $(CXXFLAGS) tests/test_quality.cpp -o "$$test_dir/aegis-quality-contracts"; \
	"$$test_dir/aegis-quality-contracts"; \
	$(CXX) $(CXXFLAGS) tests/test_compact_allocations.cpp -o "$$test_dir/aegis-compact-allocation"; \
	"$$test_dir/aegis-compact-allocation"; \
	$(CXX) $(CXXFLAGS) tests/test_insert_preflight.cpp -o "$$test_dir/aegis-insert-preflight"; \
	"$$test_dir/aegis-insert-preflight"

bench: bench_tpch
	./bench_tpch 1

clean:
	rm -f aegisql aegis_test bench_tpch
	rm -rf build
