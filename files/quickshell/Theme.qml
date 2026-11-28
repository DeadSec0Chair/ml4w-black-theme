pragma Singleton
import QtQuick
import Quickshell 
import Quickshell.Io 

QtObject { 
    id: root
    
    // Static properties
    readonly property string fontFamily: "Fira Sans Semibold"

    // true  = fixed modern-black palette below (ignores wallpaper colors)
    // false = original behaviour (colors come from ~/.config/ml4w/colors/colors.json)
    readonly property bool staticTheme: true
    
    // True while the loaded palette is a light one. Derived from the palette
    // itself rather than read from the GTK preference, so it updates atomically
    // with reloadTheme() and stays correct for any hand-written colors.json.
    readonly property bool isLight: background.hslLightness > 0.5

    // Color properties (modern black / neutral silver)
    property color background: "#121216"
    property color error: "#ff7b8a"
    property color error_container: "#5c1a24"
    property color inverse_on_surface: "#2b2b31"
    property color inverse_primary: "#5a5a66"
    property color inverse_surface: "#e2e2e8"
    property color on_background: "#e2e2e8"
    property color on_error: "#3b0a12"
    property color on_error_container: "#ffdadf"
    property color on_primary: "#121216"
    property color on_primary_container: "#ececf1"
    property color on_primary_fixed: "#121216"
    property color on_primary_fixed_variant: "#2e2e36"
    property color on_secondary: "#121216"
    property color on_secondary_container: "#d0d0da"
    property color on_secondary_fixed: "#121216"
    property color on_secondary_fixed_variant: "#2e2e36"
    property color on_surface: "#e2e2e8"
    property color on_surface_variant: "#b4b4c0"
    property color on_tertiary: "#121216"
    property color on_tertiary_container: "#d6d6e0"
    property color on_tertiary_fixed: "#121216"
    property color on_tertiary_fixed_variant: "#2e2e36"
    property color outline: "#8c8c99"
    property color outline_variant: "#2e2e36"
    property color primary: "#ececf1"
    property color primary_container: "#2e2e36"
    property color primary_fixed: "#ececf1"
    property color primary_fixed_dim: "#c8c8d2"
    property color scrim: "#000000"
    property color secondary: "#b4b4c0"
    property color secondary_container: "#2a2a31"
    property color secondary_fixed: "#d0d0da"
    property color secondary_fixed_dim: "#b4b4c0"
    property color shadow: "#000000"
    property color source_color: "#8c8c99"
    property color surface: "#121216"
    property color surface_bright: "#2c2c33"
    property color surface_container: "#1a1a1f"
    property color surface_container_high: "#232329"
    property color surface_container_highest: "#2c2c33"
    property color surface_container_low: "#17171b"
    property color surface_container_lowest: "#0d0d10"
    property color surface_dim: "#121216"
    property color surface_tint: "#ececf1"
    property color surface_variant: "#2e2e36"
    property color tertiary: "#c8c8d2"
    property color tertiary_container: "#2e2e36"
    property color tertiary_fixed: "#d6d6e0"
    property color tertiary_fixed_dim: "#c8c8d2"

    property var themeReader: Process {
        id: reader
        command: ["cat", Quickshell.env("HOME") + "/.config/ml4w/colors/colors.json"]
        
        // REQUIRED: Quickshell needs this to parse the binary stream into text
        stdout: StdioCollector {
            onStreamFinished: {
                // Static theme: never let the wallpaper colors override ours
                if (root.staticTheme)
                    return;

                // "this.text" contains the full output of the cat command
                var output = this.text.trim();
                
                if (output !== "") {
                    try {
                        var newColors = JSON.parse(output);
                        for (var key in newColors) {
                            if (root.hasOwnProperty(key) && key !== "objectName") {
                                root[key] = newColors[key];
                            }
                        }
                        console.log("Theme colors loaded successfully!");
                    } catch (e) {
                        console.log("Failed to parse theme JSON: " + e);
                    }
                }
            }
        }
    }

    function reloadTheme() {
        if (root.staticTheme)
            return;
        // Toggle false then true to guarantee Quickshell restarts the cat process
        reader.running = false;
        reader.running = true;
    }

    // Load the JSON colors automatically when Quickshell starts
    // Component.onCompleted: reloadTheme()
}
