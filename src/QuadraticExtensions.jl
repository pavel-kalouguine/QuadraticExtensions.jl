module QuadraticExtensions

# A lightweight implementation of a quadratic field Q[√N] 
# The integer parameter N must be square-free and bigger than 1

import Base: +, -, *, /, conj, convert, promote_rule, show, AbstractFloat, big,
iszero, isone, ==, hash, <, zero, one, float, Float64, Float32

export QExt


@generated function _assert_squarefree(::Val{N}) where {N}
    # This runs at compile time, not at runtime
    N isa Int || throw(ArgumentError("N must be an Int"))
    N <= 0 && throw(ArgumentError("N must be strictly positive"))
    N == 1 && throw(ArgumentError("Q[√1] = Q; use Rational instead"))
    for p in 2:isqrt(N)
        N % (p^2) == 0 && throw(ArgumentError("N=$N is not square-free"))
    end
    return nothing  # generates a no-op at runtime
end


"""
    QExt{N, T<:Integer} <: Real

Quadratic field Q[√N] element type.
"""
struct QExt{N,T<:Integer} <: Real
    a::Rational{T}
    b::Rational{T}

    function QExt{N,T}(a::Rational{T}, b::Rational{T}) where {N,T<:Integer}
        _assert_squarefree(Val{N}())
        new{N,T}(a, b)
    end
end

# Construction from fields
QExt{N}(a::Rational{T}, b::Rational{S}) where {N,T<:Integer,S<:Integer} = QExt{N,promote_type(T, S)}(promote(a, b)...)
QExt{N}(a::Integer, b::Rational) where {N} = QExt{N}(Rational(a), b)
QExt{N}(a::Rational, b::Integer) where {N} = QExt{N}(a, Rational(b))
QExt{N}(a::Integer, b::Integer) where {N} = QExt{N}(Rational(a), Rational(b))

# Construction from integers and rationals
QExt{N}(x::Integer) where {N} = QExt{N}(x, zero(x))
QExt{N}(x::Rational) where {N} = QExt{N}(x, zero(x))
QExt{N,T}(x::Integer) where {N,T<:Integer} = QExt{N}(T(x))
QExt{N,T}(x::Rational) where {N,T<:Integer} = QExt{N}(Rational{T}(x))

# Conversion
convert(::Type{QExt{N}}, x::Union{Integer,Rational}) where {N} = QExt{N}(x)

# Promotion rules
promote_rule(::Type{T}, ::Type{QExt{N,S}}) where {N,T<:Integer,S<:Integer} = QExt{N,promote_type(T, S)}
promote_rule(::Type{Rational{T}}, ::Type{QExt{N,S}}) where {N,T<:Integer,S<:Integer} = QExt{N,promote_type(T, S)}

# Unary operators
conj(x::QExt{N}) where {N} = QExt{N}(x.a, -x.b)
-(x::QExt{N}) where {N} = QExt{N}(-x.a, -x.b)

# Binary operators
+(x::QExt{N}, y::QExt{N}) where {N} = QExt{N}(x.a + y.a, x.b + y.b)
-(x::QExt{N}, y::QExt{N}) where {N} = QExt{N}(x.a - y.a, x.b - y.b)
*(x::QExt{N}, y::QExt{N}) where {N} = QExt{N}(x.a * y.a + N * x.b * y.b, x.a * y.b + x.b * y.a)
function /(x::QExt{N}, y::QExt{N}) where {N}
    den = y.a^2 - N * y.b^2
    iszero(den) && throw(DomainError(y, "division by $y in Q[√$N]"))
    z = x * conj(y)
    QExt{N}(z.a / den, z.b / den)
end

# Zeros and ones
zero(::Type{QExt{N,T}}) where {N,T} = QExt{N,T}(0//1, 0//1)
one(::Type{QExt{N,T}})  where {N,T} = QExt{N,T}(1//1, 0//1)
iszero(x::QExt) = iszero(x.a) && iszero(x.b)
isone(x::QExt)  = isone(x.a)  && iszero(x.b)

# Equality and hashing
==(x::QExt{N}, y::QExt{N}) where {N} = x.a == y.a && x.b == y.b
hash(x::QExt{N}, h::UInt) where {N} = hash(x.a, hash(x.b, hash(N, h)))

# Comparison
function <(x::QExt{N}, y::QExt{N}) where {N}
    p = x.a - y.a
    q = x.b - y.b
    if p >= 0 && q >= 0
        return false
    elseif p <= 0 && q <= 0
        return p < 0 || q < 0
    elseif p >= 0 && q <= 0
        return p^2 < N * q^2
    else
        return p^2 > N * q^2
    end
end

# Arbitrary precision
big(x::QExt{N}) where {N} = QExt{N}(big(x.a), big(x.b))

# Conversion to float
float(x::QExt{N}) where {N} = (a = float(x.a); a + float(x.b) * sqrt(typeof(a)(N)))
Float64(x::QExt{N}) where {N} = Float64(x.a) + Float64(x.b) * sqrt(Float64(N))
Float32(x::QExt{N}) where {N} = Float32(x.a) + Float32(x.b) * sqrt(Float32(N))


# Displying the result
function show(io::IO, x::QExt{N}) where {N}
    com = lcm(x.a.den, x.b.den)
    na = com ÷ x.a.den
    nb = com ÷ x.b.den
    parenthesize = false
    # Omit factors 1 or -1 before the radical:
    if x.b.num * nb == 1
        radical = "√$N"
    elseif x.b.num * nb == -1
        radical = "-√$N"
    else
        radical = "$(x.b.num*nb)√$N"
    end
    # Compose a numerator
    if x.a.num == 0
        if x.b.num == 0
            numerator = "0" # Just zero
        else
            numerator = radical
        end
    else
        if x.b.num == 0
            numerator = "$(x.a.num*na)"
        else # Both terms are non-zero
            if com != 1
                parenthesize = true # Parentheses needed
            end
            if x.b.num > 0
                numerator = "$(x.a.num*na)+$radical"
            else
                numerator = "$(x.a.num*na)$radical"
            end
        end
    end
    if com == 1 # Typeset a numerator only
        print(io, numerator)
    else # Typeset a fraction
        if parenthesize
            print(io, "($numerator)/$com")
        else
            print(io, "$numerator/$com")
        end
    end
end


end # module QuadraticExtensions
