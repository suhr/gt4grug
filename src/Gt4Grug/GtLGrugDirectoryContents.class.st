Class {
	#name : 'GtLGrugDirectoryContents',
	#superclass : 'Object',
	#instVars : [
		'entries'
	],
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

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
