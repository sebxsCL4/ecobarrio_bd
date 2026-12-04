EcoBarrio Circular – Base de datos relacional

Proyecto final de la asignatura Base de Datos (ICID2241). Autor: Sebastián Carrasco.

Base de datos normalizada (3FN) para la cooperativa de reciclaje "EcoBarrio Circular". Gestiona:

la red jerárquica de acopio (sede central → centros zonales → puntos limpios),
los socios y sus entregas de residuos,
un catálogo de materiales con fichas técnicas en JSON,
los Puntos Verdes, calculados automáticamente por triggers,
la venta de material a plantas recicladoras,
la identidad de todas las personas en un "mundo persona" (documento_identidad, sexo, nacionalidad, visa_tipo),
los roles de seguridad.

Todas las tablas tienen el campo activo NUMERIC(1) NOT NULL DEFAULT 1, que es obligatorio y se inicia en 1 (1 = activo, 0 = inactivo).

Requisitos
MySQL 8.4 LTS
MySQL Workbench, u otro cliente
Ejecución
Abre ecobarrio.sql en MySQL Workbench, conectado como root.
Ejecuta el script completo (Run All). El script borra y vuelve a crear la base ecobarrio, así que se puede ejecutar varias veces.
Contenido del script
Sección	Contenido
DDL	17 tablas con PK, FK y restricciones CHECK; jerarquía recursiva en punto_acopio.id_padre
Vista	v_socio_basico: datos mínimos del socio para el perfil monitor
Triggers	Cálculo de Puntos Verdes y auditoría de entregas sobre 50 kg
DML	Datos de prueba ficticios
Consultas	Q01 a Q17: JSON, JSON_TABLE, CTE recursivas, joins, agregaciones, HAVING, ranking
Prueba	Saldo del socio y alerta, antes y después de una entrega
DCL	Roles administrador_cooperativa y monitor_terreno

El archivo ecobarrio_ddl_datamodeler.sql, si está incluido, contiene la misma estructura en sintaxis Oracle para importarla en SQL Developer Data Modeler.
