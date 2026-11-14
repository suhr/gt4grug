Class {
	#name : 'GtLGrugToolForListProjects',
	#superclass : 'GtLAbstractMagritteFunctionTool',
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'as yet unclassified' }
GtLGrugToolForListProjects >> description [
	^ 'Lists the file directory based projects in the object storage of a chat.'
]

{ #category : 'as yet unclassified' }
GtLGrugToolForListProjects >> name [
	^ 'listGrugProjects'
]

{ #category : 'private' }
GtLGrugToolForListProjects >> privatePerformToolCall: aToolCall inContext: anExecutionContext [
	| items |
	anExecutionContext objectStorage
		ifNil: [ ^ GtLMissingInformationDomainObject new missingModelName: 'objectStorage' ].

	items := anExecutionContext objectStorage objectIds
			select: [ :id | 
				| storedObject |
				storedObject := anExecutionContext objectStorage storedObjectAt: id.
				storedObject value class = GrugProject ]
			thenCollect: [ :eachId | 
				| storedObject |
				storedObject := anExecutionContext objectStorage storedObjectAt: eachId.
				GtLObjectStorageItem new
					objectId: eachId;
					objectValue: storedObject value;
					reason: storedObject reason;
					yourself ].

	^ GtLObjectStorageItems new items: items
]
