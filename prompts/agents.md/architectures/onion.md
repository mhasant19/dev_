## Architecture: Onion

Dependencies should point inward toward the domain and application core. Inner layers must not depend on outer infrastructure or presentation implementations.

### Layers

| Layer | Responsibilities |
| --- | --- |
| Domain | Domain entities, value objects, domain exceptions, domain services, domain repository abstractions |
| Application | Application services, commands, queries, DTOs, application interfaces, application exceptions |
| Infrastructure | ORM models, repository implementations, database persistence, external integrations, background tasks, caching, security integrations, telemetry |
| Presentation | HTTP routers, request/response schemas, dependencies, API controllers |

### Structure example

The following is an example Onion Architecture structure. Adapt it to the actual project rather than blindly copying it.

```
src/
    main.py

    modules/
        users/
            domain/
                entities/
                value_objects/
                exceptions.py
                services.py
                repositories.py

            application/
                commands/
                queries/
                dto.py
                interfaces.py
                exceptions.py

            infrastructure/
                persistence/
                integrations/
                tasks/
                cache.py

            presentation/
                api/
                    v1/
                        router.py
                        schemas.py
                        dependencies.py

        orders/
            domain/
            application/
            infrastructure/
            presentation/

        notifications/
            domain/
            application/
            infrastructure/
            presentation/

    shared/
        domain/
            entity.py
            value_object.py
            events.py
            exceptions.py

        application/
            command.py
            query.py
            result.py
            interfaces/

        infrastructure/
            background_jobs/
            cache/
            integrations/
            logging/
            persistence/
            security/
            telemetry/
            tenancy/

    bootstrap/
        application.py
        dependencies.py
        lifecycle.py
        middleware.py
        routes.py

    config/
        settings.py
        database.py
        logging.py
        telemetry.py

tests/
    unit/
    integration/
    functional/
    fixtures/
    conftest.py
```
