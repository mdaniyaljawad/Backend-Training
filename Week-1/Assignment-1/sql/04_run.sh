#!/usr/bin/env bash
# Runs 04_constraints_rejected.sql one statement at a time and prints each statement with the server's answer.
cd "$(dirname "$0")"
M="docker exec -i mysqltrain mysql -uroot -ppw autocare"
while IFS= read -r line; do
  case "$line" in
    ''|USE*) ;;
    --*) printf '\n%s\n' "$line" ;;
    *) printf '%s\n' "$line"
       out=$($M -e "$line" </dev/null 2>&1 | grep -v 'Using a password')
       [ -z "$out" ] && echo "  >>> ACCEPTED (unexpected!)" || echo "  >>> $out" ;;
  esac
done < 04_constraints_rejected.sql
