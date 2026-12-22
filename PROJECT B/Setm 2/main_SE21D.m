
clear;
clc;
close all;

%% SE-21D - FULL ROCKET ENGINE FEED CYCLE ANALYSIS
% Project A - Chapter 3
% Verification of all available SE-21D diagram data
% NFP: real fluid properties
% HGS: combustion and hot gas properties
% Reusing functions developed in Project B

%% ADD PROJECT B FUNCTIONS

here = fileparts(mfilename('fullpath'));
projectB = fileparts(here);

addpath(fullfile(projectB,'Setm1'));
addpath(fullfile(projectB,'Setm 2'));
addpath(here);

% NFP and HGS libraries
repo = fileparts(projectB);

for k = 1:3

    if k == 1
        candidate = repo;
    elseif k == 2
        candidate = fileparts(repo);
    else
        candidate = fileparts(fileparts(repo));
    end

    if exist('NFP','file') ~= 2 && ...
            isfolder(fullfile(candidate,'INIST-main'))

        addpath(genpath(fullfile(candidate,'INIST-main')));
    end

    if exist('HGSsingle','file') ~= 2 && ...
            isfolder(fullfile(candidate,'HGS-main'))

        addpath(genpath(fullfile(candidate,'HGS-main')));
    end

end

assert(exist('NFP','file') == 2, ...
    'NFP missing. Add INIST-main to MATLAB path.');

needed = {'pump','turbine','thrust','Isp','geometry', ...
    'Mach','area_ratio','pressure_ratio','cee_star', ...
    'mdot','exit_velocity','constants'};

for k = 1:numel(needed)

    assert(exist(needed{k},'file') == 2, ...
        ['Missing Project B function: ' needed{k}]);

end


%% 1. PROPELLANT STATES

fprintf('\n=========== 1. PROPELLANT STATES ===========\n');

% Tanks
S50 = check_state('Tank 50: LH2','H2', ...
    93.677,0.3,21,70.22);

S51 = check_state('Tank 51: LOX','O2', ...
    456.323,0.5,90,1143.036);

% Pump outlet states
S10 = check_state('Pump 10 discharge H2','H2', ...
    93.677,8.749,29.44,71.751);

S12 = check_state('Pump 12 discharge H2','H2', ...
    16.394,12.109,32.375,72.483);

S11 = check_state('Pump 11 discharge O2','O2', ...
    456.323,8.749,92.983,1146.46);

% Hot hydrogen states
S23 = check_state('Post-cooling H2','H2', ...
    16.394,8.749,506.219,4.053);

S44 = check_state('After valve 44/45 H2','H2', ...
    8.060,8.311,506.452,3.855);

% Turbine outlet states
S15 = check_state('Turbine 15 discharge','H2', ...
    8.060,0.3,369.677,0.196);

S16 = check_state('Turbine 16 discharge','H2', ...
    2.114,0.3,369.677,0.196);

% Main chamber fuel inlet
S53 = check_state('Injector fuel inlet H2','H2', ...
    82.968,8.312,62.955,35.235);


%% 2. PUMPS - COMPONENTS 10, 11 AND 12

fprintf('\n=========== 2. PUMPS ===========\n');

% COMPONENT 10 - HYDROGEN PUMP 1

[W10,Ws10,eta10] = pump(93.677,0.3,21,70.22, ...
    'H2',8.749,29.44,71.751);

check_ref('Pump 10 power',W10/1000,15.443,'MW',3);
check_ref('Pump 10 efficiency',eta10,0.70,'-',3);


% COMPONENT 11 - OXYGEN PUMP

[W11,Ws11,eta11] = pump(456.323,0.5,90,1143.036, ...
    'O2',8.749,92.983,1146.46);

check_ref('Pump 11 power',W11/1000,4.315,'MW',3);
check_ref('Pump 11 efficiency',eta11,0.76,'-',5);


% COMPONENT 12 - HYDROGEN PUMP 2

[W12,Ws12,eta12] = pump(16.394,8.749,29.44,71.751, ...
    'H2',12.109,32.375,72.483);

check_ref('Pump 12 power',W12/1000,1.010,'MW',5);
check_ref('Pump 12 efficiency',eta12,0.75,'-',5);


%% 3. VALVES - COMPONENTS 40 TO 45

fprintf('\n=========== 3. VALVES ===========\n');

% Hot H2 throttling through valves 44/45
[Tv,rv,dhv] = valve('H2', ...
    8.749,506.219,8.311,506.452);

check_ref('Valve downstream density', ...
    rv,3.855,'kg/m3',2);

fprintf('Valves 40, 41 and 42:\n');
fprintf('Insufficient boundary conditions for full verification.\n');


%% 4. TURBINES - COMPONENTS 15 AND 16

fprintf('\n=========== 4. TURBINES ===========\n');

% COMPONENT 15 - HYDROGEN TURBINE 1

[W15,Ws15,eta15] = turbine(8.06, ...
    8.311,506.452,3.855, ...
    'H2',0.3,369.677,0.196);

check_ref('Turbine 15 power',W15/1000,16.620,'MW',3);
check_ref('Turbine 15 efficiency',eta15,0.45,'-',5);


% COMPONENT 16 - HYDROGEN TURBINE 2

[W16,Ws16,eta16] = turbine(2.114, ...
    8.311,506.452,3.855, ...
    'H2',0.3,369.677,0.196);

check_ref('Turbine 16 power',W16/1000,4.358,'MW',3);
check_ref('Turbine 16 efficiency',eta16,0.45,'-',5);


%% 5. COOLING AND MIXING

fprintf('\n=========== 5. COOLING AND MIXING ===========\n');

% COOLING CHANNELS 22 AND 23
% Combined cooling verification

[Qcool,dpCool,dsCool] = cooling('H2', ...
    16.394,12.109,32.375,8.749,506.219);


%% 5.1 MIXER VERIFICATION

% Cold hydrogen stream
m_cold = 77.283;       % kg/s
P_cold = 8.749;        % MPa
T_cold = 29.44;        % K

% Hot hydrogen stream
m_hot = 5.685;         % kg/s
P_hot = 8.749;         % MPa
T_hot = 506.219;       % K

% Mixer outlet conditions from diagram
P_out_mix = 8.312;     % MPa
T_ref_mix = 62.955;    % K
rho_ref_mix = 35.235;  % kg/m3
m_ref_mix = 82.968;    % kg/s


% Calculate adiabatic mixing using mixer.m

[mMix,TMix,hMix] = mixer('H2', ...
    [m_cold,m_hot], ...
    [P_cold,P_hot], ...
    [T_cold,T_hot], ...
    P_out_mix,T_ref_mix,m_ref_mix);


%% 5.2 VERIFY MIXER OUTLET PROPERTIES

% Calculate enthalpy at diagram outlet state
h_ref_mix = NFP('H2','h_pt', ...
    P_out_mix*10,T_ref_mix);

% Calculate density at diagram conditions
rho_ref_calc = NFP('H2','r_pt', ...
    P_out_mix*10,T_ref_mix);

% Calculate density at predicted temperature
rho_mix = NFP('H2','r_pt', ...
    P_out_mix*10,TMix);

% Temperature and density errors
error_T_mix = abs(TMix-T_ref_mix)/T_ref_mix*100;

error_rho_mix = abs(rho_mix-rho_ref_mix) ...
    /rho_ref_mix*100;


%% 5.3 INVESTIGATE MIXER ENERGY DIFFERENCE

% Energy needed to reproduce reference temperature
Q_missing = mMix*(h_ref_mix-hMix)/1000;  % MW

% Inlet enthalpies
h_cold = NFP('H2','h_pt',P_cold*10,T_cold);
h_hot = NFP('H2','h_pt',P_hot*10,T_hot);

% Hot flow required for adiabatic mixing
m_hot_required = mMix*(h_ref_mix-h_cold) ...
    /(h_hot-h_cold);

% Corresponding cold flow
m_cold_required = mMix-m_hot_required;


%% 5.4 MIXER RESULTS

fprintf('\n--- MIXER VERIFICATION ---\n');

check_ref('Mixed mass flow', ...
    mMix,m_ref_mix,'kg/s',1);

check_ref('Mixed outlet temperature', ...
    TMix,T_ref_mix,'K',2);

check_ref('Mixed outlet density', ...
    rho_mix,rho_ref_mix,'kg/m3',3);

check_ref('Density from diagram P,T', ...
    rho_ref_calc,rho_ref_mix,'kg/m3',2);

fprintf('\nMIXER ENERGY ANALYSIS\n');

fprintf('Calculated outlet enthalpy = %.4f kJ/kg\n', ...
    hMix);

fprintf('Diagram outlet enthalpy = %.4f kJ/kg\n', ...
    h_ref_mix);

fprintf('Additional energy required = %.4f MW\n', ...
    Q_missing);

fprintf('Hot flow used = %.4f kg/s\n',m_hot);
fprintf('Hot flow required if adiabatic = %.4f kg/s\n', ...
    m_hot_required);

fprintf('Cold flow used = %.4f kg/s\n',m_cold);
fprintf('Cold flow required if adiabatic = %.4f kg/s\n', ...
    m_cold_required);

fprintf('Temperature error = %.3f %%\n',error_T_mix);
fprintf('Density error = %.3f %%\n',error_rho_mix);


%% 6. INJECTORS - COMPONENT 60

fprintf('\n=========== 6. INJECTOR ===========\n');

% Chamber pressure
Pc = 6.649;  % MPa

% Hydrogen injector
[dP_H2,ratio_H2,Aeff_H2] = injector( ...
    'H2',82.968,35.235,8.312,Pc);

% Oxygen injector
[dP_O2,ratio_O2,Aeff_O2] = injector( ...
    'O2',456.323,1146.46,8.749,Pc);

fprintf('\nInjector geometry and discharge coefficients\n');
fprintf('are not provided in the diagram.\n');


%% 7. MASS BALANCES

fprintf('\n=========== 7. MASS BALANCES ===========\n');

% Total engine mass flow
res_entrance = mass_balance( ...
    'Engine mass input/output', ...
    [93.677 456.323],[539.29 8.06 2.649]);

% First hydrogen pump distribution
res_H2 = mass_balance('H2 split first pump', ...
    93.677,[77.283 16.394]);

% Hot hydrogen distribution
res_hot = mass_balance('Hot H2 injector/bleed', ...
    16.394,[5.685 8.06 2.649]);

% Main combustion chamber
res_inj = mass_balance('Main chamber feed', ...
    [82.968 456.323],539.29);

% Total hydrogen balance
res_fuel = mass_balance('All H2 outlets', ...
    93.677,[82.968 8.06 2.649]);

% Difference between turbine 16 and nozzle 66
m_unidentified = 2.649-2.114;

fprintf('\nUnidentified branch flow = %.4f kg/s\n', ...
    m_unidentified);

% Turbine distribution ratio
frac_hot = 100*5.685/16.394;

check_ref('Turbine distribution tau', ...
    frac_hot,34.672,'%',0.1);

% Global O/F ratio
check_ref('Global oxidizer/fuel ratio', ...
    456.323/93.677,4.871,'-',0.1);

% Main chamber O/F ratio
check_ref('Main chamber O/F ratio', ...
    456.323/82.968,5.5,'-',0.1);


%% 8. POWER BALANCES

fprintf('\n=========== 8. POWER BALANCES ===========\n');

fprintf('Turbine 15 power = %.4f MW\n',W15/1000);
fprintf('Turbine 16 power = %.4f MW\n',W16/1000);

fprintf('Pump 10 power = %.4f MW\n',W10/1000);
fprintf('Pump 11 power = %.4f MW\n',W11/1000);
fprintf('Pump 12 power = %.4f MW\n',W12/1000);

% Fuel shaft power balance
shaft_fuel = W15-(W10+W12);

% Oxygen shaft power balance
shaft_ox = W16-W11;

fprintf('\nFuel shaft surplus = %.4f MW\n', ...
    shaft_fuel/1000);

fprintf('Oxygen shaft surplus = %.4f MW\n', ...
    shaft_ox/1000);

% Reference diagram power balance
check_ref('Fuel shaft diagram balance', ...
    16.620,15.443+1.010,'MW',2);

check_ref('Oxygen shaft diagram balance', ...
    4.358,4.315,'MW',2);


%% 9. COMBUSTION CHAMBER - COMPONENT 62

fprintf('\n=========== 9. COMBUSTION CHAMBER ===========\n');

chamber = struct('Tc',NaN,'Mmix',NaN, ...
    'gamma',NaN,'Rg',NaN,'rho',NaN);

if exist('HGStp','file') ~= 2 || ...
        exist('HGSsingle','file') ~= 2

    fprintf('HGS unavailable: chamber verification skipped.\n');

else

    try

        chamber = combustion_chamber( ...
            82.968,456.323, ...
            8.312,62.955, ...
            8.749,92.983,Pc);

    catch ME

        warning('Combustion verification failed: %s', ...
            ME.message);

    end

end


%% 10. NOZZLE PERFORMANCE

fprintf('\n=========== 10. NOZZLE PERFORMANCE ===========\n');

% MAIN NOZZLE 64

N64 = nozzle_report('64 main', ...
    539.29,0.06,3799.77,1740.47,0.99, ...
    2169.459,1930.801,410.212,365.085);


% SECONDARY NOZZLE 66

N66 = nozzle_report('66 bleed', ...
    2.649,0.04,2240.18,189.048,0.98, ...
    6.916,4.129,266.22,158.933);


% SECONDARY NOZZLE 68

N68 = nozzle_report('68 bleed', ...
    8.06,0.04,2160.55,324.415,0.98, ...
    20.307,12.099,256.901,153.064);


%% 10.1 SECONDARY NOZZLE EXIT CONDITIONS

try

    [m66,M66,r66] = nozzle_exit_state( ...
        '66 exit','H2',0.04,230.15, ...
        189.048,2240.18,2.649,1.973);

    [m68,M68,r68] = nozzle_exit_state( ...
        '68 exit','H2',0.04,214.83, ...
        324.415,2160.55,8.06,1.975);

catch ME

    warning('Secondary nozzle verification failed: %s', ...
        ME.message);

end


%% 10.2 TOTAL ENGINE PERFORMANCE

% Total vacuum and sea-level thrust
Fvac_system = N64.Fvac+N66.Fvac+N68.Fvac;
Fsl_system = N64.Fsl+N66.Fsl+N68.Fsl;

% Specific impulse using Project B function
Ivac_system = Isp(Fvac_system,550);
Isl_system = Isp(Fsl_system,550);

check_ref('SE-21D total Fvac', ...
    Fvac_system/1000,2196.682,'kN',1);

check_ref('SE-21D total Fsl', ...
    Fsl_system/1000,1947.03,'kN',1);

check_ref('SE-21D total Isp vacuum', ...
    Ivac_system,407.271,'s',1);

check_ref('SE-21D total Isp sea-level', ...
    Isl_system,360.985,'s',1);


%% 11. MAIN NOZZLE THERMODYNAMICS

fprintf('\n=========== 11. NOZZLE THERMODYNAMICS ===========\n');

required = {'area_ratio','pressure_ratio', ...
    'cee_star','mdot','exit_velocity'};

all_present = true;

for i = 1:numel(required)

    all_present = all_present && ...
        exist(required{i},'file') == 2;

end

if all_present

    try

        NZ = nozzle_thermo(chamber, ...
            6.649,0.06,490.594,1740.47, ...
            3.411,3076.08,3.735, ...
            1579,1516.40,3799.77,539.29);

    catch ME

        warning('Nozzle thermodynamics failed: %s', ...
            ME.message);

    end

else

    fprintf('Some Project B nozzle functions are missing.\n');

end


%% 12. LIMITATIONS AND MISSING DATA

fprintf('\n=========== 12. LIMITATIONS ===========\n');

fprintf('Valve 40/41/42: incomplete boundary conditions.\n');

fprintf('Cooling channels 22/23: intermediate states unavailable.\n');

fprintf('Injector geometry: discharge coefficient and hole data missing.\n');

fprintf('Nozzle 66: 0.535 kg/s branch distribution unclear.\n');

fprintf('Mechanical losses: not separately specified.\n');

fprintf('Nozzle thrust check uses reported exit conditions.\n');

fprintf('Mixing model assumes adiabatic operation.\n');

fprintf('\nEND OF SE-21D VERIFICATION\n');
