#!/bin/sh
set -eu
umask 077

OPTIONS_FILE="/data/options.json"
PEPPER_FILE="/data/auth_api_key_pepper"

read_option() {
    key="$1"
    fallback="$2"

    if [ -f "$OPTIONS_FILE" ]; then
        value="$(jq -er --arg key "$key" '.[$key]' "$OPTIONS_FILE" 2>/dev/null || true)"
        if [ -n "$value" ] && [ "$value" != "null" ]; then
            printf '%s' "$value"
            return
        fi
    fi

    printf '%s' "$fallback"
}

get_api_key_pepper() {
    configured="$(read_option auth_api_key_pepper '')"
    if [ -n "$configured" ]; then
        printf '%s' "$configured" > "$PEPPER_FILE"
        printf '%s' "$configured"
        return
    fi

    if [ -s "$PEPPER_FILE" ]; then
        cat "$PEPPER_FILE"
        return
    fi

    generated="$(dd if=/dev/urandom bs=48 count=1 2>/dev/null | base64 | tr -d '\n')"
    printf '%s' "$generated" > "$PEPPER_FILE"
    printf '%s' "$generated"
}

export HBOX_MODE=production

export HBOX_LOG_LEVEL="$(read_option log_level info)"
export HBOX_LOG_FORMAT="$(read_option log_format text)"
export HBOX_WEB_MAX_UPLOAD_SIZE="$(read_option max_upload_size 10)"
export HBOX_OPTIONS_ALLOW_LOCAL_LOGIN="$(read_option allow_local_login true)"
export HBOX_OPTIONS_ALLOW_REGISTRATION="$(read_option allow_registration true)"
export HBOX_OPTIONS_ALLOW_ANALYTICS="$(read_option allow_analytics false)"
export HBOX_OPTIONS_GITHUB_RELEASE_CHECK="$(read_option github_release_check true)"
export HBOX_OPTIONS_TRUST_PROXY="$(read_option trust_proxy false)"

export HBOX_OIDC_ENABLED="$(read_option oidc_enabled false)"
export HBOX_OIDC_ISSUER_URL="$(read_option oidc_issuer_url '')"
export HBOX_OIDC_CLIENT_ID="$(read_option oidc_client_id '')"
export HBOX_OIDC_CLIENT_SECRET="$(read_option oidc_client_secret '')"
export HBOX_OIDC_SCOPE="$(read_option oidc_scope 'openid profile email groups')"
export HBOX_OIDC_ALLOWED_GROUPS="$(read_option oidc_allowed_groups '')"
export HBOX_OIDC_GROUP_CLAIM="$(read_option oidc_group_claim groups)"
export HBOX_OIDC_EMAIL_CLAIM="$(read_option oidc_email_claim email)"
export HBOX_OIDC_NAME_CLAIM="$(read_option oidc_name_claim name)"
export HBOX_OIDC_EMAIL_VERIFIED_CLAIM="$(read_option oidc_email_verified_claim email_verified)"
export HBOX_OIDC_BUTTON_TEXT="$(read_option oidc_button_text 'Sign in with Authentik')"
export HBOX_OIDC_STATE_EXPIRY="$(read_option oidc_state_expiry 10m)"
export HBOX_OIDC_REQUEST_TIMEOUT="$(read_option oidc_request_timeout 30s)"
export HBOX_OIDC_AUTO_REDIRECT="$(read_option oidc_auto_redirect false)"
export HBOX_OIDC_VERIFY_EMAIL="$(read_option oidc_verify_email false)"

pepper_value="$(get_api_key_pepper)"
if [ "${#pepper_value}" -lt 32 ]; then
    echo "auth_api_key_pepper must be at least 32 characters long" >&2
    exit 1
fi
export HBOX_AUTH_API_KEY_PEPPER="$pepper_value"

hostname_value="$(read_option hostname '')"
if [ -n "$hostname_value" ]; then
    export HBOX_OPTIONS_HOSTNAME="$hostname_value"
fi

web_host_value="$(read_option web_host '')"
if [ -n "$web_host_value" ]; then
    export HBOX_WEB_HOST="$web_host_value"
fi

exec /app/api /data/config.yml
