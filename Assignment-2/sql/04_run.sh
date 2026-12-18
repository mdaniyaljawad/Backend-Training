#!/usr/bin/env bash
cd "$(dirname "$0")"
M="docker exec -i mysqltrain mysql -uroot -ppw soundwave"
while IFS= read -r line; do
  case "$line" in
    ''|USE*) ;;
    *) printf '\n%s\n' "$line"
       out=$($M -e "$line" </dev/null 2>&1 | grep -v 'Using a password')
       [ -z "$out" ] && echo "  >>> ACCEPTED (unexpected!)" || echo "  >>> $out" ;;
  esac
done < 04_constraints_rejected.sql
