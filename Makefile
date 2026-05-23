include .env


.PHONY: postgres-up postgres-down clean-up-data migrate-create migrate-up migrate-down

postgres-up:
	@sudo docker-compose up -d property-manager-postgres 

postgres-down:
	@sudo docker rm -f property-manager-postgres
	@sudo docker-compose down
clean-up-data:
	@read -p "Вы уверены, что хотите удалить все данные из базы данных? (y/n) " answer; \
	if [ "$$answer" = "y" ]; then \
		echo "🧹 Удаление контейнера и данных..."; \
		sudo docker-compose down ; \
		sudo rm -rf ./out ; \
		echo "✅ Все данные из базы данных удалены."; \
	else \
		echo "❌ Операция отменена. Данные не удалены."; \
	fi
port-forward:
	@sudo docker-compose up -d port-forwarder
port-forward-stop:
	@sudo docker-compose down port-forwarder
migrate-create:
	@if [ -z "$(seq)"] ; then \
		echo "Пожалуйста, укажите имя миграции. Например: make migrate-create seq=create_users_table"; \
	else \
		sudo docker-compose run --rm property-manager-migrate create -ext sql -dir ./migrations/ -seq $(seq); \
	fi

migrate-up:
	@make migrate-action action=up
migrate-force:

migrate-down:
	@make migrate-action action=down

migrate-action:
	@sudo docker-compose run --rm property-manager-migrate -path ./migrations -database "postgres://$(POSTGRES_USER):$(POSTGRES_PASSWORD)@property-manager-postgres:5432/$(POSTGRES_DB)?sslmode=disable" $(action)
