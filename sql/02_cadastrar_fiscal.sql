-- Cadastrar um fiscal
-- 1) Authentication > Users > Add user > Create new user
--    (e-mail e senha do fiscal, marcar "Auto Confirm User")
-- 2) Trocar e-mail e nome abaixo e rodar no SQL Editor.
--    admin = true permite remover registros de outros fiscais.

insert into public.fiscais (user_id, nome, admin)
select id, 'Victor', true
from auth.users
where email = 'seu-email@exemplo.com'
on conflict (user_id) do update set nome = excluded.nome, admin = excluded.admin;

-- Conferir quem está cadastrado:
-- select u.email, f.nome, f.admin from public.fiscais f join auth.users u on u.id = f.user_id;
