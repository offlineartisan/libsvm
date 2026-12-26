import statistics, subprocess, os
for m in [4,16,64,256,1024]:
 d=[[],[]]
 for i in range(12):
  for k in [i%2,1-i%2]:
   d[k].append(float(subprocess.check_output(['taskset','-c',os.getenv('CPU','9'),['./base/ctor','./opt/ctor'][k],str(m)])))
 a,b=map(statistics.median,d); print(m,a,b,a/b,flush=True)
