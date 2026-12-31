-- Tables for the music store data. Safe to rerun: existing tables are kept.
-- Parent tables come first so that foreign keys can refer to them.

CREATE TABLE IF NOT EXISTS artist (
    artist_id integer PRIMARY KEY,
    name      text NOT NULL
);

CREATE TABLE IF NOT EXISTS album (
    album_id  integer PRIMARY KEY,
    title     text NOT NULL,
    artist_id integer NOT NULL REFERENCES artist
);

CREATE TABLE IF NOT EXISTS genre (
    genre_id integer PRIMARY KEY,
    name     text NOT NULL
);

CREATE TABLE IF NOT EXISTS media_type (
    media_type_id integer PRIMARY KEY,
    name          text NOT NULL
);

CREATE TABLE IF NOT EXISTS track (
    track_id      integer PRIMARY KEY,
    name          text NOT NULL,
    album_id      integer NOT NULL REFERENCES album,
    media_type_id integer NOT NULL REFERENCES media_type,
    genre_id      integer NOT NULL REFERENCES genre,
    composer      text,
    milliseconds  integer NOT NULL CHECK (milliseconds > 0),
    bytes         bigint NOT NULL CHECK (bytes > 0),
    unit_price    numeric(10, 2) NOT NULL CHECK (unit_price >= 0)
);

CREATE TABLE IF NOT EXISTS employee (
    employee_id integer PRIMARY KEY,
    last_name   text NOT NULL,
    first_name  text NOT NULL,
    title       text NOT NULL,
    reports_to  integer REFERENCES employee,
    levels      text NOT NULL,
    birthdate   date NOT NULL,
    hire_date   date NOT NULL,
    address     text NOT NULL,
    city        text NOT NULL,
    state       text NOT NULL,
    country     text NOT NULL,
    postal_code text NOT NULL,
    phone       text NOT NULL,
    fax         text NOT NULL,
    email       text NOT NULL
);

CREATE TABLE IF NOT EXISTS customer (
    customer_id    integer PRIMARY KEY,
    first_name     text NOT NULL,
    last_name      text NOT NULL,
    company        text,
    address        text NOT NULL,
    city           text NOT NULL,
    state          text,
    country        text NOT NULL,
    postal_code    text,
    phone          text,
    fax            text,
    email          text NOT NULL,
    support_rep_id integer NOT NULL REFERENCES employee
);

CREATE TABLE IF NOT EXISTS invoice (
    invoice_id          integer PRIMARY KEY,
    customer_id         integer NOT NULL REFERENCES customer,
    invoice_date        date NOT NULL,
    billing_address     text NOT NULL,
    billing_city        text NOT NULL,
    billing_state       text,
    billing_country     text NOT NULL,
    billing_postal_code text,
    total               numeric(10, 2) NOT NULL CHECK (total >= 0)
);

CREATE TABLE IF NOT EXISTS invoice_line (
    invoice_line_id integer PRIMARY KEY,
    invoice_id      integer NOT NULL REFERENCES invoice,
    track_id        integer NOT NULL REFERENCES track,
    unit_price      numeric(10, 2) NOT NULL CHECK (unit_price >= 0),
    quantity        integer NOT NULL CHECK (quantity > 0)
);

CREATE TABLE IF NOT EXISTS playlist (
    playlist_id integer PRIMARY KEY,
    name        text NOT NULL
);

CREATE TABLE IF NOT EXISTS playlist_track (
    playlist_id integer NOT NULL REFERENCES playlist,
    track_id    integer NOT NULL REFERENCES track,
    PRIMARY KEY (playlist_id, track_id)
);

-- PostgreSQL does not index foreign keys automatically, so index the ones used in joins.
CREATE INDEX IF NOT EXISTS idx_album_artist ON album (artist_id);
CREATE INDEX IF NOT EXISTS idx_track_album ON track (album_id);
CREATE INDEX IF NOT EXISTS idx_track_genre ON track (genre_id);
CREATE INDEX IF NOT EXISTS idx_track_media_type ON track (media_type_id);
CREATE INDEX IF NOT EXISTS idx_customer_support_rep ON customer (support_rep_id);
CREATE INDEX IF NOT EXISTS idx_invoice_customer ON invoice (customer_id);
CREATE INDEX IF NOT EXISTS idx_invoice_date ON invoice (invoice_date);
CREATE INDEX IF NOT EXISTS idx_invoice_line_invoice ON invoice_line (invoice_id);
CREATE INDEX IF NOT EXISTS idx_invoice_line_track ON invoice_line (track_id);
CREATE INDEX IF NOT EXISTS idx_playlist_track_track ON playlist_track (track_id);
