import json
from django import forms
from django.views.decorators.csrf import csrf_exempt
from django.contrib.auth.decorators import login_required
from django.contrib.auth.forms import UserCreationForm
from django.http import JsonResponse
from django.shortcuts import render, redirect


# This is the first API-backed data set. It lives behind Django so the Flutter
# client has a stable contract even before the live GPS and operator feeds are
# added to the database.
BUS_DATA = [
    {
        "number": "22",
        "name": "Prithvi Chowk",
        "status": "Seats available",
        "status_code": "available",
        "eta": "4 min",
        "stops": ["Lakeside", "Damside", "Prithvi Chowk"],
    },
    {
        "number": "14",
        "name": "Mahendrapul",
        "status": "Moderate",
        "status_code": "moderate",
        "eta": "7 min",
        "stops": ["Bagar", "Nadipur", "Mahendrapul"],
    },
    {
        "number": "49",
        "name": "Lakeside",
        "status": "Crowded",
        "status_code": "crowded",
        "eta": "11 min",
        "stops": ["Birauta", "Damside", "Lakeside"],
    },
    {
        "number": "08",
        "name": "Bagar",
        "status": "Seats available",
        "status_code": "available",
        "eta": "15 min",
        "stops": ["Hemja", "Lamachaur", "Bagar"],
    },
]

LOCATION_DATA = sorted({stop for bus in BUS_DATA for stop in bus["stops"]})

# Passenger estimate settings until live fare and GPS data are available.
PASSENGER_TRIP = {
    "fare_rupees": 250,
    "distance_km": 5,
    "speed_kmh": 16.5,
    "estimated_minutes": round(5 / 16.5 * 60),
}


def _api_response(data, status=200):
    """Return a JSON response that also works from Flutter web."""
    response = JsonResponse(data, status=status)
    response["Access-Control-Allow-Origin"] = "*"
    response["Access-Control-Allow-Headers"] = "Content-Type"
    return response


def api_health(request):
    return _api_response({"status": "ok", "service": "sahayatri-api"})


def api_locations(request):
    return _api_response({"locations": LOCATION_DATA})


def api_buses(request):
    origin = request.GET.get("from", "").strip().lower()
    destination = request.GET.get("to", "").strip().lower()

    buses = BUS_DATA
    if origin and destination:
        buses = [
            bus
            for bus in BUS_DATA
            if origin in [stop.lower() for stop in bus["stops"]]
            and destination in [stop.lower() for stop in bus["stops"]]
            and [stop.lower() for stop in bus["stops"]].index(origin)
            < [stop.lower() for stop in bus["stops"]].index(destination)
        ]

    passenger_buses = [
        {**bus, "passenger_trip": PASSENGER_TRIP} for bus in buses
    ]
    return _api_response({"buses": passenger_buses, "count": len(passenger_buses)})


def signup(request):
    form = UserCreationForm(request.POST or None)
    if form.is_valid():
        form.save()
        return redirect("login")
    return render(request, "registration/signup.html", {"form": form})


@login_required
def home(request):
    return render(request, "home.html")

class PassengerSignupForm(UserCreationForm):
    email = forms.EmailField(required=True)

    class Meta(UserCreationForm.Meta):
        fields = (
            "username",
            "first_name",
            "last_name",
            "email",
        )


@csrf_exempt
def api_signup(request):

    def respond(data, status=200):
        response = _api_response(data, status=status)
        response["Access-Control-Allow-Methods"] = "POST, OPTIONS"
        return response

    if request.method == "OPTIONS":
        return respond({})

    if request.method != "POST":
        return respond({"error": "POST required"}, 405)

    if request.content_type != "application/json":
        return respond({"error": "JSON required"}, 415)

    try:
        data = json.loads(request.body)
    except (ValueError, UnicodeDecodeError):
        return respond({"error": "Invalid JSON"}, 400)

    if not isinstance(data, dict):
        return respond({"error": "Invalid registration data"}, 400)

    form = PassengerSignupForm(data)

    if form.is_valid():
        user = form.save()

        return respond({
            "message": "Account created successfully",
            "user_id": user.id,
            "username": user.username,
            "email": user.email,
        }, 201)

    return respond({
        "errors": form.errors.get_json_data()
    }, 400)