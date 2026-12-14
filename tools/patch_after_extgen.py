# Run after every extgen run:
#     python tools/patch_after_extgen.py
# 1. GMDeviceInfo.yy (extgen rewrites it in patch mode): makes GMDeviceInfo.js the HTML5 proxy of the extension file,
#    so the same functions (same externalName) come from the JS file in HTML5 builds, and sets the extension's
#    options that extgen does not know about.
# 2. GMDeviceInfo_API.gml: extgen passes the extension function __GMDeviceInfo_invocation_handler to the
#    callback dispatcher as a value. GameMaker's HTML5 compiler can call an extension function but not take it as a
#    value (it compiles to an undefined variable, and the dispatcher's time source then crashes on the first
#    listen). Wrapping it in a GML function works on every target.
# 3. ExtensionCore_api.gml: a callback's handle is int64(ptr(method)), which is the same number for every method on
#    HTML5, so every callback would reach the first registered one. On HTML5 the handle comes from a counter
#    instead (the same method still gets the same handle, so the reference count keeps working). The handle a packet
#    carries is read back as a plain number there: a u64 read gives an Int64 object, which the ds_map never matches.
#    Also on HTML5: buffer_read(buffer_string) stops at the buffer's used size, which bytes written from JS never
#    raise, so every string after the first came back wrong. The return and async buffers get their full size as used size.
import json, os, re
here = os.path.dirname(os.path.abspath(__file__))
p = os.path.join(here, "..", "source", "GMDeviceInfo_gml", "extensions", "GMDeviceInfo", "GMDeviceInfo.yy")
t = open(p, encoding="utf-8").read()
d = json.loads(re.sub(r",(\s*[}\]])", r"\1", t))
f = d["files"][0]
proxies = [x for x in f["ProxyFiles"] if not x["name"].endswith(".js")]
proxies.append({"$GMProxyFile": "", "%Name": "GMDeviceInfo.js", "name": "GMDeviceInfo.js",
                "resourceType": "GMProxyFile", "resourceVersion": "2.0", "TargetMask": 5})
f["ProxyFiles"] = proxies
d["html5Props"] = False
d["description"] = "Battery, thermal state, memory warnings, safe area and device facts"
d["extensionVersion"] = "1.0.0"
open(p, "w", encoding="utf-8", newline="\n").write(json.dumps(d, indent=2) + "\n")
print("patched", p, [x["name"] + ":" + str(x["TargetMask"]) for x in proxies])

g = os.path.join(here, "..", "source", "GMDeviceInfo_gml", "scripts", "GMDeviceInfo_API", "GMDeviceInfo_API.gml")
s = open(g, encoding="utf-8").read()
old = "new __GMNativeFunctionDispatcher(__GMDeviceInfo_invocation_handler,"
new = ("new __GMNativeFunctionDispatcher(function(_buf, _size) "
       "{ return __GMDeviceInfo_invocation_handler(_buf, _size); },")
if old in s:
    s = s.replace(old, new)
    open(g, "w", encoding="utf-8", newline="").write(s)
    print("patched", g)
elif new in s:
    print("already patched", g)
else:
    raise SystemExit("dispatcher line not found in " + g)

c = os.path.join(here, "..", "source", "GMDeviceInfo_gml", "scripts", "ExtensionCore_api", "ExtensionCore_api.gml")
s = open(c, encoding="utf-8").read()
old = "    var _handle = int64(ptr(_callable));"
new = ("    var _handle = (os_browser == browser_not_a_browser) ? int64(ptr(_callable))"
       " : __ext_core_function_web_handle(_callable, _map);")
helper = """
/// @desc HTML5 only: ptr(method) is the same for every method there, so handles come from a counter.
/// The same method keeps its handle while it is registered.
/// @ignore
function __ext_core_function_web_handle(_callable, _map) {
	static __next = 0;
	var _key = ds_map_find_first(_map);
	repeat (ds_map_size(_map)) {
		var _ref = _map[? _key];
		if (_ref[0] == _callable) return _key;
		_key = ds_map_find_next(_map, _key);
	}
	__next += 1;
	return __next;
}
"""
old2 = "\t    var _handle = buffer_read(_buf, buffer_u64);"
new2 = ("\t    var _handle = buffer_read(_buf, buffer_u64);\n"
        "\t    if (os_browser != browser_not_a_browser) _handle = real(_handle);")

def patch(s, old, new, what):
    """Applies one patch; already-patched files are left as they are."""
    if new in s: return s
    if s.count(old) != 1: raise SystemExit(what + " not found in " + c)
    return s.replace(old, new)

s = patch(s, old, new, "callback handle line")
s = patch(s, old2, new2, "packet handle line")
if "function __ext_core_function_web_handle" not in s: s += helper
for b in ("__internal_ret", "__internal_async"):
    o = "\tbuffer_poke(%s, 0, buffer_u8, EXT_CORE_GM_TYPE_UNDEFINED);" % b
    s = patch(s, o, o + "\n\tif (os_browser != browser_not_a_browser) buffer_set_used_size(%s, buffer_get_size(%s));" % (b, b),
              "buffer_poke line of " + b)
open(c, "w", encoding="utf-8", newline="").write(s)
print("patched", c)
