CREATE TABLE `fueling_requests` (
	`id` INT(11) NOT NULL AUTO_INCREMENT,
	`requested_by` VARCHAR(50) NOT NULL DEFAULT '' COLLATE 'utf8_general_ci',
	`station_id` TINYINT(4) NOT NULL,
	`status` TINYINT(4) NOT NULL DEFAULT '0',
	`liters` TINYINT(4) NOT NULL,
	`budget` MEDIUMINT(9) NOT NULL,
	PRIMARY KEY (`id`) USING BTREE,
	INDEX `id` (`id`) USING BTREE
)
COLLATE='utf8_general_ci'
ENGINE=InnoDB
;
