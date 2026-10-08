---
trigger: always_on
---

Flutter App Architecture Skill
This skill defines how to structure Flutter applications using layered architecture, proper data flow, and MVVM patterns for maintainability and testability.

When to Use
Use this skill when:

Scaffolding a new Flutter project with layered architecture.
Creating or refactoring View Models, Repositories, or Services.
Wiring dependency injection between architectural components.
Implementing unidirectional data flow across layers.
Adding a Domain (Logic) Layer for complex business logic or shared use cases.
1. Layer Structure
Separate every app into a UI Layer and a Data Layer. Add a Logic (Domain) Layer only for complex apps.

┌──────────────────────────────────────────────────────────────┐
│   UI Layer    │  Views + ViewModels                           │
├──────────────────────────────────────────────────────────────┤
│  Logic Layer  │  Use Cases / Interactors  (optional)         │
├──────────────────────────────────────────────────────────────┤
│   Data Layer  │  Repositories + Services                     │
└──────────────────────────────────────────────────────────────┘
Rules:

Only adjacent layers may communicate. The UI layer must never access a Service directly.
Data changes always happen in the Data layer (SSOT = Repository). No mutation in UI or Logic layers.
Follow unidirectional data flow: state flows down (Data → UI), events flow up (UI → Data).
2. Component Responsibilities
View
Describes how to present data; keep logic minimal and UI-related only.
Passes events to the ViewModel in response to user interactions.
ViewModel
Converts app data into UI state and maintains the current state needed by the View.
Exposes callbacks (commands) to the View and retrieves/transforms data from Repositories.
class BookingViewModel extends ChangeNotifier {
  final BookingRepository _repo;

  BookingViewModel(this._repo);

  List<Booking> _bookings = [];
  List<Booking> get bookings => List.unmodifiable(_bookings);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> loadBookings() async {
    _isLoading = true;
    notifyListeners();

    _bookings = await _repo.getBookings();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> cancelBooking(String id) async {
    await _repo.cancelBooking(id);
    _bookings = await _repo.getBookings();
    notifyListeners();
  }
}
Repository (Single Source of Truth)
The only class that may mutate its data; all other classes read from it.
Handles caching, error handling, and data refresh logic.
Transforms raw data from Services into domain models.
class BookingRepository {
  final BookingApiService _apiService;
  final BookingLocalService _localService;

  BookingRepository(this._apiService, this._localService);

  Future<List<Booking>> getBookings() async {
    try {
      final remote = await _apiService.fetchBookings();
      await _localService.cacheBookings(remote);
      return remote;
    } catch (_) {
      return _localService.getCachedBookings();
    }
  }

  Future<void> cancelBooking(String id) async {
    await _apiService.cancelBooking(id);
    await _localService.removeCachedBooking(id);
  }
}
Service
Wraps API endpoints and exposes asynchronous response objects.
Isolates data-loading and holds no state.
class BookingApiService {
  final http.Client _client;
  BookingApiService(this._client);

  Future<List<Booking>> fetchBookings() async {
    final response = await _client.get(Uri.parse('/api/bookings'));
    if (response.statusCode != 200) {
      throw HttpException('Failed to load bookings');
    }
    final data = jsonDecode(response.body) as List;
    return data.map((json) => Booking.fromJson(json)).toList();
  }
}
3. Dependency Injection
Supply dependencies via constructors. Define abstract interfaces so implementations can be swapped for testing.

// Abstract interface for the repository
abstract class BookingRepository {
  Future<List<Booking>> getBookings();
  Future<void> cancelBooking(String id);
}

// Concrete implementation
class BookingRepositoryImpl implements BookingRepository {
  final BookingApiService _api;
  BookingRepositoryImpl(this._api);

  @override
  Future<List<Booking>> getBookings() => _api.fetchBookings();

  @override
  Future<void> cancelBooking(String id) => _api.cancelBooking(id);
}
4. Use Cases (Domain Layer)
Introduce use cases only when:

Logic is complex or does not fit cleanly in the UI or Data layers.
Logic is reused across multiple ViewModels or merges data from multiple Repositories.
class GetUpcomingBookingsUseCase {
  final BookingRepository _bookingRepo;
  final UserRepository _userRepo;

  GetUpcomingBookingsUseCase(this._bookingRepo, this._userRepo);

  Future<List<Booking>> call() async {
    final user = await _userRepo.getCurrentUser();
    final bookings = await _bookingRepo.getBookings();
    return bookings
        .where((b) => b.userId == user.id && b.date.isAfter(DateTime.now()))
        .toList();
  }
}
5. Workflow: Scaffold a New Feature
Create the Service — implement the API wrapper with typed response parsing.
Create the Repository — inject the Service, implement caching and error-handling logic.
Create the ViewModel — inject the Repository, expose UI state and commands.
Create the View — bind to the ViewModel, render state, dispatch events.
Wire DI — register all components in the dependency injection container.
Verify — confirm the View never accesses the Service directly and data flows unidirectionally.
6. Data Storage
Use key-value storage (e.g., shared_preferences) for configuration and preferences.
Use SQL storage (e.g., drift, sqflite) for complex relational data.
Implement optimistic updates to improve perceived responsiveness by updating UI before server confirms.
Support offline-first by combining local and remote data sources in Repositories.
7. Coding Conventions
Use StatelessWidget when possible; avoid unnecessary StatefulWidgets.
Keep build methods simple and focused on rendering.
Prefer final for fields and top-level variables. Prefer const constructors when the class supports it.
Prefer explicit typing on public APIs (e.g., Command0<void> over dynamic signatures).
Use descriptive constant names (e.g., _todoTableName over _kTableTodo).

Architecture Layers (MVVM)
Based on the official Flutter app architecture guide (https://docs.flutter.dev/app-architecture/guide). This is the layer blueprint: what each component is responsible for, what it must not do, and how components relate. Folder placement of these pieces is covered in feature-structure.md.

The two mandatory layers
Separation of concerns is the foundational principle. Every app splits into:

UI layer — interaction with the user (views + view models)
Data layer — business data and logic (repositories + services)
A third domain layer (use cases) is optional — see below.

Dependency flow
View → ViewModel → [Use Case (optional)] → Repository → Service
Flow is strictly unidirectional. Lower layers never depend on upper layers.
A service never imports a repository; a repository never imports a view model; nothing in the data layer knows Flutter widgets exist.
Repositories never depend on each other. If two repositories need coordination, that logic belongs in a use case or view model above them.
Relationship	Cardinality
View ↔ ViewModel	one-to-one (per feature)
ViewModel ↔ Repository	many-to-many
Repository ↔ Service	many-to-many
Repository ↔ Repository	none — never
UI layer
Views
Widget classes that render UI. They display data given to them by the view model and forward user gestures to view-model commands.

Allowed logic in a view — and only this:

simple if statements to show/hide widgets based on flags
animation logic
layout logic (screen size, orientation, responsive breakpoints)
simple routing logic
Anything that filters, sorts, aggregates, validates, or otherwise decides about data is business logic and belongs in the view model. If you find yourself writing a .where(...) or a date-formatting branch inside build, move it.

View models
Expose exactly the data a view needs, in presentation-ready form.

Responsibilities:

Retrieve and transform — pull domain models from repositories; filter, sort, aggregate into UI state.
Maintain UI state — selection flags, carousel position, form validity, loading/error status. State survives configuration changes because it lives here, not in the widget.
Expose commands — member functions (named after the Command pattern) that views call from gesture handlers. The view never talks to a repository directly.
View models are plain Dart: no BuildContext, no widget imports. That is what makes them unit-testable without the rendering pipeline. (A Cubit, as used in feature-structure.md, is a view model in this sense.)

Granularity tip from the official guide: a view/view-model pair doesn't have to be a full screen. A LoginView + LoginViewModel is a screen; a LogoutButton + LogoutViewModel is a reusable component that can appear in many places. Give any sufficiently complex, reusable component its own pair.

Data layer
Repositories
The single source of truth for a type of model data.

Responsibilities:

poll raw data from one or more services
transform raw responses into domain models consumable by view models
own the business logic around data: caching, error handling, retry logic, refresh logic
Repositories also manage app-wide session state that multiple features share: the active user session, in-memory caches, transient settings. Multiple view models depend on the same repository instance (via DI) and observe changes reactively through exposed streams or methods.

Services
The lowest layer. A service wraps one external data source and exposes async objects — nothing more.

Stateless. A service holds no state, ever. State belongs in repositories.
One service class per data source: a REST API, a platform channel (iOS/Android API), local files, a database.
If a "service" starts caching or retrying, it has become a repository — rename it or move that logic up.
Optional domain layer: use cases / interactors
A use case sits between view models and repositories and abstracts complex interaction logic.

Add a use case only when the logic meets at least one of:

it merges data from multiple repositories
it is exceedingly complex
it will be reused by several different view models
Trade-offs to weigh:

Pros: removes duplication from view models, isolates complex logic for testing, keeps view models readable.
Cons: more architectural complexity, more mocks in tests, more boilerplate.
Add use cases incrementally — when you notice duplication or complexity, not preemptively for every data access. Most features never need one. When present: use cases depend on repositories (many-to-many), and view models may depend on both use cases and repositories directly.

Why this pays off
View-model logic is testable without widgets; services and repositories are testable in isolation.
UI state survives configuration changes (rotation) because it lives outside the widget.
Swapping a data source touches one service; swapping caching strategy touches one repository; the UI layer doesn't notice.
Interaction with feature-based structure
LeanCode's feature-based approach (see feature-structure.md) starts leaner: a Cubit may call a typed API client directly, and a repository is introduced per-feature only when caching/offline demands it. That is compatible with this guide — it's the "add layers when they pay for themselves" principle. The invariants that must hold from day one are: no business logic in widgets, no BuildContext in business logic, unidirectional dependencies.