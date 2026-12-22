function result = combustion_chamber(mH2,mO2,PH2_MPa,TH2,PO2_MPa,TO2,Pc_MPa)
% H2/LOX combustion with actual cryogenic enthalpies from NFP and HGS.
% The enthalpy reference of NFP differs from HGS; align at Tref=400 K.
% HGS works in kJ/mol, while NFP uses kJ/kg. Quantities normalized
% to 1 kg H2 and mO2/mH2 kg O2 (not the whole engine flow).
result=struct('Tc',NaN,'Mmix',NaN,'gamma',NaN,'Rg',NaN,...
    'rho',NaN,'flag',NaN,'species',{{}},'x',[]);
Tref=400;
OF=mO2/mH2;
M_H2=HGSsingle('H2','Mm',Tref,Pc_MPa*10); % g/mol
M_O2=HGSsingle('O2','Mm',Tref,Pc_MPa*10);
nh2=1/(M_H2*1e-3);        % mol on 1kg-H2 basis
no2=OF/(M_O2*1e-3);      % mol on 1kg-H2 basis
hH2_NFP_ref=NFP('H2','h_pt',PH2_MPa*10,Tref);
hH2_NFP_in=NFP('H2','h_pt',PH2_MPa*10,TH2);
hO2_NFP_ref=NFP('O2','h_pt',PO2_MPa*10,Tref);
hO2_NFP_in=NFP('O2','h_pt',PO2_MPa*10,TO2);
% Delta h NFP converted kJ/kg -> kJ/mol.
dhH2=(hH2_NFP_ref-hH2_NFP_in)*M_H2*1e-3;
dhO2=(hO2_NFP_ref-hO2_NFP_in)*M_O2*1e-3;
hH2_real=HGSsingle('H2','h',Tref,Pc_MPa*10)-dhH2;
hO2_real=HGSsingle('O2','h',Tref,Pc_MPa*10)-dhO2;
Hin=nh2*hH2_real+no2*hO2_real;  % kJ, normalized per kg-H2
species={'H2','O2','H2O','OH','H','O'};
n0=[nh2,no2,0,0,0,0];
[Tc,sp,n,flag]=HGStp(species,n0,'H',Hin,Pc_MPa*10);
result.flag=flag;
if flag~=1 || ~isfinite(Tc)
    warning('HGS chamber solver did not converge (flag=%d).',flag);
    return;
end
[Mmix,gamma,Rg]=HGSprop(sp,n,Tc,Pc_MPa*10,'Mm','gamma','Rg');
rho=Pc_MPa*1e6/(Rg*1000*Tc); % Rg from HGS in kJ/kgK
result.Tc=Tc;result.Mmix=Mmix;result.gamma=gamma;result.Rg=Rg;
result.rho=rho;result.species=sp;result.x=n/sum(n);
fprintf('\nCOMBUSTION CHAMBER (HGS + NFP cryogenic reference)\n');
fprintf('  Main-chamber O/F = %.5f, total mdot = %.3f kg/s\n',OF,mH2+mO2);
check_ref('Chamber temperature',Tc,3321.91,'K',5);
check_ref('Chamber density',rho,3.069,'kg/m3',5);
check_ref('Chamber total flow',mH2+mO2,539.29,'kg/s',0.1);
fprintf('  Mmix=%.4f g/mol, gamma=%.5f, Rg=%.5f kJ/(kg K)\n',...
    Mmix,gamma,Rg);
for i=1:numel(sp)
    fprintf('   %-6s  x=%.5f\n',sp{i},result.x(i));
end
end
