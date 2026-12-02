Class {
	#name : 'GtLGrugLepiterTextualSnippetCreationRequest',
	#superclass : 'GtLGrugLepiterSnippetCreationRequest',
	#instVars : [
		'snippetText'
	],
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'accessing' }
GtLGrugLepiterTextualSnippetCreationRequest >> snippetText [
	^ snippetText
]

{ #category : 'accessing' }
GtLGrugLepiterTextualSnippetCreationRequest >> snippetText: anObject [
	snippetText := anObject
]

{ #category : 'as yet unclassified' }
GtLGrugLepiterTextualSnippetCreationRequest >> validateArgumentsAndOnError: aBlock [
	(snippetText isNil or: [ snippetText asString isEmpty ])
		ifTrue: [ ^ aBlock
				value: (GtLMissingArgumentDomainObject new
						arguments: self;
						missingArgument: 'snippetText') ]
]
