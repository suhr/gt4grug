Class {
	#name : 'GtLGrugLepiterPharoSnippetCreationRequest',
	#superclass : 'GtLGrugLepiterTextualSnippetCreationRequest',
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'as yet unclassified' }
GtLGrugLepiterPharoSnippetCreationRequest class >> jsonSchemaLabel [
	^ 'PharoSnippet'
]

{ #category : 'as yet unclassified' }
GtLGrugLepiterPharoSnippetCreationRequest >> buildSnippet [
	^ LePharoSnippet code: self snippetText asString
]

{ #category : 'as yet unclassified' }
GtLGrugLepiterPharoSnippetCreationRequest >> pharoCode [
	^ self snippetText
]

{ #category : 'as yet unclassified' }
GtLGrugLepiterPharoSnippetCreationRequest >> pharoCode: aString [
	self snippetText: aString
]

{ #category : 'as yet unclassified' }
GtLGrugLepiterPharoSnippetCreationRequest >> pharoCodeDescription [
	<magritteDescription>

	^ MAStringDescription new
		label: 'Pharo code';
		comment: 'Pharo code for the snippet.';
		accessor: #pharoCode;
		beRequired;
		yourself
]
