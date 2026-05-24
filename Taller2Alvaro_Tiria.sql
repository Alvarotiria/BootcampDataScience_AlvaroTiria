-- ============================================================
--  TALLER 02 – SQL Práctico (Sakila)
-- ALVARRO TIRIA 
--  Base de datos: SAKILA (MySQL)
--  Descripción: Ejercicios prácticos de SELECT, JOIN, DML y
--               consultas avanzadas sobre la BD Sakila.
-- ============================================================

USE sakila;

-- ============================================================
-- PARTE 1 – SELECT y WHERE
-- ============================================================

-- 1. Mostrar nombre y apellido de todos los clientes
SELECT 
    first_name  AS Nombre,
    last_name   AS Apellido
FROM customer;

-- 2. Películas con duración mayor a 120 minutos
SELECT 
    title       AS Titulo,
    length      AS Duracion_min
FROM film
WHERE length > 120;

-- ============================================================
-- PARTE 2 – ORDER BY
-- ============================================================

-- 1. Ordenar clientes por apellido (A → Z)
SELECT 
    first_name  AS Nombre,
    last_name   AS Apellido
FROM customer
ORDER BY last_name ASC;

-- 2. Top 5 películas más largas
SELECT 
    title       AS Titulo,
    length      AS Duracion_min
FROM film
ORDER BY length DESC
LIMIT 5;

-- ============================================================
-- PARTE 3 – INNER JOIN
-- ============================================================

-- 1. Cantidad pagada y fecha del pago con nombre y apellido del cliente
--    (JOIN entre Payment y Customer)
SELECT 
    c.first_name    AS Nombre,
    c.last_name     AS Apellido,
    p.amount        AS Monto_Pagado,
    p.payment_date  AS Fecha_Pago
FROM payment p
INNER JOIN customer c ON p.customer_id = c.customer_id;

-- 2. Películas alquiladas
--    (JOIN entre Rental → Inventory → Film)
SELECT 
    f.title         AS Pelicula,
    r.rental_date   AS Fecha_Alquiler
FROM rental r
INNER JOIN inventory i ON r.inventory_id = i.inventory_id
INNER JOIN film f      ON i.film_id       = f.film_id;

-- ============================================================
-- PARTE 4 – LEFT JOIN
-- ============================================================

-- 1. Nombre y apellido de clientes SIN pagos
--    (LEFT JOIN Payment - Customer, filtrado con WHERE IS NULL)
SELECT 
    c.first_name    AS Nombre,
    c.last_name     AS Apellido
FROM customer c
LEFT JOIN payment p ON c.customer_id = p.customer_id
WHERE p.payment_id IS NULL;

-- 2. Películas y su duración que NO tienen actores asignados
--    (LEFT JOIN Film - Film_Actor, filtrado con WHERE IS NULL)
SELECT 
    f.title     AS Pelicula,
    f.length    AS Duracion_min
FROM film f
LEFT JOIN film_actor fa ON f.film_id = fa.film_id
WHERE fa.actor_id IS NULL;

-- ============================================================
-- PARTE 5 – INSERT, UPDATE, DELETE (DML)
-- ============================================================

-- IMPORTANTE: siempre usar WHERE en UPDATE y DELETE para evitar
-- modificar/eliminar todos los registros de la tabla.

-- 1. Insertar actor temporal
INSERT INTO actor (first_name, last_name, last_update)
VALUES ('ACTOR', 'TEMPORAL', NOW());

-- 2. Actualizar el actor recién insertado
--    (usamos LAST_INSERT_ID() para referenciar el registro creado)
UPDATE actor
SET 
    first_name  = 'ACTOR',
    last_name   = 'ACTUALIZADO',
    last_update = NOW()
WHERE actor_id = LAST_INSERT_ID();

-- 3. Eliminar el actor temporal (por su ID)
DELETE FROM actor
WHERE actor_id = LAST_INSERT_ID();

-- ============================================================
-- PARTE 6 – Consultas Avanzadas
-- ============================================================

-- 1. Top 5 clientes con mayor total pagado al servicio de rentas
SELECT 
    c.first_name            AS Nombre,
    c.last_name             AS Apellido,
    SUM(p.amount)           AS Total_Pagado
FROM payment p
INNER JOIN customer c ON p.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY Total_Pagado DESC
LIMIT 5;

-- 2. Top 5 películas más alquiladas
--    (JOIN Rental → Inventory → Film, agrupado por película)
SELECT 
    f.title             AS Pelicula,
    COUNT(r.rental_id)  AS Total_Alquileres
FROM rental r
INNER JOIN inventory i ON r.inventory_id = i.inventory_id
INNER JOIN film f      ON i.film_id       = f.film_id
GROUP BY f.film_id, f.title
ORDER BY Total_Alquileres DESC
LIMIT 5;

