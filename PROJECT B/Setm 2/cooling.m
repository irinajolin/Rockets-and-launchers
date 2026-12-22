function [Q_MW,dp_MPa,ds] = cooling(fluid,m_dot,P1_MPa,T1,P2_MPa,T2)
% Heat absorbed by coolant over the reported cooling path.
% Individual channel contributions require intermediate states.
h1=NFP(fluid,'h_pt',P1_MPa*10,T1);
h2=NFP(fluid,'h_pt',P2_MPa*10,T2);
s1=NFP(fluid,'s_pt',P1_MPa*10,T1);
s2=NFP(fluid,'s_pt',P2_MPa*10,T2);
Q_MW=m_dot*(h2-h1)/1000;
dp_MPa=P1_MPa-P2_MPa;
ds=s2-s1;
fprintf('\nCOOLING (combined channels)\n');
fprintf('  m = %.4f kg/s, Q gain = %.3f MW, pressure loss = %.4f MPa\n',...
    m_dot,Q_MW,dp_MPa);
fprintf('  Entropy change = %.4f kJ/(kg K)\n',ds);
if Q_MW<0, warning('Coolant would release heat rather than absorb it.'); end
end
