function asdf_cleanup
    set -l uninstall_list

    for plugin in (asdf list 2>&1 | grep -v '^[[:space:]]')
        echo "🔧 Plugin: $plugin"

        set latest_version (asdf latest $plugin 2>/dev/null | string trim)
        set current_version (asdf current $plugin 2>/dev/null | awk '{print $2}' | string trim)

        set installed_versions (asdf list $plugin 2>/dev/null | sed -E 's/^[[:space:]]*\*?[[:space:]]*//g')

        # Remove plugin name if present as first line
        if test (count $installed_versions) -gt 0
            if test $installed_versions[1] = $plugin
                set installed_versions $installed_versions[2..-1]
            end
        end

        for ver in $installed_versions
            set flags ''

            if test "$ver" = "$current_version"
                set flags $flags'[current]'
            end

            if test "$ver" = "$latest_version"
                set flags $flags'[latest]'
            end

            if test "$ver" != "$current_version" -a "$ver" != "$latest_version"
                set flags $flags'[to uninstall]'
                set uninstall_list $uninstall_list $plugin:$ver
            end

            printf "   %-12s %s\n" $ver $flags
        end
        echo ""
    end

    if test (count $uninstall_list) -gt 0
        echo "📝 Versions to uninstall:"
        for item in $uninstall_list
            echo "  - $item"
        end
        
        echo ""

        # Prompt user to confirm
        read -P "Do you want to uninstall these versions? (y/n): " answer
        if test "$answer" = "y" -o "$answer" = "Y"
            echo ""
            echo "🧹 Running uninstall commands:"
            for item in $uninstall_list
                set plugin (string split ':' $item)[1]
                set ver_to_uninstall (string split ':' $item)[2]
                echo "asdf uninstall $plugin $ver_to_uninstall"
                asdf uninstall $plugin $ver_to_uninstall | sed 's/^/    /'
            end
        else
            echo "❌ Uninstall cancelled."
        end
    else
        echo "✅ No versions to uninstall."
    end
end
