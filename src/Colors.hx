package;

using StringTools;
class Colors {
    public static var instance:Colors = null;
    public function new() {
        instance = this;
    }
    public var reset:String = "\x1b[0m";

    public var black:String = "\x1b[30m";
    public var red:String = "\x1b[31m";
    public var green:String = "\x1b[32m";
    public var yellow:String = "\x1b[33m";
    public var blue:String = "\x1b[34m";
    public var magenta:String = "\x1b[35m";
    public var cyan:String = "\x1b[36m";
    public var white:String = "\x1b[37m";

    public var brightBlack:String = "\x1b[90m";
    public var brightRed:String = "\x1b[91m";
    public var brightGreen:String = "\x1b[92m";
    public var brightYellow:String = "\x1b[93m";
    public var brightBlue:String = "\x1b[94m";
    public var brightMagenta:String = "\x1b[95m";
    public var brightCyan:String = "\x1b[96m";
    public var brightWhite:String = "\x1b[97m";

    public var bgBlack:String = "\x1b[40m";
    public var bgRed:String = "\x1b[41m";
    public var bgGreen:String = "\x1b[42m";
    public var bgYellow:String = "\x1b[43m";
    public var bgBlue:String = "\x1b[44m";
    public var bgMagenta:String = "\x1b[45m";
    public var bgCyan:String = "\x1b[46m";
    public var bgWhite:String = "\x1b[47m";

    public var bgBrightBlack:String = "\x1b[100m";
    public var bgBrightRed:String = "\x1b[101m";
    public var bgBrightGreen:String = "\x1b[102m";
    public var bgBrightYellow:String = "\x1b[103m";
    public var bgBrightBlue:String = "\x1b[104m";
    public var bgBrightMagenta:String = "\x1b[105m";
    public var bgBrightCyan:String = "\x1b[106m";
    public var bgBrightWhite:String = "\x1b[107m";

    public var bold:String = "\x1b[1m";
    public var dim:String = "\x1b[2m";
    public var italic:String = "\x1b[3m";
    public var underline:String = "\x1b[4m";
    public var blink:String = "\x1b[5m";
    public var reverse:String = "\x1b[7m";
    public var hidden:String = "\x1b[8m";
    public var strike:String = "\x1b[9m";

    public static function apply(text:String):String {
        for (color in Reflect.fields(Colors.instance)) {
            if (color == 'apply') // this function
                continue;
            if (color == 'instance') // that variable
                continue;
            text = text.replace('&$color&', Reflect.getProperty(Colors.instance, color));
        }
        return text;
    } 
}
