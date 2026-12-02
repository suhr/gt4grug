Class {
	#name : 'GtLGrugLepiterTextSnippetCreationRequest',
	#superclass : 'GtLGrugLepiterTextualSnippetCreationRequest',
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'as yet unclassified' }
GtLGrugLepiterTextSnippetCreationRequest class >> jsonSchemaLabel [
	^ 'TextSnippet'
]

{ #category : 'as yet unclassified' }
GtLGrugLepiterTextSnippetCreationRequest >> buildSnippet [
	^ LeTextSnippet string: self snippetText asString
]

{ #category : 'as yet unclassified' }
GtLGrugLepiterTextSnippetCreationRequest >> snippetTextDescription [
	<magritteDescription>

	^ MAStringDescription new
		label: 'Snippet text';
		comment: 'Textual content of the snippet.';
		accessor: #snippetText;
		beRequired;
		yourself
]
