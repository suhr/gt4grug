Class {
	#name : 'GtLGrugToolForLepiterSnippetsCreate',
	#superclass : 'GtLAbstractMagritteFunctionTool',
	#instVars : [
		'database'
	],
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'private - arguments' }
GtLGrugToolForLepiterSnippetsCreate >> beforeSnippetUid: beforeUidString ifError: anErrorBlock [
	^ [ | uid |
	uid := LeUID new uidString: beforeUidString.
	uid uidString = beforeUidString
		ifFalse: [ ^ anErrorBlock
				value: (GtLExceptionDomainObject new errorReason: 'Invalid snippet uid') ].
	uid ]
		on: Error
		do: [ :anError | 
			anErrorBlock
				value: (GtLExceptionDomainObject new
						freeze: anError;
						errorReason: 'Invalid snippet uid';
						yourself) ]
]

{ #category : 'as yet unclassified' }
GtLGrugToolForLepiterSnippetsCreate >> beforeSnippetUidDescription [
	<magritteDescription>

	^ MAStringDescription new
		label: 'Before snippet uid';
		accessor: #beforeSnippetUid;
		beOptional
]

{ #category : 'private - resolving' }
GtLGrugToolForLepiterSnippetsCreate >> beforeSnippetWithUIDString: beforeUidString in: page ifError: anErrorBlock [
	| beforeUid |
	beforeUidString ifNil: [ ^ nil ].
	beforeUid := self
			beforeSnippetUid: beforeUidString
			ifError: [ :anError | ^ anErrorBlock value: anError ].
	^ (page allChildrenSnippetsMatching: [ :aSnippet | aSnippet uid = beforeUid ])
		at: 1
		ifAbsent: [ anErrorBlock
				value: (GtLProblemDomainObject new
						description: 'Could not locate snippet with id ' , beforeUidString;
						yourself) ]
]

{ #category : 'accessing' }
GtLGrugToolForLepiterSnippetsCreate >> database [
	^ database
]

{ #category : 'accessing' }
GtLGrugToolForLepiterSnippetsCreate >> database: anObject [
	database := anObject
]

{ #category : 'accessing' }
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

Set beforeSnippetUid to insert the new snippets before an existing snippet instead of appending them.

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

{ #category : 'private - arguments' }
GtLGrugToolForLepiterSnippetsCreate >> missingArgument: aString in: args [
	^ GtLMissingArgumentDomainObject new
		arguments: args;
		missingArgument: aString;
		yourself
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

{ #category : 'private - arguments' }
GtLGrugToolForLepiterSnippetsCreate >> pageUidFromArguments: args ifError: anErrorBlock [
	| pageUidString |
	pageUidString := args
			at: 'pageUid'
			ifAbsent: [ ^ anErrorBlock value: (self missingArgument: 'pageUid' in: args) ].
	^ [ UUID fromString36: pageUidString ]
		on: Error
		do: [ :error | 
			anErrorBlock
				value: (GtLExceptionDomainObject new
						freeze: error;
						errorReason: 'Invalid page uid';
						yourself) ]
]

{ #category : 'private - resolving' }
GtLGrugToolForLepiterSnippetsCreate >> pageWithID: pageUid ifError: anErrorBlock [
	^ database
		pageWithID: pageUid
		ifAbsent: [ anErrorBlock
				value: (GtLProblemDomainObject new
						description: 'Could not locate page with id ' , pageUid asString;
						yourself) ]
]

{ #category : 'private' }
GtLGrugToolForLepiterSnippetsCreate >> privatePerformToolCall: aToolCall inContext: anExecutionContext [
	| args requests pageUid beforeUidString page beforeSnippet snippetsWithDepths results |
	args := aToolCall arguments ifNil: [ Dictionary new ].
	pageUid := self pageUidFromArguments: args ifError: [ :anError | ^ anError ].
	requests := self
			snippetRequestsFromArguments: args
			ifError: [ :anError | ^ anError ].
	beforeUidString := args at: 'beforeSnippetUid' ifAbsent: [ nil ].
	page := self pageWithID: pageUid ifError: [ :anError | ^ anError ].
	beforeSnippet := self
			beforeSnippetWithUIDString: beforeUidString
			in: page
			ifError: [ :anError | ^ anError ].
	requests
		do: [ :aRequest | aRequest validateArgumentsAndOnError: [ :anError | ^ anError ] ].

	snippetsWithDepths := requests
			collect: [ :aRequest | (aRequest buildSnippetFor: self) -> aRequest depth ].
	(GtLGrugLepiterSnippetTreeInserter forPage: page)
		insert: snippetsWithDepths
		before: beforeSnippet.

	results := snippetsWithDepths
			collect: [ :each | 
				GtLGrugLepiterSnippetDomainObject new
					snippet: each key;
					snippetUid: each key uidString;
					yourself ].
	^ GtLGrugLepiterSnippetsCreateDomainObject new
		status: 'created';
		pageUid: pageUid asString;
		snippets: results;
		yourself
]

{ #category : 'private - arguments' }
GtLGrugToolForLepiterSnippetsCreate >> snippetRequestsFromArguments: args ifError: anErrorBlock [
	| requests |
	requests := args
			at: 'snippets'
			ifAbsent: [ ^ anErrorBlock value: (self missingArgument: 'snippets' in: args) ].
	requests isEmpty
		ifTrue: [ ^ anErrorBlock value: (self missingArgument: 'snippets' in: args) ].
	^ requests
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
