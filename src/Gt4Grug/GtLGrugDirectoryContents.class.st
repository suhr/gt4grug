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

{ #category : 'views' }
GtLGrugDirectoryContents >> gtEntriesFor: aView [
	<gtView>
	<gtLlmView>
	^ aView columnedList
		title: 'Entries';
		priority: 10;
		items: [ self entries ];
		column: 'Path' text: [ :anEntry | anEntry path ];
		column: 'Type'
			text: [ :anEntry | anEntry type ]
			width: 60;
		column: 'Size'
			text: [ :anEntry | anEntry size ]
			width: 80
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
