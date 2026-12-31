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
root: the root constructing, reaching, looking up or registering
implementations is how it selects them. "Another module" is a module of
this repository; a shared instance of a vendor package or plugin is judged
by containment (section 5), not here. One site is one (file, reached type)
pair of one kind below, however many calls the file makes: ten calls of
`Foo.instance` in one file are one site, the same calls in two files are
two, and a file that reaches `Foo.instance` and also constructs `BarImpl(`
has two. The reached type is the class constructed, reached, looked up or
registered, the variable for a top-level global, or the hidden instance
behind static or module-level functions, however many of them the file
calls.
- constructing another module's implementation: its repository, service,
  client, use case or state holder. A stateless value, codec or helper, a
  helper that takes all it needs as arguments, and a default the root or a
  test can replace (an optional constructor parameter) are not sites;
- reaching another module's static singleton: `Foo.instance`,
  `Foo.shared`, a factory that returns one shared instance, static methods
  over a hidden static instance (`Foo.track(...)`), or a top-level mutable
  global. Static code that holds no state, or whose state only tests or a
  debug build can change (a frozen clock, a flag override), is not a
  singleton. The locator itself (`GetIt.I`, `GetIt.instance`) is not one,
  and neither is a singleton of the framework or platform
  (`WidgetsBinding.instance`). A class that uses a **mixin or base class**
  which reaches such a singleton, itself or through what it extends, is a
  site in the file of that class, with the singleton as the reached type,
  unless the singleton is its own module's: the mixin must not hide it. The
  file of the mixin is one too when the singleton belongs to another module
  than the mixin's;
- looking up another module's implementation type where the root binds
  an interface for it;
- registering another module's bindings: itself writing the creation or
  registration of a service, repository or state holder that another
  module implements. Not sites: placing what the owner exports for this (a
  provider widget, a registration module, a factory that builds a new
  object), because the owner still builds it; a module's own
  implementation of an interface another module declares; and passing on,
  or providing again (`BlocProvider.value`, `RepositoryProvider.value`), an
  instance read from a scope the root mounts or configures.

Two kinds of code are never a site, whether constructed, looked up or
reached by a static call, an extension method, a wrapper or a mixin,
because they return nothing the caller depends on:
- a **logger**: it only records messages for developers, also when it
  forwards them to a crash reporter. An analytics or crash-reporting client
  itself is not a logger;
- a **UI-kit helper that only shows or draws something** (a toast, an
  overlay, an image with its cache), also when it keeps hidden static
  state.

A static holder of user data, a session, settings or a clock that
production code sets stays a site.

One act counts under the first kind that fits: a provider that constructs
`BarImpl(` is one site, the construction, and not a registration as well.

If there is no injection mechanism at all and features construct their own
collaborators, say so: C1 scores that as 0.

**White-label** (only when step 1 lists builds of several brands): search
the handwritten files of every module except the root and those in
`rootOnlyImported` once for the brand identifiers step 1 recorded (`grep -rni`). A **brand hit** is code that
names a brand or branches on which one it runs in: a literal, an enum
value, a condition, an asset path, an application ID in a literal. Not
hits: comments, import paths and the names of source packages, a class or file name that only carries the name as a
prefix, a word that merely contains the identifier, and a type that
declares what a brand can set without naming one. Record
each hit with file and line, or "none". Hits are checked and not scored:
naming a brand adds no site to C1, C2 or any other check, and removes
none. Code that is a site for another reason stays one:
`BrandConfig.instance.brand == Brand.acme` in a feature is a C1 site for
the singleton it reaches, and a brand hit too. Hits alone make R4 Partial.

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
- List each **non-composition file** inside the root: every handwritten
  file that meets one of the tests in "Composition or site?" below, with
  the line and the lowest-numbered test it meets. A unit
  holding composition and other code, which step 1 mapped to the root, is
  judged by the same tests.
- List each **product rule without state** in the root, or in a module
  only the root imports, with file and line, apart from the sites (same
  section): it is a finding that costs no points.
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
  judge each file by the same tests. A file that meets one is a site: it
  is the root's own code under another label. Not sites: composition
  content (a theme or shell only the root uses); an implementation of an
  interface declared in another module that the root binds, with the
  files of its module that only such implementations use (data sources,
  clients, transport models, mappers), here also when they keep state or
  reach stored or remote data; and every file of a module a root file
  re-exports to other modules (its importers are imports of the root
  already).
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

### Composition or site?

Judge a file by what its code does, never by its name or directory.

**Set aside first.** This code is composition, whatever the tests say:
- **Start-up code**: code that runs up to and including the first `runApp`
  (in other stacks the first render call, or the server's first listen), the observers, error
  hooks, logging and SDK options it installs, with the state inside them, and the theme and title the
  root hands the framework. Code the root calls later is not start-up. This
  is for C2 only: a product rule without state is still listed, and what
  AP2 calls wiring is defined above.
- **Brand values** (white-label builds only): the values of a brand (name,
  colours, asset paths, addresses, keys, which features are on) that the
  root declares or picks for the build and hands to other modules,
  whenever it does so. They meet no test, and picking them by brand is no
  product rule. Any other text, state or widget is judged as usual.
- **Adapters**: a class or function, an inline callback included, that
  implements an interface or fills a callback declared in another module
  of the repository, when it only calls other modules and converts between
  their types. One that picks a text to show stays an adapter; one that
  keeps state (test 1) or reaches data itself (test 2) is not one. A
  callback the framework or a library declares (a listener, a builder)
  makes no adapter. A widget that fills a slot is an adapter only when it
  draws no text of its own; otherwise test 3 judges it.
- **Development code**: code only a debug or development build reaches.
  Cite the guard in the code that keeps it out of a release, or the build
  configuration that shows no release uses its entry point; a name, a
  comment or a directory is not a guard. One line a release can reach that
  meets a test makes the file a site.

The file is a **site** when the rest of it does any of these:
1. **Keeps state outside a widget**: it declares a class, or a top-level or
   static variable, whose value changes after construction. State in a
   widget's own `State` (or the framework's equivalent) is not this, but a
   static or top-level value that changes is, also when it is declared
   beside the `State` or in a mixin on it. Not counted: an instance
   assigned once, unless it is itself a holder of changing values (a
   notifier, a state provider, a store, a subject, a collection that is
   added to); a subscription, timer or controller kept only to cancel or
   dispose it; the router and its keys; the service locator or injection
   container the root configures; a private flag that only says a
   call is in flight or must be followed by another; a notifier that only
   makes the router run its redirects again.
2. **Reaches stored or remote data itself**: it reads or writes a stored
   value by its key, reads or writes a file, queries a database, or sends
   or fetches data through an HTTP or vendor client (an analytics event or
   a push token included), also in a callback the root hands to another
   object. Not this: constructing or opening a client, box
   or database that it only binds or hands on, also in a lazy factory;
   receiving a push message or a link; calling a repository or service
   another module offers.
3. **Shows product text**: it chooses a text the user sees, literal or
   localised, whether its own widget draws it or it hands the string to
   another module's toast or dialog. A text it receives and only passes
   on (a push payload) is not chosen. A shell, slot, theme, scope or overlay
   that only places widgets other modules declare is not this, and neither
   is a **technical screen** (below).
4. **Declares a product type**: an entity, value, event or enum about the
   product that another file uses. Configuration and environment types and
   route classes are not product types.
5. **Serves other modules**: it declares a shared widget, localisation,
   asset or service that modules outside the root use.

A file that meets none is composition: a list of routes, a table from links
to routes, per-environment values and timeouts, and a guard or redirect
that only reads a ready answer another module offers (signed in, onboarding
done, a flag) and returns "allow" or a destination. A guard that compares
product values itself (a role, a plan, an amount) meets no test either, but
its condition is a product rule (below).

A **technical screen** is a page, dialog, banner, cover or badge about the
application itself, not about the product. All three hold for it:
- what brings it up is a tester or one of these conditions, and the list is
  closed: an address with no route, a failed start, an uncaught error, no
  network connection, a service that is down or under maintenance, code or
  the application still loading, an unsafe or unsupported device or
  version, the screen being captured or the app sent to the background, the
  build or environment it runs in;
- its text states that condition or shows diagnostics (build, environment,
  logs), and names nothing of the product but the application;
- it reads no product data, and its only actions, if any, are technical:
  retry, close, return to the start, open the system settings or the app
  store, copy or send diagnostics. Logging out is not technical.

So a 404 page, a placeholder on an unsafe device, a cover over a captured
screen and an environment badge are technical screens. A welcome, sign-in,
home, about, consent, offer or empty-list screen is not, and neither is a
404 page that offers products or a navigation bar whose labels the root
writes: each stays a site. Only test 3 is waived: a technical screen that
meets another test makes its file a site.

A **product rule without state** is a condition or computation, in a file of
the root or of a module only the root imports (its exempt
implementations, and the code only they use, aside), that decides something about the product from product values (who may order, which price applies, when an
offer shows) and keeps no state. Asking another module for the answer is not
one. R5 forbids it, so list it, but it is none of the tests: it does not make
its file a C2 site, and a file that is a site by a test is one site with or
without it.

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

Within feature modules, each of these imports is a **layering site**,
whichever module it reaches. An import is judged by the names it uses, not
by the file that declares them; a value type, enum, constant or exception
is no site wherever it is declared, unless it is a transport model or a
state holder's state or event. One importing file and one
target file in `data/module_edges.tsv` (a barrel is one) or external
package make at most one site:
- a presentation, state or domain file using a data source or an API or
  storage client. A key-value store is a storage client, also behind an
  interface the root binds or as an external package (that import is then
  no containment site). Every other external package is judged by
  containment alone;
- a presentation or domain file using a transport model;
- a state, data or domain file using a widget, or code that styles or
  shows one;
- a data or domain file using a state holder, its states or its events.

Then check containment of the outside world. `externalImportsByModule` in
`metrics.json` maps each module to the packages it imports, each with a
file count and an example site; `platformImportsByModule` maps it to the
platform libraries it imports, with a count (for Dart: `dart:io`,
`dart:html`, `dart:ffi`, JS interop). Keep the packages that are vendor SDKs as standard R8 defines
them (clients for a backend, authentication, analytics, crash reporting,
payments, storage or push messaging), HTTP clients and platform APIs;
general-purpose libraries, the UI framework and UI-widget packages (maps,
web views, video players, image loaders that fetch their own content) are
not. A plugin that reaches an operating-system capability (files,
camera, location, sharing, opening URLs) is a platform API. A
**containment site** is one (module, package) pair in which the module
imports such a package from code other than the composition root, a
foundation module, a global-service module's implementation (not its
widgets) or a data layer (the
feature's own, as the layers below define it, or a shared-domain
module of repositories or adapters); open the
importing files (`grep` for the package within the module) to decide
which layer they sit in.

Those two maps record the direct imports of each file and do not follow
exports, so look for the packages a module reaches through a barrel or
another file that re-exports them. `grep` every module's files for a
statement that republishes a kept package (an export directive naming it,
`export ... from`, or the stack's equivalent: in Python, a package
`__init__.py` importing names from the package, or a module listing them in
`__all__`; in TypeScript or JavaScript also an import followed by a
separate `export { name }`, `export default` or `module.exports =` of the
imported name), and keep the files found. Take each one's importers from
`data/module_edges.tsv` (rows whose target file it is).
An importer that re-exports the kept file in the same way is kept too,
unless its list of names (a Dart `show`, a named export) holds none of the
package; take its importers in turn, until no new file is kept. An exempt
barrel passes the package on, it does not end the chain. An importer in
code the exemptions above do not cover is a containment site for that
package only when it uses a name that comes from the package: open it to
check. Count one per (module, package)
pair, also when the module imports the package directly or through several
files, and none for an edge already counted as a layering site, or one
whose `module_edges.tsv` status is a violated rule (R1, R3, R5, R7), which
I1, S4 and C2 score. Record the re-exporting file, the package and one
importing `file:line`.

For the layer direction, `data/module_edges.tsv` lists the edges, those
inside a module as `internal`, but no layers: classify each file of
a feature by its directory and name (`view/`, `widgets/`, `*_page`,
`bloc/`, `cubit/`, `repository`, `data_source`, `models/` and the like),
and confirm by reading it. Every file gets one layer:
- **presentation**: views, pages, screens, widgets, components, and any
  code that builds or styles the application's widgets, or opens its own
  dialogs, sheets and toasts, wherever it sits (a wrapper that only calls a
  platform picker, share sheet or browser is not such code);
- **state**: state holders (BLoC, store, view model, controller), their
  state and event types, and helpers and mappers that only presentation or
  state files use, adapters and platform wrappers aside;
- **domain**: entities, value types, interfaces and use cases;
- **data**: everything else.

A feature's barrels, route groups and registration files have no layer:
what they import is no layering site. For containment, a barrel is judged by its importers; a route group
or registration file is not a data layer, so a kept package it imports is a
containment site. Confirm each reported site by reading the line.
Report the count per kind and every site (or the first ten per kind if
there are more). Layering sites plus containment sites are the R8 site
count I5 scores.

## ARTIFACT SAVE (mandatory)

Write `reports/.artifacts/architecture-audit/step_03_composition-analysis.md`:
- **Implementation selection**: mechanism, R4 violation sites by kind
  (count and examples), or "no injection mechanism"; the brand hits
  outside the root, "none", or "not white-label".
- **Composition root**: files and sizes, each wiring file with the
  `file:line` of one wiring act, each root file over 500 lines that is not
  a wiring file, largest wiring file, the most features one wiring file
  registers, non-composition files (each with its test and line), product
  rules without state (no points), mixed directories (each with both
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
