# Configtp

This project was generated using [Angular CLI](https://github.com/angular/angular-cli) version 21.2.3.

## Development server

To start a local development server, run:

```bash
ng serve
```

Once the server is running, open your browser and navigate to `http://localhost:4200/`. The application will automatically reload whenever you modify any of the source files.

## Protheus integration

The cadastro screen posts to `/api/zx5`.

For local development, `ng serve` uses [proxy.conf.json](proxy.conf.json) to forward `/api/*` to your Protheus AppServer REST endpoint.

Default proxy target (adjust to your Protheus host/port):

```json
http://localhost:4044/rest/cfgzx5api
```

This maps `/api/*` requests to the CFGZX5API REST endpoint. Adjust this target in [proxy.conf.json](proxy.conf.json) to match your environment.

The AdvPL source for the ZX5 inclusion API is available in [.protheus/src/CFGZX5API.PRW](../.protheus/src/CFGZX5API.PRW).

Publication notes:

```text
1. Compile CFGZX5API.PRW in the Protheus environment.
2. Publish the REST service in the AppServer.
3. Ensure the HTTPURI/REST setup points to /rest.
4. Configure PrepareIn in the AppServer for the company/branch/module that should receive the request.
5. Start the Angular app and test POST /api/zx5 from the cadastro screen.
```

Expected REST endpoint after publication:

```text
http://<appserver>:<port>/rest/cfgzx5api/api/zx5
```

When using `ng serve`, the proxy automatically forwards `/api/zx5` to this endpoint.

## Code scaffolding

Angular CLI includes powerful code scaffolding tools. To generate a new component, run:

```bash
ng generate component component-name
```

For a complete list of available schematics (such as `components`, `directives`, or `pipes`), run:

```bash
ng generate --help
```

## Building

To build the project run:

```bash
ng build
```

This will compile your project and store the build artifacts in the `dist/` directory. By default, the production build optimizes your application for performance and speed.

## Running unit tests

To execute unit tests with the [Vitest](https://vitest.dev/) test runner, use the following command:

```bash
ng test
```

## Running end-to-end tests

For end-to-end (e2e) testing, run:

```bash
ng e2e
```

Angular CLI does not come with an end-to-end testing framework by default. You can choose one that suits your needs.

## Additional Resources

For more information on using the Angular CLI, including detailed command references, visit the [Angular CLI Overview and Command Reference](https://angular.dev/tools/cli) page.
