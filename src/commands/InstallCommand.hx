package commands;

import claw.ClawHelpers;
import haxe.Exception;
import PackageUtils.DependencyType;
import claw.Command;

class InstallCommand implements Command {
    public var name:String = 'install';
    public var description:String = 'install a package';
    public var arguments:Array<String> = ['name'];
    public var alias:String = 'S';
    
    public function new() {}
    
    public function execute(args:Array<String>):Void {
        if (args.length == 0)
            throw "no package specified";
        
        var packageName:String = args[0];
        Utils.println('&bold&::&reset& resolving &cyan&$packageName&reset&...');
        
        var location:DependencyType = PackageUtils.resolveDependency(packageName);
        
        switch (location) {
            case PACMAN:
                Utils.println('&bold&::&reset& found in official repos, installing...');
                PacmanUtils.install([packageName]);
                
            case AUR:
                Utils.println('&bold&::&reset& found in AUR, building and installing...');
                try {
                    AURUtils.install(packageName);
                } catch (e:Exception) {
                    handleInstallError(packageName, e);
                }
                
            case UNKNOWN:
                Utils.println('&red&error:&reset& package not found in official repos or AUR');
                offerSuggestions(packageName);
        }
    }
    
    private function handleInstallError(packageName:String, error:Exception):Void {
        Utils.println('&red&error:&reset& ${error.message}');
        offerSuggestions(packageName);
    }
    
    private function offerSuggestions(packageName:String):Void {
        try {
            var suggestions:Array<String> = AURUtils.suggest(packageName);
            
            if (suggestions.length > 0) {
                Utils.print('&bold&::&reset& did you mean &cyan&${suggestions[0]}&reset&? &dim&[Y/n]&reset& ');
                var response = Sys.stdin().readLine().toLowerCase();
                
                if (response == "" || response == "y") {
                    execute([suggestions[0]]);
                } else {
                    Utils.println('&dim&operation cancelled&reset&');
                }
            }
        } catch (e:Exception) {
        }
    }
}
