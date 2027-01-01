#!/bin/sh
# Publish a payment link (Stripe / PayPal / Cash App / whatever) to the
# ReviewClip landing page.
#
#   ./set-pay-link.sh https://buy.stripe.com/xxxx
#   ./set-pay-link.sh --clear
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
  printf '%s\n' "$1" > pay-link.txt
  git add pay-link.txt
  git commit -m "chore: publish payment link"
else
  echo "usage: $0 <https-url> | --clear" >&2
  exit 2
fi

git push -q origin main
echo "published. github pages will rebuild in ~1-2 min."
echo "verify: curl -s https://sinjin-haus1.github.io/reviewclip-site/pay-link.txt"
