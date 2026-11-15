Class {
	#name : 'GtLGrugToolForFdExamples',
	#superclass : 'GtLAbstractMagritteFunctionToolExamples',
	#category : 'Gt4Grug-Examples',
	#package : 'Gt4Grug-Examples'
}

{ #category : 'examples' }
GtLGrugToolForFdExamples >> assertDirectoryContents: aDomainObject equalTo: anArrayOfPathAndType [
	self assert: (aDomainObject isKindOf: GtLGrugDirectoryContents).
	self
		assert: (aDomainObject entries
				collect: [ :eachEntry | eachEntry path , ':' , eachEntry type ])
				asSortedCollection asArray
		equals: anArrayOfPathAndType asSortedCollection asArray
]

{ #category : 'examples' }
GtLGrugToolForFdExamples >> listDirectoryContentsInSubdirectory [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self newObjectStorageWithDirectoryTree.
	call := self
			executeTool: GtLGrugToolForFd new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'path' -> 'a'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertDirectoryContents: call result targetObject
		equalTo: #('b:dir' 'x.txt:file').
	^ call
]

{ #category : 'examples' }
GtLGrugToolForFdExamples >> listDirectoryContentsMatchingPattern [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self newObjectStorageWithDirectoryTree.
	call := self
			executeTool: GtLGrugToolForFd new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'pattern' -> '.*\.txt'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertDirectoryContents: call result targetObject
		equalTo: #('a/x.txt:file' 'y.txt:file').
	^ call
]

{ #category : 'examples' }
GtLGrugToolForFdExamples >> listDirectoryContentsMatchingPatternInSubdirectory [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self newObjectStorageWithDirectoryTree.
	call := self
			executeTool: GtLGrugToolForFd new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'path' -> 'a'.
					'pattern' -> '.*\.txt'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self assertDirectoryContents: call result targetObject equalTo: #('x.txt:file').
	^ call
]

{ #category : 'examples' }
GtLGrugToolForFdExamples >> listDirectoryContentsMatchingPatternOnlyMatchesTheRootName [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage objectId call |
	objectStorage := self newObjectStorageWithDirectoryTree.
	objectId := self projectIdIn: objectStorage.
	call := self
			executeTool: GtLGrugToolForFd new
			withArguments: {'objectId' -> objectId.
					'pattern' -> 'y\.txt'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self assertDirectoryContents: call result targetObject equalTo: #('y.txt:file').
	^ call
]

{ #category : 'examples' }
GtLGrugToolForFdExamples >> listDirectoryContentsMatchingPatternWithDepth [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self newObjectStorageWithDirectoryTree.
	call := self
			executeTool: GtLGrugToolForFd new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'pattern' -> '.*'.
					'depth' -> 1} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertDirectoryContents: call result targetObject
		equalTo: #('a:dir' 'c:dir' 'y.txt:file').
	^ call
]

{ #category : 'examples' }
GtLGrugToolForFdExamples >> listDirectoryContentsMatchingUnknownPattern [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self newObjectStorageWithDirectoryTree.
	call := self
			executeTool: GtLGrugToolForFd new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'pattern' -> 'does-not-match'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self assertDirectoryContents: call result targetObject equalTo: #().
	^ call
]

{ #category : 'examples' }
GtLGrugToolForFdExamples >> listDirectoryContentsNotTruncatedAtLimit [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call contents |
	objectStorage := GtLObjectStorage new.
	objectStorage
		addNewObject: (self newDirectoryWithFilesProject: 256)
		reasonString: 'a project with many files'.
	call := self
			executeTool: GtLGrugToolForFd new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage)} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	contents := call result targetObject.
	self assert: contents entries size equals: 256.
	self assert: contents mayHaveMore not.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForFdExamples >> listDirectoryContentsTruncated [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call contents |
	objectStorage := GtLObjectStorage new.
	objectStorage
		addNewObject: (self newDirectoryWithFilesProject: 300)
		reasonString: 'a project with many files'.
	call := self
			executeTool: GtLGrugToolForFd new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage)} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	contents := call result targetObject.
	self assert: contents entries size equals: 256.
	self assert: contents mayHaveMore.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForFdExamples >> listDirectoryContentsWithAbsolutePath [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self newObjectStorageWithDirectoryTree.
	call := self
			executeTool: GtLGrugToolForFd new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'path' -> '/'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertProblem: call result targetObject
		withErrorMessage: 'The search path must be relative to the project root'.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForFdExamples >> listDirectoryContentsWithDepthOne [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self newObjectStorageWithDirectoryTree.
	call := self
			executeTool: GtLGrugToolForFd new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'depth' -> 1} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertDirectoryContents: call result targetObject
		equalTo: #('a:dir' 'c:dir' 'y.txt:file').
	^ call
]

{ #category : 'examples' }
GtLGrugToolForFdExamples >> listDirectoryContentsWithDepthOneInSubdirectory [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self newObjectStorageWithDirectoryTree.
	call := self
			executeTool: GtLGrugToolForFd new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'path' -> 'a'.
					'depth' -> 1} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertDirectoryContents: call result targetObject
		equalTo: #('b:dir' 'x.txt:file').
	^ call
]

{ #category : 'examples' }
GtLGrugToolForFdExamples >> listDirectoryContentsWithDepthZero [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self newObjectStorageWithDirectoryTree.
	call := self
			executeTool: GtLGrugToolForFd new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'path' -> 'a'.
					'depth' -> 0} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self assertDirectoryContents: call result targetObject equalTo: #().
	^ call
]

{ #category : 'examples' }
GtLGrugToolForFdExamples >> listDirectoryContentsWithInvalidPattern [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call targetObject |
	objectStorage := self newObjectStorageWithDirectoryTree.
	call := self
			executeTool: GtLGrugToolForFd new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'pattern' -> '['} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	targetObject := call result targetObject.
	self assert: (targetObject isKindOf: GtLProblemDomainObject).
	self
		assert: (targetObject messageText beginsWith: 'Could not parse the pattern regex').
	^ call
]

{ #category : 'examples' }
GtLGrugToolForFdExamples >> listDirectoryContentsWithMissingObjectId [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| call |
	call := self
			executeTool: GtLGrugToolForFd new
			withArguments: Dictionary new
			inContext: (GtLToolExecutionContext new objectStorage: GtLObjectStorage new).
	self
		assertMissingArgument: call result targetObject
		withArgumentName: 'objectId'
		errorMessage: 'Missing argument called objectId'.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForFdExamples >> listDirectoryContentsWithParentPath [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self newObjectStorageWithDirectoryTree.
	call := self
			executeTool: GtLGrugToolForFd new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'path' -> '../a'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertProblem: call result targetObject
		withErrorMessage: '`.` and `..` are not allowed in paths'.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForFdExamples >> listDirectoryContentsWithUnexpectedObject [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage objectId call |
	objectStorage := GtLObjectStorage new.
	objectId := objectStorage
			addNewObject: 'not a project'
			reasonString: 'a non project object'.
	call := self
			executeTool: GtLGrugToolForFd new
			withArguments: {'objectId' -> objectId} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertMissingObject: call result targetObject
		withObjectName: objectId
		errorMessage: objectId , ' is not found'.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForFdExamples >> listDirectoryContentsWithUnknownPath [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self newObjectStorageWithDirectoryTree.
	call := self
			executeTool: GtLGrugToolForFd new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'path' -> 'does-not-exist'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertProblem: call result targetObject
		withErrorMessage: 'The search path was not found'.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForFdExamples >> listFullDirectoryContents [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self newObjectStorageWithDirectoryTree.
	call := self
			executeTool: GtLGrugToolForFd new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage)} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertDirectoryContents: call result targetObject
		equalTo: #('a:dir' 'a/b:dir' 'a/x.txt:file' 'c:dir' 'y.txt:file').
	^ call
]

{ #category : 'examples' }
GtLGrugToolForFdExamples >> newDirectoryTreeProject [
	"Create a project on a deterministic directory tree in the temp folder."

	| root |
	root := FileLocator temp / 'GtLGrugToolForFdExamples'.
	root ensureDeleteAll.
	root ensureCreateDirectory.
	(root / 'a') ensureCreateDirectory.
	(root / 'a' / 'b') ensureCreateDirectory.
	(root / 'c') ensureCreateDirectory.
	(root / 'a' / 'x.txt') ensureCreateFile.
	(root / 'y.txt') ensureCreateFile.
	^ GrugProject new directory: root asFileReference
]

{ #category : 'support' }
GtLGrugToolForFdExamples >> newDirectoryWithFilesProject: aNumberOfFiles [
	"Create a project on a deterministic directory holding aNumberOfFiles files in the temp folder."

	| root |
	root := FileLocator temp / 'GtLGrugToolForFdExamplesManyFiles'.
	root ensureDeleteAll.
	root ensureCreateDirectory.
	1
		to: aNumberOfFiles
		do: [ :index | (root / ('file' , index printString , '.txt')) ensureCreateFile ].
	^ GrugProject new directory: root asFileReference
]

{ #category : 'examples' }
GtLGrugToolForFdExamples >> newObjectStorageWithDirectoryTree [
	"Return a new object storage holding a project with a directory tree."

	| objectStorage |
	objectStorage := GtLObjectStorage new.
	objectStorage
		addNewObject: self newDirectoryTreeProject
		reasonString: 'a project'.
	^ objectStorage
]

{ #category : 'examples' }
GtLGrugToolForFdExamples >> projectIdIn: anObjectStorage [
	"Return the id of the project stored in anObjectStorage."

	^ anObjectStorage objectIds
		detect: [ :eachId | (anObjectStorage objectAt: eachId) class = GrugProject ]
]
