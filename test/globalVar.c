#include"stdio.h"
int a;

void foo() {
    a += 1;
    printf("foo: a = %d\n", a);
}

void foo2() {
    a += 2;
    printf("foo2: a = %d\n", a);
}

int main(){
    foo();
    foo2();
}