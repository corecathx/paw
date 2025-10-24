package;

import haxe.Exception;

enum abstract DependencyType(Int) from Int to Int {
    var PACMAN = 1;
    var AUR = 2;
    var UNKNOWN = 3;
}

typedef SearchResult = {
    name:String,
    version:String,
    description:String,
    source:DependencyType,
    ?popularity:String
}

class PackageUtils {
    public static function search(query:String):Array<SearchResult> {
        var results:Array<SearchResult> = [];
        
        // we use pacman to look up packages in the official repo
        try {
            var pacmanResults = PacmanUtils.search(query);
            for (pkg in pacmanResults) {
                results.push({
                    name: pkg.name,
                    version: pkg.version,
                    description: pkg.description,
                    source: PACMAN
                });
            }
        } catch (e:Exception) {
        }
        
        // aur
        try {
            var aurResults:AURUtils.AURSearchResult = AURUtils.search(query);
            for (pkg in aurResults.results) {
                results.push({
                    name: pkg.name,
                    version: pkg.version,
                    description: pkg.description != null ? pkg.description : "",
                    source: AUR,
                    popularity: pkg.popularity
                });
            }
        } catch (e:Exception) {
        }
        
        return results;
    }
    
    public static function resolveDependency(depName:String):DependencyType {
        var cleanName:String = depName.split(">=")[0].split("<=")[0].split("=")[0].split(">")[0].split("<")[0];
        
        if (PacmanUtils.isPackageAvailable(cleanName))
            return PACMAN;
        
        if (AURUtils.isInAUR(cleanName))
            return AUR;
        
        return UNKNOWN;
    }
}