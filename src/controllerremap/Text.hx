package controllerremap;

/** Retained UTF-8, NUL-terminated native ImGui input buffer. Create it from main(), never as a static initializer. */
class Text {
    public var bytes(default,null):hl.Bytes;
    public var size(default,null):Int;
    public function new(size:Int,value:String="") {this.size=size;bytes=new hl.Bytes(size);set(value);}
    public function set(value:String):Void {
        controllerremap.ui.ByteUtil.clearBytes(bytes,size);
        controllerremap.ui.ByteUtil.fillBuf(bytes,size,value);
    }
    public function get():String return controllerremap.ui.ByteUtil.readString(bytes,size);
    public static function readClipboard():String {
        var raw=imgui.ImGui.getClipboardText();if(raw==null)return "";
        var n=0;while(n<=Profile.MAX_BYTES&&raw.getUI8(n)!=0)n++;
        if(n>Profile.MAX_BYTES)return "";
        return raw.toBytes(n).getString(0,n);
    }
}
