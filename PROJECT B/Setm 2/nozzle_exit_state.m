function [mdot_calc,Mach_calc,rho_calc] = nozzle_exit_state(label,fluid,p_MPa,T,De_mm,ve,mdot_ref,Mach_ref)
% Independent local mass-flow and Mach check using REAL fluid NFP
% (particularly useful for secondary H2 nozzles 66 and 68).
rho_calc=NFP(fluid,'r_pt',p_MPa*10,T);
a_calc=NFP(fluid,'a_pt',p_MPa*10,T);
A=pi*(De_mm/1000)^2/4;
mdot_calc=rho_calc*A*ve;
Mach_calc=ve/a_calc;
fprintf('\nEXIT STATE: %s (%s)\n',label,fluid);
check_ref([label ' mass continuity'],mdot_calc,mdot_ref,'kg/s',5);
check_ref([label ' Mach from sound speed'],Mach_calc,Mach_ref,'-',5);
fprintf('  NFP rho=%.6f kg/m3, sound speed=%.3f m/s\n',rho_calc,a_calc);
end
