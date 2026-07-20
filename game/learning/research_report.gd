extends RefCounted

## Local HTML export for an already-derived Scientist's Journey.

const REPORT_VERSION := 1


static func export_to_path(journey: Dictionary, path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return {"ok": false, "error": "open_failed", "path": path}
	var html := to_html(journey)
	file.store_string(html)
	var error := file.get_error()
	file.close()
	if error != OK:
		return {"ok": false, "error": "write_failed", "path": path}
	return {"ok": true, "path": path, "bytes": html.to_utf8_buffer().size(), "sha256": FileAccess.get_sha256(path)}


static func to_html(journey: Dictionary) -> String:
	var timeline_html := ""
	for milestone in journey.get("timeline", []):
		var unlocks: Array = milestone.get("concept_unlocks", [])
		timeline_html += "<article class=\"investigation\"><h3>Investigation %d — %s</h3>" % [int(milestone.get("sequence", 0)), _escape(str(milestone.get("outcome", "")))]
		timeline_html += _stage("Question", str(milestone.get("question", "")))
		timeline_html += _stage("Hypothesis", str(milestone.get("hypothesis", "")))
		timeline_html += _stage("Evidence", str(milestone.get("evidence", "")))
		timeline_html += _stage("Conclusion", str(milestone.get("conclusion", "")))
		timeline_html += _stage("Concept Unlock", "None on this investigation" if unlocks.is_empty() else ", ".join(unlocks))
		timeline_html += "</article>"
	if timeline_html.is_empty():
		timeline_html = "<article class=\"investigation\"><h3>Your first investigation is still ahead</h3><p>Begin with a question, state a hypothesis, then compare evidence.</p></article>"
	var discoveries := _list(journey.get("discoveries", []), "title", "No concepts discovered yet")
	var remaining := _list(journey.get("remaining_concepts", []), "title", "All catalog concepts discovered")
	var future := _string_list(journey.get("future_investigations", []), "Continue with a controlled question from the notebook")
	return """<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>brAIn — Scientist's Journey</title><style>
body{margin:0;background:#07101f;color:#edf3ff;font:16px system-ui,sans-serif;line-height:1.55}main{max-width:920px;margin:auto;padding:48px 28px}header,.card,.investigation{background:#101b2f;border:1px solid #33415f;border-radius:10px;padding:24px;margin:0 0 20px}h1,h2{color:#45e0c1}h3{color:#ffd166}.metrics{display:grid;grid-template-columns:repeat(auto-fit,minmax(150px,1fr));gap:10px}.metric,.stage{background:#0b1728;padding:12px;border-radius:6px}.metric strong,.label{display:block;color:#8fa2c5;font-size:.78rem;text-transform:uppercase}.flow{color:#45e0c1;font-weight:700;letter-spacing:.04em}.reflection{border-color:#ffd166;font-size:1.12rem}footer{color:#8fa2c5;text-align:center}</style></head>
<body><main><header><div class="flow">BUILD → SIMULATE → EXPERIENCE → INSPECT → IMPROVE</div><h1>The Scientist's Journey</h1><p>brAIn • The Door Keeper Research Lab • Local deterministic report v%d</p></header>
<section class="card"><h2>Scientist Profile</h2><h3>%s • Research Level %d: %s</h3><div class="metrics">
%s%s%s%s%s%s%s%s</div><p>%s</p></section>
<section><h2>Research Timeline</h2><p>Question → Hypothesis → Evidence → Conclusion → Concept Unlock</p>%s</section>
<section class="card"><h2>Knowledge Graph Progress</h2><p><strong>Key discoveries</strong></p>%s<p><strong>Remaining concepts</strong></p>%s</section>
<section class="card"><h2>Future Recommended Investigations</h2>%s</section>
<section class="card reflection"><h2>Final Reflection</h2><p>%s</p></section>
<footer>Generated locally from the Research Notebook. No achievement or evidence was fabricated.</footer></main></body></html>""" % [
		REPORT_VERSION,
		_escape(str(journey.get("profile_title", "AI Researcher"))), int(journey.get("research_level_number", 1)), _escape(str(journey.get("research_level", "Curious Observer"))),
		_metric("Investigations", journey.get("investigations_completed", 0)), _metric("Hypotheses", journey.get("hypotheses_tested", 0)), _metric("Supported", journey.get("supported_count", 0)), _metric("Partial", journey.get("partial_count", 0)), _metric("Contradicted", journey.get("contradicted_count", 0)), _metric("Concepts", journey.get("concepts_discovered", 0)), _metric("Evidence Records", journey.get("evidence_records_reviewed", 0)), _metric("Research XP", journey.get("research_xp", 0)),
		_escape(str(journey.get("journey_summary", ""))), timeline_html, discoveries, remaining, future, _escape(str(journey.get("final_reflection", ""))),
	]


static func _metric(label: String, value) -> String:
	return "<div class=\"metric\"><strong>%s</strong>%s</div>" % [_escape(label), _escape(str(value))]


static func _stage(label: String, value: String) -> String:
	return "<p class=\"stage\"><span class=\"label\">%s</span>%s</p>" % [_escape(label), _escape(value)]


static func _list(items: Array, field: String, empty_text: String) -> String:
	if items.is_empty():
		return "<p>%s</p>" % _escape(empty_text)
	var result := "<ul>"
	for item in items:
		result += "<li>%s</li>" % _escape(str(item.get(field, "")))
	return result + "</ul>"


static func _string_list(items: Array, empty_text: String) -> String:
	if items.is_empty():
		return "<p>%s</p>" % _escape(empty_text)
	var result := "<ol>"
	for item in items:
		result += "<li>%s</li>" % _escape(str(item))
	return result + "</ol>"


static func _escape(value: String) -> String:
	return value.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;")
