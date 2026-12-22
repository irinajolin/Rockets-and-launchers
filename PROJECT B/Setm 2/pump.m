function [W1,Ws,nu] = pump(m_dot,p,t,rho,component,p2,t2,rho2)
% Verify real/isentropic power and efficiency of a pump with NFP.
% Input p,p2 [MPa], T [K], rho [kg/m3], mdot [kg/s].
% Output W1,Ws [kW], nu [dimensionless].
P=p*10; P2=p2*10;
if P2<=P, warning('Pump outlet pressure must exceed inlet pressure.'); end
h1=NFP(component,'h_pt',P,t);
h2=NFP(component,'h_pt',P2,t2);
s1=NFP(component,'s_pt',P,t);
s2=NFP(component,'s_pt',P2,t2);
Ts=NFP(component,'t_ps',P2,s1);
if ~isscalar(Ts), error('Isentropic pump outlet in two-phase region.'); end
h2s=NFP(component,'h_pt',P2,Ts);
W1=m_dot*(h2-h1);
Ws=m_dot*(h2s-h1);
nu=Ws/W1;
rt1=NFP(component,'r_pt',P,t);
rt2=NFP(component,'r_pt',P2,t2);
fprintf('\nPUMP %s: mdot %.3f kg/s; %.4f -> %.4f MPa\n',component,m_dot,p,p2);
check_ref('Pump inlet density',rt1,rho,'kg/m3',2);
check_ref('Pump outlet density',rt2,rho2,'kg/m3',2);
fprintf('  h1 %.4f, h2 %.4f, h2s %.4f kJ/kg; T2s %.3f K\n',h1,h2,h2s,Ts);
fprintf('  Wreal %.5f MW; Wideal %.5f MW; eta %.3f; ds %.6f kJ/kgK\n',W1/1000,Ws/1000,nu,s2-s1);
if W1<=0 || nu<=0 || nu>1.01 || s2<s1-1e-3
    warning('Pump result is not thermodynamically consistent.');
end
end
