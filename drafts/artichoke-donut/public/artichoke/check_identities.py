"""Independent symbolic reconstruction of bounded identities from Krstic arXiv:2612.02389v1.
No native theorem-prover replay; not a proof of the nonlinear closed-loop system."""
import sympy as S
import json
R,V,mug,lf,lr=S.symbols("R V mug lf lr", positive=True)
s,c,Omega,g=S.symbols("s c Omega g", real=True)
L=lf+lr; w=V/R
# Proposition 1, equations (11)-(15), cos(beta)>0 implies rear friction sigma=mug*c.
u=V*c; v=-V*s; yaw=w; th=mug*lf/L*s; tr=mug/L*c
rho_dot=-u*s-v*c
gamma_dot=(u*c-v*s)/R-yaw
v_dot=-u*yaw+mug*c
u_dot=v*yaw+lr*yaw**2+th-lr*tr*(v+L*yaw)/u
r_dot=-mug*c/L+tr
def circle_reduce(x):
    return S.factor(S.cancel(x.subs(mug,V**2/R)).subs(c**2,1-s**2))
equil=[circle_reduce(i) for i in (rho_dot,gamma_dot,v_dot,u_dot,r_dot)]
assert equil==[0]*5, equil
# Theorem 1 inner four-state target, equations (57a-d), (58)-(59).
x,y,z,t=S.symbols("eps_rho eps_gamma z_n z_phi",real=True)
kr,kg,cn,cp=S.symbols("k_rho k_gamma c_n c_phi",positive=True)
# Let d=R*cos(gamma_tilde) (positive locally), rho=x+d; use exact rho relation from (25b).
d=S.symbols("RcosGamma", real=True); rho=x+d
xd=-kr*x+Omega*y-kg*y**2/R-z-y*t/R
yd=-Omega*x-kg*d*y/R-d*t/R
zd=-cn*z+w**2*x
td=-cp*t+w**2*rho*y/R
W=(x*x+y*y)/(2*R**2)+(z*z+t*t)/(2*V**2)
der=sum(S.diff(W,i)*j for i,j in zip((x,y,z,t),(xd,yd,zd,td)))
target=-kr*x**2/R**2-kg*rho*y**2/R**3-cn*z**2/V**2-cp*t**2/V**2
cancel=S.cancel(der-target)
assert cancel==0, cancel
# Proposition 3: block upper triangular open-loop spectrum.
kappa=(L/R-s)/c
A=S.Matrix([[0,V,-c,-s,0],[-w/R,0,-s/R,c/R,-1],[0,0,0,-w,-V*c],[0,0,lf*w/L,lr*w*kappa/L,lr*w-V*s],[0,0,0,0,0]])
B=S.Matrix([[0,0],[0,0],[-L*s/(lf*c),0],[1,-lr*kappa],[s/(lf*c),1]])
p=S.symbols("p")
char=(p**2+w**2)*(p**2-(lr/L)*w*kappa*p+(lf/L)*w**2)*p
# Replace c^2 by 1-s^2; all R,V,L, c etc nonzero.
def unitreduce(expr):
    num,den=S.fraction(S.cancel(expr))
    return S.factor(S.rem(S.expand(num),c**2+s**2-1,c)),den
num,_=unitreduce(A.charpoly(p).as_expr()-char)
assert num==0, num
# Proposition 4: determinant of [B, AB, A^2 B first col].
M=B.row_join(A*B).row_join((A*A*B)[:,0])
Dlocal=M.det(method='domain-ge')
P78=R**2*(4*lf**2+lr*(2*lf-lr)*s**2)-lr**2*L**2*s**2+2*R*L*lr*s*(lf+lr*s**2)
target_det= -w**2/(R**2*lf**2*c**3)*P78
num,_=unitreduce(Dlocal-target_det)
assert num==0, num
print(json.dumps({"sympy":S.__version__,"checks":[{"id":"P1","scope":"five equilibrium derivative substitutions (11)-(15); no actuator feasibility","residuals":[str(i) for i in equil]},{"id":"T1-inner","scope":"four-state target energy identity conditional on target (57a-d) and geometry (25b); no feedback synthesis, no fifth state","residual":str(cancel)},{"id":"P3-polynomial","scope":"characteristic polynomial factorization from (50),(76); sin²+cos²=1","reduced_numerator":str(unitreduce(A.charpoly(p).as_expr()-char)[0])},{"id":"P4-det","scope":"5x5 controllability minor from (50),(78), sin²+cos²=1; nonzero denominators","reduced_numerator":str(num)}]},indent=2))
