from rest_framework import routers
from apps.supplier.views import SupplierViewSet

router = routers.DefaultRouter()
router.register('suppliers', SupplierViewSet)

urlpatterns = router.urls
