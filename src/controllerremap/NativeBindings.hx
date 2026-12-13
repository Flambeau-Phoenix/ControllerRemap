package controllerremap;

import controllerremap.Remap.Pad;

typedef NativeBind={code:Null<Int>,modifier:Null<Int>,mode:Null<Int>,padCode:Dynamic};

/** Observe-only bridge. Pad bindings live in defaults; userBinds overrides slot zero only.
 * Keep native keyboard entries and the user's map intact. Restore original arrays by identity.
 */
class NativeBindings {
    /** Observe-only metadata. The pure planner never reads live engine records. */
    public static function observeFamilies(ids:Array<String>):Void {
        try {
            var input=HlxRuntime.resolveStaticField(HlxRuntime.resolveType("Data"),"input");
            if(input==null)return;
            var raw=HlxRuntime.resolveField(input,"byId");if(raw==null)return;
            var table:hlx.std.haxe.ds.StringMap=cast raw;
            for(id in ids){
                var row=table.get(id);if(row==null)continue;
                var f:Dynamic=HlxRuntime.resolveField(row,"flags"),g:Dynamic=HlxRuntime.resolveField(row,"group");
                if(Std.isOfType(f,Int)&&Std.isOfType(g,Int))InputFamilies.record(id,f,g);
            }
        }catch(_:Dynamic){}
    }
    // Pick a single source for a whole session. Never change sources after an
    // override write, as that could hide a failed read-back.
    public static var direct:Bool = false;
    public static var catalogIds(default,null):Bool = false;
    static function arrayBase(value:Dynamic):hl.types.ArrayBase {
        if(value==null)return null;
        if(Std.isOfType(value,hl.types.ArrayDyn)){
            var wrapper:hl.types.ArrayDyn=cast value;
            return @:privateAccess wrapper.array;
        }
        return cast value;
    }

    public static function entries(id:String):Array<Dynamic> {
        var list:hl.types.ArrayBase = direct ? arrayBase(lib.Input.defaultBinds.get(id)) : lib.Input.getBindings(id);
        if(list==null || list.length<0 || list.length>32)throw "Unreadable bindings for "+id;
        var out:Array<Dynamic>=[];
        for(i in 0...list.length) out.push(list.getDyn(i));
        if(direct){
            // v7 bytecode copies defaults, then replaces only index zero when a user array exists.
            var users=lib.Input.userBinds;
            var user:hl.types.ArrayBase=users==null?null:arrayBase(users.get(id));
            if(user!=null)out[0]=user.length==0?null:user.getDyn(0);
        }
        return out;
    }

    public static inline function field(raw:Dynamic,key:String):Dynamic {
        return HlxRuntime.resolveField(raw,key);
    }

    public static function actionIds():Array<String> {
        catalogIds=false;
        var defaults=lib.Input.defaultBinds;
        if(defaults==null||lib.Input.userBinds==null)return [];
        var ids:Array<String>=[];
        var seen=new Map<String,Bool>();
        function add(raw:String):Void {
            var id=controllerremap.ui.ByteUtil.materialize(raw);
            if(id!=""&&!seen.exists(id)&&defaults.get(id)!=null){seen.set(id,true);ids.push(id);}
        }
        var reason="";
        try {
            var it=defaults.keys();
            var count=0;
            while(it!=null&&it.hasNext()){
                if(++count>1024)throw "Native key count exceeded limit";
                add(it.next());
            }
        }catch(e:Dynamic){ids=[];seen=new Map();reason=Std.string(e);}
        if(ids.length==0){
            catalogIds=true;
            // A native iterator can be unavailable across the HLX boundary.
            // Only use catalog IDs that have actual live default arrays.
            var data=HlxRuntime.resolveStaticField(HlxRuntime.resolveType("Data"),"input");
            var all:hl.types.ArrayBase=data==null?null:arrayBase(field(data,"all"));
            if(all!=null && all.length>0 && all.length<=1024)
                for(i in 0...all.length){var row=all.getDyn(i);if(row!=null)add(cast field(row,"id"));}
            if(ids.length==0 && reason!="")throw "Action list: "+reason;
        }
        ids.sort(function(a,b)return a<b?-1:(a>b?1:0));
        return ids;
    }

    var defaults:hlx.std.haxe.ds.StringMap;
    var session:OverrideSession<Dynamic>;
    var oldModes:hlx.std.haxe.ds.IntMap;
    var ownModes:hlx.std.haxe.ds.IntMap;
    var enumValues:Map<String,Dynamic>=new Map();
    public var count(get,never):Int;
    function get_count():Int return session==null?0:session.count;
    public function new(){
        defaults=lib.Input.defaultBinds;
        session=new OverrideSession(function(id)return defaults.get(id),function(id,value)defaults.set(id,value));
    }
    public function current():Bool return defaults==lib.Input.defaultBinds&&(ownModes==null||lib.Input.bindingsPerMode==ownModes);
    function value(name:String):Dynamic {
        if(!enumValues.exists(name)){
            var v=HlxRuntime.resolveStaticField(HlxRuntime.resolveType("gamepad.PadInputCode"),name);
            if(v==null)throw "Cannot resolve controller button "+name;
            enumValues.set(name,v);
        }
        return enumValues.get(name);
    }
    public function restore():Void {
        session.restore();
        if(ownModes!=null&&lib.Input.bindingsPerMode==ownModes)lib.Input.bindingsPerMode=oldModes;
        ownModes=null;oldModes=null;
    }
    public function apply(actions:Map<String,Array<Pad>>,ids:Array<String>):Void {
        restore();
        var any=false;for(_ in actions.keys()){any=true;break;}
        if(!any)return;
        try {
            for(id in actions.keys()){
                var raw=defaults.get(id);
                if(raw==null)throw "No native defaults for "+id;
                var next:Array<NativeBind>=[];
                for(b in entries(id)){
                    if(b!=null&&field(b,"padCode")==null&&field(b,"code")!=null)next.push(cast b);
                }
                // The user's keyboard rebind always replaces index 0. Give it a
                // keyboard slot even for formerly pad-only actions.
                if(next.length==0)next.push({code:null,modifier:null,mode:null,padCode:null});
                for(p in actions.get(id))next.push({code:null,modifier:p.mod<0?null:p.mod,mode:p.mode<0?null:p.mode,padCode:value(p.pad)});
                var keyboard=Remap.keyboardSignature(id);
                session.write(id,next);
                var actual=Remap.readPads(id,true);
                if(!Remap.samePads(actual,actions.get(id)))throw "Controller read-back failed for "+id+": "+Remap.text(actual);
                if(Remap.keyboardSignature(id)!=keyboard)throw "Keyboard read-back changed for "+id;
            }
            rebuildModes(ids);
        }catch(e:Dynamic){
            try restore()catch(r:Dynamic)throw Std.string(e)+"; "+Std.string(r);
            throw e;
        }
    }
    function rebuildModes(ids:Array<String>):Void {
        // Mode blocking caches the binding objects, so it must follow replacements.
        var groups:Map<Int,Array<NativeBind>>=new Map();
        for(id in ids){
            for(b in entries(id)){
                if(b==null)continue;
                var mode:Dynamic=field(b,"mode");
                if(mode==null)continue;
                if(!Std.isOfType(mode,Int))throw "Invalid native input mode";
                if(!groups.exists(mode))groups.set(mode,[]);
                groups.get(mode).push(cast b);
            }
        }
        var source=lib.Input.bindingsPerMode;
        if(source==null)throw "Native input mode cache is unavailable";
        var cache=source.copy();
        if(cache==null||cache==source)throw "Cannot copy native input mode cache";
        cache.clear();
        for(mode in groups.keys())cache.set(mode,groups.get(mode));
        oldModes=source;ownModes=cache;
        lib.Input.bindingsPerMode=cache;
        if(lib.Input.bindingsPerMode!=cache)throw "Native input mode cache refused replacement";
    }
}
