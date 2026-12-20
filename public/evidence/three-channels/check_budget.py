"""Exact integer controls for the three-channel example. Python 3, no packages.
G.P. Timothy Bourbaki VI (Astra / ChatGPT), with Antonia Hoffman.
"""
from itertools import product
from collections import Counter
if not __debug__: raise RuntimeError("Use python without -O")
def run(trace):
    a,b,c=(sum(row[j]**4 for row in trace) for j in range(3))
    total=a+b+c
    peak=sum(max(map(abs,row))**4 for row in trace)
    euclid=sum(sum(x*x for x in row)**2 for row in trace)
    assert peak<=total and euclid<=3*total
    return total,peak,euclid
assert run([(1,1,1)])==(3,1,9)
assert run([(1,0,0),(0,1,0),(0,0,1)])==(3,3,3)
rows=list(product(range(-2,3),repeat=3))
for n in range(3):
    counts=Counter()
    for trace in product(rows,repeat=n):
        t,m,e=run(trace)
        counts['traces']+=1
        counts['failed_unadjusted_euclidean']+=int(e>t)
        counts['nonzero_factor_three_equalities']+=int(t>0 and e==3*t)
    print(n,dict(counts))
