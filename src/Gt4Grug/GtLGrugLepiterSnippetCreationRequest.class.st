Class {
	#name : 'GtLGrugLepiterSnippetCreationRequest',
	#superclass : 'Object',
	#instVars : [
		'depth'
	],
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'as yet unclassified' }
GtLGrugLepiterSnippetCreationRequest class >> jsonSchemaLabel [
	^ self subclassResponsibility
]

{ #category : 'as yet unclassified' }
GtLGrugLepiterSnippetCreationRequest >> buildSnippet [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtLGrugLepiterSnippetCreationRequest >> depth [
	^ depth ifNil: [ ^ 0 ]
]

{ #category : 'accessing' }
GtLGrugLepiterSnippetCreationRequest >> depth: anObject [
	depth := anObject
]

{ #category : 'as yet unclassified' }
GtLGrugLepiterSnippetCreationRequest >> depthDescription [
	<magritteDescription>
	^ MANumberDescription new
		label: 'Tree depth';
		accessor: #depth;
		bePositive;
		beOptional
]

{ #category : 'as yet unclassified' }
GtLGrugLepiterSnippetCreationRequest >> validateArgumentsAndOnError: aBlock [
	self subclassResponsibility
]
