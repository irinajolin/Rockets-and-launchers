function [ve,Pr] = exit_velocity(ve,Pr,R0, molar, Tc, gamma, Pc, Pe)
% Nina Cid 
% Exit velocity function from 1-Rockets-Ideal rocket engine.key page 47
% Inputs:
% Ro universal constant 
% M molecular mass (kg/mol) 
% Tc chamber temperature (K)
% gamma 
% Pc
% Pe 
%tenemos las presiones y queremos ve
    if isempty(ve) && ~isempty(Pc) && ~isempty(Pe)
        Pr=Pe./Pc;
        ve = sqrt(((2*gamma*R0*Tc)/((gamma-1)*molar))*(1-(Pe./Pc).^((gamma-1)/gamma)));
    % tenemos ve y queremos la relacion de presiones 
    elseif isempty(Pe) && isempty(Pc) && ~isempty(ve)
        F4= @(x) sqrt(((2*gamma*R0*Tc)/((gamma-1)*molar))*(1-(x)^((gamma-1)/gamma)))-ve;
        Pr0 = 0.01;
        Pr = fsolve(F4, Pr0);
    
    end
end
