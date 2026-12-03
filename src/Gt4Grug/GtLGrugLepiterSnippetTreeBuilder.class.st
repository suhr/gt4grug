Class {
	#name : 'GtLGrugLepiterSnippetTreeBuilder',
	#superclass : 'Object',
	#instVars : [
		'stack',
		'levels',
		'base'
	],
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'as yet unclassified' }
GtLGrugLepiterSnippetTreeBuilder >> add: aSnippet at: aDepth [
	self setBaseAt: aDepth.
	self closeAbove: aDepth.
	stack add: aSnippet.
	self openAt: aDepth.
]

{ #category : 'building' }
GtLGrugLepiterSnippetTreeBuilder >> addAll: snippetDepthAssociations [
	snippetDepthAssociations do: [ :each | self add: each key at: each value ]
]

{ #category : 'as yet unclassified' }
GtLGrugLepiterSnippetTreeBuilder >> build [
	self closeAbove: 0.
	^ stack
]

{ #category : 'as yet unclassified' }
GtLGrugLepiterSnippetTreeBuilder >> closeAbove: aLevel [
	| level |
	[ level := levels last.
	level >= (aLevel + 1) ]
		whileTrue: [ levels removeLast.
			level > base
				ifTrue: [ | snippet |
					snippet := stack removeLast.
					stack last addSnippet: snippet ] ]
]

{ #category : 'as yet unclassified' }
GtLGrugLepiterSnippetTreeBuilder >> initialize [
	stack := OrderedCollection new.
	levels := OrderedCollection new.
	levels add: 0.
]

{ #category : 'as yet unclassified' }
GtLGrugLepiterSnippetTreeBuilder >> openAt: aDepth [
	levels add: aDepth + 1
]

{ #category : 'as yet unclassified' }
GtLGrugLepiterSnippetTreeBuilder >> setBaseAt: aDepth [
	base ifNil: [ ^ base := aDepth + 1 ].
	base := base min: aDepth + 1
]
