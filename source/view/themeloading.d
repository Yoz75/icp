module view.themeloading;

import applogger;
import std.file : exists, getcwd;
import std.path : buildPath;
import dlangui;
 
private enum resourcesDirectory = "Resources";
private enum themesDirectory = "Themes";

// dlangui needs this slash, otherwise it doesn't work lol
public string getThemesDirectory() => buildPath(getcwd(), resourcesDirectory, themesDirectory) ~ "/";

public void loadDefaultTheme()
{
    enum defaultThemeName = "theme_neo_dark";
    enum theRealDefaultThemeWithIsBuiltIntoDlangui = "theme_default";
    if(existsTheme(defaultThemeName))
    {
        loadThemeByName(defaultThemeName); 
        return;
    } 

    globalAppLogger.log("Default Neo Dartk theme not found, fallback to default theme!");
    loadThemeByName(theRealDefaultThemeWithIsBuiltIntoDlangui);
}

public void loadThemeByName(string themeName)
{
    Platform.instance.uiTheme = themeName;        
}
/// Does theme with this id exist?
/// Params:
///   themeId = the id of this theme (.xml file name without extension)
/// Returns: true if exists, false otherwise
public bool existsTheme(string themeId)
{
    immutable path = buildPath(getcwd(), resourcesDirectory, themesDirectory, themeId ~ ".xml");
    if(!path.exists)
    {
        return false;
    }
    return true;
}