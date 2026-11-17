Class {
	#name : 'GrugRipgrepMatches',
	#superclass : 'Object',
	#instVars : [
		'path',
		'matches'
	],
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'as yet unclassified' }
GrugRipgrepMatches >> add: aMatch [
	matches add: aMatch
]

{ #category : 'as yet unclassified' }
GrugRipgrepMatches >> gtMatchesFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Matches';
		items: matches;
		column: 'Line number' text: [:x | x lineNumber];
		column: 'Text' text: [:x | x lines first]
]

{ #category : 'as yet unclassified' }
GrugRipgrepMatches >> gtPathFor: aView [
	<gtView>
	^ aView forward
		title: 'Path';
		object: path;
		view: #gtStringFor:
]

{ #category : 'as yet unclassified' }
GrugRipgrepMatches >> initialize [
	matches := OrderedCollection new.
]

{ #category : 'as yet unclassified' }
GrugRipgrepMatches >> limitTo: amount [
	| n |
	n := amount min: matches size.
	matches removeLast: (matches size - n).
	^ n.
]

{ #category : 'as yet unclassified' }
GrugRipgrepMatches >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	
	^ aDataView magritteObject: [ self ]
]

{ #category : 'accessing' }
GrugRipgrepMatches >> matches [
	^ matches
]

{ #category : 'accessing' }
GrugRipgrepMatches >> matches: anObject [
	matches := anObject
]

{ #category : 'magritte' }
GrugRipgrepMatches >> matchesDescription [
	<magritteDescription>
	^ MAToManyRelationDescription new
		label: 'Matches';
		accessor: #matches;
		classes: {GrugRipgrepTextMatch};
		beRequired
]

{ #category : 'accessing' }
GrugRipgrepMatches >> path [
	^ path
]

{ #category : 'accessing' }
GrugRipgrepMatches >> path: anObject [
	path := anObject
]

{ #category : 'magritte' }
GrugRipgrepMatches >> pathDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Path';
		accessor: #path;
		beRequired
]

{ #category : 'as yet unclassified' }
GrugRipgrepMatches >> size [
	^ matches size
]
