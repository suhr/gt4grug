Class {
	#name : 'GtLGrugToolForListProjectsExamples',
	#superclass : 'GtLAbstractMagritteFunctionToolExamples',
	#category : 'Gt4Grug-Examples-Tools',
	#package : 'Gt4Grug-Examples',
	#tag : 'Tools'
}

{ #category : 'examples' }
GtLGrugToolForListProjectsExamples >> listEmptyObjectStorage [
	<gtExample>
	| objectStorage call targetObject |
	objectStorage := GtLObjectStorage new.
	call := self
			executeTool: GtLGrugToolForListProjects new
			withArguments: Dictionary new
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	targetObject := call result targetObject.
	self assert: (targetObject isKindOf: GtLObjectStorageItems).
	self assert: targetObject items isEmpty.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForListProjectsExamples >> listProjectsInStorage [
	<gtExample>
	| objectStorage call targetObject firstProject secondProject firstItem secondItem |
	firstProject := GrugProject new
			directory: 'first-project';
			yourself.
	secondProject := GrugProject new
			directory: 'second-project';
			yourself.
	objectStorage := GtLObjectStorage new.
	objectStorage
		addNewObject: firstProject
		reason: (GtLStoredObjectStringReason text: 'first project').
	objectStorage
		addNewObject: 'not a project'
		reason: (GtLStoredObjectStringReason text: 'a non project object').
	objectStorage
		addNewObject: secondProject
		reason: (GtLStoredObjectStringReason text: 'second project').
	call := self
			executeTool: GtLGrugToolForListProjects new
			withArguments: Dictionary new
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	targetObject := call result targetObject.
	self assert: (targetObject isKindOf: GtLObjectStorageItems).
	self assert: targetObject items size equals: 2.
	firstItem := targetObject items
			detect: [ :each | each objectValue = firstProject ].
	secondItem := targetObject items
			detect: [ :each | each objectValue = secondProject ].
	self assert: firstItem reasonString equals: 'first project'.
	self assert: secondItem reasonString equals: 'second project'.
	self assert: firstItem objectValue directory equals: 'first-project'.
	self assert: secondItem objectValue directory equals: 'second-project'.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForListProjectsExamples >> listProjectsWithoutStorage [
	<gtExample>
	| call targetObject |
	call := self
			executeTool: GtLGrugToolForListProjects new
			withArguments: Dictionary new.
	targetObject := call result targetObject.
	self
		assertMissingInformation: targetObject
		withModelName: 'objectStorage'
		errorMessage: 'Missing objectStorage'.
	^ call
]
