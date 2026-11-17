"
Examples for GtLGrugToolForRipgrep showing searches over a file based project, the serialization of the result, and the error handling of the tool.
"
Class {
	#name : 'GtLGrugToolForRipgrepExamples',
	#superclass : 'GtLAbstractMagritteFunctionToolExamples',
	#category : 'Gt4Grug-Examples',
	#package : 'Gt4Grug-Examples'
}

{ #category : 'examples' }
GtLGrugToolForRipgrepExamples >> assertRipgrepResult: aDomainObject equalTo: anArrayOfPathLineAndText [
	self assert: (aDomainObject isKindOf: GrugRipgrepResult).
	self
		assert: (aDomainObject fileMatches
				flatCollect: [ :eachFile | 
					eachFile matches
						collect: [ :eachMatch | 
							eachFile path , ':' , eachMatch lineNumber printString , ':'
								, eachMatch lines asArray first ] ]) asSortedCollection asArray
		equals: anArrayOfPathLineAndText asSortedCollection asArray
]

{ #category : 'examples' }
GtLGrugToolForRipgrepExamples >> grugRipgrepProject [
	"Create a project on a deterministic directory tree in the temp folder."

	<gtExample>
	<return: #GrugProject>
	| root |
	root := FileLocator temp / 'GtLGrugToolForRipgrepExamples'.
	root ensureDeleteAll.
	root ensureCreateDirectory.
	(root / 'sub') ensureCreateDirectory.
	root / 'README.md'
		writeStreamDo: [ :aStream | 
			aStream
				nextPutAll: 'The grug project';
				lf;
				nextPutAll: 'Second line';
				lf ].
	root / 'main.txt'
		writeStreamDo: [ :aStream | 
			aStream
				nextPutAll: 'grug one';
				lf;
				nextPutAll: 'other';
				lf;
				nextPutAll: 'grug two';
				lf ].
	root / 'sub' / 'nested.txt'
		writeStreamDo: [ :aStream | 
			aStream
				nextPutAll: 'nested grug';
				lf ].
	root / 'sub' / 'plain.txt'
		writeStreamDo: [ :aStream | 
			aStream
				nextPutAll: 'nothing to see';
				lf ].
	^ GrugProject new directory: root asFileReference
]

{ #category : 'examples' }
GtLGrugToolForRipgrepExamples >> grugRipgrepProjectWithManyMatches [
	"Create a project on a deterministic directory tree holding 300 matching lines in the temp folder."

	<gtExample>
	<return: #GrugProject>
	^ self grugRipgrepProjectWithMatches: 300
]

{ #category : 'examples' }
GtLGrugToolForRipgrepExamples >> grugRipgrepProjectWithMatches: aNumberOfMatches [
	"Create a project on a deterministic directory tree holding aNumberOfMatches matching lines in the temp folder."

	| root |
	root := FileLocator temp / 'GtLGrugToolForRipgrepExamplesManyMatches'.
	root ensureDeleteAll.
	root ensureCreateDirectory.
	root / 'many.txt'
		writeStreamDo: [ :aStream | 
			1
				to: aNumberOfMatches
				do: [ :index | 
					aStream
						nextPutAll: 'grug ' , index printString;
						lf ] ].
	^ GrugProject new directory: root asFileReference
]

{ #category : 'examples' }
GtLGrugToolForRipgrepExamples >> objectStorageWithGrugRipgrepProject [
	"Return an object storage holding a project with a deterministic directory tree."

	<gtExample>
	<return: #GtLObjectStorage>
	| objectStorage |
	objectStorage := GtLObjectStorage new.
	objectStorage addNewObject: self grugRipgrepProject reasonString: 'a project'.
	^ objectStorage
]

{ #category : 'examples' }
GtLGrugToolForRipgrepExamples >> objectStorageWithGrugRipgrepProjectWithManyMatches [
	"Return an object storage holding a project with many matches."

	<gtExample>
	<return: #GtLObjectStorage>
	| objectStorage |
	objectStorage := GtLObjectStorage new.
	objectStorage
		addNewObject: self grugRipgrepProjectWithManyMatches
		reasonString: 'a project with many matches'.
	^ objectStorage
]

{ #category : 'examples' }
GtLGrugToolForRipgrepExamples >> objectStorageWithGrugRipgrepProjectWithMatchesAtLimit [
	"Return an object storage holding a project with as many matches as the tool returns."

	<gtExample>
	<return: #GtLObjectStorage>
	| objectStorage |
	objectStorage := GtLObjectStorage new.
	objectStorage
		addNewObject: (self grugRipgrepProjectWithMatches: 256)
		reasonString: 'a project with matches at the limit'.
	^ objectStorage
]

{ #category : 'examples' }
GtLGrugToolForRipgrepExamples >> projectIdIn: anObjectStorage [
	"Return the id of the project stored in anObjectStorage."

	^ anObjectStorage objectIds
		detect: [ :eachId | (anObjectStorage objectAt: eachId) class = GrugProject ]
]

{ #category : 'examples' }
GtLGrugToolForRipgrepExamples >> ripgrepDataViewSerialization [
	<gtExample>
	<return: #GtLPrimitiveMessageDataBlock>
	| call domainObject compositeView dataBlock jsonData |
	call := self ripgrepSearchingSingleFile.
	domainObject := call result targetObject.
	compositeView := domainObject llmDataViewsFor: GtLDataView new.
	self assert: compositeView dataViews size equals: 1.
	dataBlock := compositeView serializeToLlmPrimiteData.
	self assertDataBlockHasOnlyJsonData: dataBlock.
	jsonData := dataBlock llmJsonData.
	self assertJsonData: jsonData hasExpectedKeys: #(#fileMatches #mayHaveMore).
	self assert: (jsonData at: #mayHaveMore) equals: false.
	self
		assert: (jsonData at: #fileMatches)
		equals: (NeoJSONArray
				withAll: {NeoJSONObject new
							at: #path put: 'main.txt';
							at: #matches
								put: (NeoJSONArray
										withAll: {NeoJSONObject new
													at: #lineNumber put: 2;
													at: #lines put: (NeoJSONArray withAll: {'other'});
													yourself});
							yourself}).
	^ dataBlock
]

{ #category : 'examples' }
GtLGrugToolForRipgrepExamples >> ripgrepNotTruncatedAtLimit [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call result |
	objectStorage := self objectStorageWithGrugRipgrepProjectWithMatchesAtLimit.
	call := self
			executeTool: GtLGrugToolForRipgrep new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'pattern' -> 'grug'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	result := call result targetObject.
	self assert: (result isKindOf: GrugRipgrepResult).
	self
		assert: (result fileMatches flatCollect: [ :eachFile | eachFile matches ]) size
		equals: 256.
	self assert: result mayHaveMore not.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForRipgrepExamples >> ripgrepSearchingProject [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self objectStorageWithGrugRipgrepProject.
	call := self
			executeTool: GtLGrugToolForRipgrep new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'pattern' -> 'grug'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertRipgrepResult: call result targetObject
		equalTo: #('README.md:1:The grug project' 'main.txt:1:grug one' 'main.txt:3:grug two' 'sub/nested.txt:1:nested grug').
	^ call
]

{ #category : 'examples' }
GtLGrugToolForRipgrepExamples >> ripgrepSearchingProjectWithoutPath [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self objectStorageWithGrugRipgrepProject.
	call := self
			executeTool: GtLGrugToolForRipgrep new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'pattern' -> 'nested grug'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertRipgrepResult: call result targetObject
		equalTo: #('sub/nested.txt:1:nested grug').
	^ call
]

{ #category : 'examples' }
GtLGrugToolForRipgrepExamples >> ripgrepSearchingSingleFile [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self objectStorageWithGrugRipgrepProject.
	call := self
			executeTool: GtLGrugToolForRipgrep new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'pattern' -> 'other'.
					'path' -> 'main.txt'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertRipgrepResult: call result targetObject
		equalTo: #('main.txt:2:other').
	^ call
]

{ #category : 'examples' }
GtLGrugToolForRipgrepExamples >> ripgrepSearchingSubdirectory [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self objectStorageWithGrugRipgrepProject.
	call := self
			executeTool: GtLGrugToolForRipgrep new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'pattern' -> 'grug'.
					'path' -> 'sub'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertRipgrepResult: call result targetObject
		equalTo: #('sub/nested.txt:1:nested grug').
	^ call
]

{ #category : 'examples' }
GtLGrugToolForRipgrepExamples >> ripgrepSearchingWithRegularExpression [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self objectStorageWithGrugRipgrepProject.
	call := self
			executeTool: GtLGrugToolForRipgrep new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'pattern' -> 'grug (one|two)'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertRipgrepResult: call result targetObject
		equalTo: #('main.txt:1:grug one' 'main.txt:3:grug two').
	^ call
]

{ #category : 'examples' }
GtLGrugToolForRipgrepExamples >> ripgrepSkipsHiddenFiles [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| root project objectStorage objectId call |
	root := FileLocator temp / 'GtLGrugToolForRipgrepExamplesHidden'.
	root ensureDeleteAll.
	root ensureCreateDirectory.
	(root / '.hidden') ensureCreateDirectory.
	root / 'visible.txt'
		writeStreamDo: [ :aStream | 
			aStream
				nextPutAll: 'grug visible';
				lf ].
	root / '.hidden.txt'
		writeStreamDo: [ :aStream | 
			aStream
				nextPutAll: 'grug hidden';
				lf ].
	root / '.hidden' / 'inside.txt'
		writeStreamDo: [ :aStream | 
			aStream
				nextPutAll: 'grug inside';
				lf ].
	project := GrugProject new directory: root asFileReference.
	objectStorage := GtLObjectStorage new.
	objectId := objectStorage
			addNewObject: project
			reasonString: 'a project with hidden files'.
	call := self
			executeTool: GtLGrugToolForRipgrep new
			withArguments: {'objectId' -> objectId.
					'pattern' -> 'grug'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertRipgrepResult: call result targetObject
		equalTo: #('visible.txt:1:grug visible').
	^ call
]

{ #category : 'examples' }
GtLGrugToolForRipgrepExamples >> ripgrepTruncated [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call result |
	objectStorage := self objectStorageWithGrugRipgrepProjectWithManyMatches.
	call := self
			executeTool: GtLGrugToolForRipgrep new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'pattern' -> 'grug'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	result := call result targetObject.
	self assert: (result isKindOf: GrugRipgrepResult).
	self
		assert: (result fileMatches flatCollect: [ :eachFile | eachFile matches ]) size
		equals: 256.
	self assert: result mayHaveMore.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForRipgrepExamples >> ripgrepTruncatedDataViewSerialization [
	<gtExample>
	<return: #GtLPrimitiveMessageDataBlock>
	| call domainObject compositeView dataBlock jsonData |
	call := self ripgrepTruncated.
	domainObject := call result targetObject.
	compositeView := domainObject llmDataViewsFor: GtLDataView new.
	self assert: compositeView dataViews size equals: 1.
	dataBlock := compositeView serializeToLlmPrimiteData.
	self assertDataBlockHasOnlyJsonData: dataBlock.
	jsonData := dataBlock llmJsonData.
	self assertJsonData: jsonData hasExpectedKeys: #(#fileMatches #mayHaveMore).
	self assert: (jsonData at: #mayHaveMore) equals: true.
	self assert: (jsonData at: #fileMatches) size equals: 1.
	^ dataBlock
]

{ #category : 'examples' }
GtLGrugToolForRipgrepExamples >> ripgrepWithAbsolutePath [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self objectStorageWithGrugRipgrepProject.
	call := self
			executeTool: GtLGrugToolForRipgrep new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'pattern' -> 'grug'.
					'path' -> '/tmp'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertProblem: call result targetObject
		withErrorMessage: 'The search path must be relative to the project root'.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForRipgrepExamples >> ripgrepWithMissingObjectId [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self objectStorageWithGrugRipgrepProject.
	call := self
			executeTool: GtLGrugToolForRipgrep new
			withArguments: {'pattern' -> 'grug'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertMissingArgument: call result targetObject
		withArgumentName: 'objectId'
		errorMessage: 'Missing argument called objectId'.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForRipgrepExamples >> ripgrepWithMissingPattern [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self objectStorageWithGrugRipgrepProject.
	call := self
			executeTool: GtLGrugToolForRipgrep new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage)} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertMissingArgument: call result targetObject
		withArgumentName: 'pattern'
		errorMessage: 'Missing argument called pattern'.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForRipgrepExamples >> ripgrepWithParentPath [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self objectStorageWithGrugRipgrepProject.
	call := self
			executeTool: GtLGrugToolForRipgrep new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'pattern' -> 'grug'.
					'path' -> 'sub/../sub'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertProblem: call result targetObject
		withErrorMessage: '`.` and `..` are not allowed in paths'.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForRipgrepExamples >> ripgrepWithUnexpectedObject [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage objectId call |
	objectStorage := self objectStorageWithGrugRipgrepProject.
	objectId := objectStorage
			addNewObject: 'not a project'
			reasonString: 'a non project object'.
	call := self
			executeTool: GtLGrugToolForRipgrep new
			withArguments: {'objectId' -> objectId.
					'pattern' -> 'grug'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertMissingObject: call result targetObject
		withObjectName: objectId
		errorMessage: objectId , ' is not found'.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForRipgrepExamples >> ripgrepWithUnknownObjectId [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self objectStorageWithGrugRipgrepProject.
	call := self
			executeTool: GtLGrugToolForRipgrep new
			withArguments: {'objectId' -> 'unknown-object'.
					'pattern' -> 'grug'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertMissingObject: call result targetObject
		withObjectName: 'unknown-object'
		errorMessage: 'unknown-object is not found'.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForRipgrepExamples >> ripgrepWithUnknownPath [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call |
	objectStorage := self objectStorageWithGrugRipgrepProject.
	call := self
			executeTool: GtLGrugToolForRipgrep new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'pattern' -> 'grug'.
					'path' -> 'does-not-exist'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertProblem: call result targetObject
		withErrorMessage: 'The path `does-not-exist` does not exist'.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForRipgrepExamples >> ripgrepWithoutMatches [
	<gtExample>
	<return: #GtLFunctionToolCall>
	| objectStorage call targetObject |
	objectStorage := self objectStorageWithGrugRipgrepProject.
	call := self
			executeTool: GtLGrugToolForRipgrep new
			withArguments: {'objectId' -> (self projectIdIn: objectStorage).
					'pattern' -> 'not in the project'} asDictionary
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	targetObject := call result targetObject.
	self assert: (targetObject isKindOf: GrugRipgrepResult).
	self assert: targetObject fileMatches isEmpty.
	^ call
]
