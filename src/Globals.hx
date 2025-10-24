package;

class Globals {
    public static var userHomeDir:String = Sys.getEnv('HOME');
    public static var cacheFolder:String = '$userHomeDir/.cache/paw';
}