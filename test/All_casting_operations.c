// file: fp_conversions.c
#include <stdint.h>
#include <stddef.h>

/// A pointer type in a non-zero address space (clang extension)
typedef int __attribute__((address_space(1))) * int_ptr_as1;

/// --- some dummy functions for the function-pointer examples ---
void   foo_int(int);
double bar_dbl(double);
void   foo_int(int x)   { (void)x; }
double bar_dbl(double y){ return y; }

/// The “ordinary” conversions:
void conversions(void) {
    int64_t  i64 = -42;
    int32_t  i32;

    // int ↔ int
    i32         = (int32_t)i64;      // trunc   i64 → i32
    uint16_t u16 = 42;
    uint32_t u32 = (uint32_t)u16;     // zext    i16 → i32
    int16_t  i16 = -30000;
    int32_t  s32 = (int32_t)i16;      // sext    i16 → i32

    // float ↔ float
    double d   = 3.14159;
    float  f   = (float)d;            // fptrunc double → float
    double d2  = (double)f;           // fpext   float  → double

    // float → int
    uint32_t u_from_d = (uint32_t)d;  // fptoui double → i32
    int32_t  i_from_d = (int32_t)d;   // fptosi double → i32

    // int → float
    float f_from_u = (float)u32;      // uitofp i32 → float
    float f_from_i = (float)s32;      // sitofp i32 → float

    // ptr ↔ int
    void *p       = &i64;
    uintptr_t ip  = (uintptr_t)p;     // ptrtoint  ptr → integer
    void     *p2  = (void*)ip;         // inttoptr  integer → ptr

    // ptr ↔ ptr
    float *fp     = (float*)p;         // bitcast   ptr (i8*) → ptr (float*)

    // addrspace ↔ addrspace
    int_ptr_as1 p_as1 = (int_ptr_as1)p;    // addrspacecast 0→1
    int      *p0    = (int*)p_as1;         // addrspacecast 1→0
}

/// Now the **function-pointer** casts:
typedef void   (*fn_int_t)(int);
typedef double (*fn_dbl_t)(double);

void fp_casts(void) {
    // 1) Bitcast between two different function-pointer types:
    fn_int_t  f_int = &foo_int;
    fn_dbl_t  f_dbl = (fn_dbl_t)f_int;     // bitcast   ptr @foo_int (i32) → ptr @foo_int (double)

    // 2) Function-pointer ↔ integer:
    uintptr_t f_i   = (uintptr_t)&bar_dbl; // ptrtoint  ptr @bar_dbl → i64
    fn_dbl_t f2    = (fn_dbl_t)f_i;        // inttoptr  i64 → ptr @bar_dbl
}
