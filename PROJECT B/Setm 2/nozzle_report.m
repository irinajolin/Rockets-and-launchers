function result = nozzle_report(name,mdot,Pe_MPa,ve,De_mm,eta,Fvac_ref_kN,Fsl_ref_kN,Ivac_ref,Isl_ref)
% Independent momentum/pressure thrust closure at given exit conditions.
% Uses the previous project's thrust.m and Isp.m.
Pa=101325; Ae=pi*(De_mm/1000)^2/4;
% The diagram's eta acts on the entire ideal thrust, empirically.
Fvac=eta*thrust(mdot,ve,Ae,Pe_MPa*1e6,0);
Fsl=eta*thrust(mdot,ve,Ae,Pe_MPa*1e6,Pa);
Ivac=Isp(Fvac,mdot);
Isl=Isp(Fsl,mdot);
result=struct('Ae',Ae,'Fvac',Fvac,'Fsl',Fsl,'Ivac',Ivac,'Isl',Isl);
fprintf('\nNOZZLE %s (eta=%.3f, exit D=%.3f mm)\n',name,eta,De_mm);
check_ref([name ' Fvac'],Fvac/1000,Fvac_ref_kN,'kN',1);
check_ref([name ' Fsl'],Fsl/1000,Fsl_ref_kN,'kN',1);
check_ref([name ' Isp vac'],Ivac,Ivac_ref,'s',1);
check_ref([name ' Isp sea'],Isl,Isl_ref,'s',1);
fprintf('  Exit area = %.5f m2\n',Ae);
end
