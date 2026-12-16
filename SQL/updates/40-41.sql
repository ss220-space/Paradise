# Updates DB from 40 to 41
# Adds a table for the survival series of each character slot

CREATE TABLE `character_survival_series` (
	`ckey` VARCHAR(32) NOT NULL,
	`slot` INT(2) NOT NULL,
	`survival_series` INT UNSIGNED NOT NULL DEFAULT 0,
	`last_updated` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
	PRIMARY KEY (`ckey`,`slot`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
