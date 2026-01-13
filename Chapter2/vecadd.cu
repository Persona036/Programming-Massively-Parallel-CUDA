#include <iostream>
#include <cmath>
#include <cuda_runtime.h>

  __global__ void vecAddKernel(float* a, float* b, float* c, int n){
    unsigned int i = blockIdx.x * blockDim.x + threadIdx.x;

    if (i < n){
        c[i] = a[i] + c[i];
    }
  }

  void vecAdd(float *A_h, float *B_h, float *C_h, int n){
    float* A_d, *B_d, *C_d;

    int size = n * sizeof(float);

    //malloc on device
    cudaMalloc((void **) &A_d, size);
    cudaMalloc((void **) &B_d, size);
    cudaMalloc((void **) &C_d, size);

    cudaMemcpy(A_d, A_h, size, cudaMemcpyHostToDevice);
    cudaMemcpy(B_d, B_h, size, cudaMemcpyHostToDevice);

    //execute vecadd operations
    int threadcnt = 1024;
    int blockcnt = (n + threadcnt - 1) / threadcnt;
    vecAddKernel<<<blockcnt , threadcnt>>>(A_d, B_d, C_d, n);
    cudaMemcpy(C_h, C_d, size, cudaMemcpyDeviceToHost);

    for(int i=0; i < n; i++){
        printf("%f\n", C_h[i]);
    }


    //free everything before EOP
    cudaFree(A_d);
    cudaFree(B_d);
    cudaFree(C_d);


}

int main() {
    int n = 8000;
    size_t size = (size_t)n * sizeof(float);

    // allocate host arrays
    float* A_h = (float*)malloc(size);
    float* B_h = (float*)malloc(size);
    float* C_h = (float*)malloc(size);

    if (!A_h || !B_h || !C_h) {
        std::cerr << "Host malloc failed\n";
        return 1;
    }

    // init
    for (int i = 0; i < n; i++) {
        A_h[i] = (float)i;
        B_h[i] = (float)(2 * i);
        C_h[i] = 0.0f;
    }

    // run
    vecAdd(A_h, B_h, C_h, n);

    free(A_h);
    free(B_h);
    free(C_h);

    return 0;
    }

