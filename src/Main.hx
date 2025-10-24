package;

import claw.App;
import commands.*;

class Main {
    static function main():Void {
        new Colors();
        var claw:App = new App();
        claw.name = 'paw';
        claw.desc = 'a pacman and aur wrapper written in haxe';
        claw.version = '0.1';
        claw.addCommand(new SearchCommand());
        claw.addCommand(new InstallCommand());
        claw.run();
    }
}
