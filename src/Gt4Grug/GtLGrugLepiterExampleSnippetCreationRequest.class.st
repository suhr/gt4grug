Class {
	#name : 'GtLGrugLepiterExampleSnippetCreationRequest',
	#superclass : 'GtLGrugLepiterSnippetCreationRequest',
	#instVars : [
		'exampleClassName',
		'exampleMethodName'
	],
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'as yet unclassified' }
GtLGrugLepiterExampleSnippetCreationRequest class >> jsonSchemaLabel [
	^ 'ExampleSnippet'
]

{ #category : 'as yet unclassified' }
GtLGrugLepiterExampleSnippetCreationRequest >> buildSnippet [
	^ LeExampleSnippet new
		exampleBehaviorName: self exampleClassName asString;
		exampleSelector: self exampleMethodName
]

{ #category : 'accessing' }
GtLGrugLepiterExampleSnippetCreationRequest >> exampleClassName [
	^ exampleClassName
]

{ #category : 'accessing' }
GtLGrugLepiterExampleSnippetCreationRequest >> exampleClassName: anObject [
	exampleClassName := anObject
]

{ #category : 'as yet unclassified' }
GtLGrugLepiterExampleSnippetCreationRequest >> exampleClassNameDescription [
	<magritteDescription>

	^ MAStringDescription new
		label: 'Example class name';
		accessor: #exampleClassName;
		beRequired
]

{ #category : 'accessing' }
GtLGrugLepiterExampleSnippetCreationRequest >> exampleMethodName [
	^ exampleMethodName
]

{ #category : 'accessing' }
GtLGrugLepiterExampleSnippetCreationRequest >> exampleMethodName: anObject [
	exampleMethodName := anObject
]

{ #category : 'as yet unclassified' }
GtLGrugLepiterExampleSnippetCreationRequest >> exampleMethodNameDescription [
	<magritteDescription>

	^ MAStringDescription new
		label: 'Example method name';
		accessor: #exampleMethodName;
		beRequired
]

{ #category : 'as yet unclassified' }
GtLGrugLepiterExampleSnippetCreationRequest >> validateArgumentsAndOnError: aBlock [
	(exampleClassName isNil or: [ exampleClassName trimBoth isEmpty ])
		ifTrue: [ ^ aBlock
				value: (GtLMissingArgumentDomainObject new
						arguments: self;
						missingArgument: 'exampleClassName') ].
	(exampleMethodName isNil or: [ exampleMethodName trimBoth isEmpty ])
		ifTrue: [ ^ aBlock
				value: (GtLMissingArgumentDomainObject new
						arguments: self;
						missingArgument: 'exampleMethodName') ]
]
