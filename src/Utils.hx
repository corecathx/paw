package;

class Utils {
    public static function println(text:String) {
        Sys.println(Colors.apply(text));
    }
    public static function print(text:String) {
        Sys.print(Colors.apply(text));
    }
}