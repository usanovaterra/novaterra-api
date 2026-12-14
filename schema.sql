-- Novaterra — estructura de la base de datos (Supabase / PostgreSQL)
-- Pega TODO esto en Supabase → SQL Editor → y dale "Run".
-- Es seguro correrlo varias veces (usa "if not exists"): crea lo que falte y no borra nada.

create table if not exists usuarios (
  id      text primary key,
  email   text unique not null,
  nombre  text,
  salt    text not null,
  hash    text not null,
  creado  timestamptz default now()
);

create table if not exists negocios (
  id          text primary key,
  usuario_id  text not null,
  nombre      text not null,
  tipo        text,
  frase       text,
  creado      timestamptz default now()
);

create table if not exists clientes (
  id          text primary key,
  negocio_id  text not null,
  nombre      text not null,
  total       numeric default 0,
  abonos      jsonb default '[]',
  creado      timestamptz default now()
);

create table if not exists suscripciones (
  usuario_id  text primary key,
  plan        text,
  codigo      text,
  desde       timestamptz,
  vence       timestamptz
);

-- Copia de seguridad completa por usuario (respaldo/restaurar)
create table if not exists respaldos (
  usuario_id  text primary key,
  datos       jsonb,
  fecha       timestamptz default now()
);

-- Clave-valor general (créditos, referidos, etc.)
create table if not exists config (
  clave  text primary key,
  valor  text
);

-- Precios de mercado y vitrina (compra-venta)
create table if not exists precios (
  id     text primary key,
  cat    text,
  nombre text,
  precio numeric,
  fecha  timestamptz default now()
);

create table if not exists vitrina (
  id          text primary key,
  usuario_id  text,
  cat         text,
  estado      text default 'activo',
  datos       jsonb,
  fecha       timestamptz default now()
);

create table if not exists consentimientos (
  id      text primary key,
  version text,
  fecha   timestamptz default now()
);

-- ================== SINCRONIZACIÓN EN TIEMPO REAL ==================
-- Guarda cada registro (cliente, pago, etc.) por aparte, para que
-- todos los computadores de una cuenta vean lo mismo al instante.
create table if not exists sync (
  usuario_id  text not null,
  coleccion   text not null,
  item_id     text not null,
  datos       jsonb,
  borrado     boolean default false,
  version     bigint not null,
  primary key (usuario_id, coleccion, item_id)
);
create index if not exists sync_pull on sync (usuario_id, version);
