Class {
	#name : 'GtLGrugDirectoryContents',
	#superclass : 'Object',
	#instVars : [
		'entries',
		'mayHaveMore'
	],
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'as yet unclassified' }
GtLGrugDirectoryContents class >> from: entries [
	^ self new
		entries: (entries first: (256 min: entries size));
		mayHaveMore: entries size > 256
]

{ #category : 'as yet unclassified' }
GtLGrugDirectoryContents >> entries [
	^ entries ifNil: [ #() ]
]

{ #category : 'as yet unclassified' }
GtLGrugDirectoryContents >> entries: anEntries [
	entries := anEntries
]

{ #category : 'as yet unclassified' }
GtLGrugDirectoryContents >> entriesDescription [
	<magritteDescription>

	^ MAToManyRelationDescription new
		label: 'Entries';
		accessor: #entries;
		classes: { GtLGrugFileReference };
		beRequired
]

{ #category : 'as yet unclassified' }
GtLGrugDirectoryContents >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	
	^ aDataView magritteObject: [ self ]
]

{ #category : 'accessing' }
GtLGrugDirectoryContents >> mayHaveMore [
	^ mayHaveMore
]

{ #category : 'accessing' }
GtLGrugDirectoryContents >> mayHaveMore: anObject [
	mayHaveMore := anObject
]

{ #category : 'as yet unclassified' }
GtLGrugDirectoryContents >> mayHaveMoreDescription [
	<magritteDescription>

	^ MABooleanDescription new
		label: 'May have more';
		accessor: #mayHaveMore;
		beRequired
]
