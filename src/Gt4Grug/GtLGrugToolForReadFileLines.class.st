Class {
	#name : 'GtLGrugToolForReadFileLines',
	#superclass : 'GtLAbstractMagritteFunctionTool',
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'accessing' }
GtLGrugToolForReadFileLines >> description [
	^ 'Reads lines from a file in a file based project. Arguments must provide the objectId of a file based project from the object storage and a relative path to the file. Optionally set fromLine and toLine to limit the returned 1-based lines to that range.

Example JSON arguments:
{
  "objectId": "project-object-id",
  "path": "some/directory/file.txt",
  "fromLine": 2,
  "toLine": 4
}

Example JSON response:
{
  "lines": [
    {"line": 2, "text": "b"},
    {"line": 3, "text": "c"},
    {"line": 4, "text": "d"}
  ]
}'
]

{ #category : 'as yet unclassified' }
GtLGrugToolForReadFileLines >> fromLine [
	<magritteDescription>
	^ MANumberDescription new
		label: 'From line';
		accessor: #fromLine;
		bePositive;
		beOptional
]

{ #category : 'as yet unclassified' }
GtLGrugToolForReadFileLines >> name [
	^ 'readFileLinesInGrugProject'
]

{ #category : 'as yet unclassified' }
GtLGrugToolForReadFileLines >> objectIdDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Object id';
		accessor: #objectId;
		beRequired
]

{ #category : 'as yet unclassified' }
GtLGrugToolForReadFileLines >> privatePerformToolCall: aToolCall inContext: anExecutionContext [
	| args objId fromLine toLine proj path lines fullPath |
	args := aToolCall arguments.
	objId := args
			at: 'objectId'
			ifAbsent: [ ^ GtLMissingArgumentDomainObject new
					arguments: args;
					missingArgument: 'objectId' ].

	proj := anExecutionContext objectStorage
			objectAt: objId
			ifPresent: [ :x | x ]
			ifAbsent: [ ^ GtLMissingDomainObject new objectName: objId ].
	proj class ~= GrugProject
		ifTrue: [ ^ GtLMissingDomainObject new objectName: objId ].

	path := args
			at: 'path'
			ifAbsent: [ ^ GtLMissingArgumentDomainObject new
					arguments: args;
					missingArgument: 'path' ].
	fullPath := proj resolvePath: path onError: [ :e | ^ e ].
	fullPath isFile
		ifFalse: [ ^ GtLProblemDomainObject new description: '`' , path , '` is not a file' ].

	fromLine := args at: 'fromLine' ifAbsent: [ 1 ].
	toLine := args at: 'toLine' ifAbsent: [ nil ].

	lines := GtLGrugFileLines new.

	fullPath
		readStreamDo: [ :stream | 
			| count line |
			count := 0.
			[ count < (fromLine - 1) and: [ stream nextLine isNotNil ] ]
				whileTrue: [ count := count + 1 ].
			[ (toLine ifNil: [ true ] ifNotNil: [ count < toLine ])
				and: [ line := stream nextLine.
					line isNotNil ] ]
				whileTrue: [ lines
						add: (GtLGrugFileLine new
								line: count + 1;
								text: line).
					count := count + 1 ] ].
	^ lines
]

{ #category : 'as yet unclassified' }
GtLGrugToolForReadFileLines >> relativePathDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Relative path';
		accessor: #path;
		beRequired
]

{ #category : 'as yet unclassified' }
GtLGrugToolForReadFileLines >> toLine [
	<magritteDescription>
	^ MANumberDescription new
		label: 'To line';
		accessor: #toLine;
		bePositive;
		beOptional
]
