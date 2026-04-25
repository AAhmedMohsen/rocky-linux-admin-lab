#!/bin/bash
# ============================================
# User Management Script
# Author: Ahmed Mohsen
# Description: Create, delete, list users
# ============================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Must run as root
if [ "$EUID" -ne 0 ]; then
  echo -e "${RED}Please run as root${NC}"
  exit 1
fi

# Show menu
show_menu() {
  echo "============================================"
  echo "         User Management System"
  echo "============================================"
  echo "1. Create new user"
  echo "2. Delete user"
  echo "3. List all users"
  echo "4. Add user to group"
  echo "5. Show user info"
  echo "6. Lock user account"
  echo "7. Unlock user account"
  echo "8. Exit"
  echo "============================================"
  echo -n "Choose an option: "
}

create_user() {
  echo -n "Enter username: "
  read USERNAME
  echo -n "Enter full name: "
  read FULLNAME
  echo -n "Enter department group: "
  read GROUP

  # Create group if not exists
  groupadd $GROUP 2>/dev/null

  # Create user
  useradd -m -s /bin/bash -c "$FULLNAME" -G $GROUP $USERNAME

  # Set password
  echo -n "Enter password: "
  read -s PASSWORD
  echo "$USERNAME:$PASSWORD" | chpasswd

  echo -e "\n${GREEN}User $USERNAME created successfully${NC}"
  echo "Home directory: /home/$USERNAME"
  echo "Group: $GROUP"
}

delete_user() {
  echo -n "Enter username to delete: "
  read USERNAME

  if id "$USERNAME" &>/dev/null; then
    userdel -r $USERNAME
    echo -e "${GREEN}User $USERNAME deleted successfully${NC}"
  else
    echo -e "${RED}User $USERNAME does not exist${NC}"
  fi
}

list_users() {
  echo "============================================"
  echo "Regular users on this system:"
  echo "============================================"
  awk -F: '$3 >= 1000 && $3 < 65534 {print "Username: "$1"\tHome: "$6}' /etc/passwd
}

add_to_group() {
  echo -n "Enter username: "
  read USERNAME
  echo -n "Enter group name: "
  read GROUP

  usermod -aG $GROUP $USERNAME
  echo -e "${GREEN}$USERNAME added to $GROUP successfully${NC}"
}

show_user_info() {
  echo -n "Enter username: "
  read USERNAME

  if id "$USERNAME" &>/dev/null; then
    echo "============================================"
    id $USERNAME
    echo "Home: $(eval echo ~$USERNAME)"
    echo "Shell: $(grep "^$USERNAME:" /etc/passwd | cut -d: -f7)"
    echo "Password expiry:"
    chage -l $USERNAME
  else
    echo -e "${RED}User $USERNAME does not exist${NC}"
  fi
}

lock_user() {
  echo -n "Enter username to lock: "
  read USERNAME
  usermod -L $USERNAME
  echo -e "${GREEN}User $USERNAME locked successfully${NC}"
}

unlock_user() {
  echo -n "Enter username to unlock: "
  read USERNAME
  usermod -U $USERNAME
  echo -e "${GREEN}User $USERNAME unlocked successfully${NC}"
}

# Main loop
while true; do
  show_menu
  read CHOICE
  case $CHOICE in
    1) create_user ;;
    2) delete_user ;;
    3) list_users ;;
    4) add_to_group ;;
    5) show_user_info ;;
    6) lock_user ;;
    7) unlock_user ;;
    8) echo "Goodbye!"; exit 0 ;;
    *) echo -e "${RED}Invalid option${NC}" ;;
  esac
  echo ""
done
