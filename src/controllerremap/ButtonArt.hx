package controllerremap;

import imgui.ImGui;
import imgui.Structs.ImVec2;
import imgui.Enums.ImGuiStyleVar;
import controllerremap.ui.UiChrome;

/** Supplied Xbox artwork, packed into one embedded atlas. Upload only from observe. */
class ButtonArt {
    public static var controllerMode=false;
    public static var texture(default,null):hl.I64=0;
    public static var names(default,null)=["A","B","X","Y","LB","RB","LT","RT","Dpad","LS","RS","Start","Back"];
    static var first:Array<ImVec2>;static var last:Array<ImVec2>;
    static var iconSize:ImVec2;static var origin:ImVec2;static var imagePos:ImVec2;static var measure:ImVec2;static var align:ImVec2;
    static var attempted=false;
    static var highlighted=0;static var nextHighlighted=0;
    public static function beginFrame():Void {highlighted=nextHighlighted;nextHighlighted=0;}
    public static function init():Void {
        first=[];last=[];
        for(i in 0...names.length){first.push(ImGui.vec2((i%4)/4,Std.int(i/4)/4));last.push(ImGui.vec2((i%4+1)/4,(Std.int(i/4)+1)/4));}
        iconSize=ImGui.vec2(22,22);origin=ImGui.vec2(0,0);imagePos=ImGui.vec2(0,0);measure=ImGui.vec2(0,0);align=ImGui.vec2(0.5,0.5);
    }
    public static function observe():Void {
        if(attempted)return;attempted=true;
        try {
            var raw=haxe.Resource.getBytes("controllerremap-buttons");if(raw==null)return;
            var png=new format.png.Reader(new haxe.io.BytesInput(raw)).read(),header=format.png.Tools.getHeader(png);
            if(header.width!=256||header.height!=256)return;
            var bgra=format.png.Tools.extract32(png),rgba=haxe.io.Bytes.alloc(bgra.length);
            for(i in 0...Std.int(bgra.length/4)){var p=i*4;rgba.set(p,bgra.get(p+2));rgba.set(p+1,bgra.get(p+1));rgba.set(p+2,bgra.get(p));rgba.set(p+3,bgra.get(p+3));}
            texture=ImGui.registerTexture(rgba.getData(),256,256,1024);
        }catch(_:Dynamic){}
    }
    public static function index(name:String):Int return names.indexOf(name=="D-pad"?"Dpad":(name=="L"?"LS":(name=="R"?"RS":name)));
    public static function image(index:Int,size:ImVec2):Void {
        if(texture!=(0:hl.I64)&&index>=0&&index<first.length){
            #if controllerremap_ui_fixture
            WidgetTexture.image(texture,size,first[index],last[index]);
            #else
            ImGui.image(texture,size,first[index],last[index]);
            #end
        }
        else ImGui.textUnformatted(index>=0&&index<names.length?names[index]:"?");
    }
    /** CTA rows are outside tables. Draw the image above the native button, but submit
     * the button last so focus, hover, defaults and its original ID remain native. */
    public static function button(label:String,size:ImVec2,danger:Bool=false):Bool {
        if(!controllerMode||texture==(0:hl.I64)||size.x<60||ImGui.getID_Str(label)!=highlighted)return track(plain(label,size,danger),label);
        ImGui.calcTextSize(label,true,-1,measure);
        if(measure.x+28>size.x-12)return track(plain(label,size,danger),label);
        ImGui.getCursorScreenPos(origin);
        imagePos.x=origin.x+(size.x-measure.x-28)*0.5;imagePos.y=origin.y+(size.y-iconSize.y)*0.5;
        align.x=0.5+14/(size.x-measure.x);
        var drawList=ImGui.getWindowDrawList(),result=false,failure:Dynamic=null;
        ImGui.ImDrawList_ChannelsSplit(drawList,2);
        try {
            ImGui.ImDrawList_ChannelsSetCurrent(drawList,1);
            ImGui.setCursorScreenPos(imagePos);image(0,iconSize);
            ImGui.ImDrawList_ChannelsSetCurrent(drawList,0);
            ImGui.setCursorScreenPos(origin);
            ImGui.pushStyleVar(ImGuiStyleVar.ButtonTextAlign,align);
            try result=plain(label,size,danger)catch(e:Dynamic)failure=e;
            ImGui.popStyleVar();
        }catch(e:Dynamic)failure=e;
        ImGui.ImDrawList_ChannelsMerge(drawList);
        if(failure!=null)throw failure;
        return track(result,label);
    }
    static function track(result:Bool,label:String):Bool {
        if(ImGui.isItemFocused()&&(ImGui.getItemFlags()&imgui.Enums.ImGuiItemFlags.Disabled)==0){nextHighlighted=ImGui.getItemID();ControllerLegend.focus(label);}
        return result;
    }
    static function plain(label:String,size:ImVec2,danger:Bool):Bool return danger?UiChrome.dangerButton(label,size):UiChrome.ghostButton(label,size);
}
