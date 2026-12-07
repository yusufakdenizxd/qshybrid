import QtQuick
import "../state"
import "../theme"

SearchSelectPopup {
    property string _savedTheme: Tokens.themeName

    open: ShellState.themePopupOpen
    title: "Select Theme"
    searchPlaceholder: "Search themes..."
    activeValue: _savedTheme
    items: ["gruvbox", "rosepine", "tokyonight"].map(name => ({
        label: name,
        value: name
    }))

    onOpenChanged: {
        if (open) _savedTheme = Tokens.themeName
    }
    onPreviewed: value => Tokens.themeName = value
    onPreviewEnded: Tokens.themeName = _savedTheme
    onSelected: value => {
        _savedTheme = value
        Tokens.themeName = value
    }
    onClosed: ShellState.themePopupOpen = false
}
