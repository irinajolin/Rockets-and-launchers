function [m_out,T_out,h_out] = mixer(fluid,m_in,p_in_MPa,T_in,Pout_MPa,Tout_ref,mout_ref)
% Adiabatic mixing of the same fluid; no shaft work or kinetic change.
% m_in,p_in_MPa,T_in are equally long vectors.
if any([numel(m_in) numel(p_in_MPa) numel(T_in)]~=numel(m_in))
    error('m_in, p_in_MPa and T_in must have the same number of entries');
end
m_out=sum(m_in);
h_in=zeros(size(m_in));
for i=1:numel(m_in)
    h_in(i)=NFP(fluid,'h_pt',p_in_MPa(i)*10,T_in(i));
end
h_out=sum(m_in.*h_in)/m_out;
T_out=NFP(fluid,'t_hp',h_out,Pout_MPa*10);
if ~isscalar(T_out)
    error('Mixed outlet is two-phase, requiring quality handling.');
end
fprintf('\nMIXER (%s)\n',fluid);
check_ref('Mixed mass flow',m_out,mout_ref,'kg/s',0.1);
check_ref('Mixed outlet temperature',T_out,Tout_ref,'K',2);
fprintf('  Mass-weighted h_out = %.4f kJ/kg, Pout = %.3f MPa\n',h_out,Pout_MPa);
end
