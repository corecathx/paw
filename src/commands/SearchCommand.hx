package commands;

import claw.ClawHelpers;
import PackageUtils.SearchResult;
import PackageUtils.DependencyType;
import claw.Command;

class SearchCommand implements Command {
    public var name:String = 'search';
    public var description:String = 'search a package';
    public var arguments:Array<String> = ['name'];
    public var alias:String = 's';
    
    public function new() {}
    
    public function execute(args:Array<String>):Void {
        if (args.length == 0)
            throw "no package specified";
        
        var query:String = args[0].toLowerCase();
        Utils.println('&bold&::&reset& searching for &cyan&${args[0]}&reset&...');
        
        var search:Array<SearchResult> = PackageUtils.search(args[0]);
        
        if (search.length == 0) {
            Utils.println('&yellow&no packages found&reset&');
            return;
        }
        
        var pacmanResults:Array<SearchResult> = [];
        var aurResults:Array<SearchResult> = [];
        
        for (pkg in search) {
            if (pkg.source == DependencyType.PACMAN) {
                pacmanResults.push(pkg);
            } else {
                aurResults.push(pkg);
            }
        }
        
        pacmanResults.sort((a:SearchResult, b:SearchResult) -> {
            return a.name < b.name ? -1 : 1;
        });
        
        aurResults.sort((a:SearchResult, b:SearchResult) -> {
            var aPop:Float = a.popularity != null ? Std.parseFloat(a.popularity) : 0;
            var bPop:Float = b.popularity != null ? Std.parseFloat(b.popularity) : 0;
            
            if (aPop > bPop) return -1;
            if (bPop > aPop) return 1;
            return 0;
        });
        
        search = pacmanResults.concat(aurResults);
        
        Utils.println('&dim&found ${search.length} package${search.length > 1 ? "s" : ""}&reset&');
        
        var i:Int = search.length - 1;
        while (i >= 0) {
            var pkg:SearchResult = search[i];
            var numStr:String = StringTools.lpad('${i + 1}', '0', 2);
            var desc:String = pkg.description != null && pkg.description != "" ? pkg.description : "no description";
            var source:String = pkg.source == DependencyType.PACMAN ? "&green&pacman&reset&" : "&magenta&aur&reset&";
            
            if (desc.length > 70)
                desc = desc.substr(0, 67) + "...";
            
            Utils.println('&bold&[$numStr]&reset& $source &cyan&${pkg.name}&reset& &dim&${pkg.version}&reset& - $desc');
            i--;
        }
        
        var choice:Int = promptInt("select package to install", 1, search.length);
        if (choice > 0) {
            var selectedPkg:SearchResult = search[choice - 1];
            Utils.println('&bold&::&reset& selected &cyan&${selectedPkg.name}&reset& from ${selectedPkg.source == DependencyType.PACMAN ? "pacman" : "aur"}');
            
            if (selectedPkg.source == DependencyType.PACMAN) {
                Utils.println('&bold&::&reset& installing from official repos...');
                PacmanUtils.install([selectedPkg.name]);
            } else {
                AURUtils.install(selectedPkg.name);
            }
        }
    }
    
    public static function promptInt(question:String, low:Int, max:Int):Int {
        var lastAnswer:Int = -1;
        
        while (lastAnswer < low || lastAnswer > max) {
            Utils.print('&bold&::&reset& $question &dim&[$low-$max, 0 to cancel]&reset&: ');
            var input:String = Sys.stdin().readLine();
            lastAnswer = Std.parseInt(input);
            
            if (lastAnswer == 0) {
                Utils.println('&dim&cancelled&reset&');
                return 0;
            }
            
            if (lastAnswer < low || lastAnswer > max) {
                Utils.println('&red&error:&reset& please enter a number between $low and $max');
            }
        }
        
        return lastAnswer;
    }
}