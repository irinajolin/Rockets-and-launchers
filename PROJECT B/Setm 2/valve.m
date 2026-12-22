function [T2_calc,rho2_calc,dh] = valve(fluid,P1_MPa,T1,P2_MPa,T2_diagram)
% Ideal throttling valve: h1=h2. Verify against available outlet T.
% All pressures in MPa. Uses real-fluid NFP for the Joule-Thomson effect.
h1=NFP(fluid,'h_pt',P1_MPa*10,T1);
T2_calc=NFP(fluid,'t_hp',h1,P2_MPa*10);
if ~isscalar(T2_calc)
    error('Valve output is two-phase: NFP returned [quality, Tsat].');
end
rho2_calc=NFP(fluid,'r_pt',P2_MPa*10,T2_calc);
if isempty(T2_diagram)
    fprintf('VALVE %s: T2 predicted = %.4f K; density %.5f kg/m3 (no exit reference)\n',...
        fluid,T2_calc,rho2_calc);
    dh=NaN;
else
    h2=NFP(fluid,'h_pt',P2_MPa*10,T2_diagram);
    dh=h2-h1;
    check_ref('Valve outlet temperature',T2_calc,T2_diagram,'K',2);
    fprintf('  Diagram enthalpy residual h2-h1 = %.5f kJ/kg\n',dh);
end
end
