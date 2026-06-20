#!/bin/bash

##########################################
# Name: Dhaval Chavda
# Date: 19-06-2026
# purpose is to make a audit report having top 5 users consuming most disk space in /home
# list of users who have not logged in for 30 days
# current system memory usage and load average
##########################################


report_date=$(date '+%Y-%m-%d')
report_file="audit_${report_date}.txt"

echo "gatherd data from $report_date"

topUsers=$(du -sh /home/* 2>/dev/null | sort -rh | head -n 5)
inactiveUsers=$(lastlog -b 30 | grep -v "**Never logged in**")
memInfo=$(free -h)
cpuLoad=$(uptime)


cat << EOF > "$report_file"
=========================================================
                Daily system audit report
=========================================================
Date Generated : $report_date
Run Hostname   : $(hostname)
---------------------------------------------------------

[1] Top 5 home directory storage consumer
---------------------------------------------------------
$topUsers

[2] Users with no logins from last 30 days
---------------------------------------------------------
$inactiveUsers

[3] Core system health metircs
---------------------------------------------------------
$memInfo

CPU Load and Uptime:
$cpuLoad

=========================================================
                End of Report
=========================================================
EOF

echo "sucess: $report_file"