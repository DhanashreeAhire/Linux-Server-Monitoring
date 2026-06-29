#!/bin/bash

REPORT="../reports/Health_report.log"
ALERT="../reports/alert.log"
LOGS="../logs/system_logs.log"

echo "================================" >>$REPORT

echo "Health Report" >>$REPORT

echo "Date : $(date)">>$REPORT

echo "================================" >>$REPORT

echo " " >>$REPORT

echo " CPU USAGE " >>$REPORT
top -bn1 | grep "Cpu(s)" >>$REPORT
CPU=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}')
echo "CPU USAGE : $CPU %" >>$REPORT


echo " " >>$REPORT

echo "Memory Usage" >> $REPORT
free -h >>$REPORT
MEMORY=$(free | awk '/Mem:/ {printf("%.2f"),$3/$2*100}')
echo "Memory usage: $MEMORY %" >>$REPORT

echo " " >>$REPORT

echo " Disk Usage " >>$REPORT
df -h >>$REPORT
DISK=$(df /tmp |awk 'END{print $5}' | sed 's/%//')
echo "DISK USAGE : $DISK" >>$REPORT


if [ $DISK -gt 30 ]
then
echo "Alerts Disk usage is above 30 %" >>$ALERT
else 
echo "DISK usage kam hi he bhai " >>$ALERT
fi


echo " " >>$REPORT

echo "Running Services" >>$REPORT
systemctl list-units --type=service --state=running >>$REPORT

SERVICES=("apache2" "jenkins" "mysql" "docker")

for SERVICE in "${SERVICES[@]}"
do

	CHECK=$(systemctl is-active "$SERVICE" 2>/dev/null)
	echo "$SERVICE : $CHECK" >>$REPORT

	if [ "$CHECK" != "active" ]
	then
		echo "$(date) ALERT : $SERVICE is down " >>$ALERT
	fi
done


echo " " >>$REPORT


echo " " >>$REPORT

echo "Running Processes" >>$REPORT
ps -ef | head >>$REPORT

echo "System logs collected in logs " >>$REPORT

journalctl -n 100 >$LOGS
echo " ">>$REPORT
echo "============END OF REPORT==============" >>$REPORT
echo " " >>$REPORT
echo "Health Report Agayana bhidu....."
