extends RefCounted

# A log sentence as data: words=[clause, ...], clause=[template, arg, ...]. A placeholder name is the
# kind of its argument ({who} {gear} {power} {part} {num}, a second one of a kind as {num2}); any other
# name has no kind. A fixed action word stands in angle brackets. An argument is a String, or an Array of
# Strings of one kind. Pure and stateless: the stored sentence is always `plain(words)`, never a second copy.
const KINDS=["who","gear","power","part","num"]
const JOINT="、"

# The Chinese sentence.
static func plain(words: Array) -> String:
 var result=""
 for run in split(words): result+=run.text
 return result

# The same sentence as runs of [{kind,text}]; kind is one of KINDS, "act", or "" for plain text.
static func split(words: Array) -> Array:
 var runs=[]
 for clause in words:
  var next=1
  for token in _tokens(clause[0]):
   if token.has("name"):
    var value=clause[next]
    next+=1
    var kind=String(token.name).rstrip("0123456789")
    _add(runs,kind if kind in KINDS else "",JOINT.join(PackedStringArray(value)) if value is Array else str(value))
   else: _add(runs,token.kind,token.text)
 return runs

# The catalog source of a template: placeholders become {p0}, {p1}, ... in order of appearance.
static func key(template: String) -> String:
 var result="";var next=0
 for token in _tokens(template):
  if token.has("name"):
   result+="{p%d}" % next
   next+=1
  else: result+="<%s>" % token.text if token.kind=="act" else token.text
 return result

static func _add(runs: Array, kind: String, text: String) -> void:
 if not text.is_empty(): runs.append({"kind":kind,"text":text})

# Only templates are parsed; arguments are never scanned, so a name keeps any bracket it contains.
static func _tokens(template: String) -> Array:
 var tokens=[];var buffer="";var i=0
 while i<template.length():
  var ch=template[i]
  var close=template.find("}" if ch=="{" else ">",i+1) if ch in ["{","<"] else -1
  if close<0:
   buffer+=ch
   i+=1
   continue
  if buffer!="": tokens.append({"kind":"","text":buffer})
  buffer=""
  var inner=template.substr(i+1,close-i-1)
  tokens.append({"name":inner} if ch=="{" else {"kind":"act","text":inner})
  i=close+1
 if buffer!="": tokens.append({"kind":"","text":buffer})
 return tokens
