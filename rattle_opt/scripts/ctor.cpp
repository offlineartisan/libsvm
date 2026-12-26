#include <chrono>
#include <vector>
#include <cstdio>
#include <cstdlib>
#include SOURCE
struct K:Kernel {
 K(int n,svm_node**p,const svm_parameter& s):Kernel(n,p,s){}
 Qfloat*get_Q(int,int)const override{return nullptr;}
 double*get_QD()const override{return nullptr;}
};
int main(int argc,char**argv){
 int m=atoi(argv[1]),n=1024;
 std::vector<svm_node>d(n*(m+1)); std::vector<svm_node*> rows(n);
 for(int i=0;i<n;i++){rows[i]=d.data()+i*(m+1);for(int j=0;j<m;j++)rows[i][j]={2*j+1,(i+j)*0.001};rows[i][m]={-1,0};}
 svm_parameter s={};s.kernel_type=RBF;
 auto start=std::chrono::steady_clock::now();
 for(int i=0;i<16000000/(n*m);i++){K k(n,rows.data(),s);asm volatile(""::"g"(&k):"memory");}
 printf("%.3f\n",std::chrono::duration<double,std::milli>(std::chrono::steady_clock::now()-start).count());
}
