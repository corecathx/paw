package commands;

import claw.Command;

class RemoveCommand implements Command {
    public var name = "remove";
    public var description = "remove packages";
    public var arguments = ["packages..."];
    public var alias = "R";

    public function new() {}
    public function execute(args:Array<String>):Void {
        if (args.length == 0)
            throw "no package provided";
        Sys.println('removing ${args.join(", ")}...');
    }
}