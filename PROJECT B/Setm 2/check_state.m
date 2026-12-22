function state = check_state(label,fluid,m_dot,p_MPa,T_K,rho_diagram)
% State check for one H2 or O2 stream. Uses the user's NFP library.
% NFP expects P in bar, T in K, h in kJ/kg, s in kJ/(kg K).
p_bar = p_MPa*10;
state=struct('label',label,'fluid',fluid,'mdot',m_dot,'p_MPa',p_MPa,...
    'T',T_K,'rho_ref',rho_diagram,'rho',NaN,'h',NaN,'s',NaN);
try
    state.rho=NFP(fluid,'r_pt',p_bar,T_K);
    state.h=NFP(fluid,'h_pt',p_bar,T_K);
    state.s=NFP(fluid,'s_pt',p_bar,T_K);
    fprintf('\nSTATE: %s (%s)  mdot=%.3f kg/s, P=%.4f MPa, T=%.3f K\n',...
        label,fluid,m_dot,p_MPa,T_K);
    check_ref([label ' density'],state.rho,rho_diagram,'kg/m3',2);
    fprintf('  NFP h = %.4f kJ/kg, s = %.5f kJ/(kg K)\n',state.h,state.s);
catch ME
    warning('Cannot verify state %s: %s',label,ME.message);
end
end
