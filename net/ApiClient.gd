extends Node

var _http_request: HTTPRequest

var token: String

func _ready() -> void:
	_http_request = HTTPRequest.new()
	add_child(_http_request)

func login(username: String, password: String) -> Dictionary:
	var url = "http://" + Settings.server_url +"/api/login"
	var headers = ["Content-Type: application/json"]
	var body = JSON.stringify({"username": username, "password": password})

	_http_request.request(url, headers, HTTPClient.METHOD_POST, body)

	var result = await _http_request.request_completed
	var response_code = result[1]
	var body_data = result[3].get_string_from_utf8()

	if response_code == 200:
		var _data = JSON.parse_string(body_data)
		token = _data.get("token")
		return {"status": "success", "message": "login_successful"}
	else:
		push_error("HTTP ошибка: ", response_code, " | ", body_data)
		return {"status": "error", "message": "login_failed"}
