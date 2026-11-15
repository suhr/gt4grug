Class {
	#name : 'GrugRipgrepResult',
	#superclass : 'Object',
	#instVars : [
		'fileMatches'
	],
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'accessing' }
GrugRipgrepResult >> fileMatches [
	^ fileMatches
]

{ #category : 'accessing' }
GrugRipgrepResult >> fileMatches: anObject [
	fileMatches := anObject
]

{ #category : 'as yet unclassified' }
GrugRipgrepResult >> fileMatchesDescription [
	<magritteDescription>
	^ MAToManyRelationDescription new
		label: 'Matches in files';
		accessor: #fileMatches;
		classes: {GrugRipgrepMatches};
		beRequired
]

{ #category : 'as yet unclassified' }
GrugRipgrepResult >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	
	^ aDataView magritteObject: [ self ]
]
