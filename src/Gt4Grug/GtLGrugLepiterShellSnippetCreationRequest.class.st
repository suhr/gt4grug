Class {
	#name : 'GtLGrugLepiterShellSnippetCreationRequest',
	#superclass : 'GtLGrugLepiterTextualSnippetCreationRequest',
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'accessing' }
GtLGrugLepiterShellSnippetCreationRequest class >> jsonSchemaLabel [
	^ 'ShellSnippet'
]

{ #category : 'building' }
GtLGrugLepiterShellSnippetCreationRequest >> buildSnippetFor: aTool [
	^ LeShellScriptSnippet code: self snippetText asString
]

{ #category : 'accessing' }
GtLGrugLepiterShellSnippetCreationRequest >> shellCode [
	^ self snippetText
]

{ #category : 'accessing' }
GtLGrugLepiterShellSnippetCreationRequest >> shellCode: aString [
	self snippetText: aString
]

{ #category : 'magritte descriptions' }
GtLGrugLepiterShellSnippetCreationRequest >> shellCodeDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Shell code';
		comment: 'Shell code for the snippet.';
		accessor: #shellCode;
		beRequired;
		yourself
]
