--A)
SELECT Estado, COUNT(*) AS Pedidos
FROM Pedidos
GROUP BY Estado;

--B)
SELECT c.Nombre AS NombreCategoria, Count(p.CategoriaId) AS CantidadProductos, AVG(p.Precio) AS PrecioPromedio
FROM Categorias c
LEFT JOIN Productos p ON p.CategoriaId = c.Id
GROUP BY c.Nombre;

--C)
SELECT ped.Id, SUM(pd.Cantidad * pd.PrecioUnitario) AS TotalVendido
FROM Pedidos ped
JOIN PedidoDetalle pd ON pd.PedidoId = ped.Id
WHERE ped.Estado <> 'Cancelado'
GROUP BY ped.Id
ORDER BY TotalVendido DESC;

--D)
SELECT c.Nombre, SUM(pd.PrecioUnitario * pd.Cantidad)
FROM Clientes c
JOIN Pedidos p ON p.ClienteId = c.Id
JOIN PedidoDetalle pd ON pd.PedidoId = p.Id 
WHERE p.Estado <> 'Cancelado'
GROUP BY c.Nombre
HAVING SUM(pd.PrecioUnitario * pd.Cantidad) > 5000;

--E)
SELECT MONTH(p.Fecha) AS Mes, COUNT(DISTINCT p.Id) AS Pedidos, SUM(pd.Cantidad * pd.PrecioUnitario) AS TotalVendido
FROM Pedidos p
JOIN PedidoDetalle pd ON pd.PedidoId = p.Id
WHERE YEAR(p.Fecha) = '2026'
GROUP BY MONTH(p.Fecha);

--F)
SELECT p.Nombre AS Producto, SUM(pd.Cantidad) AS Unidades
FROM PedidoDetalle pd
JOIN Productos p ON p.Id = pd.ProductoId
GROUP BY p.Nombre
HAVING SUM(pd.Cantidad) >= 10
ORDER BY SUM(pd.Cantidad) DESC;

--G)
SELECT e.Nombre AS Empleado, COUNT(p.Id) AS Numero_Pedidos
FROM Empleados e
LEFT JOIN Pedidos p ON p.EmpleadoId = e.Id
GROUP BY e.Nombre;

--H)
SELECT p.Nombre AS Nombre_Producto
FROM Productos p
WHERE NOT EXISTS(
	SELECT 1
	FROM PedidoDetalle pd
	JOIN Pedidos ped ON ped.Id = pd.PedidoId
	WHERE pd.ProductoId = p.Id AND ped.Estado <> 'Cancelado'
);