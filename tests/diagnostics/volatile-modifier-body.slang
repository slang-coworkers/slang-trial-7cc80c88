//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK):-target spirv -entry main -stage compute

// `volatile` inside a function body gets the same single error as in a
// declaration, including where the parser parses a statement twice to tell a
// declaration from an expression.

RWStructuredBuffer<int> buf;

int id<T>(T v)
{
    return 0;
}

[numthreads(1, 1, 1)]
void main()
{
    volatile int x = 1;
/*CHECK:
    ^^^^^^^^ error E20019
    ^^^^^^^^ use atomic operations and memory barriers instead
*/
    volatile struct T { int b; } t;
/*CHECK:
    ^^^^^^^^ error E20019
    ^^^^^^^^ use atomic operations and memory barriers instead
*/
    Tuple<volatile int, volatile int> pair = makeTuple(5, 6);
/*CHECK:
          ^^^^^^^^ error E20019
          ^^^^^^^^ use atomic operations and memory barriers instead
                        ^^^^^^^^ error E20019
                        ^^^^^^^^ use atomic operations and memory barriers instead
*/
    int y = (volatile int)x + id<volatile int>(2);
/*CHECK:
             ^^^^^^^^ error E20019
             ^^^^^^^^ use atomic operations and memory barriers instead
                                 ^^^^^^^^ error E20019
                                 ^^^^^^^^ use atomic operations and memory barriers instead
*/
    t.b = 2;
    buf[0] = x + y + t.b + pair._0 + pair._1;
}
