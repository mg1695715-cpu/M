-- 1) Remplace TON_EMAIL@exemple.com par TON e-mail d'administrateur (une seule fois, plus bas)
create table products(id bigint generated always as identity primary key,name text not null,price int not null check(price>0),category text default 'Hommes',image_url text,created_at timestamptz default now());
create table videos(id bigint generated always as identity primary key,title text not null,url text not null,product_id bigint references products(id) on delete set null,created_at timestamptz default now());
create table orders(id bigint generated always as identity primary key,user_id uuid default auth.uid() references auth.users(id),user_name text,contact text,address text,items jsonb not null,total int not null,wave_number text,wave_ref text,status text default 'En vérification',created_at timestamptz default now());
create function is_admin() returns boolean language sql stable as $$ select lower(coalesce(auth.jwt()->>'email',''))=lower('TON_EMAIL@exemple.com') $$;
alter table products enable row level security;alter table videos enable row level security;alter table orders enable row level security;
create policy "lire articles" on products for select using(true);
create policy "admin articles" on products for all using(is_admin()) with check(is_admin());
create policy "lire videos" on videos for select using(true);
create policy "admin videos" on videos for all using(is_admin()) with check(is_admin());
create policy "client cree commande" on orders for insert to authenticated with check(user_id=auth.uid());
create policy "client voit ses commandes" on orders for select to authenticated using(user_id=auth.uid() or is_admin());
create policy "admin modifie commandes" on orders for update using(is_admin()) with check(is_admin());
insert into storage.buckets(id,name,public) values('media','media',true) on conflict do nothing;
create policy "lire medias" on storage.objects for select using(bucket_id='media');
create policy "admin envoie medias" on storage.objects for insert with check(bucket_id='media' and is_admin());
create policy "admin supprime medias" on storage.objects for delete using(bucket_id='media' and is_admin());
