function asdf_update_all
    asdf list 2>&1 | \
    awk '{ gsub(/\x1B\[[0-9;]*[a-zA-Z]/, ""); sub(/^[ \t]*/, ""); if ($0 ~ /^[A-Za-z]/) print }' | \
    grep '^[a-z]' | \
    while read -l plugin
        set latest_version (asdf latest $plugin 2>/dev/null)
        echo ""
        if test -n "$latest_version"
            echo "🚀 Installing $plugin version $latest_version"
            asdf install $plugin $latest_version | sed 's/^/    /'
            echo "🎯 Setting $plugin version $latest_version as global"
            asdf global $plugin $latest_version | sed 's/^/    /'
        else
            echo "⚠️ No latest version found for $plugin, skipping."
        end
    end
    echo ""
end
