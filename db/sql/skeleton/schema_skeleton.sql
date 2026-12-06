
/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;
DROP TABLE IF EXISTS `accession_number_trackers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `accession_number_trackers` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `accession_number` varchar(255) DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_accession_number_trackers_on_accession_number` (`accession_number`),
  KEY `fk_rails_1f5323f4bf` (`creator`),
  KEY `fk_rails_eaeaa1124c` (`updated_by`),
  KEY `fk_rails_ff4a7af235` (`voided_by`),
  CONSTRAINT `fk_rails_1f5323f4bf` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_eaeaa1124c` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_ff4a7af235` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=23173 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `app_settings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `app_settings` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `value` varchar(255) DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_app_settings_on_name` (`name`),
  KEY `fk_rails_6ffb790163` (`creator`),
  KEY `fk_rails_874e81026e` (`updated_by`),
  KEY `fk_rails_17fb13a2e9` (`voided_by`),
  CONSTRAINT `fk_rails_17fb13a2e9` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_6ffb790163` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_874e81026e` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `attributes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `attributes` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `label` varchar(255) NOT NULL,
  `description` text,
  `field_type` varchar(255) NOT NULL DEFAULT 'text',
  `options` text,
  `active` tinyint(1) DEFAULT '1',
  `voided` int DEFAULT '0',
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `index_attributes_on_name` (`name`),
  KEY `index_attributes_on_active` (`active`),
  KEY `index_attributes_on_field_type` (`field_type`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `client_identifier_types`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `client_identifier_types` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `retired` int DEFAULT NULL,
  `retired_by` bigint DEFAULT NULL,
  `retired_reason` varchar(255) DEFAULT NULL,
  `retired_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_19fcfd1174` (`retired_by`),
  KEY `fk_rails_76d55355c3` (`creator`),
  CONSTRAINT `fk_rails_19fcfd1174` FOREIGN KEY (`retired_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_76d55355c3` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `client_identifiers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `client_identifiers` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `client_identifier_type_id` bigint NOT NULL,
  `value` varchar(255) DEFAULT NULL,
  `client_id` bigint NOT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_client_identifiers_on_client_identifier_type_id` (`client_identifier_type_id`),
  KEY `index_client_identifiers_on_client_id` (`client_id`),
  KEY `fk_rails_77f50c4288` (`voided_by`),
  KEY `fk_rails_1d6a18d6aa` (`creator`),
  KEY `index_client_identifiers_on_value_and_client_identifier_type_id` (`value`,`client_identifier_type_id`),
  CONSTRAINT `fk_rails_1d6a18d6aa` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_22aa2c8a94` FOREIGN KEY (`client_id`) REFERENCES `clients` (`id`),
  CONSTRAINT `fk_rails_77f50c4288` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_ef15e53323` FOREIGN KEY (`client_identifier_type_id`) REFERENCES `client_identifier_types` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=18973 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `client_order_print_trails`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `client_order_print_trails` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `order_id` bigint NOT NULL,
  `creator` bigint DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_client_order_print_trails_on_order_id` (`order_id`),
  KEY `fk_rails_d0e284cc0a` (`voided_by`),
  KEY `fk_rails_f6852eeed6` (`creator`),
  CONSTRAINT `fk_rails_7366433044` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`),
  CONSTRAINT `fk_rails_d0e284cc0a` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_f6852eeed6` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=10672 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `clients`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `clients` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `person_id` bigint NOT NULL,
  `uuid` blob,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  `lab_location_id` bigint NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  KEY `index_clients_on_person_id` (`person_id`),
  KEY `fk_rails_8ddb993c38` (`voided_by`),
  KEY `fk_rails_8bd1def1b3` (`creator`),
  KEY `index_clients_on_created_date` (`created_date`),
  KEY `index_clients_on_lab_location_id` (`lab_location_id`),
  KEY `index_clients_on_voided_and_lab_location_id` (`voided`,`lab_location_id`),
  CONSTRAINT `fk_rails_35e1ef5779` FOREIGN KEY (`lab_location_id`) REFERENCES `lab_locations` (`id`),
  CONSTRAINT `fk_rails_3c37d216da` FOREIGN KEY (`person_id`) REFERENCES `people` (`id`),
  CONSTRAINT `fk_rails_8bd1def1b3` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_8ddb993c38` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=18458 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `culture_observations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `culture_observations` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `test_id` bigint NOT NULL,
  `description` text,
  `observation_datetime` datetime(6) DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_culture_observations_on_test_id` (`test_id`),
  KEY `fk_rails_71c231eae4` (`voided_by`),
  KEY `fk_rails_336ba6c926` (`creator`),
  CONSTRAINT `fk_rails_336ba6c926` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_4d1c32762c` FOREIGN KEY (`test_id`) REFERENCES `tests` (`id`),
  CONSTRAINT `fk_rails_71c231eae4` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `current_order_status`;
/*!50001 DROP VIEW IF EXISTS `current_order_status`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `current_order_status` AS SELECT 
 1 AS `order_id`,
 1 AS `status_id`,
 1 AS `name`,
 1 AS `created_date`,
 1 AS `updated_date`,
 1 AS `creator`,
 1 AS `rejection_reason`,
 1 AS `person_talked_to`*/;
SET character_set_client = @saved_cs_client;
DROP TABLE IF EXISTS `current_test_status`;
/*!50001 DROP VIEW IF EXISTS `current_test_status`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `current_test_status` AS SELECT 
 1 AS `test_id`,
 1 AS `status_id`,
 1 AS `name`,
 1 AS `created_date`,
 1 AS `updated_date`,
 1 AS `creator`,
 1 AS `rejection_reason`,
 1 AS `person_talked_to`*/;
SET character_set_client = @saved_cs_client;
DROP TABLE IF EXISTS `departments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `departments` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `retired` int DEFAULT NULL,
  `retired_by` bigint DEFAULT NULL,
  `retired_reason` varchar(255) DEFAULT NULL,
  `retired_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  `nlims_code` varchar(255) DEFAULT NULL,
  `moh_code` varchar(255) DEFAULT NULL,
  `loinc_code` varchar(255) DEFAULT NULL,
  `scientific_name` varchar(255) DEFAULT NULL,
  `preferred_name` varchar(255) DEFAULT NULL,
  `short_name` varchar(255) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_07e4d2e8c0` (`retired_by`),
  KEY `fk_rails_7aef731b14` (`creator`),
  CONSTRAINT `fk_rails_07e4d2e8c0` FOREIGN KEY (`retired_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_7aef731b14` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `diseases`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `diseases` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `voided` int DEFAULT '0',
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint NOT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_28375b9bab` (`creator`),
  KEY `fk_rails_171f5ed44e` (`voided_by`),
  CONSTRAINT `fk_rails_171f5ed44e` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_28375b9bab` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `drilldown_identifiers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `drilldown_identifiers` (
  `id` varchar(36) NOT NULL,
  `data` json DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_drilldown_identifiers_on_id` (`id`),
  KEY `fk_rails_d2ddda1fba` (`creator`),
  KEY `fk_rails_7f55526463` (`updated_by`),
  KEY `fk_rails_1fbc50da0c` (`voided_by`),
  CONSTRAINT `fk_rails_1fbc50da0c` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_7f55526463` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_d2ddda1fba` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `drug_organism_mappings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `drug_organism_mappings` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `drug_id` bigint NOT NULL,
  `organism_id` bigint NOT NULL,
  `retired` int DEFAULT NULL,
  `retired_by` bigint DEFAULT NULL,
  `retired_reason` varchar(255) DEFAULT NULL,
  `retired_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_drug_organism_mappings_on_drug_id` (`drug_id`),
  KEY `index_drug_organism_mappings_on_organism_id` (`organism_id`),
  KEY `fk_rails_9129054208` (`retired_by`),
  KEY `fk_rails_0800e412cf` (`creator`),
  CONSTRAINT `fk_rails_0800e412cf` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_9129054208` FOREIGN KEY (`retired_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_cdb1c20c24` FOREIGN KEY (`drug_id`) REFERENCES `drugs` (`id`),
  CONSTRAINT `fk_rails_fa9cab0372` FOREIGN KEY (`organism_id`) REFERENCES `organisms` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=993 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `drug_susceptibilities`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `drug_susceptibilities` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `test_id` bigint DEFAULT NULL,
  `organism_id` bigint DEFAULT NULL,
  `drug_id` bigint DEFAULT NULL,
  `zone` varchar(255) DEFAULT NULL,
  `interpretation` varchar(255) DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  `mic` varchar(15) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_drug_susceptibilities_on_test_id` (`test_id`),
  KEY `index_drug_susceptibilities_on_organism_id` (`organism_id`),
  KEY `index_drug_susceptibilities_on_drug_id` (`drug_id`),
  KEY `fk_rails_abbf6ef5f4` (`creator`),
  KEY `fk_rails_7531bd17a0` (`voided_by`),
  KEY `fk_rails_eccdf633c6` (`updated_by`),
  CONSTRAINT `fk_rails_4556d79763` FOREIGN KEY (`drug_id`) REFERENCES `drugs` (`id`),
  CONSTRAINT `fk_rails_5272677970` FOREIGN KEY (`test_id`) REFERENCES `tests` (`id`),
  CONSTRAINT `fk_rails_7531bd17a0` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_abbf6ef5f4` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_b96a112ddc` FOREIGN KEY (`organism_id`) REFERENCES `organisms` (`id`),
  CONSTRAINT `fk_rails_eccdf633c6` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `drugs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `drugs` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `short_name` varchar(255) DEFAULT NULL,
  `name` varchar(255) DEFAULT NULL,
  `retired` int DEFAULT NULL,
  `retired_by` bigint DEFAULT NULL,
  `retired_reason` varchar(255) DEFAULT NULL,
  `retired_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  `nlims_code` varchar(255) DEFAULT NULL,
  `moh_code` varchar(255) DEFAULT NULL,
  `loinc_code` varchar(255) DEFAULT NULL,
  `scientific_name` varchar(255) DEFAULT NULL,
  `preferred_name` varchar(255) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_6c278e75fd` (`retired_by`),
  KEY `fk_rails_f659be91a8` (`creator`),
  CONSTRAINT `fk_rails_6c278e75fd` FOREIGN KEY (`retired_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_f659be91a8` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=41 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `encounter_type_facility_section_mappings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `encounter_type_facility_section_mappings` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `creator` bigint DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `facility_section_id` bigint NOT NULL,
  `encounter_type_id` bigint NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_afdb26e1db` (`facility_section_id`),
  KEY `fk_rails_2880469aa4` (`encounter_type_id`),
  KEY `fk_rails_f4b4388678` (`voided_by`),
  KEY `fk_rails_0a2ba9e596` (`creator`),
  CONSTRAINT `fk_rails_0a2ba9e596` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_2880469aa4` FOREIGN KEY (`encounter_type_id`) REFERENCES `encounter_types` (`id`),
  CONSTRAINT `fk_rails_afdb26e1db` FOREIGN KEY (`facility_section_id`) REFERENCES `facility_sections` (`id`),
  CONSTRAINT `fk_rails_f4b4388678` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=72 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `encounter_types`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `encounter_types` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_3b11e06173` (`voided_by`),
  KEY `fk_rails_c085b6c147` (`creator`),
  CONSTRAINT `fk_rails_3b11e06173` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_c085b6c147` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `encounters`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `encounters` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `client_id` bigint NOT NULL,
  `facility_id` bigint DEFAULT NULL,
  `destination_id` bigint DEFAULT NULL,
  `facility_section_id` bigint DEFAULT NULL,
  `start_date` datetime(6) DEFAULT NULL,
  `end_date` datetime(6) DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `encounter_type_id` bigint DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  `client_history` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_encounters_on_client_id` (`client_id`),
  KEY `index_encounters_on_facility_id` (`facility_id`),
  KEY `index_encounters_on_destination_id` (`destination_id`),
  KEY `index_encounters_on_facility_section_id` (`facility_section_id`),
  KEY `fk_rails_cf33a2decd` (`encounter_type_id`),
  KEY `fk_rails_bd2826d55e` (`voided_by`),
  KEY `fk_rails_d942b30673` (`creator`),
  CONSTRAINT `fk_rails_13ef514554` FOREIGN KEY (`client_id`) REFERENCES `clients` (`id`),
  CONSTRAINT `fk_rails_15cf227ab0` FOREIGN KEY (`facility_section_id`) REFERENCES `facility_sections` (`id`),
  CONSTRAINT `fk_rails_75484cc860` FOREIGN KEY (`destination_id`) REFERENCES `facilities` (`id`),
  CONSTRAINT `fk_rails_8df9902cc7` FOREIGN KEY (`facility_id`) REFERENCES `facilities` (`id`),
  CONSTRAINT `fk_rails_bd2826d55e` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_cf33a2decd` FOREIGN KEY (`encounter_type_id`) REFERENCES `encounter_types` (`id`),
  CONSTRAINT `fk_rails_d942b30673` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=21708 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `expected_tats`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `expected_tats` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `test_type_id` bigint NOT NULL,
  `value` varchar(255) DEFAULT NULL,
  `unit` varchar(255) DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_expected_tats_on_test_type_id` (`test_type_id`),
  CONSTRAINT `fk_rails_df85bb5ab2` FOREIGN KEY (`test_type_id`) REFERENCES `test_types` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=362 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `facilities`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `facilities` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `retired` int DEFAULT NULL,
  `retired_by` bigint DEFAULT NULL,
  `retired_reason` varchar(255) DEFAULT NULL,
  `retired_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_e319067bf9` (`retired_by`),
  KEY `fk_rails_d28145efac` (`creator`),
  CONSTRAINT `fk_rails_d28145efac` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_e319067bf9` FOREIGN KEY (`retired_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=50 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `facility_sections`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `facility_sections` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `retired` int DEFAULT NULL,
  `retired_by` bigint DEFAULT NULL,
  `retired_reason` varchar(255) DEFAULT NULL,
  `retired_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_2b632c0b11` (`retired_by`),
  KEY `fk_rails_72da1deecd` (`creator`),
  CONSTRAINT `fk_rails_2b632c0b11` FOREIGN KEY (`retired_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_72da1deecd` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=86 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `globals`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `globals` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `code` varchar(255) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `phone` varchar(255) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `retired` int DEFAULT NULL,
  `retired_by` bigint DEFAULT NULL,
  `retired_reason` varchar(255) DEFAULT NULL,
  `retired_date` datetime(6) DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  `district` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_57610fb0a4` (`retired_by`),
  KEY `fk_rails_bb30e1b9e2` (`creator`),
  CONSTRAINT `fk_rails_57610fb0a4` FOREIGN KEY (`retired_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_bb30e1b9e2` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `home_dashboard_reports`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `home_dashboard_reports` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `report_type` varchar(255) NOT NULL,
  `department` varchar(255) NOT NULL DEFAULT 'All',
  `data` json DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL DEFAULT '2025-08-29 07:57:13.973181',
  `updated_date` datetime(6) NOT NULL DEFAULT '2025-08-29 07:57:13.973202',
  `updated_by` bigint DEFAULT NULL,
  `lab_location_id` bigint DEFAULT '1',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1951 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `instrument_test_type_mappings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `instrument_test_type_mappings` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `instrument_id` bigint NOT NULL,
  `test_type_id` bigint NOT NULL,
  `retired` int DEFAULT NULL,
  `retired_by` bigint DEFAULT NULL,
  `retired_reason` varchar(255) DEFAULT NULL,
  `retired_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_instrument_test_type_mappings_on_instrument_id` (`instrument_id`),
  KEY `index_instrument_test_type_mappings_on_test_type_id` (`test_type_id`),
  KEY `fk_rails_051201364f` (`retired_by`),
  KEY `fk_rails_d97721fc8d` (`creator`),
  CONSTRAINT `fk_rails_051201364f` FOREIGN KEY (`retired_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_0533d8ec58` FOREIGN KEY (`instrument_id`) REFERENCES `instruments` (`id`),
  CONSTRAINT `fk_rails_2f76c50eb2` FOREIGN KEY (`test_type_id`) REFERENCES `test_types` (`id`),
  CONSTRAINT `fk_rails_d97721fc8d` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=50 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `instruments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `instruments` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `ip_address` varchar(255) DEFAULT NULL,
  `hostname` varchar(255) DEFAULT NULL,
  `retired` int DEFAULT NULL,
  `retired_by` bigint DEFAULT NULL,
  `retired_reason` varchar(255) DEFAULT NULL,
  `retired_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_b85ba53bf5` (`retired_by`),
  KEY `fk_rails_31d4d000b3` (`creator`),
  CONSTRAINT `fk_rails_31d4d000b3` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_b85ba53bf5` FOREIGN KEY (`retired_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=34 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `lab_locations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `lab_locations` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_74f2db7150` (`creator`),
  KEY `fk_rails_79e5822231` (`updated_by`),
  KEY `fk_rails_98fca2b26c` (`voided_by`),
  CONSTRAINT `fk_rails_74f2db7150` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_79e5822231` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_98fca2b26c` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `lab_test_sites`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `lab_test_sites` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `description` text,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_470c653386` (`creator`),
  KEY `fk_rails_898681d9aa` (`updated_by`),
  KEY `fk_rails_5509c7947b` (`voided_by`),
  CONSTRAINT `fk_rails_470c653386` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_5509c7947b` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_898681d9aa` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `machine_results`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `machine_results` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `indicator_id` int DEFAULT NULL,
  `value` varchar(255) DEFAULT NULL,
  `machine_name` varchar(255) DEFAULT NULL,
  `indicator_name` varchar(255) DEFAULT NULL,
  `tracking_number` varchar(255) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_machine_results_on_indicator_id_and_tracking_number` (`indicator_id`,`tracking_number`),
  KEY `index_machine_results_on_machine_name` (`machine_name`)
) ENGINE=InnoDB AUTO_INCREMENT=200675 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `moh_report_data`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `moh_report_data` (
  `created_date` date DEFAULT NULL,
  `indicator` varchar(255) DEFAULT NULL,
  `total` int DEFAULT NULL,
  `department` varchar(255) DEFAULT NULL,
  `updated_at` datetime(6) DEFAULT NULL,
  UNIQUE KEY `moh_report_data_index_unique_keys` (`created_date`,`indicator`,`department`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `name_mapping`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `name_mapping` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `actual_name` varchar(255) DEFAULT NULL,
  `manual_name` varchar(255) DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_94ceb6b485` (`creator`),
  KEY `fk_rails_8952bf7fda` (`updated_by`),
  KEY `fk_rails_d8df4ca03f` (`voided_by`),
  CONSTRAINT `fk_rails_8952bf7fda` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_94ceb6b485` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_d8df4ca03f` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=277 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `oerr_sync_trails`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `oerr_sync_trails` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `order_id` bigint NOT NULL,
  `test_id` bigint NOT NULL,
  `npid` varchar(255) DEFAULT NULL,
  `facility_section_id` bigint DEFAULT NULL,
  `requested_by` varchar(255) DEFAULT NULL,
  `sample_collected_time` datetime(6) DEFAULT NULL,
  `synced` tinyint(1) NOT NULL DEFAULT '0',
  `synced_at` datetime(6) DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  `doc_id` varchar(255) DEFAULT NULL,
  `test_type_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_oerr_sync_trails_on_id_and_order_id` (`id`,`order_id`),
  UNIQUE KEY `index_oerr_sync_trails_on_id_and_test_id` (`id`,`test_id`),
  UNIQUE KEY `index_oerr_sync_trails_on_id` (`id`),
  KEY `fk_rails_d6866621c3` (`creator`),
  KEY `fk_rails_5bf824fe02` (`updated_by`),
  KEY `fk_rails_00fbb5ad5f` (`voided_by`),
  CONSTRAINT `fk_rails_00fbb5ad5f` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_5bf824fe02` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_d6866621c3` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `order_statuses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `order_statuses` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `uuid` varchar(36) DEFAULT NULL,
  `order_id` bigint NOT NULL,
  `order_uuid` varchar(36) DEFAULT NULL,
  `status_id` bigint NOT NULL,
  `status_reason_id` bigint DEFAULT NULL,
  `creator` bigint NOT NULL,
  `voided` int DEFAULT '0',
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `person_talked_to` varchar(255) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_order_statuses_on_uuid` (`uuid`),
  KEY `index_order_statuses_on_order_id` (`order_id`),
  KEY `index_order_statuses_on_status_id` (`status_id`),
  KEY `index_order_statuses_on_status_reason_id` (`status_reason_id`),
  KEY `fk_rails_0510d94594` (`creator`),
  KEY `fk_rails_8d4fff77b7` (`voided_by`),
  KEY `index_order_statuses_on_order_uuid` (`order_uuid`),
  CONSTRAINT `fk_rails_0510d94594` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_159fd1d59f` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`),
  CONSTRAINT `fk_rails_7f5eabc23d` FOREIGN KEY (`status_id`) REFERENCES `statuses` (`id`),
  CONSTRAINT `fk_rails_8d4fff77b7` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_ab3ca88cb4` FOREIGN KEY (`status_reason_id`) REFERENCES `status_reasons` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=44915 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `orders` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `uuid` varchar(36) DEFAULT NULL,
  `encounter_id` bigint NOT NULL,
  `priority_id` bigint NOT NULL,
  `accession_number` varchar(255) DEFAULT NULL,
  `tracking_number` varchar(255) DEFAULT NULL,
  `requested_by` varchar(255) DEFAULT NULL,
  `sample_collected_time` datetime(6) DEFAULT NULL,
  `collected_by` varchar(255) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  `status_id` bigint DEFAULT '9',
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_orders_on_uuid` (`uuid`),
  KEY `index_orders_on_encounter_id` (`encounter_id`),
  KEY `index_orders_on_priority_id` (`priority_id`),
  KEY `fk_rails_6891831a3d` (`voided_by`),
  KEY `fk_rails_58c783a090` (`creator`),
  KEY `index_orders_on_status_id` (`status_id`),
  KEY `index_orders_on_created_date` (`created_date`),
  KEY `index_orders_on_tracking_number` (`tracking_number`),
  KEY `index_orders_on_accession_number` (`accession_number`),
  KEY `index_orders_on_voided` (`voided`),
  KEY `index_orders_on_collected_by` (`collected_by`),
  KEY `index_orders_on_requested_by` (`requested_by`),
  CONSTRAINT `fk_rails_00212faa5d` FOREIGN KEY (`encounter_id`) REFERENCES `encounters` (`id`),
  CONSTRAINT `fk_rails_58c783a090` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_6891831a3d` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_a857ce2677` FOREIGN KEY (`priority_id`) REFERENCES `priorities` (`id`),
  CONSTRAINT `fk_rails_f80a4e9572` FOREIGN KEY (`status_id`) REFERENCES `statuses` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=23170 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `organisms`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `organisms` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `retired` int DEFAULT NULL,
  `retired_by` bigint DEFAULT NULL,
  `retired_reason` varchar(255) DEFAULT NULL,
  `retired_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  `nlims_code` varchar(255) DEFAULT NULL,
  `moh_code` varchar(255) DEFAULT NULL,
  `loinc_code` varchar(255) DEFAULT NULL,
  `scientific_name` varchar(255) DEFAULT NULL,
  `preferred_name` varchar(255) DEFAULT NULL,
  `short_name` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_0ca4fdfa97` (`retired_by`),
  KEY `fk_rails_112492a36b` (`creator`),
  CONSTRAINT `fk_rails_0ca4fdfa97` FOREIGN KEY (`retired_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_112492a36b` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=227 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `pack_number_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pack_number_logs` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `test_id` bigint DEFAULT NULL,
  `pack_number` varchar(255) DEFAULT NULL,
  `suffix` varchar(255) DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_pack_number_logs_on_id` (`id`),
  KEY `index_pack_number_logs_on_pack_number` (`pack_number`),
  KEY `fk_rails_d1b7459096` (`creator`),
  KEY `fk_rails_c08a2ad8a4` (`updated_by`),
  KEY `fk_rails_9a8a4bcfcb` (`voided_by`),
  KEY `fk_rails_21d60c1cc2` (`test_id`),
  CONSTRAINT `fk_rails_21d60c1cc2` FOREIGN KEY (`test_id`) REFERENCES `tests` (`id`),
  CONSTRAINT `fk_rails_9a8a4bcfcb` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_c08a2ad8a4` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_d1b7459096` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1313 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `people`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `people` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `first_name` varchar(255) DEFAULT NULL,
  `middle_name` varchar(255) DEFAULT NULL,
  `last_name` varchar(255) DEFAULT NULL,
  `sex` varchar(255) DEFAULT NULL,
  `date_of_birth` date DEFAULT NULL,
  `birth_date_estimated` tinyint(1) DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  `first_name_soundex` varchar(255) DEFAULT NULL,
  `last_name_soundex` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_a6e182138c` (`voided_by`),
  KEY `fk_rails_4a9413ff3e` (`creator`),
  KEY `index_people_on_voided` (`voided`),
  KEY `index_people_on_first_name` (`first_name`),
  KEY `index_people_on_last_name` (`last_name`),
  KEY `index_people_on_sex` (`sex`),
  KEY `index_people_on_date_of_birth` (`date_of_birth`),
  KEY `index_people_on_first_name_soundex` (`first_name_soundex`),
  KEY `index_people_on_last_name_soundex` (`last_name_soundex`),
  CONSTRAINT `fk_rails_4a9413ff3e` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_a6e182138c` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=18501 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `post_crossmatch_processes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `post_crossmatch_processes` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `facility_section_id` bigint DEFAULT NULL,
  `test_id` bigint DEFAULT NULL,
  `collected_by` varchar(255) DEFAULT NULL,
  `collection_date` datetime(6) DEFAULT NULL,
  `transfusion_outcome` varchar(255) DEFAULT NULL,
  `returned` tinyint(1) DEFAULT '0',
  `returned_by` varchar(255) DEFAULT NULL,
  `returned_date` datetime(6) DEFAULT NULL,
  `returned_reason` varchar(255) DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_post_crossmatch_processes_on_id` (`id`),
  KEY `fk_rails_43c422e2ef` (`creator`),
  KEY `fk_rails_c1592df149` (`updated_by`),
  KEY `fk_rails_1ee02cc315` (`voided_by`),
  KEY `fk_rails_683bf23993` (`facility_section_id`),
  KEY `fk_rails_d71765292c` (`test_id`),
  CONSTRAINT `fk_rails_1ee02cc315` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_43c422e2ef` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_683bf23993` FOREIGN KEY (`facility_section_id`) REFERENCES `facility_sections` (`id`),
  CONSTRAINT `fk_rails_c1592df149` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_d71765292c` FOREIGN KEY (`test_id`) REFERENCES `tests` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=563 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `preferences`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `preferences` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `value` json DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_preferences_on_name` (`name`),
  KEY `fk_rails_ace96bc4f7` (`creator`),
  KEY `fk_rails_f9e47d40be` (`updated_by`),
  KEY `fk_rails_79c371000b` (`voided_by`),
  CONSTRAINT `fk_rails_79c371000b` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_ace96bc4f7` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_f9e47d40be` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `printers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `printers` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `description` text,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `priorities`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `priorities` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `retired` int DEFAULT NULL,
  `retired_by` bigint DEFAULT NULL,
  `retired_reason` varchar(255) DEFAULT NULL,
  `retired_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_b0bb8c2a6e` (`retired_by`),
  KEY `fk_rails_555d2a3bd5` (`creator`),
  CONSTRAINT `fk_rails_555d2a3bd5` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_b0bb8c2a6e` FOREIGN KEY (`retired_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `privileges`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `privileges` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `display_name` varchar(255) DEFAULT NULL,
  `retired` int DEFAULT NULL,
  `retired_by` bigint DEFAULT NULL,
  `retired_reason` varchar(255) DEFAULT NULL,
  `retired_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_74d4b13f40` (`retired_by`),
  KEY `fk_rails_13b25d4d99` (`creator`),
  CONSTRAINT `fk_rails_13b25d4d99` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_74d4b13f40` FOREIGN KEY (`retired_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=25 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `remarks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `remarks` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `tests_id` bigint NOT NULL,
  `value` text,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_remarks_on_tests_id` (`tests_id`),
  KEY `fk_rails_170b79f94a` (`creator`),
  KEY `fk_rails_60660e7521` (`updated_by`),
  KEY `fk_rails_78eb76c337` (`voided_by`),
  CONSTRAINT `fk_rails_170b79f94a` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_27162a03d6` FOREIGN KEY (`tests_id`) REFERENCES `tests` (`id`),
  CONSTRAINT `fk_rails_60660e7521` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_78eb76c337` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=28485 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `report_caches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `report_caches` (
  `id` varchar(36) NOT NULL,
  `data` json DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_report_caches_on_id` (`id`),
  KEY `fk_rails_079cce60a6` (`creator`),
  KEY `fk_rails_059224bfc9` (`updated_by`),
  KEY `fk_rails_0db26a54d8` (`voided_by`),
  CONSTRAINT `fk_rails_059224bfc9` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_079cce60a6` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_0db26a54d8` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `report_raw_data`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `report_raw_data` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `test_id` int DEFAULT NULL,
  `encounter_id` int DEFAULT NULL,
  `encounter_type` varchar(255) DEFAULT NULL,
  `patient_no` int DEFAULT NULL,
  `patient_name` varchar(255) DEFAULT NULL,
  `gender` varchar(255) DEFAULT NULL,
  `dob` date DEFAULT NULL,
  `accession_number` varchar(255) DEFAULT NULL,
  `created_date` date DEFAULT NULL,
  `test_type` varchar(255) DEFAULT NULL,
  `specimen` varchar(255) DEFAULT NULL,
  `status_id` int DEFAULT NULL,
  `status_name` varchar(255) DEFAULT NULL,
  `status_created_date` datetime(6) DEFAULT NULL,
  `status_creator` varchar(255) DEFAULT NULL,
  `status_rejection_reason` varchar(255) DEFAULT NULL,
  `status_person_talked_to` varchar(255) DEFAULT NULL,
  `order_status_id` int DEFAULT NULL,
  `order_status_name` varchar(255) DEFAULT NULL,
  `order_status_created_date` datetime(6) DEFAULT NULL,
  `order_status_creator` varchar(255) DEFAULT NULL,
  `order_rejection_reason` varchar(255) DEFAULT NULL,
  `order_person_talked_to` varchar(255) DEFAULT NULL,
  `test_indicator_id` int DEFAULT NULL,
  `test_indicator_name` varchar(255) DEFAULT NULL,
  `result` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `result_date` datetime(6) DEFAULT NULL,
  `ward` varchar(255) DEFAULT NULL,
  `department` varchar(255) DEFAULT NULL,
  `updated_at` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `report_raw_data_index_unique_keys` (`test_id`,`test_indicator_id`,`status_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `reports`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `reports` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `data` json DEFAULT NULL,
  `year` varchar(255) DEFAULT NULL,
  `report_date` datetime(6) DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_71addaca15` (`creator`),
  KEY `fk_rails_316cd3ca56` (`updated_by`),
  KEY `fk_rails_61b886cd81` (`voided_by`),
  CONSTRAINT `fk_rails_316cd3ca56` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_61b886cd81` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_71addaca15` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2444 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `requisition_statuses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `requisition_statuses` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `stock_status_id` bigint NOT NULL,
  `stock_requisition_id` bigint NOT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  `stock_status_reason` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_requisition_statuses_on_stock_status_id` (`stock_status_id`),
  KEY `index_requisition_statuses_on_stock_requisition_id` (`stock_requisition_id`),
  KEY `fk_rails_95e5801c3b` (`creator`),
  KEY `fk_rails_17a2e98039` (`updated_by`),
  KEY `fk_rails_efa7a86699` (`voided_by`),
  CONSTRAINT `fk_rails_17a2e98039` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_7f35d0a0fb` FOREIGN KEY (`stock_status_id`) REFERENCES `stock_statuses` (`id`),
  CONSTRAINT `fk_rails_95e5801c3b` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_de8706b47c` FOREIGN KEY (`stock_requisition_id`) REFERENCES `stock_requisitions` (`id`),
  CONSTRAINT `fk_rails_efa7a86699` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `role_privilege_mappings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `role_privilege_mappings` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `role_id` bigint NOT NULL,
  `privilege_id` bigint NOT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_role_privilege_mappings_on_role_id` (`role_id`),
  KEY `index_role_privilege_mappings_on_privilege_id` (`privilege_id`),
  KEY `fk_rails_c02b7ac72f` (`voided_by`),
  KEY `fk_rails_d72d795e2e` (`creator`),
  CONSTRAINT `fk_rails_b6ee89e437` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`),
  CONSTRAINT `fk_rails_c02b7ac72f` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_d72d795e2e` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_eea73dd171` FOREIGN KEY (`privilege_id`) REFERENCES `privileges` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=184 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `roles` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `retired` int DEFAULT NULL,
  `retired_by` bigint DEFAULT NULL,
  `retired_reason` varchar(255) DEFAULT NULL,
  `retired_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_aa96010497` (`retired_by`),
  KEY `fk_rails_f0b260e680` (`creator`),
  CONSTRAINT `fk_rails_aa96010497` FOREIGN KEY (`retired_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_f0b260e680` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `specimen`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `specimen` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `retired` int DEFAULT NULL,
  `retired_by` bigint DEFAULT NULL,
  `retired_reason` varchar(255) DEFAULT NULL,
  `retired_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  `nlims_code` varchar(255) DEFAULT NULL,
  `moh_code` varchar(255) DEFAULT NULL,
  `loinc_code` varchar(255) DEFAULT NULL,
  `scientific_name` varchar(255) DEFAULT NULL,
  `preferred_name` varchar(255) DEFAULT NULL,
  `short_name` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_10ee122152` (`retired_by`),
  KEY `fk_rails_3d6fc047ad` (`creator`),
  CONSTRAINT `fk_rails_10ee122152` FOREIGN KEY (`retired_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_3d6fc047ad` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=53 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `specimen_test_type_mappings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `specimen_test_type_mappings` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `specimen_id` bigint NOT NULL,
  `test_type_id` bigint NOT NULL,
  `life_span` int DEFAULT NULL,
  `life_span_units` enum('mins','hours','days','months') DEFAULT NULL,
  `retired` int DEFAULT NULL,
  `retired_by` bigint DEFAULT NULL,
  `retired_reason` varchar(255) DEFAULT NULL,
  `retired_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_specimen_test_type_mappings_on_specimen_id` (`specimen_id`),
  KEY `index_specimen_test_type_mappings_on_test_type_id` (`test_type_id`),
  KEY `fk_rails_47458cb1ed` (`retired_by`),
  KEY `fk_rails_c40492fbeb` (`creator`),
  CONSTRAINT `fk_rails_47458cb1ed` FOREIGN KEY (`retired_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_c272edf6da` FOREIGN KEY (`test_type_id`) REFERENCES `test_types` (`id`),
  CONSTRAINT `fk_rails_c40492fbeb` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_c7efe3a8ef` FOREIGN KEY (`specimen_id`) REFERENCES `specimen` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=814 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `status_reasons`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `status_reasons` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `description` text,
  `retired` int DEFAULT NULL,
  `retired_by` bigint DEFAULT NULL,
  `retired_reason` varchar(255) DEFAULT NULL,
  `retired_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_7181c23722` (`retired_by`),
  KEY `fk_rails_a051adf67c` (`creator`),
  CONSTRAINT `fk_rails_7181c23722` FOREIGN KEY (`retired_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_a051adf67c` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=41 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `statuses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `statuses` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `retired` int DEFAULT NULL,
  `retired_by` bigint DEFAULT NULL,
  `retired_reason` varchar(255) DEFAULT NULL,
  `retired_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_dc1b2e5f4a` (`retired_by`),
  KEY `fk_rails_03b122d8ec` (`creator`),
  CONSTRAINT `fk_rails_03b122d8ec` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_dc1b2e5f4a` FOREIGN KEY (`retired_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `stock_adjustment_reasons`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stock_adjustment_reasons` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_e2ec0730fa` (`creator`),
  KEY `fk_rails_82cd622cb9` (`updated_by`),
  KEY `fk_rails_0721f71d06` (`voided_by`),
  CONSTRAINT `fk_rails_0721f71d06` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_82cd622cb9` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_e2ec0730fa` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `stock_categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stock_categories` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  `short_name` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_ee61349476` (`creator`),
  KEY `fk_rails_c9d7dd8aeb` (`updated_by`),
  KEY `fk_rails_79fe8e473d` (`voided_by`),
  CONSTRAINT `fk_rails_79fe8e473d` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_c9d7dd8aeb` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_ee61349476` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `stock_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stock_items` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `stock_category_id` bigint NOT NULL,
  `name` varchar(255) DEFAULT NULL,
  `description` text,
  `measurement_unit` bigint DEFAULT NULL,
  `quantity_unit` int DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  `strength` varchar(255) DEFAULT NULL,
  `product_code` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_stock_items_on_stock_category_id` (`stock_category_id`),
  KEY `fk_rails_da1ae68b17` (`creator`),
  KEY `fk_rails_223e96caa1` (`updated_by`),
  KEY `fk_rails_8802d7d28a` (`voided_by`),
  KEY `fk_rails_1713091ee7` (`measurement_unit`),
  CONSTRAINT `fk_rails_1713091ee7` FOREIGN KEY (`measurement_unit`) REFERENCES `stock_units` (`id`),
  CONSTRAINT `fk_rails_223e96caa1` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_63c09ab123` FOREIGN KEY (`stock_category_id`) REFERENCES `stock_categories` (`id`),
  CONSTRAINT `fk_rails_8802d7d28a` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_da1ae68b17` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `stock_locations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stock_locations` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `stock_movement_statues`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stock_movement_statues` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `stock_transactions_id` bigint NOT NULL,
  `stock_status_id` bigint NOT NULL,
  `stock_movement_id` bigint NOT NULL,
  `stock_status_reason` varchar(255) DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_stock_movement_statues_on_stock_transactions_id` (`stock_transactions_id`),
  KEY `index_stock_movement_statues_on_stock_status_id` (`stock_status_id`),
  KEY `index_stock_movement_statues_on_stock_movement_id` (`stock_movement_id`),
  KEY `fk_rails_25bd8eff7e` (`creator`),
  KEY `fk_rails_e36d4a7798` (`updated_by`),
  KEY `fk_rails_01bb198bc9` (`voided_by`),
  CONSTRAINT `fk_rails_01bb198bc9` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_087ed93d7a` FOREIGN KEY (`stock_transactions_id`) REFERENCES `stock_transactions` (`id`),
  CONSTRAINT `fk_rails_25bd8eff7e` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_494d4289cb` FOREIGN KEY (`stock_status_id`) REFERENCES `stock_statuses` (`id`),
  CONSTRAINT `fk_rails_e36d4a7798` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_eed0838d46` FOREIGN KEY (`stock_movement_id`) REFERENCES `stock_movements` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `stock_movements`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stock_movements` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `stock_transaction_type_id` bigint NOT NULL,
  `movement_to` varchar(255) DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_stock_movements_on_stock_transaction_type_id` (`stock_transaction_type_id`),
  KEY `fk_rails_da873f25bb` (`creator`),
  KEY `fk_rails_d4f8e0b498` (`updated_by`),
  KEY `fk_rails_65c6de0a60` (`voided_by`),
  CONSTRAINT `fk_rails_65c6de0a60` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_830f99560a` FOREIGN KEY (`stock_transaction_type_id`) REFERENCES `stock_transaction_types` (`id`),
  CONSTRAINT `fk_rails_d4f8e0b498` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_da873f25bb` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `stock_order_statuses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stock_order_statuses` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `stock_status_id` bigint NOT NULL,
  `stock_order_id` bigint NOT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  `stock_status_reason` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_stock_order_statuses_on_stock_status_id` (`stock_status_id`),
  KEY `index_stock_order_statuses_on_stock_order_id` (`stock_order_id`),
  KEY `fk_rails_867c76b499` (`creator`),
  KEY `fk_rails_4516a5c707` (`updated_by`),
  KEY `fk_rails_96ef1ae28b` (`voided_by`),
  CONSTRAINT `fk_rails_10126a2748` FOREIGN KEY (`stock_status_id`) REFERENCES `stock_statuses` (`id`),
  CONSTRAINT `fk_rails_4516a5c707` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_867c76b499` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_96ef1ae28b` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_d1344a2132` FOREIGN KEY (`stock_order_id`) REFERENCES `stock_orders` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `stock_orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stock_orders` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `voucher_number` varchar(255) DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_b4a01fb3db` (`creator`),
  KEY `fk_rails_29cb3b755a` (`updated_by`),
  KEY `fk_rails_df997fbef1` (`voided_by`),
  CONSTRAINT `fk_rails_29cb3b755a` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_b4a01fb3db` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_df997fbef1` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `stock_pharmacy_approver_and_issuers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stock_pharmacy_approver_and_issuers` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `stock_order_id` bigint NOT NULL,
  `name` varchar(255) DEFAULT NULL,
  `designation` varchar(255) DEFAULT NULL,
  `phone_number` varchar(255) DEFAULT NULL,
  `signature` varchar(255) DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  `record_type` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_stock_pharmacy_approver_and_issuers_on_stock_order_id` (`stock_order_id`),
  KEY `fk_rails_6b2e02013d` (`creator`),
  KEY `fk_rails_4f45eda57b` (`updated_by`),
  KEY `fk_rails_0300bdd6d9` (`voided_by`),
  CONSTRAINT `fk_rails_0300bdd6d9` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_4f45eda57b` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_6b2e02013d` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_b400ea3a8b` FOREIGN KEY (`stock_order_id`) REFERENCES `stock_orders` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `stock_requisitions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stock_requisitions` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `stock_item_id` bigint NOT NULL,
  `stock_order_id` bigint NOT NULL,
  `quantity_requested` int DEFAULT NULL,
  `quantity_issued` int DEFAULT NULL,
  `quantity_collected` int DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  `not_collected_reason` varchar(255) DEFAULT NULL,
  `quantity_not_collected` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_stock_requisitions_on_stock_item_id` (`stock_item_id`),
  KEY `index_stock_requisitions_on_stock_order_id` (`stock_order_id`),
  KEY `fk_rails_60e9e64e28` (`creator`),
  KEY `fk_rails_586aad9113` (`updated_by`),
  KEY `fk_rails_2443271cbf` (`voided_by`),
  CONSTRAINT `fk_rails_022e26a069` FOREIGN KEY (`stock_order_id`) REFERENCES `stock_orders` (`id`),
  CONSTRAINT `fk_rails_2443271cbf` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_586aad9113` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_60e9e64e28` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_d81aa050bc` FOREIGN KEY (`stock_item_id`) REFERENCES `stock_items` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `stock_statuses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stock_statuses` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_70e51e6a30` (`creator`),
  KEY `fk_rails_db02815031` (`updated_by`),
  KEY `fk_rails_038ee2ef9a` (`voided_by`),
  CONSTRAINT `fk_rails_038ee2ef9a` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_70e51e6a30` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_db02815031` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `stock_suppliers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stock_suppliers` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_76e1065414` (`creator`),
  KEY `fk_rails_bee757397b` (`updated_by`),
  CONSTRAINT `fk_rails_76e1065414` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_bee757397b` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `stock_transaction_types`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stock_transaction_types` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_c14977fb4c` (`creator`),
  KEY `fk_rails_5da2e9d580` (`updated_by`),
  KEY `fk_rails_b3ce87e72d` (`voided_by`),
  CONSTRAINT `fk_rails_5da2e9d580` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_b3ce87e72d` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_c14977fb4c` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `stock_transactions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stock_transactions` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `stock_id` bigint NOT NULL,
  `stock_transaction_type_id` bigint NOT NULL,
  `lot` varchar(255) DEFAULT NULL,
  `batch` varchar(255) DEFAULT NULL,
  `quantity` int DEFAULT NULL,
  `expiry_date` datetime(6) DEFAULT NULL,
  `receiving_from` varchar(255) DEFAULT NULL,
  `sending_to` varchar(255) DEFAULT NULL,
  `received_by` bigint DEFAULT NULL,
  `optional_receiver` varchar(255) DEFAULT NULL,
  `remarks` text,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  `remaining_balance` int DEFAULT NULL,
  `reason` varchar(255) DEFAULT NULL,
  `overall_stock_balance_after_transaction` int DEFAULT '0',
  `overall_stock_balance_before_transaction` int DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `index_stock_transactions_on_stock_id` (`stock_id`),
  KEY `index_stock_transactions_on_stock_transaction_type_id` (`stock_transaction_type_id`),
  KEY `fk_rails_b5d5a954c3` (`creator`),
  KEY `fk_rails_effd104190` (`updated_by`),
  KEY `fk_rails_81e85946ee` (`voided_by`),
  KEY `fk_rails_83daa32b2a` (`received_by`),
  CONSTRAINT `fk_rails_2fd074dfb9` FOREIGN KEY (`stock_id`) REFERENCES `stocks` (`id`),
  CONSTRAINT `fk_rails_81e85946ee` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_83daa32b2a` FOREIGN KEY (`received_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_b5d5a954c3` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_effd104190` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_fea16888eb` FOREIGN KEY (`stock_transaction_type_id`) REFERENCES `stock_transaction_types` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `stock_units`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stock_units` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_257cc1b70a` (`creator`),
  KEY `fk_rails_1620dfd7f9` (`updated_by`),
  KEY `fk_rails_82cc2b58c5` (`voided_by`),
  CONSTRAINT `fk_rails_1620dfd7f9` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_257cc1b70a` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_82cc2b58c5` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `stocks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stocks` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `stock_item_id` bigint NOT NULL,
  `stock_location_id` bigint NOT NULL,
  `quantity` int DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  `minimum_order_level` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_stocks_on_stock_item_id` (`stock_item_id`),
  KEY `index_stocks_on_stock_location_id` (`stock_location_id`),
  KEY `fk_rails_977df86666` (`creator`),
  KEY `fk_rails_92e1087682` (`updated_by`),
  KEY `fk_rails_9a8f2a0483` (`voided_by`),
  CONSTRAINT `fk_rails_3af9a868d1` FOREIGN KEY (`stock_location_id`) REFERENCES `stock_locations` (`id`),
  CONSTRAINT `fk_rails_92e1087682` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_977df86666` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_9a8f2a0483` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_dc5ab993e4` FOREIGN KEY (`stock_item_id`) REFERENCES `stock_items` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `surveillances`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `surveillances` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `test_types_id` bigint DEFAULT NULL,
  `diseases_id` bigint DEFAULT NULL,
  `voided` int DEFAULT '0',
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint NOT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_surveillances_on_test_types_id` (`test_types_id`),
  KEY `index_surveillances_on_diseases_id` (`diseases_id`),
  KEY `fk_rails_66eb7c6a50` (`creator`),
  KEY `fk_rails_94adfec205` (`voided_by`),
  CONSTRAINT `fk_rails_66eb7c6a50` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_94adfec205` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_a2ed1e477c` FOREIGN KEY (`test_types_id`) REFERENCES `test_types` (`id`),
  CONSTRAINT `fk_rails_afdea59f9e` FOREIGN KEY (`diseases_id`) REFERENCES `diseases` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `test_attribute_values`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `test_attribute_values` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `test_id` bigint NOT NULL,
  `attribute_id` bigint NOT NULL,
  `value` text,
  `voided` int DEFAULT '0',
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `index_test_attribute_values_on_test_id` (`test_id`),
  KEY `index_test_attribute_values_on_attribute_id` (`attribute_id`),
  KEY `index_test_attr_values_on_test_and_attr` (`test_id`,`attribute_id`),
  CONSTRAINT `fk_rails_3f98f77b2b` FOREIGN KEY (`test_id`) REFERENCES `tests` (`id`),
  CONSTRAINT `fk_rails_edea609bc2` FOREIGN KEY (`attribute_id`) REFERENCES `attributes` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `test_catalog_sync_trails`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `test_catalog_sync_trails` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `version` varchar(255) DEFAULT NULL,
  `section` varchar(255) DEFAULT NULL,
  `synced` tinyint(1) DEFAULT '0',
  `synced_at` datetime(6) DEFAULT '2025-11-28 12:51:06.735766',
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_test_catalog_sync_trails_on_version` (`version`),
  KEY `fk_rails_9dff7f6598` (`updated_by`),
  KEY `fk_rails_677a3bcd00` (`voided_by`),
  KEY `index_test_catalog_sync_trails_on_creator` (`creator`),
  CONSTRAINT `fk_rails_282dc70d4c` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_677a3bcd00` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_9dff7f6598` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `test_catalog_versions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `test_catalog_versions` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `version` varchar(255) DEFAULT NULL,
  `version_details` json DEFAULT NULL,
  `is_current` tinyint(1) DEFAULT '0',
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_test_catalog_versions_on_version` (`version`),
  KEY `fk_rails_9cba60cff9` (`updated_by`),
  KEY `fk_rails_35d8beb47f` (`voided_by`),
  KEY `index_test_catalog_versions_on_creator` (`creator`),
  CONSTRAINT `fk_rails_2f65292ce8` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_35d8beb47f` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_9cba60cff9` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `test_indicator_ranges`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `test_indicator_ranges` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `test_indicator_id` bigint NOT NULL,
  `min_age` int DEFAULT NULL,
  `max_age` int DEFAULT NULL,
  `sex` varchar(255) DEFAULT NULL,
  `lower_range` decimal(65,4) DEFAULT NULL,
  `upper_range` decimal(65,4) DEFAULT NULL,
  `interpretation` varchar(255) DEFAULT NULL,
  `value` varchar(255) DEFAULT NULL,
  `retired` int DEFAULT NULL,
  `retired_by` bigint DEFAULT NULL,
  `retired_reason` varchar(255) DEFAULT NULL,
  `retired_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  `test_type_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_test_indicator_ranges_on_test_indicator_id` (`test_indicator_id`),
  KEY `fk_rails_c7a13cd42e` (`retired_by`),
  KEY `fk_rails_822a0e09d9` (`creator`),
  KEY `index_test_indicator_ranges_on_test_type_id` (`test_type_id`),
  CONSTRAINT `fk_rails_350ff50df4` FOREIGN KEY (`test_type_id`) REFERENCES `test_types` (`id`),
  CONSTRAINT `fk_rails_56107f8520` FOREIGN KEY (`test_indicator_id`) REFERENCES `test_indicators` (`id`),
  CONSTRAINT `fk_rails_822a0e09d9` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_c7a13cd42e` FOREIGN KEY (`retired_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5263 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `test_indicators`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `test_indicators` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `retired` int DEFAULT NULL,
  `retired_by` bigint DEFAULT NULL,
  `retired_reason` varchar(255) DEFAULT NULL,
  `retired_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  `nlims_code` varchar(255) DEFAULT NULL,
  `moh_code` varchar(255) DEFAULT NULL,
  `loinc_code` varchar(255) DEFAULT NULL,
  `scientific_name` varchar(255) DEFAULT NULL,
  `preferred_name` varchar(255) DEFAULT NULL,
  `short_name` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_8fea8a0952` (`retired_by`),
  KEY `fk_rails_fda346a95f` (`creator`),
  KEY `idx_test_indicators_on_name_and_retired` (`name`,`retired`),
  KEY `idx_test_indicators_on_id_and_retired` (`id`,`retired`),
  CONSTRAINT `fk_rails_8fea8a0952` FOREIGN KEY (`retired_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_fda346a95f` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=706 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `test_panels`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `test_panels` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `short_name` varchar(255) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `retired` int DEFAULT NULL,
  `retired_by` bigint DEFAULT NULL,
  `retired_reason` varchar(255) DEFAULT NULL,
  `retired_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  `nlims_code` varchar(255) DEFAULT NULL,
  `moh_code` varchar(255) DEFAULT NULL,
  `loinc_code` varchar(255) DEFAULT NULL,
  `scientific_name` varchar(255) DEFAULT NULL,
  `preferred_name` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_37372fa1a2` (`retired_by`),
  KEY `fk_rails_f9cb5cd94a` (`creator`),
  CONSTRAINT `fk_rails_37372fa1a2` FOREIGN KEY (`retired_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_f9cb5cd94a` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=35 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `test_results`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `test_results` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `uuid` varchar(36) DEFAULT NULL,
  `test_id` bigint NOT NULL,
  `test_uuid` varchar(36) DEFAULT NULL,
  `test_indicator_id` bigint NOT NULL,
  `value` text,
  `result_date` datetime(6) DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `machine_name` varchar(255) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_test_results_on_uuid` (`uuid`),
  KEY `index_test_results_on_test_id` (`test_id`),
  KEY `index_test_results_on_test_indicator_id` (`test_indicator_id`),
  KEY `fk_rails_d60aefd51e` (`voided_by`),
  KEY `fk_rails_e31692d4ca` (`creator`),
  KEY `idx_tr_vti_test_id` (`voided`,`test_indicator_id`,`test_id`),
  KEY `idx_test_results_on_test_indicator_id` (`test_indicator_id`),
  KEY `idx_test_results_on_test_indicator_id_and_voided` (`test_indicator_id`,`voided`),
  KEY `idx_test_results_on_voided` (`voided`),
  KEY `index_test_results_on_test_uuid` (`test_uuid`),
  CONSTRAINT `fk_rails_828f19fdaf` FOREIGN KEY (`test_indicator_id`) REFERENCES `test_indicators` (`id`),
  CONSTRAINT `fk_rails_b56923d317` FOREIGN KEY (`test_id`) REFERENCES `tests` (`id`),
  CONSTRAINT `fk_rails_d60aefd51e` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_e31692d4ca` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=271574 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `test_statuses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `test_statuses` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `uuid` varchar(36) DEFAULT NULL,
  `test_id` bigint NOT NULL,
  `test_uuid` varchar(36) DEFAULT NULL,
  `status_id` bigint NOT NULL,
  `status_reason_id` bigint DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `person_talked_to` varchar(255) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_test_statuses_on_uuid` (`uuid`),
  KEY `index_test_statuses_on_test_id` (`test_id`),
  KEY `index_test_statuses_on_status_id` (`status_id`),
  KEY `index_test_statuses_on_status_reason_id` (`status_reason_id`),
  KEY `fk_rails_f6510b76c0` (`voided_by`),
  KEY `fk_rails_0adac8ee6b` (`creator`),
  KEY `index_test_statuses_on_test_uuid` (`test_uuid`),
  CONSTRAINT `fk_rails_0adac8ee6b` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_9458b83123` FOREIGN KEY (`test_id`) REFERENCES `tests` (`id`),
  CONSTRAINT `fk_rails_94803f3549` FOREIGN KEY (`status_id`) REFERENCES `statuses` (`id`),
  CONSTRAINT `fk_rails_e022308865` FOREIGN KEY (`status_reason_id`) REFERENCES `status_reasons` (`id`),
  CONSTRAINT `fk_rails_f6510b76c0` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=119941 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `test_type_attributes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `test_type_attributes` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `test_type_id` bigint NOT NULL,
  `attribute_id` bigint NOT NULL,
  `is_required` tinyint(1) DEFAULT '0',
  `sort_order` int DEFAULT '0',
  `parent_attribute_id` bigint DEFAULT NULL,
  `parent_attribute_value` varchar(255) DEFAULT NULL,
  `test_type_specific_options` text,
  `active` tinyint(1) DEFAULT '1',
  `voided` int DEFAULT '0',
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_test_type_attrs_on_test_type_and_attr` (`test_type_id`,`attribute_id`),
  KEY `index_test_type_attributes_on_test_type_id` (`test_type_id`),
  KEY `index_test_type_attributes_on_attribute_id` (`attribute_id`),
  KEY `index_test_type_attributes_on_parent_attribute_id` (`parent_attribute_id`),
  KEY `index_test_type_attributes_on_active` (`active`),
  KEY `index_test_type_attributes_on_test_type_id_and_active` (`test_type_id`,`active`),
  CONSTRAINT `fk_rails_0a36816561` FOREIGN KEY (`attribute_id`) REFERENCES `attributes` (`id`),
  CONSTRAINT `fk_rails_25207c7464` FOREIGN KEY (`parent_attribute_id`) REFERENCES `attributes` (`id`),
  CONSTRAINT `fk_rails_4db68a9d17` FOREIGN KEY (`test_type_id`) REFERENCES `test_types` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `test_type_indicator_mappings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `test_type_indicator_mappings` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `test_types_id` bigint NOT NULL,
  `test_indicators_id` bigint NOT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  `test_indicator_type` int DEFAULT NULL,
  `unit` varchar(255) DEFAULT NULL,
  `disabled` int DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `index_test_type_indicator_mappings_on_test_types_id` (`test_types_id`),
  KEY `index_test_type_indicator_mappings_on_test_indicators_id` (`test_indicators_id`),
  KEY `fk_rails_4f418ff661` (`creator`),
  KEY `fk_rails_ec466c4f37` (`updated_by`),
  KEY `fk_rails_a586de3bb4` (`voided_by`),
  CONSTRAINT `fk_rails_14842c1140` FOREIGN KEY (`test_indicators_id`) REFERENCES `test_indicators` (`id`),
  CONSTRAINT `fk_rails_4f418ff661` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_52c437bb8f` FOREIGN KEY (`test_types_id`) REFERENCES `test_types` (`id`),
  CONSTRAINT `fk_rails_a586de3bb4` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_ec466c4f37` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=982 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `test_type_lab_test_sites`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `test_type_lab_test_sites` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `test_type_id` bigint NOT NULL,
  `lab_test_site_id` bigint NOT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_test_type_and_lab_test_site` (`test_type_id`,`lab_test_site_id`),
  KEY `index_test_type_lab_test_sites_on_test_type_id` (`test_type_id`),
  KEY `index_test_type_lab_test_sites_on_lab_test_site_id` (`lab_test_site_id`),
  KEY `fk_rails_90c57df76f` (`creator`),
  KEY `fk_rails_42ede00162` (`updated_by`),
  KEY `fk_rails_7c668ee686` (`voided_by`),
  CONSTRAINT `fk_rails_42ede00162` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_5073da14e5` FOREIGN KEY (`lab_test_site_id`) REFERENCES `lab_test_sites` (`id`),
  CONSTRAINT `fk_rails_7c668ee686` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_90c57df76f` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_c98565e41c` FOREIGN KEY (`test_type_id`) REFERENCES `test_types` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=515 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `test_type_organism_mappings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `test_type_organism_mappings` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `test_type_id` bigint NOT NULL,
  `organism_id` bigint NOT NULL,
  `creator` bigint DEFAULT NULL,
  `retired` int DEFAULT NULL,
  `retired_by` bigint DEFAULT NULL,
  `retired_reason` varchar(255) DEFAULT NULL,
  `retired_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_test_type_organism_mappings_on_test_type_id` (`test_type_id`),
  KEY `index_test_type_organism_mappings_on_organism_id` (`organism_id`),
  KEY `fk_rails_eb65b8696d` (`retired_by`),
  KEY `fk_rails_30264e8cf9` (`creator`),
  CONSTRAINT `fk_rails_30264e8cf9` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_79da5e2dd1` FOREIGN KEY (`test_type_id`) REFERENCES `test_types` (`id`),
  CONSTRAINT `fk_rails_8cd1f9da97` FOREIGN KEY (`organism_id`) REFERENCES `organisms` (`id`),
  CONSTRAINT `fk_rails_eb65b8696d` FOREIGN KEY (`retired_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=666 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `test_type_panel_mappings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `test_type_panel_mappings` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `test_type_id` bigint NOT NULL,
  `test_panel_id` bigint NOT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_test_type_panel_mappings_on_test_type_id` (`test_type_id`),
  KEY `index_test_type_panel_mappings_on_test_panel_id` (`test_panel_id`),
  KEY `fk_rails_83dfe97307` (`voided_by`),
  KEY `fk_rails_3c1b4cdb96` (`creator`),
  CONSTRAINT `fk_rails_3c1b4cdb96` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_83dfe97307` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_a1a9d3aecc` FOREIGN KEY (`test_type_id`) REFERENCES `test_types` (`id`),
  CONSTRAINT `fk_rails_b9fc519039` FOREIGN KEY (`test_panel_id`) REFERENCES `test_panels` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=93 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `test_types`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `test_types` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `short_name` varchar(255) DEFAULT NULL,
  `department_id` bigint NOT NULL,
  `retired` int DEFAULT NULL,
  `retired_by` bigint DEFAULT NULL,
  `retired_reason` varchar(255) DEFAULT NULL,
  `retired_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  `print_device` tinyint(1) DEFAULT NULL,
  `sex` varchar(255) DEFAULT 'Both',
  `nlims_code` varchar(255) DEFAULT NULL,
  `moh_code` varchar(255) DEFAULT NULL,
  `loinc_code` varchar(255) DEFAULT NULL,
  `scientific_name` varchar(255) DEFAULT NULL,
  `preferred_name` varchar(255) DEFAULT NULL,
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `can_be_ordered` tinyint(1) DEFAULT '0',
  `disabled` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `index_test_types_on_department_id` (`department_id`),
  KEY `fk_rails_e098721114` (`retired_by`),
  KEY `fk_rails_fc31efdaf6` (`creator`),
  KEY `index_test_types_on_can_be_ordered` (`can_be_ordered`),
  KEY `index_test_types_on_disabled` (`disabled`),
  CONSTRAINT `fk_rails_3d0b64faa7` FOREIGN KEY (`department_id`) REFERENCES `departments` (`id`),
  CONSTRAINT `fk_rails_e098721114` FOREIGN KEY (`retired_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_fc31efdaf6` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=362 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `tests`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tests` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `uuid` varchar(36) DEFAULT NULL,
  `specimen_id` bigint NOT NULL,
  `order_id` bigint NOT NULL,
  `order_uuid` varchar(36) DEFAULT NULL,
  `test_type_id` bigint NOT NULL,
  `test_panel_id` bigint DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  `status_id` bigint DEFAULT '2',
  `lab_location_id` bigint NOT NULL DEFAULT '1',
  `method_of_testing` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_tests_on_uuid` (`uuid`),
  KEY `index_tests_on_specimen_id` (`specimen_id`),
  KEY `index_tests_on_order_id` (`order_id`),
  KEY `index_tests_on_test_type_id` (`test_type_id`),
  KEY `index_tests_on_test_panel_id` (`test_panel_id`),
  KEY `fk_rails_1c50d4e771` (`voided_by`),
  KEY `fk_rails_9e21c12cab` (`creator`),
  KEY `index_tests_on_created_date` (`created_date`),
  KEY `index_tests_on_status_id` (`status_id`),
  KEY `index_tests_on_voided` (`voided`),
  KEY `index_tests_on_lab_location_id` (`lab_location_id`),
  KEY `index_tests_on_voided_and_lab_location_id` (`voided`,`lab_location_id`),
  KEY `index_tests_on_test_type_id_and_lab_location_id` (`test_type_id`,`lab_location_id`),
  KEY `index_tests_on_status_id_and_lab_location_id` (`status_id`,`lab_location_id`),
  KEY `index_tests_on_voided_and_status_id` (`voided`,`status_id`),
  KEY `index_tests_on_voided_and_created_date` (`voided`,`created_date`),
  KEY `index_tests_on_test_type_id_and_created_date` (`test_type_id`,`created_date`),
  KEY `idx_t_tt_c_date_status` (`voided`,`test_type_id`,`created_date`,`status_id`),
  KEY `index_tests_on_order_uuid` (`order_uuid`),
  CONSTRAINT `fk_rails_1a99ab3dcd` FOREIGN KEY (`test_type_id`) REFERENCES `test_types` (`id`),
  CONSTRAINT `fk_rails_1c50d4e771` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_6926cd103d` FOREIGN KEY (`specimen_id`) REFERENCES `specimen` (`id`),
  CONSTRAINT `fk_rails_9e21c12cab` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_af54a5519d` FOREIGN KEY (`status_id`) REFERENCES `statuses` (`id`),
  CONSTRAINT `fk_rails_c1de0c74d7` FOREIGN KEY (`test_panel_id`) REFERENCES `test_panels` (`id`),
  CONSTRAINT `fk_rails_c43f3b6bad` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`),
  CONSTRAINT `fk_rails_c723858ada` FOREIGN KEY (`lab_location_id`) REFERENCES `lab_locations` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=36852 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `unsync_orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `unsync_orders` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `test_or_order_id` bigint NOT NULL,
  `data_not_synced` varchar(255) NOT NULL,
  `data_level` varchar(255) NOT NULL,
  `sync_status` tinyint(1) NOT NULL,
  `creator` bigint DEFAULT NULL,
  `voided` int DEFAULT '0',
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_aab9cd4dfe` (`creator`),
  KEY `fk_rails_17aa739724` (`voided_by`),
  KEY `idx_unsync_orders_voided` (`test_or_order_id`,`data_level`,`voided`),
  CONSTRAINT `fk_rails_17aa739724` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_aab9cd4dfe` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=169852 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `user_department_mappings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_department_mappings` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `department_id` bigint NOT NULL,
  `retired` int DEFAULT NULL,
  `retired_by` bigint DEFAULT NULL,
  `retired_reason` varchar(255) DEFAULT NULL,
  `retired_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_user_department_mappings_on_user_id` (`user_id`),
  KEY `index_user_department_mappings_on_department_id` (`department_id`),
  KEY `fk_rails_700d5dc05d` (`retired_by`),
  KEY `fk_rails_749595bdf9` (`creator`),
  CONSTRAINT `fk_rails_61199adc2e` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_700d5dc05d` FOREIGN KEY (`retired_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_749595bdf9` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_d1faf37492` FOREIGN KEY (`department_id`) REFERENCES `departments` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1654 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `user_lab_location_mappings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_lab_location_mappings` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint DEFAULT NULL,
  `lab_location_id` bigint DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_eec919d732` (`creator`),
  KEY `fk_rails_4de2b936d7` (`updated_by`),
  KEY `fk_rails_77ada17045` (`voided_by`),
  CONSTRAINT `fk_rails_4de2b936d7` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_77ada17045` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_eec919d732` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=265 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `user_preferences`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_preferences` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `value` varchar(255) DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_user_preferences_on_name_and_creator` (`name`,`creator`),
  KEY `fk_rails_921c36c797` (`creator`),
  KEY `fk_rails_7aa843db95` (`updated_by`),
  KEY `fk_rails_f2b6073d8e` (`voided_by`),
  KEY `index_user_preferences_on_name` (`name`),
  KEY `index_user_preferences_on_name_and_voided` (`name`,`voided`),
  KEY `index_user_preferences_on_name_and_creator_and_voided` (`name`,`creator`,`voided`),
  CONSTRAINT `fk_rails_7aa843db95` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_921c36c797` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_f2b6073d8e` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=130 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `user_role_mappings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_role_mappings` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `role_id` bigint NOT NULL,
  `retired` int DEFAULT NULL,
  `retired_by` bigint DEFAULT NULL,
  `retired_reason` varchar(255) DEFAULT NULL,
  `retired_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_user_role_mappings_on_user_id` (`user_id`),
  KEY `index_user_role_mappings_on_role_id` (`role_id`),
  KEY `fk_rails_7009c0ebef` (`retired_by`),
  KEY `fk_rails_70a7a9087a` (`creator`),
  CONSTRAINT `fk_rails_7009c0ebef` FOREIGN KEY (`retired_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_70a7a9087a` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_7ddbbdbc99` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`),
  CONSTRAINT `fk_rails_e84071773e` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=273 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `person_id` bigint NOT NULL,
  `username` varchar(255) DEFAULT NULL,
  `password` varchar(255) DEFAULT NULL,
  `last_password_changed` datetime(6) DEFAULT NULL,
  `voided` int DEFAULT NULL,
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `is_active` int DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  `sign_in_count` int DEFAULT '0',
  `last_sign_in_at` datetime(6) DEFAULT NULL,
  `current_sign_in_at` datetime(6) DEFAULT NULL,
  `last_log_out_at` datetime(6) DEFAULT NULL,
  `last_jwt_refresh_at` datetime(6) DEFAULT NULL,
  `token_version` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_users_on_token_version` (`token_version`),
  KEY `index_users_on_person_id` (`person_id`),
  KEY `fk_rails_10e8c3ab59` (`voided_by`),
  KEY `fk_rails_fd256d8564` (`creator`),
  CONSTRAINT `fk_rails_10e8c3ab59` FOREIGN KEY (`voided_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_fa67535741` FOREIGN KEY (`person_id`) REFERENCES `people` (`id`),
  CONSTRAINT `fk_rails_fd256d8564` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=44 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `visit_type_facility_section_mappings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `visit_type_facility_section_mappings` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `retired` int DEFAULT NULL,
  `retired_by` bigint DEFAULT NULL,
  `retired_reason` varchar(255) DEFAULT NULL,
  `retired_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `facility_section_id` bigint NOT NULL,
  `visit_type_id` bigint NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_79cf966fd7` (`facility_section_id`),
  KEY `fk_rails_607bb2a066` (`visit_type_id`),
  KEY `fk_rails_663642c7d8` (`retired_by`),
  KEY `fk_rails_7fc43c315a` (`creator`),
  CONSTRAINT `fk_rails_607bb2a066` FOREIGN KEY (`visit_type_id`) REFERENCES `visit_types` (`id`),
  CONSTRAINT `fk_rails_663642c7d8` FOREIGN KEY (`retired_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_79cf966fd7` FOREIGN KEY (`facility_section_id`) REFERENCES `facility_sections` (`id`),
  CONSTRAINT `fk_rails_7fc43c315a` FOREIGN KEY (`creator`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `visit_types`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `visit_types` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `retired` int DEFAULT NULL,
  `retired_by` bigint DEFAULT NULL,
  `retired_reason` varchar(255) DEFAULT NULL,
  `retired_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `updated_date` datetime(6) DEFAULT NULL,
  `updated_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rails_c55e7d0885` (`retired_by`),
  KEY `fk_rails_8098698b0f` (`creator`),
  CONSTRAINT `fk_rails_8098698b0f` FOREIGN KEY (`creator`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_rails_c55e7d0885` FOREIGN KEY (`retired_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ward_change_trails`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ward_change_trails` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `encounter_id` bigint NOT NULL,
  `previous_facility_section_id` bigint DEFAULT NULL,
  `new_facility_section_id` bigint NOT NULL,
  `changed_by_name` varchar(255) DEFAULT NULL,
  `changed_by` bigint NOT NULL,
  `changed_at` datetime(6) NOT NULL,
  `reason` text,
  `voided` int DEFAULT '0',
  `voided_by` bigint DEFAULT NULL,
  `voided_reason` varchar(255) DEFAULT NULL,
  `voided_date` datetime(6) DEFAULT NULL,
  `creator` bigint DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `updated_by` bigint DEFAULT NULL,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `index_ward_change_trails_on_encounter_id` (`encounter_id`),
  KEY `index_ward_change_trails_on_previous_facility_section_id` (`previous_facility_section_id`),
  KEY `index_ward_change_trails_on_new_facility_section_id` (`new_facility_section_id`),
  KEY `index_ward_change_trails_on_changed_at` (`changed_at`),
  KEY `index_ward_change_trails_on_encounter_id_and_voided` (`encounter_id`,`voided`),
  CONSTRAINT `fk_rails_6528fa6a08` FOREIGN KEY (`encounter_id`) REFERENCES `encounters` (`id`),
  CONSTRAINT `fk_rails_9a7dbdb8aa` FOREIGN KEY (`new_facility_section_id`) REFERENCES `facility_sections` (`id`),
  CONSTRAINT `fk_rails_f920371caf` FOREIGN KEY (`previous_facility_section_id`) REFERENCES `facility_sections` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 DROP FUNCTION IF EXISTS `ExtractNumberFromString` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,NO_AUTO_VALUE_ON_ZERO,STRICT_TRANS_TABLES,STRICT_ALL_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `ExtractNumberFromString`(input_string VARCHAR(255)) RETURNS varchar(255) CHARSET utf8mb4
    NO SQL
    DETERMINISTIC
BEGIN
            RETURN (
              SUBSTRING(
                REGEXP_SUBSTR(input_string, '[0-9]+(?:\.[0-9]+)?'), 
                1,
                CHAR_LENGTH(REGEXP_SUBSTR(input_string, '[0-9]+(?:\.[0-9]+)?'))
              )
            );
          END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50001 DROP VIEW IF EXISTS `current_order_status`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `current_order_status` AS select `os`.`order_id` AS `order_id`,`os`.`status_id` AS `status_id`,`s`.`name` AS `name`,`os`.`created_date` AS `created_date`,`os`.`updated_date` AS `updated_date`,concat(`p`.`first_name`,' ',`p`.`last_name`) AS `creator`,`sr`.`description` AS `rejection_reason`,`os`.`person_talked_to` AS `person_talked_to` from (((((`order_statuses` `os` join (select `order_statuses`.`order_id` AS `order_id`,max(`order_statuses`.`created_date`) AS `created_date` from `order_statuses` group by `order_statuses`.`order_id`) `cs` on(((`cs`.`order_id` = `os`.`order_id`) and (`cs`.`created_date` = `os`.`created_date`)))) join `statuses` `s` on((`s`.`id` = `os`.`status_id`))) join `users` `u` on((`os`.`creator` = `u`.`id`))) join `people` `p` on((`p`.`id` = `u`.`person_id`))) left join `status_reasons` `sr` on((`sr`.`id` = `os`.`status_reason_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `current_test_status`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `current_test_status` AS select `ts`.`test_id` AS `test_id`,`ts`.`status_id` AS `status_id`,`s`.`name` AS `name`,`ts`.`created_date` AS `created_date`,`ts`.`updated_date` AS `updated_date`,concat(`p`.`first_name`,' ',`p`.`last_name`) AS `creator`,`sr`.`description` AS `rejection_reason`,`ts`.`person_talked_to` AS `person_talked_to` from (((((`test_statuses` `ts` join (select `test_statuses`.`test_id` AS `test_id`,max(`test_statuses`.`created_date`) AS `created_date` from `test_statuses` group by `test_statuses`.`test_id`) `cs` on(((`cs`.`test_id` = `ts`.`test_id`) and (`cs`.`created_date` = `ts`.`created_date`)))) join `statuses` `s` on((`s`.`id` = `ts`.`status_id`))) join `users` `u` on((`ts`.`creator` = `u`.`id`))) join `people` `p` on((`p`.`id` = `u`.`person_id`))) left join `status_reasons` `sr` on((`sr`.`id` = `ts`.`status_reason_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

