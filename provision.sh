
########################################

# Name: Dhaval Chavda
# Date: 16-06-2026
# writing this script for multiple reasons 1. importing .csv file with appropriate message 2. check user if exist
# 3. create user 4. create specific group according to dept. 5. create shared directory 6. set permission to 2770.
# 7. force user to change their password 8. log every successful creation with timestamp

########################################


#!/bin/bash

# set -x

if [ "$1" = "" ]
then
echo "error happened no csv"
exit 1
fi

while IFS=',' read -r username department
do
if grep "^$username:" /etc/passwd
then
 echo "User $username already exist"
 echo "$(date '+%Y-%m-%d %H:%M:%S') [WARN] - User $username already exists. Skipped" >> /var/log/provision_audit.log
else
echo "User $username does not exist"


if ! getent group "$department" &>/dev/null
then
groupadd "$department"
fi

useradd -m -g "$department" "$username"

chage -d 0 "$username"

echo "$(date '+%Y-%m-%d %H:%M:%S') [INFO] - Created user $username in group $department" >> /var/log/provision_audit.log

fi

done < "$1"