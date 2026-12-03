function [W1,Ws,nu] = turbine(m_dot,p, t, rho, component, p2, t2, rho2)
% function to verify values of turbines 15 and 16
% Inlet values
P = p*10; % convert from MPa to bar  
T = t; % temperature in Kelvin
rho = rho; % density in kg/m^3
% Outlet values
P2 = p2*10;
T2 = t2;
rho2 = rho2;

% Find critical values
tcrit = NFP(component,'tcrit'); % find critical temperature
pcrit = NFP(component,'pcrit'); % find critical pressure

% Find saturated values
tsat = NFP(component,'tsat',P);
psat = NFP(component,'psat',T);

% above pcrit line is liquid
% below pcrit line can be everything, depends on saturation properties:
% - below saturated liquid line: liquid
% - above saturated vapour line: vapour
% - between values: liquid-vapour region
% Classify the fluid state for initial values relative to the critical point 
if T < tcrit && P < pcrit
    fprintf('Input state is subcritical: T = %.2f K, P = %.2f bar.\n', T, P);
elseif T >= tcrit && P >= pcrit
    fprintf('Input state is supercritical: T = %.2f K, P = %.2f bar.\n', T, P);
end

% Classify fluid state for output values
if T2 < tcrit && P2 < pcrit
    fprintf('Output state is subcritical: T = %.2f K, P = %.2f bar.\n', T2, P2);
elseif T2 >= tcrit && P2 >= pcrit
    fprintf('Output state is supercritical: T = %.2f K, P = %.2f bar.\n', T2, P2);
end

% Compute entropy
S1 = NFP(component,'s_pt',P,T);
S2s = S1;
S2 = NFP(component,'s_pt',P2,T2);

Ts = NFP(component, 't_ps', P2, S2s);
% Compute isentropic outlet enthalpy and turbine efficiency
h1 = NFP(component,'h_pt',P,T);
h2s = NFP(component,'h_pt',P2,Ts);
h2 = NFP(component,'h_pt',P2,T2);

% Compute work in both cases using Q - W = m_dot*(h2-h1) with Q = 0
% W = m_dot*(h1-h2)
W1 = m_dot * (h1 - h2); % Actual work done by the turbine
Ws = m_dot * (h1- h2s); % Work done by the ideal turbine with efficiency 100%
nu = W1/Ws; % 
fprintf('Turbine efficiency: %.2f%%.\n', 100*nu);

end