#!/bin/sh
# Publish a payment link (Stripe / PayPal / Cash App / whatever) to the
# ReviewClip landing page.
#
#   ./set-pay-link.sh https://buy.stripe.com/xxxx
#   ./set-pay-link.sh --clear
#
# A bare payment HANDLE is also accepted and normalized into a working link,
# so the human does not have to create a Stripe product to unblock checkout:
#
#   ./set-pay-link.sh cash:sinjinhaus   -> https://cash.me/$sinjinhaus
#   ./set-pay-link.sh paypal:sinjin.haus-> https://paypal.me/sinjin.haus
#   ./set-pay-link.sh venmo:sinjin-haus -> https://venmo.com/sinjin-haus
#   ./set-pay-link.sh zelle:sinjin@x.com-> mailto link (Zelle has no web pay)
#   ./set-pay-link.sh stripe:https://buy.stripe.com/xxxx -> unchanged
#
# The landing page fetches pay-link.txt on load. If it holds a real https URL
# the "Pay $49/mo" button appears in the pricing block and points at it.
# If the file is empty the button stays hidden, so nobody is ever sent to a
# dead checkout.
set -e
DIR=$(cd "$(dirname "$0")" && pwd)
cd "$DIR"

if [ "$1" = "--clear" ]; then
  printf '' > pay-link.txt
  git add pay-link.txt
  git commit -m "chore: clear payment link"
elif [ -n "$1" ]; then
  case "$1" in
    cash:*)    url="https://cash.me/\$${1#cash:}" ;;
    paypal:*)  url="https://paypal.me/${1#paypal:}" ;;
    venmo:*)   url="https://venmo.com/${1#venmo:}" ;;
    zelle:*)   url="mailto:${1#zelle:}?subject=ReviewClip%20subscription&body=ReviewClip%20subscription%20%2499%2Fmonth" ;;
    stripe:*)  url="${1#stripe:}" ;;
    http://*|https://*) url="$1" ;;
    *) echo "error: unrecognised payment link: $1" >&2
       echo "use https://..., or cash:/paypal:/venmo:/zelle:/stripe: <handle>" >&2
       exit 2 ;;
  esac
  printf '%s\n' "$url" > pay-link.txt
  git add pay-link.txt
  git commit -m "chore: publish payment link"
else
  echo "usage: $0 <https-url|cash:|paypal:|venmo:|zelle:|stripe:> | --clear" >&2
  exit 2
fi

git push -q origin main
echo "published. github pages will rebuild in ~1-2 min."
echo "verify: curl -s https://sinjin-haus1.github.io/reviewclip-site/pay-link.txt"
