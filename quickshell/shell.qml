import QtQuick
import Quickshell
import "ModulesAndBar"

ShellRoot {
    Variants {
        model: Quickshell.screens

        delegate: Component {
            Bar {}
        }
    }
}