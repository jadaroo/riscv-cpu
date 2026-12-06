__attribute__((naked)) void _start(void) {
    __asm__("li sp, 256\n"
            "jal main\n"
            "1: j 1b");
}

int calculate_fib(int *a, int *b){
  return *a + *b;
}

int main(void){
  int a = 0;
  int b = 1;
  int temp;
  
  for(int i = 1; i < 20; i++){
    temp = a;
    a = b;
    b = calculate_fib(&temp, &b);
  }

  return b;
}