CREATE VIEW v_listing_status AS
SELECT l.*, v.model_id, v.first_reg_date, RIGHT(v.vin,4) AS vin_tail, m.brand, m.model_name,
       d.listing_id AS sold_listing_id,
       CASE WHEN d.listing_id IS NOT NULL THEN '已售'
            WHEN l.publish_flag='ON' THEN '在售' ELSE '已撤牌' END AS status_name
FROM listing l JOIN vehicle v USING(vehicle_id) JOIN car_model m USING(model_id)
LEFT JOIN deal d USING(listing_id);

CREATE VIEW v_deal_detail AS
SELECT d.listing_id,d.buyer_id,l.seller_id,s.nickname AS seller_name,b.nickname AS buyer_name,
       m.brand,m.model_name,d.deal_price,d.dealt_at
FROM deal d JOIN listing l USING(listing_id)
JOIN vehicle v USING(vehicle_id) JOIN car_model m USING(model_id)
JOIN account s ON s.account_id=l.seller_id JOIN account b ON b.account_id=d.buyer_id;

DELIMITER $$
CREATE TRIGGER tr_listing_price_history AFTER UPDATE ON listing FOR EACH ROW
BEGIN
  IF NEW.asking_price <> OLD.asking_price THEN
    INSERT INTO price_change(listing_id,old_price,new_price)
    VALUES(NEW.listing_id,OLD.asking_price,NEW.asking_price);
  END IF;
END$$

CREATE PROCEDURE sp_register_deal(IN p_seller INT UNSIGNED, IN p_listing INT UNSIGNED,
                                  IN p_buyer INT UNSIGNED, IN p_price DECIMAL(12,2))
SQL SECURITY DEFINER
BEGIN
  DECLARE owner_id INT UNSIGNED DEFAULT NULL;
  DECLARE flag_value VARCHAR(3);
  DECLARE intent_value VARCHAR(10) DEFAULT NULL;
  SELECT seller_id,publish_flag INTO owner_id,flag_value FROM listing
    WHERE listing_id=p_listing FOR UPDATE;
  IF owner_id IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='挂牌不存在'; END IF;
  IF p_seller IS NULL OR p_seller<>owner_id THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='只有本车卖家可成交'; END IF;
  IF EXISTS (SELECT 1 FROM deal WHERE listing_id=p_listing FOR UPDATE) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='该车已成交';
  END IF;
  IF flag_value<>'ON' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='挂牌已撤下'; END IF;
  IF p_buyer=owner_id THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='不能购买自己的车'; END IF;
  IF p_price IS NULL OR p_price<=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='成交价须为正数'; END IF;
  SELECT intent_state INTO intent_value FROM purchase_intent
    WHERE listing_id=p_listing AND buyer_id=p_buyer FOR UPDATE;
  IF intent_value IS NULL OR intent_value<>'ACTIVE' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='买家没有有效意向';
  END IF;
  INSERT INTO deal(listing_id,buyer_id,deal_price) VALUES(p_listing,p_buyer,p_price);
  UPDATE purchase_intent SET intent_state='CLOSED' WHERE listing_id=p_listing AND intent_state='ACTIVE';
  SELECT p_listing AS receipt_id;
END$$
DELIMITER ;
