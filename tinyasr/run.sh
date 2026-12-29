#!/usr/bin/with-contenv bashio
# Fetches the chosen model if it is not there yet, then runs the server with the app's options.

option() {
    jq -r ".$1 // empty" /data/options.json
}

# The model's git blob id at the TinyASR commit this image was built from: a new version of a model has a new id.
model=$(option model)
id=$(awk -v f="models/$model.tzf.gz" '$4 == f { print $3 }' /usr/share/tinyasr/models)
[ -n "$id" ] || bashio::exit.nok "Unknown model: $model"
dir=/data/models/$model
file=$dir/$id.tzf

if [ ! -f "$file" ]; then
    bashio::log.info "Downloading the model $model (30 to 40 MB)"
    mkdir -p "$dir"
    curl -fsSL --retry 5 --retry-all-errors --connect-timeout 20 -o "$dir/download" \
        "https://raw.githubusercontent.com/dkaraush/tinyasr/$(cat /usr/share/tinyasr/rev)/models/$model.tzf.gz" ||
        bashio::exit.nok "The download failed. The first start with a model needs internet access."
    # git's blob id is the SHA-1 of this header and the content
    got=$({ printf 'blob %d\0' "$(stat -c %s "$dir/download")"; cat "$dir/download"; } | sha1sum | cut -d' ' -f1)
    [ "$got" = "$id" ] || bashio::exit.nok "The downloaded model is damaged. Restart the app to try again."
    gunzip -c "$dir/download" > "$dir/unpacked"
    mv "$dir/unpacked" "$file"
    # the download, and this model's older versions
    find "$dir" -type f ! -name "$id.tzf" -delete
fi

args=(--model "$file" --vad /usr/share/tinyasr/silero_vad.onnx --threads "$(option threads)" --beam "$(option beam)")
language=$(option language)
# short names for languages the models only have under longer codes
case $language in
    no) language=no-Bokmål ;;
    nn) language=no-Nynorsk ;;
    zh) language=zh-Hans ;;
    uz) language=uz-Latn ;;
    ku) language=ku-Kurmanji ;;
esac
[ -z "$language" ] || args+=(--language "$language")
[ -z "$(option debug)" ] || args+=(--debug)
jq -r '.phrases[]?' /data/options.json > /tmp/phrases
args+=(--phrases /tmp/phrases)

# once the server answers, offer it to Home Assistant's Wyoming integration
(
    until (exec 3<> /dev/tcp/127.0.0.1/10300) 2> /dev/null; do sleep 1; done
    if bashio::discovery wyoming "$(bashio::var.json uri "tcp://$(hostname):10300")" > /dev/null; then
        bashio::log.info "Offered to Home Assistant as a Wyoming service"
    else
        bashio::log.warning "Home Assistant was not told about this service; add it by hand under Wyoming Protocol"
    fi
) &

exec wyoming-tinyasr "${args[@]}"
