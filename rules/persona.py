"""SR3 persona validation. Core rulebook p. 205; Matrix persona chips.
Independent implementation; no upstream code copied.
"""
from dataclasses import dataclass

@dataclass(frozen=True)
class Persona:
    mpcp: int
    bod: int
    evasion: int
    masking: int
    sensor: int

    def errors(self) -> tuple[str, ...]:
        errors = []
        if type(self.mpcp) is not int or self.mpcp < 1:
            return ("MPCP must be a positive integer",)
        ratings = (self.bod, self.evasion, self.masking, self.sensor)
        if any(type(r) is not int or r < 0 for r in ratings):
            return ("Persona ratings must be nonnegative integers",)
        for name, rating in zip(("Bod", "Evasion", "Masking", "Sensor"), ratings):
            if rating > self.mpcp:
                errors.append(f"{name} exceeds MPCP")
        if sum(ratings) > 3 * self.mpcp:
            errors.append("Total persona ratings exceed three times MPCP")
        return tuple(errors)
