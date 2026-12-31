# Composition Analysis

> Inspect how the application is assembled: who selects implementations,
> whether the composition root does anything else, how routes are
> assembled, whether features navigate to each other through contracts, and
> whether layers point inward. Covers rules R3, R4, R5 and R8 and
> anti-patterns AP2 and AP3.

---

Goal: Decide, with file-level evidence, whether composition is substitutable
and lean, and whether navigation or layering couples modules behind the
dependency rules' back.

INPUT (artifacts in `reports/.artifacts/architecture-audit/`):
- `data/module_map.tsv`, `data/module_edges.tsv`, `data/metrics.json`, and
  the step 1 and step 2 artifacts (`step_*_module-map.md`,
  `step_*_dependency-graph.md`). If they are missing, say so in the
  artifact and work from the repository alone; do not invent module roles.
- `architecture-standard.md`, in the same directory as this file: rules
  R3, R4, R5, R8, anti-patterns AP2, AP3, and the stack notes in section
  10.

READ-ONLY DISCIPLINE:
- Never modify the audited repository. Read and search its source and the
  artifacts with `grep`, `cat`, `head`, `wc`, `awk` and `python3`; write
  only the artifact below.

## 1. Implementation selection (R4)

Find how dependencies are constructed and handed out, and record the
mechanism with its file and line:
- **Constructor injection from the root**: providers, bindings or
  constructor calls in the entry point or a wiring module (`main*`,
  `bootstrap*`, `app.*`, `di/`, `injection*`, `container*`, `Startup`,
  `Program`).
- **Framework-native injection**: Riverpod providers with root overrides,
  `injectable`/`get_it` modules (including per-package micro-packages),
  Angular or NestJS modules and providers, Spring, .NET
  `IServiceCollection`, Hilt or Dagger modules.
- **Service locator lookups**: `GetIt`/`getIt`/`locator`, `Injector`,
  `Container` lookups, `inject(`, module-level singletons imported across
  modules. A lookup of what the root binds (an interface, or a class the
  root constructs and provides), or of a provider the root can override,
  through a locator or scope the root configures (get_it, `provider` or
  `flutter_bloc` scopes such as `RepositoryProvider` and `BlocProvider`
  with `context.read` or `context.watch`, Riverpod's `ref`) conforms to
  R4.

R4 does not require every registration to sit in the root. A feature may
export its own registration module, and providers declared next to their
code conform, as long as the root and tests can replace every dependency a
feature consumes without editing the feature. Count these **R4 violation
sites**, each with file and line, in any module other than the composition
root. One site is one (file, reached type) pair of one kind below, however
many calls the file makes: ten calls of `Foo.instance` in one file are one
site, the same calls in two files are two, and a file that reaches
`Foo.instance` and also constructs `BarImpl(` has two. The reached type is
the class constructed, reached, looked up or registered, or the variable
for a top-level global. For functions over a hidden module-level instance
it is that instance, however many of the functions the file calls. The root constructing, reaching, looking up or registering
implementations is how it selects them, and is never a site.
- constructing another module's implementation (`SomeRepositoryImpl(` or a
  client constructor called from a feature that does not own it); a
  default value the root or a test can replace (an optional constructor
  parameter) is not a site;
- reaching another module's static singleton: `Foo.instance`,
  `Foo.shared`, a factory that returns one shared instance, static methods
  over a hidden static instance (`Foo.show(...)`), or a top-level mutable
  global. Static helpers that hold no state are not singletons. The
  locator itself (`GetIt.I`, `GetIt.instance`) is not one, and neither is
  a singleton of the framework or platform (`WidgetsBinding.instance`);
- looking up another module's implementation type where the root binds
  an interface for it;
- registering another module's bindings: providing, again and in its own
  scope, an instance another module owns.

If there is no injection mechanism at all and features construct their own
collaborators, say so: C1 scores that as 0.

## 2. Composition root contents (R5, AP2)

For every `root` row in `data/module_map.tsv`:
- List its files with line counts. A **wiring file** is a handwritten
  root file that does at least one of these, whatever it is called:
  creates or obtains an instance (a constructor call, `X.instance`,
  `getInstance()`, `await X.create()`) and passes it to code that is not
  the framework's (a provider, a locator registration, a registration
  module, another app object's constructor, the app builder); registers
  bindings; or is a scope widget that provides or overrides at least one
  instance (an empty `ProviderScope` does not). **Start-up
  configuration** is not wiring: initialising a vendor SDK with its
  options (crash reporting, monitoring, analytics), framework setters,
  observers and hooks (`Bloc.observer = ...`, error and zone handlers),
  logging, platform and system-UI set-up, reading the environment or
  flavour, and `runApp(App())` itself. Route definitions alone do not
  make a file a wiring file (C3 scores route assembly), but any other
  wiring act in it does. A file holding one wiring act is a wiring file:
  cite the `file:line` of one act for each wiring file, and for each
  handwritten root file over 500 lines that is not one, say that none
  exists. Name the largest wiring file and its line count.
- A **binding** is an instance made available to other code: a provider,
  a locator registration, a module binding. Constructing an object is not
  registering it. Find the handwritten wiring file that registers the most bindings, and
  count how many features' bindings it registers itself (rather than
  including a per-feature registration module); shared bindings do not
  count toward it. Generated wiring
  (injectable's `*.config.dart` and the like) is left out: its
  registrations are declared next to the code they bind.
- List each **non-composition file** inside the root: product logic, or
  shared widgets, localisation, assets or services meant for other
  modules. Configuration only the root uses to start the application (the
  theme or shell it hands the framework, environment and startup setup) is
  composition, not a site. A unit holding composition and other code that
  step 1 mapped to the root is a site.
- **Mixed directories**: take `rootMixedDirectories` from `metrics.json`.
  Each directory that directly holds handwritten files of the root and of
  other modules mixes them, and its smaller side (`siteFiles`) is the site
  set: the files that must move to separate the roles. A module in a
  directory of its own is not a site, wherever that directory sits.
  The script sets aside package markers and index files by name
  (`indexFiles`): put back each one that holds more than re-exports or
  package marking (an entry point, an app factory such as Flask's
  `create_app` in `__init__.py`). Each entry carries its `directory` and
  that directory's `rootFiles` and `otherFiles` counts, as `directories`
  counts them (without the index files and the `--fixed-location` files); a put-back file adds one to the side of its module (the root's
  side for a root file), also in a directory that was not listed as mixed.
  Remove any other file on either side
  that only re-exports (a Dart barrel). Recount the smaller side after
  either change (the other modules' side on a tie), say so, and use the
  recount from here on.
- **Imported only by the root**: for each module in `rootOnlyImported`,
  judge each file as a root file is judged. A file holding product logic
  is a site: it is the root's product logic under another label. Not
  sites: composition content (a theme or shell only the root uses), an
  implementation of an interface declared in another module that the root
  binds, and every file of a module a root file re-exports to other
  modules (its importers are imports of the root already).
- Count the **imports of the root from outside it**: one per importing
  file and imported root file. `rootImports.sitesOutsideMixedDirectories`
  already leaves out importing files in `siteFiles`; also leave out those
  whose importing file you counted as imported only by the root (take
  them from `data/module_edges.tsv`). When your recount changed the site
  files, count the imports of the root from `data/module_edges.tsv`
  against the recounted site files instead.

**C2 sites** = the union of non-composition files in the root,
mixed-directory sites and files counted as imported only by the root,
each file once (a file in two of these sets counts once), + imports of
the root from outside it. Where the code sits counts here; what a shared,
global-service, foundation or contract module holds is judged under AP1,
wherever it sits.

AP2 signals (standard section 6), each present or absent with evidence:
`rootShare` in Risk (over 25 %); a handwritten wiring file, as defined
above, over 500 lines; one handwritten wiring file registering the
bindings of more than five features. A file with no wiring act
(start-up configuration only, or a shell that provides no instance) is
never a size signal, however long.

## 3. Route assembly (R4)

Find where the route tree, URL configuration or HTTP route registration is
built (`GoRouter(`, `MaterialApp(routes:`, `createBrowserRouter`,
`<Routes>`, Angular `RouterModule.forRoot`, Django `urlpatterns` with
`include()`, Express or NestJS routers and modules).
- Is there one place, in a root module, that assembles the tree from
  per-feature groups?
- Does any feature assemble another feature's routes (a route file in
  feature A that imports feature B's routes)? List each case with file and
  line.
- **Not applicable** when the framework derives routes from the file system
  (Next.js `app/` or `pages/`, Nuxt, SvelteKit, Expo Router) or the product
  has a single route. Record which, and why.

## 4. Navigation between features (R3, AP3)

- **Contracts**: list the contract modules that carry route keys, typed
  locations or path templates (neutral modules or features' API modules),
  with paths. A typed route class that also builds the screen is a
  binding, not a contract.
- **Screen imports**: from `data/module_edges.tsv`, take each row whose
  source role and target role are both `feature`, whose source and target
  modules differ, and whose target file is a screen, page, route or
  navigation file (names such as `*_page.*`, `*_screen.*`, `*Page.*`,
  `*Screen.*`, `*routes*`, `*route*`, `navigation/`, `pages/`,
  `screens/`). When features import each other through barrels, the
  target file is the barrel: read what the importing file uses from it,
  and count the edge when that is a screen, page or route. Confirm a
  sample by opening the importing line. Record the count, up to ten
  examples, and their share of all file-level feature-to-feature edges
  (with none, write "0 of 0"). Of these, also count the edges whose only
  use is a route path, a route class or a navigation call: contracts
  alone remove them, and the remediation plan needs that number. These
  edges are AP3 evidence; I1 already scores them.
- **Literal route sites**: route-like string literals (`'/`-prefixed paths
  or route names, including interpolated ones that write a path segment
  out, such as `'/orders/$id'`) passed to a push, go, navigate,
  redirect or link call in any module that is not a contract module. A
  path built only from constants (`'${A.path}/${B.path}'`) is not a
  literal; record where those constants are declared. The router's own
  configuration is a binding, not a site: route definitions
  (`GoRoute(path: ...)` and the like), redirects and error routes declared
  with it; note whether bindings reuse the contract's constants. Record
  the count and up to ten examples. This is what I4 scores.
- **Object arguments**: note navigation calls to another feature's screen
  that pass a whole object (`extra:`, navigation state) where R3 asks for
  a primitive identifier, with file and line; they are R3 findings, not
  I4 sites.
- **Compact profile**: also record whether the route names or paths are
  declared in one contract file that is not in the root, and which; I4
  scores that instead of per-feature contracts.
- **Not applicable** when features do not navigate to each other (a
  backend, a single-flow app) or there are fewer than two features: I4 is
  then not assessed. AP3 is not applicable only with fewer than two
  features; otherwise its route-assembly signal still applies. Record what
  you saw anyway, for the remediation plan.

AP3 signals: screen or route imports between features; a feature
assembling another feature's routes; literal route sites outside contract
modules.

## 5. Layering and containment (R8)

Within feature modules, look for edges that skip or reverse layers:
- presentation files (views, pages, screens, widgets, components)
  importing data sources, API or storage clients, or transport models
  directly;
- state holders (BLoC, store, view model, controller) importing clients or
  data sources instead of repositories;
- data or domain files importing presentation.

Then check containment of the outside world. `externalImportsByModule` in
`metrics.json` maps each module to the packages it imports, each with a
file count and an example site; `platformImportsByModule` maps it to the
platform libraries it imports, with a count (for Dart: `dart:io`,
`dart:html`, `dart:ffi`, JS interop). Keep the packages that are vendor SDKs as standard R8 defines
them (clients for a backend, authentication, analytics, crash reporting,
payments, storage or push messaging), HTTP clients and platform APIs;
general-purpose libraries, the UI framework and UI-widget packages are
not. A plugin that reaches an operating-system capability (files,
camera, location, sharing, opening URLs) is a platform API. A
**containment site** is one (module, package) pair in which the module
imports such a package from code other than the composition root, a
foundation module, a global-service implementation or a data layer (the
feature's own, which is the code its state reaches through a repository
or an interface: data sources, clients and adapters; or a shared-domain
module of repositories or adapters); open the
importing files (`grep` for the package within the module) to decide
which layer they sit in.

Those two maps record the direct imports of each file and do not follow
exports. A module that imports a barrel or another file re-exporting a
kept package reaches the package as if it imported it, so list the
re-exports too. `grep` every module's files for a statement that
republishes a kept package (an export directive naming it, `export ...
from`, or the stack's equivalent: in Python, a package `__init__.py`
importing names from the package, or a module listing them in
`__all__`; in TypeScript or JavaScript also an import followed by a
separate `export { name }`, `export default` or `module.exports =` of the
imported name), and keep the files found. A plain `import` that the file
only uses is not a re-export. Take each
one's importers from `data/module_edges.tsv` (rows whose target file it
is, with their modules). When an importer itself re-exports the kept file
(an export directive, `export ... from`, or the Python form above, naming
it), keep that importer
too and take its importers in turn, until no new file is kept: an exempt
barrel passes the package on, it does not end the chain. An importer in
code the exemptions above do not cover is a containment site for that
package, counted once per (module, package) pair, also when the module
imports the package directly or through several files, and not for an
edge already counted as a layering site, or one whose `module_edges.tsv`
status is a violated rule (R1, R3, R5, R7), which I1, S4 and C2 score. Record the re-exporting file,
the package and one importing `file:line`.

For the layer direction, use `data/module_edges.tsv`: every row already
carries its source and target modules and roles, and same-module edges
have status `internal`. The file carries no layers: classify each file of
a feature by its directory and name (`view/`, `widgets/`, `*_page`,
`bloc/`, `cubit/`, `repository`, `data_source`, `models/` and the like),
and confirm by reading it. A **layering site** is one file-level edge against
the layer direction. Confirm each reported site by reading the line.
Report the count per kind and every site (or the first ten per kind if
there are more). Layering sites plus containment sites are the R8 site
count I5 scores.

## ARTIFACT SAVE (mandatory)

Write `reports/.artifacts/architecture-audit/step_03_composition-analysis.md`:
- **Implementation selection**: mechanism, R4 violation sites by kind
  (count and examples), or "no injection mechanism".
- **Composition root**: files and sizes, each wiring file with the
  `file:line` of one wiring act, each root file over 500 lines that is not
  a wiring file, largest wiring file, the most features one wiring file
  registers, non-composition files, mixed directories (each with both
  counts and the site files), the modules imported only by the root and
  the files counted from them, files importing the root, C2 site total,
  AP2 signals present/absent.
- **Route assembly**: where, by whom, cross-feature assembly cases, or
  "Not applicable" with the reason.
- **Navigation**: contract modules (paths or "none"), screen imports
  between features (count, share of feature edges, examples), literal
  route sites (count, examples), AP3 signals present/absent, or "Not
  applicable" with the reason.
- **Layering and containment**: R8 violations by kind with sites, and the
  total; the containment sites reached through a re-export, each with the
  re-exporting file, the package and the importing `file:line`.

If the runner gave you a different artifact path for this step, write the
artifact there instead.
