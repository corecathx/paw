package;

import PackageUtils.DependencyType;
import sys.FileSystem;
import haxe.Exception;
import sys.io.Process;
import haxe.Json;
import haxe.Http;

typedef AURSearchResult = {
    resultCount:Int,
    results:Array<AURPackage>,
    type:String,
    version:String
}

typedef AURPackage = {
    id:Int,
    name:String,
    description:String,
    packageBaseID:Int,
    packageBase:String,
    maintainer:String,
    numVotes:Int,
    popularity:String,
    firstSubmitted:Int,
    lastModified:Int,
    outOfDate:String,
    version:String,
    urlPath:String,
    url:String,
    ?details:AURPackageDetails
}

typedef AURPackageDetails = {
    license:Array<String>,
    depends:Array<String>,
    makeDepends:Array<String>,
    optDepends:Array<String>,
    checkDepends:Array<String>,
    provides:Array<String>,
    conflicts:Array<String>,
    replaces:Array<String>,
    groups:Array<String>,
    keywords:Array<String>,
    coMaintainers:Array<String>,
}

class AURUtils {
    public static final aurUrl:String = 'https://aur.archlinux.org';
    public static final aurRPCVersion:String = "v5";
    public static final aurRPCUrl:String = 'https://aur.archlinux.org/rpc/$aurRPCVersion';
    
    private static var installedPackages:Array<String> = [];
    private static var installQueue:Array<String> = [];

    public static function search(name:String):AURSearchResult {
        var result:AURSearchResult = null;
        var http:Http = new Http('$aurRPCUrl/search/$name');
        
        http.onData = (data:String) -> {
            var rawData:Dynamic = Json.parse(data);
            var resultsArray:Array<Dynamic> = rawData.results;
            result = {
                resultCount: rawData.resultCount,
                results: [ for (pkg in resultsArray) parseResponse(pkg)],
                type: rawData.type,
                version: rawData.version
            };
        }
        http.request();
        return result;
    }

    public static function install(name:String, depth:Int = 0) {
        if (installedPackages.contains(name)) {
            Utils.println('&dim&  $name already processed, skipping&reset&');
            return;
        }
        
        if (installQueue.contains(name)) {
            Utils.println('&yellow&warning: circular dependency detected for $name&reset&');
            return;
        }
        
        var indent:String = StringTools.rpad("", " ", depth * 2);
        
        var result:AURSearchResult = null;
        var http:Http = new Http('$aurRPCUrl/info/$name');
        
        http.onData = (data:String) -> {
            var rawData:Dynamic = Json.parse(data);
            var resultsArray:Array<Dynamic> = rawData.results;
            result = {
                resultCount: rawData.resultCount,
                results: [ for (pkg in resultsArray) parseResponse(pkg)],
                type: rawData.type,
                version: rawData.version
            };
        }
        http.request();

        if (result.results.length == 0)
            throw "package not found: " + name;

        var gitProc:Process;
        try {
            gitProc = new Process("git", ['--version']);
            gitProc.close();
        } catch (e:Exception) {
            throw "git not found - please install git first";
        }

        Utils.println('$indent&bold&::&reset& fetching &cyan&$name&reset& PKGBUILD...');

        var cacheDir:String = '${Globals.cacheFolder}/$name';
        
        if (FileSystem.exists(cacheDir)) {
            Utils.println('$indent&dim&  cache exists, updating...&reset&');
            var pullProc = new Process("git", ['-C', cacheDir, 'pull']);
            pullProc.exitCode();
            pullProc.close();
        } else {
            gitProc = new Process("git", ['clone', '$aurUrl/$name.git', cacheDir]);
            var exitCode = gitProc.exitCode();
            gitProc.close();
            
            if (exitCode != 0 || !FileSystem.exists(cacheDir))
                throw "failed to fetch PKGBUILD for $name";
        }

        var pkg = result.results[0];
        
        installQueue.push(name);
        
        Utils.println('$indent&bold&::&reset& resolving dependencies for &cyan&$name&reset&...');
        resolveDependencies(pkg, depth);
        
        installQueue.remove(name);
        
        Utils.println('$indent&bold&::&reset& building &cyan&$name&reset&...');
        
        var currentDir = Sys.getCwd();
        Sys.setCwd(cacheDir);
        
        var makepkgProc = new Process("makepkg", ['-si', '--noconfirm']);
        
        try {
            while (true) {
                var line = makepkgProc.stdout.readLine();
                Sys.println('$indent  ' + line);
            }
        } catch (e:Exception) {
        }
        
        var exitCode = makepkgProc.exitCode();
        makepkgProc.close();
        
        Sys.setCwd(currentDir);
        
        if (exitCode != 0) {
            throw 'failed to build package: $name';
        }
        
        installedPackages.push(name);
        Utils.println('$indent&bold&::&reset& &green&successfully installed $name&reset&');
    }

    public static function process(pkg:AURPackage, depth:Int = 0) {
        Utils.println('&bold&::&reset& resolving dependencies...');
        resolveDependencies(pkg, depth);
    }

    public static function resolveDependencies(pkg:AURPackage, depth:Int = 0):Void {
        var pacmanDeps:Array<String> = [];
        var aurDeps:Array<String> = [];
        
        var allDeps:Array<String> = [];
        if (pkg.details.depends != null)
            allDeps = allDeps.concat(pkg.details.depends);
        if (pkg.details.makeDepends != null)
            allDeps = allDeps.concat(pkg.details.makeDepends);
        
        if (allDeps.length == 0) {
            Utils.println('  &dim&no dependencies found&reset&');
            return;
        }
        
        var indent:String = StringTools.rpad("", " ", depth * 2);
        
        for (dep in allDeps) {
            var cleanDep = cleanDependencyName(dep);
            
            var location:DependencyType = PackageUtils.resolveDependency(cleanDep);
            
            switch (location) {
                case PACMAN:
                    pacmanDeps.push(cleanDep);
                case AUR: 
                    aurDeps.push(cleanDep);
                default:
                    Utils.println('$indent&yellow&warning: dependency not found: $dep&reset&');
            }
        }
        
        if (pacmanDeps.length > 0) {
            Utils.println('$indent&bold&::&reset& installing ${pacmanDeps.length} dependencies from official repos...');
            var success = PacmanUtils.install(pacmanDeps);
            if (!success) {
                Utils.println('$indent&yellow&warning: some pacman dependencies failed to install&reset&');
            }
        }
        
        if (aurDeps.length > 0)
            Utils.println('$indent&bold&::&reset& installing ${aurDeps.length} AUR dependencies...');
        
        for (aurDep in aurDeps) {
            try {
                install(aurDep, depth + 1);
            } catch (e:Exception) {
                Utils.println('$indent&red&error installing $aurDep: ${e.message}&reset&');
                throw 'dependency installation failed: $aurDep';
            }
        }
    }
    
    private static function cleanDependencyName(dep:String):String {
        var cleanName = dep.split(">=")[0]
                          .split("<=")[0]
                          .split("=")[0]
                          .split(">")[0]
                          .split("<")[0];
        return StringTools.trim(cleanName);
    }

    public static function isInAUR(pkgName:String):Bool {
        try {
            var http:Http = new Http('$aurRPCUrl/info/$pkgName');
            var found:Bool = false;
            
            http.onData = (data:String) -> {
                var result:Dynamic = Json.parse(data);
                found = result.resultcount > 0;
            }
            
            http.request();
            return found;
        } catch (e:Exception) {
            return false;
        }
    }

    public static function suggest(name:String):Array<String> {
        var result:Array<String> = null;
        var http:Http = new Http('$aurRPCUrl/suggest/$name');
        
        http.onData = (data:String) -> {
            result = Json.parse(data);
        }
        http.request();
        return result;
    }

    public static function parseResponse(res):AURPackage {
        return {
            id: res.ID,
            name: res.Name,
            description: res.Description,
            packageBaseID: res.PackageBaseID,
            packageBase: res.PackageBase,
            maintainer: res.Maintainer,
            numVotes: res.NumVotes,
            popularity: res.Popularity,
            firstSubmitted: res.FirstSubmitted,
            lastModified: res.LastSubmitted,
            outOfDate: res.OutOfDate,
            version: res.Version,
            urlPath: res.UrlPath,
            url: res.URL,
            details: {
                license: res.License,
                depends: res.Depends,
                makeDepends: res.MakeDepends,
                optDepends: res.OptDepends,
                checkDepends: res.CheckDepends,
                provides: res.Provides,
                conflicts: res.Conflicts,
                replaces: res.Replaces,
                groups: res.Groups,
                keywords: res.Keywords,
                coMaintainers: res.CoMaintainers,
            }
        }
    }
}