from django.test import TestCase
from django.contrib.auth import get_user_model


class ApiTests(TestCase):
    def test_health_endpoint(self):
        response = self.client.get("/api/health/")

        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["status"], "ok")

    def test_buses_endpoint_can_filter_a_route(self):
        response = self.client.get(
            "/api/buses/",
            {"from": "Lakeside", "to": "Prithvi Chowk"},
        )

        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["count"], 1)
        self.assertEqual(response.json()["buses"][0]["number"], "22")

    def test_locations_endpoint_returns_stops(self):
        response = self.client.get("/api/locations/")

        self.assertEqual(response.status_code, 200)
        self.assertIn("Lakeside", response.json()["locations"])

    def test_bus_response_includes_passenger_trip_estimate(self):
        response = self.client.get("/api/buses/")
        trip = response.json()["buses"][0]["passenger_trip"]

        self.assertEqual(trip["fare_rupees"], 250)
        self.assertEqual(trip["distance_km"], 5)
        self.assertEqual(trip["speed_kmh"], 16.5)
        self.assertEqual(trip["estimated_minutes"], 18)


class AdminUserManagementTests(TestCase):
    def setUp(self):
        self.admin = get_user_model().objects.create_superuser(
            username="control-room",
            email="admin@sahayatri.local",
            password="StrongPass123!",
        )
        self.client.force_login(self.admin)

    def test_custom_admin_dashboard_and_user_pages_are_available(self):
        dashboard = self.client.get("/admin/")
        user_list = self.client.get("/admin/auth/user/")
        user_add = self.client.get("/admin/auth/user/add/")

        self.assertEqual(dashboard.status_code, 200)
        self.assertContains(dashboard, "Passenger operations")
        self.assertContains(dashboard, "Manage users")
        self.assertEqual(user_list.status_code, 200)
        self.assertContains(user_list, "control-room")
        self.assertEqual(user_add.status_code, 200)

    def test_admin_can_update_user_information(self):
        user = get_user_model().objects.create_user(
            username="passenger-one",
            email="old@sahayatri.local",
        )

        user.first_name = "Updated"
        user.last_name = "Passenger"
        user.email = "updated@sahayatri.local"
        user.is_active = False
        user.save()

        user.refresh_from_db()
        self.assertEqual(user.get_full_name(), "Updated Passenger")
        self.assertEqual(user.email, "updated@sahayatri.local")
        self.assertFalse(user.is_active)
