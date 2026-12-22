% COMPONENT 10 - HYDROGEN PUMP 1

[W10,Ws10,eta10] = pump(93.677,0.3,21,70.22, ...
                       'H2',8.749,29.44,71.751);

% Reference values
W10_ref = 15.443;  % MW
eta10_ref = 0.70;

% Compare with diagram
error_W10 = abs(W10/1000-W10_ref)/W10_ref*100;

fprintf('\nCOMPONENT 10 COMPARISON\n');
fprintf('Power error = %.3f %%\n',error_W10);
fprintf('Reference efficiency = %.2f %%\n',eta10_ref*100);
fprintf('Calculated efficiency = %.2f %%\n',eta10*100);