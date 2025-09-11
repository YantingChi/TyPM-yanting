// file: fp_casts_with_unions.c
#include <stdio.h>
#include <stdint.h>
#include <stddef.h>


void   foo_int0(int);
double bar_dbl(double);

void foo_int0(int a){
    // Dummy function to demonstrate casting
    printf("foo_int called with %d\n", a);
    return ;
}

double bar_dbl(double b){
    // Dummy function to demonstrate casting
    printf("bar_dbl called with %f\n", b);
    return b;
}

typedef void (*fn_int_t1)(int);
typedef double (*fn_dbl_t1)(double);

// Global function pointer variables demonstrating casting
fn_int_t1 global_f_int = &foo_int0;
fn_dbl_t1 global_f_dbl = (fn_dbl_t1)&foo_int0;  // bitcast at initialization

// Global variables for function pointer to integer conversion
uintptr_t global_f_addr = (uintptr_t)&bar_dbl;  // ptrtoint at global scope
fn_dbl_t1 global_f_from_int = (fn_dbl_t1)0x12345678;  // inttoptr from constant

// Struct containing function pointer casts
struct fp_container {
    fn_int_t1 func_int;
    fn_dbl_t1 func_dbl_cast;      // will hold a cast function pointer
    uintptr_t func_as_int;       // function pointer converted to integer
    fn_dbl_t1 func_from_int;      // function pointer from integer cast
};

// Global struct instances with function pointer casting
struct fp_container global_fp_struct = {
    .func_int = &foo_int0,
    .func_dbl_cast = (fn_dbl_t1)&foo_int0,        // bitcast in struct initializer
    .func_as_int = (uintptr_t)&bar_dbl,         // ptrtoint in struct initializer
    .func_from_int = (fn_dbl_t1)0xDEADBEEF       // inttoptr from constant
};

// Array of structs with function pointer casts
struct fp_container global_fp_array[] = {
    { &foo_int0, (fn_dbl_t1)&foo_int0, (uintptr_t)&bar_dbl, (fn_dbl_t1)0x1000 },
    { &foo_int0, (fn_dbl_t1)&bar_dbl, (uintptr_t)&foo_int0, (fn_dbl_t1)0x2000 }
};

// --------------------------------------------------------
//  helper functions with different signatures
// --------------------------------------------------------
int    foo_int(int x)       { printf("foo_int: %d\n", x);      return x + 1;     }
double foo_double(double y) { printf("foo_double: %f\n", y);   return y * 2.0;  }
void   foo_void(void)       { printf("foo_void\n"); }

// --------------------------------------------------------
//  typedefs for various function‐pointer types
// --------------------------------------------------------
typedef int    (*fn_int_t)(int);
typedef double (*fn_dbl_t)(double);
typedef void   (*fn_void_t)(void);

// --------------------------------------------------------
//  two structs, each holding a different fn‐ptr type
// --------------------------------------------------------
struct SA { fn_int_t  f1; int    x;   };
struct SB { fn_dbl_t  f2; double y;   };

// --------------------------------------------------------
//  two unions, each holding a different fn‐ptr type
// --------------------------------------------------------
union UA { fn_int_t  u1; };
union UB { fn_dbl_t  u2; };

int main(void) {
    // ----------------------------------------------------
    // 1) Cast between function pointers of different types
    // ----------------------------------------------------
    fn_int_t p_int = foo_int;
    fn_dbl_t p_dbl = (fn_dbl_t)p_int;
    double d1 = p_dbl(3.14);

    // ----------------------------------------------------
    // 2) Cast between void* and function pointers
    // ----------------------------------------------------
    void    *pv      = (void*)p_int;
    fn_int_t p_int2  = (fn_int_t)pv;
    int      r2      = p_int2(42);

    // ----------------------------------------------------
    // 3) Cast between pointers to different structs
    // ----------------------------------------------------
    struct SA a = { .f1 = foo_int,    .x = 10   };
    struct SB b = { .f2 = foo_double, .y = 3.5  };
    struct SA *pa = &a;
    struct SB *pb = (struct SB*)pa;
    double d3 = pb->f2(1.23);

    // ----------------------------------------------------
    // 4) Cast between a struct pointer and void*
    // ----------------------------------------------------
    void     *pv2 = &b;
    struct SB *pb2 = (struct SB*)pv2;
    double d4      = pb2->f2(2.34);

    // ----------------------------------------------------
    // 5) Cast a function “constant” to another fn‐ptr type
    // ----------------------------------------------------
    fn_void_t p_void = (fn_void_t)foo_int;
    p_void();  // actually calls foo_int

    // ----------------------------------------------------
    // 6) Cast between unions that contain function pointers
    // ----------------------------------------------------
    union UA ua = { .u1 = foo_int };
    // reinterpret the bits of 'ua' as a UB
    union UB ub = *(union UB*)&ua;
    double d5 = ub.u2(5.5);   // actually calls foo_int

    // print out results to avoid “unused” warnings
    printf("d1=%f, r2=%d, d3=%f, d4=%f, d5=%f\n", d1, r2, d3, d4, d5);
    return 0;
}
