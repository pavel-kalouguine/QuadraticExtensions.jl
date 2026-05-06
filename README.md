# QuadraticExtensions.jl

A lightweight Julia package implementing exact arithmetic in real quadratic fields **Q[√N]**, where `N` is a square-free integer greater than 1.

## Mathematical background

A quadratic field **Q[√N]** is the set of numbers of the form `a + b√N` where `a` and `b` are rational numbers. These form a field: they are closed under addition, subtraction, multiplication, and division (by nonzero elements). Arithmetic in this field is *exact*, unlike floating-point approximations of irrational numbers.

For example, the golden ratio `φ = (1 + √5) / 2` is an element of **Q[√5]**, and expressions involving it can be computed without any rounding error.

## Installation

```julia
using Pkg
Pkg.add(url="https://github.com/pavel-kalouguine/QuadraticExtensions.jl")
```

## Usage

### Creating elements

The main type is `QExt{N, T}`, where `N` is the square-free integer defining the field, and `T` is the integer type used for the rational coefficients (defaults to `Int64`).

```julia
using QuadraticExtensions

# 2 + 3√5
x = QExt{5}(2, 3)

# 1//2 - √5 / 3
y = QExt{5}(1//2, -1//3)

# From a plain integer or rational (b = 0)
z = QExt{5}(3//4)
```

The type parameter `N` must be a square-free integer strictly greater than 1. Violating this throws an `ArgumentError` at the first use of a given `N`:

```julia
QExt{4}(1, 0)   # ERROR: N=4 is not square-free
QExt{1}(1, 0)   # ERROR: Q[√1] = Q; use Rational instead
QExt{0}(1, 0)   # ERROR: N must be strictly positive
```

### Arithmetic

All four arithmetic operations are supported and are exact:

```julia
x = QExt{5}(1, 1)    # 1+√5
y = QExt{5}(1, -1)   # 1-√5

x + y    # 2
x - y    # 2√5
x * y    # -4  (= 1² - 5·1² = 1 - 5)
x / y    # (-3-√5)/2  
```

Mixed arithmetic with integers and rationals works via automatic promotion:

```julia
QExt{5}(1, 1) + 3        # 4+√5
QExt{5}(1, 1) * (1//2)   # (1+√5)/2
```

### Conjugate

The conjugate of `a + b√N` is `a - b√N`:

```julia
conj(QExt{5}(2, 3))   # 2-3√5
```

The norm of an element is `x * conj(x) = a² - N b²`, a rational number. This is used internally to implement division.

### Comparison

Elements can be compared exactly, with no floating-point rounding:

```julia
QExt{2}(1, 1) < 2        # false  (1 + √2 ≈ 2.414)
QExt{5}(1, 1) > 3//2     # true  (1 + √5 ≈ 3.236)
QExt{3}(1, 1) == QExt{3}(1, 1)   # true
```

### Conversion to floating point

```julia
x = QExt{2}(1, 1)

float(x)     # 2.414213562373095  (Float64, matches type of rational coefficients)
Float64(x)   # 2.414213562373095
Float32(x)   # 2.4142134f0
```

### Arbitrary precision

Use `big` to promote the coefficients to `BigInt`, enabling arbitrary-precision floating-point conversion:

```julia
x = big(QExt{2}(1, 1))
float(x)     # 2.414213562373095048801688724209698078569671875376948073176679737990732478462085
```

Or construct directly with `BigInt` coefficients:

```julia
QExt{2, BigInt}(1, 1)
```

### Display

Elements are displayed as exact mathematical expressions:

```julia
QExt{5}(1//2, 1//3)    # (3+2√5)/6
QExt{2}(0, -1)         # -√2
QExt{3}(1, 0)          # 1
QExt{7}(0, 0)          # 0
```

## Example: the golden ratio

The golden ratio `φ = (1 + √5) / 2` satisfies `φ² = φ + 1`:

```julia
φ = QExt{5}(1//2, 1//2)   # (1+√5)/2
φ^2 == φ + 1               # true, computed exactly
```

## Limitations

- `N` must be a **positive, square-free integer greater than 1**. Negative values of `N` (imaginary quadratic fields) are not supported.
- No verification is performed that `T` is wide enough to avoid integer overflow in the rational arithmetic. For computations involving large numerators or denominators, use `BigInt` coefficients via `big`.

## License

MIT
