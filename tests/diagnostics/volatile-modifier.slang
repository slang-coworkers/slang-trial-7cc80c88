//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK):-target spirv -entry main -stage compute

// `volatile` has no implementation in Slang, so the parser must reject it with
// one clear error wherever a modifier can appear in a declaration, and parse
// the rest as if the keyword was absent (no internal error, no cascade).
// Function bodies are covered by volatile-modifier-body.slang, because bodies
// are not parsed once the declarations have errors.

RWStructuredBuffer<int> buf;

volatile static int g = 0;
/*CHECK:
^^^^^^^^ error E20019
^^^^^^^^ use atomic operations and memory barriers instead
*/

static volatile const int c = 1;
/*CHECK:
       ^^^^^^^^ 'volatile' is not supported
       ^^^^^^^^ use atomic operations and memory barriers instead
*/

struct S
{
    volatile int a;
/*CHECK:
    ^^^^^^^^ error E20019
    ^^^^^^^^ use atomic operations and memory barriers instead
*/
}

typealias VInt = volatile int;
/*CHECK:
                 ^^^^^^^^ error E20019
                 ^^^^^^^^ use atomic operations and memory barriers instead
*/

void f(volatile int p, Ptr<volatile int> ptr)
/*CHECK:
       ^^^^^^^^ error E20019
       ^^^^^^^^ use atomic operations and memory barriers instead
                           ^^^^^^^^ error E20019
                           ^^^^^^^^ use atomic operations and memory barriers instead
*/
{
    buf[0] = p;
}

// `later` is not declared yet, so the parser must guess whether `<` starts
// generic arguments; the `volatile` error must not change that guess.
static const int h = later<volatile int>(1);
/*CHECK:
                           ^^^^^^^^ error E20019
                           ^^^^^^^^ use atomic operations and memory barriers instead
*/

int later<T>(T v)
{
    return 0;
}

[numthreads(1, 1, 1)]
void main()
{
    S s;
    VInt v = 4;
    f(v, nullptr);
    buf[1] = s.a + v + g + c + h;
}
