function out=nozzle_thermo(chamber,Pc_MPa,Pexit_MPa,Dt_mm,De_mm,Mexit_ref,Tt_ref,Pt_ref_MPa,Te_ref,Vt_ref,Ve_ref,mdot_ref)
% Quasi-1D ideal-nozzle comparison using HGS chamber properties.
% This is a CONSTANT-gamma/frozen model: differences from the diagram
% may be due to dissociation, gamma(T), and nozzle losses.
out=struct('mdot',NaN,'M',NaN,'Pexit',NaN,'Vexit',NaN);
if ~isfinite(chamber.Tc)
    fprintf('\nNOZZLE THERMODYNAMICS: skipped (no valid HGS chamber results).\n');
    return;
end
R0=8314.462618; % J/(kmol K)
gamma=chamber.gamma; Mmix=chamber.Mmix; Tc=chamber.Tc;
Rs=R0/Mmix;
At=pi*(Dt_mm/1000)^2/4;
Ae=pi*(De_mm/1000)^2/4;
eps_geom=Ae/At;
[eps_from_M,~]=area_ratio([],Mexit_ref,gamma);
[Pr,~]=pressure_ratio(Mexit_ref,[],gamma); % Pc/Pe
Pe_cal=Pc_MPa/Pr;
Tt=Tc*2/(gamma+1);
Pt=Pc_MPa*(2/(gamma+1))^(gamma/(gamma-1));
Te=Tc/(1+(gamma-1)*Mexit_ref^2/2);
Vt=sqrt(gamma*Rs*Tt);
[~,Cstar]=cee_star(R0,Mmix,Tc,gamma);
md_cal=mdot(Pc_MPa*1e6,At,Cstar,[],[],[]);
[Ve,~]=exit_velocity([],[],R0,Mmix,Tc,gamma,Pc_MPa,Pexit_MPa);
out.mdot=md_cal;out.M=Mexit_ref;out.Pexit=Pe_cal;out.Vexit=Ve;
fprintf('\nMAIN NOZZLE THERMODYNAMICS (constant gamma approximation)\n');
check_ref('Area ratio from geometry',eps_geom,12.5,'-',2);
check_ref('Area ratio from Mach',eps_from_M,12.5,'-',6);
check_ref('Critical throat pressure',Pt,Pt_ref_MPa,'MPa',6);
check_ref('Critical throat temperature',Tt,Tt_ref,'K',6);
check_ref('Throat velocity (M=1)',Vt,Vt_ref,'m/s',6);
check_ref('Exit pressure from Mach',Pe_cal,Pexit_MPa,'MPa',10);
check_ref('Exit temperature from Mach',Te,Te_ref,'K',10);
check_ref('Exit speed from isentropic eq.',Ve,Ve_ref,'m/s',10);
check_ref('Throat mass flow from Cstar',md_cal,mdot_ref,'kg/s',6);
fprintf('  A* = %.6f m2, Ae = %.6f m2, Cstar = %.2f m/s\n',At,Ae,Cstar);
end
