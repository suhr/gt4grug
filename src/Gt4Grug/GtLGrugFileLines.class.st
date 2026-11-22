Class {
	#name : 'GtLGrugFileLines',
	#superclass : 'Object',
	#instVars : [
		'lines',
		'path'
	],
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'as yet unclassified' }
GtLGrugFileLines >> add: aLine [
	lines add: aLine
]

{ #category : 'as yet unclassified' }
GtLGrugFileLines >> gtLinesFor: aView [
	<gtView>
	<gtLlmView>
	^ aView columnedList
		title: 'Lines';
		priority: 1;
		items: [lines];
		column: '#' text: [:l | l line];
		column: 'Text' text: #text
]

{ #category : 'as yet unclassified' }
GtLGrugFileLines >> initialize [
	lines := OrderedCollection new.
]

{ #category : 'as yet unclassified' }
GtLGrugFileLines >> lineDescription [
	<magritteDescription>

	^ MAToManyRelationDescription new
		label: 'File lines';
		accessor: #lines;
		classes: { GtLGrugFileLine };
		beRequired
]

{ #category : 'accessing' }
GtLGrugFileLines >> lines [
	^ lines
]

{ #category : 'accessing' }
GtLGrugFileLines >> lines: anObject [
	lines := anObject
]

{ #category : 'as yet unclassified' }
GtLGrugFileLines >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	
	^ aDataView magritteObject: [ self ]
]
