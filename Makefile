deploy:
	docker compose down -v && docker compose up -d

start:
	docker compose start

stop:
	docker compose stop