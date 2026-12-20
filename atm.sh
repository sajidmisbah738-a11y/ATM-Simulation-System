
#!/bin/bash

PIN="1234"
saving_balance=10000
current_balance=20000
balance=0
account_type=""
last_transaction="No Transaction"
last_amount=0
last_charges=0

clear_screen() {
    clear
}

login() {
    echo "================================"
    echo "          ATM MACHINE"
    echo "================================"
    echo "Please Insert Your ATM Card"
    read -p "Press Enter to Continue..."

    for ((i=1; i<=3; i++)); do
        read -s -p "Enter Your 4-Digit PIN: " entered_pin
        echo

        if [[ "$entered_pin" == "$PIN" ]]; then
            echo "Login Successful!"
            sleep 1
            return 0
        else
            echo "Incorrect PIN! Attempts left: $((3-i))"
        fi
    done

    echo "Your Card is Blocked!"
    return 1
}

select_account() {
    clear
    echo "===== SELECT ACCOUNT ====="
    echo "1. Saving Account"
    echo "2. Current Account"
    read -p "Select Account: " choice

    case "$choice" in
        1)
            account_type="Saving Account"
            balance=$saving_balance
            ;;
        2)
            account_type="Current Account"
            balance=$current_balance
            ;;
        *)
            echo "Invalid Choice!"
            sleep 1
            select_account
            ;;
    esac
}

update_balance() {
    if [[ "$account_type" == "Saving Account" ]]; then
        saving_balance=$balance
    else
        current_balance=$balance
    fi
}

check_balance() {
    echo "===== BALANCE INQUIRY ====="
    echo "Account: $account_type"
    echo "Available Balance: Rs.$balance"
    read -p "Press Enter to Continue..."
}

withdraw_money() {
    amount=$1
    charges=2

    if ! [[ "$amount" =~ ^[0-9]+$ ]] || (( amount <= 0 )); then
        echo "Invalid Amount!"
        sleep 1
        return
    fi

    if (( amount % 500 != 0 )); then
        echo "Amount must be a multiple of Rs.500!"
        sleep 1
        return
    fi

    total=$((amount + charges))

    if (( total > balance )); then
        echo "Insufficient Balance!"
        sleep 1
        return
    fi

    balance=$((balance - total))
    update_balance

    last_transaction="Cash Withdrawal"
    last_amount=$amount
    last_charges=$charges

    read -p "Would You Like a Receipt? (Y/N): " receipt

    if [[ "$receipt" == "Y" || "$receipt" == "y" ]]; then
        echo
        echo "========== ATM RECEIPT =========="
        echo "Account: $account_type"
        echo "Transaction: Cash Withdrawal"
        echo "Withdrawal Amount: Rs.$amount"
        echo "Service Charges: Rs.$charges"
        echo "Total Deduction: Rs.$total"
        echo "Remaining Balance: Rs.$balance"
        echo "================================="
    fi

    echo
    echo "PLEASE TAKE YOUR CASH"
    echo "THANK YOU FOR USING ATM"
    read -p "Press Enter to Continue..."
}

cash_withdrawal() {
    while true; do
        clear
        echo "===== CASH WITHDRAWAL ====="
        echo "1. Rs.1000"
        echo "2. Rs.2000"
        echo "3. Rs.3000"
        echo "4. Rs.4000"
        echo "5. Rs.5000"
        echo "6. Other Amount"
        echo "7. Main Menu"

        read -p "Select Option: " choice

        case "$choice" in
            1) withdraw_money 1000 ;;
            2) withdraw_money 2000 ;;
            3) withdraw_money 3000 ;;
            4) withdraw_money 4000 ;;
            5) withdraw_money 5000 ;;
            6)
                read -p "Enter Amount: Rs." amount
                withdraw_money "$amount"
                ;;
            7) break ;;
            *) echo "Invalid Choice!"; sleep 1 ;;
        esac
    done
}

change_pin() {
    read -s -p "Enter Old PIN: " old_pin
    echo

    if [[ "$old_pin" != "$PIN" ]]; then
        echo "Incorrect PIN!"
        sleep 1
        return
    fi

    read -s -p "Enter New 4-Digit PIN: " new_pin
    echo

    if ! [[ "$new_pin" =~ ^[0-9]{4}$ ]]; then
        echo "PIN must contain exactly 4 digits!"
        sleep 1
        return
    fi

    read -s -p "Confirm New PIN: " confirm_pin
    echo

    if [[ "$new_pin" == "$confirm_pin" ]]; then
        PIN="$new_pin"
        echo "PIN Changed Successfully!"
    else
        echo "PIN Does Not Match!"
    fi

    read -p "Press Enter to Continue..."
}

mini_statement() {
    echo "===== MINI STATEMENT ====="
    echo "Last Transaction: $last_transaction"
    echo "Withdrawal Amount: Rs.$last_amount"
    echo "Service Charges: Rs.$last_charges"
    echo "Available Balance: Rs.$balance"
    read -p "Press Enter to Continue..."
}

main_menu() {
    while true; do
        clear
        echo "================================"
        echo "           MAIN MENU"
        echo "================================"
        echo "1. Balance Inquiry"
        echo "2. Change PIN"
        echo "3. Mini Statement"
        echo "4. Cash Withdrawal"
        echo "5. Exit / Logout"

        read -p "Select Option: " choice

        case "$choice" in
            1) check_balance ;;
            2) change_pin ;;
            3) mini_statement ;;
            4) cash_withdrawal ;;
            5)
                echo
                echo "THANK YOU FOR USING ATM"
                echo "PLEASE TAKE YOUR CARD"
                exit 0
                ;;
            *) echo "Invalid Choice!"; sleep 1 ;;
        esac
    done
}

if login; then
    select_account
    cash_withdrawal
    main_menu
else
    echo "ATM SESSION TERMINATED!"
    exit 1
fi
