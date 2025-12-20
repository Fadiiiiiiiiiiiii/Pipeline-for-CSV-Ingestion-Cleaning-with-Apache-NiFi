# Pipeline-for-CSV-Ingestion-Cleaning-with-Apache-NiFi

### This project demonstrates a complete CSV ingestion, validation and cleaning pipeline built using Nifi and Docker.

The goal is to simulate a realistic Big Data ingestion use case where raw customer data is received and validated which are separated into 2 parts : 

- clean (valid) records
- invalid (rejected) records

The project focuses on data quality, validation logic, and flow-based processing which are keys challenges in Big Data systems.

# What are the tools we used ? 

For this project, we mostly used : 

 - Apache Nifi for the ingestion, routing and validation
 - Nifi Registry for the versioning of flows
 - Docker to containerized deployment

# Why Apache Nifi ?

Apache Nifi is a core for Big Data tool and it is designed for : 

 - visual data flow
 - ingestion from multiple sources
 - real time routing and transformation

Nifi is particularly great for data pipelines where validation, filtering and traceability are critical.

# Our project Architecture : 

The pipeline we've followed is : 

1. A CSV file containing customer data which is ingested
2. Each record is validated using SQL
3. Valid records are routed to a clean output directory
4. Invalid records are routed to an invalid output directory

What functions did we use ?

 - GetFile (reads CSV files from an input directory)
 - QueryRecord (applies validation rules on each record)
 - PutFile clean (stores valid records)
 - PutFile invalid (stores invalid records)

# Installation : 

Docker Desktop / PowerShell

# Setup : 

Start Nifi

`docker run --name nifi-ece-2025
  -p 8443:8443
  -e NIFI_WEB_HTTPS_PORT=8443
  -e SINGLE_USER_CREDENTIALS_USERNAME=admin
  -e SINGLE_USER_CREDENTIALS_PASSWORD=ChangeMe123456!
  -d apache/nifi:latest`

Access Nifi UI

https://localhost:8443/nifi

Start Nifi registry

`docker run --name nifi-registry-ece-2025
  -p 18080:18080
  -d apache/nifi-registry:latest`

Access registry UI

http://localhost:18080/nifi-registry/

----------------------------------------------------------------------------------

# What is the content of the CSV ?

The input CSV file represents customer accounts with the following fields : 

id, username, password, age, email, country, address, phone

As the goal is to filter between invalid and valid records we intentionally put both valid and invalid records into the CSV file to test our pipeline.

# Validation Rules : 

A record is considered as valid if :
 - id is not null and numeric
 - username is not empty
 - password contains at least 8 characters
 - age is between 13 and 120
 - email contains exactly one "@"
 - country is one of : FR, US, DE, ES, IT
 - address is not empty
 - phone is not empty and has at least 10 characters

# SQL rules :

`SELECT *
FROM FLOWFILE
WHERE
  id IS NOT NULL
  AND CAST(id AS INTEGER) IS NOT NULL
  AND username IS NOT NULL
  AND username <> ''
  AND password IS NOT NULL
  AND CHAR_LENGTH(password) >= 8
  AND age IS NOT NULL
  AND CAST(age AS INTEGER) BETWEEN 13 AND 120
  AND email IS NOT NULL
  AND email LIKE '%@%'
  AND email NOT LIKE '%@@%'
  AND email NOT LIKE '@%'
  AND email NOT LIKE '%@'
  AND country IN ('FR','US','DE','ES','IT')
  AND address IS NOT NULL
  AND address <> ''
  AND phone IS NOT NULL
  AND phone <> ''
  AND CHAR_LENGTH(phone) >= 10`

# Output :

After execution, two directories are generated inside the container:

 - `/home/nifi/customers_clean/customers_valid.csv`
 - `/home/nifi/customers_bad/customers.csv`

To verifiy : 

`
docker exec -it nifi-ece-2025 bash -lc "
echo 'INVALID RECORDS:'
cat /home/nifi/customers_bad/customers.csv
echo ''
echo 'VALID RECORDS:'
cat /home/nifi/customers_clean/customers_valid.csv
"
`

# Screenshots :
Here is our Nifi bucket where our flow will be 
<img width="1912" height="1081" alt="image" src="https://github.com/user-attachments/assets/571642b9-8056-4803-8d7c-dfb72f8dbddf" />


Here the goal is to do the versioning of Nifi flow
<img width="1917" height="775" alt="image" src="https://github.com/user-attachments/assets/12fa6077-7062-4046-8d9d-13d481c07efb" />

Here is where we first configured the GetFile with the right input directory (to test)
<img width="1536" height="811" alt="image" src="https://github.com/user-attachments/assets/57e5b6c7-a4be-4a7f-a686-97610af319f0" />

We tried to do a normal Nifi flow first 
<img width="985" height="769" alt="image" src="https://github.com/user-attachments/assets/b2181ef4-f6c8-4dc6-a37d-8d3ea84dc261" />

Then we've done it for our subject 
<img width="1914" height="994" alt="image" src="https://github.com/user-attachments/assets/c373d9de-396d-4805-bb2a-7b05f2e1f217" />

Configuration of the GetFile 
<img width="1630" height="825" alt="image" src="https://github.com/user-attachments/assets/daac70cc-a299-4fee-ad8e-7cda1b3d47ce" />

Our final flow with first the GetFile which continuously ingests CSV files as soon as they appear, if success bytes will go to the QueryRecord through the success relationship then the QueryRecord that will validate and filter the data by using CSVReader to parse incoming records and then with SQL queries validate or not records based on the content of each rows. Finally we have 2 ways, the first one (PutFile_invalid) through the invalid relationship will store all invalid customer records into a dedicated output directory and as for the (PutFile_clean) through the Clean relationship, all validated customer records will also be stored into a dedicated output directory.
<img width="1330" height="757" alt="image" src="https://github.com/user-attachments/assets/4218f91f-6b90-4fbe-933f-d6f910bfd549" />


# Problems encountered : 

During this project we saw that QueryRecord does not support LENGTH() or REGEXP_LIKE() so we had to use CHAR_LENGTH() and LIKE patterns.

We've also been struggling with the "file already exists" without being able to see them but the problem was that they were invisible (such as ?).

# Conclusion :

This project shows how Apache Nifi can be used to : 
 - Ingest structured data
 - aplly validation rules at scale
 - route clean and invalid data automatically
 - build reproductible and observable Big Data pipelines

We've learned a lot thanks to Big Data Framework, learning how big entreprise manage their data through distributed systems and how to collect, filter and deliver a very high amount of data files.
