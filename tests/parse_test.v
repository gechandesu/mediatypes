import io
import mediatypes

struct StringReader {
	data string
mut:
	pos int
}

fn (mut r StringReader) read(mut buf []u8) !int {
	if r.pos >= r.data.len {
		return io.Eof{}
	}
	n := copy(mut buf, r.data[r.pos..].bytes())
	r.pos += n
	return n
}

fn test_parse_mime_type_line() {
	media_type_m3u8 :=
		mediatypes.parse_mime_type_line('application/vnd.apple.mpegurl                   m3u8')!
	assert media_type_m3u8 == mediatypes.MediaType{
		@type:      'application'
		subtype:    'vnd.apple.mpegurl'
		extensions: ['m3u8']
	}
	assert media_type_m3u8.name() == 'application/vnd.apple.mpegurl'

	media_type_xmod :=
		mediatypes.parse_mime_type_line('audio/x-mod                                     mod ult uni m15 mtm 669 med')!
	assert media_type_xmod == mediatypes.MediaType{
		@type:      'audio'
		subtype:    'x-mod'
		extensions: ['mod', 'ult', 'uni', 'm15', 'mtm', '669', 'med']
	}
	assert media_type_xmod.name() == 'audio/x-mod'

	media_type_no_ext := mediatypes.parse_mime_type_line('application/octet-stream')!
	assert media_type_no_ext == mediatypes.MediaType{
		@type:      'application'
		subtype:    'octet-stream'
		extensions: []
	}

	for invalid in ['', '   ', '# comment', 'invalidtype txt'] {
		if _ := mediatypes.parse_mime_type_line(invalid) {
			assert false, 'expected error for invalid line: `${invalid}`'
		}
	}
}

fn test_parse_mime_types() {
	data := 'application/json json\ntext/plain txt text\napplication/octet-stream'
	result := mediatypes.parse_mime_types(data)!
	assert result.len == 3
	assert result['application/json'] == mediatypes.MediaType{
		@type:      'application'
		subtype:    'json'
		extensions: ['json']
	}
	assert result['text/plain'] == mediatypes.MediaType{
		@type:      'text'
		subtype:    'plain'
		extensions: ['txt', 'text']
	}
	assert result['application/octet-stream'] == mediatypes.MediaType{
		@type:      'application'
		subtype:    'octet-stream'
		extensions: []
	}

	empty_result := mediatypes.parse_mime_types('')!
	assert empty_result.len == 0

	if _ := mediatypes.parse_mime_types('invalid_line') {
		assert false, 'expected error for invalid mime types input'
	}
}

fn test_parse_mime_types_stream() {
	mut reader := StringReader{
		data: 'application/json json\ntext/plain txt text\napplication/octet-stream\n'
	}
	result := mediatypes.parse_mime_types_stream(mut reader)!
	assert result.len == 3
	assert result['application/json'] == mediatypes.MediaType{
		@type:      'application'
		subtype:    'json'
		extensions: ['json']
	}
	assert result['text/plain'] == mediatypes.MediaType{
		@type:      'text'
		subtype:    'plain'
		extensions: ['txt', 'text']
	}
	assert result['application/octet-stream'] == mediatypes.MediaType{
		@type:      'application'
		subtype:    'octet-stream'
		extensions: []
	}

	mut empty_reader := StringReader{
		data: ''
	}
	empty_result := mediatypes.parse_mime_types_stream(mut empty_reader)!
	assert empty_result.len == 0

	mut invalid_reader := StringReader{
		data: 'invalid_line\n'
	}
	if _ := mediatypes.parse_mime_types_stream(mut invalid_reader) {
		assert false, 'expected error for invalid mime types stream'
	}
}

fn test_parse_content_type() {
	test_data_valid := {
		// vfmt off
		'Content-Type: text/plain': mediatypes.MediaType{
			@type:   'text'
			subtype: 'plain'
		}
		'content-type: text/plain': mediatypes.MediaType{
			@type:   'text'
			subtype: 'plain'
		}
		'Content-Type: text/plain; charset=UTF-8': mediatypes.MediaType{
			@type:      'text'
			subtype:    'plain'
			parameters: {
				'charset': 'UTF-8'
			}
		}
		'Content-Type: text/plain; charset="UTF-8"': mediatypes.MediaType{
			@type:      'text'
			subtype:    'plain'
			parameters: {
				'charset': 'UTF-8'
			}
		}
		'Content-Type: text/plain; charset=utf-8; format=flowed; delsp=yes': mediatypes.MediaType{
			@type:      'text'
			subtype:    'plain'
			parameters: {
				'charset': 'utf-8'
				'format':  'flowed'
				'delsp':   'yes'
			}
		}
		// vfmt on
	}
	for input, output in test_data_valid {
		assert mediatypes.parse_content_type(input)! == output
	}
}
