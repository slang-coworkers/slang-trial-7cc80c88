//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK): -stage compute -entry computeMain -allow-glsl -target spirv -emit-spirv-directly

// GLSL input gets the same `volatile` error as Slang input: the compiler has
// no volatile memory semantics, so it must not accept the qualifier and then
// optimize the accesses as ordinary ones.

volatile buffer MyBlockName1
/*CHECK:
^^^^^^^^ error E20019
^^^^^^^^ use atomic operations and memory barriers instead
*/
{
    uint data1;
    volatile uint data2;
/*CHECK:
    ^^^^^^^^ error E20019
    ^^^^^^^^ use atomic operations and memory barriers instead
*/
} inputBuffer1;

buffer MyBlockName2
{
    uint data;
} outputBuffer;

layout(local_size_x = 1) in;
void computeMain()
{
    outputBuffer.data = inputBuffer1.data1 + inputBuffer1.data2;
}
