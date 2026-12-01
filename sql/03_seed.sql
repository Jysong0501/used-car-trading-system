SET time_zone = '+08:00';
START TRANSACTION;
SET @demo_hash='pbkdf2:sha256:600000$1f1Uef0luUtoAJBK$5d317b776221bad888cd7b4bfa4460781ac7fb037dec52c1bebeec62f2003b34';
INSERT INTO account(login_name,password_hash,nickname,role_code) VALUES
('seller',@demo_hash,'林越','MEMBER'),('buyer1',@demo_hash,'顾宁','MEMBER'),
('buyer2',@demo_hash,'许航','MEMBER'),('stats',@demo_hash,'统计员','ADMIN');
INSERT INTO car_model(brand,model_name) VALUES ('丰田','卡罗拉'),('本田','思域'),('大众','高尔夫');
INSERT INTO vehicle(vin,model_id,first_reg_date) VALUES
('TESTCAR0000000001',1,'2020-05-12'),('TESTCAR0000000002',2,'2019-03-18'),
('TESTCAR0000000003',3,'2018-11-05'),('TESTCAR0000000004',2,'2021-05-22'),('TESTCAR0000000005',3,'2021-10-12');
INSERT INTO listing(vehicle_id,seller_id,mileage_km,condition_note,asking_price,publish_flag) VALUES
(1,1,52000,'按期保养，提供保养记录。',68000,'ON'),(2,1,61000,'轮胎已更换。',72000,'OFF'),
(3,1,78000,'城市通勤使用。',54000,'ON'),(4,1,45000,'内饰整洁。',73500,'ON'),(5,2,32000,'一手家用，随车两把钥匙。',80000,'ON');
INSERT INTO purchase_intent(listing_id,buyer_id,intent_state) VALUES
(1,2,'ACTIVE'),(1,3,'ACTIVE'),(2,3,'CLOSED'),(3,2,'CLOSED'),(4,3,'CLOSED');
INSERT INTO deal(listing_id,buyer_id,deal_price,dealt_at) VALUES
(3,2,50000,DATE_FORMAT(CURRENT_DATE,'%Y-%m-01 09:00:00')),
(4,3,70000,DATE_FORMAT(CURRENT_DATE,'%Y-%m-01 10:00:00'));
COMMIT;
