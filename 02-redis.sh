
#!/bin/bash

USER_ID=$(id -u)
LOGS_FOLDER="/var/log/roboshop"
LOGS_FILE="${LOGS_FOLDER}/$(basename "$0").log"

R="\e[31m"
G="\e[32m"
N="\e[0m"

if [ "$USER_ID" -ne 0 ]; then
    echo "Please run this script with sudo access."
    exit 1
fi

mkdir -p "$LOGS_FOLDER"

timestamp() {
    date "+%F %T"
}

validate() {
    if [ "$1" -ne 0 ]; then
        echo -e "$(timestamp) [ERROR] ${2}..${R}FAILED${N}" | tee -a "$LOGS_FILE"
        exit 1
    else
        echo -e "$(timestamp) [INFO] ${2}..${G}SUCCESS${N}" | tee -a "$LOGS_FILE"
    fi
}

echo "$(timestamp) [INFO] ==== Script started Execution ====" | tee -a "$LOGS_FILE"

dnf install valkey -y &>> "$LOGS_FILE"
validate $? "Installing Valkey"

systemctl enable --now valkey &>> "$LOGS_FILE"
validate $? "Enabling and starting Valkey"

valkey-cli ping | grep -q PONG
validate $? "Validating Valkey"

