"""Coherent BPSK with unit bit energy and real Gaussian noise."""
from math import erfc, sqrt
from random import Random


def simulate(db, count=100_000, seed=1819):
    rng = Random(seed)
    ratio = 10 ** (db / 10)
    sigma = sqrt(0.5 / ratio)
    errors = 0
    for _ in range(count):
        bit = rng.getrandbits(1)
        received = 2 * bit - 1 + rng.gauss(0, sigma)
        errors += (received >= 0) != bit
    return errors / count, 0.5 * erfc(sqrt(ratio))


if __name__ == "__main__":
    print("Eb/N0 (dB)   measured   theoretical")
    for db in range(0, 9, 2):
        measured, expected = simulate(db)
        print(f"{db:10}   {measured:.6f}   {expected:.6f}")
        assert abs(measured - expected) < 5 * sqrt(expected * (1 - expected) / 100_000)
