.PHONY: all clean build test test-local test-fork test-integration test-gas test-summary deploy help

# Default target
all: build

# Build the project
build:
	forge build

# Clean build artifacts
clean:
	forge clean

# Run all tests (including forks - will fail without RPC)
test:
	forge test

# Run only local unit tests (excludes fork and integration tests)
# This is the recommended command for daily development
test-local:
	@echo "Running local tests (excluding forks, integration tests, and USDT tests)..."
	forge test --nmc "Fork|IntegrationTest|USDT" --nmp "*/fork/*"

# Run only fork tests (requires RPC endpoints)
test-fork:
	@echo "Running fork tests (requires RPC endpoints in .env)..."
	forge test --mc "Fork"

# Run integration tests
test-integration:
	@echo "Running integration tests..."
	forge test --mc "it\.t\.sol"

# Run all tests with gas reporting
test-gas:
	forge test --gas-report

# Run tests with detailed summary
test-summary:
	forge test --summary

# Run tests matching a specific pattern (usage: make test-match MATCH=Math64x64)
test-match:
	forge test --match-contract $(MATCH) -vv

# Deploy contract (update with your deployment script)
deploy:
	@echo "Update this target with your deployment command"
	# forge script script/Deploy.s.sol:DeployScript --rpc-url $(RPC_URL) --broadcast

# Display help
help:
	@echo "Available targets:"
	@echo "  make build           - Build the project"
	@echo "  make clean           - Clean build artifacts"
	@echo "  make test            - Run all tests (including forks)"
	@echo "  make test-local      - Run local tests only (recommended for dev)"
	@echo "  make test-fork       - Run fork tests only"
	@echo "  make test-integration - Run integration tests only"
	@echo "  make test-gas        - Run tests with gas reporting"
	@echo "  make test-summary    - Run tests with summary"
	@echo "  make test-match MATCH=<pattern> - Run tests matching pattern"
	@echo "  make deploy          - Deploy contracts"
	@echo "  make help            - Show this help message"
