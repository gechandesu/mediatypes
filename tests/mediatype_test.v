import mediatypes

fn test_mediatype() {
	t := mediatypes.MediaType{
		@type:      'text'
		subtype:    'plain'
		parameters: {
			'charset': 'UTF-8'
		}
	}
	assert t.name() == 'text/plain'
	assert t.string() == 'text/plain; charset=UTF-8'
	assert t.string(flags: .compact) == 'text/plain;charset=UTF-8'
	assert t.string(flags: .compact | .lowercase) == 'text/plain;charset=utf-8'
}

fn test_from_string() {
	assert mediatypes.MediaType.from_string('text/plain')! == mediatypes.MediaType{
		@type:   'text'
		subtype: 'plain'
	}

	assert mediatypes.MediaType.from_string(' Text / Plain ')! == mediatypes.MediaType{
		@type:   'text'
		subtype: 'plain'
	}

	assert mediatypes.MediaType.from_string('text/plain; charset=UTF-8')! == mediatypes.MediaType{
		@type:      'text'
		subtype:    'plain'
		parameters: {
			'charset': 'UTF-8'
		}
	}

	assert mediatypes.MediaType.from_string('text/plain; charset="UTF-8"')! == mediatypes.MediaType{
		@type:      'text'
		subtype:    'plain'
		parameters: {
			'charset': 'UTF-8'
		}
	}

	assert mediatypes.MediaType.from_string('text/plain; charset=utf-8; format=flowed; delsp=yes')! == mediatypes.MediaType{
		@type:      'text'
		subtype:    'plain'
		parameters: {
			'charset': 'utf-8'
			'format':  'flowed'
			'delsp':   'yes'
		}
	}

	assert mediatypes.MediaType.from_string('text/plain; ; invalid; charset=utf-8;')! == mediatypes.MediaType{
		@type:      'text'
		subtype:    'plain'
		parameters: {
			'charset': 'utf-8'
		}
	}

	for invalid in ['', 'textplain', 'text/plain/extra', '/plain', 'text/'] {
		if _ := mediatypes.MediaType.from_string(invalid) {
			assert false, 'expected error for invalid typespec: `${invalid}`'
		}
	}
}
