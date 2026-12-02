"
Examples for GtLGrugToolForLepiterSnippetsCreate, the redesign of GtLToolForLepiterSnippetsCreate.

The examples cover:
- the happy path of creating a single snippet, several snippet types, and a nested tree given by explicit depths
- appending children to an already existing top level snippet, at depth 1 and one level deeper, without touching the other
  top level branches
- insertion before a top level or nested snippet through beforeSnippetUid, including inserting a whole tree, keeping the
  target and its subtree in place, and leaving the page unchanged when the target uid or a snippet payload is invalid
- a first snippet below the top level, which defines the base of the tree
- the depth defaulting to zero, and skipping missing levels within one call
- argument validation: missing pageUid and snippets, unparseable or unknown page uid, empty snippet payloads, unknown snippet type
- the guarantee that an invalid snippet leaves the page untouched
- the LLM serialization of the resulting domain object

When the tool rebuilds a tree to append a snippet below an existing one, or to insert snippets before an existing one, it
detaches the children of that tree from their parents before it seeds GtLGrugLepiterSnippetTreeBuilder. The builder appends
a child to its parent, so an attached child would be appended a second time, and the database would reject the second
registration of the same UID. See GtLGrugLepiterSnippetTreeBuilderExamples for the constraint and for the wanted behaviour.
"
Class {
	#name : 'GtLGrugToolForLepiterSnippetsCreateExamples',
	#superclass : 'GtLAbstractMagritteFunctionToolExamples',
	#instVars : [
		'logicalDatabase'
	],
	#category : 'Gt4Grug-Examples',
	#package : 'Gt4Grug-Examples'
}

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> appendAtDeeperLevelAddsNestedChild [
	"Append a snippet one level deeper than the deepest existing snippet.
	The new snippet becomes the child of the last child. The tool rebuilds the tree in the same way as
	GtLGrugToolForLepiterSnippetsCreateExamples>>#appendUnderExistingChildAddsLastChild, so the same detaching step
	keeps every snippet registered in the database only once."

	<gtExample>
	<return: #GtLFunctionToolCall>
	| tool page firstCall secondCall root child |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	firstCall := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'a'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 1.
												'snippetText' -> 'b'} asDictionary} asDictionary}} asDictionary.
	self assert: page children size equals: 1.

	secondCall := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 2.
												'snippetText' -> 'c'} asDictionary} asDictionary}} asDictionary.

	self assert: page children size equals: 1.
	root := page children first.
	self assert: root children size equals: 1.
	child := root children first.
	self assert: child string asString equals: 'b'.
	self
		assert: (child children collect: [ :each | each string asString ]) asArray
		equals: #('c').
	self
		assert: child children last uidString
		equals: secondCall result targetObject snippets first snippetUid.
	^ secondCall
]

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> appendUnderExistingChildAddsLastChild [
	"Append a snippet at depth 1 when the last top level snippet has children already.
	The new snippet becomes the last child of that snippet, and each snippet is registered in the database one time.
	The tool rebuilds the tree as follows: it takes the last top level snippet out of the page, detaches its children from
their parents, and sends the detached tree to the builder again. Without that detaching step, the builder appends each
child to its parent a second time, and the database rejects the second registration of the same UID."

	<gtExample>
	<return: #GtLFunctionToolCall>
	| tool page firstCall secondCall root |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	firstCall := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'a'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 1.
												'snippetText' -> 'b'} asDictionary} asDictionary}} asDictionary.
	self assert: page children size equals: 1.

	secondCall := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 1.
												'snippetText' -> 'c'} asDictionary} asDictionary}} asDictionary.

	self assert: page children size equals: 1.
	root := page children first.
	self assert: root string asString equals: 'a'.
	self
		assert: (root children collect: [ :each | each string asString ]) asArray
		equals: #('b' 'c').
	self
		assert: root children last uidString
		equals: secondCall result targetObject snippets first snippetUid.
	^ secondCall
]

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> appendUnderExistingChildKeepsTheOtherBranches [
	"Appending a snippet below the last top level snippet rebuilds that snippet only. Every other top level snippet keeps its
	own children."

	<gtExample>
	<return: #GtLFunctionToolCall>
	| tool page firstCall secondCall |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	firstCall := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'a'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 1.
												'snippetText' -> 'b'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'x'} asDictionary} asDictionary}} asDictionary.
	self assert: page children size equals: 2.

	secondCall := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 1.
												'snippetText' -> 'c'} asDictionary} asDictionary}} asDictionary.

	self assert: page children size equals: 2.
	self
		assert: (page children collect: [ :each | each string asString ]) asArray
		equals: #('a' 'x').
	self
		assert: (page children first children collect: [ :each | each string asString ]) asArray
		equals: #('b').
	self
		assert: (page children last children collect: [ :each | each string asString ]) asArray
		equals: #('c').
	^ secondCall
]

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> callStartingBelowTopLevelStartsAtThatDepth [
	"When the first snippet of a call has a depth greater than 0 and the page has no snippet that can be its parent, the
	first snippet defines the base of the tree and becomes a root. A later snippet at the same depth is its sibling, not
	its child. See GtLGrugLepiterSnippetTreeBuilderExamples>>#baseIsTheFirstDepth."

	<gtExample>
	<return: #GtLFunctionToolCall>
	| tool page call targetObject |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 1.
												'snippetText' -> 'b'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 1.
												'snippetText' -> 'c'} asDictionary} asDictionary}} asDictionary.
	targetObject := call result targetObject.

	self assert: targetObject status equals: 'created'.
	self assert: targetObject snippets size equals: 2.
	self assert: page children size equals: 2.
	self
		assert: (page children collect: [ :each | each string asString ]) asArray
		equals: #('b' 'c').
	self assert: page children first children isEmpty.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> createdSnippetDataViewSerialization [
	"The created snippet result serializes to the documented LLM data keys."

	<gtExample>
	| call domainObject compositeView dataBlock jsonData |
	call := self successfulSnippetCreate.
	domainObject := call result targetObject.
	compositeView := domainObject llmDataViewsFor: GtLDataView new.
	self assert: compositeView dataViews size equals: 1.
	dataBlock := compositeView serializeToLlmPrimiteData.
	self assertDataBlockHasOnlyJsonData: dataBlock.
	jsonData := dataBlock llmJsonData.
	self assertJsonData: jsonData hasExpectedKeys: #(#pageUid #status #snippets).
	self assert: (jsonData at: #status) equals: 'created'.
	self assert: (jsonData at: #pageUid) equals: domainObject pageUid.
	self
		assert: ((jsonData at: #snippets) first at: #snippetUid)
		equals: domainObject snippets first snippetUid.
	^ dataBlock
]

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> creationErrorsLeaveThePageUnchanged [
	"When any snippet is invalid, no snippet is added to the page."

	<gtExample>
	<return: #GtLFunctionToolCall>
	| call targetObject tool page |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'valid'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> ''} asDictionary} asDictionary}} asDictionary.
	targetObject := call result targetObject.

	self
		assertMissingArgument: targetObject
		withArgumentName: 'snippetText'
		errorMessage: 'Missing argument called snippetText'.
	self assert: page children isEmpty.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> defaultSnippetDepthIsZero [
	"A snippet without an explicit depth becomes a top level snippet."

	<gtExample>
	<return: #GtLFunctionToolCall>
	| call tool page snippet |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'TextSnippet' -> {'snippetText' -> 'No depth given'} asDictionary}
									asDictionary}} asDictionary.

	self assert: page children size equals: 1.
	snippet := page children first.
	self assert: snippet string asString equals: 'No depth given'.
	self assert: snippet children isEmpty.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> depthJumpSkipsMissingLevels [
	"A depth jump inside a single call, e.g. depth 0 followed by depth 2, is accepted and the snippet is attached
	to the deepest available parent, so the missing level is skipped.
	This documents the current depth semantics, and is useful when debugging the issue examples."

	<gtExample>
	<return: #GtLFunctionToolCall>
	| call targetObject tool page root child |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'a'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 2.
												'snippetText' -> 'c'} asDictionary} asDictionary}} asDictionary.
	targetObject := call result targetObject.

	self assert: targetObject status equals: 'created'.
	self assert: targetObject snippets size equals: 2.

	self assert: page children size equals: 1.
	root := page children first.
	self assert: root string asString equals: 'a'.
	self assert: root children size equals: 1.
	child := root children first.
	self assert: child string asString equals: 'c'.
	self assert: child children isEmpty.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> emptyPythonCode [
	"A PythonSnippet without code is rejected and does not change the page."

	<gtExample>
	| call targetObject tool page |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'PythonSnippet'
										-> {'depth' -> 0.
												'pythonCode' -> ''} asDictionary} asDictionary}} asDictionary.
	targetObject := call result targetObject.

	self
		assertMissingArgument: targetObject
		withArgumentName: 'snippetText'
		errorMessage: 'Missing argument called snippetText'.
	self assert: page children isEmpty.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> emptyShellCode [
	"A ShellSnippet without code is rejected and does not change the page."

	<gtExample>
	| call targetObject tool page |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'ShellSnippet'
										-> {'depth' -> 0.
												'shellCode' -> ''} asDictionary} asDictionary}} asDictionary.
	targetObject := call result targetObject.

	self
		assertMissingArgument: targetObject
		withArgumentName: 'snippetText'
		errorMessage: 'Missing argument called snippetText'.
	self assert: page children isEmpty.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> emptySnippetText [
	"A TextSnippet without text is rejected."

	<gtExample>
	<return: #GtLFunctionToolCall>
	| call tool page |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.
	call := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> ''} asDictionary} asDictionary}} asDictionary.
	self
		assertMissingArgument: call result targetObject
		withArgumentName: 'snippetText'
		errorMessage: 'Missing argument called snippetText'.
	self assert: page children isEmpty.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> existingPictureAttachmentIsNotCopied [
	"A picture URL already in attachments is kept as is."

	<gtExample>
	<return: #GtLFunctionToolCall>
	| call pictureSnippet targetObject tool page attachmentUrl |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.
	attachmentUrl := 'attachments/already-stored-picture.png'.

	call := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'PictureSnippet'
										-> {'depth' -> 0.
												'urlString' -> attachmentUrl} asDictionary} asDictionary}}
					asDictionary.
	targetObject := call result targetObject.
	pictureSnippet := page children first.

	self assert: pictureSnippet urlString equals: attachmentUrl.
	^ call
]

{ #category : 'examples - before snippet' }
GtLGrugToolForLepiterSnippetsCreateExamples >> insertBeforeFirstSnippet [
	"Inserting before the first snippet makes the new snippet the first one on the page."

	<gtExample>
	<return: #GtLFunctionToolCall>
	| tool page firstCall secondCall targetUid |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	firstCall := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'a'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'b'} asDictionary} asDictionary}} asDictionary.
	targetUid := page children first uidString.

	secondCall := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'beforeSnippetUid' -> targetUid.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'new'} asDictionary} asDictionary}} asDictionary.

	self
		assert: (page children collect: [ :each | each string asString ]) asArray
		equals: #('new' 'a' 'b').
	self assert: page children second uidString equals: targetUid.
	^ secondCall
]

{ #category : 'examples - before snippet' }
GtLGrugToolForLepiterSnippetsCreateExamples >> insertBeforeNestedSnippet [
	"When the target is nested, only its top level branch is rebuilt.
	The new snippet is a child of the target's parent, the target follows it with its own subtree,
	and the following top level snippet stays in place."

	<gtExample>
	<return: #GtLFunctionToolCall>
	| tool page firstCall secondCall targetUid root |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	firstCall := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'a'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 1.
												'snippetText' -> 'b'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 2.
												'snippetText' -> 'c'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 1.
												'snippetText' -> 'd'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'x'} asDictionary} asDictionary}} asDictionary.
	targetUid := page children first children second uidString.

	secondCall := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'beforeSnippetUid' -> targetUid.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 1.
												'snippetText' -> 'new'} asDictionary} asDictionary}} asDictionary.

	self assert: page children size equals: 2.
	self
		assert: (page children collect: [ :each | each string asString ]) asArray
		equals: #('a' 'x').
	root := page children first.
	self
		assert: (root children collect: [ :each | each string asString ]) asArray
		equals: #('b' 'new' 'd').
	self assert: root children third uidString equals: targetUid.
	self
		assert: (root children first children collect: [ :each | each string asString ]) asArray
		equals: #('c').
	self
		assert: root children second uidString
		equals: secondCall result targetObject snippets first snippetUid.
	^ secondCall
]

{ #category : 'examples - before snippet' }
GtLGrugToolForLepiterSnippetsCreateExamples >> insertBeforeNestedSnippetWithChildren [
	"Inserting before a nested snippet keeps the target's children below the target."

	<gtExample>
	<return: #GtLFunctionToolCall>
	| tool page firstCall secondCall targetUid root |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	firstCall := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'a'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 1.
												'snippetText' -> 'b'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 2.
												'snippetText' -> 'b child'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 1.
												'snippetText' -> 'd'} asDictionary} asDictionary}} asDictionary.
	targetUid := page children first children first uidString.

	secondCall := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'beforeSnippetUid' -> targetUid.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 1.
												'snippetText' -> 'new'} asDictionary} asDictionary}} asDictionary.

	self assert: page children size equals: 1.
	root := page children first.
	self
		assert: (root children collect: [ :each | each string asString ]) asArray
		equals: #('new' 'b' 'd').
	self assert: root children second uidString equals: targetUid.
	self
		assert: (root children second children collect: [ :each | each string asString ])
				asArray
		equals: #('b child').
	^ secondCall
]

{ #category : 'examples - before snippet' }
GtLGrugToolForLepiterSnippetsCreateExamples >> insertBeforeSnippetErrorLeavesPageUnchanged [
	"Snippet payload validation also applies when beforeSnippetUid is present.
	An invalid payload does not rebuild or otherwise change the target's page."

	<gtExample>
	<return: #GtLFunctionToolCall>
	| tool page firstCall call targetObject originalUids |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	firstCall := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'a'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 1.
												'snippetText' -> 'a child'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'b'} asDictionary} asDictionary}} asDictionary.
	originalUids := page children collect: [ :each | each uidString ].

	call := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'beforeSnippetUid' -> page children second uidString.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> ''} asDictionary} asDictionary}} asDictionary.
	targetObject := call result targetObject.

	self
		assertMissingArgument: targetObject
		withArgumentName: 'snippetText'
		errorMessage: 'Missing argument called snippetText'.
	self
		assert: (page children collect: [ :each | each string asString ]) asArray
		equals: #('a' 'b').
	self
		assert: (page children collect: [ :each | each uidString ]) asArray
		equals: originalUids asArray.
	self
		assert: (page children first children collect: [ :each | each string asString ]) asArray
		equals: #('a child').
	^ call
]

{ #category : 'examples - before snippet' }
GtLGrugToolForLepiterSnippetsCreateExamples >> insertBeforeTopLevelSnippet [
	"Insert a new top level snippet before an existing top level snippet.
	The target snippet stays after the new snippet, and the snippets following the target are not touched."

	<gtExample>
	<return: #GtLFunctionToolCall>
	| tool page firstCall secondCall targetUid |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	firstCall := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'a'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'b'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'c'} asDictionary} asDictionary}} asDictionary.
	targetUid := page children second uidString.

	secondCall := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'beforeSnippetUid' -> targetUid.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'new'} asDictionary} asDictionary}} asDictionary.

	self
		assert: (page children collect: [ :each | each string asString ]) asArray
		equals: #('a' 'new' 'b' 'c').
	self assert: page children third uidString equals: targetUid.
	self
		assert: page children second uidString
		equals: secondCall result targetObject snippets first snippetUid.
	^ secondCall
]

{ #category : 'examples - before snippet' }
GtLGrugToolForLepiterSnippetsCreateExamples >> insertChildBeforeNestedSnippet [
	"The depth of an inserted snippet is relative to the target's top level branch, just like in an append call.
	A depth one level below the target's depth makes the new snippet the last child of the target's preceding sibling."

	<gtExample>
	<return: #GtLFunctionToolCall>
	| tool page firstCall secondCall root |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	firstCall := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'a'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 1.
												'snippetText' -> 'b'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 1.
												'snippetText' -> 'd'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'x'} asDictionary} asDictionary}} asDictionary.

	secondCall := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'beforeSnippetUid' -> page children first children second uidString.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 2.
												'snippetText' -> 'new child'} asDictionary} asDictionary}}
					asDictionary.

	self assert: page children size equals: 2.
	root := page children first.
	self
		assert: (root children collect: [ :each | each string asString ]) asArray
		equals: #('b' 'd').
	self
		assert: (root children first children collect: [ :each | each string asString ]) asArray
		equals: #('new child').
	^ secondCall
]

{ #category : 'examples - before snippet' }
GtLGrugToolForLepiterSnippetsCreateExamples >> insertChildBeforeTopLevelSnippet [
	"A snippet with depth 1 inserted before a top level target becomes a child of the preceding top level snippet.
	The preceding branch keeps its existing children, and the target remains the next top level snippet."

	<gtExample>
	<return: #GtLFunctionToolCall>
	| tool page firstCall secondCall targetUid root |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	firstCall := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'a'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 1.
												'snippetText' -> 'a child'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'b'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'c'} asDictionary} asDictionary}} asDictionary.
	targetUid := page children second uidString.

	secondCall := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'beforeSnippetUid' -> targetUid.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 1.
												'snippetText' -> 'new child'} asDictionary} asDictionary}}
					asDictionary.

	self assert: page children size equals: 3.
	self
		assert: (page children collect: [ :each | each string asString ]) asArray
		equals: #('a' 'b' 'c').
	root := page children first.
	self
		assert: (root children collect: [ :each | each string asString ]) asArray
		equals: #('a child' 'new child').
	self assert: page children second uidString equals: targetUid.
	self
		assert: root children second uidString
		equals: secondCall result targetObject snippets first snippetUid.
	^ secondCall
]

{ #category : 'examples - before snippet' }
GtLGrugToolForLepiterSnippetsCreateExamples >> insertTreeBeforeTopLevelSnippet [
	"A whole tree can be inserted before a top level snippet.
	The new snippets keep their relative depths, and the target keeps its own children."

	<gtExample>
	<return: #GtLFunctionToolCall>
	| tool page firstCall secondCall root targetUid |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	firstCall := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'a'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'b'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 1.
												'snippetText' -> 'b child'} asDictionary} asDictionary}}
					asDictionary.
	targetUid := page children second uidString.

	secondCall := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'beforeSnippetUid' -> targetUid.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'new'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 1.
												'snippetText' -> 'new child'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'new sibling'} asDictionary} asDictionary}}
					asDictionary.

	self assert: page children size equals: 4.
	self
		assert: (page children collect: [ :each | each string asString ]) asArray
		equals: #('a' 'new' 'new sibling' 'b').
	root := page children second.
	self
		assert: (root children collect: [ :each | each string asString ]) asArray
		equals: #('new child').
	self assert: page children fourth uidString equals: targetUid.
	self
		assert: (page children fourth children collect: [ :each | each string asString ])
				asArray
		equals: #('b child').
	^ secondCall
]

{ #category : 'examples - before snippet' }
GtLGrugToolForLepiterSnippetsCreateExamples >> invalidBeforeSnippetUid [
	"The target snippet uid has to be parseable as a snippet uid."

	<gtExample>
	<return: #GtLFunctionToolCall>
	| tool page call targetObject |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'beforeSnippetUid' -> '!!!'.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'new'} asDictionary} asDictionary}} asDictionary.
	targetObject := call result targetObject.

	self assert: (targetObject isKindOf: GtLExceptionDomainObject).
	self assert: targetObject errorReason equals: 'Invalid snippet uid'.
	self assert: page children isEmpty.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> invalidPageUid [
	"The page uid has to be parseable as a uid."

	<gtExample>
	| call targetObject |
	call := self
			executeTool: self toolOnLogicalDatabase
			withArguments: {'pageUid' -> '!!!'.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'New snippet'} asDictionary} asDictionary}}
					asDictionary.
	targetObject := call result targetObject.
	self assert: (targetObject isKindOf: GtLExceptionDomainObject).
	self assert: targetObject errorReason equals: 'Invalid page uid'.
	^ call
]

{ #category : 'private' }
GtLGrugToolForLepiterSnippetsCreateExamples >> logicalDatabase [
	<gtExample>
	^ logicalDatabase
		ifNil: [ | db |
			db := LeExplicitlyAttachedLinksExamples new primaryDatabase.
			logicalDatabase := LeLogicalDatabase new primaryDB: db.
			self assert: logicalDatabase primaryDB equals: db.
			logicalDatabase ]
]

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> missingExampleClassName [
	"An ExampleSnippet without the example class name does not match the argument schema."

	<gtExample>
	| call tool page |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.
	call := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'ExampleSnippet'
										-> {'depth' -> 0.
												'exampleMethodName' -> 'logicalDatabase'} asDictionary} asDictionary}}
					asDictionary.
	self
		assertJSONSchemaValidationError: call result targetObject
		withPath: #('snippets' 1)
		errorMessage: '@[snippets/1] anyOf expected'.
	self assert: page children isEmpty.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> missingPageUid [
	"The page uid is required by the tool."

	<gtExample>
	| call |
	call := self
			executeTool: self toolOnLogicalDatabase
			withArguments: {'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'New snippet'} asDictionary} asDictionary}}
					asDictionary.
	self
		assertMissingRequiredProperties: call result targetObject
		withPropertyNames: #('pageUid')
		path: #(nil)
		errorMessage: 'required properties missing [pageUid]'.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> missingPageUidAndSnippets [
	"Both arguments are required by the tool."

	<gtExample>
	| call |
	call := self
			executeTool: self toolOnLogicalDatabase
			withArguments: Dictionary new.
	self
		assertMissingRequiredProperties: call result targetObject
		withPropertyNames: #('pageUid' 'snippets')
		path: #(nil)
		errorMessage: 'required properties missing [pageUid, snippets]'.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> missingPharoCode [
	"A PharoSnippet without code does not match the argument schema."

	<gtExample>
	| call tool page |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.
	call := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'PharoSnippet' -> {'depth' -> 0} asDictionary} asDictionary}}
					asDictionary.
	self
		assertJSONSchemaValidationError: call result targetObject
		withPath: #('snippets' 1)
		errorMessage: '@[snippets/1] anyOf expected'.
	self assert: page children isEmpty.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> missingPictureUrlString [
	"A PictureSnippet without a URL is rejected and does not change the page."

	<gtExample>
	| call targetObject tool page |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'PictureSnippet'
										-> {'depth' -> 0.
												'urlString' -> ''} asDictionary} asDictionary}} asDictionary.
	targetObject := call result targetObject.

	self
		assertMissingArgument: targetObject
		withArgumentName: 'urlString'
		errorMessage: 'Missing argument called urlString'.
	self assert: page children isEmpty.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> missingSnippets [
	"The snippets are required by the tool."

	<gtExample>
	| call |
	call := self
			executeTool: self toolOnLogicalDatabase
			withArguments: {'pageUid' -> self pageInLogicalDatabase uidString} asDictionary.
	self
		assertMissingRequiredProperties: call result targetObject
		withPropertyNames: #('snippets')
		path: #(nil)
		errorMessage: 'required properties missing [snippets]'.
	^ call
]

{ #category : 'private' }
GtLGrugToolForLepiterSnippetsCreateExamples >> pageInLogicalDatabase [
	<gtExample>
	| logicalDB page |
	logicalDB := self logicalDatabase.
	page := logicalDB primaryDB pageBuilder
			title: 'Snippet Page';
			add.
	self assert: page isNotNil.
	^ page
]

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> successfulMultipleSnippetTypesCreate [
	"Create one snippet of each type supported by this tool in a single call."

	<gtExample>
	<return: #GtLFunctionToolCall>
	| call targetObject tool page |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'Text snippet'} asDictionary} asDictionary.
								{'PharoSnippet'
										-> {'depth' -> 0.
												'pharoCode' -> 'Transcript show: 1'} asDictionary} asDictionary.
								{'PythonSnippet'
										-> {'depth' -> 0.
												'pythonCode' -> 'print(1)'} asDictionary} asDictionary.
								{'ShellSnippet'
										-> {'depth' -> 0.
												'shellCode' -> 'pwd'} asDictionary} asDictionary.
								{'ExampleSnippet'
										-> {'depth' -> 0.
												'exampleClassName' -> 'GtLGrugToolForLepiterSnippetsCreateExamples'.
												'exampleMethodName' -> 'logicalDatabase'} asDictionary} asDictionary.
								{'PictureSnippet'
										-> {'depth' -> 0.
												'urlString' -> 'https://example.com/picture.png'.
												'caption' -> 'Picture snippet'.
												'previewHeight' -> 200} asDictionary} asDictionary}} asDictionary.
	targetObject := call result targetObject.

	self assert: (targetObject isKindOf: GtLGrugLepiterSnippetsCreateDomainObject).
	self assert: targetObject status equals: 'created'.
	self assert: targetObject snippets size equals: 6.
	self
		assert: (targetObject snippets allSatisfy: [ :each | each snippetUid isNotNil ]).

	self assert: page children size equals: 6.
	self assert: (page children at: 1) class equals: LeTextSnippet.
	self assert: (page children at: 2) class equals: LePharoSnippet.
	self assert: (page children at: 3) class equals: LePythonSnippet.
	self assert: (page children at: 4) class equals: LeShellScriptSnippet.
	self assert: (page children at: 5) class equals: LeExampleSnippet.
	self assert: (page children at: 6) class equals: LePictureSnippet.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> successfulNestedCreated [
	<gtExample>
	| call tool page snippets |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	snippets := {{'TextSnippet'
					-> {'depth' -> 0.
							'snippetText' -> 'a'} asDictionary} asDictionary.
			{'TextSnippet'
					-> {'depth' -> 1.
							'snippetText' -> 'b'} asDictionary} asDictionary.
			{'TextSnippet'
					-> {'depth' -> 2.
							'snippetText' -> 'c'} asDictionary} asDictionary.
			{'TextSnippet'
					-> {'depth' -> 1.
							'snippetText' -> 'd'} asDictionary} asDictionary}.

	call := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets' -> snippets} asDictionary.

	^ call
]

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> successfulNestedUnderExistingSnippet [
	"Append a child snippet to the existing top level snippet through a second call."

	<gtExample>
	<return: #GtLFunctionToolCall>
	| tool page firstCall secondCall parent child |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	firstCall := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'a'} asDictionary} asDictionary}} asDictionary.
	self assert: page children size equals: 1.

	secondCall := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 1.
												'snippetText' -> 'b'} asDictionary} asDictionary}} asDictionary.

	self assert: page children size equals: 1.
	parent := page children first.
	self assert: parent string asString equals: 'a'.
	self assert: parent children size equals: 1.
	child := parent children first.
	self assert: child string asString equals: 'b'.
	self
		assert: child uidString
		equals: secondCall result targetObject snippets first snippetUid.
	^ secondCall
]

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> successfulPictureSnippetCreate [
	"Create a single PictureSnippet with a URL, caption and preview height."

	<gtExample>
	<return: #GtLFunctionToolCall>
	| call targetObject tool page snippet |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'PictureSnippet'
										-> {'depth' -> 0.
												'urlString' -> 'https://example.com/picture.png'.
												'caption' -> 'An example picture'.
												'previewHeight' -> 200} asDictionary} asDictionary}} asDictionary.
	targetObject := call result targetObject.

	self assert: (targetObject isKindOf: GtLGrugLepiterSnippetsCreateDomainObject).
	self assert: targetObject snippets size equals: 1.
	self assert: page children size equals: 1.
	snippet := page children first.
	self assert: (snippet isKindOf: LePictureSnippet).
	self assert: snippet urlString equals: 'https://example.com/picture.png'.
	self assert: snippet caption equals: 'An example picture'.
	self assert: snippet previewHeight equals: 200.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> successfulPythonSnippetCreate [
	"Create a single PythonSnippet with code."

	<gtExample>
	<return: #GtLFunctionToolCall>
	| call targetObject tool page snippet |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'PythonSnippet'
										-> {'depth' -> 0.
												'pythonCode' -> 'print(1)'} asDictionary} asDictionary}}
					asDictionary.
	targetObject := call result targetObject.

	self assert: (targetObject isKindOf: GtLGrugLepiterSnippetsCreateDomainObject).
	self assert: targetObject snippets size equals: 1.
	self assert: page children size equals: 1.
	snippet := page children first.
	self assert: (snippet isKindOf: LePythonSnippet).
	self assert: snippet code equals: 'print(1)'.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> successfulShellSnippetCreate [
	"Create a single ShellSnippet with code."

	<gtExample>
	<return: #GtLFunctionToolCall>
	| call targetObject tool page snippet |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'ShellSnippet'
										-> {'depth' -> 0.
												'shellCode' -> 'echo "Hello"'} asDictionary} asDictionary}}
					asDictionary.
	targetObject := call result targetObject.

	self assert: (targetObject isKindOf: GtLGrugLepiterSnippetsCreateDomainObject).
	self assert: targetObject snippets size equals: 1.
	self assert: page children size equals: 1.
	snippet := page children first.
	self assert: (snippet isKindOf: LeShellScriptSnippet).
	self assert: snippet code equals: 'echo "Hello"'.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> successfulSnippetCreate [
	"Create a single TextSnippet at the top level of a page."

	<gtExample>
	<return: #GtLFunctionToolCall>
	| call targetObject tool page snippet |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'New snippet text'} asDictionary} asDictionary}}
					asDictionary.
	targetObject := call result targetObject.

	self assert: (targetObject isKindOf: GtLGrugLepiterSnippetsCreateDomainObject).
	self assert: targetObject status equals: 'created'.
	self
		assert: targetObject pageUid
		equals: (UUID fromString36: page uidString) asString.
	self assert: targetObject snippets size equals: 1.
	self assert: targetObject snippets first snippetUid isNotNil.

	self assert: page children size equals: 1.
	snippet := page children first.
	self assert: (snippet isKindOf: LeTextSnippet).
	self assert: snippet string asString equals: 'New snippet text'.
	self assert: snippet uidString equals: targetObject snippets first snippetUid.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> successfulTreeCreate [
	"Create a nested tree of snippets in a single call by specifying depths."

	<gtExample>
	<return: #GtLFunctionToolCall>
	| call targetObject tool page root branch leaf sibling |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'a'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 1.
												'snippetText' -> 'b'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 2.
												'snippetText' -> 'c'} asDictionary} asDictionary.
								{'TextSnippet'
										-> {'depth' -> 1.
												'snippetText' -> 'd'} asDictionary} asDictionary}} asDictionary.
	targetObject := call result targetObject.

	self assert: targetObject snippets size equals: 4.

	self assert: page children size equals: 1.
	root := page children first.
	self assert: root string asString equals: 'a'.
	self assert: root children size equals: 2.

	branch := root children first.
	self assert: branch string asString equals: 'b'.
	self assert: branch children size equals: 1.
	leaf := branch children first.
	self assert: leaf string asString equals: 'c'.

	sibling := root children second.
	self assert: sibling string asString equals: 'd'.
	self assert: sibling children isEmpty.

	self assert: branch uidString equals: (targetObject snippets at: 2) snippetUid.
	self assert: sibling uidString equals: (targetObject snippets at: 4) snippetUid.
	^ call
]

{ #category : 'private' }
GtLGrugToolForLepiterSnippetsCreateExamples >> toolOnLogicalDatabase [
	<gtExample>
	| tool logicalDB |
	logicalDB := self logicalDatabase.
	tool := GtLGrugToolForLepiterSnippetsCreate new.
	tool database: logicalDB.
	self assert: tool database equals: logicalDB.
	^ tool
]

{ #category : 'examples - before snippet' }
GtLGrugToolForLepiterSnippetsCreateExamples >> unknownBeforeSnippetUid [
	"An unknown target snippet produces a problem domain object and leaves the page unchanged."

	<gtExample>
	<return: #GtLFunctionToolCall>
	| tool page call targetObject unknownUid |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.
	unknownUid := LeUID new uidString.

	call := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'beforeSnippetUid' -> unknownUid.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'new'} asDictionary} asDictionary}} asDictionary.
	targetObject := call result targetObject.

	self assert: (targetObject isKindOf: GtLProblemDomainObject).
	self
		assert: targetObject description
		equals: 'Could not locate snippet with id ' , unknownUid.
	self assert: page children isEmpty.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> unknownPageUid [
	"The page has to exist in the database."

	<gtExample>
	| call targetObject pageUid pageUidString |
	pageUidString := UUID new asString36.
	pageUid := UUID fromString36: pageUidString.
	call := self
			executeTool: self toolOnLogicalDatabase
			withArguments: {'pageUid' -> pageUidString.
					'snippets'
						-> {{'TextSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'New snippet'} asDictionary} asDictionary}}
					asDictionary.
	targetObject := call result targetObject.
	self assert: (targetObject isKindOf: GtLProblemDomainObject).
	self
		assert: targetObject description
		equals: 'Could not locate page with id ' , pageUid asString.
	^ call
]

{ #category : 'examples' }
GtLGrugToolForLepiterSnippetsCreateExamples >> unknownSnippetType [
	"An unknown snippet type label does not match the argument schema."

	<gtExample>
	| call tool page |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.
	call := self
			executeTool: tool
			withArguments: {'pageUid' -> page uidString.
					'snippets'
						-> {{'UnknownSnippet'
										-> {'depth' -> 0.
												'snippetText' -> 'New snippet'} asDictionary} asDictionary}}
					asDictionary.
	self
		assertJSONSchemaValidationError: call result targetObject
		withPath: #('snippets' 1)
		errorMessage: '@[snippets/1] anyOf expected'.
	self assert: page children isEmpty.
	^ call
]
