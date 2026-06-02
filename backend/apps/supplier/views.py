from rest_framework import viewsets
from apps.supplier.models import Supplier
from apps.supplier.serializers import SupplierSerializer


class SupplierViewSet(viewsets.ModelViewSet):
    queryset = Supplier.objects.all()
    serializer_class = SupplierSerializer
