package claw;

class ClawHelpers {
	public static function prompt(question:String, accepts:Array<String>, defaultIndex:Int = 0):String {
		var lastAnswer:String = '';

		while (!accepts.contains(lastAnswer)) {
			var displayOptions = [];
			for (i in 0...accepts.length) {
				if (i == defaultIndex)
					displayOptions.push('&bold&${accepts[i].toUpperCase()}&reset&');
				else
					displayOptions.push(accepts[i]);
			}

			Utils.print('$question [${displayOptions.join("/")}]: ');
			var answer:String = Sys.stdin().readLine();

			if (answer == "" && defaultIndex >= 0 && defaultIndex < accepts.length)
				lastAnswer = accepts[defaultIndex].toLowerCase();
			else
				lastAnswer = answer.toLowerCase();
		}

		return lastAnswer;
	}
}