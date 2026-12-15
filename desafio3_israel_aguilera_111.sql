-- DESAFÍO 3 - CONSULTAS EN MÚLTIPLES TABLAS


-- Creación de la base de datos
CREATE DATABASE desafio3_israel_aguilera_111;


\c desafio3_israel_aguilera_111;

-- Creacion tabla usuarios
CREATE TABLE usuarios (
    id SERIAL,
    email VARCHAR,
    nombre VARCHAR,
    apellido VARCHAR,
    rol VARCHAR
);

-- Insertar datos
INSERT INTO usuarios (email, nombre, apellido, rol)
VALUES ('juan.perez@email.com', 'Juan', 'Perez', 'administrador');

INSERT INTO usuarios (email, nombre, apellido, rol)
VALUES ('mario.gonzalez@email.com', 'Mario', 'González', 'usuario');

INSERT INTO usuarios (email, nombre, apellido, rol)
VALUES ('carlos.soto@email.com', 'Carlos', 'Soto', 'usuario');

INSERT INTO usuarios (email, nombre, apellido, rol)
VALUES ('ivan.diaz@email.com', 'Ivan', 'Diaz', 'usuario');

INSERT INTO usuarios (email, nombre, apellido, rol)
VALUES ('pablo.roble@email.com', 'Pablo', 'Robles', 'usuario');


-- Tabla posts (Articulos)
CREATE TABLE posts (
    id SERIAL,
    titulo VARCHAR,
    contenido TEXT,
    fecha_creacion TIMESTAMP,
    fecha_actualizacion TIMESTAMP,
    destacado BOOLEAN,
    usuario_id BIGINT
);

-- El post con id 1 y 2 deben pertenecer al usuario administrador
INSERT INTO posts (titulo, contenido, fecha_creacion, fecha_actualizacion, destacado, usuario_id)
VALUES (
    'Introducción a la IA',
    'Guía inicial para dar tus primeros pasos en la IA.',
    '2026-12-08 18:00:00',
    '2026-12-10 21:00:00',
    true,
    1
);

INSERT INTO posts (titulo, contenido, fecha_creacion, fecha_actualizacion, destacado, usuario_id)
VALUES (
    'Desarrollo con IA',
    'Cómo comenzar a desarrollar con IA.',
    '2026-12-11 18:00:00',
    '2026-12-13 21:00:00',
    true,
    1
);

-- Posts 3 y 4: usuarios que no son administrador (usuario_id = 2 y 3).
INSERT INTO posts (titulo, contenido, fecha_creacion, fecha_actualizacion, destacado, usuario_id)
VALUES (
    'Automatizar con IA',
    'Uso de automatizaciones con IA.',
    '2026-12-15 18:00:00',
    '2024-12-17 21:00:00',
    false,
    2
);

INSERT INTO posts (titulo, contenido, fecha_creacion, fecha_actualizacion, destacado, usuario_id)
VALUES (
    'Consultas SQL con IA',
    'Generar consultas con IA.',
    '2026-12-18 18:00:00',
    '2026-12-20 21:00:00',
    false,
    3
);

-- Post 5: sin usuario_id asignado (NULL).
INSERT INTO posts (titulo, contenido, fecha_creacion, fecha_actualizacion, destacado, usuario_id)
VALUES (
    'Uso de IA avanzado',
    'Manejo avanzado de la IA con CLAUDE.',
    '2026-12-23 18:00:00',
    '2026-12-26 21:00:00',
    false,
    NULL
);

-- Tabla comentarios
CREATE TABLE comentarios (
    id SERIAL,
    contenido TEXT,
    fecha_creacion TIMESTAMP,
    usuario_id BIGINT,
    post_id BIGINT
);

-- Comentarios 1, 2 y 3: post 1, usuarios 1, 2 y 3 respectivamente.
INSERT INTO comentarios (contenido, fecha_creacion, usuario_id, post_id)
VALUES ('introducción de la IA para principiantes.', '2026-12-11 12:00:00', 1, 1);

INSERT INTO comentarios (contenido, fecha_creacion, usuario_id, post_id)
VALUES ('Explicacion de todos los tema de desarrollo con IA.', '2024-12-13 15:00:00', 2, 1);

INSERT INTO comentarios (contenido, fecha_creacion, usuario_id, post_id)
VALUES ('Muy buena forma de implementar automatizacion con IA.', '2026-12-18 12:00:00', 3, 1);

-- Comentarios 4 y 5: post 2, usuarios 1 y 2 respectivamente.
INSERT INTO comentarios (contenido, fecha_creacion, usuario_id, post_id)
VALUES ('Excelente forma de aplicar desarrollo de bd con IA.', '2026-12-22 10:00:00', 1, 2);

INSERT INTO comentarios (contenido, fecha_creacion, usuario_id, post_id)
VALUES ('Listos para el manejo avanzado de CLAUDE.', '2026-12-27 19:00:00', 2, 2);



-- REQUERIMIENTO 2 - Cruza los datos de la tabla usuarios y posts, mostrando las siguientes columnas: nombre y email del usuario junto al título y contenido del post.
SELECT usuarios.nombre, usuarios.email, posts.titulo, posts.contenido
FROM usuarios INNER JOIN posts ON usuarios.id = posts.usuario_id;


-- REQUERIMIENTO 3 - Muestra el id, título y contenido de los posts de los administradores.
-- a. El administrador puede ser cualquier id.

SELECT posts.id, posts.titulo, posts.contenido
FROM posts INNER JOIN usuarios ON posts.usuario_id = usuarios.id
WHERE usuarios.rol = 'administrador';


-- REQUERIMIENTO 4 - Cuenta la cantidad de posts de cada usuario.
-- b. La tabla resultante debe mostrar el id e email del usuario junto con la cantidad de posts de cada usuario.
SELECT usuarios.id, usuarios.email, COUNT(posts.id)
FROM usuarios LEFT JOIN posts ON usuarios.id = posts.usuario_id
GROUP BY usuarios.id, usuarios.email;



-- REQUERIMIENTO 5 - Muestra el email del usuario que ha creado más posts.
-- c. Aquí la tabla resultante tiene un único registro y muestra solo el email.

SELECT usuarios.email
FROM usuarios INNER JOIN posts ON usuarios.id = posts.usuario_id GROUP BY usuarios.id, usuarios.email
ORDER BY COUNT(posts.id) DESC
LIMIT 1;


-- REQUERIMIENTO 6 - Muestra la fecha del último post de cada usuario.

SELECT usuarios.id, usuarios.email, MAX(posts.fecha_creacion)
FROM usuarios INNER JOIN posts ON usuarios.id = posts.usuario_id
GROUP BY usuarios.id, usuarios.email;


-- REQUERIMIENTO 7 - Muestra el título y contenido del post (artículo) con más comentarios.

SELECT posts.titulo, posts.contenido FROM posts INNER JOIN comentarios ON posts.id = comentarios.post_id
GROUP BY posts.id, posts.titulo, posts.contenido
ORDER BY COUNT(comentarios.id) DESC
LIMIT 1;


-- REQUERIMIENTO 8 - Muestra en una tabla el título de cada post, el contenido de cada post y el
-- contenido de cada comentario asociado a los posts mostrados, junto con el email del usuario que lo escribió.

SELECT posts.titulo, posts.contenido AS contenido_post, comentarios.contenido AS contenido_comentario, usuarios.email 
FROM posts INNER JOIN comentarios ON posts.id = comentarios.post_id INNER JOIN usuarios ON comentarios.usuario_id = usuarios.id;


-- REQUERIMIENTO 9 - Muestra el contenido del último comentario de cada usuario.

SELECT usuarios.email, comentarios.contenido FROM usuarios INNER JOIN comentarios ON usuarios.id = comentarios.usuario_id WHERE comentarios.fecha_creacion = (
    SELECT MAX(fecha_creacion)
    FROM comentarios
    WHERE usuario_id = usuarios.id
);

-- REQUERIMIENTO 10 - Muestra los emails de los usuarios que no han escrito ningún comentario.

SELECT usuarios.email FROM usuarios LEFT JOIN comentarios ON usuarios.id = comentarios.usuario_id
GROUP BY usuarios.id, usuarios.email
HAVING COUNT(comentarios.id) = 0;