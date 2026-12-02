Class {
	#name : 'GtLGrugToolForLepiterSnippetsCreate',
	#superclass : 'GtLAbstractMagritteFunctionTool',
	#instVars : [
		'database'
	],
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'as yet unclassified' }
GtLGrugToolForLepiterSnippetsCreate >> beforeSnippetUidDescription [
	<magritteDescription>

	^ MAStringDescription new
		label: 'Before snippet uid';
		accessor: #beforeSnippetUid;
		beOptional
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

{ #category : 'private - execution' }
GtLGrugToolForLepiterSnippetsCreate >> privatePerformToolCall: aToolCall inContext: anExecutionContext [
	| args requests pageUid pageUidString page firstDepth treeBuilder results beforeUid beforeUidString targetDepth beforeSnippet insertIndex targetRoot previousRoot tailNodes |
	args := aToolCall arguments ifNil: [ Dictionary new ].
	pageUidString := args
			at: 'pageUid'
			ifAbsent: [ ^ GtLMissingArgumentDomainObject new
					arguments: args;
					missingArgument: 'pageUid' ].
	requests := args
			at: 'snippets'
			ifAbsent: [ ^ GtLMissingArgumentDomainObject new
					arguments: args;
					missingArgument: 'snippets' ].
	beforeUidString := args at: 'beforeSnippetUid' ifAbsent: [ nil ].

	pageUid := [ UUID fromString36: pageUidString ]
			on: Error
			do: [ :error | 
				^ GtLExceptionDomainObject new
					freeze: error;
					errorReason: 'Invalid page uid' ].

	beforeUid := [ beforeUidString
			ifNotNil: [ | uid |
				uid := LeUID new uidString: beforeUidString.
				uid uidString = beforeUidString
					ifFalse: [ ^ GtLExceptionDomainObject new errorReason: 'Invalid snippet uid' ].
				uid ] ]
			on: Error
			do: [ :error | 
				^ GtLExceptionDomainObject new
					freeze: error;
					errorReason: 'Invalid snippet uid' ].

	page := database
			pageWithID: pageUid
			ifAbsent: [ ^ GtLProblemDomainObject new
					description: 'Could not locate page with id ' , pageUid asString ].

	beforeSnippet := beforeUid
			ifNotNil: [ (page allChildrenSnippetsMatching: [ :aSnippet | aSnippet uid = beforeUid ])
					at: 1
					ifAbsent: [ ^ GtLProblemDomainObject new
							description: 'Could not locate snippet with id ' , beforeUidString ] ].

	requests do: [ :request | request validateArgumentsAndOnError: [ :e | ^ e ] ].

	firstDepth := (requests
			at: 1
			ifAbsent: [ ^ GtLMissingArgumentDomainObject new
					arguments: args;
					missingArgument: 'snippets' ]) depth.

	targetDepth := 0.
	page children isNotEmpty ifTrue: [ previousRoot := page children last ].
	targetRoot := beforeSnippet
			ifNotNil: [ | root |
				root := beforeSnippet.
				[ root parent isPage ]
					whileFalse: [ targetDepth := targetDepth + 1.
						root := root parent ].
				insertIndex := page children indexOf: root.
				previousRoot := insertIndex > 1
						ifTrue: [ page children at: insertIndex - 1 ].
				root ].

	treeBuilder := GtLGrugLepiterSnippetTreeBuilder new.

	tailNodes := OrderedCollection new.
	targetDepth > 0
		ifTrue: [ | nodes foundTarget |
			nodes := OrderedCollection new.
			foundTarget := false.
			page removeSnippet: targetRoot.
			targetRoot
				withAllChildrenAndDepthsDepthFirstDo: [ :each :depth | 
					each = beforeSnippet ifTrue: [ foundTarget := true ].
					foundTarget
						ifFalse: [ nodes add: each -> depth ]
						ifTrue: [ tailNodes add: each -> depth ] ].
			nodes
				do: [ :each | each value > 0 ifTrue: [ each key parent children removeSnippet: each key ] ].
			tailNodes
				do: [ :each | each value > 0 ifTrue: [ each key parent children removeSnippet: each key ] ].
			nodes do: [ :each | treeBuilder add: each key at: each value ] ]
		ifFalse: [ firstDepth > 0
				ifTrue: [ | nodes |
					previousRoot
						ifNotNil: [ page removeSnippet: previousRoot.
							insertIndex ifNotNil: [ insertIndex := insertIndex - 1 ].
							nodes := OrderedCollection new.
							previousRoot
								withAllChildrenAndDepthsDepthFirstDo: [ :each :depth | nodes add: each -> depth ].
							nodes
								do: [ :each | each value > 0 ifTrue: [ each key parent children removeSnippet: each key ] ].
							nodes do: [ :each | treeBuilder add: each key at: each value ] ] ] ].

	results := OrderedCollection new.

	requests
		do: [ :request | 
			| snippet |
			snippet := request buildSnippetFor: self.
			results add: (GtLGrugLepiterSnippetDomainObject new snippet: snippet).
			treeBuilder add: snippet at: request depth ].

	tailNodes do: [ :each | treeBuilder add: each key at: each value ].

	treeBuilder build
		do: [ :snippet | 
			insertIndex
				ifNil: [ page addSnippet: snippet ]
				ifNotNil: [ page addSnippet: snippet beforeIndex: insertIndex.
					insertIndex := insertIndex + 1 ] ].

	results do: [ :result | result snippetUid: result snippet uidString ].

	^ GtLGrugLepiterSnippetsCreateDomainObject new
		status: 'created';
		pageUid: pageUid asString;
		snippets: results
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
