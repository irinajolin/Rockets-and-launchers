function [pct,ok] = check_ref(label,calc,ref,units,tol)
% Compare a calculated quantity with the SE-21D diagram.
% tol: acceptable percentage difference (reporting threshold only).
if nargin < 5 || isempty(tol), tol = 2; end
if ~isscalar(calc) || ~isfinite(calc) || ~isscalar(ref) || ~isfinite(ref)
    pct = NaN; ok = false;
    fprintf('%-38s  NOT VERIFIED (invalid or missing data)\n',label);
    return;
end
if abs(ref)>1e-12
    pct=100*abs(calc-ref)/abs(ref);
else
    pct=100*abs(calc-ref)/max(abs(calc),1e-12);
end
ok = pct<=tol;
if ok, flag='MATCH'; else, flag='REVIEW'; end
fprintf('%-38s calc=%12.5f  diagram=%12.5f %-8s diff=%8.3f%% [%s]\n',...
    label,calc,ref,units,pct,flag);
end
