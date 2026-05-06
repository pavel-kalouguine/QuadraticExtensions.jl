using QuadraticExtensions

# Should print 0
println(QExt{3}(0, 0))

# Should print 1
println(QExt{3}(1, 0))

# Should print √3
println(QExt{3}(0, 1))

# Should print -√3
println(QExt{3}(0, -1))

# Should print 2+√3
println(QExt{3}(2, 1))

# Should print 2-√3
println(QExt{3}(2, -1))

# Should print 2√3
println(QExt{3}(0, 2))

# Should print -2√3
println(QExt{3}(0, -2))

# Should print 3+2√3
println(QExt{3}(3, 2))

# Should print 3-2√3
println(QExt{3}(3, -2))

# Should print (5+4√3)/20
println(QExt{3}(1//4, 1//5))

# Should print (5-4√3)/20
println(QExt{3}(1//4, -1//5))

# Should print (-5+4√3)/20
println(QExt{3}(-1//4, 1//5))

# Should print (-5-4√3)/20
println(QExt{3}(-1//4, -1//5))