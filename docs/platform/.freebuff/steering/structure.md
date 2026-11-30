# Structure
apps/{customer,staff}/lib/features/<feature>/{data,domain,presentation}; packages/{core,money,l10n,api_client,auth,design_system,data_cache,observability,testing}; config/{dev,staging,prod}.json; docs/{platform,customer-app,staff-app}.
Dependency rules are in docs/platform/design/02-architecture.md and enforced by tool/check_boundaries.dart.
