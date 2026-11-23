Class {
	#name : 'GtLGrugToolForRipgrep',
	#superclass : 'GtLAbstractMagritteFunctionTool',
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'description' }
GtLGrugToolForRipgrep >> description [
	^ 'Searches for a regular expression in the files of a file based project. Arguments must provide the objectId of a file based project from the object storage and a pattern holding the regular expression. Optionally set path to limit the search to a subdirectory or to a single file.

The path is relative to the project root. It must exist, must not be absolute and must not contain `.` or `..`.

The search skips hidden files and directories. The pattern uses the ripgrep regular expression syntax.

Every returned file match has a path and a list of matches. Every match has a lineNumber and the matched lines.

At most 256 matches are returned. mayHaveMore is true when more were left out.

Example JSON arguments:
{
  "objectId": "project-object-id",
  "pattern": "grug (one|two)",
  "path": "some/subdirectory"
}

Example JSON response:
{
  "fileMatches": [
    {
      "path": "main.txt",
      "matches": [
        {"lineNumber": 1, "lines": ["grug one"]},
        {"lineNumber": 3, "lines": ["grug two"]}
      ]
    }
  ],
  "mayHaveMore": false
}'
]

{ #category : 'as yet unclassified' }
GtLGrugToolForRipgrep >> name [
	^ 'ripgrepInGrugProject'
]

{ #category : 'as yet unclassified' }
GtLGrugToolForRipgrep >> objectIdDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Object id';
		accessor: #objectId;
		beRequired
]

{ #category : 'as yet unclassified' }
GtLGrugToolForRipgrep >> patternDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Search pattern';
		accessor: #pattern;
		beRequired
]

{ #category : 'as yet unclassified' }
GtLGrugToolForRipgrep >> privatePerformToolCall: aToolCall inContext: anExecutionContext [
	| args objId pattern path proj result |
	args := aToolCall arguments.
	objId := args
			at: 'objectId'
			ifAbsent: [ ^ GtLMissingArgumentDomainObject new
					arguments: args;
					missingArgument: 'objectId' ].
	pattern := args
			at: 'pattern'
			ifAbsent: [ ^ GtLMissingArgumentDomainObject new
					arguments: args;
					missingArgument: 'pattern' ].
	path := args at: 'path' ifAbsent: [ nil ].

	proj := anExecutionContext objectStorage
			objectAt: objId
			ifPresent: [ :x | x ]
			ifAbsent: [ ^ GtLMissingDomainObject new objectName: objId ].
	proj class ~= GrugProject
		ifTrue: [ ^ GtLMissingDomainObject new objectName: objId ].

	proj resolvePath: path onError: [ :e | ^ e ].

	result := proj ripgrep
			pattern: pattern;
			path: path;
			run.
	
	result class ~= GrugRipgrepError ifTrue: [
		result limitTo: 256. ].

	^ result
]

{ #category : 'as yet unclassified' }
GtLGrugToolForRipgrep >> relativePathDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Relative path';
		accessor: #path;
		beOptional
]
