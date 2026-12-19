from django.contrib import admin
from django.contrib.auth import get_user_model
from django.contrib.auth.admin import UserAdmin
from django.contrib.auth.models import User


UserModel = get_user_model()


@admin.action(description="Activate selected users")
def activate_users(modeladmin, request, queryset):
    updated = queryset.update(is_active=True)
    modeladmin.message_user(request, f"{updated} user(s) activated.")


@admin.action(description="Deactivate selected users")
def deactivate_users(modeladmin, request, queryset):
    updated = queryset.update(is_active=False)
    modeladmin.message_user(request, f"{updated} user(s) deactivated.")


@admin.action(description="Grant staff access to selected users")
def grant_staff_access(modeladmin, request, queryset):
    updated = queryset.update(is_staff=True)
    modeladmin.message_user(request, f"{updated} user(s) can now access admin.")


@admin.action(description="Remove staff access from selected users")
def remove_staff_access(modeladmin, request, queryset):
    updated = queryset.update(is_staff=False)
    modeladmin.message_user(request, f"{updated} user(s) no longer have staff access.")


class SahaYatriUserAdmin(UserAdmin):
    """A focused user-management workspace for SahaYatri administrators."""

    list_display = (
        "username",
        "name_column",
        "email",
        "role_column",
        "is_active",
        "last_login",
        "date_joined",
    )
    list_display_links = ("username", "name_column")
    list_filter = ("is_active", "is_staff", "is_superuser", "groups", "date_joined")
    search_fields = ("username", "first_name", "last_name", "email")
    ordering = ("-date_joined",)
    date_hierarchy = "date_joined"
    list_per_page = 25
    readonly_fields = ("last_login", "date_joined")
    actions = (
        activate_users,
        deactivate_users,
        grant_staff_access,
        remove_staff_access,
        "delete_selected",
    )

    @admin.display(description="Name", ordering="first_name")
    def name_column(self, obj):
        full_name = obj.get_full_name().strip()
        return full_name or "—"

    @admin.display(description="Role")
    def role_column(self, obj):
        if obj.is_superuser:
            return "Superuser"
        if obj.is_staff:
            return "Staff"
        return "Passenger"

    class Media:
        css = {"all": ("admin/css/sahayatri_admin.css",)}


# django.contrib.auth.admin registers User during admin autodiscovery. Replace
# that registration with the SahaYatri-specific list, filters and actions.
try:
    admin.site.unregister(UserModel)
except admin.sites.NotRegistered:
    pass

admin.site.register(UserModel, SahaYatriUserAdmin)
admin.site.site_header = "SahaYatri control room"
admin.site.site_title = "SahaYatri Admin"
admin.site.index_title = "Passenger operations"
admin.site.index_template = "pages/dashboard.html"
