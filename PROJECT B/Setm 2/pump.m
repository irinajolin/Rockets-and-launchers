
function [W1,Ws,nu] = pump(m_dot,p,t,rho,component,p2,t2,rho2)

% Verify pump power and isentropic efficiency
% Pressures in MPa
% Power results in kW

% 1. Inlet and outlet conditions
P = p*10;
T = t;

P2 = p2*10;
T2 = t2;

% 2. Calculate densities
rho1_calc = NFP(component,'r_pt',P,T);
rho2_calc = NFP(component,'r_pt',P2,T2);

% 3. Inlet entropy
S1 = NFP(component,'s_pt',P,T);

% 4. Isentropic outlet
S2s = S1;
Ts = NFP(component,'t_ps',P2,S2s);

if ~isscalar(Ts)
    error('Two-phase outlet: check NFP result.');
end

% 5. Enthalpies
h1 = NFP(component,'h_pt',P,T);
h2 = NFP(component,'h_pt',P2,T2);
h2s = NFP(component,'h_pt',P2,Ts);

% 6. Real and ideal power [kW]
W1 = m_dot*(h2-h1);
Ws = m_dot*(h2s-h1);

% 7. Pump efficiency
nu = Ws/W1;

% 8. Results
fprintf('\n--- PUMP VERIFICATION ---\n');

fprintf('Inlet density = %.4f kg/m3\n',rho1_calc);
fprintf('Outlet density = %.4f kg/m3\n',rho2_calc);

fprintf('Density error inlet = %.3f %%\n', ...
    abs(rho1_calc-rho)/rho*100);

fprintf('Density error outlet = %.3f %%\n', ...
    abs(rho2_calc-rho2)/rho2*100);

fprintf('Real power = %.4f MW\n',W1/1000);
fprintf('Ideal power = %.4f MW\n',Ws/1000);
fprintf('Pump efficiency = %.2f %%\n',nu*100);
fprintf('Isentropic outlet temperature = %.3f K\n',Ts);

if W1 <= 0 || nu <= 0 || nu > 1
    warning('Pump results are not physically consistent.');
end

end

