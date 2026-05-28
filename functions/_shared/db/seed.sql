-- 默认管理员账号（密码: admin123，使用 PBKDF2-SHA256 哈希）
INSERT OR IGNORE INTO users (username, email, password, role)
VALUES ('admin', 'admin@miemietu.com', '2a8bdcd472ff00cc767dddd3d48a8b42:fe94db49f2982ff7a5e5d657c5cfbd114b531dfe0fa5eb3abc8215cb5c92cff5', 'admin');

-- 默认分类
INSERT OR IGNORE INTO categories (name, sort_order, icon) VALUES ('金融薅毛', 1, 'bank');
INSERT OR IGNORE INTO categories (name, sort_order, icon) VALUES ('电商优惠', 2, 'shopping-cart');
INSERT OR IGNORE INTO categories (name, sort_order, icon) VALUES ('话费流量', 3, 'phone');
INSERT OR IGNORE INTO categories (name, sort_order, icon) VALUES ('会员权益', 4, 'crown');
INSERT OR IGNORE INTO categories (name, sort_order, icon) VALUES ('其他', 5, 'ellipsis');

-- 热门活动
INSERT OR IGNORE INTO hot_activities (id, title, description, color, sort_order) VALUES (1, '支付宝红包', '每天扫码领红包，最高99元', '#ff6b35', 1);
INSERT OR IGNORE INTO hot_activities (id, title, description, color, sort_order) VALUES (2, '京东白条', '新人开通白条立减30元', '#e74c3c', 2);
INSERT OR IGNORE INTO hot_activities (id, title, description, color, sort_order) VALUES (3, '美团外卖', '新用户首单立减20元', '#f39c12', 3);
INSERT OR IGNORE INTO hot_activities (id, title, description, color, sort_order) VALUES (4, '拼多多百亿补贴', '百亿补贴天天有，拼着买更便宜', '#e91e63', 4);
