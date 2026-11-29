--A)
SELECT p.Id, p.Fecha, p.Estado, c.Nombre AS Cliente, e.Nombre AS NombreEmpleado
FROM Pedidos p 
JOIN Clientes c ON c.Id = P.ClienteId
JOIN Empleados e ON e.Id = p.EmpleadoId;

--B)
SELECT c.Id, c.Nombre AS Categoria, p.Nombre AS Producto
FROM Categorias c
LEFT JOIN Productos p ON p.CategoriaId = c.Id; 

--C)
SELECT c.Nombre AS Cliente 
FROM Clientes c
LEFT JOIN Pedidos p ON p.ClienteId = c.Id
WHERE p.Id IS NULL;

--D)
SELECT p.Nombre AS Producto
FROM Productos p
LEFT JOIN PedidoDetalle pd ON pd.ProductoId = p.Id
WHERE pd.ProductoId IS NULL;

--E)
SELECT c.Nombre, pr.Nombre, pd.Cantidad, pd.PrecioUnitario, (pd.Cantidad * pd.PrecioUnitario) AS Subtotal
FROM PedidoDetalle pd
JOIN Pedidos p ON p.Id = pd.PedidoId
JOIN Clientes c ON c.Id = p.ClienteId
JOIN Productos pr ON pr.Id = pd.ProductoId
WHERE p.Id = 1;

--F)
SELECT e.Nombre AS Empleado, e.Puesto AS Puesto, ISNULL(j.Nombre, 'Sin jefe') AS Jefe 
FROM Empleados e
LEFT JOIN Empleados j ON j.Id = e.JefeId

--G)
SELECT c.Id, c.Nombre, p.Id AS Id_Pedido_Cancelado
FROM Clientes c
LEFT JOIN Pedidos p ON p.ClienteId = c.Id AND p.Estado = 'Cancelado';

SELECT c.Id, c.Nombre, p.Id AS Id_Pedido_Cancelado
FROM Clientes c
LEFT JOIN Pedidos p ON p.ClienteId = c.Id
WHERE p.Estado = 'Cancelado';
-- Devuelve solo solo dos filas porque WHERE filtra solo los pedidos que sean cancelados despues de haberse traido
-- todos los pedidos de todos los clientes. Por lo que entiendo colocarlo de esa manera en el ON hace que se traiga los Pedidos que se relacionen
-- por Id y el estado del pedido forzozamente y left hace que se traiga todos los clientes y los pedidos que no cumplen esa relacion se quedan como NULL.

--H)
SELECT c.Id, c.Nombre
FROM Clientes c
JOIN Pedidos p ON p.ClienteId = c.Id
JOIN PedidoDetalle pd ON pd.PedidoId = p.Id
JOIN Productos pr ON pr.Id = pd.ProductoId
WHERE pr.CategoriaId = 2
--Salen porque JOIN multiplica filas, en este caso porque un cliente puede tener varios pedidos con varios pedidosDetalle de productos que pertenecen a electronica dentro de los pedidos que este haga.
-- O sea es una multiplicacion entre el Cliente por la cantidad de pedidos por la cantidad de Productos que sean de electronica.


SELECT DISTINCT c.Id, c.Nombre
FROM Clientes c
JOIN Pedidos p ON p.ClienteId = c.Id
JOIN PedidoDetalle pd ON pd.PedidoId = p.Id
JOIN Productos pr ON pr.Id = pd.ProductoId
WHERE pr.CategoriaId = 2