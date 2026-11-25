"""Matrix p. 76: basic program sizing and skill limits."""

def program_size(rating: int, multiplier: int, effective_rating=None) -> int:
    if any(type(n) is not int or n < 1 for n in (rating,multiplier)):
        raise ValueError("Rating and multiplier must be positive integers")
    if effective_rating is not None and type(effective_rating) is not int:
        raise ValueError("Effective rating must be an integer")
    return max(1, rating if effective_rating is None else effective_rating)**2 * multiplier

def maximum_rating(skill: int, persona: bool=False) -> int:
    if type(skill) is not int or skill < 0:
        raise ValueError("Invalid programming skill")
    return skill * 3 // 2 if persona else skill
