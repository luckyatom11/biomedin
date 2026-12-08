-- ============================================================
-- CREAR UN USUARIO ADMINISTRADOR (15 oct 2026)
-- ============================================================
-- Sin un admin NO se puede:
--   · abrir "Seleccion de PDF" (la pantalla se cierra sola)
--   · publicar los PDF al Storage (la politica de seguridad lo pide)
--   · entrar a Gestion de Usuarios / Precios por sucursal
--
-- PEGAR EN: Supabase -> SQL Editor -> New query -> Run
-- Es idempotente: se puede correr las veces que sea.
-- ============================================================

-- ------------------------------------------------------------
-- ESTADO ACTUAL
-- ------------------------------------------------------------
--   amartinez@biomedin.mx   recepcion     SI existe en Auth   (web)
--   lab@biomedin.mx         laboratorio  SI existe en Auth   (escritorio)
--   bernabe11@biomedin.mx   laboratorio  NO existe en Auth   (no puede entrar)
--
--   >>> NO HAY NINGUN USUARIO CON ROL 'admin' <<<
--
-- Para que una cuenta exista hay que tenerlas LAS DOS COSAS:
--   1) una fila en public.usuarios  (el perfil: nombre, rol, sucursal)
--   2) una cuenta en auth.users      (con la que se inicia sesion)
-- Las dos deben tener el MISMO correo.
-- ------------------------------------------------------------


-- ============================================================
-- OPCION A (la mas rapida): promover una cuenta que ya existe
-- ============================================================
-- lab@biomedin.mx ya existe en Auth y ya entro a la app, asi que
-- solo hay que darle el rol. Descomenta la linea y corréla:

-- update public.usuarios set rol = 'admin' where email = 'lab@biomedin.mx';


-- ============================================================
-- OPCION B: una cuenta admin nueva y exclusiva
-- ============================================================
-- 1) PRIMERO, en el dashboard de Supabase:
--       Authentication -> Users -> Add user
--         · Email:       admin@biomedin.mx
--         · Password:    (la que quieras)
--         · [x] Auto Confirm User     <-- IMPORTANTE, si no no puede entrar
--
-- 2) DESPUES, corré este bloque (cambia el correo y el nombre):

/*
insert into public.usuarios (nombre, email, password_hash, rol, sucursal_id, activo)
values ('Administrador BioMedin', 'admin@biomedin.mx', 'supabase-auth', 'admin', 1, true)
on conflict (email) do update set rol = 'admin', activo = true;
*/

-- NOTA sobre password_hash: la columna es "not null" por herencia del
-- esquema viejo, pero NO se usa para nada. El login real es contra
-- Supabase Auth (auth.users). Se pone un texto de relleno y ya.


-- ============================================================
-- COMPROBACION (correr al final)
-- ============================================================
-- Debe salir el admin con rol 'admin' y con "si" en la ultima columna.
select u.email,
       u.rol,
       u.activo,
       case when a.email is null then 'FALTA en Auth (no podra entrar)'
            else 'ok' end as cuenta_de_entrada
  from public.usuarios u
  left join auth.users a on lower(a.email) = lower(u.email)
 order by u.rol, u.email;
