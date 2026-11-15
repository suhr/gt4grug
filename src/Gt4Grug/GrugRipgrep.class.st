Class {
	#name : 'GrugRipgrep',
	#superclass : 'Object',
	#instVars : [
		'workingDirectory',
		'patterns',
		'path'
	],
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'as yet unclassified' }
GrugRipgrep >> initialize [
	patterns := OrderedCollection new
]

{ #category : 'as yet unclassified' }
GrugRipgrep >> parseOutput: anOutput [
	| msgs groups |
	msgs := (Character lf split: anOutput stdout trim)
			collect: [ :s | STONJSON fromString: s ].
	groups := OrderedCollection new.
	msgs
		do: [ :m | 
			| ty |
			ty := m at: 'type'.
			ty = 'begin'
				ifTrue: [ groups
						add: (GrugRipgrepMatches new path: ((m at: 'data' at: 'path') at: 'text')) ].
			ty = 'match'
				ifTrue: [ | data |
					data := m at: 'data'.
					groups last
						add: (GrugRipgrepTextMatch new
								lineNumber: (data at: 'line_number');
								lines: (data at: 'lines' at: 'text') lines) ].
			ty = 'end' ifTrue: [  ] ].
	^ GrugRipgrepResult new fileMatches:groups
]

{ #category : 'accessing' }
GrugRipgrep >> path [
	^ path
]

{ #category : 'accessing' }
GrugRipgrep >> path: anObject [
	path := anObject
]

{ #category : 'as yet unclassified' }
GrugRipgrep >> pattern: aPattern [
	patterns add: aPattern
]

{ #category : 'as yet unclassified' }
GrugRipgrep >> run [
	| args out |
	args := OrderedCollection new.
	args add: '--json'.
	args add: '-n'.
	patterns
		do: [ :p | 
			args
				add: '-e';
				add: p ].
	path ifNotNil: [ args add: path ].
	out := GtExternalProcessBuilder new
			command: 'rg';
			args: args;
			workingDirectory: workingDirectory;
			output.
	out status isSuccess
		ifFalse: [ | err |
			err := out stderr trim.
			err isEmpty ifFalse: [ ^ GrugRipgrepError new errorMessage: err ] ].
	^ self parseOutput: out
]

{ #category : 'accessing' }
GrugRipgrep >> workingDirectory: anObject [
	workingDirectory := anObject
]
