"
Inserts snippets with explicit depths into a Lepiter page.

The public operation is {{gtMethod:GtLGrugLepiterSnippetTreeInserter>>#insert:before:}}. It receives snippet -> depth associations and an optional existing snippet before which the new snippets are inserted. The details of detaching, rebuilding, and reattaching an affected top-level branch remain internal.

Existing descendants must be detached before they are added to {{gtClass:GtLGrugLepiterSnippetTreeBuilder}}, because the builder attaches children to their parents.
"
Class {
	#name : 'GtLGrugLepiterSnippetTreeInserter',
	#superclass : 'Object',
	#instVars : [
		'page'
	],
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'instance creation' }
GtLGrugLepiterSnippetTreeInserter class >> forPage: aLePage [
	^ self new
		page: aLePage;
		yourself
]

{ #category : 'inserting' }
GtLGrugLepiterSnippetTreeInserter >> insert: snippetDepthAssociations before: beforeSnippet [
	| treeBuilder insertionIndex tailNodes |
	treeBuilder := GtLGrugLepiterSnippetTreeBuilder new.
	tailNodes := #().
	beforeSnippet
		ifNil: [ self prepareAppend: snippetDepthAssociations using: treeBuilder ]
		ifNotNil: [ beforeSnippet parent isPage
				ifTrue: [ self
						prepareTopLevelInsertion: snippetDepthAssociations
						before: beforeSnippet
						using: treeBuilder.
					insertionIndex := page children indexOf: beforeSnippet ]
				ifFalse: [ insertionIndex := page children indexOf: beforeSnippet topBlock.
					tailNodes := self seedTreeAround: beforeSnippet using: treeBuilder ] ].

	treeBuilder addAll: snippetDepthAssociations.
	treeBuilder addAll: tailNodes.
	treeBuilder build
		do: [ :snippet | 
			insertionIndex
				ifNil: [ page addSnippet: snippet ]
				ifNotNil: [ page addSnippet: snippet beforeIndex: insertionIndex.
					insertionIndex := insertionIndex + 1 ] ]
]

{ #category : 'private - rebuilding' }
GtLGrugLepiterSnippetTreeInserter >> nodesByDetachingTree: aRoot [
	| nodes |
	page removeSnippet: aRoot.
	nodes := OrderedCollection new.
	aRoot
		withAllChildrenAndDepthsDepthFirstDo: [ :each :depth | nodes add: each -> depth ].
	nodes
		do: [ :each | each value > 0 ifTrue: [ each key parent children removeSnippet: each key ] ].
	^ nodes
]

{ #category : 'accessing' }
GtLGrugLepiterSnippetTreeInserter >> page: aLePage [
	page := aLePage
]

{ #category : 'private - preparing' }
GtLGrugLepiterSnippetTreeInserter >> prepareAppend: snippetDepthAssociations using: aTreeBuilder [
	(snippetDepthAssociations first value > 0 and: [ page children isNotEmpty ])
		ifTrue: [ aTreeBuilder addAll: (self nodesByDetachingTree: page children last) ]
]

{ #category : 'private - preparing' }
GtLGrugLepiterSnippetTreeInserter >> prepareTopLevelInsertion: snippetDepthAssociations before: beforeSnippet using: aTreeBuilder [
	(snippetDepthAssociations first value > 0
		and: [ beforeSnippet isFirstChild not ])
		ifTrue: [ aTreeBuilder
				addAll: (self nodesByDetachingTree: beforeSnippet previousSibling) ]
]

{ #category : 'private - rebuilding' }
GtLGrugLepiterSnippetTreeInserter >> seedTreeAround: beforeSnippet using: aTreeBuilder [
	| nodes targetIndex |
	nodes := self nodesByDetachingTree: beforeSnippet topBlock.
	targetIndex := nodes detectIndex: [ :each | each key = beforeSnippet ].
	aTreeBuilder addAll: (nodes copyFrom: 1 to: targetIndex - 1).
	^ nodes copyFrom: targetIndex to: nodes size
]
