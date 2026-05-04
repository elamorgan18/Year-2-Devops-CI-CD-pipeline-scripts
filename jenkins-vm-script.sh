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

# GitLab Server Key Initialisation
echo "============== Installing Gitlab Server Key =============="
touch .ssh/known_hosts
ssh-keyscan git.cardiff.ac.uk >> .ssh/known_hosts
chmod 644 .ssh/known_hosts

# Java Initialisation
echo "==================== Installing Java ===================="
sudo dnf install -y java-21-openjdk
cd /opt 
sudo mkdir java 
cd java 

echo "Java 21.0.10+7..."
sudo curl -sLO https://github.com/adoptium/temurin21-binaries/releases/download/jdk-21.0.10%2B7/OpenJDK21U-jdk_x64_linux_hotspot_21.0.10_7.tar.gz
sudo tar xvfz OpenJDK21U-jdk_x64_linux_hotspot_21.0.10_7.tar.gz 

echo "Java 25.0.2+10..."
sudo curl -sLO https://github.com/adoptium/temurin25-binaries/releases/download/jdk-25.0.2%2B10/OpenJDK25U-jdk_x64_linux_hotspot_25.0.2_10.tar.gz
sudo tar xvfz OpenJDK25U-jdk_x64_linux_hotspot_25.0.2_10.tar.gz

echo "Java 17.0.18+8..."
sudo curl -sLO https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.18%2B8/OpenJDK17U-jdk_x64_linux_hotspot_17.0.18_8.tar.gz
sudo tar xvfz OpenJDK17U-jdk_x64_linux_hotspot_17.0.18_8.tar.gz

# List all the java verisons put into /opt/java
echo "List all the java versions in /opt/java... "
ls

echo "Exporting tha java path I am using for my project..."
cd /root
export PATH=/opt/java/jdk-21.0.10+7/bin:$PATH 
export JAVA_HOME=/opt/java/jdk-21.0.10+7 

# Gradle Initialisation
echo "==================== Installing Gradle ===================="
cd /opt 
sudo mkdir gradle 
cd gradle 

echo "Gradle 8.14.3..."
sudo curl -sLO  https://services.gradle.org/distributions/gradle-8.14.3-bin.zip

echo "Gradle 8.13..."
sudo curl -sLO https://services.gradle.org/distributions/gradle-8.13-bin.zip

echo "Gradle 9.2.1..."
sudo curl -sLO https://services.gradle.org/distributions/gradle-9.2.1-bin.zip

echo "Installing zip unzip…"
sudo dnf install zip unzip -y

echo "Unzipping All Gradle Versions..."
sudo unzip gradle-8.14.3-bin.zip
sudo unzip gradle-8.13-bin.zip
sudo unzip gradle-9.2.1-bin.zip

# List all the gradle verisons put into /opt/gradle
echo "List all the gradle versions in /opt/gradle..."
ls


echo "Exporting tha gradle path I am using for my project..."
cd /root
export PATH=/opt/gradle/gradle-8.14.3/bin:$PATH 


# MariaDB Initialisation
echo "==================== Initialising Mariadb ===================="
sudo dnf install mariadb-server -y
sudo systemctl enable mariadb.service
sudo systemctl start mariadb.service
systemctl status mariadb.service

# set root user password
echo "about to set root user password..."
sudo mysql -u 'root' -e "ALTER USER 'root'@'localhost' IDENTIFIED BY 'comsc';"
sudo mysql -u 'root' -pcomsc -e"CREATE DATABASE IF NOT EXISTS digital_skills_wales"
echo "completed root user password and database..."


# Jenkins Initialisation 
echo "==================== Initialising Jenkins ===================="
sudo curl -sL https://pkg.jenkins.io/rpm-stable/jenkins.repo -o /etc/yum.repos.d/jenkins.repo
sudo dnf install -y fontconfig
sudo dnf install -y jenkins

# Jenkins Startup
echo "==================== Starting Jenkins ===================="
sudo systemctl enable jenkins
sudo systemctl start jenkins
systemctl status jenkins

# Jenkins Admin Password
echo "==================== Jenkins Admin Password ===================="
sudo cat /var/lib/jenkins/secrets/initialAdminPassword

echo "end of script..."