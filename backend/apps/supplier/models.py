from django.db import models


# Proveedor: campos pedidos en el examen -> nombre, ruc, telefono
class Supplier(models.Model):
    nombre = models.CharField(max_length=100)
    ruc = models.CharField(max_length=11, unique=True)
    telefono = models.CharField(max_length=20)

    def __str__(self):
        return self.nombre
