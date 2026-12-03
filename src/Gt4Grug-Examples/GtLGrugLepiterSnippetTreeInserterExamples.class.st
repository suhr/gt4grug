"
Examples for the narrow page-tree insertion interface used by the snippets creation tool.
"
Class {
	#name : 'GtLGrugLepiterSnippetTreeInserterExamples',
	#superclass : 'Object',
	#category : 'Gt4Grug-Examples',
	#package : 'Gt4Grug-Examples'
}

{ #category : 'examples' }
GtLGrugLepiterSnippetTreeInserterExamples >> emptyPage [
	<gtExample>
	<return: #LePage>
	| database page |
	database := LeExplicitlyAttachedLinksExamples new primaryDatabase.
	page := database pageBuilder
			title: 'Snippet tree inserter';
			add.
	self assert: page children isEmpty.
	^ page
]

{ #category : 'examples' }
GtLGrugLepiterSnippetTreeInserterExamples >> insertBeforeNestedSnippetPreservesItsSubtree [
	<gtExample>
	<return: #LePage>
	| page root target newSnippet tail followingRoot |
	page := self insertTree.
	root := page children first.
	target := root children first.
	newSnippet := LeTextSnippet string: 'new'.
	tail := LeTextSnippet string: 'tail'.
	followingRoot := LeTextSnippet string: 'following'.
	target parent addSnippet: tail.
	page addSnippet: followingRoot.

	(GtLGrugLepiterSnippetTreeInserter forPage: page)
		insert: {newSnippet -> 1}
		before: target.

	self assert: page children size equals: 2.
	self assert: page children first == root.
	self assert: page children second == followingRoot.
	self
		assert: root children asArray
		equals: {newSnippet.
				target.
				tail}.
	self assert: target children size equals: 1.
	self assert: target children first string asString equals: 'grandchild'.
	^ page
]

{ #category : 'examples' }
GtLGrugLepiterSnippetTreeInserterExamples >> insertTree [
	<gtExample>
	<return: #LePage>
	| page root child grandchild |
	page := self emptyPage.
	root := LeTextSnippet string: 'root'.
	child := LeTextSnippet string: 'child'.
	grandchild := LeTextSnippet string: 'grandchild'.
	(GtLGrugLepiterSnippetTreeInserter forPage: page)
		insert: {root -> 0.
				child -> 1.
				grandchild -> 2}
		before: nil.

	self assert: page children asArray equals: {root}.
	self assert: root children asArray equals: {child}.
	self assert: child children asArray equals: {grandchild}.
	^ page
]
