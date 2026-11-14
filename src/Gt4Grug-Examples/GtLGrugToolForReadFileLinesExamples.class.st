Class {
	#name : 'GtLGrugToolForReadFileLinesExamples',
	#superclass : 'GtLAbstractMagritteFunctionToolExamples',
	#category : 'Gt4Grug-Examples',
	#package : 'Gt4Grug-Examples'
}

{ #category : 'examples' }
GtLGrugToolForReadFileLinesExamples >> assertFileLines: aDomainObject equalTo: anArrayOfLineAndText [
	self assert: (aDomainObject isKindOf: GtLGrugFileLines).
	self
		assert: (aDomainObject lines collect: [ :eachLine | eachLine line -> eachLine text ])
				asArray
		equals: anArrayOfLineAndText
]

{ #category : 'examples' }
GtLGrugToolForReadFileLinesExamples >> fileLinesProject [
	"Create a project on a deterministic file tree in the temp folder."

	<gtExample>
	<return: #GrugProject>
	| root |
	root := FileLocator temp / 'GtLGrugToolForReadFileLinesExamples'.
	root ensureDeleteAll.
	root ensureCreateDirectory.
	(root / 'sub') ensureCreateDirectory.
	root / 'test.txt'
		writeStreamDo: [ :aStream | 
			aStream
				nextPutAll: 'a';
				lf;
				nextPutAll: 'b';
				lf;
				nextPutAll: 'c';
				lf ].
	root / 'sub' / 'nested.txt'
		writeStreamDo: [ :aStream | 
			aStream
				nextPutAll: 'nested one';
				lf;
				nextPutAll: 'nested two';
				lf ].
	root / 'single.txt'
		writeStreamDo: [ :aStream | aStream nextPutAll: 'only line' ].
	(root / 'empty.txt') ensureCreateFile.
	^ GrugProject new directory: root asFileReference
]

{ #category : 'examples' }
GtLGrugToolForReadFileLinesExamples >> objectStorageWithFileLinesProject [
	"Return an object storage holding a project with a deterministic file tree."

	<gtExample>
	<return: #GtLObjectStorage>
	| objectStorage |
	objectStorage := GtLObjectStorage new.
	objectStorage addNewObject: self fileLinesProject reasonString: 'a project'.
	^ objectStorage
]

{ #category : 'examples' }
GtLGrugToolForReadFileLinesExamples >> projectIdIn: anObjectStorage [
	"Return the id of the project stored in anObjectStorage."

	^ anObjectStorage objectIds
		detect: [ :eachId | (anObjectStorage objectAt: eachId) class = GrugProject ]
]

{ #category : 'as yet unclassified' }
GtLGrugToolForReadFileLinesExamples >> readFileLine [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| root objectStorage call projId |
	root := FileLocator temp / 'GtLGrugToolForFileLinesExamples'.
	root ensureDeleteAll.
	root ensureCreateDirectory.
	
	objectStorage := GtLObjectStorage new.
	projId := objectStorage
		addNewObject: (GrugProject new directory: root asFileReference)
		reasonString: 'a project'.
		
	(root / 'test.txt') writeStreamDo: [ :aStream |
	aStream
		nextPutAll: 'a';
		lf;
		nextPutAll: 'b';
		lf;
		nextPutAll: 'c';
		lf ].
		
	call := self
			executeTool: GtLGrugToolForReadFileLines new
			withArguments: {'objectId' -> projId. 'path' -> 'test.txt'. 'fromLine' -> 4. 'toLine' -> 5} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
			
	^ call
	
]

{ #category : 'examples' }
GtLGrugToolForReadFileLinesExamples >> readFileLinesDataViewSerialization [
	<gtExample>
	<return: #GtLPrimitiveMessageDataBlock>
	| call domainObject compositeView dataBlock jsonData expectedJson |
	call := self readFileLinesForWholeFile.
	domainObject := call result targetObject.
	compositeView := domainObject llmDataViewsFor: GtLDataView new.
	self assert: compositeView dataViews size equals: 1.
	dataBlock := compositeView serializeToLlmPrimiteData.
	self assertDataBlockHasOnlyJsonData: dataBlock.
	jsonData := dataBlock llmJsonData.
	expectedJson := Dictionary new
			at: #lines
				put: (NeoJSONArray
						withAll: {NeoJSONObject new
									at: #line put: 1;
									at: #text put: 'a';
									yourself.
								NeoJSONObject new
									at: #line put: 2;
									at: #text put: 'b';
									yourself.
								NeoJSONObject new
									at: #line put: 3;
									at: #text put: 'c';
									yourself});
			yourself.
	self assert: jsonData equals: expectedJson.
	^ dataBlock
]

{ #category : 'examples' }
GtLGrugToolForReadFileLinesExamples >> readFileLinesForDirectory [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self objectStorageWithFileLinesProject.
	call := self
			executeTool: GtLGrugToolForReadFileLines new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'path' -> 'sub'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertProblem: call result targetObject
		withErrorMessage: '`sub` is not a file'.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForReadFileLinesExamples >> readFileLinesForEmptyFile [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self objectStorageWithFileLinesProject.
	call := self
			executeTool: GtLGrugToolForReadFileLines new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'path' -> 'empty.txt'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self assertFileLines: call result targetObject equalTo: #().
	^ call
]

{ #category : 'examples' }
GtLGrugToolForReadFileLinesExamples >> readFileLinesForFileWithoutTrailingNewLine [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self objectStorageWithFileLinesProject.
	call := self
			executeTool: GtLGrugToolForReadFileLines new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'path' -> 'single.txt'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self assertFileLines: call result targetObject equalTo: {1 -> 'only line'}.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForReadFileLinesExamples >> readFileLinesForWholeFile [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self objectStorageWithFileLinesProject.
	call := self
			executeTool: GtLGrugToolForReadFileLines new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'path' -> 'test.txt'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertFileLines: call result targetObject
		equalTo: {1 -> 'a'.
				2 -> 'b'.
				3 -> 'c'}.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForReadFileLinesExamples >> readFileLinesFromLine [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self objectStorageWithFileLinesProject.
	call := self
			executeTool: GtLGrugToolForReadFileLines new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'path' -> 'test.txt'.
					'fromLine' -> 2} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertFileLines: call result targetObject
		equalTo: {2 -> 'b'.
				3 -> 'c'}.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForReadFileLinesExamples >> readFileLinesFromLineAfterLastLine [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self objectStorageWithFileLinesProject.
	call := self
			executeTool: GtLGrugToolForReadFileLines new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'path' -> 'test.txt'.
					'fromLine' -> 10} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self assertFileLines: call result targetObject equalTo: #().
	^ call
]

{ #category : 'examples' }
GtLGrugToolForReadFileLinesExamples >> readFileLinesFromLineToLine [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self objectStorageWithFileLinesProject.
	call := self
			executeTool: GtLGrugToolForReadFileLines new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'path' -> 'test.txt'.
					'fromLine' -> 2.
					'toLine' -> 2} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self assertFileLines: call result targetObject equalTo: {2 -> 'b'}.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForReadFileLinesExamples >> readFileLinesInSubdirectory [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self objectStorageWithFileLinesProject.
	call := self
			executeTool: GtLGrugToolForReadFileLines new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'path' -> 'sub/nested.txt'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertFileLines: call result targetObject
		equalTo: {1 -> 'nested one'.
				2 -> 'nested two'}.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForReadFileLinesExamples >> readFileLinesToLine [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self objectStorageWithFileLinesProject.
	call := self
			executeTool: GtLGrugToolForReadFileLines new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'path' -> 'test.txt'.
					'toLine' -> 2} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertFileLines: call result targetObject
		equalTo: {1 -> 'a'.
				2 -> 'b'}.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForReadFileLinesExamples >> readFileLinesWithAbsolutePath [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self objectStorageWithFileLinesProject.
	call := self
			executeTool: GtLGrugToolForReadFileLines new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'path' -> '/'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertProblem: call result targetObject
		withErrorMessage: 'The search path must be relative to the project root'.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForReadFileLinesExamples >> readFileLinesWithEmptyPath [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self objectStorageWithFileLinesProject.
	call := self
			executeTool: GtLGrugToolForReadFileLines new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'path' -> ''} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertProblem: call result targetObject
		withErrorMessage: 'The search path must be relative to the project root'.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForReadFileLinesExamples >> readFileLinesWithExplicitRelativePath [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self objectStorageWithFileLinesProject.
	call := self
			executeTool: GtLGrugToolForReadFileLines new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'path' -> './test.txt'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertFileLines: call result targetObject
		equalTo: {1 -> 'a'.
				2 -> 'b'.
				3 -> 'c'}.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForReadFileLinesExamples >> readFileLinesWithFromLineAfterToLine [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self objectStorageWithFileLinesProject.
	call := self
			executeTool: GtLGrugToolForReadFileLines new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'path' -> 'test.txt'.
					'fromLine' -> 3.
					'toLine' -> 1} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self assertFileLines: call result targetObject equalTo: #().
	^ call
]

{ #category : 'examples' }
GtLGrugToolForReadFileLinesExamples >> readFileLinesWithMissingObjectId [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| call |
	call := self
			executeTool: GtLGrugToolForReadFileLines new
			withArguments: {'path' -> 'test.txt'} asDictionary
			inContext: (GtLToolExecutionContext new
					objectStorage: self objectStorageWithFileLinesProject).
	self
		assertMissingArgument: call result targetObject
		withArgumentName: 'objectId'
		errorMessage: 'Missing argument called objectId'.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForReadFileLinesExamples >> readFileLinesWithMissingPath [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self objectStorageWithFileLinesProject.
	call := self
			executeTool: GtLGrugToolForReadFileLines new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage)} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertMissingArgument: call result targetObject
		withArgumentName: 'path'
		errorMessage: 'Missing argument called path'.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForReadFileLinesExamples >> readFileLinesWithParentPath [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self objectStorageWithFileLinesProject.
	call := self
			executeTool: GtLGrugToolForReadFileLines new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'path' -> '../test.txt'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertProblem: call result targetObject
		withErrorMessage: '`.` and `..` are not allowed in paths'.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForReadFileLinesExamples >> readFileLinesWithUnexpectedObject [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage objectId call |
	objectStorage := self objectStorageWithFileLinesProject.
	objectId := objectStorage
			addNewObject: 'not a project'
			reasonString: 'a non project object'.
	call := self
			executeTool: GtLGrugToolForReadFileLines new
			withArguments: {'objectId' -> objectId.
					'path' -> 'test.txt'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertMissingObject: call result targetObject
		withObjectName: objectId
		errorMessage: objectId , ' is not found'.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForReadFileLinesExamples >> readFileLinesWithUnknownObjectId [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| call |
	call := self
			executeTool: GtLGrugToolForReadFileLines new
			withArguments: {'objectId' -> 'unknown-object'.
					'path' -> 'test.txt'} asDictionary
			inContext: (GtLToolExecutionContext new
					objectStorage: self objectStorageWithFileLinesProject).
	self
		assertMissingObject: call result targetObject
		withObjectName: 'unknown-object'
		errorMessage: 'unknown-object is not found'.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForReadFileLinesExamples >> readFileLinesWithUnknownPath [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self objectStorageWithFileLinesProject.
	call := self
			executeTool: GtLGrugToolForReadFileLines new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'path' -> 'does-not-exist.txt'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertProblem: call result targetObject
		withErrorMessage: 'The path `does-not-exist.txt` does not exist'.
	^ call
]
