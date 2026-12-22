function residual = mass_balance(label,inputs,outputs)
% Check continuity across a control volume. Values [kg/s].
residual=sum(inputs)-sum(outputs);
printf0='%-36s inlet=%10.4f  outlet=%10.4f  residual=%+.5f kg/s\n';
fprintf(printf0,label,sum(inputs),sum(outputs),residual);
end
