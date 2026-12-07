ALTER TABLE usuario ADD COLUMN senha_hash VARCHAR(100);

-- Senha temporária "Troque@123" para os usuários cadastrados antes desta migration
UPDATE usuario SET senha_hash = '$2b$10$KKVtEbf8skZQ.9EroJvAK.hjERVIx5nkiAEVjb9pichsyO/r3gsWa';

ALTER TABLE usuario ALTER COLUMN senha_hash SET NOT NULL;