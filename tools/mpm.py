"""McLeod pitch method, ported line by line from pitchy 4.1 (the detector the app uses).

Keep this file in sync with node_modules/pitchy/index.js: the goal is that the
benchmark measures the same algorithm that runs on the phone.
"""

from __future__ import annotations

import numpy as np


def _autocorrelate(samples: np.ndarray) -> np.ndarray:
    """Autocorrelation via FFT with zero padding to the next power of two >= 2n."""
    size = len(samples)
    fft_size = 1 << int(np.ceil(np.log2(2 * size)))
    spectrum = np.fft.rfft(samples, n=fft_size)
    power = spectrum.real**2 + spectrum.imag**2
    return np.fft.irfft(power, n=fft_size)[:size]


def _nsdf(samples: np.ndarray) -> np.ndarray:
    """Normalized square difference function, as in pitchy's `_nsdf`."""
    autocorrelation = _autocorrelate(samples)
    result = np.zeros_like(autocorrelation)
    squares = samples**2
    m = 2 * autocorrelation[0]
    size = len(samples)
    for tau in range(size):
        if m <= 0:
            break
        result[tau] = 2 * autocorrelation[tau] / m
        m -= squares[tau] + squares[size - tau - 1]
    return result


def _key_maximum_indices(nsdf: np.ndarray) -> list[int]:
    indices: list[int] = []
    looking_for_maximum = False
    maximum = -np.inf
    maximum_index = -1
    for i in range(1, len(nsdf) - 1):
        if nsdf[i - 1] <= 0 < nsdf[i]:
            looking_for_maximum = True
            maximum_index = i
            maximum = nsdf[i]
        elif nsdf[i - 1] > 0 >= nsdf[i]:
            looking_for_maximum = False
            if maximum_index != -1:
                indices.append(maximum_index)
        elif looking_for_maximum and nsdf[i] > maximum:
            maximum = nsdf[i]
            maximum_index = i
    return indices


def _refine(index: int, data: np.ndarray) -> tuple[float, float]:
    """Parabolic interpolation around a peak; returns (x, y) of the vertex."""
    x0, x1, x2 = index - 1, index, index + 1
    y0, y1, y2 = data[x0], data[x1], data[x2]
    a = y0 / 2 - y1 + y2 / 2
    b = -(y0 / 2) * (x1 + x2) + y1 * (x0 + x2) - (y2 / 2) * (x0 + x1)
    c = (y0 * x1 * x2) / 2 - y1 * x0 * x2 + (y2 * x0 * x1) / 2
    x_max = -b / (2 * a)
    y_max = a * x_max * x_max + b * x_max + c
    return float(x_max), float(y_max)


def find_pitch(
    samples: np.ndarray, sample_rate: float, clarity_threshold: float = 0.9
) -> tuple[float, float]:
    """Returns (frequency_hz, clarity), or (0, 0) when no pitch is found."""
    nsdf = _nsdf(np.asarray(samples, dtype=np.float64))
    key_indices = _key_maximum_indices(nsdf)
    if not key_indices:
        return 0.0, 0.0
    n_max = max(nsdf[i] for i in key_indices)
    result_index = next(i for i in key_indices if nsdf[i] >= clarity_threshold * n_max)
    refined_index, clarity = _refine(result_index, nsdf)
    return sample_rate / refined_index, min(clarity, 1.0)
