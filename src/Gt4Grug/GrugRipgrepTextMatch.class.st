Class {
	#name : 'GrugRipgrepTextMatch',
	#superclass : 'Object',
	#instVars : [
		'lineNumber',
		'lines'
	],
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'as yet unclassified' }
GrugRipgrepTextMatch >> gtLinesFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Matched lines';
		items: lines;
		column: '#' text: [:_ :i | lineNumber + i - 1];
		column: 'Text' text: [:x | x]
]

{ #category : 'accessing' }
GrugRipgrepTextMatch >> lineNumber [
	^ lineNumber
]

{ #category : 'accessing' }
GrugRipgrepTextMatch >> lineNumber: anObject [
	lineNumber := anObject
]

{ #category : 'magritte' }
GrugRipgrepTextMatch >> lineNumberDescription [
	<magritteDescription>
	^ MANumberDescription new
		label: 'Line number';
		accessor: #lineNumber;
		bePositive;
		beRequired
]

{ #category : 'accessing' }
GrugRipgrepTextMatch >> lines [
	^ lines
]

{ #category : 'accessing' }
GrugRipgrepTextMatch >> lines: anObject [
	lines := anObject
]

{ #category : 'magritte' }
GrugRipgrepTextMatch >> linesDescription [
	<magritteDescription>
	^ MAToManyScalarRelationDescription new
		label: 'Matched lines';
		accessor: #lines;
		classes: {String};
		beRequired
]

{ #category : 'as yet unclassified' }
GrugRipgrepTextMatch >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	
	^ aDataView magritteObject: [ self ]
]
