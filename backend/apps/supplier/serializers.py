from rest_framework import serializers
from apps.supplier.models import Supplier


class SupplierSerializer(serializers.ModelSerializer):
    class Meta:
        model = Supplier
        fields = '__all__'
    def validate_ruc(self, value):
        if not (value.isdigit() and len(value) == 11):
            raise serializers.ValidationError('El RUC debe tener exactamente 11 dígitos.')
        return value

    def validate_telefono(self, value):
        if not (value.isdigit() and len(value) == 9):
            raise serializers.ValidationError('El teléfono debe tener exactamente 9 dígitos.')
        return value