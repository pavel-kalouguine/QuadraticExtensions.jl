push!(LOAD_PATH, joinpath(@__DIR__, "..", "src"))

using QuadraticExtensions
using Test

@testset "QuadraticExtensions" begin

    @testset "Construction" begin
        # Basic construction with integers
        x = QExt{2}(1, 2)
        @test x.a == 1//1
        @test x.b == 2//1

        # Construction with rationals
        y = QExt{2}(1//2, 3//4)
        @test y.a == 1//2
        @test y.b == 3//4

        # Mixed construction
        z = QExt{2}(1, 2//3)
        @test z.a == 1//1
        @test z.b == 2//3

        # Construction from single integer
        w = QExt{2}(5)
        @test w.a == 5//1
        @test w.b == 0//1

        # Construction from single rational
        v = QExt{2}(7//11)
        @test v.a == 7//11
        @test v.b == 0//1
    end

    @testset "Type promotion" begin
        # Integer promotion
        x = QExt{2}(1, 2)
        y = promote(3, x)[1]
        @test typeof(y) == QExt{2,Int64}

        # Rational promotion
        a = Rational(1//3)
        b = QExt{2}(1//2, 2//3)
        p = promote(a, b)
        @test typeof(p[1]) == typeof(p[2])
    end

    @testset "Unary operations" begin
        x = QExt{2}(3//2, 5//4)

        # Negation
        neg_x = -x
        @test neg_x.a == -3//2
        @test neg_x.b == -5//4

        # Conjugate
        conj_x = conj(x)
        @test conj_x.a == 3//2
        @test conj_x.b == -5//4
    end

    @testset "Addition" begin
        x = QExt{2}(1, 2)
        y = QExt{2}(3, 4)

        # Basic addition
        z = x + y
        @test z.a == 4//1
        @test z.b == 6//1

        # Addition with rationals
        x_rat = QExt{2}(1//2, 1//3)
        y_rat = QExt{2}(1//4, 1//6)
        z_rat = x_rat + y_rat
        @test z_rat.a == 3//4
        @test z_rat.b == 1//2
    end

    @testset "Subtraction" begin
        x = QExt{2}(5, 7)
        y = QExt{2}(2, 3)

        z = x - y
        @test z.a == 3//1
        @test z.b == 4//1

        # Subtraction with rationals
        x_rat = QExt{2}(3//4, 5//6)
        y_rat = QExt{2}(1//4, 1//6)
        z_rat = x_rat - y_rat
        @test z_rat.a == 1//2
        @test z_rat.b == 2//3
    end

    @testset "Multiplication" begin
        # (a + b√2)(c + d√2) = (ac + 2bd) + (ad + bc)√2
        x = QExt{2}(2, 3)
        y = QExt{2}(1, 1)

        z = x * y
        @test z.a == (2*1 + 2*3*1)//1  # 2 + 6 = 8
        @test z.b == (2*1 + 3*1)//1    # 2 + 3 = 5

        # Multiplication by 1
        x = QExt{2}(3//2, 5//4)
        one_elem = QExt{2}(1, 0)
        @test x * one_elem == x

        # Multiplication by 0
        zero_elem = QExt{2}(0, 0)
        @test x * zero_elem == zero_elem
    end

    @testset "Division" begin
        # Basic division
        x = QExt{2}(3, 2)
        y = QExt{2}(1, 1)

        z = x / y
        # (3 + 2√2)(1 - √2) = 3 - 3√2 + 2√2 - 4 = -1 - √2, divided by (1 - 2) = -1
        # Result: (-1 - √2) / -1 = 1 + √2
        @test z.a == 1//1
        @test z.b == 1//1

        # Division by self
        x = QExt{2}(1, 0)
        @test x / x == QExt{2}(1, 0)

        # Division by complex number
        x = QExt{3}(2, 1)
        y = QExt{3}(1, 1)
        z = x / y
        # (2 + √3)(1 - √3) = 2 - 2√3 + √3 - 3 = -1 - √3, divided by (1 - 3) = -1 - √3 / -2
        # = 1/2 + √3/2
        @test z.a == 1//2
        @test z.b == 1//2
    end

    @testset "Division by zero" begin
        x = QExt{2}(1, 0)
        y = QExt{2}(0, 0)

        @test_throws DomainError x / y

        # Division by zero divisor that's not immediately obvious
        x = QExt{2}(1, 1)
        # For √2: a²-2b² must be zero, so a=√2*b or specific ratios
        # (1 + √2): 1 - 2*1 = -1 ≠ 0, so not zero divisor
        # We need to find actual zero divisor
        # For N=2: a²-2b² = 0 means a = ±√2*b
        # Let's use a rational-free zero divisor approach: 0 + 0√2
        zero_divisor = QExt{2}(0, 0)
        @test_throws DomainError x / zero_divisor
    end

    @testset "Zero and one elements" begin
        zero_elem = zero(QExt{2,Int64})
        @test zero_elem.a == 0//1
        @test zero_elem.b == 0//1
        @test iszero(zero_elem)

        one_elem = one(QExt{2,Int64})
        @test one_elem.a == 1//1
        @test one_elem.b == 0//1
        @test isone(one_elem)

        # Non-zero, non-one elements
        x = QExt{2}(2, 0)
        @test !iszero(x)
        @test !isone(x)

        y = QExt{2}(1, 1)
        @test !isone(y)
    end

    @testset "Equality" begin
        x = QExt{2}(1, 2)
        y = QExt{2}(1, 2)
        z = QExt{2}(1, 3)

        @test x == y
        @test !(x == z)
        @test !(x == QExt{2}(2, 2))

        # With rationals
        x_rat = QExt{2}(1//2, 1//3)
        y_rat = QExt{2}(1//2, 1//3)
        @test x_rat == y_rat
    end

    @testset "Hashing" begin
        x = QExt{2}(1, 2)
        y = QExt{2}(1, 2)
        z = QExt{2}(1, 3)

        # Equal elements should have same hash
        @test hash(x) == hash(y)

        # Different elements likely have different hashes
        @test hash(x) != hash(z)

        # Can be used in dictionaries
        d = Dict(x => "x", z => "z")
        @test d[y] == "x"  # y == x, so retrieves "x"
    end

    @testset "Comparison" begin
        # Simple cases
        x = QExt{2}(1, 0)
        y = QExt{2}(2, 0)
        @test x < y
        @test !(y < x)

        # With sqrt terms
        x = QExt{2}(0, 1)
        y = QExt{2}(2, 0)
        @test x < y  # √2 ≈ 1.414 < 2

        # Negative values
        x = QExt{2}(-1, 0)
        y = QExt{2}(0, 0)
        @test x < y

        # Mixed positive/negative
        x = QExt{2}(3, -2)
        y = QExt{2}(3, -1)
        @test x < y
    end

    @testset "Conversion: big" begin
        x = QExt{2}(1//2, 3//4)
        x_big = big(x)

        @test typeof(x_big.a) == Rational{BigInt}
        @test typeof(x_big.b) == Rational{BigInt}
        @test x_big.a == 1//2
        @test x_big.b == 3//4
    end

    @testset "Conversion: float" begin
        # Float conversion
        x = QExt{2}(1, 1)
        f = float(x)
        # 1 + √2 ≈ 1 + 1.41421 ≈ 2.41421
        @test isapprox(f, 1.0 + sqrt(2.0), rtol=1e-10)

        # With rationals
        y = QExt{2}(1//2, 1//2)
        f_y = float(y)
        @test isapprox(f_y, 0.5 + 0.5*sqrt(2.0), rtol=1e-10)
    end

    @testset "Conversion: Float64" begin
        x = QExt{2}(1, 1)
        f64 = Float64(x)

        @test typeof(f64) == Float64
        @test isapprox(f64, 1.0 + sqrt(2.0), rtol=1e-10)
    end

    @testset "Conversion: Float32" begin
        x = QExt{2}(1, 1)
        f32 = Float32(x)

        @test typeof(f32) == Float32
        @test isapprox(f32, 1.0 + sqrt(2.0), rtol=1e-5)
    end

    @testset "Display (show)" begin
        # Simple integer case
        x = QExt{2}(1, 1)
        @test sprint(show, x) == "1+√2"

        # Simple integer with negative coefficient
        y = QExt{2}(1, -1)
        @test sprint(show, y) == "1-√2"

        # Zero constant term
        z = QExt{2}(0, 1)
        @test sprint(show, z) == "√2"

        # Zero sqrt term
        w = QExt{2}(3, 0)
        @test sprint(show, w) == "3"

        # Both zero
        v = QExt{2}(0, 0)
        @test sprint(show, v) == "0"

        # Coefficient of -1 before radical
        u = QExt{2}(1, -1)
        @test sprint(show, u) == "1-√2"

        # Non-unit coefficients
        t = QExt{2}(1, 2)
        @test sprint(show, t) == "1+2√2"

        # With rationals
        s = QExt{2}(1//2, 1//3)
        result = sprint(show, s)
        # Should be (3+2√2)/6
        @test contains(result, "√2")
        @test contains(result, "/")

        # Different N values
        r = QExt{3}(2, 1)
        @test sprint(show, r) == "2+√3"
    end

    @testset "Validation: non-square-free N" begin
        # N = 4 = 2², should fail
        @test_throws ArgumentError QExt{4}(1, 1)

        # N = 8 = 2² * 2, should fail
        @test_throws ArgumentError QExt{8}(1, 1)

        # N = 9 = 3², should fail
        @test_throws ArgumentError QExt{9}(1, 1)
    end

    @testset "Validation: N = 1" begin
        # Q[√1] = Q, should use Rational instead
        @test_throws ArgumentError QExt{1}(1, 1)
    end

    @testset "Validation: N <= 0" begin
        # Negative N
        @test_throws ArgumentError QExt{-2}(1, 1)

        # Zero
        @test_throws ArgumentError QExt{0}(1, 1)
    end

    @testset "Algebraic identities" begin
        # (x + conj(x)) should give 2*x.a
        x = QExt{2}(3//2, 5//4)
        sum_conj = x + conj(x)
        @test sum_conj.a == 3//1
        @test sum_conj.b == 0//1

        # (x - conj(x)) should give 2*x.b*√2
        diff_conj = x - conj(x)
        @test diff_conj.a == 0//1
        @test diff_conj.b == 5//2

        # x * conj(x) = a² - Nb²
        x = QExt{2}(3, 2)
        norm_prod = x * conj(x)
        @test norm_prod.a == 9 - 2*4  # 9 - 8 = 1
        @test norm_prod.b == 0//1
    end

    @testset "Field axioms" begin
        x = QExt{2}(1//2, 1//3)
        y = QExt{2}(2//3, 3//4)
        z = QExt{2}(1//4, 1//5)

        # Associativity of addition
        @test (x + y) + z == x + (y + z)

        # Commutativity of addition
        @test x + y == y + x

        # Associativity of multiplication
        @test (x * y) * z == x * (y * z)

        # Commutativity of multiplication
        @test x * y == y * x

        # Distributivity
        @test x * (y + z) == x * y + x * z

        # Additive identity
        zero_elem = zero(typeof(x))
        @test x + zero_elem == x

        # Multiplicative identity
        one_elem = one(typeof(x))
        @test x * one_elem == x

        # Additive inverse
        @test x + (-x) == zero(typeof(x))

        # Multiplicative inverse (for non-zero)
        if !iszero(x)
            @test isapprox(x * (one_elem / x), one_elem, atol=1e-10)
        end
    end

    @testset "Different N values" begin
        # Q[√3]
        x = QExt{3}(1, 1)
        y = QExt{3}(2, -1)
        @test (x + y).a == 3//1
        @test (x + y).b == 0//1

        # Q[√5]
        a = QExt{5}(1, 2)
        b = QExt{5}(3, 1)
        c = a * b
        # (1 + 2√5)(3 + √5) = 3 + √5 + 6√5 + 10 = 13 + 7√5
        @test c.a == 13//1
        @test c.b == 7//1
    end

    @testset "Type stability" begin
        # Operations maintain type parameter T
        x = QExt{2,Int32}(Rational(Int32(1)), Rational(Int32(2)))
        y = QExt{2,Int32}(Rational(Int32(3)), Rational(Int32(4)))

        z = x + y
        @test typeof(z.a.num) == Int32
        @test typeof(z.b.num) == Int32
    end

    @testset "Edge cases: rationals with common factors" begin
        # GCD reduction should work automatically through Rational type
        x = QExt{2}(Rational(2,4), Rational(4,6))
        @test x.a == 1//2
        @test x.b == 2//3
    end

    @testset "Large computations" begin
        # Test with larger numbers
        x = QExt{2}(10^6, 10^6)
        y = QExt{2}(10^6, 10^6)

        z = x + y
        @test z.a == 2*10^6
        @test z.b == 2*10^6

        # Multiplication with large numbers
        w = x * y
        @test w.a == 10^12 + 2*10^12  # 3*10^12
        @test w.b == 2*10^12
    end

end
