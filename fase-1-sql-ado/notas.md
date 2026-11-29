------------------------- ADO.NET -----------------------

ADO.NET es la forma nativa de .NET para hablar con una base de datos. EF Core esta construido encima de ADO.NET

SqlConnection = La conexion a la base de datos
SqlCommand = El SQL o stored procedure a ejecutar
SqlParameter = Los valores que le pasas al comando
SqlDataReader = El lector de resultados, fila por fila

3 formas de ejecutar un comando:

ExecuteReaderAsync() = devuelve filas (un SELECT) devuelve un reader para recorrer el resultado de la consulta fila por fila
ExecuteScalarAsync() = devuelve un solo valor (un COUNT, un SUM, el Id recien insertado)
ExecuteNonQueryAsync() = no devuelve filas, solo cuantas fueron afectadas (INSERT, UPDATE, DELETE)

Flujo = Abrir conexion -> crear comando -> agregar parametros -> ejecutar -> leer -> cerrar.

ExecuteScalarAsync() puede devolver: 
	DBNull.Value: La consulta si trajo una fila pero el valor de esa filla es null entonces devuelve un DBNull.
	null: Si la consulta no devolvio ninguna fila.

Solucion: 
	decimal total = resultado is null or DBNull ? 0 : Convert.ToDecimal(resultado);

Todo lo que es IDisposable en ADO.NET va con await using

var nuevoIdParam = command.Parameters.Add("@NuevoId", SqlDbType.Int);
nuevoIdParam.Direction = ParameterDirection.Output; 
-- Despues de ejecutar el comando, el valor esta en nuevoIdParam.Value

-Al hacer dispose a la conexion no se cierra fisicamente, la conexion real con SQL Server sigue abierta en el pool lista para reutilizarse. abrir una conexion de cero es caro
el pool evista ese costo si se vuelve a abrir.

-Con sqlParameter se evita la SQL Injection dado que el valor viaja separado del texto SQL y la bd nunca lo interpreta como codigo

-Razones por las cuales se podria elegir ADO.Net en vez de Entity Framework:
	-Rendimeinto en consultas criticas
	-Sistemas donde la logica vive en Store Procedures
	-Operaciones masivas
	-Control total del SQL generado

---------------- DAPPER -------------------

Dapper es un micro-ORM donde escribes por completo el SQL pero te ahorras el GetOrdinal, GetString, GetInt32 o sea todo el mapeo.
Funciona como metodos de extension sobre la conexion

Metodo  | Equivalete a ADO.NET

QueryAsync<T> | ExecuteReader + mapear todas las filas
QueryFirstOrDefaultAsync<T> | ExecuteReader + leer una fila o null
ExecuteScalarAsync<T> | ExecuteScalar ya convertido a tipo
ExecuteAsync | ExecuteNonQuery

Dapper mapea por nombre: la columna Nombre del resultado se asigna a la propiedad Nombre de tu clase.
Dapper recibe los parametros como un objeto anonimo: new {categoriaId = 3} 

Para evitar el SQL injection basta con declarar los parametros correctamente, la forma en la que podria ser vulnerable seria que
se concatene o interpole lo que escribio el usuario.

Dapper envia los string como NVARCHAR(4000) como NVARCHAR tiene mayor precedencia que VARCHAR, 
SQL Server convierte la columna para compararla y eso impide usar el indice(pasa de buscar a recorrer toda la tabla) 
MYSQL = LONGTEXT 
SQL SERVER = NVARCHAR(4000)

Si mapeas a un record posicional donde no coinciden los nombres Dapper no encuentra un constructor cuyo parametros coincidan en nombre y tipo con las columnas del resultado

---------------- SQL Server --------------

Tipos de Datos

-Numericos

INT: enteros hasta 2,100 millones. Lo normal para Ids
BIGINT: cuando INT puede quedarse corto (tablas con miles de millones de filas)
DECIMAL(p,s): numericos exactos. DECIMAL(10,2) = 10 digitos en total, 2 decimales. Es el tipo para dinero.
FLOAT: numeros aproximados. Para calculos cientificos, nunca por dinero.

-Texto 
VARCHAR(n): texto de longitud variable, 1 byte por caracter.
NVARCHAR(n): texto Unicode, 2 bytes por caracter. Soporta cualquier idioma y emojis.
CHAR(n): longitud fija; rellena con espacios. Util para codigos de tamaño fijo.
VARCHAR(MAX) / NVARCHAR(MAX): textos muy largos.
TEXT Y NTEXT: obsoletos

-Fechas
DATE: solo fecha
DATETIME2: fecha y hora con precision. Preferible a DATETIME,  que es el tipo antiguo.
DATETIMEOFFSET: fecha y hora con zona horaria.

-Otros
BIT: 0 o 1. El booleano de SQL Server
UNIQUEIDENTIFIER: un GUID.

Restricciones(constraints)


|Restriccion | Que garantiza|
|---|---|
|PRIMARY KEY | Idenfitificador unico de cada fila; no nulo||
|FOREIGN KEY | Que el valor exista en otra tabla|
|UNIQUE | Que no haya valores repetidos|
|CHECK | Que el valor cumpla una condicion|
|DEFAULT | Un valor cuando no se especifica uno|
|NOT NULL | Que el valor siempre exista|


Buena practica: nombrar las restricciones. Si no, SQL Server inventa nombres random, y el dia que tengas que eliminarla o te salga un error, no 
se sabra cual es.

```
CONSTRAINT PK_Productos PRIMARY KEY (Id)
CONSTRAINT FK_Productos_Categorias FOREIGN KEY (CategoriaId) REFERENCES Categorias(Id)
CONSTRAINT UQ_Categorias_Nombre UNIQUE (Nombre)
CONSTRAINT CK_Productos_Precio CHECK (Precio > 0),
CONSTRAINT DF_Productos_Activo DEFAULT 1 FOR Activo
```

-Clausulas

|Paso | Clausula | Que hace|
|---|---|---|
|1 | FROM/JOIN | Obtiene las filas de origen|
|2 | WHERE | Filtra las filas|
|3 | GROUP BY | Agrupa|
|4 | HAVING | Filtra grupos|
|5 | SELECT | Calcula columnas y alias|
|6 | DISTINCT | Elimina duplicados|
|7 | ORDER BY | Ordena|
|8 | OFFSET/FETCH | Toma una porcion|

Operadores de filtro

WHERE Precio > 500 - Donde precio sea mayor a 500
WHERE Estado <> 'Cancelado' - Donde Estado sea distinto de Cancelado
WHERE Precio BETWEEN 200 AND 1500 - Donde precio este entre 200 y 500, incluye ambos extremos
WHERE CategoriaId IN (1,2) - Donde CategoriaId el valor sea 1 o 2
WHERE Nombre LIKE 'Lap%' - Donde nombre empieze con "Lap"
WHERE Nombre LIKE '%gel' - Donde nombre termina con "gel"
WHERE Nombre LIKE '_apiz' - Donde nombre tenga exactamente apiz, "_" = exactamente un caracter

NULL no es un valor, significa desconocido, cualquier comparacion con NULL da desconocido, no verdadero ni falso. 
WHERE solo conserva las filas donde la condicion es verdadera.

WHERE Ciudad <> 'Chihuahua' no devuelve los clientes sin ciudad.
Se tienen que pedir explicitamente = WHERE Ciudad <> 'Chihuahua' OR Ciudad IS NULL

-Precedencia de AND y OR

AND se evalua antes que OR, igual que la multiplicacion antes que la suma. Cuando se utilice ambos es mejor utilizar parentesis.

-Filtrar fechas correctamente

`WHERE Fecha >= '2026-03-01' AND Fecha < '2026-04-01'`                                             
<

Cuidado con BETWEEN en columnas con hora: BETWEEN '2026-03-01' AND '2026-03-31' excluye casi todo el dia 31
porque ''2026-03-31 equivale a 2026-03-31 00:00:00

-TOP y paginacion

`SELECT TOP (3) Nombre, Precio`
`FROM Productos`
`ORDER BY Precio DESC`

La paginacion estandar en SQL Server es OFFSET ... FETCH, y exige un ORDER BY:

```
DECLARE @Pagina INT = 2;
DECLARE @TamanoPagina INT = 5;

SELECT Id, Nombre, Precio
FROM Productos
ORDER BY Nombre, Id
OFFSET (@Pagina - 1) * @TamanoPagina ROWS
FETCH NEXT @TamanoPagina ROWS ONLY;
```

------------ JOINS --------------

JOIN | Que filas conserva

INNER JOIN | Solo las que tienen pareja en ambas tablas
LEFT JOIN | Todas las de la izquierda; las de la derecha si hay pareja, si no, NULL
RIGHT JOIN | Lo contrario. Casi no se usa: se escribe como LEFT invirtiendo las tablas
FULL JOIN | Todas las de ambos lados, con NULL donde no hay pareja
CROSS JOIN | Cada fila de una con cada fila de la otra (producto cartesiano)

JOIN a secas es INNER JOIN

Cada JOIN se agrega al resultado del anterior:

```
SELECT p.Id, c.Nombre AS Cliente, pr.Nombre AS Producto, pd.Cantidad
FROM Pedidos p
JOIN Clientes c ON c.Id = p.ClienteId
JOIN PedidoDetalle pd ON p.PedidoId = p.Id
JOIN Productos pr ON pr.Id = pd.ProductoId;
```

---------- Agregaciones: GROUP BY y HAVING ------------

Ventas

|Id|Vendedor|Monto|Region|Fecha|
|---|---|---|---|---|
|1|Ana|100|Norte|2026-01-10|
|2|Ana|200|Norte|2026-01-25|
|3|Luis|150|Sur|2026-02-03|
|4|Luis|NULL|Sur|2026-02-14|
|5|Sofía|300|NULL|2026-02-20|

1.Funciones de agregacion
Que hacen: Toman muchas filas y devuelven un solo valor

COUNT
```
SELECT 
	COUNT(*) AS TotalFilas,
	COUNT(Monto) AS ConMonto,
	COUNT(DISTINCT Vendedor) AS Vendedores
FROM Ventas;
```
COUNT(*) cuenta filas, sin importar que contengan -> 5.
COUNT(Monto) cuenta los valores que no son NULL -> la fila 4 no cuenta -> 4.
COUNT (DISTINCT Vendedor) cuenta valores distintos: Ana, Luis, Sofia -> 3.

SUM, AVG, MIN, MAX

```
SELECT 
	SUM(Monto) AS Total,
	AVG(Monto) AS Promedio,
	MIN(Monto) AS Minimo,
	MAX(Monto) Maximo
FROM Ventas;
```
|Total|Promedio|Minimo|Maximo|
|---|---|---|---|
|750.00|187.50|100.00|300.00|

Clave: todas ignora los NULL. El promedio es 750 / 4, no /5. Si quisieras contar ese NULL como 0, tendrias que reemplazarlo antes.

2. ISNULL y COALESCE: reemplazar NULL
Que hacen: si el valor es NULL, devuelven un reemplazo. Son el equivalente del ?? en C#.

```
SELECT ISNULL(NULL, 0);   --0
SELECT ISNULL(250, 0);  -- 250
SELECT COALESCE(NULL, NULL, 'Sin dato');  --'Sin dato'
```

ISNULL(valor, reemplazo): exactamente dos argumentos. Es propio de SQL Server.
COALESCE(a, b, c, ....): devuelve el primero que no sea NULL de la lista. Es estándar SQL y funciona en cualquier motor.

Aplicado al promedio:

SELECT AVG(ISNULL(Monto, 0)) AS PromedioConCeros 
FROM Ventas;

PromedioConCeros = 150.00

Ahora la fila 4 cuenta como 0: 750 / 5 = 150

3. La trampa del AVG con enteros (y que es CAST)

```
SELECT 5 / 2;      -- 2
SELECT 5 / 2.0;    -- 2.500000
```

AVG sobre una columna INT tiene el mismo problema. Con una tabla Inventario cuyo Stock es int y vale 1, 2 y 2:

```
SELECT AVG(Stock) FROM Inventario;   -- 1   (el real es 1.67)
```

CAST convierte un valor a otro tipo: CAST(valor AS tipo)

```
SELECT CAST('123' AS INT);            -- 123
SELECT CAST(5 AS DECIMAL(10,2));      -- 5.00
```
Entonces, para un promedio correcto:

```
SELECT AVG(CAST(Stock AS DECIMAL(10,2))) FROM Inventario;   -- 1.666666
```

4. GROUP BY: agregar por grupos
Que hace: en lugar de un solo resultado para toda la tabla, parte las filas en grupos segun una columna y aplica la agregacion a cada grupo por separado.

```
SELECT Vendedor, COUNT(*) AS NumVentas, SUM(Monto) AS Total
FROM Ventas
GROUP BY Vendedor;
```

Como lo hace:
	Arma los grupos
		Ana -> filas 1,2
		Luis -> filas 3,4
		Sofia -> fila 5
	Aplica COUNT y SUM **dentro de cada grupo**
Básicamente aplica todo lo del SELECT en cada grupo que hizo.

|Vendedor | NumVentas | Total
|---|---|---|
|Ana| 2| 300.00|
|Luis | 2 | 150.00|
|Sofia| 1 | 300.00|

Luis tiene 2 ventas pero suma 150: el NULL cuenta en COUNT(*) y no en SUM

Si se necesita ordenado se agrega ORDER BY.

NULL forma su propio grupo

SELECT Region, COUNT(*) AS NumVentas
FROM Ventas
GROUP BY Region;

|Region| NumVentas
|---|---|
|Norte | 2|
|Sur| 2|
|NULL|1|

Las filas con Region = Null no desaparecen: se agrupan juntas.

-- Varias Columnas --

```
SELECT Region, Vendedor, COUNT(*) AS NumVentas
FROM Ventas
GROUP BY Region, Vendedor;
```

|Region| Vendedor| NumVentas|
|---|---|---|
|Norte | Ana| 2|
|Sur| Luis| 2|
|NULL | Sofia | 1|

**Cada combinacion distinta de las columnas es un grupo!**

**La regla del GROUP BY**
Toda columna del SELECT que no este dentro de una funcion de agregacion tiene que estar en el GROUP BY:

```
SELECT Vendedor, Region, COUNT(*)
FROM Ventas
GROUP BY Vendedor; 
-- Error: Column 'Ventas.Region' is invalid in the select list because it is not -- contained in either an -- aggregate function or the GROUP BY clause.
```

5. Agrupar por una Expresion: YEAR y MONTH
Que hacen: extraen una parte de una fecha.

```
SELECT YEAR('2026-02-14'); -- 2026
SELECT MONTH('2026-02-14') -- 2
```

Puedes agrupar por el resultado de una funcion, no solo por una columna:

```
SELECT YEAR(Fecha) AS Anio, MONTH(Fecha) AS Mes,
	COUNT(*) AS NumVentas, SUM(Monto) AS Total
FROM Ventas
GROUP BY YEAR(Fecha), MONTH(Fecha);
```

|Anio| Mes | NumVentas | Total|
|---|---|---|---|
|2026| 1| 2| 300.00|
|2026| 2| 3| 450.00|

6. WHERE vs HAVING
Que hacen: 
	WHERE filtra filas, antes de agrupar.
	HAVING filtra grupos, despues de agrupar

-WHERE

```
SELECT Vendedor, SUM(Monto) AS Total
FROM Ventas
WHERE Monto >= 150
GROUP BY Vendedor;
```

Primero el WHERE deja solo las filas 2, 3 y 5 (la 1 tiene 100 y la 4 tiene NULL). Luego agrupa:

|Vendedor| Total|
|---|---|
|Ana| 200.00|
|Luis| 150.00|
|Sofia| 300.00|

-HAVING

```
SELECT Vendedor, SUM(Monto) AS Total
FROM Ventas
GROUP BY Vendedor
HAVING SUM(Monto) >= 300;
```

Primero agrupa con todas la filas (Ana 300, Luis 150, Sofia 300). Luego el HAVING descarta los grupos que no cumplen

|Vendedor| Total|
|---|---|
|Ana| 300.00|
|Sofia| 300.00|

Por que no se puede usar SUM en el WHERE

SELECT Vendedor, SUM(Monto)
FROM Ventas
WHERE SUM(Monto) >= 300
GROUP BY Vendedor;

Por el orden logico WHERE se ejecuta antes del GROUP BY, asi que en ese momento los grupos todavia no existen y no hay nada que sumar.

7. LEFT JOIN + COUNT: incluir los que tienen cero

|Categorias|||Productos||
|---|---|---|---|---|
|**Id**|**Nombre**||**Id**|**CategoriaId**|
|1|A||10|1|
|2|B||11|1|

|c.Id|c.Nombre|p.Id|
|---|---|---|
|1|A|10|
|1|A|11|
|2|B|NULL|

La categoria B no tiene productos. El LEFT JOIN produceÑ

|c.Id|c.Nombre|p.Id|
|---|---|---|
|1|A|10|
|1|A|11|
|2|B|NULL|

Ahora compara:

```
SELECT c.Nombre, COUNT(*) ConAsterisco, COUNT(p.Id) AS ConColumna
FROM Categoria c
LEFT JOIN Productos p ON p.CategoriaId = c.Id
GROUP BY c.Nombre;
```

|Nombre|ConAsterisco|ConColumna|
|---|---|---|
|A|2|2|
|B|**1**|**0**|

Count(*) cuenta la fila B aunque este llena de NULL. COUNT(p.Id) ignora el NULL y da el 0 correcto. Lo recomendable es que despues de un LEFT JOIN, cuenta una columna de la tabla derecha, nunca *.

8. La Trampa de agregar despues de un JOIN

|Pedidos|||Detalle||
|---|---|---|---|---|
|**Id**|**CostoEnvio**||**PedidoId**|**Producto**|
|1|50||1|X|
|2|80||1|Y|
||||1|Z|
||||2|X|

Al unirlas el Pedido aparece 3 veces, una por cada linea:

|p.Id|CostoEnvio|Producto|
|---|---|---|
|1|50|X|
|1|50|Y|
|1|50|Z|
|2|80|X|

```
SELECT COUNT(*) AS Lineas, 
	COUNT(DISTINCT p.Id) AS Pedidos,
	SUM(p.CostoEnvio) AS EnvioMal
FROM Pedidos p
JOIN Detalle d ON d.PedidoId = p.Id;
```
|Lineas|Pedidos|EnvioMal|
|---|---|---|
|4|2|230|

- COUNT(*) Cuenta lineas, no pedidos.
- COUNT(DISTINCT p.Id) Si cuenta pedidos: 2
- SUM(p.CostoEnvio) da 230 en vez de 130, porque el 50 se sumo 3 veces.

9. Recordatorio: EXISTS Y NOT EXISTS

Que hacen: EXISTS (subconsulta) es verdadero si la subconsulta devuelve al menos una fila. NOT EXISTS, es verdadero si no devuelve ninguna. No les importa que columnas devuelve, solo si hay filas; por eso se escribe SELECT 1.

SELECT c.Nombre
FROM Categorias c
WHERE NOT EXISTS (
	SELECT 1
	FROM Productos p
	WHERE p.CateogriaId = c.Id
);

Como lo hace: para cada categoria, ejecuta la subconsulta usando el c.Id de esa fila (por eso se llama correlacionada):

A -> hay productos con CategoriaId = 1? Si -> NOT EXISTS FALSO -> se descarta.
B -> hay productos con CategoriaId = 2? No -> NOT EXISTS Verdadero -> se conserva.

|Nombre|
|---|
|B|

La subconsulta puede tener JOIN adentro, igual que cualquier SELECT.

1.- 10, 8 y 5. Todas las filas, Todas las filas que no sean NULL y Todas las filas distinguidas por ciudad igualmente descartando el NULL.

2.- Por la regla del GROUP BY, como Region no pertenece a una funcion de agregacion, es necesaria colocarla en el GROUP BY para agruparla junto con el vendedor, no entendi la Pista, si eso pasa se crea otra agrupacion con Ana Sur porque es otra combinacion entre Region y vendedor.


