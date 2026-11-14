Class {
	#name : 'GtLGrugFileReference',
	#superclass : 'Object',
	#instVars : [
		'path',
		'type'
	],
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'as yet unclassified' }
GtLGrugFileReference >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	
	^ aDataView magritteObject: [ self ]
]

{ #category : 'accessing' }
GtLGrugFileReference >> path [
	^ path
]

{ #category : 'accessing' }
GtLGrugFileReference >> path: anObject [
	path := anObject
]

{ #category : 'as yet unclassified' }
GtLGrugFileReference >> pathDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Path';
		accessor: #path;
		beRequired
]

{ #category : 'accessing' }
GtLGrugFileReference >> type [
	^ type
]

{ #category : 'accessing' }
GtLGrugFileReference >> type: anObject [
	type := anObject
]

{ #category : 'as yet unclassified' }
GtLGrugFileReference >> typeDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Type';
		accessor: #type;
		beRequired
]
