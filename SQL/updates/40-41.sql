# Updates DB from 40 to 41
# Adds a table for permanent OOC bans

DROP TABLE IF EXISTS `ooc_bans`;
CREATE TABLE `ooc_bans` (
	`ckey` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL,
	`adminckey` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL,
	`reason` mediumtext COLLATE utf8mb4_unicode_ci NOT NULL,
	`bantime` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
	PRIMARY KEY (`ckey`),
	KEY `bantime` (`bantime`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
