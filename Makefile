.PHONY: test test-e2e clean vet fmt chkfmt lint tools build install examples demo

APP         = prompt
VERSION     = $(shell git describe --tags --abbrev=0 2>/dev/null || echo "v0.1.0")
GO          = go
GO_BUILD    = $(GO) build
GO_FORMAT   = $(GO) fmt
GOFMT       = gofmt
GO_LIST     = $(GO) list
GO_TEST     = $(GO) test
GO_TOOL     = $(GO) tool
GO_VET      = $(GO) vet
GO_DEP      = $(GO) mod
GO_INSTALL  = $(GO) install
GOOS        = ""
GOARCH      = ""
GO_PKGROOT  = ./...
GO_PACKAGES = $(shell $(GO_LIST) $(GO_PKGROOT))

clean: ## Clean project
	-rm -rf $(APP) cover.* examples/*/$(APP) e2e/bin

test: ## Start test
	env GOOS=$(GOOS) $(GO_TEST) -race -cover $(GO_PKGROOT) -coverpkg=./... -coverprofile=cover.out
	$(GO_TOOL) cover -html=cover.out -o cover.html

test-e2e: ## Run the atago specs in e2e/atago against a real terminal (needs atago)
	$(GO_BUILD) -o e2e/bin/prompt-echo ./e2e/echo
	PATH="$(CURDIR)/e2e/bin:$$PATH" atago run e2e/atago

demo: ## Record the README animation (needs vhs, ttyd and ffmpeg)
	vhs example/demo/demo.tape
	$(GO_TEST) ./example/demo -run TestDemoGIFIsCurrent -update

bench: ## Run benchmark tests
	$(GO_TEST) -bench=. -benchmem $(GO_PKGROOT)

tools: ## Install dependency tools
	$(GO_INSTALL) github.com/golangci/golangci-lint/v2/cmd/golangci-lint@v2.15.0
	$(GO_INSTALL) github.com/k1LoW/octocov@latest

lint: ## Lint code
	golangci-lint run --config .golangci.yml

fmt: ## Format code
	$(GO_FORMAT) $(GO_PKGROOT)

.DEFAULT_GOAL := help
help:
	@grep -E '^[0-9a-zA-Z_-]+[[:blank:]]*:.*?## .*$$' $(MAKEFILE_LIST) | sort \
	| awk 'BEGIN {FS = ":.*?## "}; {printf "\033[1;32m%-15s\033[0m %s\n", $$1, $$2}'
