Sahayatri is a smart public transport app designed to make daily commuting safer, fairer and more predictable. It integrates real-time bus tracking, crowd alerts, route planning, estimated arrival times, fare calculation with student discounts, and dedicated portals for complaints and lost belongings.

TEAM NAME: TARS

Team members:
> Sargam Subedi
> Smarika Neupane
> Meyansha Gurung

Project Type: Both Hardware and Software

## Project structure

```text
SahaYatri/
├── site/      Django backend, admin panel, authentication, and JSON API
└── front/     Flutter passenger application
```

## Run the Django backend

```powershell
cd site
python manage.py migrate
python manage.py createsuperuser
python manage.py runserver 0.0.0.0:8000
```

Backend endpoints:

- `/api/health/` checks that the API is running.
- `/api/locations/` returns available passenger stops.
- `/api/buses/` returns buses and passenger fare/travel estimates.
- `/api/buses/?from=Lakeside&to=Prithvi%20Chowk` filters buses for a route.

## Run the Flutter application

```powershell
cd front
flutter pub get
flutter run
```

The default backend URL is selected by platform:

- Android emulator: `http://10.0.2.2:8000/api`
- Flutter web/desktop: `http://127.0.0.1:8000/api`
- Physical device: provide the computer's local IP:

```powershell
flutter run --dart-define=API_BASE_URL=http://<computer-ip>:8000/api
```

## Admin panel

Open `http://127.0.0.1:8000/admin/` after creating a superuser. The custom
SahaYatri admin panel supports adding, editing, searching, filtering,
activating, deactivating, assigning staff access, and deleting users.

## Passenger estimates

Until live GPS and fare data are connected, the API uses these temporary
values:

- Fare: Rs. 250
- Distance: 5 km
- Average speed: 16.5 km/hr
- Estimated travel time: 18 minutes

