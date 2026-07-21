#!/bin/bash

# =====================================
# Linux User Management Toolkit
# Version 5
# Author: Kutlwano Makhabane
# =====================================

# -------------------------
# Helper Functions
# -------------------------

print_header() {

    clear

    echo "======================================"
    echo "   Linux User Management Toolkit"
    echo "======================================"
    echo
}

show_menu() {

    echo "1. Create User"
    echo "2. Delete User"
    echo "3. List Users"
    echo "4. Lock User"
    echo "5. Unlock User"
    echo "6. Change Password"
    echo "7. Exit"
    echo
}

pause() {

    echo
    read -p "Press Enter to continue..."
}

invalid_option() {

    echo
    echo "Invalid option. Please choose between 1 and 7."
}

get_username() {

    read -p "Enter username: " username
}

# Check whether a user exists
user_exists() {

    id "$1" > /dev/null 2>&1
}

# Validate username
valid_username() {

    if [[ "$1" =~ ^[a-z][a-z0-9_-]*$ ]]
    then
        return 0
    else
        return 1
    fi
}

# -------------------------
# Create User
# -------------------------

create_user() {

    get_username

    if ! valid_username "$username"
    then
        echo
        echo "Invalid username."
        echo "Username must:"
        echo "- Start with a lowercase letter"
        echo "- Contain only lowercase letters, numbers, _ or -"
        return
    fi

    if user_exists "$username"
    then
        echo
        echo "User already exists."

    else

        sudo adduser "$username"

        echo
        echo "User created successfully."

    fi
}

# -------------------------
# Delete User
# -------------------------

delete_user() {

    get_username

    if ! valid_username "$username"
    then
        echo
        echo "Invalid username."
        return
    fi

    if user_exists "$username"
    then

        read -p "Delete this user and home directory? (y/n): " answer

        if [ "$answer" = "y" ] || [ "$answer" = "Y" ]
        then

            sudo userdel -r "$username"

            echo
            echo "User deleted."

        else

            echo
            echo "Deletion cancelled."

        fi

    else

        echo
        echo "User does not exist."

    fi
}

# -------------------------
# List Users
# -------------------------

list_users() {

    echo
    echo "Registered Users"
    echo "------------------------------"

    printf "%-20s %-10s\n" "USERNAME" "UID"
    echo "------------------------------"

    awk -F: '$3 >= 1000 && $3 < 65534 {
        printf "%-20s %-10s\n", $1, $3
    }' /etc/passwd
}

# -------------------------
# Lock User
# -------------------------

lock_user() {

    get_username

    if ! valid_username "$username"
    then
        echo
        echo "Invalid username."
        return
    fi

    if user_exists "$username"
    then

        sudo usermod -L "$username"

        echo
        echo "User locked."

    else

        echo
        echo "User does not exist."

    fi
}

# -------------------------
# Unlock User
# -------------------------

unlock_user() {

    get_username

    if ! valid_username "$username"
    then
        echo
        echo "Invalid username."
        return
    fi

    if user_exists "$username"
    then

        sudo usermod -U "$username"

        echo
        echo "User unlocked."

    else

        echo
        echo "User does not exist."

    fi
}

# -------------------------
# Change Password
# -------------------------

change_password() {

    get_username

    if ! valid_username "$username"
    then
        echo
        echo "Invalid username."
        return
    fi

    if user_exists "$username"
    then

        sudo passwd "$username"

    else

        echo
        echo "User does not exist."

    fi
}

# =====================================
# Main Program
# =====================================

while true
do

    print_header

    show_menu

    read -p "Choose an option: " option

    case $option in

        1)
            create_user
            ;;

        2)
            delete_user
            ;;

        3)
            list_users
            ;;

        4)
            lock_user
            ;;

        5)
            unlock_user
            ;;

        6)
            change_password
            ;;

        7)
            echo
            echo "Thank you for using Linux User Management Toolkit."
            echo "Goodbye!"
            break
            ;;

        *)
            invalid_option
            ;;
    esac

    pause

done