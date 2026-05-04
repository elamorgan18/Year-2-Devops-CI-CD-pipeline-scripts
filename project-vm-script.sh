#!/bin/bash

LOGFILE="/var/log/server.log" # create a log file on the server
exec > "$LOGFILE" 2>&1 # redirect stdout and stderr to the log file
set -euo pipefail # enable strict mode error handling
set -x # enable debug mode


cd /root # change to a known directory
whoami # who is this script running as
pwd # where is this script running


# Git Initialisation 
echo "==================== Installing Git ===================="

sudo dnf install git -y
git --version

# Java Initialisation
echo "==================== Installing Java ===================="

cd /opt 
sudo mkdir java 
cd java 
sudo curl -sLO https://github.com/adoptium/temurin21-binaries/releases/download/jdk-21.0.10%2B7/OpenJDK21U-jdk_x64_linux_hotspot_21.0.10_7.tar.gz
sudo tar xvfz OpenJDK21U-jdk_x64_linux_hotspot_21.0.10_7.tar.gz 
cd jdk-21.0.10+7/bin 
export PATH=/opt/java/jdk-21.0.10+7/bin:$PATH 
export JAVA_HOME=/opt/java/jdk-21.0.10+7 
echo "Verifying Java version…" 

echo "Confirming Java..."
which java
which javac

# Gradle Initialisation
echo "==================== Installing Gradle ===================="

cd /opt 
sudo mkdir gradle 
cd gradle 
sudo curl -sLO  https://services.gradle.org/distributions/gradle-8.14.3-bin.zip

echo "Installing zip unzip…"
sudo dnf install zip unzip -y

echo "Unzipping Gradle…"
sudo unzip gradle-8.14.3-bin.zip

cd gradle-8.14.3/bin
 
export PATH=/opt/gradle/gradle-8.14.3/bin:$PATH 

echo "Verifying Gradle version…" 
./gradle --version


# GitLab Server Key Initialisation
echo "============== Installing Gitlab Server Key =============="
cd /root
touch .ssh/known_hosts
ssh-keyscan git.cardiff.ac.uk >> .ssh/known_hosts
chmod 644 .ssh/known_hosts

# GitLab Deployment Key Initialisation
echo "============ Installing Gitlab Deployment Key ============"

touch project.key
cat << 'EOF' >> project.key
-----BEGIN OPENSSH PRIVATE KEY-----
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
-----END OPENSSH PRIVATE KEY-----
EOF
chmod 400 project.key


# MariaDB Initialisation
echo "==================== Initialising Mariadb ===================="
sudo dnf install mariadb-server -y
sudo systemctl enable mariadb.service
sudo systemctl start mariadb.service
systemctl status mariadb.service

# Cloning Project
echo "==================== Cloning Project ===================="
ssh-agent bash -c 'ssh-add project.key; git clone git@git.cardiff.ac.uk:c22013484/devops-fork-22013484.git'
cd devops-fork-22013484/

# Creating Database
echo "==================== Creating Database ===================="
sudo mysql -e "CREATE DATABASE IF NOT EXISTS digital_skills_wales;"
 
# Inporting Database Schemas
echo "==================== Importing Database Schemas ===================="
sudo mysql digital_skills_wales < src/main/resources/schema-maria.sql
sudo mysql digital_skills_wales < src/main/resources/schema.sql

# Importing Database Data
echo "==================== Importing Database Data ===================="
sudo mysql digital_skills_wales < src/main/resources/data-maria.sql
sudo mysql digital_skills_wales < src/main/resources/data.sql

# Creating Database User
echo "==================== Creating Database User ===================="
sudo mysql digital_skills_wales < src/main/resources/create-user.sql

# Verifying Database Setup
echo "==================== Verifying Database Setup ===================="
mysql -u comsc -pcomsc -e "SHOW DATABASES; USE digital_skills_wales; SHOW TABLES;"

# Start Application
echo "==================== Running the Application ===================="

# Running Checkstyle and Junit tests
echo "running Checkstyle and Junit tests..."
./gradlew clean build

# Bootrun
nohup java -jar build/libs/ASE_25_Team_2-0.0.1-SNAPSHOT.jar >> /var/log/server.log 2>&1 &

echo "end of script..."