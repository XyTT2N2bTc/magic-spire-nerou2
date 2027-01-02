extends RefCounted
const DisplayNumbers=preload("res://data/display_numbers.gd")

# Presentation only. Never receives Game, state, display facts, or RNG.
signal locale_changed(locale: String)
const DEFAULT_LOCALE="zh_CN"
const LOCALES=["zh_CN","en_US","ja_JP"]
const DIRECTORY="res://assets/localization"
const DISPLAY_ERROR="文字加载失败。"
const MAX_BYTES=4*1024*1024
const MAX_DISPLAY_ENTRIES=512
const MAX_DISPLAY_CHARACTERS=65536
# Finished words inside a source text stand between these two private-use characters (`keep`); `display`
# copies them and translates only the rest, so they never reach a control. U+F0001 is the energy icon.
const KEEP_OPEN="\U0F0002"
const KEEP_CLOSE="\U0F0003"
# What a control shows, recorded beside each translated property as [source, shown text]; the source is
# "" when finished words went into it. Translated words can be sources of the pack again (口部 is the
# Japanese of 嘴部 and a source itself), so a text cannot tell whether it was translated: this record does.
# A text without a record is a source the walk has not met yet, or one its pack leaves as it is.
const SHOWN={&"text":&"shown_text",&"placeholder_text":&"shown_placeholder_text",&"tooltip_text":&"shown_tooltip_text"}
const SHOWN_ITEMS=&"shown_items"
# Catalog words that name one argument of a log sentence. They translate that argument as a whole and
# never replace the same word inside a longer text.
const WHOLE_ONLY=["中级假阳具口球","肩部拘束","再加一件","口部固定带","原定装备","准备就绪","收束","狂躁","仪式"]
const UNSHOWN=["",null]
var _display_cache: Dictionary={}
var _display_cache_characters=0
var locale=DEFAULT_LOCALE
var _source: Dictionary={}
var _translations: Dictionary={}
var _legacy: Dictionary={}
var _legacy_patterns: Dictionary={}
var _legacy_prefixes: Dictionary={}
var _diagnostics: Array=[]
var _log_decimal: RegEx
var _action_marks: RegEx

# Persisted logs can already contain formatted prose. Only normalize their
# rendered copy, after translation, without touching identifiers or versions.
func log_display(source: String) -> String:
 # A record can carry appended lines (the payment summary). Sentence patterns do not cross a newline,
 # so each line is translated on its own.
 if locale!=DEFAULT_LOCALE and source.contains("\n"):
  return "\n".join(Array(source.split("\n")).map(log_display))
 var rendered=display(source.replace("小于0.01","<0.1"))
 if not rendered.contains("."): return rendered
 if _log_decimal==null:
  _log_decimal=RegEx.create_from_string(r"(?<![A-Za-z0-9_.])[-+]?\d+\.\d+(?![A-Za-z0-9_]|\.\d)")
 var chunks=PackedStringArray()
 var start=0
 for hit in _log_decimal.search_all(rendered):
  chunks.append(rendered.substr(start,hit.get_start()-start))
  var token=hit.get_string()
  var value=token.to_float()
  var formatted=DisplayNumbers.amount(value)
  if rendered.substr(hit.get_end(),1)=="%" and value>=0 and value<=100:
   formatted=DisplayNumbers.probability(value/100.0).trim_suffix("%")
  elif rendered.substr(maxi(0,hit.get_start()-1),1)=="×":
   formatted=DisplayNumbers.factor(value)
  chunks.append(("+" if token.begins_with("+") else "")+formatted)
  start=hit.get_end()
 if start==0: return rendered
 chunks.append(rendered.substr(start))
 return "".join(chunks)

func _init() -> void:
 load_directory()

static func supported(value: Variant) -> bool:
 return value is String and value in LOCALES

func set_locale(value: String) -> bool:
 if not supported(value): return false
 if locale!=value:
  _clear_display_cache()
  locale=value
  locale_changed.emit(locale)
 return true

func diagnostics() -> Array:
 return _diagnostics.duplicate(true)

func _record(code: String, key: String="") -> void:
 var issue={"code":code,"key":key}
 if issue not in _diagnostics and _diagnostics.size()<256: _diagnostics.append(issue)

static func _shape(value: Variant, names: Array) -> bool:
 return value is Dictionary and value.size()==names.size() and names.all(func(key):return value.has(key))

static func _identifier(value: Variant) -> bool:
 if not value is String or value.is_empty(): return false
 for part in value.split("."):
  if part.is_empty() or not part.is_valid_identifier() or part!=part.to_lower(): return false
 for i in range(value.length()):
  if value.unicode_at(i)>127: return false
 return true

# Tokenize before substitution so parameter contents are always literal text.
static func _template(value: String) -> Dictionary:
 var tokens=[];var parameters={};var buffer="";var i=0
 while i<value.length():
  var ch=value[i]
  if ch in ["{","}"] and i+1<value.length() and value[i+1]==ch:
   buffer+=ch;i+=2;continue
  if ch=="}": return {"ok":false}
  if ch!="{": buffer+=ch;i+=1;continue
  var end=value.find("}",i+1)
  if end<0: return {"ok":false}
  var key=value.substr(i+1,end-i-1)
  if not _identifier(key) or key.contains("."): return {"ok":false}
  tokens.append({"literal":buffer});buffer=""
  tokens.append({"parameter":key});parameters[key]=parameters.get(key,0)+1
  i=end+1
 tokens.append({"literal":buffer})
 return {"ok":true,"tokens":tokens,"parameters":parameters}

static func _header(document: Variant, language: String) -> bool:
 return _shape(document,["schema_version","locale","messages"]) and document.schema_version==1 and document.locale==language and document.messages is Dictionary

func install_source(document: Variant) -> bool:
 if not _header(document,DEFAULT_LOCALE) or document.messages.is_empty():
  _record("invalid_source");return false
 var staged={}
 for key in document.messages:
  var entry=document.messages[key]
  if not _identifier(key) or not _shape(entry,["text","context"]) or not entry.text is String or entry.text.strip_edges().is_empty() or not entry.context is String or entry.context.strip_edges().is_empty():
   _record("invalid_source_entry",str(key));return false
  if not _template(entry.text).ok:
   _record("invalid_source_template",key);return false
  staged[key]=entry.duplicate(true)
 _source=staged
 # Existing translations must be validated against the new source version.
 _translations.clear()
 return true

func install_translation(language: String, document: Variant) -> bool:
 if not supported(language) or language==DEFAULT_LOCALE or not _header(document,language):
  _record("invalid_translation");return false
 var staged={}
 for key in document.messages:
  var entry=document.messages[key]
  if not _source.has(key) or not _shape(entry,["source","text"]) or not entry.source is String or not entry.text is String:
   _record("invalid_translation_entry",str(key));return false
  if entry.source!=_source[key].text:
   _record("stale_translation",key);return false
  if entry.text.strip_edges().is_empty(): continue
  var parsed=_template(entry.text)
  if not parsed.ok or parsed.parameters!=_template(entry.source).parameters:
   _record("translation_parameters",key);return false
  staged[key]=entry.text
 _translations[language]=staged
 return true

func _read(path: String) -> Variant:
 if not FileAccess.file_exists(path):
  _record("missing_file",path);return null
 var file=FileAccess.open(path,FileAccess.READ)
 if file==null:
  _record("unreadable_file",path);return null
 if file.get_length()>MAX_BYTES:
  _record("oversized_file",path);return null
 var json=JSON.new()
 if json.parse(file.get_as_text())!=OK:
  _record("invalid_json",path);return null
 return json.data

func load_directory(directory: String=DIRECTORY) -> bool:
 _diagnostics.clear()
 if not install_source(_read(directory.path_join(DEFAULT_LOCALE+".json"))): return false
 _legacy.clear();_legacy_patterns.clear();_legacy_prefixes.clear()
 _clear_display_cache()
 var valid=true
 for language in LOCALES:
  if language==DEFAULT_LOCALE: continue
  if not install_translation(language,_read(directory.path_join(language+".json"))): valid=false
  var legacy_path=directory.path_join("legacy-"+language+".json")
  if FileAccess.file_exists(legacy_path) and not install_legacy_translation(language,_read(legacy_path)): valid=false
 return valid

func coverage(language: String) -> Dictionary:
 var total=_source.size()
 var translated=total if language==DEFAULT_LOCALE else _translations.get(language,{}).size()
 return {"total":total,"translated":translated,"missing":total-translated}

func text(key: String, fallback: String, params: Dictionary={}) -> String:
 var selected=fallback
 if not _source.has(key): _record("unknown_key",key)
 elif _source[key].text!=fallback: _record("stale_callsite",key)
 else: selected=_translations.get(locale,{}).get(key,_source[key].text)
 var parsed=_template(selected)
 if not parsed.ok or params.size()!=parsed.parameters.size():
  _record("call_parameters",key);return DISPLAY_ERROR
 for name in parsed.parameters:
  if not params.has(name) or not (params[name] is String or params[name] is int or params[name] is float or params[name] is bool):
   _record("call_parameters",key);return DISPLAY_ERROR
  if params[name] is float and not is_finite(params[name]):
   _record("call_parameters",key);return DISPLAY_ERROR
 var result=""
 for token in parsed.tokens:
  if token.has("literal"): result+=token.literal
  else:
   var value=params[token.parameter]
   result+=DisplayNumbers.amount(value) if value is float else str(value)
 return result

static func _regex_escape(value: String) -> String:
 var result=""
 for ch in value:
  result+=("\\"+ch) if ch in ["\\",".","^","$","|","?","*","+","(",")","[","]","{","}"] else ch
 return result

static func _legacy_source(value: String) -> Dictionary:
 var pattern="^";var names=[];var literal="";var literal_weight=0;var numeric_only=true;var i=0
 var format=RegEx.new();format.compile(r"%(?:[-+ 0#]*)(?:\d+|\*)?(?:\.(?:\d+|\*))?[diouxXfFeEgGaAcsp]")
 while i<value.length():
  if value.substr(i,2)=="%%": literal+="%";i+=2;continue
  var hit=format.search(value,i)
  if hit!=null and hit.get_start()==i:
   pattern+=_regex_escape(literal);literal=""
   var name="p%d" % names.size();names.append(name)
   var conversion=hit.get_string().right(1)
   if conversion in ["d","i","u"]: pattern+="([+-]?\\d+)"
   elif conversion in ["f","F","e","E","g","G","a","A"]: pattern+="([+-]?\\d+(?:\\.\\d+)?)"
   else: pattern+="(.+?)";numeric_only=false
   i=hit.get_end();continue
  if value[i]=="{" and (i==0 or value[i-1]!="{"):
   var end=value.find("}",i+1)
   if end>=0 and (end+1>=value.length() or value[end+1]!="}"):
    var raw=value.substr(i+1,end-i-1)
    if raw.is_valid_identifier() or raw.is_valid_int():
     pattern+=_regex_escape(literal);literal=""
     var name="p%d" % names.size();names.append(name)
     pattern+="(.+?)";numeric_only=false;i=end+1;continue
  if value.unicode_at(i)>=0x3400 and value.unicode_at(i)<=0x9fff: literal_weight+=1
  literal+=value[i];i+=1
 pattern+=_regex_escape(literal)+"$"
 return {"pattern":pattern,"names":names,"dynamic":not names.is_empty(),"literal_weight":literal_weight,"numeric_only":numeric_only}

# A catalog word marks an action word with angle brackets (data/log_words.gd); the shown sentence has none.
func unmarked(value: String) -> String:
 if _action_marks==null: _action_marks=RegEx.create_from_string(r"<([^<>\n]+)>")
 return _action_marks.sub(value,"$1",true)

func install_legacy_translation(language: String, document: Variant) -> bool:
 if not supported(language) or language==DEFAULT_LOCALE or not _shape(document,["schema_version","locale","messages"]) or document.schema_version!=1 or document.locale!=language or not document.messages is Array:
  _record("invalid_legacy_translation");return false
 var exact={};var patterns=[];var prefixes={};var ids={}
 for entry in document.messages:
  if not _shape(entry,["id","source","text"]) or not _identifier(entry.id) or ids.has(entry.id) or not entry.source is String or not entry.text is String or entry.source.is_empty() or entry.text.strip_edges().is_empty():
   _record("invalid_legacy_entry");return false
  ids[entry.id]=true
  var source=unmarked(entry.source)
  var shown=unmarked(entry.text)
  var parsed=_legacy_source(source)
  if parsed.dynamic:
   var target=_template(shown)
   var expected={}
   for name in parsed.names: expected[name]=expected.get(name,0)+1
   if not target.ok or target.parameters!=expected:
    _record("legacy_parameters",entry.id);return false
   if parsed.literal_weight>=2 or (parsed.literal_weight>=1 and parsed.numeric_only):
    var regex=RegEx.new()
    if regex.compile(parsed.pattern)!=OK:
     _record("legacy_pattern",entry.id);return false
    patterns.append({"regex":regex,"names":parsed.names,"tokens":target.tokens,"weight":source.length()})
  else:
   exact[source]=shown
   if source.unicode_at(0)>=0x3400 and source.unicode_at(0)<=0x9fff and source not in WHOLE_ONLY:
    var first=source[0]
    if not prefixes.has(first): prefixes[first]=[]
    prefixes[first].append({"source":source,"text":shown})
 patterns.sort_custom(func(a,b):return a.weight>b.weight)
 for first in prefixes: prefixes[first].sort_custom(func(a,b):return a.source.length()>b.source.length())
 _legacy[language]=exact;_legacy_patterns[language]=patterns;_legacy_prefixes[language]=prefixes
 _clear_display_cache()
 return true

func _clear_display_cache() -> void:
 _display_cache.clear();_display_cache_characters=0

func _remember_display(value: String, result: String) -> String:
 var characters=value.length()+result.length()
 if characters>MAX_DISPLAY_CHARACTERS: return result
 if _display_cache.size()>=MAX_DISPLAY_ENTRIES or _display_cache_characters+characters>MAX_DISPLAY_CHARACTERS:
  _clear_display_cache()
 _display_cache[value]=result;_display_cache_characters+=characters
 return result

# A finished translation, to be put into a source text or handed to anything that takes one. Chinese is
# its own source and needs no marks.
func keep(shown: String) -> String:
 return shown if locale==DEFAULT_LOCALE or shown.is_empty() else KEEP_OPEN+shown+KEEP_CLOSE

# A source translated now as a whole, to be put beside other pieces of one text.
func piece(source: String) -> String:
 return keep(display(source))

# `text` for the same places. A message its language lacks is still a source.
func kept_text(key: String, fallback: String, params: Dictionary={}) -> String:
 var result=text(key,fallback,params)
 return keep(result) if _translations.get(locale,{}).has(key) else result

# What a control shows already, to be repeated inside another source text.
func standing(control: Control, property: StringName) -> String:
 var shown=String(control.get(property))
 return keep(shown) if control.get_meta(SHOWN[property],UNSHOWN)[1]==shown else shown

# The one way a translated text reaches a control. `source` is Chinese, with finished words in `keep`.
func write(control: Control, property: StringName, source: String) -> void:
 _stand(control,property,source,display(source))

func _stand(control: Control, property: StringName, source: String, shown: String) -> void:
 if control.get(property)!=shown: control.set(property,shown)
 if locale==DEFAULT_LOCALE or shown==source:
  if control.has_meta(SHOWN[property]): control.remove_meta(SHOWN[property])
 else: control.set_meta(SHOWN[property],["" if source.contains(KEEP_OPEN) else source,shown])

# The same for the entries of an OptionButton or ItemList. The caption of an OptionButton repeats its
# selected entry and is never translated by itself. Clearing a list leaves its records behind, so the
# first entry of an empty list drops them.
func add_item(picker: Control, source: String) -> void:
 var shown=display(source)
 if picker.item_count==0 and picker.has_meta(SHOWN_ITEMS): picker.remove_meta(SHOWN_ITEMS)
 picker.add_item(shown)
 if locale!=DEFAULT_LOCALE and shown!=source: _record_item(picker,picker.item_count-1,"" if source.contains(KEEP_OPEN) else source,shown)

func _record_item(picker: Control, index: int, source: String, shown: String) -> void:
 var records=picker.get_meta(SHOWN_ITEMS,{})
 records[index]=[source,shown]
 picker.set_meta(SHOWN_ITEMS,records)

# One control of the walk after a render: translates what was written straight onto it as a source and
# passes what already stands translated.
func translate_control(control: Control) -> void:
 if control is Label: _translate_standing(control,&"text",control.text)
 elif control is OptionButton or control is ItemList:
  var records=control.get_meta(SHOWN_ITEMS,{})
  for index in control.item_count:
   var source=control.get_item_text(index)
   if records.has(index) and records[index][1]==source: continue
   var shown=display(source)
   if shown==source: continue
   control.set_item_text(index,shown);_record_item(control,index,source,shown)
 elif control is Button or control is RichTextLabel: _translate_standing(control,&"text",control.text)
 elif control is LineEdit or control is TextEdit: _translate_standing(control,&"placeholder_text",control.placeholder_text)
 var tooltip=control.tooltip_text
 if tooltip!="": _translate_standing(control,&"tooltip_text",tooltip)

func _translate_standing(control: Control, property: StringName, current: String) -> void:
 if current.is_empty() or control.get_meta(SHOWN[property],UNSHOWN)[1]==current: return
 var shown=display(current)
 if shown!=current: _stand(control,property,current,shown)

# After a language change: writes every text that still stands as shown again from its source, and
# translates a text without a record as the walk does. Chinese leaves no records, and the walk covers only
# the layout and its drawers, so a control beside them that was built in Chinese is met here or never. A
# text with finished words in it waits for its writer.
func rewrite_shown(root: Node) -> void:
 for control in root.find_children("*","Control",true,false):
  for property in SHOWN:
   var record=control.get_meta(SHOWN[property],UNSHOWN)
   if record[0]!="" and control.get(property)==record[1]: write(control,property,record[0])
  var records=control.get_meta(SHOWN_ITEMS,{})
  for index in records.keys():
   var source=records[index][0]
   if source=="" or index>=control.item_count or control.get_item_text(index)!=records[index][1]: continue
   control.set_item_text(index,display(source))
   if control.get_item_text(index)==source: records.erase(index)
   else: records[index]=[source,control.get_item_text(index)]
  translate_control(control)

func display(value: String) -> String:
 if value.contains(KEEP_OPEN): return _display_around_kept(value)
 if locale==DEFAULT_LOCALE or value.is_empty(): return value
 var exact=_legacy.get(locale,{})
 if exact.has(value): return exact[value]
 if _display_cache.has(value): return _display_cache[value]
 var has_chinese=false
 for index in range(value.length()):
  if value.unicode_at(index)>=0x3400 and value.unicode_at(index)<=0x9fff:
   has_chinese=true;break
 if not has_chinese: return value
 for entry in _legacy_patterns.get(locale,[]):
  var hit=entry.regex.search(value)
  if hit==null: continue
  var params={}
  for index in range(entry.names.size()): params[entry.names[index]]=display(hit.get_string(index+1))
  var result=""
  for token in entry.tokens: result+=token.literal if token.has("literal") else str(params[token.parameter])
  return _remember_display(value,result)
 return _remember_display(value,_fragments(value))

func _display_around_kept(value: String) -> String:
 var result="";var from=0
 var open=value.find(KEEP_OPEN)
 while open>=0:
  var close=value.find(KEEP_CLOSE,open)
  # An opening mark that is never closed is plain text, like all that follows it.
  if close<0: break
  result+=_fragments(value.substr(from,open-from))+value.substr(open+1,close-open-1)
  from=close+1;open=value.find(KEEP_OPEN,from)
 return result+_fragments(value.substr(from))

# Transitional path for old UI strings assembled from multiple source literals.
func _fragments(value: String) -> String:
 var prefixes=_legacy_prefixes.get(locale,{})
 if prefixes.is_empty(): return value
 var result="";var i=0
 while i<value.length():
  var matched=false
  for entry in prefixes.get(value[i],[]):
   if value.substr(i).begins_with(entry.source):
    result+=entry.text;i+=entry.source.length();matched=true;break
  if not matched: result+=value[i];i+=1
 return result
