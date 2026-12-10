# Source tool inventory — P1 partial, 2026-12-08

The tool catalog imports the immutable Simple release/1.0.0 source revision
3274b7b3ad0d9217a4937603744350cbc17b3aae. Run
`sh scripts/import_tool_catalog.sh <local-simple-checkout> <revision>` to
refresh it intentionally. The SDN snapshot retains the product-manifest and
CLI-registry blob IDs. A daily site regeneration consumes the pinned snapshot,
not a moving checkout or arbitrary downloads.

- 11 products from `config/tools/products.sdn`, including the compiler
  and external SPipe adapter.
- 146 distinct root commands from `src/app/cli/command_registry.spl`.
- DevHub's standalone wrapper from `bin/devhub`.

Products and root command topics have distinct stable IDs: a package may
supply more than one command. A root command receives a package hint only
when its declared entrypoint exactly matches a product manifest entry.
All nonempty declared entry paths resolve at the source pin, except the
external SPipe adapter, whose gitlink is recorded separately. The DevHub
wrapper source exists; its installed runtime is not asserted.

The generated catalog contains 158 source tool routes and a tools index,
joined to the Simple parent project. Source usage is shown as unexecuted,
not as an installation command. No product page claims package availability,
platform qualification or actual themed product media. Every local navigation
and stylesheet link in the 182 generated HTML pages resolves. Portable tests
exercise malformed/duplicate identities and additions/retirements without
deleting manually authored pages.

This is not the final installed tool denominator. Reconcile package manifests,
entrypoints actually present in each admitted SDK profile, canonical aliases,
standalone host tools and each other project's tools before P1 is complete.
The first 56-site-image project baseline is historical; the extended visual
runner now includes the tools index and all source tool detail routes.
