from django.urls import path
from . import views

urlpatterns = [
    path("", views.home, name="home"),
    path("signup/", views.signup, name="signup"),
    path("api/health/", views.api_health, name="api-health"),
    path("api/locations/", views.api_locations, name="api-locations"),
    path("api/buses/", views.api_buses, name="api-buses"),
    path("api/signup/", views.api_signup, name="api-signup"),
]
