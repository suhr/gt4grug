Class {
	#name : 'GrugRipgrepError',
	#superclass : 'Object',
	#instVars : [
		'errorMessage'
	],
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'accessing' }
GrugRipgrepError >> errorMessage [
	^ errorMessage
]

{ #category : 'accessing' }
GrugRipgrepError >> errorMessage: anObject [
	errorMessage := anObject
]

{ #category : 'magritte' }
GrugRipgrepError >> errorMessageDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Error message';
		accessor: #errorMessage;
		beRequired
]

{ #category : 'llm' }
GrugRipgrepError >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	^ aDataView magritteObject: [ self ]
]
