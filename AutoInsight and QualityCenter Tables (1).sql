--AutoInsight Tables

CREATE TABLE UDPAutoInsight (
    udpAutoInsightID UUID PRIMARY KEY,
    assetID UUID NOT NULL,
    assetType VARCHAR(10) NOT NULL,
    customerID VARCHAR(50) NOT NULL,
    userID VARCHAR(50) NOT NULL,
    autoInsightAggregateDescription TEXT NOT NULL,
    autoInsightAggregateSQL TEXT NOT NULL,
    activeFlag BOOLEAN DEFAULT TRUE,
    autoInsightExecutionSchedule TEXT
);

CREATE TABLE UDPAutoInsightExecution (
    udpAutoInsightExecutionID UUID PRIMARY KEY,
    udpAutoInsightID UUID REFERENCES UDPAutoInsight(udpAutoInsightID) NOT NULL,
    customerID VARCHAR(50) NOT NULL,
    userID VARCHAR(50) NOT NULL,
    autoInsightStory TEXT NOT NULL,
    autoInsightExecutionTimeStamp TIMESTAMP NOT NULL,
    autoInsightExecutionTriggerType VARCHAR(50) CHECK (autoInsightExecutionTriggerType IN ('MANUAL', 'SCHEDULED')),
    activeFlag BOOLEAN DEFAULT TRUE
);

--QualityCenter Tables
==========================================================

CREATE TABLE UDPDQRule (
    ruleID UUID PRIMARY KEY,
    assetID UUID NOT NULL,  -- UUID of the object
    customerID VARCHAR(50) NOT NULL,
    userID VARCHAR(50) NOT NULL,
    assetType VARCHAR(50) NOT NULL CHECK (assetType IN ('DSRC', 'QRY', 'DF', 'DS')),
    assetName VARCHAR(500) NOT NULL,
    ruleObjectPath VARCHAR(2000),  -- Format: <entityName/columnName>
    objectType VARCHAR(50) NOT NULL CHECK (objectType IN ('DATABASE', 'ENTITY', 'ATTRIBUTE')),
    dqRuleDefFormatType VARCHAR(50) CHECK (dqRuleDefFormatType IN ('CONFIG', 'SQL')),
    dqRuleType VARCHAR(500) NOT NULL,
    dqRuleTypeValue VARCHAR(500) NOT NULL,
    dqMetricType VARCHAR(500) NOT NULL,
    dqMetricTypeValue VARCHAR(500) NOT NULL,
    dqRuleDefinitionType VARCHAR(50) NOT NULL CHECK (dqRuleDefinitionType IN ('AUTO', 'CUSTOM')),
    dqRuleName VARCHAR(500) NOT NULL,
    dqRuleDescription VARCHAR(1000),
    dqRuleLLMPrompt TEXT,
    dqRuleDefinition TEXT,
    dqRuleParams TEXT,
    dqRuleAsserTionComparator VARCHAR2(10),
    dqRuleSeverity TEXT CHECK (dqRuleSeverity IN ('LOW', 'MEDIUM', 'HIGH', 'not defined')) DEFAULT 'not defined',
    isActive BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE UDPDQRuleSet (
    ruleSetID UUID PRIMARY KEY,
    customerID VARCHAR(50) NOT NULL,
    userID VARCHAR(50) NOT NULL,
    assetID UUID NOT NULL,  -- UUID of the object
    userID VARCHAR(50) NOT NULL,
    assetType VARCHAR(50) NOT NULL CHECK (assetType IN ('DSRC', 'QRY', 'DF', 'DS')),
    assetName VARCHAR(500) NOT NULL,
    ruleSetName VARCHAR(500) NOT NULL,
    ruleSetDescription VARCHAR(1000),
    ruleSetUseCaseDescription TEXT,
    isActive BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE DQRuleSetRuleMap (
    ruleSetRuleMapID UUID PRIMARY KEY,
    ruleID UUID REFERENCES UDPDQRule(ruleID),
    customerID VARCHAR(50) NOT NULL,
    userID VARCHAR(50) NOT NULL,
    isCrossObjectDQRule BOOLEAN NOT NULL DEFAULT TRUE,
    ruleSetID UUID REFERENCES UDPDQRuleSet(ruleSetID),
    isActive BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE ruleSetExecutionSchedule (
    ruleSetExecutionScheduleID UUID PRIMARY KEY,
    ruleSetID UUID REFERENCES UDPDQRuleSet(ruleSetID) NOT NULL,
    customerID VARCHAR(50) NOT NULL,
    userID VARCHAR(50) NOT NULL,
    ruleSetExecutionSchedule TEXT NOT NULL,
    customerID VARCHAR(50) NOT NULL,
    userID VARCHAR(50) NOT NULL,
    isActive BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE UDPRuleSetExecution (
    udpDataAssetRulesExecutionID UUID PRIMARY KEY,
    ruleSetID UUID REFERENCES UDPDQRuleSet(ruleSetID) NOT NULL,
    customerID VARCHAR(50) NOT NULL,
    userID VARCHAR(50) NOT NULL,
    executionDate TIMESTAMP NOT NULL,
    dqScore INTEGER,
    totalNumberofDQRules INTEGER,
    numberofDQRulesPassed INTEGER,
    numberofDQRulesFailed INTEGER,
    dqRuleExecutionTriggerType VARCHAR(50) NOT NULL CHECK (dqRuleExecutionTriggerType IN ('MANUAL', 'SCHEDULED')),
    dqRuleSetExecutionResult TEXT
);





UDPDQRule
================================================================

You are an expert Pythoon api developer. can you ctreate microservices REST api for the following table for UDPDataQuality domain? 
Important instructions:
-- CREATE APIS FOR GET, POST, PUT
-- All API Input must include assetID,customerID, assetType 
-- GET API Input may include optionally ruleObjectPath and/or ruleID
-- VALIDATE assetType MUST BE IN ('DSRC', 'QRY', 'DF', 'DS'))
-- Generate UUID while creating a new record in Postgres database
-- Language/Framework: Use Python with Flask API for this.
-- Database: PostgreSQL Database
-- db cONNECTION: psycopg2
-- Use Camel Case for all naming 
-- use UDPDataQuality as the microservice domain name
-- Include complete error handling and exception management in code
  -- Include all data elements in Model definition

Table:

CREATE TABLE UDPDQRule (
    ruleID UUID PRIMARY KEY,
    assetID UUID NOT NULL,  -- UUID of the object
    customerID VARCHAR(50) NOT NULL,
    userID VARCHAR(50) NOT NULL,
    assetType VARCHAR(50) NOT NULL CHECK (assetType IN ('DSRC', 'QRY', 'DF', 'DS')),
    assetName VARCHAR(500) NOT NULL,
    ruleObjectPath VARCHAR(2000),  -- Format: <entityName/columnName>
    objectType VARCHAR(50) NOT NULL CHECK (objectType IN ('DATABASE', 'ENTITY', 'ATTRIBUTE')),
    dqRuleDefFormatType VARCHAR(50) CHECK (dqRuleDefFormatType IN ('CONFIG', 'SQL')),
    dqRuleType VARCHAR(500) NOT NULL,
    dqRuleTypeValue VARCHAR(500) NOT NULL,
    dqMetricType VARCHAR(500) NOT NULL,
    dqMetricTypeValue VARCHAR(500) NOT NULL,
    dqRuleDefinitionType VARCHAR(50) NOT NULL CHECK (dqRuleDefinitionType IN ('AUTO', 'CUSTOM')),
    dqRuleName VARCHAR(500) NOT NULL,
    dqRuleDescription VARCHAR(1000),
    dqRuleLLMPrompt TEXT,
    dqRuleDefinition TEXT,
    dqRuleParams TEXT,
    dqRuleAsserTionComparator VARCHAR2(10),
    dqRuleSeverity TEXT CHECK (dqRuleSeverity IN ('LOW', 'MEDIUM', 'HIGH', 'not defined')) DEFAULT 'not defined',
    isActive BOOLEAN NOT NULL DEFAULT TRUE
);








UDPDQRuleSet
====================================

You are an expert Pythoon api developer. can you ctreate microservices REST api for the following table for UDPDataQuality domain? 
Important instructions:
-- CREATE APIS FOR GET, POST, PUT
-- All API Input must include assetID,customerID, userID, assetType 
-- GET API Input may include optionally ruleSetID 
-- VALIDATE assetType MUST BE IN ('DSRC', 'QRY', 'DF', 'DS'))
-- Generate UUID while creating a new record in Postgres database
-- Language/Framework: Use Python with Flask API for this.
-- Database: PostgreSQL Database
-- db cONNECTION: psycopg2
-- Use Camel Case for all naming 
-- use UDPDataQuality as the microservice domain name
-- Include complete error handling and exception management in code
  -- Include all data elements in Modeldefinition

Table:

CREATE TABLE UDPDQRuleSet (
    ruleSetID UUID PRIMARY KEY,
    customerID VARCHAR(50) NOT NULL,
    userID VARCHAR(50) NOT NULL,
    assetID UUID NOT NULL,  -- UUID of the object
    userID VARCHAR(50) NOT NULL,
    assetType VARCHAR(50) NOT NULL CHECK (assetType IN ('DSRC', 'QRY', 'DF', 'DS')),
    assetName VARCHAR(500) NOT NULL,
    ruleSetName VARCHAR(500) NOT NULL,
    ruleSetDescription VARCHAR(1000),
    ruleSetUseCaseDescription TEXT,
    isActive BOOLEAN NOT NULL DEFAULT TRUE
);



DQRuleSetRuleMap 
====================================

You are an expert Pythoon api developer. can you ctreate microservices REST api for the following table for UDPDataQuality domain? 
Important instructions:
-- CREATE APIS FOR GET, POST, PUT
-- All API Input must include customerID 
-- GET API Input may include optionally ruleSetID 
-- Generate UUID while creating a new record in Postgres database
-- Language/Framework: Use Python with Flask API for this.
-- Database: PostgreSQL Database
-- db cONNECTION: psycopg2
-- Use Camel Case for all naming 
-- use UDPDataQuality as the microservice domain name
-- Include complete error handling and exception management in code
  -- Include all data elements in Modeldefinition

Table:


CREATE TABLE DQRuleSetRuleMap (
    ruleSetRuleMapID UUID PRIMARY KEY,
    ruleID UUID REFERENCES UDPDQRule(ruleID),
    customerID VARCHAR(50) NOT NULL,
    userID VARCHAR(50) NOT NULL,
    isCrossObjectDQRule BOOLEAN NOT NULL DEFAULT TRUE,
    ruleSetID UUID REFERENCES UDPDQRuleSet(ruleSetID),
    isActive BOOLEAN NOT NULL DEFAULT TRUE
);

