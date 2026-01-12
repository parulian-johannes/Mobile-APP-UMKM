-- Tambah QRIS ke settings
INSERT INTO settings (setting_key, setting_value) VALUES 
('qris_name', 'QRIS Warung Ajib'),
('qris_image', 'qris_code.jpg'),
('qris_status', 'active')
ON DUPLICATE KEY UPDATE 
setting_value = VALUES(setting_value);

