Class {
	#name : 'GtLGrugToolForLepiterSnippetsCreate',
	#superclass : 'GtLAbstractMagritteFunctionTool',
	#instVars : [
		'database'
	],
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'accessing' }
GtLGrugToolForLepiterSnippetsCreate >> database [
	^ database
]

{ #category : 'accessing' }
GtLGrugToolForLepiterSnippetsCreate >> database: anObject [
	database := anObject
]

{ #category : 'as yet unclassified' }
GtLGrugToolForLepiterSnippetsCreate >> description [
	^ 'Creates new Lepiter snippets on the page with the given page uid.

Example JSON arguments:
{
  "pageUid": "UUID",
  "snippets": [
    {"TextSnippet": {"depth": 0, "snippetText": "Notes"}},
    {"PharoSnippet": {"depth": 1, "pharoCode": "Transcript show: 1"}},
    {"ExampleSnippet": {"depth": 1, "exampleClassName": "MyExamples", "exampleMethodName": "exampleMethod"}}
  ]
}

Supported snippet types are: text, pharo, example.

A snippet goes to the top level of the page by default, or at depth n to the last snippet at depth n - 1 when depth is set.

Example JSON response:
{
  "status": "created",
  "pageUid": "UUID",
  "snippets": [
    {"snippetUid": "UUID"}
  ]
}'
]

{ #category : 'as yet unclassified' }
GtLGrugToolForLepiterSnippetsCreate >> initialize [
	database := LeDatabasesRegistry defaultLogicalDatabase.
]

{ #category : 'as yet unclassified' }
GtLGrugToolForLepiterSnippetsCreate >> name [
	^ 'createLepiterSnippets'
]

{ #category : 'as yet unclassified' }
GtLGrugToolForLepiterSnippetsCreate >> pageUidDescription [
	<magritteDescription>

	^ MAStringDescription new
		label: 'Page uid';
		accessor: #pageUid;
		beRequired
]

{ #category : 'private' }
GtLGrugToolForLepiterSnippetsCreate >> privatePerformToolCall: aToolCall inContext: anExecutionContext [
	| args snippets pageUid pageUidString page level builder snippetResults |
	args := aToolCall arguments ifNil: [ Dictionary new ].
	pageUidString := args
			at: 'pageUid'
			ifAbsent: [ ^ GtLMissingArgumentDomainObject new
					arguments: args;
					missingArgument: 'pageUid' ].
	snippets := args
			at: 'snippets'
			ifAbsent: [ ^ GtLMissingArgumentDomainObject new
					arguments: args;
					missingArgument: 'snippets' ].

	pageUid := [ UUID fromString36: pageUidString ]
			on: Error
			do: [ :error | 
				^ GtLExceptionDomainObject new
					freeze: error;
					errorReason: 'Invalid page uid' ].

	page := database
			pageWithID: pageUid
			ifAbsent: [ ^ GtLProblemDomainObject new
					description: 'Could not locate page with id ' , pageUid asString ].

	snippets do: [ :s | s validateArgumentsAndOnError: [ :e | ^ e ] ].

	level := (snippets
			at: 1
			ifAbsent: [ ^ GtLMissingArgumentDomainObject new
					arguments: args;
					missingArgument: 'snippets' ]) depth.

	builder := GtLGrugLepiterSnippetTreeBuilder new.

	level > 0
		ifTrue: [ | last nodes |
			page children isEmpty
				ifFalse: [ last := page children last.
					page removeSnippet: last.
					nodes := OrderedCollection new.
					last
						withAllChildrenAndDepthsDepthFirstDo: [ :each :depth | nodes add: each -> depth ].
					nodes
						do: [ :each | each value > 0 ifTrue: [ each key parent children removeSnippet: each key ] ].
					nodes do: [ :each | builder add: each key at: each value ] ] ].

	snippetResults := OrderedCollection new.

	snippets
		do: [ :s | 
			| snippet |
			snippet := s buildSnippetFor: self.
			snippetResults add: (GtLGrugLepiterSnippetDomainObject new snippet: snippet).
			builder add: snippet at: s depth ].

	builder build do: [ :s | page addSnippet: s ].

	snippetResults do: [ :s | s snippetUid: s snippet uidString ].

	^ GtLGrugLepiterSnippetsCreateDomainObject new
		status: 'created';
		pageUid: pageUid asString;
		snippets: snippetResults
]

{ #category : 'magritte descriptions' }
GtLGrugToolForLepiterSnippetsCreate >> snippetsDescription [
	<magritteDescription>
	^ MAToManyRelationDescription new
		label: 'Snippets';
		accessor: #snippets;
		classes: {GtLGrugLepiterTextSnippetCreationRequest.
				GtLGrugLepiterPharoSnippetCreationRequest.
				GtLGrugLepiterPythonSnippetCreationRequest.
				GtLGrugLepiterShellSnippetCreationRequest.
				GtLGrugLepiterExampleSnippetCreationRequest.
				GtLGrugLepiterPictureSnippetCreationRequest};
		useExplicitContainerForChildren;
		beRequired
]
