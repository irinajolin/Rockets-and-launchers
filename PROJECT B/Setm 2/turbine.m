function [W1,Ws,nu] = turbine(m_dot,p,t,rho,component,p2,t2,rho2)
% Turbine verification: SAME input/output signature as user's function.
% NFP pressure is bar, while function inputs MPa. Power results in kW.
P=p*10; P2=p2*10;
if P2>=P, warning('Turbine outlet pressure should be below inlet pressure.'); end
h1=NFP(component,'h_pt',P,t);
h2=NFP(component,'h_pt',P2,t2);
s1=NFP(component,'s_pt',P,t);
s2=NFP(component,'s_pt',P2,t2);
T2s=NFP(component,'t_ps',P2,s1);
if ~isscalar(T2s), error('Isentropic turbine outlet in two-phase region.'); end
h2s=NFP(component,'h_pt',P2,T2s);
W1=m_dot*(h1-h2);
Ws=m_dot*(h1-h2s);
nu=W1/Ws;
rho1_calc=NFP(component,'r_pt',P,t);
rho2_calc=NFP(component,'r_pt',P2,t2);
fprintf('\nTURBINE %s: mdot %.3f kg/s; %.4f -> %.4f MPa\n',component,m_dot,p,p2);
check_ref('Turbine inlet density',rho1_calc,rho,'kg/m3',2);
check_ref('Turbine outlet density',rho2_calc,rho2,'kg/m3',2);
fprintf('  h1 %.4f, h2 %.4f, h2s %.4f kJ/kg; T2s %.3f K\n',h1,h2,h2s,T2s);
fprintf('  Wreal %.5f MW; Wideal %.5f MW; eta %.3f; ds %.6f kJ/kgK\n',W1/1000,Ws/1000,nu,s2-s1);
if W1<=0 || nu<=0 || nu>1.01 || s2<s1-1e-3
    warning('Turbine result is not thermodynamically consistent.');
end
end
