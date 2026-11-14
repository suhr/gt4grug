Class {
	#name : 'GrugProject',
	#superclass : 'Object',
	#instVars : [
		'directory'
	],
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'accessing' }
GrugProject >> directory [
	^ directory
]

{ #category : 'accessing' }
GrugProject >> directory: anObject [
	directory := anObject
]

{ #category : 'as yet unclassified' }
GrugProject >> gtTreeFor: aView [
	<gtView>
	^ aView forward
		title: 'File tree';
		object: [ directory ];
		view: #gtTreeFor:
]

{ #category : 'as yet unclassified' }
GrugProject >> parsePath: aString onError: aBlock [
	| path |
	path := Path from: aString.
	path isAbsolute
		ifTrue: [ ^ aBlock value: (GtLProblemDomainObject new
				description: 'The search path must be relative to the project root') ].
	((path segments includes: '.') or: [ path segments includes: '..' ])
		ifTrue: [ ^ aBlock value: (GtLProblemDomainObject new
				description: '`.` and `..` are not allowed in paths') ].
	^ path
]

{ #category : 'as yet unclassified' }
GrugProject >> resolvePath: aString onError: aBlock [
	| path full |
	aString ifNil: [ ^ directory ].
	path := self parsePath: aString onError: aBlock.
	full := directory resolve: path.
	full exists
		ifFalse: [ ^ aBlock value: (GtLProblemDomainObject new
				description: 'The path `' , aString , '` does not exist') ].
	^ full
]

{ #category : 'as yet unclassified' }
GrugProject >> ripgrep [
	^ GrugRipgrep new
		workingDirectory: directory
]
