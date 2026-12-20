## Framework: FastAPI

### Architecture

- Follow Onion Architecture.

### Routers

- Routers should define routes and connect them to controllers.
- Routers should contain no business logic.

### Controllers

- Controllers should validate requests and call services.
- Controllers should contain no business logic.

### Dependencies

- Dependency methods should live in their own files.

### Authorization

- For authorization, use Policy classes similar to the policy pattern used by Ruby on Rails.

### Naming

- Use filenames such as `_router.py`, `_models.py`, `_service.py`, `_controller.py`, etc.

### Request state

- When user authentication exists, `request.state.user` should contain the authenticated user information.
- When multi-tenancy exists, `request.state.tenant` should contain the current tenant information.
