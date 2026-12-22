SE-21D — COMPROBACIÓN DEL MOTOR COMPLETO

Este proyecto es DISTINTO de main_Set2.m (Starship/Starlink/RS-25).
Ejecutar SOLAMENTE main_SE21D.m.

1) Guardar los .m del ZIP en una carpeta del proyecto (ej. Project B rockets/SE21D_verificacion).
2) Conectar NFP y HGS desde la Command Window de MATLAB (si no se detectan automáticamente):
   addpath(genpath('C:\Users\Eva\Documents\MATLAB\Project B rockets\INIST-main'))
   addpath(genpath('C:\Users\Eva\Documents\MATLAB\Project B rockets\HGS-main'))
   which NFP
   which HGStp
3) Funciones del primer proyecto que se reutilizan:
   thrust.m, Isp.m, area_ratio.m, pressure_ratio.m,
   cee_star.m, mdot.m, exit_velocity.m.
   Deben estar en la carpeta o en el MATLAB path.
4) Ejecutar main_SE21D.

DATOS DE ENTRADA: Diagrama SE-21D, diapositiva 45 del PDF del profesor
"3-Cryogenic propellants and feed system.pdf".

PRECAUCIONES:
- NFP usa presiones en bar y entalpias en kJ/kg; nuestro main
  expresa presiones del dibujo en MPa. La conversion se realiza dentro.
- HGS usa entalpias en kJ/mol; combustion_chamber.m enlaza referencias
  de entalpia en Tref=400 K con diferencias de NFP.
- Este no es un modelo de simulacion completa: ciertas cifras se comprueban
  con otras magnitudes QUE PROPORCIONA EL ESQUEMA. Se informa siempre
  de lo que NO se puede deducir sin condiciones adicionales.
- Las toberas aplican eta a la fuerza ideal en una correlacion empirica
  para reproducir el diagrama. Esta comprobacion NO demuestra eta.
- Las potencias en pump.m y turbine.m se DEVUELVEN en kW.
- El criterio de coincidencia porcentual es solo una tolerancia de revision.
- Las discrepancias pueden ser fuentes termodinamicas diferentes, errores
  de redondeo, hipotesis no validas o un error en el propio dibujo.
- El usuario debera verificar los numeros concretos en MATLAB; no se ha
  ejecutado MATLAB ni su Optimization Toolbox en esta maquina.

POSIBLE PARTICULARIDAD DEL DIAGRAMA: la salida de la segunda turbina
marca 2.114 kg/s y su tobera asociada 2.649 kg/s. Se deja el
0.535 kg/s como balance NO RESUELTO hasta identificar un bypass.

COMPONENTES COMPROBADOS:
10, 11, 12: bombas; 15,16: turbinas; 50,51: depositos;
44/45: valvulas de gas caliente; 22+23: refrigeracion conjunta;
53: mezcla; 60: perdida estimada en inyectores; 62: combustion;
64/66/68: toberas; 67/65: conductos convergentes vinculados a
las toberas, solo limitados por geometria y el modelo isentropico.

SUGERENCIA PARA PRESENTACION (7 MIN):
0:00-0:45 Objetivo, ciclo y bibliotecas NFP/HGS
0:45-1:45 Depositos y bombas
1:45-2:40 Turbinas y potencias de ejes
2:40-3:30 Válvulas, mezclas y refrigeración
3:30-4:30 Cámara de combustión, enlace NFP/HGS
4:30-5:30 Toberas, empuje total
5:30-6:30 Balance global, coincidencias y anomalías
6:30-7:00 Limitaciones y conclusiones

ENTREGA: diapositivas PDF; enlace al video en Drive o plataforma similar;
todos los archivos de código. Portada con nombres y contribuciones.
