package;

import haxe.Exception;
import sys.io.Process;

typedef PacmanSearchResult = {
    name:String,
    version:String,
    description:String
}

class PacmanUtils {
    public static function search(query:String):Array<PacmanSearchResult> {
        var results:Array<PacmanSearchResult> = [];
        
        try {
            var proc:Process = new Process("pacman", ['-Ss', query]);
            var output:String = proc.stdout.readAll().toString();
            proc.close();
            
            var lines:Array<String> = output.split("\n");
            var i:Int = 0;
            
            while (i < lines.length) {
                var line:String = lines[i];
                if (line.length > 0 && line.charAt(0) != ' ') {
                    var parts:Array<String> = line.split(" ");
                    if (parts.length >= 2) {
                        var namePart:String = parts[0].split("/")[1];
                        var version:String = parts[1];
                        var desc:String = i + 1 < lines.length ? StringTools.trim(lines[i + 1]) : "";
                        
                        results.push({
                            name: namePart,
                            version: version,
                            description: desc
                        });
                    }
                }
                i++;
            }
        } catch (e:Exception) {
        }
        
        return results;
    }
    
    public static function isPackageAvailable(pkgName:String):Bool {
        try {
            var proc:Process = new Process("pacman", ['-Ss', '^${pkgName}$']);
            var output:String = proc.stdout.readAll().toString();
            var exitCode:Int = proc.exitCode();
            proc.close();
            
            return exitCode == 0 && output.length > 0;
        } catch (e:Exception) {
            return false;
        }
    }
    
    public static function install(packages:Array<String>):Bool {
        if (packages.length == 0) return true;
        
        try {
            var proc = new Process("sudo", ["pacman", "-S", "--needed", "--noconfirm"].concat(packages));
            
            try {
                while (true) {
                    Sys.println(proc.stdout.readLine());
                }
            } catch (e:Exception) {
            }
            
            var exitCode = proc.exitCode();
            proc.close();
            
            return exitCode == 0;
        } catch (e:Exception) {
            return false;
        }
    }
}