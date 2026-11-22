Class {
	#name : 'GtLGrugToolForFd',
	#superclass : 'GtLAbstractMagritteFunctionTool',
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'as yet unclassified' }
GtLGrugToolForFd >> depthDescription [
	<magritteDescription>
	^ MANumberDescription new
		label: 'Tree depth';
		accessor: #depth;
		bePositive;
		beOptional
]

{ #category : 'accessing' }
GtLGrugToolForFd >> description [
	^ 'Lists or finds files and directories in a file based project. Arguments must provide the objectId of a file based project from the object storage. Optionally, set pattern to a regular expression matched against file and directory names, path to a path relative to the project root, and depth to limit the tree depth below the search path.

Every entry has a path, a type (`file` or `dir`) and a size in bytes.

At most 256 entries are returned. mayHaveMore is true when more were left out.

Example JSON arguments:
{
  "objectId": "project-object-id",
  "pattern": ".*\\.txt",
  "path": "some/subdirectory",
  "depth": 1
}

Example JSON response:
{
  "entries": [
    {"path": "one.txt", "type": "file", "size": 5},
    {"path": "sub", "type": "dir", "size": 0}
  ],
  "mayHaveMore": false
}'
]

{ #category : 'as yet unclassified' }
GtLGrugToolForFd >> findIn: searchDir pattern: pattern depth: depth [
	| conditions selector rootReference result entries |
	rootReference := searchDir resolve.
	conditions := OrderedCollection new.
	pattern
		ifNotNil: [ :aPattern | 
			conditions
				add: [ :entry | aPattern matches: entry reference path segments last ] ].
	depth
		ifNotNil: [ :aDepth | 
			| size |
			size := rootReference path size.
			conditions add: [ :entry | entry reference path size <= (size + aDepth) ] ].
	selector := [ :entry | 
		entry reference ~= rootReference
			and: [ conditions allSatisfy: [ :each | each value: entry ] ] ].

	result := SelectVisitor breadthFirst: rootReference select: selector.

	entries := result
			collect: [ :e | 
				| type path |
				type := e isDirectory ifTrue: [ 'dir' ] ifFalse: [ 'file' ].
				path := (e reference path relativeTo: searchDir asPath) pathString.
				GtLGrugFileReference new
					path: path;
					type: type;
					size: e size ].
	^ GtLGrugDirectoryContents from: entries
]

{ #category : 'as yet unclassified' }
GtLGrugToolForFd >> name [
	^ 'findInGrugProject'
]

{ #category : 'as yet unclassified' }
GtLGrugToolForFd >> objectIdDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Object id';
		accessor: #objectId;
		beRequired
]

{ #category : 'as yet unclassified' }
GtLGrugToolForFd >> patternDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'File name pattern';
		accessor: #pattern;
		beOptional
]

{ #category : 'as yet unclassified' }
GtLGrugToolForFd >> privatePerformToolCall: aToolCall inContext: anExecutionContext [
	| args objId pattern path depth proj searchDir |
	args := aToolCall arguments.
	objId := args at: 'objectId' ifAbsent: [ nil ].
	pattern := args at: 'pattern' ifAbsent: [ nil ].
	path := args at: 'path' ifAbsent: [ nil ].
	depth := args at: 'depth' ifAbsent: [ nil ].

	objId
		ifNil: [ ^ GtLMissingArgumentDomainObject new
				arguments: args;
				missingArgument: 'objectId' ].

	proj := anExecutionContext objectStorage
			objectAt: objId
			ifPresent: [ :x | x ]
			ifAbsent: [ ^ GtLMissingDomainObject new objectName: objId ].
	proj class ~= GrugProject
		ifTrue: [ ^ GtLMissingDomainObject new objectName: objId ].


	searchDir := proj directory.
	path
		ifNotNil: [ | relPath |
			relPath := Path from: path.
			relPath isAbsolute
				ifTrue: [ ^ GtLProblemDomainObject new
						description: 'The search path must be relative to the project root' ].
			((relPath segments includes: '.') or: [ relPath segments includes: '..' ])
				ifTrue: [ ^ GtLProblemDomainObject new
						description: '`.` and `..` are not allowed in paths' ].
			searchDir := searchDir resolve: relPath.
			searchDir exists
				ifFalse: [ ^ GtLProblemDomainObject new description: 'The search path was not found' ] ].

	pattern
		ifNotNil: [ [ pattern := pattern asRegex ]
				on: RegexError
				do: [ :e | 
					^ GtLProblemDomainObject new
						description: 'Could not parse the pattern regex: ' , e asString ] ].
	^ self
		findIn: searchDir
		pattern: pattern
		depth: depth
]

{ #category : 'as yet unclassified' }
GtLGrugToolForFd >> relativePathDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Relative path';
		accessor: #path;
		beOptional
]
