#!/bin/bash

# Turns Plasma's file history on or off with the keys its Recent Files settings
# page writes. kactivitymanagerd's resources database also holds the
# application menu's Favorites, so history is cleared through the daemon's own
# "forget everything" call, never by deleting the database.

scoringGroup="Plugin-org.kde.ActivityManager.Resources.Scoring"
xbelFile="$HOME/.local/share/recently-used.xbel"
xbelUserFile="$HOME/.local/share/user-places.xbel"

case "$1" in
  enable)
    # Track every activity, including those marked as private
    kwriteconfig6 --file kactivitymanagerd-pluginsrc --group "$scoringGroup" --key "off-the-record-activities" --notify --delete '' || exit $?
    # 0: remember every application; --notify applies it to the running daemon
    kwriteconfig6 --file kactivitymanagerd-pluginsrc --group "$scoringGroup" --key "what-to-remember" --notify "0" || exit $?

    kwriteconfig6 --file kdeglobals --group RecentDocuments --key UseRecent true || exit $?
    kwriteconfig6 --file kdeglobals --group RecentDocuments --key MaxEntries 50 || exit $?

    kwriteconfig6 --file kioslaverc --group "recentlyused" --key "MaxItems" "100" || exit $?
    kwriteconfig6 --file kioslaverc --group "recentlyused" --key "LocationsEnabled" "true" || exit $?
    kwriteconfig6 --file kioslaverc --group "recentlyused" --key "FilesEnabled" "true" || exit $?

    # Show the "Recent" places in the file manager
    if [[ -f "$xbelUserFile" ]]; then
      sed -i 's/<GroupState-RecentlySaved-IsHidden>true<\/GroupState-RecentlySaved-IsHidden>/<GroupState-RecentlySaved-IsHidden>false<\/GroupState-RecentlySaved-IsHidden>/' "$xbelUserFile" || exit $?
    fi
    ;;
  disable)
    # 2: remember no application
    kwriteconfig6 --file kactivitymanagerd-pluginsrc --group "$scoringGroup" --key "what-to-remember" --notify "2" || exit $?

    kwriteconfig6 --file kdeglobals --group RecentDocuments --key UseRecent false || exit $?

    kwriteconfig6 --file kioslaverc --group "recentlyused" --key "LocationsEnabled" "false" || exit $?
    kwriteconfig6 --file kioslaverc --group "recentlyused" --key "FilesEnabled" "false" || exit $?

    # Drops the recorded file events and keeps linked resources such as Favorites
    qdbus6 org.kde.ActivityManager /ActivityManager/Resources/Scoring \
      org.kde.ActivityManager.ResourcesScoring.DeleteRecentStats "" 0 everything >/dev/null || exit $?
    # The recent documents list GTK and KDE applications share
    rm -f "$xbelFile" || exit $?

    # Hide the "Recent" places in the file manager
    if [[ -f "$xbelUserFile" ]]; then
      sed -i 's/<GroupState-RecentlySaved-IsHidden>false<\/GroupState-RecentlySaved-IsHidden>/<GroupState-RecentlySaved-IsHidden>true<\/GroupState-RecentlySaved-IsHidden>/' "$xbelUserFile" || exit $?
    fi
    ;;
  *)
    exit 2
    ;;
esac
