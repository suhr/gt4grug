Class {
	#name : 'GtLGrugFileLine',
	#superclass : 'Object',
	#instVars : [
		'line',
		'text'
	],
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'accessing' }
GtLGrugFileLine >> line [
	^ line
]

{ #category : 'accessing' }
GtLGrugFileLine >> line: anObject [
	line := anObject
]

{ #category : 'as yet unclassified' }
GtLGrugFileLine >> lineDescription [
	<magritteDescription>
	^ MANumberDescription new
		label: 'Line number';
		accessor: #line;
		bePositive;
		beRequired
]

{ #category : 'as yet unclassified' }
GtLGrugFileLine >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	
	^ aDataView magritteObject: [ self ]
]

{ #category : 'accessing' }
GtLGrugFileLine >> text [
	^ text
]

{ #category : 'accessing' }
GtLGrugFileLine >> text: anObject [
	text := anObject
]

{ #category : 'as yet unclassified' }
GtLGrugFileLine >> textDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Line text';
		accessor: #text;
		beRequired
]
