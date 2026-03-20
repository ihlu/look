#!/bin/bash

workspaces=$(i3-msg -t get_workspaces | jq -c 'sort_by(.num) | .[] | select(.focused==false) | {num: .num}')

result=""

while read -r ws; do
    num=$(echo "$ws" | jq -r '.num')
    focused=$(echo "$ws" | jq -r '.focused')

    if [ "$focused" = "true" ]; then
        item="$num"
    else
        apps=$(i3-msg -t get_tree | jq -r "
            .. | select(objects | .type? == \"workspace\" and .num == $num) | 
            .. | select(objects | .window?) | .window_properties.instance" | sort -u | tr '\n' ' ' | sed 's/ $//')
        
        [ -n "$apps" ] && item="$num - ($apps)" || item="$num"
    fi
    
    if [ -z "$result" ]; then
        result="$item"
    else
        result="$result, $item"
    fi

done <<< "$workspaces"

echo "$result"
