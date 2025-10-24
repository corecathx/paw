package claw.commands;
import claw.Command;

class HelpCommand implements Command {
	public var name:String = "help";
	public var description:String = "show available commands";
	public var arguments:Array<String> = [];
	public var alias:String = "h";

	public function new() {}

	public function execute(args:Array<String>) {
		if (App.instance == null)
			throw "[INTERNAL] App instance is null.";

		Sys.println(Colors.apply('&blue&${App.instance.name}&reset& v${App.instance.version} - ${App.instance.desc}'));
		Sys.println("\nusage:");
		Sys.println('  ${App.instance.name} <command|alias> [arguments]');
		Sys.println("\ncommands:");

		for (cmd in App.instance.commands) {
			var argStr = "";
			for (i in cmd.arguments)
				argStr += '[$i] ';

			var aliasStr = cmd.alias != ""
				? '(-${cmd.alias})'
				: "";

			Sys.println('  ' + StringTools.rpad(cmd.name + " " + aliasStr + " " + argStr, ' ', 24) + cmd.description);
		}
	}
}