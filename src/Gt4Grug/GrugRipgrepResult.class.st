Class {
	#name : 'GrugRipgrepResult',
	#superclass : 'Object',
	#instVars : [
		'fileMatches',
		'mayHaveMore'
	],
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'accessing' }
GrugRipgrepResult >> fileMatches [
	^ fileMatches
]

{ #category : 'accessing' }
GrugRipgrepResult >> fileMatches: anObject [
	fileMatches := anObject
]

{ #category : 'as yet unclassified' }
GrugRipgrepResult >> fileMatchesDescription [
	<magritteDescription>
	^ MAToManyRelationDescription new
		label: 'Matches in files';
		accessor: #fileMatches;
		classes: {GrugRipgrepMatches};
		beRequired
]

{ #category : 'views - file matches' }
GrugRipgrepResult >> gtFileMatchesFor: aView [
	<gtView>
	<gtLlmView>
	^ aView columnedTree
		title: 'File matches';
		items: [ fileMatches ];
		priority: 1;
		expandAll;
		children: [ :each | (each isKindOf: GrugRipgrepMatches) ifTrue: [ each matches ] ifFalse: [ #() ] ];
		column: 'Path'
			text: [ :each | (each isKindOf: GrugRipgrepMatches) ifTrue: [ each path ] ifFalse: [ '' ] ];
		column: 'Line'
			text: [ :each | 
				(each isKindOf: GrugRipgrepTextMatch)
					ifTrue: [ each lineNumber ]
					ifFalse: [ '' ] ]
			width: 60;
		column: 'Text'
			text: [ :each | 
				(each isKindOf: GrugRipgrepTextMatch)
					ifTrue: [ each lines first ]
					ifFalse: [ '' ] ]
]

{ #category : 'as yet unclassified' }
GrugRipgrepResult >> initialize [
	mayHaveMore := false.
]

{ #category : 'as yet unclassified' }
GrugRipgrepResult >> limitTo: limit [
	| i count size total |
	count := 0.
	total := 0.
	i := 1.
	size := fileMatches size.
	[ i <= size and: [ count < limit ] ]
		whileTrue: [ | fm |
			fm := fileMatches at: i.
			total := total + fm size.
			count := count + ((fileMatches at: i) limitTo: limit - count).
			i := i + 1 ].
	(i < size or: [ total > limit ]) ifTrue: [ mayHaveMore := true ].
	fileMatches removeLast: fileMatches size + 1 - i
]

{ #category : 'as yet unclassified' }
GrugRipgrepResult >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	
	^ aDataView magritteObject: [ self ]
]

{ #category : 'accessing' }
GrugRipgrepResult >> mayHaveMore [
	^ mayHaveMore
]

{ #category : 'accessing' }
GrugRipgrepResult >> mayHaveMore: anObject [
	mayHaveMore := anObject
]

{ #category : 'as yet unclassified' }
GrugRipgrepResult >> mayHaveMoreDescription [
	<magritteDescription>
	^ MABooleanDescription new
		label: 'May have more';
		accessor: #mayHaveMore;
		beRequired
]
