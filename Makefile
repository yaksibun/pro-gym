# Pro Gym — common commands.
#   make run            pick the device from a list (uses env.json when it exists)
#   make run DEVICE=ios skip the list (see: flutter devices)
#   make build          release web build in build/web
#   make check          analyze + tests

ENV_FILE ?= env.json
DEVICE   ?=
DEFINES  := $(if $(wildcard $(ENV_FILE)),--dart-define-from-file=$(ENV_FILE),)
# No DEVICE: flutter asks which connected device to use.
DEVICE_ARG := $(if $(DEVICE),-d $(DEVICE),)

# Telegram bot (Supabase Edge Function). Needs the Supabase CLI and `supabase login`.
SUPABASE_REF ?= xbrucpssteoroaqfvnvt
BOT_ENV      ?= supabase/functions/.env
BOT_URL      := https://$(SUPABASE_REF).supabase.co/functions/v1/telegram-bot

.DEFAULT_GOAL := help
.PHONY: help run run-demo build build-web build-apk build-ios test analyze check l10n icons clean \
        bot-setup bot-secrets bot-deploy bot-webhook bot-cron-sql bot-status

help: ## Show this list
	@grep -E '^[a-zA-Z0-9_-]+:.*## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*## "}; {printf "  make %-13s %s\n", $$1, $$2}'

run: ## Run the app (Supabase keys from env.json if present)
	flutter run $(DEVICE_ARG) $(DEFINES)

run-demo: ## Run without Supabase keys
	flutter run $(DEVICE_ARG)

build: build-web ## Release build for the web (build/web)

build-web: ## Release web build
	flutter build web --release $(DEFINES)

build-apk: ## Release Android APK (build/app/outputs/flutter-apk)
	flutter build apk --release $(DEFINES)

build-ios: ## Release iOS build without code signing
	flutter build ios --release --no-codesign $(DEFINES)

test: ## Unit tests
	flutter test

analyze: ## Static analysis
	dart analyze

check: analyze test ## Analyze and test

l10n: ## Regenerate translations from lib/l10n/*.arb
	flutter gen-l10n

icons: ## Redraw assets/brand/*.png and regenerate every app icon
	flutter test tool/brand/generate_brand_assets_test.dart
	dart run flutter_launcher_icons

clean: ## Remove build output and fetch packages again
	flutter clean
	flutter pub get

bot-setup: bot-secrets bot-deploy bot-webhook bot-cron-sql ## Telegram bot: everything below in order

bot-secrets: ## Upload bot secrets from supabase/functions/.env
	@grep -q '^TELEGRAM_BOT_TOKEN=[0-9]\+:' $(BOT_ENV) || { echo "Put the @BotFather token in $(BOT_ENV) first."; exit 1; }
	supabase secrets set --remote=$(SUPABASE_REF) --env-file $(BOT_ENV)

bot-deploy: ## Deploy the telegram-bot Edge Function
	supabase functions deploy telegram-bot --remote=$(SUPABASE_REF) --no-verify-jwt --use-api

bot-webhook: ## Point Telegram at the bot and set its command menu
	@set -a; . ./$(BOT_ENV); set +a; \
	curl -s "https://api.telegram.org/bot$$TELEGRAM_BOT_TOKEN/setWebhook" \
	  --data-urlencode "url=$(BOT_URL)" \
	  --data-urlencode "secret_token=$$TELEGRAM_WEBHOOK_SECRET" \
	  --data-urlencode 'allowed_updates=["message"]'; echo; \
	curl -s "https://api.telegram.org/bot$$TELEGRAM_BOT_TOKEN/setMyCommands" -H 'content-type: application/json' \
	  -d '{"commands":[{"command":"qr","description":"QR kodim / Мой QR-код"},{"command":"start","description":"Telefon raqamni yuborish / Отправить номер"}]}'; echo

bot-cron-sql: ## Write supabase/.local/telegram_cron.sql (paste it into the SQL Editor)
	@mkdir -p supabase/.local
	@set -a; . ./$(BOT_ENV); set +a; \
	sed -e "s/__SUPABASE_REF__/$(SUPABASE_REF)/" -e "s/__CRON_SECRET__/$$CRON_SECRET/" \
	  supabase/telegram_cron.template.sql > supabase/.local/telegram_cron.sql
	@echo "Paste supabase/.local/telegram_cron.sql into Supabase → SQL Editor and run it."

bot-status: ## Show Telegram's view of the webhook (errors, pending updates)
	@set -a; . ./$(BOT_ENV); set +a; \
	curl -s "https://api.telegram.org/bot$$TELEGRAM_BOT_TOKEN/getWebhookInfo"; echo
