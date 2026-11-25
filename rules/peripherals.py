"""Custom-order non-software parts, Matrix pp. 67, 170."""
from decimal import Decimal

def _nonnegative_int(n):
    if type(n) is not int or n < 0:
        raise ValueError("Expected nonnegative integer")
    return n

def active_memory(mp):
    return Decimal("7.5") * _nonnegative_int(mp)

def storage_memory(mp):
    return 6 * _nonnegative_int(mp)

def io_speed(speed):
    return 35 * _nonnegative_int(speed)

def ras_override(mpcp):
    if _nonnegative_int(mpcp) == 0:
        raise ValueError("MPCP must be positive")
    return 1000 + 35 * mpcp

def additional_ports(count):
    return 235 * _nonnegative_int(count)

def wired_interface(cable_cost):
    cost = Decimal(str(cable_cost))
    if not cost.is_finite() or cost < 0:
        raise ValueError("Invalid cable cost")
    return 35 + cost

def wireless_interface(kind, device_cost, rating=0):
    cost = Decimal(str(device_cost))
    if not cost.is_finite() or cost < 0:
        raise ValueError("Invalid device cost")
    if kind in ("cellular", "radio"):
        if _nonnegative_int(rating) == 0:
            raise ValueError("Device rating required")
        return 35 * rating**2 + cost
    if kind in ("laser", "microwave", "satellite"):
        return 560 + cost
    raise ValueError("Unknown interface")
