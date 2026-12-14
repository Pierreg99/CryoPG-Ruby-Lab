# Web frameworks / Web-Frameworks
| Framework | Architecture | Lab |
|---|---|---|
| Rails | Integrated MVC, conventions, Active Record | [Rails](../apps/rails/config.ru) |
| Sinatra | Minimal route DSL, choose libraries | [Sinatra](../apps/sinatra/config.ru) |
| Hanami | Slices, dependency injection, explicit boundaries | Compare its architecture; no Hanami runtime in this lab |
| Hotwire | Turbo HTML-over-the-wire, Stimulus controllers | [Turbo Stream response](../apps/rails/app/controllers/health_controller.rb) |
The Turbo endpoint emits a real stream response; a browser client still needs Turbo installed. The protocol is tested without browser JavaScript. / Der Turbo-Endpunkt liefert das Stream-Format; eine Browser-Integration benötigt noch Turbo.
Action Cable echo is local only; it is not an authenticated public service. / Echo-Kanal nur lokal verwenden.
GraphQL: POST JSON to [Rack application](../apps/graphql/config.ru) with query "{ health version }".
Thor: compare its command declarations/help with the minimal CLI in [exe](../exe/cryo-ruby).
Hanami: https://hanamirb.org/ — exercise: compare a slice with the Rails controller; do not claim a Hanami deployment.
