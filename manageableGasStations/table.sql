CREATE TABLE `fueling_stations` (
	`id` INT(11) NOT NULL AUTO_INCREMENT,
	`station_id` TINYINT(4) NOT NULL DEFAULT '0',
	`owner` VARCHAR(50) NOT NULL COMMENT 'Citizen ID from the owner character' COLLATE 'utf8_general_ci',
	`tanks_tier` TINYINT(4) NOT NULL DEFAULT '1' COMMENT 'Tier 1 by default',
	`pump_price` MEDIUMINT(9) NOT NULL DEFAULT '25' COMMENT 'This is the default price for the pumps',
	`stored_gas` MEDIUMINT(9) NOT NULL DEFAULT '40' COMMENT 'Stored Liters',
	`empty_date` DATETIME NULL DEFAULT NULL,
	`balance` INT(11) NOT NULL DEFAULT '0',
	PRIMARY KEY (`id`) USING BTREE,
	INDEX `id` (`id`) USING BTREE
)
COLLATE='utf8_general_ci'
ENGINE=InnoDB
;