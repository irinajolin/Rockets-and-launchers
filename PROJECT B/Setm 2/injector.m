function [deltaP_MPa,relative_loss,Aeff] = injector(fluid,m_dot,rho,Pup_MPa,Pc_MPa)
% Injector pressure-drop check; Aeff = Cd*A (not physical total area).
% If Cd is not given, only effective area Cd*A can be inferred.
deltaP_MPa=Pup_MPa-Pc_MPa;
relative_loss=deltaP_MPa/Pc_MPa;
if deltaP_MPa>0 && rho>0
    Aeff=m_dot/sqrt(2*rho*deltaP_MPa*1e6);
else
    Aeff=NaN;
end
fprintf('\nINJECTOR %s\n',fluid);
fprintf('  DeltaP %.4f MPa = %.2f %% of chamber pressure\n',...
    deltaP_MPa,100*relative_loss);
fprintf('  Cd*A (effective orifice area) = %.6f m2\n',Aeff);
if deltaP_MPa<=0, warning('Insufficient upstream pressure for injector.'); end
end
