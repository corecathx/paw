package claw;

import haxe.Exception;
import claw.commands.HelpCommand;
import Lambda;

using StringTools;

/**
 * Main entry class for Claw apps.
 */
class App {
	/**
	 * Current active Claw app.
	 */
	public static var instance:App = null;
	/**
	 * Your app's name.
	 */
	public var name:String = "";

	/**
	 * Your app's description.
	 */
	public var desc:String = "";

	/**
	 * Your app's version.
	 */
	public var version = "0.1";

	/**
	 * Lists of available commands in this Claw app.
	 * By default, Claw creates the `help` command for you.
	 */
	public var commands:Array<Command> = [];

	/**
	 * Initialize a new Claw application.
	 */
	public function new() {
		instance = this;
		commands = [
			new HelpCommand()
		];
	}

	public function run() {
		var args = Sys.args();
		if (args.length == 0) {
			Sys.println('${name}: no command provided. see "${name} help".');
			return;
		}

		var first = args[0];
		var cmdArgs = args.slice(1);
		var cmd:Command = null;

		if (StringTools.startsWith(first, "-") && !StringTools.startsWith(first, "--")) {
			var flags = first.substr(1).split("");
			for (flag in flags) {
				cmd = Lambda.find(commands, c -> c.alias == flag);
				if (cmd != null) {
					try {
						cmd.execute(cmdArgs);
					} catch (e:Exception) {
						Utils.println('&bold&&red&error&reset&: ' + e.message);
						Sys.exit(1);
					}
				} else {
					Sys.println('${name}: unknown flag "-$flag". see "${name} help".');
					return;
				}
			}
			return;
		}

		for (c in commands) {
			var hasAlias = c.alias != null && c.alias != "";
			if (
				first == c.name ||
				(hasAlias && first == '-' + c.alias) ||
				first == '--' + c.name
			) {
				cmd = c;
				break;
			}
		}

		if (cmd != null) {
			try {
				cmd.execute(cmdArgs);
			} catch (e:Exception) {
				Utils.println('&bold&&red&error&reset&: ' + e.message);
				Sys.exit(1);
			}
		} else {
			Sys.println('${name}: unknown command or flag "${first}". see "${name} help".');
		}
	}

	/**
	 * Create a new command.
	 * @param command Your command class.
	 */
	public function addCommand(command:Command) {
		commands.push(command);
	}
}
