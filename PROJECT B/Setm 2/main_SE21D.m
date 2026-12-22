clear;
clc;
close all;

% SE-21D: COMPLETE FEED-CYCLE VERIFICATION (Project A, chapter 3)
% Independent of main_Set2.m (Starship/RS25 exercise).
% All state data are transcribed from the schematic, slide 45.
% NFP uses P [bar], T [K], h [kJ/kg]; this main specifies P [MPa].
% Existing Project 1 functions thrust, Isp, area_ratio,
% pressure_ratio, cee_star, mdot and exit_velocity are reused.

% Locate libraries in this folder or its parent, without hard-coded names.
here=fileparts(mfilename('fullpath'));
for i=1:2
    if i==1, root=here; else, root=fileparts(here); end
    if exist('NFP','file')~=2 && isfolder(fullfile(root,'INIST-main'))
        addpath(genpath(fullfile(root,'INIST-main')));
    end
    if exist('HGSsingle','file')~=2 && isfolder(fullfile(root,'HGS-main'))
        addpath(genpath(fullfile(root,'HGS-main')));
    end
end
assert(exist('NFP','file')==2,'NFP missing: add INIST-main to MATLAB path.');
assert(exist('thrust','file')==2 && exist('Isp','file')==2,...
    'Project 1 functions thrust.m and Isp.m must be on MATLAB path.');

% 1. STATE CHECKS FROM ALL LABELED H2 AND O2 STREAMS
fprintf('\n=========== 1. PROPELLANT STATES ===========\n');
% label, fluid, mass flow [kg/s], pressure [MPa], T [K], rho diagram [kg/m3]
S50 = check_state('Tank 50: LH2','H2',93.677,0.3,21,70.22);
S51 = check_state('Tank 51: LOX','O2',456.323,0.5,90,1143.036);
S10 = check_state('Pump 10 discharge H2','H2',93.677,8.749,29.44,71.751);
S12 = check_state('Pump 12 discharge H2','H2',16.394,12.109,32.375,72.483);
S23 = check_state('Post-cooling H2','H2',16.394,8.749,506.219,4.053);
S44 = check_state('After valve 44/45 H2','H2',8.060,8.311,506.452,3.855);
S15 = check_state('Turbine 15 discharge','H2',8.060,0.3,369.677,0.196);
S16 = check_state('Turbine 16 discharge','H2',2.114,0.3,369.677,0.196);
S11 = check_state('Pump 11 discharge O2','O2',456.323,8.749,92.983,1146.46);
S53 = check_state('Injector fuel inlet H2','H2',82.968,8.312,62.955,35.235);

% 2. PUMPS (10, 11, 12) — actual and isentropic work
fprintf('\n=========== 2. PUMPS ===========\n');
% Keep exactly your original pump 10 call:
[W10,Ws10,eta10] = pump(93.677,0.3,21,70.22, ...
                       'H2',8.749,29.44,71.751);
check_ref('Pump 10 power',W10/1000,15.443,'MW',3);
check_ref('Pump 10 eta',eta10,0.70,'-',3);

[W11,Ws11,eta11] = pump(456.323,0.5,90,1143.036, ...
                        'O2',8.749,92.983,1146.46);
check_ref('Pump 11 power',W11/1000,4.315,'MW',3);
check_ref('Pump 11 eta',eta11,0.76,'-',5);

[W12,Ws12,eta12] = pump(16.394,8.749,29.44,71.751, ...
                        'H2',12.109,32.375,72.483);
check_ref('Pump 12 power',W12/1000,1.010,'MW',5);
check_ref('Pump 12 eta',eta12,0.75,'-',5);

% 3. HOT H2 VALVE THROTTLING (44 AND 45)
fprintf('\n=========== 3. VALVES ===========\n');
% Both hot branches share the shown upstream/downstream properties.
[Tv,rv,dhv]=valve('H2',8.749,506.219,8.311,506.452);
check_ref('Valve downstream density',rv,3.855,'kg/m3',2);
fprintf('Valves 40, 41, 42: pressure drop / outlet state not fully specified.\n');

% 4. TURBINES 15, 16
fprintf('\n=========== 4. TURBINES ===========\n');
% At turbine INLET: hot hydrogen after valve, 8.311 MPa, 506.452 K.
% At turbine OUTLET: 0.3 MPa, 369.677 K. These are NOT valve states.
[W15,Ws15,eta15]=turbine(8.06,8.311,506.452,3.855, ...
                          'H2',0.3,369.677,0.196);
check_ref('Turbine 15 power',W15/1000,16.620,'MW',3);
check_ref('Turbine 15 eta',eta15,0.45,'-',5);

[W16,Ws16,eta16]=turbine(2.114,8.311,506.452,3.855, ...
                          'H2',0.3,369.677,0.196);
check_ref('Turbine 16 power',W16/1000,4.358,'MW',3);
check_ref('Turbine 16 eta',eta16,0.45,'-',5);

% 5. COOLING CHANNELS 22+23 AND INJECTION MIXER 53
fprintf('\n=========== 5. COOLING AND MIXING ===========\n');
% The schematic does not show both intermediate states of channels 22/23.
% Therefore verify their COMBINED net heat gain, not each one separately.
[Qcool,dpCool,dsCool]=cooling('H2',16.394,12.109,32.375,...
                                      8.749,506.219);
% Cold H2 from pump 10 + recycled hot H2 after cooling.
% 77.283 kg/s is inferred from 93.677-16.394, displayed in slide 32.
[mMix,TMix,hMix]=mixer('H2',[77.283,5.685],...
    [8.749,8.749],[29.44,506.219],8.312,62.955,82.968);
check_ref('Mixed fuel inlet density',...
    NFP('H2','r_pt',8.312*10,TMix),35.235,'kg/m3',3);

% 6. INJECTOR 60 (PROVISIONAL PRESSURE-DROP CHECK)
fprintf('\n=========== 6. INJECTOR ===========\n');
% Exit pressure of the fuel feed and oxygen feed assumed to drop to Pc.
Pc=6.649;
[dP_H2,ratio_H2,Aeff_H2]=injector('H2',82.968,35.235,8.312,Pc);
[dP_O2,ratio_O2,Aeff_O2]=injector('O2',456.323,1146.46,8.749,Pc);
fprintf('No Cd, nozzle-hole count or individual pressure taps are shown.\n');
fprintf('Thus injection area and exact local losses cannot be independently checked.\n');

% 7. FLOW SPLITS AND MASS CLOSURE
fprintf('\n=========== 7. MASS BALANCES ===========\n');
res_entrance=mass_balance('Engine mass input/output',...
    [93.677 456.323],[539.29 8.06 2.649]);
res_H2=mass_balance('H2 split first pump',93.677,[77.283 16.394]);
res_hot=mass_balance('Hot H2 injector/bleed',16.394,[5.685 8.06 2.649]);
res_inj=mass_balance('Main chamber feed', [82.968 456.323],539.29);
res_fuel=mass_balance('All H2 outlets',93.677,[82.968 8.06 2.649]);
% Difference between turbine 16 flow (2.114) and nozzle 66 (2.649).
m_unidentified=2.649-2.114;
fprintf('Nozzle 66 minus turbine 16 flow = %.3f kg/s (branch/bypass NOT explicit).\n',m_unidentified);
frac_hot=100*5.685/16.394;
check_ref('Turbine distribution tau',frac_hot,34.672,'%',0.1);
check_ref('Global oxidizer/fuel ratio',456.323/93.677,4.871,'-',0.1);
check_ref('Main chamber O/F ratio',456.323/82.968,5.5,'-',0.1);

% 8. SHAFT POWER CLOSURE (MECHANICAL LOSSES ARE POSSIBLE)
fprintf('\n=========== 8. POWER BALANCES ===========\n');
fprintf('Calculated turbines: %.3f + %.3f MW\n',W15/1000,W16/1000);
fprintf('Calculated pumps: %.3f + %.3f + %.3f MW\n',W10/1000,W11/1000,W12/1000);
shaft_fuel=W15-(W10+W12); % kW
shaft_ox=W16-W11;
fprintf('Fuel shaft surplus: %+0.3f MW\n',shaft_fuel/1000);
fprintf('Oxygen shaft surplus: %+0.3f MW\n',shaft_ox/1000);
check_ref('Fuel shaft diagram turbine power',16.620,15.443+1.01,'MW',2);
check_ref('Oxygen shaft diagram turbine power',4.358,4.315,'MW',2);

% 9. COMBUSTION CHAMBER (HGS + NFP REFERENCE ENTHALPIES)
fprintf('\n=========== 9. COMBUSTION CHAMBER ===========\n');
chamber=struct('Tc',NaN,'Mmix',NaN,'gamma',NaN,'Rg',NaN,'rho',NaN);
if exist('HGStp','file')~=2 || exist('HGSsingle','file')~=2
    fprintf('HGS unavailable: chamber equilibrium will NOT be verified.\n');
else
    try
        chamber=combustion_chamber(82.968,456.323,8.312,62.955,...
                                     8.749,92.983,Pc);
    catch ME
        warning('HGS/NFP combustion verification failed: %s',ME.message);
    end
end

% 10. NOZZLE THRUST FROM REPORTED EXIT PRESSURE / VELOCITY
fprintf('\n=========== 10. NOZZLE PERFORMANCE ===========\n');
N64=nozzle_report('64 main',539.29,0.06,3799.77,1740.47,0.99,...
                            2169.459,1930.801,410.212,365.085);
N66=nozzle_report('66 bleed',2.649,0.04,2240.18,189.048,0.98,...
                            6.916,4.129,266.22,158.933);
N68=nozzle_report('68 bleed',8.06,0.04,2160.55,324.415,0.98,...
                            20.307,12.099,256.901,153.064);
% Additional independent flow and Mach checks using NFP at H2 exits.
try
    [m66,M66,r66]=nozzle_exit_state('66 exit','H2',0.04,230.15,...
        189.048,2240.18,2.649,1.973);
    [m68,M68,r68]=nozzle_exit_state('68 exit','H2',0.04,214.83,...
        324.415,2160.55,8.06,1.975);
catch ME
    warning('Secondary nozzle exit state could not be verified: %s',ME.message);
end
% Full system: sum thrust of all three nozzles, Isp uses total 550 kg/s.
Fvac_system=N64.Fvac+N66.Fvac+N68.Fvac;
Fsl_system=N64.Fsl+N66.Fsl+N68.Fsl;
Ivac_system=Isp(Fvac_system,550);
Isl_system=Isp(Fsl_system,550);
check_ref('SE-21D total Fvac',Fvac_system/1000,2196.682,'kN',1);
check_ref('SE-21D total Fsl',Fsl_system/1000,1947.03,'kN',1);
check_ref('SE-21D total Isp vacuum',Ivac_system,407.271,'s',1);
check_ref('SE-21D total Isp sea-level',Isl_system,360.985,'s',1);

% 11. MAIN NOZZLE INTERNAL STATE: IDEAL 1-D COMPARISON
fprintf('\n=========== 11. NOZZLE THERMODYNAMICS ===========\n');
required={'area_ratio','pressure_ratio','cee_star','mdot','exit_velocity'};
all_present=true;
for i=1:numel(required)
    all_present=all_present && exist(required{i},'file')==2;
end
if all_present
    try
        NZ=nozzle_thermo(chamber,6.649,0.06,490.594,1740.47,...
                   3.411,3076.08,3.735,1579,1516.40,3799.77,539.29);
    catch ME
        warning('Ideal nozzle comparison failed: %s',ME.message);
    end
else
    fprintf('Missing previous-project nozzle functions; ideal nozzle comparison skipped.\n');
end

% 12. ITEMS NEEDING DATA NOT ON THE DIAGRAM
fprintf('\n=========== 12. NOT INDEPENDENTLY VERIFIABLE ===========\n');
fprintf('Valve 40/41/42 exact states: no complete outlet boundary conditions.\n');
fprintf('Cooling 22 vs 23 individually: intermediate h/p/T not provided.\n');
fprintf('Injector hole geometry / discharge coefficient not provided.\n');
fprintf('Precise distribution of 0.535 kg/s into nozzle 66 unclear.\n');
fprintf('Turbine and pump shaft losses not separately specified.\n');
fprintf('Nozzle performance is a closure from reported outlet conditions,\n');
fprintf('NOT an independent prediction of nozzle geometry and efficiency.\n');
fprintf('\nEND SE-21D VERIFICATION\n');
