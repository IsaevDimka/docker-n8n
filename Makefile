# suppress output, run `make XXX V=` to be verbose
V := @

COMPOSE_FILES := -f docker-compose.yml

THIS_FILE := $(lastword $(MAKEFILE_LIST))

CURRENT_TIME := $(shell date -u '+%Y-%m-%dT%H:%M:%SZ')

include .env

help:
	@make -pRrq -f $(THIS_FILE) : 2>/dev/null | awk -v RS= -F: '/^# File/,/^# Finished Make data base/ {if ($$1 !~ "^[#.]") {print $$1}}' | sort | grep -E -v -e '^[^[:alnum:]]' -e '^$@$$'

.PHONY: init
init: \
	docker-clear \
	setup-ssl \
	docker-up

.PHONY: docker-up
docker-up:
	$(V)docker compose ${COMPOSE_FILES} pull
	$(V)docker compose ${COMPOSE_FILES} up --build -d

.PHONY: docker-down
docker-down:
	$(V)docker compose ${COMPOSE_FILES} down --volumes --remove-orphans

.PHONY: docker-start
docker-start:
	$(V)docker compose ${COMPOSE_FILES} up -d

.PHONY: docker-stop
docker-stop:
	$(V)docker compose ${COMPOSE_FILES} down

.PHONY: docker-clear
docker-clear: docker-down
	$(V)rm -rf ./volumes
	$(V)rm -rf ./logs

.PHONY: recreate-service
recreate-service:
ifeq ($(DEBUG),1)
	$(V)echo "Debug mode is active"
	$(eval COMPOSE_FILES += $(COMPOSE_DEBUG_FILE))
	$(eval BUILD = --build)
endif
	$(V)echo "Recreating service ${SERVICE}"
	$(V)docker compose ${COMPOSE_FILES} up -d ${BUILD} --renew-anon-volumes --force-recreate ${SERVICE}

.PHONY: setup-ssl
setup-ssl:
ifeq (, $(shell which mkcert))
	$(error "Please install mkcert, follow https://github.com/FiloSottile/mkcert#installation")
endif
ifeq ($(wildcard ./etc/nginx/ssl/.*),)
	$(V)mkcert -install
	$(V)test ./etc/nginx/ssl/ssl.key || echo "not exists" && mkdir -p ./etc/nginx/ssl && mkcert -key-file ./etc/nginx/ssl/ssl.key -cert-file ./etc/nginx/ssl/ssl.crt *.n8n.test
	$(V)echo -e "\033[0;31mDon't forget to restart your browser\033[0m"
	$(V)sleep 5
endif
