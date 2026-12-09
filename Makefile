# ArtiShop — Makefile
# Usage : make help

# ---------- Variables (partie B) ----------
PORT    ?= 3000
NPM     := npm
NODE    := node
URL     := http://localhost:$(PORT)

# ---------- Livrable (partie D) ----------
APP     := artishop
VERSION := $(shell $(NODE) -p "require('./package.json').version")
DIST    := dist
ARCHIVE := $(DIST)/$(APP)-$(VERSION).tar.gz
SRC     := $(wildcard src/*.js) $(wildcard src/data/*.js) $(wildcard public/*)

# ---------- Condition CI (partie E) ----------
ifeq ($(CI),true)
  INSTALL_CMD := $(NPM) ci
else
  INSTALL_CMD := $(NPM) install
endif

.PHONY: help install start dev test clean health package ci start-bg stop status restart

# ---------- Aide (partie F) ----------
help: ## Affiche cette aide
	@grep -E '^[a-zA-Z_-]+:.*## ' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*## "}; {printf "  make %-12s %s\n", $$1, $$2}'

# ---------- Installation incrémentale (partie C) ----------
node_modules: package.json package-lock.json
	$(INSTALL_CMD)
	@touch $@

install: node_modules ## Installe les dépendances

# ---------- Cibles de base (parties A et B) ----------
start: node_modules ## Lance le serveur
	PORT=$(PORT) $(NPM) start

dev: node_modules ## Lance le serveur en mode développement
	PORT=$(PORT) $(NPM) run dev

test: node_modules ## Lance les tests
	$(NPM) test

clean: ## Supprime dist et les fichiers .log
	rm -rf $(DIST) *.log

health: ## Vérifie que l'application répond
	@curl -fsS $(URL)/health || { echo "ArtiShop ne répond pas sur $(URL)"; exit 1; }
	@echo ""

# ---------- Archive de livraison (partie D) ----------
package: $(ARCHIVE) ## Construit l'archive de livraison

$(ARCHIVE): $(SRC) package.json package-lock.json README.md | $(DIST)
	tar -czf $@ src public package.json package-lock.json README.md
	@echo "Archive créée : $@"

$(DIST):
	mkdir -p $@

# ---------- Pilotage du serveur (partie F) ----------
start-bg: node_modules ## Lance le serveur en arrière-plan
	@if [ -f .artishop.pid ] && kill -0 $$(cat .artishop.pid) 2>/dev/null; then \
		echo "ArtiShop tourne déjà (PID $$(cat .artishop.pid))"; \
	else \
		PORT=$(PORT) $(NODE) src/server.js > artishop.log 2>&1 & \
		echo $$! > .artishop.pid; \
		echo "ArtiShop démarré sur $(URL) (PID $$(cat .artishop.pid))"; \
	fi

stop: ## Arrête le serveur
	@if [ -f .artishop.pid ]; then \
		kill $$(cat .artishop.pid) 2>/dev/null || true; \
		rm -f .artishop.pid; \
		echo "ArtiShop arrêté"; \
	else \
		echo "Aucun serveur en cours"; \
	fi

status: ## Indique si le serveur tourne
	@if [ -f .artishop.pid ] && kill -0 $$(cat .artishop.pid) 2>/dev/null; then \
		echo "ArtiShop tourne (PID $$(cat .artishop.pid)) sur $(URL)"; \
	else \
		echo "ArtiShop est arrêté"; \
	fi

restart: ## Redémarre le serveur
	@$(MAKE) stop
	@$(MAKE) start-bg

ci: ## Chaîne d'intégration continue
	@$(MAKE) CI=true install test package