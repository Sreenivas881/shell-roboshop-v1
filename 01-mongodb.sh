
#!/bin/bash

user_id=$(id -u)
logs_folder="/var/log/roboshop"
logs_file="${logs_folder}/$(basename "$0").log"

R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

if [ "$user_id" -ne 0 ]; then
    echo "Please run this script with sudo access."
    exit 1
fi

mkdir -p "$logs_folder"

echo "Script started executing at $(date +"%F %T")" &>> "$logs_file"

validate() {
    if [ "$1" -ne 0 ]; then
        echo -e "${2}..${R}FAILED${N}" | tee -a "$logs_file"
        exit 1
    else
        echo -e "${2}..${G}SUCCESS${N}" | tee -a "$logs_file"
    fi
}

cp mongo.repo /etc/yum.repos.d/mongo.repo
validate $? "Adding MongoDB repo"

dnf install mongodb-org -y
validate $? "Installing MongoDB"

systemctl enable --now mongod
validate $? "Enabling and starting MongoDB"

