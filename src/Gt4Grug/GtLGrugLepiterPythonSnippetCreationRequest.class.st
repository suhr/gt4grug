Class {
	#name : 'GtLGrugLepiterPythonSnippetCreationRequest',
	#superclass : 'GtLGrugLepiterTextualSnippetCreationRequest',
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'accessing' }
GtLGrugLepiterPythonSnippetCreationRequest class >> jsonSchemaLabel [
	^ 'PythonSnippet'
]

{ #category : 'building' }
GtLGrugLepiterPythonSnippetCreationRequest >> buildSnippetFor: aTool [
	^ LePythonSnippet code: self snippetText asString
]

{ #category : 'accessing' }
GtLGrugLepiterPythonSnippetCreationRequest >> pythonCode [
	^ self snippetText
]

{ #category : 'accessing' }
GtLGrugLepiterPythonSnippetCreationRequest >> pythonCode: aString [
	self snippetText: aString
]

{ #category : 'magritte descriptions' }
GtLGrugLepiterPythonSnippetCreationRequest >> pythonCodeDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Python code';
		comment: 'Python code for the snippet.';
		accessor: #pythonCode;
		beRequired;
		yourself
]
