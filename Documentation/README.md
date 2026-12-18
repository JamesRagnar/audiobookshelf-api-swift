# Integration Guides

`AudiobookshelfAPI` describes server requests, payloads and service events. Start with requests for
HTTP integration, or sockets for realtime updates.

- [Architecture](architecture.md): package layout and the boundaries between this package, transport and your app.
- [Requests](requests.md): executing interfaces, supplying credentials and consuming response bodies.
- [Compatibility](compatibility.md): server availability, behavior differences and runtime version checks.
- [Sockets](sockets.md): authentication readiness, event delivery and session lifecycle.
- [Media progress](media-progress.md): combined audio/ebook records and partial-write semantics.
- [Migration](migration.md): adapting consumers of earlier Swift API shapes.

For source conventions and local checks, see [Contributing](../CONTRIBUTING.md).
