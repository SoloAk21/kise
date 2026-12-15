#!/usr/bin/env bash
# Sends fictional bank SMS to a running Android emulator for manual testing.
# Usage: tool/emu_seed_sms.sh   (needs adb on PATH and one emulator attached)
set -euo pipefail
send() { adb emu sms send "$1" "$2" >/dev/null; sleep 1; }

send CBE "Dear Abebe your Account 1*****5678 has been Credited by Selam Bekele with ETB 18,500.00. Your Current Balance is ETB 24,310.40. Thank you for Banking with CBE!"
send CBE "Dear  Abebe Kebede You have successfully transferred ETB400.00 from account 1**5678 to account 1**7318 (Almaz Tesfaye). Service charge of ETB 0.50 and VAT(15%) of ETB0.08 and Disaster Recovery(5%) of 0.03 with total of ETB400.61 .Your current balance is ETB23,909.79. Thanks for Banking with CBE. https://mbreciept.cbe.com.et/v2-TESTREF0001"
send CBE "Dear Abebe, an ATM withdrawal of ETB1500.00 was made from your account 1*****5678. Service charge of ETB 5.00 and VAT(15%) of ETB0.75. Your current balance is ETB22,404.04. Thank you for Banking with CBE!"
send 127 "Dear Abebe You have transferred ETB 260.00 to Selam Awoke (2519****9626) on 09/12/2026 08:07:05. Your transaction number is DJ90TEST01. The service fee is  ETB 1.74 and  15% VAT on the service fee is ETB 0.26. Your current E-Money Account balance is ETB 1,338.90. Thank you for using telebirr"
send 127 "Dear Abebe You have received ETB 150.00 from Meron Haile (2519****1234) on 12/12/2026 18:20:10. Your transaction number is DK11TEST02. Your current E-Money Account balance is ETB 1,488.90. Thank you for using telebirr"
send 127 "Dear Abebe You have recharged ETB 50.00 airtime for 251911223344 on 13/12/2026 09:00:00. Your transaction number is DL22TEST03. Your current E-Money Account balance is ETB 1,438.90. Thank you for using telebirr"
send BoA "Dear Abebe, your account 2*93 was debited with ETB 300.00. Available Balance: ETB 9,700.00. Ref: FT26TEST0004. Thank you for banking with Bank of Abyssinia"
send CBE "Your one-time password is 482913. Do not share it with anyone. CBE"
send CBE "Dear customer, CBE branches will be closed on Sunday for maintenance."
echo "sent 9 messages (7 transactions, 1 OTP, 1 notice)"
